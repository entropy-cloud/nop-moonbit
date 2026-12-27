// driver-cli.mjs — cli driver channel of the incubation Nop reference
// recorder. Runs the fixed Nop reference's `nop-kernel-cli` JVM command in
// the Nop checkout (never writing anything outside gitignored `_tmp/`) and
// returns a structured JSON step output built from the deterministic result
// lines, so the expected file carries no log timestamps.
//
// Semantics (driver contract drivers/dsl/xdef.md §b):
// - step.input.entry names the primary input file (case-relative, e.g.
//   `_vfs/test/xmeta-ext.xdef`); step.input.params.files optionally lists
//   additional case-relative input files passed to `validate`.
// - inputs are copied byte-for-byte into the fixed work root
//   `<nopDir>/_tmp/nop-compat-record/<safe-case-id>/` (gitignored, cleaned up
//   after the run) preserving their case-relative paths; `validate` is then
//   invoked with the work-root-relative paths from the Nop checkout.
// - `/nop/schema/*.xdef` references resolve through the cli jar's built-in
//   classpath VFS; case inputs never shadow it.
// - structured output: { exitCode, files: [{file, status}...], summary }
//   where `file` is normalized to the case-relative input path (work-root
//   prefix stripped), `status` is the `[OK]`/`[FAIL]`/`[ERROR]` marker the
//   command prints per file, and `summary` is the final
//   `Validation completed:` line. Missing marker/summary lines yield
//   not-evaluable errors, not silent passes.
//
// WI10 gen render channel (driver contract drivers/dsl/xpl.md §b): step
// action `xpl.render` runs `nop-kernel-cli gen` inside the same gitignored
// work root. The template tree is mounted as the VFS override dir via
// `-Dnop.core.resource.dir-override-vfs=<absWorkRoot>` (XCodeGenerator
// requires a '/'-rooted VFS template path; relative disk paths are rejected
// by the resource-path validator — live verified WI10). Structured output:
// { exitCode, errorCodes: [...], outputs: [{file, sha256, text}...] } where
// `outputs` captures every file under the gen output directory sorted by
// output-relative path, `sha256` pins rendered bytes, `text` carries the
// UTF-8 text (null for non-text), and `errorCodes` is the deterministic
// `errorCode=<token>` extraction from command output (render failures).

import { readFile, mkdir, writeFile, rm, readdir } from 'fs/promises';
import path from 'path';
import { execFile as execFileCb } from 'child_process';
import { promisify } from 'util';
import { createHash } from 'crypto';
// H-5: the staging-safe case id encoding is owned by core.mjs (injective
// ':' -> ':c', '#' -> ':h' mapping) — the work root must use the SAME
// encoding or two distinct case ids could share one work directory.
import { safeCaseDirName } from './core.mjs';

const execFile = promisify(execFileCb);

export const WORK_ROOT_REL = '_tmp/nop-compat-record';
export const CLI_JAR_GLOB_DIR = 'nop-kernel/nop-kernel-cli/target';
// WI12: nop-runner quarkus nop-cli jar (convert xlsx face / gen-migration
// channel). Kernel-cli does not register the record-mappings xlsx loader
// (live verified WI12: unknown-model-file-type) and has no db-migration
// commands; the quarkus jar is the only reachable channel for those faces.
export const NOP_CLI_JAR_GLOB_DIR = 'nop-runner/nop-cli/target';

function notRun(reason, detail) {
  const e = new Error(detail);
  e.notRun = true;
  e.reason = reason;
  return e;
}

export async function resolveCliJar(nopDir, readdirImpl = undefined) {
  const { readdir } = await import('fs/promises');
  const rd = readdirImpl || readdir;
  let names;
  try {
    names = await rd(path.join(nopDir, CLI_JAR_GLOB_DIR));
  } catch {
    throw notRun(
      'host-unavailable',
      `nop-kernel-cli target directory missing under ${nopDir} (build the cli jar first)`,
    );
  }
  const jars = names
    .filter((n) => n.startsWith('nop-kernel-cli-') && n.endsWith('.jar'))
    .filter((n) => !n.includes('-sources') && !n.startsWith('original-'))
    .sort();
  if (jars.length === 0) {
    throw notRun('host-unavailable', `no nop-kernel-cli-*.jar in ${CLI_JAR_GLOB_DIR} under ${nopDir}`);
  }
  return path.join(CLI_JAR_GLOB_DIR, jars[jars.length - 1]);
}

// H-4 oracle pin: resolve the cli jar AND fingerprint its bytes. record
// stores this as record-meta.cliJar {path, sha256}; verify re-resolves and
// compares (core.mjs cliJarPinMismatch) — any drift makes the case an
// `error` (oracle untrusted) instead of a silent verdict from a different
// oracle.
export async function cliJarPin(nopDir) {
  const rel = await resolveCliJar(nopDir);
  const bytes = await readFile(path.join(nopDir, rel));
  return { path: rel, sha256: createHash('sha256').update(bytes).digest('hex') };
}

// WI12: resolve the quarkus nop-cli runner jar (highest sorted
// nop-cli-*.jar, sources/original excluded — same discipline as
// resolveCliJar).
export async function resolveNopCliJar(nopDir, readdirImpl = undefined) {
  const { readdir } = await import('fs/promises');
  const rd = readdirImpl || readdir;
  let names;
  try {
    names = await rd(path.join(nopDir, NOP_CLI_JAR_GLOB_DIR));
  } catch {
    throw notRun(
      'host-unavailable',
      `nop-cli target directory missing under ${nopDir} (build the quarkus nop-cli jar first)`,
    );
  }
  const jars = names
    .filter((n) => n.startsWith('nop-cli-') && n.endsWith('.jar'))
    .filter((n) => !n.includes('-sources') && !n.startsWith('original-'));
  if (jars.length === 0) {
    throw notRun('host-unavailable', `no nop-cli-*.jar in ${NOP_CLI_JAR_GLOB_DIR} under ${nopDir}`);
  }
  return path.join(NOP_CLI_JAR_GLOB_DIR, jars.sort()[jars.length - 1]);
}

export async function nopCliJarPin(nopDir) {
  const rel = await resolveNopCliJar(nopDir);
  const bytes = await readFile(path.join(nopDir, rel));
  return { path: rel, sha256: createHash('sha256').update(bytes).digest('hex') };
}

// WI12: first deterministic exception line from combined command output
// (`<fqcn>(Exception|Error): <message>` at line start). Log-timestamped /
// absolute-path-carrying lines (quarkus error logger, NopException dumps)
// never match the line-anchored shape, so the captured message stays
// machine-independent.
export function parseErrorMessage(combinedOutput) {
  for (const line of combinedOutput.split('\n')) {
    const m = /^([\w.$]+(?:Exception|Error): .+)$/.exec(line.trim());
    if (m) return m[1];
  }
  return null;
}

// Parse the deterministic subset of `validate` stdout. `workPrefix` is the
// work-root-relative path prefix to strip from reported file paths.
export function parseValidateOutput(stdout, exitCode, workPrefix) {
  const files = [];
  let summary = null;
  const seen = new Set();
  for (const rawLine of stdout.split('\n')) {
    const line = rawLine.trim();
    const marker = /^\[(OK|FAIL|ERROR)\]\s+(.+)$/.exec(line);
    if (marker) {
      let file = marker[2].trim();
      if (workPrefix && file.startsWith(workPrefix)) file = file.slice(workPrefix.length);
      if (!seen.has(file)) {
        seen.add(file);
        files.push({ file, status: marker[1] });
      }
      continue;
    }
    const sum = /^Validation completed:\s+(.+)$/.exec(line);
    if (sum) summary = sum[1].trim();
  }
  return { exitCode, files, summary };
}

// Extract the deterministic `errorCode=<token>` occurrences from combined
// command output. Nop error envelopes print `errorCode=nop.err.*` with a
// `,`/`}`/whitespace terminator; ordering follows first occurrence.
export function parseErrorCodes(combinedOutput) {
  const codes = [];
  const seen = new Set();
  const re = /errorCode=([^,}\s]+)/g;
  let m;
  while ((m = re.exec(combinedOutput)) !== null) {
    const code = m[1];
    if (!seen.has(code)) {
      seen.add(code);
      codes.push(code);
    }
  }
  return codes;
}

// F-1 (WI17 audit): nopDir is resolved to an ABSOLUTE path once at driver
// entry. Every derived path (work root, -o output, -jar oracle, -D VFS
// override, H2 file URL, gen-migration -f) is built from this absolute form,
// so a RELATIVE --nop-dir (the repo-relative shape recorded in the inventory)
// behaves identically to an absolute one: the CLI child resolves `cwd:
// nopDir`, and any work-root-relative argument the child resolves against its
// own cwd is passed in absolute form — caller-cwd independent. The recorded
// oracle pin (cliJar.path) keeps the nopDir-relative form, and the structured
// outputs keep stripping the work-root prefix, so recorded shapes are
// unchanged.
export function createCliDriver({ nopDir, javaBin = 'java', execFileImpl = execFile } = {}) {
  const absNopDir = path.resolve(nopDir);
  return {
    async runStep({ caseDir, step, caseId }) {
      if (step.action === 'xpl.render') {
        return runGenStep({ nopDir: absNopDir, javaBin, execFileImpl, caseDir, step, caseId });
      }
      if (step.action === 'cli.migrate.h2') {
        return runMigrateH2Step({ nopDir: absNopDir, javaBin, execFileImpl, caseDir, step, caseId });
      }
      if (step.action === 'cli.convert' || step.action === 'cli.genmigration') {
        return runConvertStep({ nopDir: absNopDir, javaBin, execFileImpl, caseDir, step, caseId });
      }
      const jar = path.join(absNopDir, await resolveCliJar(absNopDir));
      const inputFiles = (step.input.params && step.input.params.files) || [step.input.entry];
      if (!Array.isArray(inputFiles) || inputFiles.length === 0 || inputFiles.includes(undefined)) {
        throw new Error(`step '${step.id}': cli driver needs input.entry / params.files`);
      }
      const safeId = safeCaseDirName(caseId);
      const workRoot = path.join(nopDir, WORK_ROOT_REL, safeId);
      // input.entry / params.files are relative to the case's input root
      // (owner §4: input.root); recorded file paths keep the root-relative form.
      const inputRoot = path.join(caseDir, step.input.root || 'input');
      const copyBytes = [];
      for (const rel of inputFiles) {
        const src = path.join(inputRoot, rel);
        try {
          copyBytes.push({ rel, bytes: await readFile(src) });
        } catch (e) {
          throw new Error(`step '${step.id}': cannot read input file '${rel}': ${e.message}`);
        }
      }
      // copy inputs into the gitignored work root, preserving case-relative paths
      const copied = [];
      try {
        for (const { rel, bytes } of copyBytes) {
          const dest = path.join(workRoot, rel);
          await mkdir(path.dirname(dest), { recursive: true });
          await writeFile(dest, bytes);
          copied.push(dest);
        }
        const workRelPaths = inputFiles.map((rel) => path.join(WORK_ROOT_REL, safeId, rel));
        const verbose =
          step.input.params && step.input.params.verbose === true ? ['-v'] : [];
        const args = ['-jar', jar, 'validate', ...workRelPaths, ...verbose];
        let stdout = '';
        let exitCode = 0;
        try {
          const r = await execFileImpl(javaBin, args, { cwd: absNopDir, maxBuffer: 64 * 1024 * 1024 });
          stdout = r.stdout || '';
        } catch (e) {
          // nonzero exit: capture what was printed, keep the real exit code
          stdout = (e.stdout || '') + (e.stderr || '');
          exitCode = typeof e.code === 'number' ? e.code : 1;
        }
        const workPrefix = `${WORK_ROOT_REL}/${safeId}/`;
        const parsed = parseValidateOutput(stdout, exitCode, workPrefix);
        if (parsed.files.length === 0 || parsed.summary === null) {
          throw new Error(
            `step '${step.id}': nop-kernel-cli validate output had no parsable result lines ` +
              `(exitCode=${exitCode}); structured output would be non-evaluable`,
          );
        }
        return parsed;
      } finally {
        await rm(workRoot, { recursive: true, force: true });
      }
    },
  };
}

// `xpl.render` step implementation (drivers/dsl/xpl.md §b). Everything runs
// inside the gitignored work root; the work root itself doubles as the VFS
// override dir so case templates resolve at '/'-rooted VFS paths.
async function runGenStep({ nopDir, javaBin, execFileImpl, caseDir, step, caseId }) {
  const jar = await resolveCliJar(nopDir);
  const params = step.input.params || {};
  const inputFiles = params.files || [step.input.entry];
  if (!Array.isArray(inputFiles) || inputFiles.length === 0 || inputFiles.includes(undefined)) {
    throw new Error(`step '${step.id}': cli driver needs input.entry / params.files`);
  }
  if (typeof params.template !== 'string' || !params.template.includes('=')) {
    throw new Error(`step '${step.id}': xpl.render needs params.template '<name>=/<dir>'`);
  }
  const safeId = safeCaseDirName(caseId);
  const workRoot = path.join(nopDir, WORK_ROOT_REL, safeId);
  const outputDir = path.join(workRoot, 'output');
  const inputRoot = path.join(caseDir, step.input.root || 'input');
  try {
    for (const rel of inputFiles) {
      const src = path.join(inputRoot, rel);
      let bytes;
      try {
        bytes = await readFile(src);
      } catch (e) {
        throw new Error(`step '${step.id}': cannot read input file '${rel}': ${e.message}`);
      }
      const dest = path.join(workRoot, rel);
      await mkdir(path.dirname(dest), { recursive: true });
      await writeFile(dest, bytes);
    }
    const modelRel = path.join(WORK_ROOT_REL, safeId, step.input.entry);
    const args = [
      `-Dnop.core.resource.dir-override-vfs=${workRoot}`,
      '-jar',
      jar,
      'gen',
      modelRel,
      '-t',
      params.template,
      '-o',
      outputDir,
      '-F',
    ];
    if (params.input !== undefined && params.input !== null) {
      args.push('-i', JSON.stringify(params.input));
    }
    const pairs = params.pairs || {};
    for (const key of Object.keys(pairs).sort()) {
      args.push(`-P${key}=${pairs[key]}`);
    }
    let combined = '';
    let exitCode = 0;
    try {
      const r = await execFileImpl(javaBin, args, { cwd: nopDir, maxBuffer: 64 * 1024 * 1024 });
      combined = (r.stdout || '') + (r.stderr || '');
    } catch (e) {
      combined = (e.stdout || '') + (e.stderr || '');
      exitCode = typeof e.code === 'number' ? e.code : 1;
    }
    const outputs = [];
    const outFiles = (await walkFiles(outputDir)).sort();
    for (const abs of outFiles) {
      const rel = path.relative(outputDir, abs).split(path.sep).join('/');
      const bytes = await readFile(abs);
      const text = bytes.includes(0) ? null : bytes.toString('utf8');
      outputs.push({
        file: rel,
        sha256: createHash('sha256').update(bytes).digest('hex'),
        text,
      });
    }
    return { exitCode, errorCodes: parseErrorCodes(combined), outputs };
  } finally {
    await rm(workRoot, { recursive: true, force: true });
  }
}

// WI12 `cli.convert` / `cli.genmigration` step implementation (driver
// contracts drivers/cli/convert.md and drivers/cli/db-migration.md §b).
// Everything runs inside the gitignored work root; inputs are copied
// byte-for-byte and cleaned up afterwards. cli.convert uses the kernel-cli
// jar (registered multi-loader model types: record-mappings xml/yaml,
// dict xml/yaml); cli.genmigration uses the quarkus nop-cli jar (the only
// channel exposing db-migration tooling). Structured output:
// { exitCode, errorMessage, errorCodes, outputs: [{file, sha256, text}...] }
// where outputs captures every work-root file that is NOT a copied case
// input (i.e. the produced artifact(s)), sorted by relative path.
// WI14 `cli.migrate.h2` step implementation (driver contract
// drivers/cli/db-migration.md §b migrate channel). One deterministic chain
// against a scratch H2 file DB inside the gitignored work root:
// 1. gen-migration empty.orm -> baseline   -> migrations/<version-base>.migration.xml
// 2. gen-migration baseline -> model       -> migrations/<version>.migration.xml
// 3. db-migration migrate --locations /migrations against the H2 file DB
//    (-Dnop.db.migration.enabled=true, VFS override = work root, datasource =
//    work-root H2 file; the quarkus nop-cli jar carries the H2 driver and the
//    booted VFS context so dict/xdef/xmeta reference closure resolves)
// 4. normalized schema projection: org.h2.tools.Shell (same uber jar) dumps
//    INFORMATION_SCHEMA columns + PK constraints of the PUBLIC schema
//    (migration-ledger tables NOP_DB_MIGRATION% excluded); footer "(N rows,
//    N ms)" lines are stripped — machine-independent normalized projection.
// Structured output: { exitCode, errorMessage, errorCodes,
// outputs: [{file, sha256, text}...] } — outputs carry both migration files
// and the schema projection, sorted by relative path.
const EMPTY_ORM_XML =
  '<?xml version="1.0" encoding="UTF-8" ?>\n' +
  '<orm x:schema="/nop/schema/orm/orm.xdef" xmlns:x="/nop/schema/xdsl.xdef" />\n';

async function runMigrateH2Step({ nopDir, javaBin, execFileImpl, caseDir, step, caseId }) {
  const jarAbs = path.join(nopDir, await resolveNopCliJar(nopDir));
  const params = step.input.params || {};
  for (const key of ['empty', 'baseline', 'model', 'version']) {
    const v = params[key];
    if (typeof v !== 'string' || v.length === 0) {
      throw new Error(`step '${step.id}': cli.migrate.h2 needs params.${key}`);
    }
  }
  let inputFiles = params.files;
  if (!Array.isArray(inputFiles) || inputFiles.length === 0) {
    inputFiles = [params.empty, params.baseline, params.model];
  }
  for (const key of ['empty', 'baseline', 'model']) {
    if (!inputFiles.includes(params[key])) {
      throw new Error(
        `step '${step.id}': params.${key} '${params[key]}' must be one of the copied input files`,
      );
    }
  }
  const safeId = safeCaseDirName(caseId);
  const workRoot = path.join(nopDir, WORK_ROOT_REL, safeId);
  const inputRoot = path.join(caseDir, step.input.root || 'input');
  const migrationsDir = path.join(workRoot, 'migrations');
  const copiedRels = new Set();
  try {
    for (const rel of inputFiles) {
      const src = path.join(inputRoot, rel);
      let bytes;
      try {
        bytes = await readFile(src);
      } catch (e) {
        throw new Error(`step '${step.id}': cannot read input file '${rel}': ${e.message}`);
      }
      const dest = path.join(workRoot, rel);
      await mkdir(path.dirname(dest), { recursive: true });
      await writeFile(dest, bytes);
      copiedRels.add(rel.split(path.sep).join('/'));
    }
    await mkdir(migrationsDir, { recursive: true });
    const workRel = (rel) => path.join(WORK_ROOT_REL, safeId, rel);
    const runJava = async (args) => {
      let combined = '';
      let exitCode = 0;
      try {
        const r = await execFileImpl(javaBin, args, { cwd: nopDir, maxBuffer: 64 * 1024 * 1024 });
        combined = (r.stdout || '') + (r.stderr || '');
      } catch (e) {
        combined = (e.stdout || '') + (e.stderr || '');
        exitCode = typeof e.code === 'number' ? e.code : 1;
      }
      return { combined, exitCode };
    };
    // Base-version derivation (WI14): the first dotted segment of
    // params.version (e.g. 'wi14-0.6.0' -> 'wi14'). MigrationVersionComparator
    // treats a version prefix as strictly smaller than its extensions, so the
    // baseline migration always orders before the delta migration.
    const baseVersion = params.version.split(/[.-]/)[0] || `${params.version}-base`;
    const genArgs = (fromRel, toRel, version, outFile) => [
      '-jar',
      jarAbs,
      'gen-migration',
      '-o',
      workRel(fromRel),
      '-n',
      workRel(toRel),
      '-v',
      version,
      '-f',
      outFile,
    ];
    const v1File = path.join(migrationsDir, `${baseVersion}.migration.xml`);
    const v2File = path.join(migrationsDir, `${params.version}.migration.xml`);
    const gen1 = await runJava(genArgs(params.empty, params.baseline, baseVersion, v1File));
    const gen2 = await runJava(genArgs(params.baseline, params.model, params.version, v2File));
    const dbUrl = `jdbc:h2:file:${workRoot}/db`;
    const migrate = await runJava([
      '-Dnop.db.migration.enabled=true',
      `-Dnop.core.resource.dir-override-vfs=${workRoot}`,
      `-Dnop.datasource.jdbc-url=${dbUrl}`,
      '-jar',
      jarAbs,
      'db-migration',
      'migrate',
      '--locations',
      '/migrations',
      '--query-space',
      'default',
    ]);
    const combined = `${gen1.combined}\n${gen2.combined}\n${migrate.combined}`;
    const exitCode =
      migrate.exitCode !== 0 ? migrate.exitCode : gen1.exitCode !== 0 ? gen1.exitCode : gen2.exitCode;
    // normalized schema projection (public schema, ledger excluded, footer stripped)
    const projectionSql =
      "select table_name, column_name, ordinal_position, is_nullable, data_type, character_maximum_length" +
      " from information_schema.columns where table_schema='PUBLIC' and table_name not like 'NOP_DB_MIGRATION%'" +
      " order by table_name, ordinal_position";
    const constraintsSql =
      "select table_name, constraint_name, constraint_type" +
      " from information_schema.table_constraints where constraint_schema='PUBLIC'" +
      " and table_name not like 'NOP_DB_MIGRATION%'" +
      " order by table_name, constraint_name, constraint_type";
    let projection = '';
    for (const [label, sql] of [
      ['# columns', projectionSql],
      ['# primary-key / unique constraints', constraintsSql],
    ]) {
      const dump = await runJava([
        '-cp',
        jarAbs,
        'org.h2.tools.Shell',
        '-url',
        dbUrl,
        '-user',
        'sa',
        '-password',
        '',
        '-sql',
        sql,
      ]);
      const normalized = dump.combined
        .split('\n')
        .filter((line) => !/^\(\d+ rows?, .*ms\)\s*$/.test(line.trim()))
        .map((line) => line.replace(/\s+$/, ''))
        .join('\n')
        .replace(/\n+$/, '\n');
      projection += `${label}\n${normalized}`;
    }
    const outputs = [];
    const allFiles = (await walkFiles(workRoot)).sort();
    for (const abs of allFiles) {
      const rel = path.relative(workRoot, abs).split(path.sep).join('/');
      // the scratch H2 database files are engine bookkeeping with
      // non-deterministic bytes — never part of the frozen oracle
      if (copiedRels.has(rel) || rel === 'db.mv.db' || rel === 'db.trace.db') continue;
      const bytes = await readFile(abs);
      const text = bytes.includes(0) ? null : bytes.toString('utf8');
      outputs.push({
        file: rel,
        sha256: createHash('sha256').update(bytes).digest('hex'),
        text,
      });
    }
    outputs.push({
      file: 'schema.txt',
      sha256: createHash('sha256').update(projection, 'utf8').digest('hex'),
      text: projection,
    });
    outputs.sort((a, b) => (a.file < b.file ? -1 : 1));
    return {
      exitCode,
      errorMessage: parseErrorMessage(combined),
      errorCodes: parseErrorCodes(combined),
      outputs,
    };
  } finally {
    await rm(workRoot, { recursive: true, force: true });
  }
}

async function runConvertStep({ nopDir, javaBin, execFileImpl, caseDir, step, caseId }) {
  const isMigration = step.action === 'cli.genmigration';
  const jar = isMigration
    ? path.join(nopDir, await resolveNopCliJar(nopDir))
    : path.join(nopDir, await resolveCliJar(nopDir));
  const params = step.input.params || {};
  let inputFiles = params.files;
  if (!Array.isArray(inputFiles) || inputFiles.length === 0) {
    inputFiles = isMigration ? [params.old, params.new] : [step.input.entry];
  }
  if (!Array.isArray(inputFiles) || inputFiles.length === 0 || inputFiles.includes(undefined)) {
    throw new Error(`step '${step.id}': ${step.action} needs input.entry / params.files`);
  }
  if (isMigration) {
    // validate the diff endpoints BEFORE any work-root write
    if (typeof params.old !== 'string' || typeof params.new !== 'string') {
      throw new Error(`step '${step.id}': cli.genmigration needs params.old and params.new`);
    }
    if (typeof params.version !== 'string' || params.version.length === 0) {
      throw new Error(`step '${step.id}': cli.genmigration needs params.version (deterministic pin)`);
    }
    for (const key of ['old', 'new']) {
      if (!inputFiles.includes(params[key])) {
        throw new Error(
          `step '${step.id}': params.${key} '${params[key]}' must be one of the copied input files`,
        );
      }
    }
  }
  const safeId = safeCaseDirName(caseId);
  const workRoot = path.join(nopDir, WORK_ROOT_REL, safeId);
  const inputRoot = path.join(caseDir, step.input.root || 'input');
  const copiedRels = new Set();
  try {
    for (const rel of inputFiles) {
      const src = path.join(inputRoot, rel);
      let bytes;
      try {
        bytes = await readFile(src);
      } catch (e) {
        throw new Error(`step '${step.id}': cannot read input file '${rel}': ${e.message}`);
      }
      const dest = path.join(workRoot, rel);
      await mkdir(path.dirname(dest), { recursive: true });
      await writeFile(dest, bytes);
      copiedRels.add(rel.split(path.sep).join('/'));
    }
    const workRel = (rel) => path.join(WORK_ROOT_REL, safeId, rel);
    let args;
    if (isMigration) {
      args = [
        '-jar',
        jar,
        'gen-migration',
        '-o',
        workRel(params.old),
        '-n',
        workRel(params.new),
        '-v',
        params.version,
        '-f',
        path.join(workRoot, 'migration.xml'),
      ];
    } else {
      if (typeof params.to !== 'string' || params.to.length === 0) {
        throw new Error(`step '${step.id}': cli.convert needs params.to (work-root output file name)`);
      }
      if (!copiedRels.has(step.input.entry)) {
        throw new Error(
          `step '${step.id}': input.entry '${step.input.entry}' must be one of the copied input files`,
        );
      }
      args = ['-jar', jar, 'convert', workRel(step.input.entry), '-o', path.join(workRoot, params.to)];
    }
    let combined = '';
    let exitCode = 0;
    try {
      const r = await execFileImpl(javaBin, args, { cwd: nopDir, maxBuffer: 64 * 1024 * 1024 });
      combined = (r.stdout || '') + (r.stderr || '');
    } catch (e) {
      combined = (e.stdout || '') + (e.stderr || '');
      exitCode = typeof e.code === 'number' ? e.code : 1;
    }
    const outputs = [];
    const allFiles = (await walkFiles(workRoot)).sort();
    for (const abs of allFiles) {
      const rel = path.relative(workRoot, abs).split(path.sep).join('/');
      if (copiedRels.has(rel)) continue;
      const bytes = await readFile(abs);
      const text = bytes.includes(0) ? null : bytes.toString('utf8');
      outputs.push({
        file: rel,
        sha256: createHash('sha256').update(bytes).digest('hex'),
        text,
      });
    }
    return {
      exitCode,
      errorMessage: parseErrorMessage(combined),
      errorCodes: parseErrorCodes(combined),
      outputs,
    };
  } finally {
    await rm(workRoot, { recursive: true, force: true });
  }
}

async function walkFiles(dir) {
  const acc = [];
  let entries;
  try {
    entries = await readdir(dir, { withFileTypes: true });
  } catch {
    return acc;
  }
  for (const e of entries) {
    const full = path.join(dir, e.name);
    if (e.isDirectory()) acc.push(...(await walkFiles(full)));
    else if (e.isFile()) acc.push(full);
  }
  return acc;
}
