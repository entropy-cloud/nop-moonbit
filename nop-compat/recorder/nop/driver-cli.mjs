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

export function createCliDriver({ nopDir, javaBin = 'java', execFileImpl = execFile } = {}) {
  return {
    async runStep({ caseDir, step, caseId }) {
      if (step.action === 'xpl.render') {
        return runGenStep({ nopDir, javaBin, execFileImpl, caseDir, step, caseId });
      }
      const jar = await resolveCliJar(nopDir);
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
          const r = await execFileImpl(javaBin, args, { cwd: nopDir, maxBuffer: 64 * 1024 * 1024 });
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
