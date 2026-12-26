// validate-suite.test.mjs — self-tests for the nop-compat suite validator.
// Run: node --test nop-compat/tools/validate-suite.test.mjs
// Fixtures are built in temp directories; nothing is written into
// nop-compat/suite/cases/.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, mkdir, writeFile, readFile } from 'fs/promises';
import { tmpdir } from 'os';
import path from 'path';
import { spawnSync } from 'child_process';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const VALIDATOR = path.join(__dirname, 'validate-suite.mjs');

async function makeSuiteDir() {
  return mkdtemp(path.join(tmpdir(), 'validate-suite-test-'));
}

async function writeTree(root, files) {
  for (const [rel, content] of Object.entries(files)) {
    const absolute = path.join(root, rel);
    await mkdir(path.dirname(absolute), { recursive: true });
    await writeFile(absolute, content);
  }
}

function runValidator(suiteDir, extraArgs = []) {
  const result = spawnSync(process.execPath, [VALIDATOR, suiteDir, ...extraArgs], {
    encoding: 'utf8',
  });
  return {
    status: result.status,
    stdout: result.stdout ?? '',
    stderr: result.stderr ?? '',
  };
}

function lines(...rows) {
  return rows.join('\n') + '\n';
}

function lineOf(text, needle) {
  const row = text.split('\n').findIndex((line) => line.includes(needle));
  assert.ok(row !== -1, `fixture line containing ${needle} not found`);
  return { line: row + 1, col: text.split('\n')[row].indexOf(needle) + 1 };
}

// Minimal but complete valid corpus: one case exercising all eight frozen
// assertion types, all declared comparators except bytes-exact (covered by the
// suite declaration), explicit JSON Pointer bindings and one code check doc.
const VALID_SUITE_JSON = lines(
  '{',
  '  "schema": "nop-compat-suite/1",',
  '  "suiteVersion": "0.1.0",',
  '  "caseSchema": "nop-compat-case/1",',
  '  "surfaces": ["http", "graphql", "rpc", "dsl", "config", "storage", "format", "protocol", "cli"],',
  '  "comparators": ["json-normalized", "text-exact", "bytes-exact", "numeric-close"],',
  '  "drivers": [],',
  '  "cases": [',
  '    { "id": "dsl:xdef#extends-basic", "path": "cases/dsl/xdef/extends-basic" }',
  '  ],',
  '  "suiteDigest": "__DIGEST__"',
  '}',
);

const VALID_CASE_JSON = lines(
  '{',
  '  "schema": "nop-compat-case/1",',
  '  "id": "dsl:xdef#extends-basic",',
  '  "title": "xdef x:extends inherits base attributes",',
  '  "surface": "dsl",',
  '  "feature": "xdef",',
  '  "scenario": "extends-basic",',
  '  "steps": [',
  '    {',
  '      "id": "load",',
  '      "action": "dsl.load",',
  '      "input": { "root": "input", "entry": "child.xdef" },',
  '      "expected": { "file": "expected/load-result.json", "comparator": "json-normalized" },',
  '      "assertions": [',
  '        { "type": "json-pointer-equals", "pointer": "/accepted", "value": true },',
  '        { "type": "exists", "pointer": "/model/name" },',
  '        { "type": "absent", "pointer": "/internal" },',
  '        { "type": "array-length", "pointer": "/props", "value": 3 },',
  '        { "type": "unordered-set-equals", "pointer": "/tags", "value": ["a", "b"] },',
  '        { "type": "numeric-close", "pointer": "/score", "value": 0.5, "absolute": 0.01 },',
  '        { "type": "error-code", "value": "nop.validation.failed" }',
  '      ],',
  '      "codeChecks": []',
  '    },',
  '    {',
  '      "id": "evaluate",',
  '      "action": "dsl.evaluate",',
  '      "input": { "entry": "input/vars.json", "params": { "loaded": "" } },',
  '      "expected": { "file": "expected/rendered.txt", "comparator": "text-exact" },',
  '      "assertions": [',
  '        { "type": "http-status", "value": 200 }',
  '      ],',
  '      "codeChecks": ["state-machine-settled"],',
  '      "bindings": { "loaded": { "step": "load", "pointer": "/model/name" } }',
  '    }',
  '  ]',
  '}',
);

const VALID_CORPUS_FILES = {
  'cases/dsl/xdef/extends-basic/case.json': VALID_CASE_JSON,
  'cases/dsl/xdef/extends-basic/input/child.xdef': '<xdef name="Child" extends="Base"/>\n',
  'cases/dsl/xdef/extends-basic/input/base.xdef': '<xdef name="Base"/>\n',
  'cases/dsl/xdef/extends-basic/input/vars.json': '{"vars": {}}\n',
  'cases/dsl/xdef/extends-basic/expected/load-result.json': '{"accepted": true}\n',
  'cases/dsl/xdef/extends-basic/expected/rendered.txt': 'ok\n',
  'cases/dsl/xdef/extends-basic/checks/state-machine-settled.md':
    '# state-machine-settled\n\nExternal projection check: the loaded model reports a settled lifecycle state.\n',
};

async function writeValidCorpus(root, { digest = '0'.repeat(64) } = {}) {
  await writeTree(root, {
    ...VALID_CORPUS_FILES,
    'suite.json': VALID_SUITE_JSON.replace('__DIGEST__', digest),
  });
}

async function digestOf(root) {
  const result = runValidator(root, ['--digest']);
  // The --digest line is printed before violation reports, so it is available
  // even when the run exits 1 (e.g. because the fixture still declares the
  // placeholder digest).
  const match = /^suiteDigest ([0-9a-f]{64})$/m.exec(result.stdout);
  assert.ok(match, `no digest line in stdout: ${result.stdout}`);
  return match[1];
}

async function writeValidCorpusWithRealDigest(root) {
  await writeValidCorpus(root);
  const digest = await digestOf(root);
  await writeFile(path.join(root, 'suite.json'), VALID_SUITE_JSON.replace('__DIGEST__', digest));
  return digest;
}

async function writeValidReport(root, { file = 'report.json', digest, statusBody }) {
  const report = lines(
    '{',
    '  "schema": "nop-compat-report/1",',
    '  "suiteVersion": "0.1.0",',
    `  "suiteDigest": "${digest}",`,
    '  "results": [',
    statusBody,
    '  ],',
    '  "summary": {"pass": __P__, "fail": __F__, "not-run": __N__, "error": __E__, "status": "__S__"}',
    '}',
  );
  await writeFile(path.join(root, file), report);
  return { file, text: report };
}

function summaryLine(counts, status) {
  return (text) =>
    text
      .replace('__P__', String(counts.pass ?? 0))
      .replace('__F__', String(counts.fail ?? 0))
      .replace('__N__', String(counts['not-run'] ?? 0))
      .replace('__E__', String(counts.error ?? 0))
      .replace('__S__', status);
}

test('valid corpus with one full case passes and --digest prints the value', async () => {
  const dir = await makeSuiteDir();
  await writeValidCorpusWithRealDigest(dir);
  const first = runValidator(dir, ['--digest']);
  assert.equal(first.status, 0, first.stderr);
  assert.match(first.stdout, /^suiteDigest [0-9a-f]{64}$/m);
  const declared = await readFile(path.join(dir, 'suite.json'), 'utf8');
  assert.ok(!declared.includes('0000000000000000'), 'sanity: placeholder digest must have been replaced');
});

test('empty corpus (no active cases) passes', async () => {
  const dir = await makeSuiteDir();
  await writeTree(dir, {
    'suite.json': lines(
      '{',
      '  "schema": "nop-compat-suite/1",',
      '  "suiteVersion": "0.1.0",',
      '  "caseSchema": "nop-compat-case/1",',
      '  "surfaces": ["http", "graphql", "rpc", "dsl", "config", "storage", "format", "protocol", "cli"],',
      '  "comparators": ["json-normalized", "text-exact", "bytes-exact", "numeric-close"],',
      '  "drivers": [],',
      '  "cases": [],',
      '  "suiteDigest": "__DIGEST__"',
      '}',
    ).replace('__DIGEST__', '0'.repeat(64)),
  });
  // 0-digest will not match; compute the real one and rewrite.
  const real = await digestOf(dir);
  await writeFile(
    path.join(dir, 'suite.json'),
    lines(
      '{',
      '  "schema": "nop-compat-suite/1",',
      '  "suiteVersion": "0.1.0",',
      '  "caseSchema": "nop-compat-case/1",',
      '  "surfaces": ["http", "graphql", "rpc", "dsl", "config", "storage", "format", "protocol", "cli"],',
      '  "comparators": ["json-normalized", "text-exact", "bytes-exact", "numeric-close"],',
      '  "drivers": [],',
      '  "cases": [],',
      `  "suiteDigest": "${real}"`,
      '}',
    ),
  );
  const result = runValidator(dir);
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /0 case\(s\) \(registry 0\)/);
});

test('valid report (pass aggregation + not-run with reason) passes in --report mode', async () => {
  const dir = await makeSuiteDir();
  const digest = await writeValidCorpusWithRealDigest(dir);
  const reportDir = await makeSuiteDir();
  const passCase = lines(
    '    {',
    '      "id": "dsl:xdef#extends-basic",',
    '      "status": "pass",',
    '      "steps": [',
    '        { "id": "load", "status": "pass" },',
    '        { "id": "evaluate", "status": "pass" }',
    '      ]',
    '    }',
  ).trim();
  const { file } = await writeValidReport(reportDir, {
    digest,
    statusBody: passCase,
  });
  const pass = summaryLine({ pass: 1 }, 'pass')(await readFile(path.join(reportDir, file), 'utf8'));
  await writeFile(path.join(reportDir, file), pass);
  const result = runValidator(dir, ['--report', path.join(reportDir, file)]);
  assert.equal(result.status, 0, result.stderr);

  const notRunBody = lines(
    '    {',
    '      "id": "dsl:xdef#extends-basic",',
    '      "status": "not-run",',
    '      "reason": "host-unavailable",',
    '      "detail": "dsl host not installed",',
    '      "steps": [',
    '        { "id": "load", "status": "not-run", "reason": "host-unavailable" }',
    '      ]',
    '    }',
  ).trim();
  await writeValidReport(reportDir, { digest, statusBody: notRunBody, file: 'report2.json' });
  const notRun = summaryLine({ 'not-run': 1 }, 'not-run')(
    await readFile(path.join(reportDir, 'report2.json'), 'utf8'),
  );
  await writeFile(path.join(reportDir, 'report2.json'), notRun);
  const result2 = runValidator(dir, ['--report', path.join(reportDir, 'report2.json')]);
  assert.equal(result2.status, 0, result2.stderr);
});

test('case id <-> directory mismatch fails with case.json line diagnostic', async () => {
  const dir = await makeSuiteDir();
  const movedFiles = {
    'suite.json': VALID_SUITE_JSON.replace('__DIGEST__', '0'.repeat(64)),
  };
  for (const [rel, content] of Object.entries(VALID_CORPUS_FILES)) {
    const movedRel = rel.startsWith('cases/dsl/xdef/extends-basic')
      ? rel.replace('extends-basic', 'other-name')
      : rel;
    movedFiles[movedRel] = content;
  }
  await writeTree(dir, movedFiles);
  const real = await digestOf(dir);
  await writeFile(path.join(dir, 'suite.json'), VALID_SUITE_JSON.replace('__DIGEST__', real));
  const result = runValidator(dir);
  assert.equal(result.status, 1);
  const { line } = lineOf(VALID_CASE_JSON, '"id"');
  assert.ok(
    result.stderr.includes(`cases/dsl/xdef/other-name/case.json:${line}:`) &&
      result.stderr.includes('E-ID-DIR-MISMATCH'),
    result.stderr,
  );
});

test('case-relative path escaping the case directory fails with correct file:line', async () => {
  const dir = await makeSuiteDir();
  await writeValidCorpus(dir);
  const real = await digestOf(dir);
  const mutated = VALID_CASE_JSON.replace('"expected/load-result.json"', '"../outside.json"');
  await writeFile(
    path.join(dir, 'cases/dsl/xdef/extends-basic/case.json'),
    mutated,
  );
  await writeFile(path.join(dir, 'suite.json'), VALID_SUITE_JSON.replace('__DIGEST__', real));
  const result = runValidator(dir);
  assert.equal(result.status, 1);
  const { line } = lineOf(mutated, '"../outside.json"');
  assert.ok(
    result.stderr.includes(`cases/dsl/xdef/extends-basic/case.json:${line}:`) &&
      result.stderr.includes('E-PATH-ESCAPE'),
    result.stderr,
  );
});

test('JSON comment is rejected with exact line:col', async () => {
  const dir = await makeSuiteDir();
  await writeValidCorpus(dir);
  const real = await digestOf(dir);
  const badSuite = VALID_SUITE_JSON.replace('__DIGEST__', real).replace(
    '"nop-compat-suite/1",',
    '"nop-compat-suite/1", // hello',
  );
  await writeFile(path.join(dir, 'suite.json'), badSuite);
  const result = runValidator(dir);
  assert.equal(result.status, 1);
  const { line, col } = lineOf(badSuite, '//');
  assert.ok(
    result.stderr.includes(`suite.json:${line}:${col} E-PARSE-COMMENT`),
    result.stderr,
  );
});

test('trailing comma is rejected with exact line:col', async () => {
  const dir = await makeSuiteDir();
  await writeValidCorpus(dir);
  const real = await digestOf(dir);
  const badCase = VALID_CASE_JSON.replace('}\n  ]', '},\n  ]');
  await writeFile(path.join(dir, 'cases/dsl/xdef/extends-basic/case.json'), badCase);
  await writeFile(path.join(dir, 'suite.json'), VALID_SUITE_JSON.replace('__DIGEST__', real));
  const result = runValidator(dir);
  assert.equal(result.status, 1);
  const rows = badCase.split('\n');
  const closeIndex = rows.findIndex((row) => row === '  ]');
  assert.ok(closeIndex !== -1, 'fixture trailing comma row not found');
  const line = closeIndex; // the comma sits on the previous row (1-based)
  const col = rows[closeIndex - 1].indexOf(',') + 1;
  assert.ok(
    result.stderr.includes(
      `cases/dsl/xdef/extends-basic/case.json:${line}:${col} E-PARSE-TRAILING-COMMA`,
    ),
    result.stderr,
  );
});

test('assertion type outside the frozen vocabulary fails with the type-key line', async () => {
  const dir = await makeSuiteDir();
  await writeValidCorpus(dir);
  const real = await digestOf(dir);
  const mutated = VALID_CASE_JSON.replace(
    '{ "type": "exists", "pointer": "/model/name" },',
    '{ "type": "regex-matches", "pointer": "/model/name", "pattern": "x" },',
  );
  await writeFile(path.join(dir, 'cases/dsl/xdef/extends-basic/case.json'), mutated);
  await writeFile(path.join(dir, 'suite.json'), VALID_SUITE_JSON.replace('__DIGEST__', real));
  const result = runValidator(dir);
  assert.equal(result.status, 1);
  const { line } = lineOf(mutated, '"regex-matches"');
  assert.ok(
    result.stderr.includes(`case.json:${line}:`) && result.stderr.includes('E-ASSERT-TYPE'),
    result.stderr,
  );
});

test('missing expected file fails with E-FILE-MISSING', async () => {
  const dir = await makeSuiteDir();
  const files = {
    'suite.json': VALID_SUITE_JSON.replace('__DIGEST__', '0'.repeat(64)),
    ...VALID_CORPUS_FILES,
  };
  delete files['cases/dsl/xdef/extends-basic/expected/load-result.json'];
  await writeTree(dir, files);
  const real = await digestOf(dir);
  await writeFile(path.join(dir, 'suite.json'), VALID_SUITE_JSON.replace('__DIGEST__', real));
  const result = runValidator(dir);
  assert.equal(result.status, 1);
  const { line } = lineOf(VALID_CASE_JSON, '"expected/load-result.json"');
  assert.ok(
    result.stderr.includes(`case.json:${line}:`) && result.stderr.includes('E-FILE-MISSING'),
    result.stderr,
  );
});

test('declared suiteDigest mismatch fails with E-DIGEST-MISMATCH', async () => {
  const dir = await makeSuiteDir();
  await writeValidCorpus(dir, { digest: 'f'.repeat(64) });
  const result = runValidator(dir);
  assert.equal(result.status, 1);
  assert.ok(result.stderr.includes('E-DIGEST-MISMATCH'), result.stderr);
});

test('case directory missing from the registry fails (bidirectional, case -> registry)', async () => {
  const dir = await makeSuiteDir();
  await writeValidCorpus(dir);
  const real = await digestOf(dir);
  await writeFile(
    path.join(dir, 'suite.json'),
    VALID_SUITE_JSON.replace('__DIGEST__', real).replace(
      /  "cases": \[[\s\S]*?\],/,
      '  "cases": [],',
    ),
  );
  const result = runValidator(dir);
  assert.equal(result.status, 1);
  assert.ok(result.stderr.includes('E-REGISTRY-MISSING'), result.stderr);
});

test('registry entry without a case directory fails (bidirectional, registry -> case)', async () => {
  const dir = await makeSuiteDir();
  await writeTree(dir, { 'suite.json': VALID_SUITE_JSON.replace('__DIGEST__', '0'.repeat(64)) });
  const real = await digestOf(dir);
  await writeFile(path.join(dir, 'suite.json'), VALID_SUITE_JSON.replace('__DIGEST__', real));
  const result = runValidator(dir);
  assert.equal(result.status, 1);
  assert.ok(result.stderr.includes('E-REGISTRY-STALE'), result.stderr);
});

test('report with a status outside the vocabulary fails', async () => {
  const dir = await makeSuiteDir();
  const digest = await writeValidCorpusWithRealDigest(dir);
  const reportDir = await makeSuiteDir();
  const body = lines(
    '    {',
    '      "id": "dsl:xdef#extends-basic",',
    '      "status": "skipped"',
    '    }',
  ).trim();
  const { file, text } = await writeValidReport(reportDir, { digest, statusBody: body });
  await writeFile(path.join(reportDir, file), summaryLine({}, 'pass')(text));
  const result = runValidator(dir, ['--report', path.join(reportDir, file)]);
  assert.equal(result.status, 1);
  const { line } = lineOf(text, '"skipped"');
  assert.ok(
    result.stderr.includes(`${path.join(reportDir, file)}:${line}:`) && result.stderr.includes('E-REPORT-STATUS'),
    result.stderr,
  );
});

test('report with not-run but an invalid reason fails with E-REPORT-REASON', async () => {
  const dir = await makeSuiteDir();
  const digest = await writeValidCorpusWithRealDigest(dir);
  const reportDir = await makeSuiteDir();
  const body = lines(
    '    {',
    '      "id": "dsl:xdef#extends-basic",',
    '      "status": "not-run",',
    '      "reason": "not-interested"',
    '    }',
  ).trim();
  const { file, text } = await writeValidReport(reportDir, { digest, statusBody: body });
  await writeFile(path.join(reportDir, file), summaryLine({ 'not-run': 1 }, 'not-run')(text));
  const result = runValidator(dir, ['--report', path.join(reportDir, file)]);
  assert.equal(result.status, 1);
  const { line } = lineOf(text, '"not-interested"');
  assert.ok(
    result.stderr.includes(`${path.join(reportDir, file)}:${line}:`) && result.stderr.includes('E-REPORT-REASON'),
    result.stderr,
  );
});

test('report whose case status disagrees with step aggregation fails', async () => {
  const dir = await makeSuiteDir();
  await writeValidCorpus(dir);
  const digest = await digestOf(dir);
  const reportDir = await makeSuiteDir();
  const body = lines(
    '    {',
    '      "id": "dsl:xdef#extends-basic",',
    '      "status": "pass",',
    '      "steps": [',
    '        { "id": "load", "status": "fail" },',
    '        { "id": "evaluate", "status": "pass" }',
    '      ]',
    '    }',
  ).trim();
  const { file, text } = await writeValidReport(reportDir, { digest, statusBody: body });
  await writeFile(path.join(reportDir, file), summaryLine({ fail: 1 }, 'fail')(text));
  const result = runValidator(dir, ['--report', path.join(reportDir, file)]);
  assert.equal(result.status, 1);
  assert.ok(result.stderr.includes('E-REPORT-AGGREGATION'), result.stderr);
});

test('summary counts that disagree with results fail', async () => {
  const dir = await makeSuiteDir();
  const digest = await writeValidCorpusWithRealDigest(dir);
  const reportDir = await makeSuiteDir();
  const body = lines(
    '    {',
    '      "id": "dsl:xdef#extends-basic",',
    '      "status": "pass"',
    '    }',
  ).trim();
  const { file, text } = await writeValidReport(reportDir, { digest, statusBody: body });
  const bad = summaryLine({ pass: 2 }, 'pass')(text);
  await writeFile(path.join(reportDir, file), bad);
  const result = runValidator(dir, ['--report', path.join(reportDir, file)]);
  assert.equal(result.status, 1);
  assert.ok(result.stderr.includes('E-REPORT-SUMMARY'), result.stderr);
});

test('WI9: optional case profile (login + excludePointers) passes validation', async () => {
  const dir = await makeSuiteDir();
  await writeValidCorpusWithRealDigest(dir);
  const casePath = path.join(dir, 'cases/dsl/xdef/extends-basic/case.json');
  const caseJson = JSON.parse(await readFile(casePath, 'utf8'));
  caseJson.profile = {
    login: { endpoint: '/r/LoginApi__login', userField: 'principalId', passwordField: 'principalSecret' },
    excludePointers: ['/body/items/0/createTime', '/body/items/0/updateTime'],
  };
  await writeFile(casePath, `${JSON.stringify(caseJson, null, 2)}\n`, 'utf8');
  const digest = await digestOf(dir);
  await writeFile(path.join(dir, 'suite.json'), VALID_SUITE_JSON.replace('__DIGEST__', digest));
  const result = runValidator(dir, []);
  assert.equal(result.status, 0, result.stderr);
});

test('WI9: profile validation rejects unknown keys, non-pointer entries and empty lists', async () => {
  const dir = await makeSuiteDir();
  await writeValidCorpusWithRealDigest(dir);
  const casePath = path.join(dir, 'cases/dsl/xdef/extends-basic/case.json');
  const base = JSON.parse(await readFile(casePath, 'utf8'));

  const variants = [
    ['unknown profile key', { login: {}, bogus: 1 }],
    ['unknown login key', { login: { user: 'nop' } }],
    ['non-string login field', { login: { userField: 1 } }],
    ['invalid pointer', { excludePointers: ['items/0'] }],
    ['empty exclusion list', { excludePointers: [] }],
  ];
  for (const [label, profile] of variants) {
    const caseJson = { ...base, profile };
    await writeFile(casePath, `${JSON.stringify(caseJson, null, 2)}\n`, 'utf8');
    const result = runValidator(dir, []);
    assert.equal(result.status, 1, `variant '${label}' must be rejected`);
    assert.ok(result.stderr.length > 0, `variant '${label}' must carry a diagnostic`);
  }
});
