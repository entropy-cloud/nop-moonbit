// check-inventory.test.mjs — self-test of the WI14 inventory checker
// (node --test). Builds a small throwaway git worktree with a `_vfs` tree,
// generates a real inventory at that pin and asserts the guard/recompute
// behavior end to end: green recompute, sha corruption → nonzero, pin drift
// → exit 3, dirty scanned path → exit 1, orm-coverage violation → exit 1.
import test from 'node:test';
import assert from 'node:assert/strict';
import { execFile as execFileCb } from 'child_process';
import { promisify } from 'util';
import { mkdtemp, rm, mkdir, writeFile, readFile } from 'fs/promises';
import { tmpdir } from 'os';
import path from 'path';
import { createHash } from 'crypto';

const execFile = promisify(execFileCb);
import { main as genMain } from './gen-inventory.mjs';
import { EXPECTED_ORM_COUNT, isForeignDirtyPath, main as checkMain } from './check-inventory.mjs';
import { repoRelative } from './gen-inventory.mjs';

async function runMain(fn, argv) {
  // main() uses process.exit on failures; capture the code instead.
  const origExit = process.exit;
  let code = null;
  process.exit = (c) => {
    throw Object.assign(new Error(`exit ${c}`), { exitCode: c });
  };
  try {
    code = await fn(argv);
  } catch (e) {
    if (e.exitCode !== undefined) return e.exitCode;
    throw e;
  } finally {
    process.exit = origExit;
  }
  return code;
}

async function makeWorktree() {
  const dir = await mkdtemp(path.join(tmpdir(), 'check-inventory-test-'));
  await execFile('git', ['init', '-q', dir]);
  await execFile('git', ['-C', dir, 'config', 'user.email', 't@t']);
  await execFile('git', ['-C', dir, 'config', 'user.name', 't']);
  const ormDir = path.join(dir, 'm1/src/main/resources/_vfs/nop/test');
  await mkdir(ormDir, { recursive: true });
  const ormA = '<orm x:schema="/nop/schema/orm/orm.xdef" dict="nop/test/A">\n</orm>\n';
  await writeFile(path.join(ormDir, 'a.orm.xml'), ormA);
  // The orm corpus floor (F-1) is unconditional for inventories that declare
  // an orm family: the fixture must carry exactly EXPECTED_ORM_COUNT orm.xml
  // files so the green path also proves the floor is satisfied.
  for (let i = 0; i < EXPECTED_ORM_COUNT - 1; i += 1) {
    await writeFile(
      path.join(ormDir, `m${i}.orm.xml`),
      `<orm x:schema="/nop/schema/orm/orm.xdef" name="m${i}">\n</orm>\n`,
    );
  }
  await writeFile(path.join(ormDir, 'a.dict.xml'), '<dict name="nop/test/A"/>\n');
  await writeFile(path.join(dir, 'outside.orm.xml'), '<orm/>\n');
  await execFile('git', ['-C', dir, 'add', '.']);
  await execFile('git', ['-C', dir, 'commit', '-q', '-m', 'init']);
  return { dir, ormA };
}

test('foreign dirty prefix matcher', () => {
  assert.equal(isForeignDirtyPath('ai-dev/plans/x.md'), true);
  assert.equal(
    isForeignDirtyPath('nop-kernel/nop-kernel-cli/src/main/resources/nop-vfs-index.txt'),
    true,
  );
  assert.equal(isForeignDirtyPath('nop-sys/nop-sys-dao/src/main/resources/_vfs/nop/sys/orm/app.orm.xml'), false);
});

test('check green on fresh inventory; corruption and drift fail loudly', async () => {
  const { ormReferenceEdges } = await import('./gen-inventory.mjs');
  const edges = ormReferenceEdges('<orm x:extends="_app.orm.xml app.orm.xml" dict="nop/x/A" dict="nop/x/A"/>');
  assert.deepEqual(edges, [
    { type: 'extends', target: '_app.orm.xml' },
    { type: 'extends', target: 'app.orm.xml' },
    { type: 'dict', target: 'nop/x/A' },
  ]);

  const wt = await makeWorktree();
  const invPath = path.join(wt.dir, 'inv.json');
  try {
    assert.equal(await runMain(genMain, ['--nop-dir', wt.dir, '--out', invPath]), 0);
    // green: HEAD==pin, clean, recomputed
    assert.equal(await runMain(checkMain, [invPath, '--nop-dir', wt.dir]), 0);

    // corrupted sha → nonzero
    const inv = JSON.parse(await readFile(invPath, 'utf8'));
    inv.items[0].sha256 = '0'.repeat(64);
    await writeFile(invPath, JSON.stringify(inv));
    const code = await runMain(checkMain, [invPath, '--nop-dir', wt.dir]);
    assert.equal(code, 1);

    // pin drift → 3
    const inv2 = JSON.parse(await readFile(invPath, 'utf8'));
    inv2.items[0].sha256 = createHash('sha256').update(
      await readFile(path.join(wt.dir, inv2.items[0].path)),
    ).digest('hex');
    inv2.pinnedCommit = 'f'.repeat(40);
    await writeFile(invPath, JSON.stringify(inv2));
    assert.equal(await runMain(checkMain, [invPath, '--nop-dir', wt.dir]), 3);

    // dirty scanned path → 1 (inventory itself consistent again)
    const inv3 = JSON.parse(await readFile(invPath, 'utf8'));
    inv3.pinnedCommit = inv.pinnedCommit;
    inv3.items[0].sha256 = createHash('sha256').update(
      await readFile(path.join(wt.dir, inv3.items[0].path)),
    ).digest('hex');
    await writeFile(invPath, JSON.stringify(inv3));
    await writeFile(path.join(wt.dir, inv3.items[0].path), '<orm changed/>\n');
    assert.equal(await runMain(checkMain, [invPath, '--nop-dir', wt.dir]), 1);

    // orm coverage guard: deleting an orm.xml from the scan set (extra item) → 1
    await execFile('git', ['-C', wt.dir, 'checkout', '--', '.']);
    const inv4 = JSON.parse(await readFile(invPath, 'utf8'));
    inv4.families.find((f) => f.family === 'orm').count += 1;
    await writeFile(invPath, JSON.stringify(inv4));
    assert.equal(await runMain(checkMain, [invPath, '--nop-dir', wt.dir]), 1);
  } finally {
    await rm(wt.dir, { recursive: true, force: true });
  }
});

test('WI16 F-1: repo-relative nopDir resolves against the repo root; --nop-dir override wins', async () => {
  const wt = await makeWorktree();
  const invPath = path.join(wt.dir, 'inv.json');
  try {
    assert.equal(await runMain(genMain, ['--nop-dir', wt.dir, '--out', invPath]), 0);
    const inv = JSON.parse(await readFile(invPath, 'utf8'));
    // gen-inventory writes nopDir RELATIVE to the repo root of the cwd — the
    // artifact must stay free of resolved absolute host paths.
    assert.equal(path.isAbsolute(inv.nopDir), false);
    assert.ok(!JSON.stringify(inv).includes('/Volumes/'), 'no host absolute path in the artifact');

    // Rewrite nopDir to a repo-relative form that resolves back to the
    // worktree when interpreted against a repo root containing the inventory
    // file: park the inventory inside a throwaway git repo and point nopDir
    // at the worktree relative to that repo root.
    const repoDir = await mkdtemp(path.join(tmpdir(), 'check-inventory-repo-'));
    await execFile('git', ['init', '-q', repoDir]);
    const invDir = path.join(repoDir, 'nop-compat/suite/inventories');
    await mkdir(invDir, { recursive: true });
    const relNopDir = repoRelative(repoDir, wt.dir);
    await writeFile(
      path.join(invDir, 'inv.json'),
      JSON.stringify({ ...inv, nopDir: relNopDir }),
      'utf8',
    );
    const repoInvPath = path.join(invDir, 'inv.json');
    // 1. repo-relative nopDir resolves against the REPO ROOT of the
    //    inventory's repo (no --nop-dir, no absolute path anywhere).
    assert.equal(await runMain(checkMain, [repoInvPath]), 0);
    // 2. --nop-dir override wins over the recorded (even wrong) nopDir.
    await writeFile(
      path.join(invDir, 'inv.json'),
      JSON.stringify({ ...inv, nopDir: 'does/not/exist' }),
      'utf8',
    );
    assert.equal(await runMain(checkMain, [repoInvPath, '--nop-dir', wt.dir]), 0);
    // 3. without the override, an unresolvable relative nopDir is a loud
    //    failure, never a silent pass.
    const code = await runMain(checkMain, [repoInvPath]);
    assert.notEqual(code, 0);
    await rm(repoDir, { recursive: true, force: true });
  } finally {
    await rm(wt.dir, { recursive: true, force: true });
  }
});

test('WI16 F-1: orm corpus floor is unconditional (schema/family keyed, no path suffix)', async () => {
  const wt = await makeWorktree();
  const invPath = path.join(wt.dir, 'inv.json');
  try {
    assert.equal(await runMain(genMain, ['--nop-dir', wt.dir, '--out', invPath]), 0);
    assert.equal(await runMain(checkMain, [invPath, '--nop-dir', wt.dir]), 0);
    // Drop one scanned orm file below the floor (and from the inventory, so
    // ONLY the floor — not the item-set equality guard — fires).
    const inv = JSON.parse(await readFile(invPath, 'utf8'));
    const ormItem = inv.items.find((it) => it.family === 'orm' && it.path.endsWith('a.orm.xml'));
    inv.items = inv.items.filter((it) => it !== ormItem);
    const ormFamily = inv.families.find((f) => f.family === 'orm');
    ormFamily.count -= 1;
    await rm(path.join(wt.dir, ormItem.path));
    await writeFile(invPath, JSON.stringify(inv), 'utf8');
    assert.equal(await runMain(checkMain, [invPath, '--nop-dir', wt.dir]), 1);
  } finally {
    await rm(wt.dir, { recursive: true, force: true });
  }
});
