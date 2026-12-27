// check-support-matrix.test.mjs — self-tests for the nop-compat support-matrix
// validator and the report↔matrix↔registry cross-check.
// Run: node --test nop-compat/tools/check-support-matrix.test.mjs
// Fixtures are built in temp directories; nothing is written into
// nop-compat/suite/ or nop-compat/runner/.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, mkdir, writeFile, rm } from 'fs/promises';
import { tmpdir } from 'os';
import path from 'path';
import { spawnSync } from 'child_process';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const CHECKER = path.join(__dirname, 'check-support-matrix.mjs');

function runChecker(suiteDir, matrixFile, extraArgs = []) {
  const result = spawnSync(
    process.execPath,
    [CHECKER, suiteDir, matrixFile, ...extraArgs],
    { encoding: 'utf8' },
  );
  return { status: result.status, stdout: result.stdout ?? '', stderr: result.stderr ?? '' };
}

async function writeTree(root, files) {
  for (const [rel, content] of Object.entries(files)) {
    const absolute = path.join(root, rel);
    await mkdir(path.dirname(absolute), { recursive: true });
    await writeFile(absolute, content);
  }
}

const GOOD_MATRIX = {
  schema: 'nop-compat-support-matrix/1',
  suiteVersion: '0.1.0',
  backends: {
    moonbit: {
      default: { status: 'not-run', reason: 'missing-capability', note: 'no executor' },
      surfaces: {
        dsl: { status: 'not-run', reason: 'missing-capability', note: 'needs DSL loader' },
      },
      caseOverrides: {},
    },
    'recorder-nop': {
      default: { status: 'pass', note: 'nop-record-verify all pass' },
      surfaces: {},
      caseOverrides: {},
    },
  },
};

async function makeFixture() {
  const dir = await mkdtemp(path.join(tmpdir(), 'check-matrix-test-'));
  await writeTree(dir, {
    'suite/suite.json': JSON.stringify({
      schema: 'nop-compat-suite/1',
      suiteVersion: '0.1.0',
      suiteDigest: 'a'.repeat(64),
      cases: [
        { id: 'dsl:xdef#basic', path: 'cases/dsl/xdef/basic' },
        { id: 'http:REST#get', path: 'cases/http/REST/get' },
      ],
    }),
    'matrix.json': JSON.stringify(GOOD_MATRIX),
  });
  return dir;
}

const GOOD_REPORT = {
  schema: 'nop-compat-report/1',
  suiteVersion: '0.1.0',
  suiteDigest: 'a'.repeat(64),
  results: [
    {
      id: 'dsl:xdef#basic',
      status: 'not-run',
      reason: 'missing-capability',
      steps: [{ id: 'run', status: 'not-run', reason: 'missing-capability' }],
    },
    {
      id: 'http:REST#get',
      status: 'not-run',
      reason: 'missing-capability',
      steps: [{ id: 'run', status: 'not-run', reason: 'missing-capability' }],
    },
  ],
  summary: { pass: 0, fail: 0, 'not-run': 2, error: 0, status: 'not-run' },
};

test('ok: valid matrix passes and coverage is complete', async () => {
  const dir = await makeFixture();
  try {
    const r = runChecker(path.join(dir, 'suite'), path.join(dir, 'matrix.json'));
    assert.equal(r.status, 0, r.stderr);
    assert.match(r.stdout, /coverage complete/);
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
});

test('reject: wrong schema, version mismatch, bad status vocabulary, pass-with-reason', async () => {
  const dir = await makeFixture();
  try {
    const negatives = [
      { ...GOOD_MATRIX, schema: 'nop-compat-support-matrix/2' },
      { ...GOOD_MATRIX, suiteVersion: '0.2.0' },
      {
        ...GOOD_MATRIX,
        backends: {
          moonbit: { default: { status: 'fail' } },
        },
      },
      {
        ...GOOD_MATRIX,
        backends: {
          moonbit: { default: { status: 'pass', reason: 'missing-capability' } },
        },
      },
      {
        ...GOOD_MATRIX,
        backends: {
          moonbit: { default: { status: 'not-run', reason: 'no-driver' } },
        },
      },
      {
        ...GOOD_MATRIX,
        backends: {
          moonbit: {
            default: { status: 'not-run', reason: 'missing-capability' },
            surfaces: { soap: { status: 'not-run', reason: 'missing-capability' } },
          },
        },
      },
      {
        ...GOOD_MATRIX,
        backends: {
          moonbit: {
            default: { status: 'not-run', reason: 'missing-capability' },
            caseOverrides: { 'dsl:xdef#ghost': { status: 'pass' } },
          },
        },
      },
    ];
    for (const [index, matrix] of negatives.entries()) {
      const file = path.join(dir, `bad-${index}.json`);
      await writeFile(file, JSON.stringify(matrix));
      const r = runChecker(path.join(dir, 'suite'), file);
      assert.equal(r.status, 1, `negative ${index} unexpectedly passed: ${r.stdout}`);
    }
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
});

test('report cross-check: good report passes; corrupted ones rejected', async () => {
  const dir = await makeFixture();
  try {
    const good = path.join(dir, 'good-report.json');
    await writeFile(good, JSON.stringify(GOOD_REPORT));
    const ok = runChecker(path.join(dir, 'suite'), path.join(dir, 'matrix.json'), [
      '--report',
      good,
    ]);
    assert.equal(ok.status, 0, ok.stderr);

    const negatives = [
      // tampered summary count
      {
        ...GOOD_REPORT,
        summary: { pass: 1, fail: 0, 'not-run': 1, error: 0, status: 'not-run' },
      },
      // wrong aggregate status
      {
        ...GOOD_REPORT,
        summary: { pass: 0, fail: 0, 'not-run': 2, error: 0, status: 'pass' },
      },
      // dropped result (coverage gap)
      {
        ...GOOD_REPORT,
        results: [GOOD_REPORT.results[0]],
        summary: { pass: 0, fail: 0, 'not-run': 1, error: 0, status: 'not-run' },
      },
      // not-run without frozen-enum reason
      {
        ...GOOD_REPORT,
        results: [{ ...GOOD_REPORT.results[0], reason: undefined }],
      },
      // wrong digest
      { ...GOOD_REPORT, suiteDigest: 'b'.repeat(64) },
    ];
    for (const [index, report] of negatives.entries()) {
      const file = path.join(dir, `bad-report-${index}.json`);
      await writeFile(file, JSON.stringify(report));
      const r = runChecker(path.join(dir, 'suite'), path.join(dir, 'matrix.json'), [
        '--report',
        file,
      ]);
      assert.equal(r.status, 1, `negative report ${index} unexpectedly passed: ${r.stdout}`);
    }
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
});
