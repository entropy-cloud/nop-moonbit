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
  suiteDigest,
  sha256File,
  assertOutOutsideSuite,
  safeCaseDirName,
  loginProfileOf,
  excludePointersOf,
  configProfileOf,
  NOP_DIR_DEFAULT,
  BASE_URL_DEFAULT,
  SURFACE_DRIVER,
} from './core.mjs';
import { createHttpDriver } from './driver-http.mjs';
import { createCliDriver, cliJarPin, nopCliJarPin } from './driver-cli.mjs';
import { createConfigDriver, bootCommandOf, BASE_PORT } from './driver-config.mjs';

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
  if (args.driver !== 'http' && args.driver !== 'cli' && args.driver !== 'config') {
    throw usageError(`--driver must be http|cli|config, got '${args.driver}'`);
  }
  return args;
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  if (!(await pathExists(args.suite))) {
    throw usageError(`suite directory not found: ${args.suite}`);
  }
  // H-6 pre-check BEFORE any write: candidates must never land inside the
  // active suite (a late digest mismatch is not a substitute for refusal).
  assertOutOutsideSuite(args.out, args.suite);
  const caseInfo = await loadCase(args.suite, args.case);
  const expectedDriver = SURFACE_DRIVER[caseInfo.manifest.surface];
  if (expectedDriver && expectedDriver !== args.driver) {
    throw usageError(
      `case surface '${caseInfo.manifest.surface}' routes to the '${expectedDriver}' driver, ` +
        `but --driver '${args.driver}' was requested`,
    );
  }
  const context = { baseUrl: args['base-url'], nopDir: args['nop-dir'] };
  const configProfile = configProfileOf(caseInfo.manifest);
  if (args.driver === 'config' && !configProfile) {
    throw usageError(`case '${args.case}' does not declare profile.config — config driver requires it`);
  }
  const driver =
    args.driver === 'http'
      ? createHttpDriver({ baseUrl: args['base-url'] })
      : args.driver === 'cli'
        ? createCliDriver({ nopDir: args['nop-dir'] })
        : createConfigDriver({ nopDir: args['nop-dir'], baseUrl: args['base-url'] });

  // WI11 config driver: the record run owns its boot (one boot per group).
  const port = Number(new URL(args['base-url']).port) || BASE_PORT;
  const bootCommand = args.driver === 'config' ? bootCommandOf(configProfile, port) : null;
  if (args.driver === 'config') {
    await driver.bootGroup(configProfile);
  }

  const expectedFiles = await recordCase(caseInfo, driver, context);
  if (args.driver === 'config') {
    await driver.stopServer();
  }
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
  // H-3 pins: record-time suite digest + SHA-256 of every input file used,
  // so the staging→active human review can mechanically detect a stale
  // candidate after the suite or inputs evolve.
  const digest = await suiteDigest(args.suite);
  const inputRels = [];
  for (const step of caseInfo.manifest.steps) {
    const root = step.input.root || 'input';
    const rels = [
      step.input.entry || 'request.json',
      ...((step.input.params && step.input.params.files) || []),
    ];
    for (const rel of rels) {
      const p = path.join(root, rel).split(path.sep).join('/');
      if (!inputRels.includes(p)) inputRels.push(p);
    }
  }
  const inputs = [];
  for (const rel of inputRels) {
    inputs.push({ path: rel, sha256: await sha256File(path.join(caseInfo.caseDir, rel)) });
  }
  // H-4 oracle pin: the cli jar's identity beyond the git HEAD commit.
  const jarPin = args.driver === 'cli' ? await cliJarPin(args['nop-dir']) : null;
  // WI12 H-4: when any step travels on the quarkus nop-cli jar
  // (cli.genmigration channel), pin its identity separately from the
  // kernel-cli jar.
  const usesNopCli =
    args.driver === 'cli' &&
    caseInfo.manifest.steps.some((s) => s.action === 'cli.genmigration' || s.action === 'cli.migrate.h2');
  const nopJarPin = usesNopCli ? await nopCliJarPin(args['nop-dir']) : null;
  const login = loginProfileOf(caseInfo.manifest);
  const meta = {
    schema: 'nop-compat-record-meta/1',
    caseId: args.case,
    driver: args.driver,
    nopDir: args['nop-dir'],
    nopCommit: commit,
    suiteDigest: digest,
    inputs,
    cliJar: jarPin,
    nopCliJar: nopJarPin,
    profile: {
      login: login ? { endpoint: login.endpoint, userField: login.userField, passwordField: login.passwordField } : null,
      excludePointers: excludePointersOf(caseInfo.manifest),
    },
    baseUrl: args.driver === 'http' ? args['base-url'] : null,
    command:
      args.driver === 'cli'
        ? `java -jar <nopDir>/nop-kernel/nop-kernel-cli/target/nop-kernel-cli-*.jar validate <inputs> (cwd=<nopDir>)`
        : bootCommand,
    configGroup: configProfile ? configProfile.group : null,
    endpoint,
    timestampSource: 'fixed',
    recordedAt: new Date().toISOString(),
    note:
      'recordedAt is review metadata only; expected outputs are deterministic and contain no wall-clock data',
  };
  const overwrite = await pathExists(path.join(args.out, safeCaseDirName(args.case)));
  const dir = await writeStaging(args.out, args.case, expectedFiles, meta);
  await writeFile(
    path.join(dir, 'record-summary.txt'),
    [
      `case: ${args.case}`,
      `driver: ${args.driver}`,
      `nopCommit: ${commit}`,
      `suiteDigest: ${digest}`,
      jarPin ? `cliJar: ${jarPin.path} sha256=${jarPin.sha256}` : 'cliJar: n/a (http driver)',
      nopJarPin ? `nopCliJar: ${nopJarPin.path} sha256=${nopJarPin.sha256}` : null,
      `inputs: ${inputs.map((i) => `${i.path} sha256=${i.sha256.slice(0, 12)}…`).join(', ')}`,
      `overwroteExistingCandidate: ${overwrite}`,
      `files: ${expectedFiles.map((f) => `expected/${f.fileName}`).join(', ')}`,
      '',
      'Semantic review checklist (owner §6):',
      '- check meta.suiteDigest equals the CURRENT suite digest and meta.inputs sha256 values still match the input files (stale candidate detection)',
      login
        ? '- confirm the candidate contains NO accessToken/JWT material (profile.login token is runtime-only and excluded from candidates)'
        : '',
      excludePointersOf(caseInfo.manifest).length
        ? '- confirm profile.excludePointers entries are justified non-determinism removals (reasons documented in the case checks/README)'
        : '',
      jarPin ? '- check the cli jar bytes still hash to meta.cliJar.sha256 (rebuild => re-record)' : '',
      nopJarPin ? '- check the nop-cli jar bytes still hash to meta.nopCliJar.sha256 (rebuild => re-record)' : '',
      '- diff candidate expected against the recorded raw output shape',
      '- confirm no time-varying / environment-specific data leaked into the snapshot',
      '- confirm the declarative assertions still pin the business semantics',
      '- copy expected/*.json into the case directory only after review',
      '',
    ]
      .filter(Boolean)
      .join('\n'),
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
