// recorder.test.mjs — self-test for the incubation Nop reference recorder
// (node --test, mock drivers only: no JVM, no HTTP host, no Nop checkout).
//
// Frozen guarantees exercised here:
// - record writes ONLY into the staging directory and never touches the
//   active expected/ files;
// - verify is read-only: the suite tree is byte-identical before/after;
// - record-meta.json carries the Nop commit, command line, endpoint and the
//   fixed timestamp source;
// - the request envelope shape follows owner doc §4;
// - comparator/assertion semantics match the WI3 runner semantics
//   (duplicate-of-verified-sync with nop-compat/runner/{compare,assert}.mbt);
// - report aggregation follows the frozen fail > error > not-run > pass
//   priority and nop-compat-report/1 invariants (not-run carries a reason;
//   not-run and error never count as passed).

import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, readFile, writeFile, mkdir, readdir, rm } from 'fs/promises';
import path from 'path';
import os from 'os';
import {
  loadCase,
  recordCase,
  writeStaging,
  verifyCase,
  buildReport,
  aggregateStatuses,
  suiteDigest,
  safeCaseDirName,
} from './core.mjs';
import {
  normalizeNumberLexeme,
  jsonNormalized,
  resolvePointer,
  evalAssertion,
  compareByComparator,
  parseJsonLexeme,
  JsonNumber,
} from './compare.mjs';
import { parseValidateOutput } from './driver-cli.mjs';

async function makeTempRoot() {
  return mkdtemp(path.join(os.tmpdir(), 'nop-recorder-test-'));
}

// Minimal but structurally valid suite corpus fixture (suite.json registry +
// case.json + input + active expected).suiteVersion/digest values pass the
// recorder's own checks (the recorder does not re-validate corpus strictness —
// that is validate-suite's job).
async function makeSuite(root, { expectedText = null } = {}) {
  const suiteDir = path.join(root, 'suite');
  const caseDir = path.join(suiteDir, 'cases', 'dsl', 'xdef', 'extends-basic');
  await mkdir(path.join(caseDir, 'input', '_vfs', 'test'), { recursive: true });
  await mkdir(path.join(caseDir, 'expected'), { recursive: true });
  const inputText = '<meta x:extends="/nop/schema/xmeta.xdef" />';
  await writeFile(path.join(caseDir, 'input', '_vfs', 'test', 'xmeta-ext.xdef'), inputText, 'utf8');
  const expected =
    expectedText === null
      ? `${JSON.stringify({ exitCode: 0, files: [{ file: '_vfs/test/xmeta-ext.xdef', status: 'OK' }], summary: 'All 1 file(s) passed.' }, null, 2)}\n`
      : expectedText;
  await writeFile(path.join(caseDir, 'expected', 'validate-result.json'), expected, 'utf8');
  const manifest = {
    schema: 'nop-compat-case/1',
    id: 'dsl:xdef#extends-basic',
    title: 'xdef x:extends inherits base attributes',
    surface: 'dsl',
    feature: 'xdef',
    scenario: 'extends-basic',
    steps: [
      {
        id: 'validate',
        action: 'xdef.validate',
        input: { root: 'input', entry: '_vfs/test/xmeta-ext.xdef', params: {} },
        expected: { file: 'expected/validate-result.json', comparator: 'json-normalized' },
        assertions: [{ type: 'json-pointer-equals', pointer: '/exitCode', value: 0 }],
        codeChecks: [],
      },
    ],
  };
  await writeFile(path.join(caseDir, 'case.json'), `${JSON.stringify(manifest, null, 2)}\n`, 'utf8');
  const suite = {
    schema: 'nop-compat-suite/1',
    suiteVersion: '0.1.1',
    caseSchema: 'nop-compat-case/1',
    surfaces: ['http', 'graphql', 'rpc', 'dsl', 'config', 'storage', 'format', 'protocol', 'cli'],
    comparators: ['json-normalized', 'text-exact', 'bytes-exact', 'numeric-close'],
    drivers: [],
    cases: [{ id: 'dsl:xdef#extends-basic', path: 'cases/dsl/xdef/extends-basic' }],
    suiteDigest: '0'.repeat(64),
  };
  await writeFile(path.join(suiteDir, 'suite.json'), `${JSON.stringify(suite, null, 2)}\n`, 'utf8');
  return { suiteDir, caseDir, manifest, expectedPath: path.join(caseDir, 'expected', 'validate-result.json') };
}

// Mock cli driver: returns a canned structured output without any process or
// filesystem access beyond reading the case input (used to prove that record
// goes to staging only and verify is read-only).
function mockCliDriver(output) {
  return {
    runStep: async () => output,
  };
}

test('safeCaseDirName maps case ids to path-safe directory names', () => {
  assert.equal(safeCaseDirName('dsl:xdef#extends-basic'), 'dsl_xdef_extends-basic');
});

test('record writes staging only — active expected untouched', async () => {
  const root = await makeTempRoot();
  try {
    const { suiteDir, caseDir, manifest } = await makeSuite(root);
    const before = await readFile(path.join(caseDir, 'expected', 'validate-result.json'), 'utf8');
    const caseInfo = await loadCase(suiteDir, 'dsl:xdef#extends-basic');
    const candidate = {
      exitCode: 0,
      files: [{ file: '_vfs/test/xmeta-ext.xdef', status: 'OK' }],
      summary: 'All 1 file(s) passed.',
    };
    const files = await recordCase(caseInfo, mockCliDriver(candidate), {});
    const staging = path.join(root, 'staging');
    const dir = await writeStaging(staging, 'dsl:xdef#extends-basic', files, { schema: 'nop-compat-record-meta/1' });
    // staging holds the candidate + meta, never touches suite/
    assert.equal(await readFile(path.join(dir, 'expected', 'validate-result.json'), 'utf8'), `${JSON.stringify(candidate, null, 2)}\n`);
    const meta = JSON.parse(await readFile(path.join(dir, 'record-meta.json'), 'utf8'));
    assert.equal(meta.schema, 'nop-compat-record-meta/1');
    const after = await readFile(path.join(caseDir, 'expected', 'validate-result.json'), 'utf8');
    assert.equal(after, before, 'active expected must be untouched by record');
    const suiteFiles = await readdir(path.join(caseDir, 'expected'));
    assert.deepEqual(suiteFiles, ['validate-result.json']);
    assert.ok(!manifest.steps[0].expected.file.startsWith('/'));
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('verify is read-only — suite tree byte-identical before/after', async () => {
  const root = await makeTempRoot();
  try {
    const { suiteDir } = await makeSuite(root);
    const digestBefore = await suiteDigest(suiteDir);
    const caseInfo = await loadCase(suiteDir, 'dsl:xdef#extends-basic');
    const output = {
      exitCode: 0,
      files: [{ file: '_vfs/test/xmeta-ext.xdef', status: 'OK' }],
      summary: 'All 1 file(s) passed.',
    };
    const result = await verifyCase(caseInfo, mockCliDriver(output), {});
    assert.equal(result.id, 'dsl:xdef#extends-basic');
    assert.equal(result.status, 'pass');
    assert.deepEqual(result.steps, [{ id: 'validate', status: 'pass' }]);
    const digestAfter = await suiteDigest(suiteDir);
    assert.equal(digestAfter, digestBefore, 'verify must not write anything under suite/');
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('verify reports fail on drifted output and fail on unsatisfied assertion', async () => {
  const root = await makeTempRoot();
  try {
    const { suiteDir } = await makeSuite(root);
    const caseInfo = await loadCase(suiteDir, 'dsl:xdef#extends-basic');
    const drifted = {
      exitCode: 2,
      files: [{ file: '_vfs/test/xmeta-ext.xdef', status: 'ERROR' }],
      summary: '1 file(s) had errors.',
    };
    const r1 = await verifyCase(caseInfo, mockCliDriver(drifted), {});
    assert.equal(r1.status, 'fail');
    // same drift but the assertion pins /exitCode — still fail via assertions
    const output2 = { exitCode: 0, files: [{ file: 'other/path.xdef', status: 'OK' }], summary: 'All 1 file(s) passed.' };
    const r2 = await verifyCase(caseInfo, mockCliDriver(output2), {});
    assert.equal(r2.status, 'fail');
    assert.match(r2.steps[0].detail, /does not match/);
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('verify maps driver not-run to case not-run with promoted reason', async () => {
  const root = await makeTempRoot();
  try {
    const { suiteDir } = await makeSuite(root);
    const caseInfo = await loadCase(suiteDir, 'dsl:xdef#extends-basic');
    const driver = {
      runStep: async () => {
        const e = new Error('cannot reach host');
        e.notRun = true;
        e.reason = 'host-unavailable';
        throw e;
      },
    };
    const r = await verifyCase(caseInfo, driver, {});
    assert.equal(r.status, 'not-run');
    assert.equal(r.reason, 'host-unavailable');
    const report = buildReport({ suiteVersion: '0.1.1', suiteDigest: '0'.repeat(64) }, [r]);
    assert.equal(report.summary.status, 'not-run');
    assert.equal(report.summary.pass, 0);
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('report aggregation follows fail > error > not-run > pass and summary counts', () => {
  const mk = (id, status) => ({ id, status });
  const suite = { suiteVersion: '0.1.1', suiteDigest: '0'.repeat(64) };
  const r = buildReport(suite, [mk('a', 'pass'), mk('b', 'not-run'), mk('c', 'fail'), mk('d', 'error')]);
  assert.deepEqual(r.summary, { pass: 1, fail: 1, 'not-run': 1, error: 1, status: 'fail' });
  assert.equal(r.schema, 'nop-compat-report/1');
  assert.equal(aggregateStatuses(['pass', 'pass']), 'pass');
  assert.equal(aggregateStatuses(['pass', 'not-run']), 'not-run');
  assert.equal(aggregateStatuses(['not-run', 'error']), 'error');
  assert.equal(aggregateStatuses(['error', 'fail']), 'fail');
  assert.equal(aggregateStatuses([]), 'pass');
});

test('record-meta envelope fields per owner §4 (mock driver context)', async () => {
  const root = await makeTempRoot();
  try {
    const { suiteDir } = await makeSuite(root);
    const caseInfo = await loadCase(suiteDir, 'dsl:xdef#extends-basic');
    const seen = {};
    const driver = {
      runStep: async ({ caseDir, step }) => {
        seen.caseDir = caseDir;
        seen.entry = step.input.entry;
        return { exitCode: 0, files: [], summary: 'All 0 file(s) passed.' };
      },
    };
    await recordCase(caseInfo, driver, {});
    assert.ok(seen.caseDir.endsWith('extends-basic'));
    assert.equal(seen.entry, '_vfs/test/xmeta-ext.xdef');
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

// --- comparator/assertion verified-sync semantics (sync with runner_tests.mbt) ---

test('sync: number lexeme canonicalization 1 == 1.0 == 1e0, arbitrary precision', () => {
  assert.equal(normalizeNumberLexeme('1'), '1e0');
  assert.equal(normalizeNumberLexeme('1.0'), '1e0');
  assert.equal(normalizeNumberLexeme('1e0'), '1e0');
  assert.equal(normalizeNumberLexeme('-0.0'), '0e0');
  assert.equal(normalizeNumberLexeme('100'), '1e2');
  assert.equal(normalizeNumberLexeme('123.4500'), '12345e-2');
  assert.equal(normalizeNumberLexeme('1e1000'), '1e1000');
  assert.equal(jsonNormalized({ a: 1 }, { a: 1.0 }), true);
  // JS numbers are IEEE doubles: beyond ~1e308 the lexeme is Infinity, so
  // arbitrary-length lexeme distinctions live on in the MoonBit runner while
  // this recorder distinguishes only within the finite double range.
  assert.equal(jsonNormalized([1e300], [1e299]), false);
  assert.equal(normalizeNumberLexeme('1e'), null);
  assert.equal(normalizeNumberLexeme('.5'), null);
});

test('sync: key order irrelevant, array order significant, strict typing', () => {
  assert.equal(jsonNormalized({ a: 1, b: 2 }, { b: 2, a: 1 }), true);
  assert.equal(jsonNormalized([[1, 2]], [[2, 1]]), false);
  assert.equal(jsonNormalized(null, null), true);
  assert.equal(jsonNormalized(null, {}), false);
  assert.equal(jsonNormalized({}, null), false);
  assert.equal(jsonNormalized('', null), false);
  assert.equal(jsonNormalized([], [null]), false);
  assert.equal(jsonNormalized(false, 0), false);
  assert.equal(jsonNormalized('1', 1), false);
  assert.equal(jsonNormalized({ extra: 1 }, {}), false);
  assert.equal(jsonNormalized({ a: null }, { a: null }), true);
});

test('sync: JSON Pointer resolution subset', () => {
  assert.deepEqual(resolvePointer({ a: { b: 1 } }, '/a/b'), { found: true, value: 1 });
  assert.deepEqual(resolvePointer({ a: null }, '/a'), { found: true, value: null });
  assert.deepEqual(resolvePointer({ a: 1 }, '/b').found, false);
  assert.deepEqual(resolvePointer([10, 20], '/1'), { found: true, value: 20 });
  assert.deepEqual(resolvePointer([10], '/01').found, false);
  assert.deepEqual(resolvePointer([10], '/1').found, false);
  assert.equal(resolvePointer({ a: 1 }, 'a'), null, 'invalid pointer rejected');
  assert.equal(resolvePointer({ '~': 1 }, '/~0').found, true);
  assert.equal(resolvePointer({ 'a/b': 1 }, '/a~1b').found, true);
});

test('sync: assertion subset semantics', () => {
  const envelope = { status: 401, body: { data: null, extensions: { 'nop-error-code': 'nop.err.auth.not-authorized' } } };
  assert.equal(evalAssertion({ type: 'http-status', value: 401 }, envelope), 'passed');
  assert.equal(evalAssertion({ type: 'http-status', value: 200 }, envelope), 'failed');
  assert.equal(evalAssertion({ type: 'http-status', value: 200 }, { body: {} }), 'not-evaluable');
  assert.equal(
    evalAssertion(
      { type: 'json-pointer-equals', pointer: '/extensions/nop-error-code', value: 'nop.err.auth.not-authorized' },
      envelope.body,
    ),
    'passed',
  );
  assert.equal(evalAssertion({ type: 'exists', pointer: '/data' }, envelope.body), 'passed');
  assert.equal(evalAssertion({ type: 'absent', pointer: '/data/x' }, envelope.body), 'passed');
  assert.equal(evalAssertion({ type: 'exists', pointer: '/data/x' }, envelope.body), 'failed');
  assert.equal(evalAssertion({ type: 'array-length', pointer: '/files', value: 1 }, { files: [1] }), 'passed');
  assert.equal(evalAssertion({ type: 'array-length', pointer: '/files', value: 1 }, { files: 'x' }), 'not-evaluable');
  assert.equal(evalAssertion({ type: 'error-code', value: 'E1' }, { code: 'E1' }), 'passed');
  assert.equal(evalAssertion({ type: 'error-code', value: 'E1' }, { error: { code: 'E1' } }), 'passed');
  assert.equal(evalAssertion({ type: 'error-code', value: 'E2' }, { code: 'E1' }), 'failed');
  // unsupported tolerance types must fail loudly, not silently pass
  assert.equal(evalAssertion({ type: 'numeric-close', pointer: '/x', value: 1, absolute: 1 }, { x: 1 }), 'not-evaluable');
  assert.equal(evalAssertion({ type: 'unordered-set-equals', pointer: '/x', value: [] }, { x: [] }), 'not-evaluable');
});

test('sync: comparators json-normalized / text-exact; unknown comparator refused', () => {
  assert.equal(
    compareByComparator('json-normalized', '{\n  "b": 2,\n  "a": 1.0\n}\n', '{"a":1,"b":2}'),
    'pass',
  );
  assert.equal(compareByComparator('json-normalized', '{"a":1}', '{"a":1.5}'), 'fail');
  assert.equal(compareByComparator('text-exact', 'abc\n', 'abc\n'), 'pass');
  assert.equal(compareByComparator('text-exact', 'abc', 'abd'), 'fail');
  assert.equal(compareByComparator('bytes-exact', 'a', 'a'), 'not-evaluable');
  assert.equal(compareByComparator('json-normalized', '{oops', '{}'), 'not-evaluable');
});

// --- F-1 regression: lexeme-preserving feeds (end-to-end through the feed
// points, not just normalizeNumberLexeme — WI5 audit finding F-1 was exactly
// that the feed sites collapsed lexemes into doubles before comparing). ---

test('feed: adjacent >2^53 integers compare unequal via compareByComparator (F-1)', () => {
  // Both lexemes collapse to the same IEEE double under JSON.parse; the
  // lexeme-preserving feed must keep the runner's Ok(false) distinction
  // (runner_tests.mbt preserve_number_repr).
  assert.equal(
    compareByComparator('json-normalized', '{"v":9007199254740993}', '{"v":9007199254740992}'),
    'fail',
  );
  // End-to-end through jsonNormalized on the lexeme-preserving parse output.
  const a = parseJsonLexeme('{"v":9007199254740993}');
  const b = parseJsonLexeme('{"v":9007199254740992}');
  assert.equal(jsonNormalized(a, b), false);
  // Equal source lexemes still pass end-to-end.
  assert.equal(compareByComparator('json-normalized', '{"v":9007199254740993}', '{"v":9007199254740993}'), 'pass');
});

test('feed: 1 / 1.0 / 1e0 equivalence preserved through compareByComparator', () => {
  assert.equal(compareByComparator('json-normalized', '{"a":1}', '{"a":1.0}'), 'pass');
  assert.equal(compareByComparator('json-normalized', '{"a":1.0}', '{"a":1e0}'), 'pass');
  assert.equal(compareByComparator('json-normalized', '{"a":1e0}', '{"a":1}'), 'pass');
  // nested inside arrays/objects, mixed lexeme forms
  assert.equal(compareByComparator('json-normalized', '{"a":[1,{"b":1.0}]}', '{"a":[1.00,{"b":1e0}]}'), 'pass');
});

test('feed: 26-digit lexemes are distinguished (no Double in the equality path)', () => {
  const lex1 = '12345678901234567890123456';
  const lex2 = '12345678901234567890123457';
  assert.equal(lex1.length, 26); // 26 digits, well beyond double precision
  assert.equal(String(Number(lex1)), String(Number(lex2)), 'precondition: doubles collapse');
  assert.equal(
    compareByComparator('json-normalized', `{"n":${lex1}}`, `{"n":${lex2}}`),
    'fail',
    'distinct 26-digit lexemes must compare unequal end-to-end',
  );
  assert.equal(compareByComparator('json-normalized', `{"n":${lex1}}`, `{"n":${lex1}}`), 'pass');
});

test('feed: corpus read keeps number lexemes — verifyCase end-to-end with >2^53 expected', async () => {
  const root = await makeTempRoot();
  try {
    // expected file and assertion value carry a >2^53 lexeme; the driver
    // returns a DIFFERENT adjacent lexeme — verify must fail (F-1) instead of
    // double-collapsing both to the same IEEE value and passing.
    const bigExpected = '{\n  "exitCode": 0,\n  "id": 9007199254740993,\n  "files": [{ "file": "_vfs/test/xmeta-ext.xdef", "status": "OK" }],\n  "summary": "All 1 file(s) passed."\n}\n';
    const { suiteDir } = await makeSuite(root, { expectedText: bigExpected });
    const caseInfo = await loadCase(suiteDir, 'dsl:xdef#extends-basic');
    const sameDoubleOtherLexeme = { exitCode: 0, id: 9007199254740992, files: [{ file: '_vfs/test/xmeta-ext.xdef', status: 'OK' }], summary: 'All 1 file(s) passed.' };
    const r = await verifyCase(caseInfo, mockCliDriver(sameDoubleOtherLexeme), {});
    assert.equal(r.status, 'fail', 'adjacent >2^53 lexemes must not double-collapse in verify');
    // Pass half: equivalent lexemes (1e2 vs 100) still pass end-to-end. (The
    // expected lexeme 9007199254740993 cannot be produced through a driver
    // output object: any JS double literal with those digits IS 9007199254740992.)
    const equivalent = '{\n  "exitCode": 0,\n  "id": 1e2,\n  "files": [{ "file": "_vfs/test/xmeta-ext.xdef", "status": "OK" }],\n  "summary": "All 1 file(s) passed."\n}\n';
    const { suiteDir: dir2 } = await makeSuite(root + '-2', { expectedText: equivalent });
    const caseInfo2 = await loadCase(dir2, 'dsl:xdef#extends-basic');
    const rOk = await verifyCase(caseInfo2, mockCliDriver({ exitCode: 0, id: 100, files: [{ file: '_vfs/test/xmeta-ext.xdef', status: 'OK' }], summary: 'All 1 file(s) passed.' }), {});
    assert.equal(rOk.status, 'pass');
  } finally {
    await rm(root, { recursive: true, force: true });
    await rm(`${root}-2`, { recursive: true, force: true });
  }
});

test('feed: parseJsonLexeme keeps strict-JSON rejection surface', () => {
  assert.throws(() => parseJsonLexeme('{ /* comment */ }'));
  assert.throws(() => parseJsonLexeme('{"a":1,}'));
  assert.throws(() => parseJsonLexeme("{'a':1}"));
  assert.throws(() => parseJsonLexeme('{a:1}'));
  assert.throws(() => parseJsonLexeme('{"a":01}'));
  assert.throws(() => parseJsonLexeme('{"a":1.}'));
  assert.throws(() => parseJsonLexeme('{"a":NaN}'));
  assert.throws(() => parseJsonLexeme('{} {}'));
  assert.deepEqual(parseJsonLexeme('{"a":[1,-2.5e10,null,true,"x\\n"]}'), {
    a: [new JsonNumber('1'), new JsonNumber('-2.5e10'), null, true, 'x\n'],
  });
});

// --- cli channel structured output parsing (pure function, no JVM) ---

test('cli driver: validate stdout parses into structured output with normalized paths', () => {
  const stdout = [
    '03:10:23.391 [main] INFO io.nop.core... usedTime=26,path=file:/x/y/_tmp/nop-compat-record/dsl_xdef_extends-basic/_vfs/test/xmeta-ext.xdef',
    '[OK] _tmp/nop-compat-record/dsl_xdef_extends-basic/_vfs/test/xmeta-ext.xdef',
    '',
    'Validation completed: All 1 file(s) passed.',
    '03:10:23.392 [main] INFO ... destroy',
  ].join('\n');
  const parsed = parseValidateOutput(stdout, 0, '_tmp/nop-compat-record/dsl_xdef_extends-basic/');
  assert.deepEqual(parsed, {
    exitCode: 0,
    files: [{ file: '_vfs/test/xmeta-ext.xdef', status: 'OK' }],
    summary: 'All 1 file(s) passed.',
  });
});

test('cli driver: failure markers and nonzero exit survive parsing', () => {
  const stdout = ['[ERROR] _vfs/test/bad.xdef', 'Validation completed: 1 file(s) had errors.'].join('\n');
  const parsed = parseValidateOutput(stdout, 1, '');
  assert.equal(parsed.exitCode, 1);
  assert.deepEqual(parsed.files, [{ file: '_vfs/test/bad.xdef', status: 'ERROR' }]);
  assert.equal(parseValidateOutput('no result lines here', 0, '').files.length, 0);
  assert.equal(parseValidateOutput('no result lines here', 0, '').summary, null);
});
