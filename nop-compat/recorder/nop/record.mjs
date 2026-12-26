#!/usr/bin/env node
// record.mjs — incubation Nop reference recorder, record mode (owner doc
// docs/architecture/nop-compat-suite.md §2/§6).
//
// Usage:
//   node nop-compat/recorder/nop/record.mjs --suite <suiteDir> --case <caseId>
//        --driver <http|cli> --out <stagingDir> [--base-url u] [--nop-dir d]
//
// Reads the registered case's input/, drives the fixed Nop reference through
// the selected driver channel and writes candidate expected files plus
// record-meta.json into <stagingDir>/<safe-case-id>/ — NEVER into the active
// suite. The candidate must pass human/independent semantic review before it
// is copied into suite/cases/.../expected/ (README procedure, owner §6).
//
// Exit codes: 0 record produced candidates; 1 usage/record failure;
// 2 prerequisites missing (host down / cli jar absent) — not-run.

import { pathExists } from './fs-util.mjs';
import path from 'path';
import process from 'process';
import { execFile } from 'child_process';
import { promisify } from 'util';
import { writeFile } from 'fs/promises';
import {
  usageError,
  loadCase,
  readJsonFile,
  recordCase,
  writeStaging,
  nopCommit,
  NOP_DIR_DEFAULT,
  BASE_URL_DEFAULT,
  SURFACE_DRIVER,
} from './core.mjs';
import { createHttpDriver } from './driver-http.mjs';
import { createCliDriver } from './driver-cli.mjs';

const execFileImpl = promisify(execFile);

function parseArgs(argv) {
  const args = {
    suite: null,
    case: null,
    driver: null,
    out: null,
    'base-url': BASE_URL_DEFAULT,
    'nop-dir': NOP_DIR_DEFAULT,
  };
  for (let i = 0; i < argv.length; i += 1) {
    const a = argv[i];
    if (!a.startsWith('--')) throw usageError(`unexpected argument '${a}'`);
    const key = a.slice(2);
    if (!(key in args)) throw usageError(`unknown option '--${key}'`);
    if (key === 'driver' && argv[i + 1] && !argv[i + 1].startsWith('--')) {
      args[key] = argv[i + 1];
      i += 1;
      continue;
    }
    if (argv[i + 1] && !argv[i + 1].startsWith('--')) {
      args[key] = argv[i + 1];
      i += 1;
    } else {
      throw usageError(`option '--${key}' needs a value`);
    }
  }
  for (const k of ['suite', 'case', 'driver', 'out']) {
    if (!args[k]) throw usageError(`missing required option '--${k}'`);
  }
  if (args.driver !== 'http' && args.driver !== 'cli') {
    throw usageError(`--driver must be http|cli, got '${args.driver}'`);
  }
  return args;
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  if (!(await pathExists(args.suite))) {
    throw usageError(`suite directory not found: ${args.suite}`);
  }
  const caseInfo = await loadCase(args.suite, args.case);
  const expectedDriver = SURFACE_DRIVER[caseInfo.manifest.surface];
  if (expectedDriver && expectedDriver !== args.driver) {
    throw usageError(
      `case surface '${caseInfo.manifest.surface}' routes to the '${expectedDriver}' driver, ` +
        `but --driver '${args.driver}' was requested`,
    );
  }
  const context = { baseUrl: args['base-url'], nopDir: args['nop-dir'] };
  const driver =
    args.driver === 'http'
      ? createHttpDriver({ baseUrl: args['base-url'] })
      : createCliDriver({ nopDir: args['nop-dir'] });

  const expectedFiles = await recordCase(caseInfo, driver, context);
  const firstInput = caseInfo.manifest.steps[0].input;
  const envelopeRel = firstInput.entry || 'request.json';
  let endpoint = null;
  if (args.driver === 'http') {
    endpoint = String(
      (await readJsonFile(path.join(caseInfo.caseDir, firstInput.root || 'input', envelopeRel)))
        .path || envelopeRel,
    );
  }
  const commit = await nopCommit(args['nop-dir'], execFileImpl);
  const meta = {
    schema: 'nop-compat-record-meta/1',
    caseId: args.case,
    driver: args.driver,
    nopDir: args['nop-dir'],
    nopCommit: commit,
    baseUrl: args.driver === 'http' ? args['base-url'] : null,
    command:
      args.driver === 'cli'
        ? `java -jar <nopDir>/nop-kernel/nop-kernel-cli/target/nop-kernel-cli-*.jar validate <inputs> (cwd=<nopDir>)`
        : null,
    endpoint,
    timestampSource: 'fixed',
    recordedAt: new Date().toISOString(),
    note:
      'recordedAt is review metadata only; expected outputs are deterministic and contain no wall-clock data',
  };
  const dir = await writeStaging(args.out, args.case, expectedFiles, meta);
  await writeFile(
    path.join(dir, 'record-summary.txt'),
    [
      `case: ${args.case}`,
      `driver: ${args.driver}`,
      `nopCommit: ${commit}`,
      `files: ${expectedFiles.map((f) => `expected/${f.fileName}`).join(', ')}`,
      '',
      'Semantic review checklist (owner §6):',
      '- diff candidate expected against the recorded raw output shape',
      '- confirm no time-varying / environment-specific data leaked into the snapshot',
      '- confirm the declarative assertions still pin the business semantics',
      '- copy expected/*.json into the case directory only after review',
      '',
    ].join('\n'),
    'utf8',
  );
  process.stdout.write(
    `recorded ${args.case} (driver=${args.driver}, nopCommit=${commit.slice(0, 12)})\n` +
      `staging: ${dir}\n` +
      `candidate files: ${expectedFiles.map((f) => f.fileName).join(', ')}\n` +
      `next: semantic review, then copy expected/ into the active case (README §procedure)\n`,
  );
}

main().catch((e) => {
  if (e && e.usage) {
    process.stderr.write(`record.mjs: ${e.message}\n`);
    process.exit(1);
  }
  if (e && e.notRun) {
    process.stderr.write(`record.mjs: prerequisites missing (${e.reason}): ${e.detail || e.message}\n`);
    process.exit(2);
  }
  process.stderr.write(`record.mjs: ${e.message}\n`);
  process.exit(1);
});
