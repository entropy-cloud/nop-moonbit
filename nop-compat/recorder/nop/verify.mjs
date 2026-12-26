#!/usr/bin/env node
// verify.mjs — incubation Nop reference recorder, verify mode (owner doc
// docs/architecture/nop-compat-suite.md §2/§6/§7). STRICTLY READ-ONLY over
// the suite: reads input/, expected/ and assertions of every registered
// case, drives the fixed Nop reference through the surface's driver channel,
// compares with the runner's comparator/assertion semantics and writes a
// nop-compat-report/1 report (default stdout; --report <file> persists it).
//
// Usage:
//   node nop-compat/recorder/nop/verify.mjs --suite <suiteDir>
//        [--report <file>] [--base-url u] [--nop-dir d] [--staging dir]
//        [--case <caseId>]
//
// Exit codes: 0 report summary status is pass; 1 report summary is
// fail/error/not-run (not-run and error never count as passed, owner §7);
// 2 usage error.

import process from 'process';
import { writeFile, readFile } from 'fs/promises';
import path from 'path';
import { execFile } from 'child_process';
import { promisify } from 'util';
import {
  usageError,
  loadAllCases,
  loadCase,
  verifyCase,
  buildReport,
  suiteDigest,
  loadRecordMeta,
  cliJarPinMismatch,
  STAGING_DIR_DEFAULT,
  NOP_DIR_DEFAULT,
  BASE_URL_DEFAULT,
  SURFACE_DRIVER,
} from './core.mjs';
import { createHttpDriver } from './driver-http.mjs';
import { createCliDriver, cliJarPin } from './driver-cli.mjs';
import { pathExists } from './fs-util.mjs';

const execFileImpl = promisify(execFile);

function parseArgs(argv) {
  const args = {
    suite: null,
    report: null,
    'base-url': BASE_URL_DEFAULT,
    'nop-dir': NOP_DIR_DEFAULT,
    staging: STAGING_DIR_DEFAULT,
    case: null,
  };
  for (let i = 0; i < argv.length; i += 1) {
    const a = argv[i];
    if (!a.startsWith('--')) throw usageError(`unexpected argument '${a}'`);
    const key = a.slice(2);
    if (!(key in args)) throw usageError(`unknown option '--${key}'`);
    if (argv[i + 1] && !argv[i + 1].startsWith('--')) {
      args[key] = argv[i + 1];
      i += 1;
    } else {
      throw usageError(`option '--${key}' needs a value`);
    }
  }
  if (!args.suite) throw usageError("missing required option '--suite'");
  return args;
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  if (!(await pathExists(args.suite))) throw usageError(`suite directory not found: ${args.suite}`);
  const suitePath = args.suite;
  const contexts = {
    http: { baseUrl: args['base-url'], nopDir: args['nop-dir'] },
    cli: { baseUrl: args['base-url'], nopDir: args['nop-dir'] },
  };
  const drivers = {
    http: createHttpDriver({ baseUrl: args['base-url'] }),
    cli: createCliDriver({ nopDir: args['nop-dir'] }),
  };
  let caseInfos;
  let jarPin = null;
  if (args.case) {
    caseInfos = [await loadCase(suitePath, args.case)];
  } else {
    caseInfos = await loadAllCases(suitePath);
  }
  const results = [];
  for (const info of caseInfos) {
    const driverName = SURFACE_DRIVER[info.manifest.surface];
    if (!driverName) {
      results.push({
        id: info.manifest.id,
        status: 'error',
        detail: `recorder has no driver channel for surface '${info.manifest.surface}'`,
        steps: [],
      });
      continue;
    }
    // H-4 oracle trust check: when the staging record-meta pins a cli jar
    // (path + sha256), the CURRENTLY resolved jar must match it exactly —
    // otherwise the recorded expected and this run's actual come from
    // different oracles and the case is an `error`, never a silent verdict.
    if (driverName === 'cli') {
      const meta = await loadRecordMeta(args.staging, info.manifest.id);
      if (meta && meta.cliJar) {
        if (!jarPin) jarPin = await cliJarPin(args['nop-dir']);
        const mismatch = cliJarPinMismatch(meta, jarPin);
        if (mismatch) {
          results.push({ id: info.manifest.id, status: 'error', detail: mismatch, steps: [] });
          continue;
        }
      }
    }
    // verify is read-only: verifyCase only reads suite files and runs the driver
    const r = await verifyCase(info, drivers[driverName], contexts[driverName]);
    results.push(r);
  }
  // The report carries the suite.json digest as recorded; cross-check the
  // frozen digest algorithm so a stale suite.json is caught loudly.
  const computed = await suiteDigest(suitePath);
  const suite = JSON.parse(await readFile(path.join(suitePath, 'suite.json'), 'utf8'));
  const digestOk = computed === suite.suiteDigest;
  const report = buildReport(suite, results);
  const lines = results.map(
    (r) =>
      `  ${r.id}: ${r.status}${r.reason ? ` (${r.reason})` : ''}${
        r.detail ? ` — ${r.detail}` : ''
      }` +
      (r.steps && r.steps.length
        ? `\n${r.steps
            .map(
              (s) =>
                `    step ${s.id}: ${s.status}${s.reason ? ` (${s.reason})` : ''}${
                  s.detail ? ` — ${s.detail}` : ''
                }`,
            )
            .join('\n')}`
        : ''),
  );
  process.stdout.write(
    `nop-record-verify against suiteVersion ${suite.suiteVersion}` +
      ` (digest ${digestOk ? 'ok' : `MISMATCH recorded=${suite.suiteDigest} computed=${computed}`})\n` +
      `${lines.join('\n')}\n` +
      `summary: pass=${report.summary.pass} fail=${report.summary.fail} ` +
      `not-run=${report.summary['not-run']} error=${report.summary.error} ` +
      `=> ${report.summary.status}\n`,
  );
  const text = `${JSON.stringify(report, null, 2)}\n`;
  if (args.report) {
    await writeFile(args.report, text, 'utf8');
    process.stdout.write(`report written: ${args.report}\n`);
  } else {
    process.stdout.write(text);
  }
  if (!digestOk) {
    process.stderr.write(
      'verify.mjs: suiteDigest mismatch — run node nop-compat/tools/validate-suite.mjs before verifying\n',
    );
    process.exit(1);
  }
  process.exit(report.summary.status === 'pass' ? 0 : 1);
}

main().catch((e) => {
  if (e && e.usage) {
    process.stderr.write(`verify.mjs: ${e.message}\n`);
    process.exit(2);
  }
  process.stderr.write(`verify.mjs: ${e.message}\n`);
  process.exit(1);
});
