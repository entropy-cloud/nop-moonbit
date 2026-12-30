#!/usr/bin/env node
// reconcile-model-families.mjs — three-way reconciliation guard for the
// builtin-model inventory family harness (WI1, model-compat; plan
// docs/plans/nop-model-compat/2026-12-29-7800-wi1-model-inventory-harness-plan.md
// Closed Adjudication ①③④).
//
// Usage:
//   node nop-compat/tools/reconcile-model-families.mjs \
//     [--inventory <json>] [--nop-dir <dir>] [--data <mbt>]
//
// The three aligned sides:
//   A. inventory family declarations (`families[]` of
//      nop-compat/suite/inventories/nop-builtin-models.json, schema
//      nop-compat-inventory/1) — the frozen suite mirror's own declaration.
//   B. the runner-side pinned disposition table (the single JSON carrier
//      embedded in nop-compat/runner/model_inventory_data.mbt — this script
//      parses that exact block; one fact, one surface).
//   C. the nopDir-checkable resources: per-family re-counts over the
//      inventory items resolved against the shared Nop worktree (read-only;
//      src-first source = no `target`/`_tmp` path segment; pin-era build
//      copies = the rest, registered carriers under the parity WI3
//      adjudication — carrier parity-wi4 — and never re-litigated here).
//
// Fail-closed (adjudication ⑤): any family value outside the pinned
// 49-family enumeration, any count drift between A/B/C, any missing
// inventory file in nopDir → nonzero exit, no silent omission.
//
// Exit codes: 0 ok; 1 reconciliation failure; 2 usage/environment error.
// No third-party dependencies.
import process from 'process';
import { readFile } from 'fs/promises';
import { existsSync } from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = path.resolve(HERE, '..', '..');
const DEFAULT_INVENTORY = path.join(
  REPO_ROOT,
  'nop-compat/suite/inventories/nop-builtin-models.json',
);
const DEFAULT_DATA = path.join(REPO_ROOT, 'nop-compat/runner/model_inventory_data.mbt');

const SCHEMA = 'nop-compat-inventory/1';

// Extract the single-carrier JSON block from the runner data face.
export function extractEmbeddedJson(dataText) {
  const m = dataText.match(
    /pub fn model_inventory_text\(\) -> String \{\r?\n  "((?:[^"\\]|\\.)*)"\r?\n\}/,
  );
  if (!m) throw new Error('cannot locate model_inventory_text() JSON block in data file');
  return JSON.parse(`"${m[1]}"`);
}

// src-first source vs pin-era build copy: `target` / `_tmp` path segments.
export function isBuildCopy(itemPath) {
  const segs = itemPath.split('/');
  return segs.includes('target') || segs.some((s) => s.startsWith('_tmp'));
}

function fail(msgs, msg) {
  msgs.push(msg);
}

export async function main(argv = process.argv.slice(2)) {
  let inventoryPath = DEFAULT_INVENTORY;
  let dataPath = DEFAULT_DATA;
  let nopDirOverride = null;
  for (let i = 0; i < argv.length; i++) {
    if (argv[i] === '--inventory') inventoryPath = argv[++i];
    else if (argv[i] === '--data') dataPath = argv[++i];
    else if (argv[i] === '--nop-dir') nopDirOverride = argv[++i];
    else {
      console.error(`[reconcile-model-families] unknown argument: ${argv[i]}`);
      process.exit(2);
    }
  }
  const msgs = [];
  let inv;
  try {
    inv = JSON.parse(await readFile(inventoryPath, 'utf8'));
  } catch (e) {
    console.error(`[reconcile-model-families] cannot read inventory: ${e.message}`);
    process.exit(2);
  }
  if (inv.schema !== SCHEMA) {
    console.error(`[reconcile-model-families] schema must be ${SCHEMA}, found ${inv.schema}`);
    process.exit(2);
  }
  let nopDir = nopDirOverride ?? path.resolve(REPO_ROOT, inv.nopDir);
  nopDir = path.resolve(nopDir);
  if (!existsSync(nopDir)) {
    console.error(`[reconcile-model-families] nopDir does not exist: ${nopDir}`);
    process.exit(2);
  }

  let table;
  try {
    table = JSON.parse(extractEmbeddedJson(await readFile(dataPath, 'utf8')));
  } catch (e) {
    console.error(`[reconcile-model-families] cannot read runner data face: ${e.message}`);
    process.exit(2);
  }
  if (table.schema !== 'nop-compat-model-inventory/1') {
    console.error(
      `[reconcile-model-families] data-face schema must be nop-compat-model-inventory/1, found ${table.schema}`,
    );
    process.exit(2);
  }
  if (table.pinnedCommit !== inv.pinnedCommit) {
    fail(
      msgs,
      `pinnedCommit drift: inventory ${inv.pinnedCommit} vs data face ${table.pinnedCommit}`,
    );
  }
  if (table.nopDir !== inv.nopDir) {
    fail(msgs, `nopDir drift: inventory ${inv.nopDir} vs data face ${table.nopDir}`);
  }

  // Side A: inventory family declarations.
  const declared = new Map(inv.families.map((f) => [f.family, f.count]));

  // Side B: runner disposition table.
  const tableRows = new Map(table.rows.map((r) => [r.family, r]));

  // Fail-closed both directions (adjudication ⑤).
  for (const f of declared.keys())
    if (!tableRows.has(f)) fail(msgs, `unknown family '${f}' declared by inventory, absent from disposition table`);
  for (const f of tableRows.keys())
    if (!declared.has(f)) fail(msgs, `unknown family '${f}' in disposition table, absent from inventory (fail-closed)`);

  // Side C: re-count items per family and split src/build.
  const recount = new Map();
  const srcCount = new Map();
  const missing = [];
  for (const item of inv.items) {
    recount.set(item.family, (recount.get(item.family) ?? 0) + 1);
    if (!isBuildCopy(item.path)) {
      srcCount.set(item.family, (srcCount.get(item.family) ?? 0) + 1);
    }
    if (!existsSync(path.join(nopDir, item.path))) missing.push(item.path);
  }
  for (const f of recount.keys())
    if (!tableRows.has(f)) fail(msgs, `unknown family '${f}' observed in inventory items (fail-closed)`);
  if (missing.length > 0) {
    fail(
      msgs,
      `${missing.length} inventory item(s) missing from nopDir ${nopDir} (first: ${missing[0]})`,
    );
  }

  // Per-family three-way closure.
  for (const [f, row] of tableRows) {
    if (recount.get(f) !== row.total)
      fail(msgs, `family '${f}': item recount ${recount.get(f) ?? 0} != table total ${row.total}`);
    if (declared.get(f) !== row.total)
      fail(msgs, `family '${f}': inventory declared ${declared.get(f) ?? 0} != table total ${row.total}`);
    if ((srcCount.get(f) ?? 0) !== row.src)
      fail(msgs, `family '${f}': src recount ${srcCount.get(f) ?? 0} != table src ${row.src}`);
    if (row.total !== row.src + row.build)
      fail(msgs, `family '${f}': total ${row.total} != src ${row.src} + build ${row.build}`);
    if (row.classes.length === 0 || !row.owner)
      fail(msgs, `family '${f}': disposition class/owner missing`);
    if (row.classes.includes('out-of-scope-carrier')) {
      if (row.classes.length !== 1 || !row.carrier)
        fail(msgs, `family '${f}': out-of-scope-carrier must be the only class and carry an id`);
    } else if (row.carrier) {
      fail(msgs, `family '${f}': carrier id on a non-out-of-scope row`);
    }
  }

  // Global closure + corpus floor.
  const sum = (fn) => [...tableRows.values()].reduce((a, r) => a + fn(r), 0);
  const sumTotal = sum((r) => r.total);
  const sumSrc = sum((r) => r.src);
  const sumBuild = sum((r) => r.build);
  if (tableRows.size !== table.declared.families)
    fail(msgs, `table has ${tableRows.size} rows, declared ${table.declared.families}`);
  if (sumTotal !== inv.items.length || sumTotal !== table.declared.items)
    fail(msgs, `total items ${sumTotal} != inventory ${inv.items.length} / declared ${table.declared.items}`);
  if (sumSrc !== table.declared.src) fail(msgs, `src sum ${sumSrc} != declared ${table.declared.src}`);
  if (sumBuild !== table.declared.build)
    fail(msgs, `build sum ${sumBuild} != declared ${table.declared.build}`);
  const orm = tableRows.get('orm');
  if (!orm || orm.total !== table.declared.orm)
    fail(msgs, `orm family must pin the corpus floor ${table.declared.orm} (check-inventory EXPECTED_ORM_COUNT)`);

  if (msgs.length > 0) {
    console.error('[reconcile-model-families] FAIL:');
    for (const m of msgs) console.error(`  - ${m}`);
    process.exit(1);
  }
  console.log(
    `[reconcile-model-families] ok: ${tableRows.size} families three-way aligned ` +
      `(items ${sumTotal} = src ${sumSrc} + build ${sumBuild}); ` +
      `nopDir ${nopDir} (read-only); build copies = registered carrier parity-wi4 ` +
      `(parity WI3 adjudication, not re-litigated); inventory pin ${inv.pinnedCommit}.`,
  );
  process.exit(0);
}

const isDirect =
  process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);
if (isDirect) {
  await main();
}
