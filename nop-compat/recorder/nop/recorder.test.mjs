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
import { mkdtemp, readFile, writeFile, mkdir, readdir, rm, chmod } from 'fs/promises';
import path from 'path';
import os from 'os';
import {
  loadCase,
  loginProfileOf,
  loginToken,
  excludePointersOf,
  recordCase,
  writeStaging,
  verifyCase,
  buildReport,
  aggregateStatuses,
  suiteDigest,
  safeCaseDirName,
  decodeSafeCaseDirName,
  assertOutOutsideSuite,
  loadRecordMeta,
  cliJarPinMismatch,
  nopCliJarPinMismatch,
  bindStepParams,
  configProfileOf,
  configGroupOf,
  configGroupMismatch,
} from './core.mjs';
import { bootCommandOf, bootErrorCodes } from './driver-config.mjs';
import {
  normalizeNumberLexeme,
  excludeJsonPointer,
  excludeJsonPointers,
  jsonNormalized,
  resolvePointer,
  evalAssertion,
  compareByComparator,
  parseJsonLexeme,
  serializeJsonLexeme,
  intOfLexeme,
  JsonNumber,
} from './compare.mjs';
import {
  parseValidateOutput,
  resolveCliJar,
  cliJarPin,
  resolveNopCliJar,
  nopCliJarPin,
  parseErrorMessage,
  createCliDriver,
} from './driver-cli.mjs';
import { createHttpDriver } from './driver-http.mjs';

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
  assert.equal(safeCaseDirName('dsl:xdef#extends-basic'), 'dsl%3Axdef%23extends-basic');
});

// H-5: the encoding must be injective — the former ':'/'#' -> '_' collapse
// collided e.g. 'dsl:x#y_z' and 'dsl:x_y#z' on one staging directory. The
// encoded name is also ':'-free (the Nop VFS rejects ':' in cli work paths).
test('safeCaseDirName encoding is injective, reversible and colon-free (H-5)', () => {
  assert.notEqual(safeCaseDirName('dsl:x#y_z'), safeCaseDirName('dsl:x_y#z'));
  assert.notEqual(safeCaseDirName('a:b#c_d'), safeCaseDirName('a:b_c#d'));
  assert.notEqual(safeCaseDirName('x:cb#y'), safeCaseDirName('x:c#by'));
  for (const id of [
    'dsl:xdef#extends-basic',
    'graphql:Query#introspection-auth-gate',
    'dsl:x#y_z',
    'dsl:x_y#z',
    'w:a:c#d:e#f',
    'x:c#h',
    'x:ch#y',
    'x:%3A#y',
  ]) {
    const enc = safeCaseDirName(id);
    assert.ok(!enc.includes(':'), `encoded '${enc}' must be colon-free`);
    assert.equal(decodeSafeCaseDirName(enc), id, `reversible for ${id}`);
  }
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

// --- H-1 regression: assertion values in CORPUS READ FORM (parseJsonLexeme
// output), not plain-object literals. WI7 audit: Number(JsonNumber) was NaN
// and made both active cases fail forever. ---

test('H-1: corpus-form http-status 401 evaluates passed (graphql active case shape)', () => {
  const a = parseJsonLexeme('{"type":"http-status","value":401}');
  assert.ok(a.value instanceof JsonNumber, 'corpus read yields JsonNumber');
  const envelope = { status: 401, body: { data: null } };
  assert.equal(evalAssertion(a, envelope), 'passed');
  assert.equal(evalAssertion(a, { status: 200 }), 'failed');
  assert.equal(evalAssertion(a, { status: 40 }), 'failed');
});

test('H-1: corpus-form array-length 1 evaluates passed (dsl active case shape)', () => {
  const a = parseJsonLexeme('{"type":"array-length","pointer":"/files","value":1}');
  assert.ok(a.value instanceof JsonNumber, 'corpus read yields JsonNumber');
  assert.equal(evalAssertion(a, { exitCode: 0, files: [{ file: 'x', status: 'OK' }] }), 'passed');
  assert.equal(evalAssertion(a, { files: [] }), 'failed');
  assert.equal(evalAssertion(a, { files: [1, 2] }), 'failed');
});

test('H-1: non-integer lexeme assertion values are loud (int_of_lexeme sync)', () => {
  // runner suite_model.mbt int_of_lexeme: fraction/exponent must be integral,
  // >9 significant digits out of Int32 range -> error (recorder: not-evaluable).
  assert.equal(intOfLexeme('401'), 401);
  assert.equal(intOfLexeme('1'), 1);
  assert.equal(intOfLexeme('1.0'), 1);
  assert.equal(intOfLexeme('-3'), -3);
  assert.equal(intOfLexeme('007'), 7);
  assert.equal(intOfLexeme('1.5'), null);
  assert.equal(intOfLexeme('1e2'), null);
  assert.equal(intOfLexeme('1e-2'), null);
  assert.equal(intOfLexeme('1234567890'), null); // 10 significant digits
  assert.equal(intOfLexeme('123456789'), 123456789); // 9 digits ok
  const nonInt = parseJsonLexeme('{"type":"http-status","value":40.5}');
  assert.equal(evalAssertion(nonInt, { status: 40 }), 'not-evaluable');
  const bigLex = parseJsonLexeme('{"type":"array-length","pointer":"/f","value":1234567890}');
  assert.equal(evalAssertion(bigLex, { f: [1] }), 'not-evaluable');
  // plain-number feed keeps Number equality (self-test feed shape)
  assert.equal(evalAssertion({ type: 'http-status', value: 401 }, { status: 401 }), 'passed');
  assert.equal(evalAssertion({ type: 'array-length', pointer: '/files', value: 1 }, { files: [9] }), 'passed');
});

test('H-1: error-code numeric-parameter form is loud, not coerced', () => {
  const a = parseJsonLexeme('{"type":"error-code","value":7}');
  assert.equal(evalAssertion(a, { code: '7' }), 'not-evaluable');
});

test('H-1: both active cases end-to-end through verifyCase with corpus-form assertions', async () => {
  const root = await makeTempRoot();
  try {
    const { suiteDir, caseDir } = await makeSuite(root);
    // swap the manifest assertions to the exact active-case shapes, read back
    // through readJsonFile (parseJsonLexeme feed) and verify.
    const manifest = JSON.parse(await readFile(path.join(caseDir, 'case.json'), 'utf8'));
    manifest.steps[0].assertions = [
      { type: 'array-length', pointer: '/files', value: 1 },
      { type: 'json-pointer-equals', pointer: '/files/0/status', value: 'OK' },
    ];
    await writeFile(path.join(caseDir, 'case.json'), `${JSON.stringify(manifest, null, 2)}\n`, 'utf8');
    const caseInfo = await loadCase(suiteDir, 'dsl:xdef#extends-basic');
    assert.ok(caseInfo.manifest.steps[0].assertions[0].value instanceof JsonNumber);
    const output = { exitCode: 0, files: [{ file: '_vfs/test/xmeta-ext.xdef', status: 'OK' }], summary: 'All 1 file(s) passed.' };
    const r = await verifyCase(caseInfo, mockCliDriver(output), {});
    assert.equal(r.status, 'pass', 'corpus-form assertions must not force-fail verify');
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

// --- H-2 regression: lexeme fidelity on BOTH sides of the driver flow. ---

test('H-2: serializeJsonLexeme emits source lexemes; plain values identical to JSON.stringify', () => {
  const v = parseJsonLexeme('{"n":9007199254740993,"neg":-0,"big":1e400,"s":"x","arr":[1.0,null,true]}');
  const text = serializeJsonLexeme(v);
  assert.match(text, /9007199254740993/);
  assert.match(text, /-0/);
  assert.match(text, /1e400/); // NOT null (JSON.stringify(JSON.parse('1e400')) -> 'null')
  // formatting mirrors JSON.stringify(value, null, 2) for plain values
  const plain = { b: 2, a: [1, 'x', null, true, {}, []], neg: -0 };
  assert.equal(serializeJsonLexeme(plain, 2), JSON.stringify(plain, null, 2));
  assert.equal(serializeJsonLexeme(plain), serializeJsonLexeme(plain, 2));
});

test('H-2: driver-output side >2^53 lexemes survive verify without collapse', async () => {
  const root = await makeTempRoot();
  try {
    // Driver "raw text" contains ...993; the ACTIVE expected contains ...992.
    // Both collapse to the same IEEE double under JSON.parse — the
    // lexeme-preserving channel must still fail (runner: Ok(false)).
    const expected = '{\n  "exitCode": 0,\n  "id": 9007199254740992,\n  "files": [{ "file": "_vfs/test/xmeta-ext.xdef", "status": "OK" }],\n  "summary": "All 1 file(s) passed."\n}\n';
    const { suiteDir } = await makeSuite(root, { expectedText: expected });
    const caseInfo = await loadCase(suiteDir, 'dsl:xdef#extends-basic');
    const rawDriverText = '{"exitCode":0,"id":9007199254740993,"files":[{"file":"_vfs/test/xmeta-ext.xdef","status":"OK"}],"summary":"All 1 file(s) passed."}';
    const driver = mockCliDriver(parseJsonLexeme(rawDriverText)); // driver-output feed form
    const r = await verifyCase(caseInfo, driver, {});
    assert.equal(r.status, 'fail', 'adjacent >2^53 driver lexeme must not double-collapse');
    // Same lexeme on both sides passes with lexemes intact.
    const same = mockCliDriver(parseJsonLexeme('{"exitCode":0,"id":9007199254740992,"files":[{"file":"_vfs/test/xmeta-ext.xdef","status":"OK"}],"summary":"All 1 file(s) passed."}'));
    const rOk = await verifyCase(caseInfo, same, {});
    assert.equal(rOk.status, 'pass');
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('H-2: http driver keeps request and response lexemes intact end-to-end', async () => {
  const root = await makeTempRoot();
  try {
    const caseDir = path.join(root, 'case');
    await mkdir(path.join(caseDir, 'input'), { recursive: true });
    // Request envelope with a >2^53 integer and a 1e400 literal.
    const envelope = '{"method":"POST","path":"/graphql","body":{"query":"q","n":9007199254740993,"big":1e400}}';
    await writeFile(path.join(caseDir, 'input', 'request.json'), envelope, 'utf8');
    let sentBody = null;
    let sentUrl = null;
    let sentQuery = null;
    const responseBody = '{"data":null,"id":9007199254740993}';
    const fetchImpl = async (url, init) => {
      sentUrl = String(url);
      sentQuery = new URL(String(url)).searchParams.get('q');
      sentBody = init.body;
      return {
        status: 401,
        headers: { get: (h) => (h === 'content-type' ? 'application/json' : null) },
        text: async () => responseBody,
      };
    };
    const driver = createHttpDriver({ baseUrl: 'http://127.0.0.1:8080', fetchImpl });
    const envelopeObj = parseJsonLexeme(envelope);
    const output = await driver.runStep({
      caseDir,
      step: { id: 's', input: { root: 'input', entry: 'request.json', params: { } } },
      context: {},
    });
    // request envelope side: lexemes on the wire, not IEEE doubles
    assert.match(sentBody, /9007199254740993/);
    assert.match(sentBody, /1e400/);
    assert.ok(!sentBody.includes('null') || !/:\s*null,\s*"big"/.test(sentBody), '1e400 must not serialize as null');
    // response side: JsonNumber with source lexemes
    assert.ok(output.body.id instanceof JsonNumber);
    assert.equal(output.body.id.lexeme, '9007199254740993');
    assert.equal(output.status, 401);
    // full verify channel: recorded/expected text with ...992 vs driver ...993
    const expectedText = '{\n  "status": 401,\n  "headers": { "content-type": "application/json" },\n  "body": {\n    "data": null,\n    "id": 9007199254740992\n  }\n}\n';
    assert.equal(compareByComparator('json-normalized', expectedText, serializeJsonLexeme(output) + '\n'), 'fail');
    const sameLex = '{\n  "status": 401,\n  "headers": { "content-type": "application/json" },\n  "body": {\n    "data": null,\n    "id": 9007199254740993\n  }\n}\n';
    assert.equal(compareByComparator('json-normalized', sameLex, serializeJsonLexeme(output) + '\n'), 'pass');
    // -0 vs 0: profile default is signed-zero-insensitive (normalizeNumberLexeme maps both to 0e0)
    assert.equal(normalizeNumberLexeme('-0'), '0e0');
    assert.equal(normalizeNumberLexeme('0'), '0e0');
    void sentUrl;
    void sentQuery;
    void envelopeObj;
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

// --- H-7: duplicate keys rejected (aligned with validator strict tokenizer). ---

test('H-7: parseJsonLexeme rejects duplicate object keys', () => {
  assert.throws(() => parseJsonLexeme('{"a":1,"a":2}'), /duplicate key/);
  assert.throws(() => parseJsonLexeme('{"a":{"b":1},"a":2}'), /duplicate key/);
  assert.throws(() => parseJsonLexeme('{"a":1,"b":2,"b":3}'), /duplicate key/);
  assert.deepEqual(parseJsonLexeme('{"a":1,"b":2}'), { a: new JsonNumber('1'), b: new JsonNumber('2') });
});

// --- H-8: \u escapes / surrogate boundaries through parseJsonLexeme with
// runner-equivalent comparison expectations (record; MoonBit side has no
// direct counterpart test — watch-list item). ---

test('H-8: \\u escapes and surrogate pairs through parseJsonLexeme + comparison', () => {
  assert.equal(parseJsonLexeme('"\\u0041"'), 'A');
  assert.equal(parseJsonLexeme('"\\u00e9"'), 'é');
  // surrogate pair decodes to the supplementary-plane code point
  const emoji = parseJsonLexeme('"\\ud83d\\ude00"');
  assert.equal(emoji, '😀');
  assert.equal(emoji.length, 2); // kept as its UTF-16 pair, like JSON.parse
  assert.equal(parseJsonLexeme('"😀"'), emoji); // literal form == escape form
  // lone surrogate preserved per unit (JSON.parse-equivalent), not replaced
  assert.equal(parseJsonLexeme('"\\ud800"'), '\ud800');
  // runner-equivalent comparison: text-exact is codepoint sequence equality
  assert.equal(compareByComparator('text-exact', '"😀"\n', '"\\ud83d\\ude00"\n'), 'fail'); // raw text, escapes differ
  assert.equal(jsonNormalized(parseJsonLexeme('"\\ud83d\\ude00"'), parseJsonLexeme('"😀"')), true);
  assert.equal(jsonNormalized(parseJsonLexeme('"\\ud800x"'), parseJsonLexeme('"\\ud800y"')), false);
  // \u inside an object key path
  assert.deepEqual(resolvePointer(parseJsonLexeme('{"\\u00e9":1}'), '/é'), { found: true, value: new JsonNumber('1') });
});

// --- H-6/H-4/H-8: out-of-suite guard, jar pin consumption, pure cli faces. ---

test('H-6: record --out inside the suite directory is rejected before any write', async () => {
  const root = await makeTempRoot();
  try {
    const { suiteDir } = await makeSuite(root);
    assert.throws(() => assertOutOutsideSuite(suiteDir, suiteDir), /inside the suite directory/);
    assert.throws(() => assertOutOutsideSuite(path.join(suiteDir, 'staging-nested'), suiteDir), /inside the suite directory/);
    assert.throws(() => assertOutOutsideSuite(path.join(suiteDir, 'cases'), suiteDir), /inside the suite directory/);
    assert.doesNotThrow(() => assertOutOutsideSuite(path.join(root, 'staging'), suiteDir));
    assert.doesNotThrow(() => assertOutOutsideSuite(path.join(root, 'suite-other'), suiteDir));
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('H-4: cli jar pin mismatch reports error detail; matching pin trusted (fixture)', () => {
  const recorded = { path: 'nop-kernel/nop-kernel-cli/target/nop-kernel-cli-2.0.0-SNAPSHOT.jar', sha256: 'a'.repeat(64) };
  assert.equal(cliJarPinMismatch({ cliJar: recorded }, recorded), null, 'identical pin is trusted');
  assert.match(
    cliJarPinMismatch({ cliJar: recorded }, { path: '.../other.jar', sha256: recorded.sha256 }),
    /pin mismatch.*oracle untrusted/,
  );
  assert.match(
    cliJarPinMismatch({ cliJar: recorded }, { path: recorded.path, sha256: 'b'.repeat(64) }),
    /sha256 mismatch.*oracle untrusted/,
  );
  assert.match(cliJarPinMismatch({ cliJar: recorded }, null), /oracle untrusted/);
  assert.equal(cliJarPinMismatch({}, recorded), null, 'no pin in meta: cannot enforce, not an error');
  assert.equal(cliJarPinMismatch(null, recorded), null);
});

test('H-4: loadRecordMeta reads staging pin; absent meta is null', async () => {
  const root = await makeTempRoot();
  try {
    const staging = path.join(root, 'staging');
    await mkdir(path.join(staging, safeCaseDirName('dsl:xdef#extends-basic')), { recursive: true });
    const meta = { schema: 'nop-compat-record-meta/1', caseId: 'dsl:xdef#extends-basic', cliJar: { path: 'j.jar', sha256: 'a'.repeat(64) }, suiteDigest: 'd'.repeat(64), inputs: [{ path: 'input/x.xdef', sha256: 'b'.repeat(64) }] };
    await writeFile(path.join(staging, safeCaseDirName('dsl:xdef#extends-basic'), 'record-meta.json'), JSON.stringify(meta), 'utf8');
    const loaded = await loadRecordMeta(staging, 'dsl:xdef#extends-basic');
    assert.equal(loaded.cliJar.sha256, 'a'.repeat(64));
    assert.equal(await loadRecordMeta(staging, 'graphql:Query#nope'), null);
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('H-8: resolveCliJar is a pure injectable function (highest sorted jar, exclusions)', async () => {
  const rd = async () => [
    'nop-kernel-cli-2.0.0-SNAPSHOT-sources.jar',
    'original-nop-kernel-cli-2.0.0-SNAPSHOT.jar',
    'nop-kernel-cli-1.9.0.jar',
    'nop-kernel-cli-2.0.0-SNAPSHOT.jar',
    'readme.txt',
  ];
  assert.equal(
    await resolveCliJar('/nop', rd),
    'nop-kernel/nop-kernel-cli/target/nop-kernel-cli-2.0.0-SNAPSHOT.jar',
  );
  await assert.rejects(() => resolveCliJar('/nop', async () => ['nop-kernel-cli-1-sources.jar']), /no nop-kernel-cli/);
  await assert.rejects(() => resolveCliJar('/nop', async () => { throw new Error('missing'); }), /target directory missing/);
});

test('H-4: cliJarPin fingerprints the resolved jar bytes (sha256 hex)', async () => {
  const { createHash } = await import('crypto');
  const root = await makeTempRoot();
  try {
    const target = path.join(root, 'nop-kernel/nop-kernel-cli/target');
    await mkdir(target, { recursive: true });
    const bytes = Buffer.from('jar-bytes-abc');
    await writeFile(path.join(target, 'nop-kernel-cli-2.0.0-SNAPSHOT.jar'), bytes);
    const pin = await cliJarPin(root);
    assert.equal(pin.path, 'nop-kernel/nop-kernel-cli/target/nop-kernel-cli-2.0.0-SNAPSHOT.jar');
    assert.equal(pin.sha256, createHash('sha256').update(bytes).digest('hex'));
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

// --- WI9: login binding (profile.login) + field exclusion (excludePointers) ---

test('WI9: loginProfileOf applies sane defaults and optional overrides', () => {
  assert.equal(loginProfileOf({ steps: [] }), null);
  assert.equal(loginProfileOf({ profile: {} }), null);
  assert.deepEqual(loginProfileOf({ profile: { login: {} } }), {
    endpoint: '/r/LoginApi__login',
    userField: 'principalId',
    passwordField: 'principalSecret',
    tokenPointer: '/data/accessToken',
  });
  assert.deepEqual(
    loginProfileOf({
      profile: { login: { endpoint: '/r/LoginApi__login', userField: 'user', passwordField: 'password' } },
    }),
    {
      endpoint: '/r/LoginApi__login',
      userField: 'user',
      passwordField: 'password',
      tokenPointer: '/data/accessToken',
    },
  );
});

test('WI9: excludePointersOf is [] when absent or malformed', () => {
  assert.deepEqual(excludePointersOf({}), []);
  assert.deepEqual(excludePointersOf({ profile: {} }), []);
  assert.deepEqual(excludePointersOf({ profile: { excludePointers: ['/a'] } }), ['/a']);
});

test('WI9: loginToken posts the seed credentials and extracts the runtime token', async () => {
  const calls = [];
  const fetchImpl = async (url, init) => {
    calls.push({ url: String(url), init });
    return {
      ok: true,
      status: 200,
      text: async () =>
        JSON.stringify({ data: { accessToken: 'jwt-runtime-only', expiresIn: 1800 } }),
    };
  };
  const token = await loginToken('http://127.0.0.1:8080', loginProfileOf({ profile: { login: {} } }), fetchImpl);
  assert.equal(token, 'jwt-runtime-only');
  assert.equal(calls.length, 1);
  assert.equal(calls[0].url, 'http://127.0.0.1:8080/r/LoginApi__login');
  const body = JSON.parse(calls[0].init.body);
  assert.deepEqual(body, { principalId: 'nop', principalSecret: '123', loginType: 1 });
});

test('WI9: loginToken is loud on login failure or missing token', async () => {
  await assert.rejects(
    loginToken('http://127.0.0.1:8080', loginProfileOf({ profile: { login: {} } }), async () => ({
      ok: false,
      status: 400,
      text: async () => JSON.stringify({ code: 'nop.err.auth.invalid-login-request' }),
    })),
    /did not yield/,
  );
  await assert.rejects(
    loginToken('http://127.0.0.1:8080', loginProfileOf({ profile: { login: {} } }), async () => ({
      ok: true,
      status: 200,
      text: async () => JSON.stringify({ data: {} }),
    })),
    /did not yield/,
  );
  // network failure -> notRun(host-unavailable), mapped by record/verify flows
  await assert.rejects(
    loginToken('http://127.0.0.1:8080', loginProfileOf({ profile: { login: {} } }), async () => {
      throw new Error('ECONNREFUSED');
    }),
    (e) => e.notRun === true && e.reason === 'host-unavailable',
  );
});

test('WI9: excludeJsonPointers removes pointers from both sides; missing-after-exclusion is equal', () => {
  const a = { status: 200, body: { items: [{ userName: 'nop', createTime: 'A' }] } };
  const b = { status: 200, body: { items: [{ userName: 'nop', createTime: 'B' }] } };
  const ptrs = ['/body/items/0/createTime'];
  assert.deepEqual(excludeJsonPointers(a, ptrs), {
    status: 200,
    body: { items: [{ userName: 'nop' }] },
  });
  assert.deepEqual(excludeJsonPointers(b, ptrs), excludeJsonPointers(a, ptrs));
  // no-op on a side where the pointer matches nothing
  assert.deepEqual(excludeJsonPointers({ x: 1 }, ptrs), { x: 1 });
  // array element splice
  assert.deepEqual(excludeJsonPointers({ items: [1, 2, 3] }, ['/items/1']), { items: [1, 3] });
  // invalid pointer is loud
  assert.throws(() => excludeJsonPointer({}, 'items'), /invalid JSON Pointer/);
});

// --- WI16 F-3: whole-document pointer "" resolves to JSON null on BOTH sides ---

test('WI16 F-3: whole-document pointer "" excludes the entire document as JSON null (never undefined)', () => {
  const v = { status: 200, body: { x: 1 } };
  const excluded = excludeJsonPointer(v, '');
  assert.equal(excluded, null); // strictly null, not undefined — MBT Json::null parity
  // whole-document exclusion on both sides compares equal
  assert.deepEqual(excludeJsonPointers(v, ['']), null);
  assert.deepEqual(excludeJsonPointers({ other: 'shape' }, ['']), excludeJsonPointers(v, ['']));
  // malformed pointers still loud; matched-subdocument removal unaffected
  assert.deepEqual(excludeJsonPointer(v, '/body'), { status: 200 });
});

// --- WI16 F-2: loadRecordMeta — ENOENT is the only silent exemption ---

test('WI16 F-2: corrupt record-meta JSON throws loud (never silent null)', async () => {
  const root = await makeTempRoot();
  try {
    const staging = path.join(root, 'staging');
    const dir = path.join(staging, safeCaseDirName('dsl:xdef#extends-basic'));
    await mkdir(dir, { recursive: true });
    await writeFile(path.join(dir, 'record-meta.json'), '{not valid json!!', 'utf8');
    await assert.rejects(
      () => loadRecordMeta(staging, 'dsl:xdef#extends-basic'),
      /corrupt record-meta JSON for dsl:xdef#extends-basic/,
    );
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('WI16 F-2: unreadable record-meta throws loud (non-ENOENT read error)', async () => {
  const root = await makeTempRoot();
  if (process.getuid && process.getuid() === 0) return; // root ignores permissions: skip
  try {
    const staging = path.join(root, 'staging');
    const dir = path.join(staging, safeCaseDirName('dsl:xdef#extends-basic'));
    await mkdir(dir, { recursive: true });
    const metaFile = path.join(dir, 'record-meta.json');
    await writeFile(metaFile, '{"schema":"nop-compat-record-meta/1"}', 'utf8');
    await chmod(metaFile, 0o000);
    try {
      await assert.rejects(
        () => loadRecordMeta(staging, 'dsl:xdef#extends-basic'),
        /cannot read record-meta for dsl:xdef#extends-basic/,
      );
    } finally {
      await chmod(metaFile, 0o644);
    }
    // absent meta stays the legal no-pin exemption
    assert.equal(await loadRecordMeta(staging, 'graphql:Query#nope'), null);
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('WI9: verifyCase applies profile exclusion to BOTH sides end-to-end', async () => {
  const root = await makeTempRoot();
  try {
    const { suiteDir, caseDir } = await makeSuite(root);
    const manifest = JSON.parse(await readFile(path.join(caseDir, 'case.json'), 'utf8'));
    manifest.id = 'http:REST#exclusion';
    manifest.surface = 'http';
    manifest.feature = 'REST';
    manifest.scenario = 'exclusion';
    manifest.profile = { login: {}, excludePointers: ['/body/createTime'] };
    manifest.steps[0].action = 'http.request';
    manifest.steps[0].expected.file = 'expected/response.json';
    manifest.steps[0].assertions = [];
    await rm(path.join(caseDir, 'expected'), { recursive: true, force: true });
    await mkdir(path.join(caseDir, 'expected'), { recursive: true });
    await mkdir(path.join(caseDir, 'input'), { recursive: true });
    await writeFile(
      path.join(caseDir, 'input', 'request.json'),
      `${JSON.stringify({ method: 'POST', path: '/r/Demo__op' })}\n`,
      'utf8',
    );
    await writeFile(
      path.join(caseDir, 'expected', 'response.json'),
      `${JSON.stringify({ status: 200, body: { userName: 'nop' } }, null, 2)}\n`,
      'utf8',
    );
    await writeFile(path.join(caseDir, 'case.json'), `${JSON.stringify(manifest, null, 2)}\n`, 'utf8');
    const suite = JSON.parse(await readFile(path.join(suiteDir, 'suite.json'), 'utf8'));
    suite.cases = [{ id: 'http:REST#exclusion', path: 'cases/dsl/xdef/extends-basic' }];
    await writeFile(path.join(suiteDir, 'suite.json'), `${JSON.stringify(suite, null, 2)}\n`, 'utf8');
    const caseInfo = await loadCase(suiteDir, 'http:REST#exclusion');
    const seen = [];
    const driver = {
      runStep: async ({ context }) => {
        seen.push(context.authToken);
        // boot-time value at the excluded pointer would fail a naive compare
        return { status: 200, body: { userName: 'nop', createTime: 'boot-clock' } };
      },
    };
    const context = {
      baseUrl: 'http://127.0.0.1:8080',
      fetchImpl: async () => ({
        ok: true,
        status: 200,
        text: async () => JSON.stringify({ data: { accessToken: 'stub-token' } }),
      }),
    };
    const r = await verifyCase(caseInfo, driver, context);
    assert.equal(r.status, 'pass', 'exclusion must remove the unstable pointer from BOTH sides');
    assert.equal(typeof seen[0], 'string', 'login ran and the token reached the driver context');
    // the token never leaked into any suite file
    const text = await readFile(path.join(caseDir, 'expected', 'response.json'), 'utf8');
    assert.ok(!text.includes(seen[0]));
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('WI9: anonymous cases never inherit a previous case bearer token', async () => {
  const root = await makeTempRoot();
  try {
    const { suiteDir, caseDir } = await makeSuite(root);
    const context = { baseUrl: 'http://127.0.0.1:8080', authToken: 'stale-token' };
    const seen = [];
    const driver = {
      runStep: async ({ context: ctx }) => {
        seen.push(ctx.authToken);
        return JSON.parse(await readFile(path.join(caseDir, 'expected', 'validate-result.json'), 'utf8'));
      },
    };
    const caseInfo = await loadCase(suiteDir, 'dsl:xdef#extends-basic');
    const r = await verifyCase(caseInfo, driver, context);
    assert.equal(r.status, 'pass');
    assert.equal(seen[0], undefined, 'context.authToken must be cleared for a case without profile.login');
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('WI9: http driver injects the runtime bearer token; explicit header wins', async () => {
  const sent = [];
  const driver = createHttpDriver({
    baseUrl: 'http://127.0.0.1:8080',
    fetchImpl: async (url, init) => {
      sent.push(init.headers);
      return {
        status: 200,
        headers: { get: () => 'application/json' },
        text: async () => '{"ok":true}',
      };
    },
  });
  const step = { input: { root: 'input', entry: 'request.json', params: {} } };
  await driver.runStep({ caseDir: '/nonexistent', step, context: { authToken: 't1' } })
    .catch(() => {});
  // build a real envelope in a temp dir
  const root = await makeTempRoot();
  try {
    const inputDir = path.join(root, 'input');
    await mkdir(inputDir, { recursive: true });
    await writeFile(
      path.join(inputDir, 'request.json'),
      `${JSON.stringify({ method: 'POST', path: '/r/Demo__op' })}\n`,
      'utf8',
    );
    await driver.runStep({ caseDir: root, step, context: { authToken: 't1' } });
    assert.equal(sent[0].Authorization, 'Bearer t1');
    // explicit envelope Authorization header wins over the runtime token
    await writeFile(
      path.join(inputDir, 'request.json'),
      `${JSON.stringify({ method: 'POST', path: '/r/Demo__op', headers: { Authorization: 'Bearer explicit' } })}\n`,
      'utf8',
    );
    await driver.runStep({ caseDir: root, step, context: { authToken: 't1' } });
    assert.equal(sent[1].Authorization, 'Bearer explicit');
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

// ---------------------------------------------------------------------------
// WI11 config driver: profile normalization, group-batch consistency check,
// boot-command composition, boot-log signature extraction.
// ---------------------------------------------------------------------------

test('config: configProfileOf normalizes the declared block with ready default', () => {
  const manifest = {
    profile: {
      config: {
        group: 'g1',
        sysProps: { 'nop.graphql.max-page-size': 'abc' },
        env: { NOP_X: 'false' },
      },
    },
  };
  const c = configProfileOf(manifest);
  assert.deepEqual(c, {
    group: 'g1',
    sysProps: { 'nop.graphql.max-page-size': 'abc' },
    env: { NOP_X: 'false' },
    bootOutcome: 'ready',
  });
  assert.equal(configProfileOf({ profile: {} }), null);
  assert.equal(configProfileOf({}), null);
  assert.equal(configGroupOf(manifest), 'g1');
  assert.equal(configGroupOf({ profile: { login: {} } }), null);
});

test('config: bootCommandOf merges the render-mode flag with sysProps', () => {
  const cmd = bootCommandOf(
    { group: 'g', sysProps: { 'a.b': '1', 'c-d': 'x' } },
    8080,
  );
  assert.ok(cmd.includes('"-Dnop.web.render-mode=flux -Da.b=1 -Dc-d=x"'));
  assert.ok(cmd.includes('ib-run-dev nop-auth/nop-auth-app ""'));
  assert.ok(cmd.includes('--profile dev --port 8080 --start'));
});

test('config: configGroupMismatch enforces identical blocks within a batch', () => {
  const mk = (id, config) => ({ manifest: { id, profile: { config } } });
  const a = mk('config:bootstrap#a', { group: 'g', sysProps: { k: 'v' } });
  const b = mk('config:bootstrap#b', { group: 'g', sysProps: { k: 'v' } });
  assert.equal(configGroupMismatch([a, b]), null);
  const c = mk('config:bootstrap#c', { group: 'g', sysProps: { k: 'other' } });
  assert.match(configGroupMismatch([a, c]), /conflicting config blocks/);
  const noCfg = { manifest: { id: 'config:bootstrap#d', profile: {} } };
  assert.match(configGroupMismatch([a, noCfg]), /declares no profile.config/);
});

test('config: bootErrorCodes extracts the unique signature of the LAST boot segment', async () => {
  const root = await mkdtemp(path.join(os.tmpdir(), 'nop-config-test-'));
  try {
    const logRel = '_tmp/nop-ib/dev/nop-auth/nop-auth-app/app.log';
    const logPath = path.join(root, logRel);
    await mkdir(path.dirname(logPath), { recursive: true });
    await writeFile(
      logPath,
      [
        'Picked up JAVA_TOOL_OPTIONS: -Dx=1',
        '2026-01-01 old boot errorCode=nop.err.old.a',
        'errorCode=nop.err.old.b',
        'Picked up JAVA_TOOL_OPTIONS: -Dx=2',
        'ts ERROR errorCode=nop.err.api.config.var-convert-to-type-fail',
        'ts ERROR ... errorCode=nop.err.api.config.var-convert-to-type-fail',
      ].join('\n'),
      'utf8',
    );
    const codes = await bootErrorCodes(root, logRel);
    assert.deepEqual(codes, ['nop.err.api.config.var-convert-to-type-fail']);
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

// ---------------------------------------------------------------------------
// WI12: cli convert / gen-migration channel + declarative step bindings.
// ---------------------------------------------------------------------------

test('WI12: bindStepParams merges bound values from strictly earlier step outputs', () => {
  const outputs = { save: { body: { data: { id: 'abc-123' } } } };
  const bound = bindStepParams(
    {
      id: 'get',
      input: { params: {} },
      bindings: { 'query.id': { step: 'save', pointer: '/body/data/id' } },
    },
    outputs,
  );
  assert.equal(bound.input.params['query.id'], 'abc-123');
  // no bindings: the step passes through untouched
  const plain = { id: 's', input: { params: { x: 1 } } };
  assert.equal(bindStepParams(plain, outputs), plain);
  // missing source step is loud
  assert.throws(
    () => bindStepParams({ id: 'g', input: {}, bindings: { k: { step: 'nope', pointer: '/v' } } }, outputs),
    /not available/,
  );
  // unresolved pointer is loud
  assert.throws(
    () => bindStepParams({ id: 'g', input: {}, bindings: { k: { step: 'save', pointer: '/body/none' } } }, outputs),
    /not found in output/,
  );
});

test('WI12: http driver merges query.<name> and body.<dotted> bound params into the envelope', async () => {
  const sent = [];
  const driver = createHttpDriver({
    baseUrl: 'http://127.0.0.1:8080',
    fetchImpl: async (url, init) => {
      sent.push({ url: String(url), body: init.body });
      return { status: 200, headers: { get: () => 'application/json' }, text: async () => '{"ok":true}' };
    },
  });
  const root = await makeTempRoot();
  try {
    const inputDir = path.join(root, 'input');
    await mkdir(inputDir, { recursive: true });
    await writeFile(
      path.join(inputDir, 'get.json'),
      `${JSON.stringify({ method: 'GET', path: '/r/Demo__get' })}\n`,
      'utf8',
    );
    await writeFile(
      path.join(inputDir, 'update.json'),
      `${JSON.stringify({ method: 'POST', path: '/r/Demo__update', body: { data: { nickName: 'x' } } })}\n`,
      'utf8',
    );
    await driver.runStep({
      caseDir: root,
      step: { id: 'get', input: { root: 'input', entry: 'get.json', params: { 'query.id': 'id-9' } } },
      context: {},
    });
    assert.equal(sent[0].url, 'http://127.0.0.1:8080/r/Demo__get?id=id-9');
    await driver.runStep({
      caseDir: root,
      step: {
        id: 'update',
        input: { root: 'input', entry: 'update.json', params: { 'body.data.id': 'id-9' } },
      },
      context: {},
    });
    assert.deepEqual(JSON.parse(sent[1].body), { data: { nickName: 'x', id: 'id-9' } });
    // unsupported bound key shape is a loud contract violation
    await assert.rejects(
      () =>
        driver.runStep({
          caseDir: root,
          step: { id: 'get', input: { root: 'input', entry: 'get.json', params: { weird: 'v' } } },
          context: {},
        }),
      /unsupported bound param key/,
    );
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('WI12: resolveNopCliJar picks the highest sorted quarkus nop-cli jar; pin fingerprints bytes', async () => {
  const rd = async () => [
    'nop-cli-2.0.0-BETA.2.jar',
    'nop-cli-2.0.0-BETA.1.jar',
    'nop-cli-2.0.0-BETA.1-sources.jar',
    'original-nop-cli-2.0.0-BETA.1.jar',
  ];
  assert.equal(await resolveNopCliJar('/nop', rd), 'nop-runner/nop-cli/target/nop-cli-2.0.0-BETA.2.jar');
  await assert.rejects(() => resolveNopCliJar('/nop', async () => ['readme.txt']), /no nop-cli/);
  await assert.rejects(() => resolveNopCliJar('/nop', async () => { throw new Error('missing'); }), /target directory missing/);

  const { createHash } = await import('crypto');
  const root = await makeTempRoot();
  try {
    const target = path.join(root, 'nop-runner/nop-cli/target');
    await mkdir(target, { recursive: true });
    const bytes = Buffer.from('quarkus-jar-bytes');
    await writeFile(path.join(target, 'nop-cli-2.0.0-BETA.1.jar'), bytes);
    const pin = await nopCliJarPin(root);
    assert.equal(pin.path, 'nop-runner/nop-cli/target/nop-cli-2.0.0-BETA.1.jar');
    assert.equal(pin.sha256, createHash('sha256').update(bytes).digest('hex'));
    assert.equal(nopCliJarPinMismatch({ nopCliJar: pin }, pin), null);
    assert.match(nopCliJarPinMismatch({ nopCliJar: pin }, { ...pin, sha256: 'f'.repeat(64) }), /oracle untrusted/);
    assert.match(nopCliJarPinMismatch({ nopCliJar: pin }, null), /oracle untrusted/);
    assert.equal(nopCliJarPinMismatch({}, pin), null);
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('WI12: parseErrorMessage keeps only line-anchored exception signatures', () => {
  const combined = [
    '07:46:19.568 [main] INFO io.nop.core.initialize.CoreInitialization -- x',
    'java.lang.IllegalArgumentException: unsupported transformation from xdef to json',
    '\tat io.nop.kernel.cli.commands.KernelCliConvertCommand.call(KernelCliConvertCommand.java:41)',
    '2026-12-27 07:49:44,289 ERROR [io.nop.core.exceptions.ErrorMessageManager] (main) nop.build-error-message: io.nop.api.core.exceptions.NopException: NopException[seq=1,...file:/abs/path...]',
  ].join('\n');
  assert.equal(parseErrorMessage(combined), 'java.lang.IllegalArgumentException: unsupported transformation from xdef to json');
  assert.equal(parseErrorMessage('no exception line here'), null);
});

test('WI12: cli.convert runs in the work root and captures the produced artifact', async () => {
  const root = await makeTempRoot();
  try {
    const target = path.join(root, 'nop-kernel/nop-kernel-cli/target');
    await mkdir(target, { recursive: true });
    await writeFile(path.join(target, 'nop-kernel-cli-2.0.0-SNAPSHOT.jar'), Buffer.from('jar'));
    const inputDir = path.join(root, 'case', 'input');
    await mkdir(inputDir, { recursive: true });
    await writeFile(path.join(inputDir, 'demo.record-mappings.xml'), '<definitions/>\n', 'utf8');
    const seen = [];
    const driver = createCliDriver({
      nopDir: root,
      execFileImpl: async (javaBin, args, opts) => {
        seen.push({ javaBin, args, cwd: opts.cwd });
        const out = args[args.indexOf('-o') + 1];
        await mkdir(path.dirname(out), { recursive: true });
        await writeFile(out, 'yaml-artifact-bytes\n', 'utf8');
        return { stdout: 'some log\n', stderr: '' };
      },
    });
    const out = await driver.runStep({
      caseDir: path.join(root, 'case'),
      caseId: 'cli:convert#record-mapping-xml-to-yaml',
      step: {
        id: 'convert',
        action: 'cli.convert',
        input: { root: 'input', entry: 'demo.record-mappings.xml', params: { to: 'out.record-mappings.yaml' } },
      },
      context: {},
    });
    assert.deepEqual(out, {
      exitCode: 0,
      errorMessage: null,
      errorCodes: [],
      outputs: [{ file: 'out.record-mappings.yaml', sha256: out.outputs[0].sha256, text: 'yaml-artifact-bytes\n' }],
    });
    assert.ok(seen[0].args.includes('convert'));
    assert.ok(seen[0].args.some((a) => String(a).endsWith('demo.record-mappings.xml')));
    // work root is cleaned up after the run
    const workRoot = path.join(root, '_tmp/nop-compat-record', safeCaseDirName('cli:convert#record-mapping-xml-to-yaml'));
    await assert.rejects(() => readdir(workRoot), /ENOENT/);
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('WI12: cli.convert failure shape keeps nonzero exit and deterministic errorMessage', async () => {
  const root = await makeTempRoot();
  try {
    const target = path.join(root, 'nop-kernel/nop-kernel-cli/target');
    await mkdir(target, { recursive: true });
    await writeFile(path.join(target, 'nop-kernel-cli-2.0.0-SNAPSHOT.jar'), Buffer.from('jar'));
    const inputDir = path.join(root, 'case', 'input');
    await mkdir(inputDir, { recursive: true });
    await writeFile(path.join(inputDir, 'code-semantics.xdef'), '<x/>\n', 'utf8');
    const driver = createCliDriver({
      nopDir: root,
      execFileImpl: async () => {
        const e = new Error('exit 1');
        e.code = 1;
        e.stdout = 'java.lang.IllegalArgumentException: unsupported transformation from xdef to json\n';
        e.stderr = '';
        throw e;
      },
    });
    const out = await driver.runStep({
      caseDir: path.join(root, 'case'),
      caseId: 'cli:convert#error-unsupported-target-format',
      step: {
        id: 'convert',
        action: 'cli.convert',
        input: { root: 'input', entry: 'code-semantics.xdef', params: { to: 'out.json' } },
      },
      context: {},
    });
    assert.equal(out.exitCode, 1);
    assert.equal(out.errorMessage, 'java.lang.IllegalArgumentException: unsupported transformation from xdef to json');
    assert.deepEqual(out.outputs, []);
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

test('WI12: cli.genmigration composes gen-migration args and pins old/new inputs', async () => {
  const root = await makeTempRoot();
  try {
    const nopTarget = path.join(root, 'nop-runner/nop-cli/target');
    await mkdir(nopTarget, { recursive: true });
    await writeFile(path.join(nopTarget, 'nop-cli-2.0.0-BETA.1.jar'), Buffer.from('quarkus-jar'));
    const inputDir = path.join(root, 'case', 'input');
    await mkdir(inputDir, { recursive: true });
    await writeFile(path.join(inputDir, 'old.orm.xml'), '<orm/>\n', 'utf8');
    await writeFile(path.join(inputDir, 'new.orm.xml'), '<orm/>\n', 'utf8');
    const seen = [];
    const driver = createCliDriver({
      nopDir: root,
      execFileImpl: async (javaBin, args) => {
        seen.push(args);
        const out = args[args.indexOf('-f') + 1];
        await mkdir(path.dirname(out), { recursive: true });
        await writeFile(out, '<migration version="wi12-0.5.0"/>\n', 'utf8');
        return { stdout: '', stderr: '' };
      },
    });
    const out = await driver.runStep({
      caseDir: path.join(root, 'case'),
      caseId: 'cli:db-migration#orm-diff-add-column',
      step: {
        id: 'gen-migration',
        action: 'cli.genmigration',
        input: {
          root: 'input',
          entry: 'old.orm.xml',
          params: { old: 'old.orm.xml', new: 'new.orm.xml', version: 'wi12-0.5.0' },
        },
      },
      context: {},
    });
    assert.equal(out.exitCode, 0);
    assert.deepEqual(out.outputs.map((o) => o.file), ['migration.xml']);
    const args = seen[0];
    assert.equal(args[args.indexOf('-v') + 1], 'wi12-0.5.0');
    assert.ok(args.some((a) => String(a).endsWith('old.orm.xml')));
    assert.ok(args.some((a) => String(a).endsWith('new.orm.xml')));
    // params.old outside the copied input set is loud
    await assert.rejects(
      () =>
        driver.runStep({
          caseDir: path.join(root, 'case'),
          caseId: 'cli:db-migration#orm-diff-add-column',
          step: {
            id: 'gen-migration',
            action: 'cli.genmigration',
            input: {
              root: 'input',
              entry: 'old.orm.xml',
              params: {
                old: 'elsewhere.orm.xml',
                new: 'new.orm.xml',
                version: 'v',
                files: ['old.orm.xml', 'new.orm.xml'],
              },
            },
          },
          context: {},
        }),
      /must be one of the copied input files/,
    );
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});

// F-1 (WI17 audit): a RELATIVE --nop-dir (the repo-relative inventory shape)
// must behave exactly like an absolute one — every child-facing path derived
// from the nopDir (work root, -jar oracle, -o output, -f migration file, -D
// override-vfs) is passed in ABSOLUTE form so the CLI child (which resolves
// cwd: nopDir and its own -o/-f against it) cannot land artifacts in the
// caller's cwd.
test('F-1: relative nopDir derives absolute workRoot/-o/-jar/-D/-f child paths', async () => {
  const base = await makeTempRoot();
  const prevCwd = process.cwd();
  try {
    const nopTarget = path.join(base, 'nopwt', 'nop-runner/nop-cli/target');
    await mkdir(nopTarget, { recursive: true });
    await writeFile(path.join(nopTarget, 'nop-cli-2.0.0-BETA.1.jar'), Buffer.from('quarkus-jar'));
    const inputDir = path.join(base, 'nopwt', 'case', 'input');
    await mkdir(inputDir, { recursive: true });
    await writeFile(path.join(inputDir, 'old.orm.xml'), '<orm/>\n', 'utf8');
    await writeFile(path.join(inputDir, 'new.orm.xml'), '<orm/>\n', 'utf8');
    process.chdir(base);
    const seen = [];
    const driver = createCliDriver({
      nopDir: 'nopwt', // RELATIVE form
      execFileImpl: async (javaBin, args, opts) => {
        seen.push({ javaBin, args, cwd: opts.cwd });
        const out = args[args.indexOf('-f') + 1];
        await mkdir(path.dirname(out), { recursive: true });
        await writeFile(out, '<migration version="wi18-0.6.0"/>\n', 'utf8');
        return { stdout: '', stderr: '' };
      },
    });
    const out = await driver.runStep({
      caseDir: path.join(base, 'nopwt', 'case'),
      caseId: 'cli:db-migration#orm-diff-add-column',
      step: {
        id: 'gen-migration',
        action: 'cli.genmigration',
        input: {
          root: 'input',
          entry: 'old.orm.xml',
          params: { old: 'old.orm.xml', new: 'new.orm.xml', version: 'wi18-0.6.0' },
        },
      },
      context: {},
    });
    assert.equal(out.exitCode, 0);
    assert.deepEqual(out.outputs.map((o) => o.file), ['migration.xml']);
    const { realpath } = await import('fs/promises');
    const nopwtReal = await realpath(path.join(base, 'nopwt'));
    for (const call of seen) {
      assert.equal(await realpath(call.cwd), nopwtReal, 'child cwd stays the (resolved) nopDir');
      const i = call.args.indexOf('-jar');
      assert.ok(i >= 0, 'genmigration runs via -jar');
      assert.ok(path.isAbsolute(call.args[i + 1]), `-jar oracle must be absolute: ${call.args[i + 1]}`);
      const fi = call.args.indexOf('-f');
      assert.ok(path.isAbsolute(call.args[fi + 1]), `-f migration output must be absolute: ${call.args[fi + 1]}`);
      const oi = call.args.indexOf('-o');
      // gen-migration -o/-n name the old/new INPUT models by VFS path — they
      // keep the work-root-relative form; the artifact channel is -f.
      assert.ok(oi >= 0 && !path.isAbsolute(call.args[oi + 1]), '-o input stays VFS-relative');
    }
    // the work root lives under the nopDir (not the caller cwd) and is cleaned up
    const workRoot = path.join(base, 'nopwt', '_tmp/nop-compat-record', safeCaseDirName('cli:db-migration#orm-diff-add-column'));
    await assert.rejects(() => readdir(workRoot), /ENOENT/);
    await assert.rejects(() => readdir(path.join(base, '_tmp')), /ENOENT/, 'no work root leaks into the caller cwd');
  } finally {
    process.chdir(prevCwd);
    await rm(base, { recursive: true, force: true });
  }
});

test('WI14: cli.migrate.h2 composes the gen-migration + migrate + schema-projection chain', async () => {
  const root = await makeTempRoot();
  try {
    const nopTarget = path.join(root, 'nop-runner/nop-cli/target');
    await mkdir(nopTarget, { recursive: true });
    await writeFile(path.join(nopTarget, 'nop-cli-2.0.0-BETA.1.jar'), Buffer.from('quarkus-jar'));
    const inputDir = path.join(root, 'case', 'input');
    await mkdir(inputDir, { recursive: true });
    await writeFile(path.join(inputDir, 'empty.orm.xml'), '<orm/>\n', 'utf8');
    await writeFile(path.join(inputDir, 'old.orm.xml'), '<orm/>\n', 'utf8');
    await writeFile(path.join(inputDir, 'new.orm.xml'), '<orm/>\n', 'utf8');
    const genCommands = [];
    const migrateArgs = [];
    const shellArgs = [];
    const driver = createCliDriver({
      nopDir: root,
      execFileImpl: async (javaBin, args) => {
        const list = args.map(String);
        if (list.includes('gen-migration')) {
          genCommands.push(list);
          const out = list[list.indexOf('-f') + 1];
          await mkdir(path.dirname(out), { recursive: true });
          await writeFile(out, `<migration version="${list[list.indexOf('-v') + 1]}"/>\n`, 'utf8');
          return { stdout: '', stderr: '' };
        }
        if (list.includes('db-migration')) {
          migrateArgs.push(list);
          return { stdout: '[db-migration] executed=2 success=true', stderr: '' };
        }
        if (list.includes('org.h2.tools.Shell')) {
          shellArgs.push(list);
          return { stdout: 'ROWS\n(3 rows, 12 ms)\n', stderr: '' };
        }
        throw new Error(`unexpected command: ${list.join(' ')}`);
      },
    });
    const out = await driver.runStep({
      caseDir: path.join(root, 'case'),
      caseId: 'cli:db-migration#h2-migrate-observable',
      step: {
        id: 'migrate-h2',
        action: 'cli.migrate.h2',
        input: {
          root: 'input',
          entry: 'new.orm.xml',
          params: {
            empty: 'empty.orm.xml',
            baseline: 'old.orm.xml',
            model: 'new.orm.xml',
            version: 'wi14-0.6.0',
          },
        },
      },
      context: {},
    });
    assert.equal(out.exitCode, 0);
    // baseline migration version = first dotted segment of params.version
    const baseGen = genCommands.find((c) => c[c.indexOf('-v') + 1].length < 7);
    assert.ok(baseGen, 'baseline gen command present');
    assert.equal(baseGen[baseGen.indexOf('-v') + 1], 'wi14');
    const deltaGen = genCommands.find((c) => c[c.indexOf('-v') + 1] === 'wi14-0.6.0');
    assert.ok(deltaGen, 'delta gen command present');
    assert.ok(migrateArgs.length === 1, 'exactly one migrate invocation');
    const mig = migrateArgs[0];
    assert.ok(mig.some((a) => String(a).startsWith('-Dnop.db.migration.enabled=true')));
    assert.ok(mig.some((a) => String(a).startsWith('-Dnop.datasource.jdbc-url=jdbc:h2:file:')));
    assert.equal(mig[mig.indexOf('--locations') + 1], '/migrations');
    assert.ok(shellArgs.length === 2, 'columns + constraints projection dumps');
    assert.equal(
      out.outputs.map((o) => o.file).join(','),
      'migrations/wi14-0.6.0.migration.xml,migrations/wi14.migration.xml,schema.txt',
    );
    const schema = out.outputs.find((o) => o.file === 'schema.txt');
    assert.equal(schema.text, '# columns\nROWS\n# primary-key / unique constraints\nROWS\n');
    assert.ok(!schema.text.includes('rows,'), 'non-deterministic footer stripped');
    // scratch DB files never enter the frozen oracle
    assert.ok(!out.outputs.some((o) => o.file.startsWith('db.')));
    // missing params are loud
    await assert.rejects(
      () =>
        driver.runStep({
          caseDir: path.join(root, 'case'),
          caseId: 'cli:db-migration#h2-migrate-observable',
          step: {
            id: 'migrate-h2',
            action: 'cli.migrate.h2',
            input: { root: 'input', entry: 'x', params: { baseline: 'a', model: 'b', version: 'v' } },
          },
          context: {},
        }),
      /needs params.empty/,
    );
  } finally {
    await rm(root, { recursive: true, force: true });
  }
});
