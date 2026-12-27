// core.mjs — shared record/verify flow for the incubation Nop reference
// recorder (owner doc docs/architecture/nop-compat-suite.md §2/§5/§6/§7).
//
// Both modes consume ONLY the frozen suite format (nop-compat-suite/1 +
// nop-compat-case/1); they never define a second input/expected format.
// record drives the fixed Nop reference and writes candidate expected files
// plus a record-meta.json into a caller-provided staging directory — never
// into the active suite. verify is strictly read-only over the suite and
// produces a nop-compat-report/1 report.

import { readdir, readFile, writeFile, mkdir } from 'fs/promises';
import path from 'path';
import { createHash } from 'crypto';
import {
  compareByComparator,
  excludeJsonPointers,
  evalAssertions,
  parseJsonLexeme,
  serializeJsonLexeme,
  resolvePointer,
} from './compare.mjs';

export const NOP_DIR_DEFAULT = '/Volumes/data2/app/nop-entropy-wt/nop-entropy-master';
export const BASE_URL_DEFAULT = 'http://127.0.0.1:8080';
export const STAGING_DIR_DEFAULT = 'nop-compat/recorder/nop/staging';
export const REPORT_STATUSES = ['pass', 'fail', 'not-run', 'error'];
export const NOT_RUN_REASONS = ['host-unavailable', 'unsupported-backend', 'missing-capability'];

// Incubation driver routing: each supported surface maps to exactly one
// driver channel. Surfaces without a recorder driver are reported as
// `error` (no valid verdict possible).
export const SURFACE_DRIVER = {
  dsl: 'cli',
  graphql: 'http',
  http: 'http', // WI9: /r/, /p/ faces over the http driver channel
  rpc: 'http', // WI9: /jsonrpc face over the http driver channel
  config: 'config', // WI11: config driver = boot script + probe (drivers/config/bootstrap.md)
  cli: 'cli', // WI12: cli convert / db-migration faces over the cli driver channel
  storage: 'http', // WI12: entity data face (ordered CRUD steps) over the http channel
};

export function usageError(message) {
  const e = new Error(message);
  e.usage = true;
  return e;
}

// ---------------------------------------------------------------------------
// WI9 login binding + field exclusion (owner §5/§6; plan F1/F2 adjudication).
// The login binding is RUNTIME ONLY: case.json stays static (it declares the
// optional profile.login shape, never a token); the accessToken lives in
// memory and is injected by the http driver as `Authorization: Bearer`.
// Credentials are the fixed %dev seed (nop/123), never stored in corpus files.
// ---------------------------------------------------------------------------

export const LOGIN_DEFAULTS = {
  endpoint: '/r/LoginApi__login',
  userField: 'principalId',
  passwordField: 'principalSecret',
  tokenPointer: '/data/accessToken',
};

// Fixed %dev seed credentials (nop-auth %dev boot seeds the same dictionary
// on every boot; verified WI9 against Nop commit 7154bbd9516a).
export const LOGIN_USER = 'nop';
export const LOGIN_PASSWORD = '123';
// The /r/LoginApi__login BizModel requires an explicit loginType (verified
// live WI9: omitting it yields nop.err.auth.invalid-login-request); the
// password login form used by the Nop e2e suite is loginType 1.
export const LOGIN_TYPE = 1;

// Normalized login profile of a case manifest, or null when the case does not
// declare profile.login. Unknown/absent optional fields fall back to the
// defaults above (sane defaults per the WI9 plan).
export function loginProfileOf(manifest) {
  const login = manifest && manifest.profile && manifest.profile.login;
  if (!login || typeof login !== 'object') return null;
  const pick = (key, fallback) =>
    typeof login[key] === 'string' && login[key].length > 0 ? login[key] : fallback;
  return {
    endpoint: pick('endpoint', LOGIN_DEFAULTS.endpoint),
    userField: pick('userField', LOGIN_DEFAULTS.userField),
    passwordField: pick('passwordField', LOGIN_DEFAULTS.passwordField),
    tokenPointer: pick('tokenPointer', LOGIN_DEFAULTS.tokenPointer),
  };
}

// Declared exclusion pointers of a case manifest, or [] when absent.
export function excludePointersOf(manifest) {
  const ptrs = manifest && manifest.profile && manifest.profile.excludePointers;
  return Array.isArray(ptrs) ? ptrs : [];
}

// WI11 config driver profile: normalized profile.config block, or null when
// the case declares none. Group identity = profile.config.group; all cases
// sharing a group must declare an identical block (enforced by verify.mjs
// batch grouping and record.mjs consistency check).
export function configProfileOf(manifest) {
  const config = manifest && manifest.profile && manifest.profile.config;
  if (!config || typeof config !== 'object') return null;
  const stringMap = (v) => {
    const out = {};
    for (const [k, val] of Object.entries(v || {})) out[k] = String(val);
    return out;
  };
  return {
    group: config.group,
    sysProps: stringMap(config.sysProps),
    env: stringMap(config.env),
    bootOutcome: config.bootOutcome || 'ready',
  };
}

// Group key of a config case for boot batching (null for non-config cases).
export function configGroupOf(manifest) {
  const config = configProfileOf(manifest);
  return config ? config.group : null;
}

// Consistency check inside one override-group batch: every case must declare
// an identical config block (a shared boot may only carry shared overrides).
// Returns a non-empty detail string on the first mismatch, null otherwise.
export function configGroupMismatch(infos) {
  let first = null;
  for (const info of infos) {
    const config = configProfileOf(info.manifest);
    if (!config) return `case '${info.manifest.id}' in group batch declares no profile.config`;
    if (!first) {
      first = { id: info.manifest.id, config };
      continue;
    }
    if (JSON.stringify(first.config) !== JSON.stringify(config)) {
      return (
        `group '${config.group}' has conflicting config blocks: '${first.id}' vs ` +
        `'${info.manifest.id}' — one boot per group may only carry shared overrides`
      );
    }
  }
  return null;
}

// Perform the login handshake against the fixed Nop server and return the
// accessToken string. Throws a plain Error on a non-2xx login response or a
// missing token (a broken oracle — never silently continue without auth).
export async function loginToken(baseUrl, login, fetchImpl = fetch) {
  const body = {
    [login.userField]: LOGIN_USER,
    [login.passwordField]: LOGIN_PASSWORD,
    loginType: LOGIN_TYPE,
  };
  let res;
  try {
    res = await fetchImpl(new URL(login.endpoint, baseUrl), {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });
  } catch (e) {
    const err = new Error(`cannot reach ${baseUrl} for login: ${e.message}`);
    err.notRun = true;
    err.reason = 'host-unavailable';
    throw err;
  }
  const text = await res.text();
  let parsed;
  try {
    parsed = parseJsonLexeme(text);
  } catch {
    parsed = undefined;
  }
  const r = parsed === undefined ? { found: false } : resolvePointer(parsed, login.tokenPointer);
  if (!res.ok || !r.found || typeof r.value !== 'string' || r.value.length === 0) {
    throw new Error(
      `login ${login.endpoint} did not yield '${login.tokenPointer}' (status ${res.status})`,
    );
  }
  return r.value;
}

function casePathOf(id) {
  const m = /^([a-z]+):([^#]+)#(.+)$/.exec(id);
  if (!m) throw usageError(`malformed case id '${id}'`);
  return { surface: m[1], feature: m[2], scenario: m[3] };
}

// Directory name used under staging/ and under the Nop work area: case ids
// contain ':' and '#'. Encoding is INJECTIVE and reversible (H-5: the former
// ':'/'#' -> '_' collapse let e.g. 'dsl:x#y_z' and 'dsl:x_y#z' collide on
// one staging directory): '%' -> '%25', ':' -> '%3A', '#' -> '%23', every
// other character passes through unchanged (decodeSafeCaseDirName inverts).
// Percent-style is used instead of ':c'/':h' suffix escapes because the Nop
// VFS resource-path validator REJECTS ':' inside cli work paths (live
// verified WI8: `nop.err.core.resource.invalid-path`), so the encoded name
// must itself be ':'-free. '%25' first keeps the decoding unambiguous.
export function safeCaseDirName(id) {
  return id.replace(/%/g, '%25').replace(/:/g, '%3A').replace(/#/g, '%23');
}

// Inverse of safeCaseDirName (see mapping note above). '%' only ever occurs
// inside escape triplets, so the three replacements are order-unambiguous
// when %3A/%23 are undone before %25.
export function decodeSafeCaseDirName(name) {
  return name.replace(/%3A/g, ':').replace(/%23/g, '#').replace(/%25/g, '%');
}

export async function readJsonFile(file) {
  const text = await readFile(file, 'utf8');
  try {
    // Lexeme-preserving parse (F-1 fix): number lexemes stay exact for the
    // json-normalized comparator; strict-JSON rejection surface unchanged.
    return parseJsonLexeme(text);
  } catch (e) {
    throw usageError(`${file}: invalid JSON: ${e.message}`);
  }
}

// Load the suite manifest and one case entry by id from the registry.
export async function loadCase(suiteDir, caseId) {
  const suitePath = path.join(suiteDir, 'suite.json');
  const suite = await readJsonFile(suitePath);
  const entry = (suite.cases || []).find((c) => c.id === caseId);
  if (!entry) {
    throw usageError(
      `case '${caseId}' is not registered in ${suitePath} (registry is authoritative)`,
    );
  }
  const caseDir = path.join(suiteDir, entry.path);
  const manifestPath = path.join(caseDir, 'case.json');
  const manifest = await readJsonFile(manifestPath);
  if (manifest.id !== caseId) {
    throw usageError(`${manifestPath}: id '${manifest.id}' does not match requested '${caseId}'`);
  }
  return { suite, entry, caseDir, manifest, manifestPath };
}

export async function loadAllCases(suiteDir) {
  const suitePath = path.join(suiteDir, 'suite.json');
  const suite = await readJsonFile(suitePath);
  const loaded = [];
  for (const entry of suite.cases || []) {
    const caseDir = path.join(suiteDir, entry.path);
    const manifestPath = path.join(caseDir, 'case.json');
    const manifest = await readJsonFile(manifestPath);
    if (manifest.id !== entry.id) {
      throw usageError(
        `${manifestPath}: id '${manifest.id}' does not match registry id '${entry.id}'`,
      );
    }
    loaded.push({ suite, entry, caseDir, manifest, manifestPath });
  }
  return loaded;
}

// ---------------------------------------------------------------------------
// Frozen suiteDigest algorithm (duplicate-of-verified-sync with
// nop-compat/tools/validate-suite.mjs, kept in sync by recorder.test.mjs):
// hex(SHA-256) over len(path)||0x00||path||0x00||len(bytes)||0x00||bytes of
// every file under suite/ except suite.json itself, relative paths with '/'
// separators sorted lexicographically.
// ---------------------------------------------------------------------------

async function walkFiles(dir, rootDir, acc) {
  const entries = await readdir(dir, { withFileTypes: true });
  for (const e of entries) {
    const full = path.join(dir, e.name);
    if (e.isDirectory()) {
      await walkFiles(full, rootDir, acc);
    } else if (e.isFile()) {
      const rel = path.relative(rootDir, full).split(path.sep).join('/');
      acc.push(rel);
    }
  }
}

export async function suiteDigest(suiteDir) {
  const rels = [];
  await walkFiles(suiteDir, suiteDir, rels);
  const sorted = rels.filter((r) => r !== 'suite.json').sort();
  const hash = createHash('sha256');
  for (const rel of sorted) {
    const bytes = await readFile(path.join(suiteDir, rel));
    const pbuf = Buffer.from(rel, 'utf8');
    hash.update(Buffer.from(`${pbuf.length}\0${rel}\0${bytes.length}\0`, 'utf8'));
    hash.update(bytes);
  }
  return hash.digest('hex');
}

// SHA-256 of a file's bytes, hex (pin material for record-meta H-3/H-4).
export async function sha256File(file) {
  const bytes = await readFile(file);
  return createHash('sha256').update(bytes).digest('hex');
}

// H-6 pre-check: refuse a record --out that resolves inside the suite
// directory (a candidate written into suite/ would break the digest AFTER
// the write; this rejects BEFORE any write). Throws a usage error.
export function assertOutOutsideSuite(outDir, suiteDir) {
  const rel = path.relative(path.resolve(suiteDir), path.resolve(outDir));
  if (rel === '' || (!rel.startsWith('..') && !path.isAbsolute(rel))) {
    throw usageError(
      `--out '${outDir}' is inside the suite directory '${suiteDir}' — ` +
        'candidates must stage OUTSIDE the active suite (owner §6)',
    );
  }
}

// ---------------------------------------------------------------------------
// Nop commit (fixed reference pin).
// ---------------------------------------------------------------------------

export async function nopCommit(nopDir, execFileImpl) {
  try {
    const { stdout } = await execFileImpl('git', ['-C', nopDir, 'rev-parse', 'HEAD']);
    return stdout.trim();
  } catch (e) {
    throw usageError(`cannot read Nop commit via git -C ${nopDir} rev-parse HEAD: ${e.message}`);
  }
}

// ---------------------------------------------------------------------------
// WI12 declarative step-output bindings (owner §4: multi-step value passing
// uses explicit JSON Pointer extraction bindings only — no file templating,
// no expressions). Each bindings key names an input.params entry of the step;
// the value is extracted from the referenced step's (strictly earlier,
// already executed) output at the JSON Pointer and travels in memory only.
// ---------------------------------------------------------------------------

// Resolve one step's declarative bindings against the outputs of its
// already-executed predecessor steps and return the step with the bound
// values merged into input.params. Throws a plain Error on a binding that
// references a step with no recorded output or a pointer that resolves to
// nothing (a broken oracle is loud, never silently empty).
export function bindStepParams(step, outputsByStepId) {
  const bindings = (step && step.bindings) || {};
  const keys = Object.keys(bindings);
  if (keys.length === 0) return step;
  const params = {
    ...((step.input && step.input.params) || {}),
  };
  for (const key of keys) {
    const binding = bindings[key] || {};
    const source = outputsByStepId[binding.step];
    if (!source) {
      throw new Error(
        `step '${step.id}': binding '${key}' references step '${binding.step}' ` +
          'whose output is not available (bindings may only use strictly earlier, executed steps)',
      );
    }
    const r = resolvePointer(source, binding.pointer);
    if (!r.found) {
      throw new Error(
        `step '${step.id}': binding '${key}' pointer '${binding.pointer}' ` +
          `not found in output of step '${binding.step}'`,
      );
    }
    params[key] = r.value;
  }
  return { ...step, input: { ...(step.input || {}), params } };
}

// ---------------------------------------------------------------------------
// record
// ---------------------------------------------------------------------------

// Run one case against the Nop reference and return the candidate expected
// file(s) as { relPath, text } (relPath is expected/... inside the case).
export async function recordCase(caseInfo, driver, context) {
  const { manifest, caseDir } = caseInfo;
  // WI9 login binding: resolve the runtime token once per case so every step
  // of the case travels on the same session (record mode; verify mirrors it).
  const login = loginProfileOf(manifest);
  if (login) {
    try {
      context.authToken = await loginToken(context.baseUrl, login, context.fetchImpl);
    } catch (e) {
      if (e && e.notRun) return { id: manifest.id, status: 'not-run', reason: e.reason, steps: [] };
      throw e;
    }
  } else {
    // Contexts are shared per driver channel across cases (verify.mjs): an
    // anonymous case must never inherit a previous case's bearer token.
    delete context.authToken;
  }
  const excludePointers = excludePointersOf(manifest);
  const results = [];
  const outputsByStepId = {};
  for (const rawStep of manifest.steps) {
    const step = bindStepParams(rawStep, outputsByStepId);
    const output = await driver.runStep({ caseDir, step, caseId: manifest.id, context });
    outputsByStepId[rawStep.id] = output;
    // profile.excludePointers (WI9): candidates must not carry declared
    // non-deterministic fields at all — exclusion is applied at capture time
    // so unstable values (accessToken/exp/session ids/boot timestamps) can
    // never reach an expected file, not just be ignored at compare time.
    const stableOutput = excludeJsonPointers(output, excludePointers);
    const expectedRel = step.expected.file; // e.g. expected/validate-result.json
    const expectedName = path.basename(expectedRel);
    // Lexeme-preserving serialization (H-2): a driver output may carry
    // JsonNumber nodes (http body parsed via parseJsonLexeme); their source
    // lexemes must reach the candidate text unchanged.
    const text = serializeJsonLexeme(stableOutput) + '\n';
    results.push({ relPath: expectedRel, fileName: expectedName, text, stepId: step.id });
  }
  return results;
}

export async function writeStaging(outDir, caseId, expectedFiles, meta) {
  const dir = path.join(outDir, safeCaseDirName(caseId));
  const expectedDir = path.join(dir, 'expected');
  await mkdir(expectedDir, { recursive: true });
  for (const f of expectedFiles) {
    await writeFile(path.join(expectedDir, f.fileName), f.text, 'utf8');
  }
  await writeFile(path.join(dir, 'record-meta.json'), `${JSON.stringify(meta, null, 2)}\n`, 'utf8');
  return dir;
}

// ---------------------------------------------------------------------------
// verify (read-only over the suite)
// ---------------------------------------------------------------------------

function statusOf(outcome) {
  return outcome; // 'pass' | 'fail' | 'not-evaluable' -> mapped by callers
}

// Aggregation priority frozen by owner §7: fail > error > not-run > pass.
export function aggregateStatuses(statuses) {
  const prio = { fail: 3, error: 2, 'not-run': 1, pass: 0 };
  let best = 'pass';
  for (const s of statuses) {
    if (prio[s] > prio[best]) best = s;
  }
  return best;
}

// Verify one case: run each step on the Nop reference, compare against the
// ACTIVE expected file with the step comparator, then evaluate the step's
// declarative assertions. Never writes anything under the suite.
export async function verifyCase(caseInfo, driver, context) {
  const { manifest, caseDir } = caseInfo;
  const stepResults = [];
  // WI9 login binding (same channel as recordCase): one login per case, the
  // token travels in memory only and is injected by the http driver.
  const login = loginProfileOf(manifest);
  if (login) {
    try {
      context.authToken = await loginToken(context.baseUrl, login, context.fetchImpl);
    } catch (e) {
      if (e && e.notRun) return { id: manifest.id, status: 'not-run', reason: e.reason, steps: [] };
      throw e;
    }
  } else {
    // Same context-hygiene rule as recordCase (shared per-channel context).
    delete context.authToken;
  }
  const excludePointers = excludePointersOf(manifest);
  const outputsByStepId = {};
  for (const rawStep of manifest.steps) {
    const stepId = rawStep.id;
    let output;
    let step;
    try {
      step = bindStepParams(rawStep, outputsByStepId);
      output = await driver.runStep({ caseDir, step, caseId: manifest.id, context });
      outputsByStepId[rawStep.id] = output;
    } catch (e) {
      if (e && e.notRun) {
        stepResults.push({ id: stepId, status: 'not-run', reason: e.reason, detail: e.detail });
      } else {
        stepResults.push({ id: stepId, status: 'error', detail: String(e.message || e) });
      }
      continue;
    }
    const expectedRel = step.expected.file;
    let expectedText;
    try {
      expectedText = await readFile(path.join(caseDir, expectedRel), 'utf8');
    } catch (e) {
      stepResults.push({
        id: stepId,
        status: 'error',
        detail: `cannot read expected file '${expectedRel}': ${e.message}`,
      });
      continue;
    }
    // Lexeme-preserving serialization (H-2): no JSON.parse→JSON.stringify
    // round trip collapses driver-output lexemes before comparison.
    // profile.excludePointers (WI9): BOTH sides lose the declared pointers
    // before the comparator sees them, so absence-after-exclusion is equal
    // on both sides (the expected file was captured with the same exclusion).
    // Only the json-normalized path re-derives both values (the exclusion
    // operator is JSON-structural); text/byte comparators compare raw file
    // text exactly as before.
    const applyExclusion =
      excludePointers.length > 0 && step.expected.comparator === 'json-normalized';
    const actualText =
      serializeJsonLexeme(applyExclusion ? excludeJsonPointers(output, excludePointers) : output) +
      '\n';
    const expectedTextExcluded = applyExclusion
      ? `${serializeJsonLexeme(
          excludeJsonPointers(await readJsonFile(path.join(caseDir, expectedRel)), excludePointers),
        )}\n`
      : expectedText;
    const cmp = statusOf(
      compareByComparator(step.expected.comparator, expectedTextExcluded, actualText),
    );
    if (cmp !== 'pass') {
      stepResults.push({
        id: stepId,
        status: cmp === 'fail' ? 'fail' : 'error',
        detail:
          cmp === 'fail'
            ? `expected file '${expectedRel}' does not match recorded actual (${step.expected.comparator})`
            : `comparator '${step.expected.comparator}' not evaluable in recorder subset`,
      });
      continue;
    }
    const assertions = step.assertions || [];
    const assertionOutcome = evalAssertions(assertions, output);
    if (assertionOutcome === 'passed') {
      stepResults.push({ id: stepId, status: 'pass' });
    } else if (assertionOutcome === 'failed') {
      stepResults.push({
        id: stepId,
        status: 'fail',
        detail: `declarative assertion not satisfied on recorded actual (expected file '${expectedRel}' matched)`,
      });
    } else {
      stepResults.push({
        id: stepId,
        status: 'error',
        detail: `assertion not evaluable against step output (recorder subset)`,
      });
    }
  }
  const status = stepResults.length
    ? aggregateStatuses(stepResults.map((s) => s.status))
    : 'error';
  const result = { id: manifest.id, status, steps: stepResults };
  // nop-compat-report/1: a not-run case result must carry a reason; the
  // first not-run step's reason is promoted.
  if (status === 'not-run') {
    const stepReason = stepResults.find((s) => s.status === 'not-run' && s.reason);
    result.reason = stepReason ? stepReason.reason : 'missing-capability';
  }
  if (status === 'error') {
    const stepError = stepResults.find((s) => s.status === 'error' && s.detail);
    if (stepError) result.detail = stepError.detail;
  }
  return result;
}

// ---------------------------------------------------------------------------
// record-meta pin consumption (H-4 verify side). The staging record-meta is
// the only carrier of the cli jar pin; a pre-WI8 meta without the pin
// cannot be enforced and is NOT an error (documented in the README).
// ---------------------------------------------------------------------------

// Load staging/<safe-case-id>/record-meta.json, or null when absent/unreadable.
// F-2 (WI16): only an ABSENT record-meta is a legal no-pin exemption
// (ENOENT → null). Any other read failure or a corrupt JSON payload is LOUD:
// loadRecordMeta throws, and callers surface it as a case error — the H-4
// jar-pin gate must never silently degrade to "no pin, no enforcement"
// because the meta file is damaged.
export async function loadRecordMeta(stagingDir, caseId) {
  const file = path.join(stagingDir, safeCaseDirName(caseId), 'record-meta.json');
  let text;
  try {
    text = await readFile(file, 'utf8');
  } catch (e) {
    if (e && e.code === 'ENOENT') return null;
    throw new Error(`cannot read record-meta for ${caseId}: ${e.message}`);
  }
  try {
    return JSON.parse(text);
  } catch (e) {
    throw new Error(`corrupt record-meta JSON for ${caseId}: ${e.message}`);
  }
}

// Pure H-4 check: compare a record-meta jar pin against the currently
// resolved pin. Returns a non-empty detail string on mismatch (the case
// must be reported as `error` — oracle untrusted — never silently continue),
// or null when the oracle is trusted (identical path AND bytes) or no pin
// exists.
export function jarPinMismatch(label, recorded, current) {
  if (!recorded) return null;
  if (!current) {
    return `${label} pin present in record-meta but current jar unresolved — oracle untrusted`;
  }
  if (current.path !== recorded.path) {
    return (
      `${label} pin mismatch: recorded '${recorded.path}' but resolved '${current.path}' — ` +
      'oracle untrusted (re-record the case or rebuild the pinned jar)'
    );
  }
  if (current.sha256 !== recorded.sha256) {
    return (
      `${label} sha256 mismatch for '${recorded.path}': recorded ${recorded.sha256} ` +
      `but current ${current.sha256} — oracle untrusted (re-record the case)`
    );
  }
  return null;
}

export function cliJarPinMismatch(meta, currentPin) {
  return jarPinMismatch('cli jar', meta && meta.cliJar, currentPin);
}

// WI12: same H-4 discipline for the nop-runner quarkus nop-cli jar
// (cli convert xlsx-face / gen-migration channel; meta.nopCliJar).
export function nopCliJarPinMismatch(meta, currentPin) {
  return jarPinMismatch('nop-cli jar', meta && meta.nopCliJar, currentPin);
}

// Build the suite-level report (nop-compat-report/1) from per-case results.
export function buildReport(suite, results) {
  const counts = { pass: 0, fail: 0, 'not-run': 0, error: 0 };
  const statuses = [];
  for (const r of results) {
    statuses.push(r.status);
    counts[r.status] = (counts[r.status] || 0) + 1;
  }
  const summary = {
    pass: counts.pass,
    fail: counts.fail,
    'not-run': counts['not-run'],
    error: counts.error,
    status: aggregateStatuses(statuses),
  };
  return {
    schema: 'nop-compat-report/1',
    suiteVersion: suite.suiteVersion,
    suiteDigest: suite.suiteDigest,
    results,
    summary,
  };
}
