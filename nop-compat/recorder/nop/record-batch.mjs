#!/usr/bin/env node
// record-batch.mjs — WI14 batch record over a case filter (owner §6 record
// mode: candidates go to staging only, never into the active suite).
//
// Usage:
//   node nop-compat/recorder/nop/record-batch.mjs --suite <suiteDir>
//        --filter <caseIdPrefix> --driver cli [--out <stagingDir>] [--nop-dir d]
//        [--action <stepAction>] [--limit N]
//
// Records every registered case whose id starts with --filter and whose first
// step action equals --action. Per-case record-meta mirrors record.mjs
// (nopCommit + suiteDigest + input pins + nop-cli jar pin). Mechanical WI14
// cases get an automated semantic projection check in the batch summary
// (success shapes must contain a migration.xml with a changeset); the
// maintainer review obligation stays per §6.
import process from 'process';
import path from 'path';
import { writeFile } from 'fs/promises';
import { execFile } from 'child_process';
import { promisify } from 'util';
import {
  loadAllCases,
  recordCase,
  writeStaging,
  nopCommit,
  suiteDigest,
  sha256File,
} from './core.mjs';
import { createCliDriver, cliJarPin, nopCliJarPin } from './driver-cli.mjs';

const execFileImpl = promisify(execFile);

function argOf(argv, key) {
  const i = argv.indexOf(`--${key}`);
  return i >= 0 ? argv[i + 1] : null;
}

async function main() {
  const argv = process.argv.slice(2);
  const suite = argOf(argv, 'suite');
  const filter = argOf(argv, 'filter') || 'cli:db-migration#orm-';
  const driverName = argOf(argv, 'driver') || 'cli';
  const action = argOf(argv, 'action');
  const nopDir = argOf(argv, 'nop-dir') || '/Volumes/data2/app/nop-entropy-wt/nop-entropy-master';
  const out = argOf(argv, 'out') || 'nop-compat/recorder/nop/staging';
  const limit = argOf(argv, 'limit') ? Number(argOf(argv, 'limit')) : Infinity;
  const idsFile = argOf(argv, 'ids-file');
  if (!suite) {
    process.stderr.write('record-batch: missing --suite\n');
    process.exit(1);
  }
  let idSet = null;
  if (idsFile) {
    const { readFile } = await import('fs/promises');
    idSet = new Set((await readFile(idsFile, 'utf8')).split('\n').map((s) => s.trim()).filter(Boolean));
  }
  const caseInfos = (await loadAllCases(suite)).filter(
    (info) =>
      (!idSet || idSet.has(info.manifest.id)) &&
      info.manifest.id.startsWith(filter) &&
      info.manifest.surface === 'cli' &&
      (action === null || info.manifest.steps[0].action === action),
  );
  if (caseInfos.length === 0) {
    process.stderr.write(`record-batch: no cases match filter '${filter}'\n`);
    process.exit(1);
  }
  const commit = await nopCommit(nopDir, execFileImpl);
  const digest = await suiteDigest(suite);
  const jarPin = await cliJarPin(nopDir);
  const nopJarPin = await nopCliJarPin(nopDir);
  const driver = createCliDriver({ nopDir });
  const context = { nopDir };
  let ok = 0;
  const failures = [];
  const projections = [];
  let done = 0;
  for (const info of caseInfos) {
    if (done >= limit) break;
    done += 1;
    try {
      const expectedFiles = await recordCase(info, driver, context);
      const inputRels = [];
      for (const step of info.manifest.steps) {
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
        inputs.push({ path: rel, sha256: await sha256File(path.join(info.caseDir, rel)) });
      }
      const meta = {
        schema: 'nop-compat-record-meta/1',
        caseId: info.manifest.id,
        driver: driverName,
        nopDir,
        nopCommit: commit,
        suiteDigest: digest,
        inputs,
        cliJar: jarPin,
        nopCliJar: nopJarPin,
        profile: { login: null, excludePointers: [] },
        baseUrl: null,
        command:
          'java -jar <nopDir>/nop-runner/nop-cli/target/nop-cli-*.jar gen-migration ... (cwd=<nopDir>)',
        configGroup: null,
        endpoint: null,
        timestampSource: 'fixed',
        recordedAt: new Date().toISOString(),
        note:
          'WI14 mechanical batch record; expected outputs are deterministic and contain no wall-clock data',
      };
      const dir = await writeStaging(out, info.manifest.id, expectedFiles, meta);
      // automated semantic projection check: success shape must carry a
      // migration.xml whose text contains a changeset element.
      const resultText = expectedFiles.map((f) => f.text).join('\n');
      let result;
      let projection = 'unparsed';
      try {
        result = JSON.parse(resultText);
        if (result.exitCode === 0) {
          const migration = (result.outputs || []).find((o) => o.file === 'migration.xml');
          projection =
            migration && typeof migration.text === 'string' && migration.text.includes('<changeset>')
              ? 'ok'
              : 'missing-changeset';
        } else {
          projection = `deterministic-load-failure exit=${result.exitCode}`;
        }
      } catch {
        projection = 'unparsable-result';
      }
      projections.push({ id: info.manifest.id, projection });
      if (projection === 'ok' || projection.startsWith('deterministic-load-failure')) ok += 1;
      else failures.push(info.manifest.id);
      await writeFile(
        path.join(dir, 'record-summary.txt'),
        [
          `case: ${info.manifest.id}`,
          `driver: ${driverName}`,
          `nopCommit: ${commit}`,
          `suiteDigest: ${digest}`,
          `nopCliJar: ${nopJarPin.path} sha256=${nopJarPin.sha256}`,
          `projection: ${projection}`,
          `files: ${expectedFiles.map((f) => `expected/${f.fileName}`).join(', ')}`,
          '',
        ].join('\n'),
        'utf8',
      );
      process.stdout.write(`recorded ${info.manifest.id} (${projection})\n`);
    } catch (e) {
      failures.push(`${info.manifest.id}: ${e.message}`);
      process.stdout.write(`FAILED ${info.manifest.id}: ${e.message}\n`);
    }
  }
  const census = {};
  for (const p of projections) census[p.projection] = (census[p.projection] || 0) + 1;
  process.stdout.write(
    `\nrecord-batch: total=${projections.length} okOrDeterministic=${ok} anomalies=${failures.length}\n`,
  );
  for (const [k, v] of Object.entries(census).sort()) process.stdout.write(`  ${k}: ${v}\n`);
  process.exit(failures.length > 0 ? 1 : 0);
}

main().catch((e) => {
  process.stderr.write(`record-batch: ${e.message}\n`);
  process.exit(1);
});
