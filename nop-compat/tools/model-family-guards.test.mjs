// model-family-guards.test.mjs — self-test of the WI1 model-family
// reconciliation + hash guards (node --test). Builds throwaway fixtures:
// a mini inventory, a mini runner data face (.mbt with the same
// model_inventory_text() block shape) and a mini "nopDir" tree, then asserts
// three-way green, fail-closed negatives (unknown family both directions,
// count drift, missing file, out-of-scope carrier rules) and the hash-guard
// drift attribution boundary (mismatch at pin → exit 1; mismatch under HEAD
// drift → exit 0 named report).
import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, rm, mkdir, writeFile } from 'fs/promises';
import { tmpdir } from 'os';
import path from 'path';
import { createHash } from 'crypto';
import { extractEmbeddedJson, isBuildCopy, main as reconcileMain } from './reconcile-model-families.mjs';
import { main as hashMain } from './check-model-hashes.mjs';

async function runMain(fn, argv) {
  const origExit = process.exit;
  let code = null;
  process.exit = (c) => {
    throw Object.assign(new Error(`exit ${c}`), { exitCode: c });
  };
  try {
    await fn(argv);
    code = 0;
  } catch (e) {
    if (e.exitCode !== undefined) code = e.exitCode;
    else throw e;
  } finally {
    process.exit = origExit;
  }
  return code;
}

const sha256 = (buf) => createHash('sha256').update(buf).digest('hex');

// Build a fixture: 4 families, 5 items (4 src + 1 build copy), all present.
async function makeFixture({ corruptSrc = false, dropFile = false } = {}) {
  const dir = await mkdtemp(path.join(tmpdir(), 'model-family-guards-'));
  const nopDir = path.join(dir, 'nop');
  const fileBody = 'hello-model\n';
  const items = [
    ['nop-a/src/main/resources/_vfs/nop/model/a.orm.xml', 'orm', fileBody],
    ['nop-d/src/main/resources/_vfs/dict/core/d.dict.yaml', 'dict', fileBody],
    ['nop-a/src/main/resources/_vfs/nop/model/b.orm.xml', 'orm', fileBody],
    ['nop-b/src/main/resources/_vfs/nop/view/v.xml', 'view', fileBody],
    // pin-era build copy (target segment) — registered carrier, never hashed
    ['nop-a/target/classes/_vfs/nop/model/a.orm.xml', 'orm', fileBody],
  ];
  const inventory = {
    schema: 'nop-compat-inventory/1',
    pinnedCommit: '5b0e96ca2489a6df411fd9bd87d782e1d67149e2',
    nopDir: 'nop',
    generatedAt: '2026-12-29T00:00:00.000Z',
    caliber: {},
    families: [
      { family: 'amis-page', count: 1 },
      { family: 'orm', count: 3 },
      { family: 'dict', count: 1 },
      { family: 'view', count: 1 },
    ],
    dialectRegistry: [],
    items: [],
  };
  for (const [rel, family, body] of items) {
    let text = body;
    if (corruptSrc && family === 'orm' && !rel.includes('target/')) {
      text = 'corrupted\n';
    }
    const full = path.join(nopDir, rel);
    await mkdir(path.dirname(full), { recursive: true });
    if (!(dropFile && family === 'view')) await writeFile(full, text); // src file missing from disk
    inventory.items.push({
      path: rel,
      relPath: rel.replace(/^[^/]+\/.*?_vfs\//, ''),
      family,
      sha256: sha256(Buffer.from(body)),
    });
  }
  const table = {
    schema: 'nop-compat-model-inventory/1',
    pinnedCommit: inventory.pinnedCommit,
    inventoryPath: 'inv.json',
    nopDir: 'nop',
    declared: { families: 4, items: 6, src: 4, build: 2, orm: 3 },
    rows: [
      {
        family: 'amis-page',
        total: 1,
        src: 0,
        build: 1,
        classes: ['out-of-scope-carrier'],
        owner: 'WI6',
        carrier: 'out-of-scope:amis-page',
      },
      {
        family: 'orm',
        total: 3,
        src: 2,
        build: 1,
        classes: ['full-load', 'generate'],
        owner: 'WI2',
        carrier: '',
      },
      {
        family: 'dict',
        total: 1,
        src: 1,
        build: 0,
        classes: ['full-load'],
        owner: 'nop-model-compat WI14',
        carrier: '',
      },
      {
        family: 'view',
        total: 1,
        src: 1,
        build: 0,
        classes: ['full-load'],
        owner: 'WI6',
        carrier: '',
      },
    ],
  };
  // amis-page item: declared as build copy to exercise build-side accounting
  inventory.items.push({
    path: 'nop-c/target/classes/_vfs/nop/page/p.page.yaml',
    relPath: 'nop/page/p.page.yaml',
    family: 'amis-page',
    sha256: sha256(Buffer.from(fileBody)),
  });
  await mkdir(path.join(nopDir, 'nop-c/target/classes/_vfs/nop/page'), { recursive: true });
  await writeFile(path.join(nopDir, 'nop-c/target/classes/_vfs/nop/page/p.page.yaml'), fileBody);
  const invPath = path.join(dir, 'inv.json');
  await writeFile(invPath, JSON.stringify(inventory));
  const mbt = `///| \npub fn model_inventory_text() -> String {\n  "${JSON.stringify(table)
    .replace(/\\/g, '\\\\')
    .replace(/"/g, '\\"')}"\n}\n`;
  const dataPath = path.join(dir, 'model_inventory_data.mbt');
  await writeFile(dataPath, mbt);
  return { dir, nopDir, invPath, dataPath, inventory, table, pin: inventory.pinnedCommit };
}

async function close(fixture) {
  await rm(fixture.dir, { recursive: true, force: true });
}

test('extractEmbeddedJson round-trips the data-face block', async () => {
  const f = await makeFixture();
  try {
    const parsed = JSON.parse(extractEmbeddedJson(await (await import('fs/promises')).readFile(f.dataPath, 'utf8')));
    assert.equal(parsed.schema, 'nop-compat-model-inventory/1');
    assert.equal(parsed.rows.length, 4);
  } finally {
    await close(f);
  }
});

test('isBuildCopy: target/_tmp segments vs src-first', () => {
  assert.equal(isBuildCopy('a/target/classes/_vfs/x.xml'), true);
  assert.equal(isBuildCopy('a/src/_tmp/x.xml'), true);
  assert.equal(isBuildCopy('a/src/main/resources/_vfs/x.xml'), false);
  assert.equal(isBuildCopy('a/src/targetfile.xml'), false);
});

test('reconcile: three-way green fixture exits 0', async () => {
  const f = await makeFixture();
  try {
    assert.equal(
      await runMain(reconcileMain, [
        '--inventory',
        f.invPath,
        '--nop-dir',
        f.nopDir,
        '--data',
        f.dataPath,
      ]),
      0,
    );
  } finally {
    await close(f);
  }
});

test('reconcile: unknown family in table is fail-closed (exit 1)', async () => {
  const f = await makeFixture();
  try {
    f.table.rows.push({
      family: 'ghost-family',
      total: 0,
      src: 0,
      build: 0,
      classes: ['full-load'],
      owner: 'x',
      carrier: '',
    });
    await writeFile(f.dataPath, `pub fn model_inventory_text() -> String {\n  "${JSON.stringify(f.table).replace(/\\/g, '\\\\').replace(/"/g, '\\"')}"\n}\n`);
    assert.equal(
      await runMain(reconcileMain, [
        '--inventory',
        f.invPath,
        '--nop-dir',
        f.nopDir,
        '--data',
        f.dataPath,
      ]),
      1,
    );
  } finally {
    await close(f);
  }
});

test('reconcile: renamed core-XML-family value fails closed (exit 1)', async () => {
  // WI6 Phase 3 negative: a family value in the four-family (view/xdef/
  // xmeta/xml-model) channel outside the pinned 49-family enumeration must
  // exit nonzero — a renamed family is an unknown family, no silent pass.
  const f = await makeFixture();
  try {
    const row = f.table.rows.find((r) => r.family === 'view');
    row.family = 'view-ghost';
    await writeFile(f.dataPath, `pub fn model_inventory_text() -> String {\n  "${JSON.stringify(f.table).replace(/\\/g, '\\\\').replace(/"/g, '\\"')}"\n}\n`);
    assert.equal(
      await runMain(reconcileMain, [
        '--inventory',
        f.invPath,
        '--nop-dir',
        f.nopDir,
        '--data',
        f.dataPath,
      ]),
      1,
    );
  } finally {
    await close(f);
  }
});

test('reconcile: unknown family observed in items is fail-closed (exit 1)', async () => {
  const f = await makeFixture();
  try {
    f.inventory.items[0].family = 'ghost-family';
    await writeFile(f.invPath, JSON.stringify(f.inventory));
    assert.equal(
      await runMain(reconcileMain, [
        '--inventory',
        f.invPath,
        '--nop-dir',
        f.nopDir,
        '--data',
        f.dataPath,
      ]),
      1,
    );
  } finally {
    await close(f);
  }
});

test('reconcile: count drift between sides exits 1', async () => {
  const f = await makeFixture();
  try {
    f.table.declared.items = 4;
    await writeFile(f.dataPath, `pub fn model_inventory_text() -> String {\n  "${JSON.stringify(f.table).replace(/\\/g, '\\\\').replace(/"/g, '\\"')}"\n}\n`);
    assert.equal(
      await runMain(reconcileMain, [
        '--inventory',
        f.invPath,
        '--nop-dir',
        f.nopDir,
        '--data',
        f.dataPath,
      ]),
      1,
    );
  } finally {
    await close(f);
  }
});

test('reconcile: missing src file in nopDir exits 1', async () => {
  const f = await makeFixture({ dropFile: true });
  try {
    assert.equal(
      await runMain(reconcileMain, [
        '--inventory',
        f.invPath,
        '--nop-dir',
        f.nopDir,
        '--data',
        f.dataPath,
      ]),
      1,
    );
  } finally {
    await close(f);
  }
});

test('reconcile: out-of-scope carrier rules exit 1 on violation', async () => {
  const f = await makeFixture();
  try {
    f.table.rows[0].carrier = ''; // out-of-scope row without carrier id
    await writeFile(f.dataPath, `pub fn model_inventory_text() -> String {\n  "${JSON.stringify(f.table).replace(/\\/g, '\\\\').replace(/"/g, '\\"')}"\n}\n`);
    assert.equal(
      await runMain(reconcileMain, [
        '--inventory',
        f.invPath,
        '--nop-dir',
        f.nopDir,
        '--data',
        f.dataPath,
      ]),
      1,
    );
  } finally {
    await close(f);
  }
});

test('hashes: green fixture exits 0 at pin', async () => {
  const f = await makeFixture();
  try {
    assert.equal(
      await runMain(hashMain, [
        '--inventory',
        f.invPath,
        '--nop-dir',
        f.nopDir,
        '--data',
        f.dataPath,
        '--pin',
        f.pin,
      ]),
      0,
    );
  } finally {
    await close(f);
  }
});

test('hashes: sha mismatch at pin exits 1', async () => {
  const f = await makeFixture({ corruptSrc: true });
  try {
    assert.equal(
      await runMain(hashMain, [
        '--inventory',
        f.invPath,
        '--nop-dir',
        f.nopDir,
        '--data',
        f.dataPath,
        '--pin',
        f.pin,
      ]),
      1,
    );
  } finally {
    await close(f);
  }
});

test('hashes: sha mismatch under HEAD drift is registered (exit 0)', async () => {
  const f = await makeFixture({ corruptSrc: true });
  try {
    assert.equal(
      await runMain(hashMain, [
        '--inventory',
        f.invPath,
        '--nop-dir',
        f.nopDir,
        '--data',
        f.dataPath,
        '--pin',
        '4d7034d038ee6128c73d8f8fe5bb6219f391b57a',
      ]),
      0,
    );
  } finally {
    await close(f);
  }
});

test('hashes: missing src item exits 1 even under drift', async () => {
  const f = await makeFixture({ dropFile: true });
  try {
    assert.equal(
      await runMain(hashMain, [
        '--inventory',
        f.invPath,
        '--nop-dir',
        f.nopDir,
        '--data',
        f.dataPath,
        '--pin',
        '4d7034d038ee6128c73d8f8fe5bb6219f391b57a',
      ]),
      1,
    );
  } finally {
    await close(f);
  }
});

test('hashes: build copies are never hash-asserted', async () => {
  const f = await makeFixture();
  try {
    // tamper both build-copy files AND declare wrong sha for them; the src
    // subset must still verify green
    await writeFile(path.join(f.nopDir, 'nop-a/target/classes/_vfs/nop/model/a.orm.xml'), 'tampered');
    await writeFile(path.join(f.nopDir, 'nop-c/target/classes/_vfs/nop/page/p.page.yaml'), 'tampered');
    assert.equal(
      await runMain(hashMain, [
        '--inventory',
        f.invPath,
        '--nop-dir',
        f.nopDir,
        '--data',
        f.dataPath,
        '--pin',
        f.pin,
      ]),
      0,
    );
  } finally {
    await close(f);
  }
});
