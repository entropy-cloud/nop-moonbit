#!/usr/bin/env node
// check-support-matrix.mjs — nop-compat port support-matrix validator +
// report↔matrix↔registry cross-check (incubation tooling, WI13).
//
// Usage:
//   node nop-compat/tools/check-support-matrix.mjs <suiteDir> <matrixFile> [--report <reportFile>]
//
//   <suiteDir>      suite corpus root (the directory holding suite.json)
//   <matrixFile>    port support matrix (nop-compat-support-matrix/1)
//   --report <f>    additionally cross-check a nop-compat-report/1 report
//                   (e.g. the captured MoonBit runner report) against the
//                   registry and matrix
//
// Matrix validation (nop-compat-support-matrix/1):
//   - schema constant, suiteVersion equals suite.json suiteVersion;
//   - at least one backend; per backend a default cell
//     ({status, reason?, note?}) plus optional surfaces/caseOverrides maps;
//   - declared status ∈ pass | not-run (fail/error are execution outcomes,
//     not declarations); not-run carries a mandatory reason from the frozen
//     enum (host-unavailable | unsupported-backend | missing-capability),
//     pass forbids one;
//   - declared surfaces ⊆ suite.json surfaces; overridden case ids ⊆ the
//     suite.json registry (no dangling entries);
//   - full coverage: every registry case id resolves through the moonbit
//     backend (default > surface > override).
//
// Report cross-check (--report):
//   - nop-compat-report/1 shape (schema/suiteVersion/suiteDigest/results/
//     summary), suiteVersion and suiteDigest equal suite.json;
//   - the result id set equals the registry case id set (both directions);
//   - summary counts equal the recomputed per-status counts and the summary
//     status equals the frozen aggregate (fail > error > not-run > pass);
//   - not-run results carry a frozen-enum reason, non-not-run results do not.
//
// Diagnostics: `[check-support-matrix] <path>: <message>`; exit 1 on any
// violation, exit 2 on usage errors. No third-party dependencies.

import { readFile } from 'fs/promises';
import path from 'path';

const REASONS = new Set(['host-unavailable', 'unsupported-backend', 'missing-capability']);
const SURFACES = [
  'http',
  'graphql',
  'rpc',
  'dsl',
  'config',
  'storage',
  'format',
  'protocol',
  'cli',
];
const SURFACE_SET = new Set(SURFACES);
const STATUSES = new Set(['pass', 'fail', 'not-run', 'error']);
const AGGREGATE_PRIORITY = { fail: 3, error: 2, 'not-run': 1, pass: 0 };
const CASE_ID_PATTERN = new RegExp(
  `^(${SURFACES.join('|')}):[A-Za-z0-9_][A-Za-z0-9_.-]*#[a-z0-9]+(-[a-z0-9]+)*$`,
  'u',
);
const SEMVER_PATTERN = /^[0-9]+\.[0-9]+\.[0-9]+$/;
const HEX64_PATTERN = /^[0-9a-f]{64}$/;

class Violations {
  constructor() {
    this.list = [];
  }

  add(where, message) {
    this.list.push(`${where}: ${message}`);
  }

  hasErrors() {
    return this.list.length > 0;
  }
}

function readJsonStrict(text) {
  return JSON.parse(text);
}

function surfaceOf(id) {
  const index = id.indexOf(':');
  return index === -1 ? null : id.slice(0, index);
}

function validateEntry(v, violations, where) {
  if (v === null || typeof v !== 'object' || Array.isArray(v)) {
    violations.add(where, 'must be a JSON object');
    return null;
  }
  const allowed = new Set(['status', 'reason', 'note']);
  for (const key of Object.keys(v)) {
    if (!allowed.has(key)) {
      violations.add(where, `unknown key '${key}' (allowed: status, reason, note)`);
    }
  }
  const status = v.status;
  if (typeof status !== 'string') {
    violations.add(where, "'status' must be a string");
    return null;
  }
  if (!STATUSES.has(status)) {
    violations.add(where, `'status' '${status}' is outside the frozen vocabulary pass|fail|not-run|error`);
    return null;
  }
  if (status !== 'pass' && status !== 'not-run') {
    violations.add(where, `support matrix may only declare 'pass' or 'not-run', found '${status}'`);
    return null;
  }
  if (v.reason !== undefined) {
    if (typeof v.reason !== 'string' || !REASONS.has(v.reason)) {
      violations.add(where, `'reason' '${v.reason}' is outside the frozen enum host-unavailable|unsupported-backend|missing-capability`);
    } else if (status !== 'not-run') {
      violations.add(where, "reason is only allowed when status is 'not-run'");
    }
  } else if (status === 'not-run') {
    violations.add(where, "status 'not-run' requires a reason (host-unavailable | unsupported-backend | missing-capability)");
  }
  if (v.note !== undefined && typeof v.note !== 'string') {
    violations.add(where, "'note' must be a string");
  }
  return { status, reason: v.reason ?? null, note: v.note ?? null };
}

function validateMatrix(matrixJson, suiteJson, violations) {
  const where = 'support-matrix';
  if (matrixJson.schema !== 'nop-compat-support-matrix/1') {
    violations.add(where, `schema must be "nop-compat-support-matrix/1", found '${matrixJson.schema}'`);
  }
  if (matrixJson.suiteVersion !== suiteJson.suiteVersion) {
    violations.add(where, `suiteVersion '${matrixJson.suiteVersion}' does not match suite.json suiteVersion '${suiteJson.suiteVersion}'`);
  }
  const backends = matrixJson.backends;
  if (backends === null || typeof backends !== 'object' || Array.isArray(backends)) {
    violations.add(where, "missing 'backends' object");
    return;
  }
  const registryIds = new Set(suiteJson.cases.map((entry) => entry.id));
  const resolved = new Map();
  for (const [backend, spec] of Object.entries(backends)) {
    const bw = `${where}.backends.${backend}`;
    if (spec === null || typeof spec !== 'object' || Array.isArray(spec)) {
      violations.add(bw, 'must be a JSON object');
      continue;
    }
    const defaultEntry = validateEntry(spec.default, violations, `${bw}.default`);
    if (defaultEntry === null) {
      violations.add(bw, "missing a valid 'default' entry");
    }
    const surfaces = spec.surfaces ?? {};
    for (const [surface, entry] of Object.entries(surfaces)) {
      if (!SURFACE_SET.has(surface)) {
        violations.add(`${bw}.surfaces.${surface}`, "declared surface is outside the frozen surface enum");
      }
      validateEntry(entry, violations, `${bw}.surfaces.${surface}`);
    }
    const overrides = spec.caseOverrides ?? {};
    for (const [id, entry] of Object.entries(overrides)) {
      if (!registryIds.has(id)) {
        violations.add(`${bw}.caseOverrides.${id}`, 'has no matching suite.json registry entry (dangling matrix entry)');
      }
      validateEntry(entry, violations, `${bw}.caseOverrides.${id}`);
    }
    if (defaultEntry !== null && backend === 'moonbit') {
      // The report cross-check targets the MoonBit runner's report; its
      // statuses must match the moonbit backend column of the matrix.
      for (const id of registryIds) {
        const surface = surfaceOf(id);
        resolved.set(
          id,
          overrides[id] ??
            (surface !== null && surfaces[surface] ? surfaces[surface] : defaultEntry),
        );
      }
    }
  }
  if (Object.keys(backends).length === 0) {
    violations.add(where, "'backends' must declare at least one backend");
  }
  return resolved;
}

async function main() {
  const argv = process.argv.slice(2);
  let reportPath = null;
  const positional = [];
  for (let index = 0; index < argv.length; index += 1) {
    if (argv[index] === '--report') {
      const value = argv[index + 1];
      if (!value || value.startsWith('--')) {
        console.error('[check-support-matrix] Usage: node check-support-matrix.mjs <suiteDir> <matrixFile> [--report <reportFile>]');
        console.error('[check-support-matrix] Error: --report requires a file path argument');
        process.exit(2);
      }
      reportPath = value;
      index += 1;
    } else if (argv[index].startsWith('--')) {
      console.error(`[check-support-matrix] Error: unknown option '${argv[index]}'`);
      process.exit(2);
    } else {
      positional.push(argv[index]);
    }
  }
  if (positional.length !== 2) {
    console.error('[check-support-matrix] Usage: node check-support-matrix.mjs <suiteDir> <matrixFile> [--report <reportFile>]');
    console.error('[check-support-matrix] Error: exactly two positional arguments are required: <suiteDir> <matrixFile>');
    process.exit(2);
  }
  const suiteDir = path.resolve(positional[0]);
  const matrixPath = path.resolve(positional[1]);
  const violations = new Violations();

  let suiteJson;
  try {
    suiteJson = readJsonStrict(await readFile(path.join(suiteDir, 'suite.json'), 'utf8'));
  } catch (error) {
    console.error(`[check-support-matrix] Error: cannot read suite.json under ${suiteDir} (${error.message})`);
    process.exit(2);
  }
  let matrixJson;
  try {
    matrixJson = readJsonStrict(await readFile(matrixPath, 'utf8'));
  } catch (error) {
    console.error(`[check-support-matrix] Error: cannot read matrix ${matrixPath} (${error.message})`);
    process.exit(2);
  }
  const resolved = validateMatrix(matrixJson, suiteJson, violations) ?? new Map();

  if (reportPath !== null) {
    let report;
    try {
      report = readJsonStrict(await readFile(path.resolve(reportPath), 'utf8'));
    } catch (error) {
      console.error(`[check-support-matrix] Error: cannot read report ${reportPath} (${error.message})`);
      process.exit(2);
    }
    const rw = 'report';
    if (report.schema !== 'nop-compat-report/1') {
      violations.add(rw, `schema must be "nop-compat-report/1", found '${report.schema}'`);
    }
    if (report.suiteVersion !== suiteJson.suiteVersion) {
      violations.add(rw, `suiteVersion '${report.suiteVersion}' does not match suite.json suiteVersion '${suiteJson.suiteVersion}'`);
    }
    if (report.suiteDigest !== suiteJson.suiteDigest) {
      violations.add(rw, `suiteDigest '${report.suiteDigest}' does not match suite.json suiteDigest '${suiteJson.suiteDigest}'`);
    }
    const registryIds = new Set(suiteJson.cases.map((entry) => entry.id));
    const results = Array.isArray(report.results) ? report.results : [];
    const counts = { pass: 0, fail: 0, 'not-run': 0, error: 0 };
    const statuses = [];
    const reportIds = new Set();
    results.forEach((result, index) => {
      const where2 = `report.results[${index}]`;
      if (result === null || typeof result !== 'object' || Array.isArray(result)) {
        violations.add(where2, 'must be a JSON object');
        return;
      }
      if (typeof result.id !== 'string' || !CASE_ID_PATTERN.test(result.id)) {
        violations.add(where2, `id '${result.id}' must match <surface>:<feature>#<scenario>`);
      } else {
        reportIds.add(result.id);
        if (!registryIds.has(result.id)) {
          violations.add(where2, `id '${result.id}' is not in the suite.json registry`);
        }
        const expected = resolved.get(result.id);
        if (expected !== undefined && result.status !== expected.status) {
          violations.add(where2, `status '${result.status}' does not match the support matrix declaration '${expected.status}'`);
        }
      }
      if (!STATUSES.has(result.status)) {
        violations.add(where2, `status '${result.status}' is outside the frozen vocabulary pass|fail|not-run|error`);
      } else {
        counts[result.status] += 1;
        statuses.push(result.status);
        if (result.status === 'not-run') {
          if (result.reason === undefined || !REASONS.has(result.reason)) {
            violations.add(where2, "status 'not-run' requires a frozen-enum reason");
          }
        } else if (result.reason !== undefined) {
          violations.add(where2, "reason is only allowed when status is 'not-run'");
        }
      }
    });
    for (const id of registryIds) {
      if (!reportIds.has(id)) {
        violations.add(rw, `registry case '${id}' has no report result (incomplete coverage)`);
      }
    }
    let summary = report.summary;
    if (summary === null || typeof summary !== 'object' || Array.isArray(summary)) {
      violations.add(rw, "missing 'summary' object");
    } else {
      const aggregate = statuses.reduce(
        (best, s) => (AGGREGATE_PRIORITY[s] > AGGREGATE_PRIORITY[best] ? s : best),
        'pass',
      );
      for (const status of ['pass', 'fail', 'not-run', 'error']) {
        if (summary[status] !== counts[status]) {
          violations.add(`report.summary.${status}`, `count ${summary[status]} does not match the recomputed count ${counts[status]}`);
        }
      }
      if (summary.status !== aggregate) {
        violations.add('report.summary.status', `status '${summary.status}' does not match the frozen aggregate '${aggregate}' (priority fail > error > not-run > pass)`);
      }
    }
  }

  if (violations.hasErrors()) {
    console.error(`[check-support-matrix] ${violations.list.length} violation(s):`);
    for (const line of violations.list) {
      console.error(`  ${matrixPath}: ${line}`);
    }
    process.exit(1);
  }
  const scope = reportPath === null ? 'matrix' : 'matrix + report';
  console.log(
    `[check-support-matrix] ok: ${scope} valid; suite v${suiteJson.suiteVersion}, ` +
      `${suiteJson.cases.length} registry case(s), moonbit coverage complete.`,
  );
}

main().catch((error) => {
  console.error('[check-support-matrix] Error:', error);
  process.exit(1);
});
