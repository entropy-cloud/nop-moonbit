// check-digest-consistency.test.mjs — self-tests for the digest/pin/branch
// reference consistency gate.
// Run: node --test nop-compat/tools/check-digest-consistency.test.mjs
// Fixtures are built in temp directories (including a throwaway git repo for
// the injected Nop worktree); nothing is written into nop-compat/suite/ and
// no network is used.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, mkdir, writeFile } from 'fs/promises';
import { tmpdir } from 'os';
import path from 'path';
import { spawnSync } from 'child_process';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const SCRIPT = path.join(__dirname, 'check-digest-consistency.mjs');

// Fixture suite digest is the validate-suite recompute of the fixture corpus
// itself (the gate cross-checks, so a fabricated value would never pass).
let FIX_DIGEST = '';
const PIN = 'a'.repeat(40);

async function makeFixture({ nopFiles = {} } = {}) {
  const root = await mkdtemp(path.join(tmpdir(), 'digest-consistency-test-'));
  const suiteDir = path.join(root, 'nop-compat', 'suite');
  await mkdir(path.join(suiteDir, 'inventories'), { recursive: true });
  await writeFile(
    path.join(suiteDir, 'suite.json'),
    JSON.stringify({ suiteDigest: '' }) + '\n',
  );
  await writeFile(
    path.join(suiteDir, 'inventories', 'nop-builtin-models.json'),
    JSON.stringify({ pinnedCommit: PIN }) + '\n',
  );

  const nopDir = await mkdtemp(path.join(tmpdir(), 'digest-consistency-nop-'));
  await writeFiles(nopDir, nopFiles);
  // Throwaway git repo so rev-parse yields the fixture HEAD. No network.
  const init = spawnSync('git', ['-C', nopDir, 'init', '-q'], {
    encoding: 'utf8',
  });
  assert.equal(init.status, 0, 'fixture git init failed: ' + init.stderr);
  const commit = spawnSync(
    'git',
    [
      '-C',
      nopDir,
      '-c',
      'user.email=test@example.com',
      '-c',
      'user.name=test',
      'commit',
      '--allow-empty',
      '-m',
      'fixture',
    ],
    { encoding: 'utf8' },
  );
  assert.equal(commit.status, 0, 'fixture git commit failed: ' + commit.stderr);
  const head = spawnSync('git', ['-C', nopDir, 'rev-parse', 'HEAD'], {
    encoding: 'utf8',
  }).stdout.trim();

  // Set the suite.json digest to the validator's own recompute of the fixture
  // corpus so the happy path is genuinely self-consistent.
  const vd = spawnSync(
    process.execPath,
    [path.join(__dirname, 'validate-suite.mjs'), suiteDir, '--digest'],
    { encoding: 'utf8' },
  );
  const match = (vd.stdout || '').match(/suiteDigest ([0-9a-f]{64})/);
  assert.ok(match, 'validate-suite recompute failed on fixture: ' + vd.stdout + vd.stderr);
  FIX_DIGEST = match[1];
  await writeFile(
    path.join(suiteDir, 'suite.json'),
    JSON.stringify({ suiteDigest: FIX_DIGEST }) + '\n',
  );
  return { root, nopDir, head };
}

async function writeFiles(root, files) {
  for (const [rel, content] of Object.entries(files)) {
    await mkdir(path.dirname(path.join(root, rel)), { recursive: true });
    await writeFile(path.join(root, rel), content);
  }
}

function runChecker(root, nopDir) {
  const result = spawnSync(process.execPath, [SCRIPT], {
    encoding: 'utf8',
    cwd: root,
    env: {
      ...process.env,
      NOP_COMPAT_WORKTREE: nopDir,
      NOP_COMPAT_REPO_ROOT: root,
    },
  });
  return { status: result.status, stdout: result.stdout, stderr: result.stderr };
}

// A scan surface must reference the fixture values so the happy path is green.
function refLine(head) {
  return `digest \`${FIX_DIGEST.slice(0, 8)}…\` @ pin \`${PIN.slice(0, 8)}\`; branch @ \`${head.slice(0, 8)}\`\n`;
}

const GOOD_REPO_FILES = (head) => ({
  'README.mbt.md': refLine(head),
  'nop-compat/README.md': refLine(head),
  'nop-compat/MIGRATION.md': refLine(head),
  'docs/architecture/nop-compat-suite.md': refLine(head),
  'docs/moonbit-guide/04-porting/java-to-moonbit.md': refLine(head),
});
const GOOD_NOP_FILES = (head) => ({
  'docs-for-ai/01-repo-map/module-groups.md': refLine(head),
  'docs-for-ai/03-modules/nop-compat.md': refLine(head),
});

test('consistent references exit 0', async () => {
  const { root, nopDir, head } = await makeFixture()
  ;await writeFiles(nopDir, GOOD_NOP_FILES(head));
  await writeFiles(root, {
    ...GOOD_REPO_FILES(head),
    'docs/roadmaps/nop-compat-suite-roadmap.md':
      '## Current Baseline\n' +
      refLine(head) +
      '## Deep Audit Record\nold digest 3b07d385 receipt line\n',
  });
  const r = runChecker(root, nopDir);
  assert.equal(r.status, 0, `expected 0, got ${r.status}: ${r.stderr}`);
});

test('stale live-reference token exits 1', async () => {
  const { root, nopDir, head } = await makeFixture()
  ;await writeFiles(nopDir, GOOD_NOP_FILES(head));
  await writeFiles(root, {
    ...GOOD_REPO_FILES(head),
    'docs/roadmaps/nop-compat-suite-roadmap.md':
      '## Current Baseline\n' +
      refLine(head) +
      '## Notes\nstale digest 3b07d385 here\n',
  });
  const r = runChecker(root, nopDir);
  assert.equal(r.status, 1, `expected 1, got ${r.status}: ${r.stderr}`);
  assert.match(r.stderr, /3b07d385/);
});

test('missing scan file exits 2', async () => {
  const { root, nopDir, head } = await makeFixture()
  ;await writeFiles(nopDir, GOOD_NOP_FILES(head));
  await writeFiles(root, {
    // all repo scan files except README.mbt.md
    'nop-compat/README.md': refLine(head),
    'nop-compat/MIGRATION.md': refLine(head),
    'docs/architecture/nop-compat-suite.md': refLine(head),
    'docs/roadmaps/nop-compat-suite-roadmap.md': refLine(head),
  });
  const r = runChecker(root, nopDir);
  assert.equal(r.status, 2, `expected 2, got ${r.status}: ${r.stderr}`);
  assert.match(r.stderr, /README\.mbt\.md/);
});

test('historical allowlist line with old value exits 0', async () => {
  const { root, nopDir, head } = await makeFixture()
  ;await writeFiles(nopDir, GOOD_NOP_FILES(head));
  await writeFiles(root, {
    ...GOOD_REPO_FILES(head),
    'nop-compat/README.md':
      refLine(head) + '原锚 `23cddc2b` 为 WI19 初冻语料（digest `3b07d385…`）\n',
    'docs/architecture/nop-compat-suite.md':
      refLine(head) + 'tag 重锚判定记录：digest 由 `3b07d385…` 重算。\n',
    'docs/roadmaps/nop-compat-suite-roadmap.md': refLine(head),
  });
  const r = runChecker(root, nopDir);
  assert.equal(r.status, 0, `expected 0, got ${r.status}: ${r.stderr}`);
});

test('stale token in docs/lessons/*.md scan surface exits 1', async () => {
  const { root, nopDir, head } = await makeFixture();
  await writeFiles(nopDir, GOOD_NOP_FILES(head));
  await writeFiles(root, {
    ...GOOD_REPO_FILES(head),
    'docs/roadmaps/nop-compat-suite-roadmap.md': refLine(head),
    'docs/lessons/07-example.md': '只读消费语料（digest `3b07d385…` 锁定）\n',
  });
  const r = runChecker(root, nopDir);
  assert.equal(r.status, 1, `expected 1, got ${r.status}: ${r.stderr}`);
  assert.match(r.stderr, /docs\/lessons\/07-example\.md/);
});

test('suite.json digest mismatch vs validate-suite recompute exits nonzero', async () => {
  const { root, nopDir, head } = await makeFixture()
  ;await writeFiles(nopDir, GOOD_NOP_FILES(head));
  await writeFiles(root, {
    ...GOOD_REPO_FILES(head),
    'docs/roadmaps/nop-compat-suite-roadmap.md': refLine(head),
  });
  // Break the cross-check: declare a fake digest while the fixture corpus
  // makes validate-suite fail its recompute — the gate must report the
  // mismatch, not a silent pass.
  await writeFile(
    path.join(root, 'nop-compat', 'suite', 'suite.json'),
    JSON.stringify({ suiteDigest: 'c'.repeat(64) }) + '\n',
  );
  const r = runChecker(root, nopDir);
  assert.notEqual(r.status, 0, 'expected nonzero on cross-check mismatch');
  assert.match(r.stderr, /recompute/);
});
