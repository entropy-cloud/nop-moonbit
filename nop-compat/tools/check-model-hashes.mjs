#!/usr/bin/env node
// check-model-hashes.mjs — per-item sha256 hash guard for the builtin-model
// inventory harness (WI1, model-compat; plan
// docs/plans/nop-model-compat/2026-12-29-7800-wi1-model-inventory-harness-plan.md
// Closed Adjudication ⑥⑦).
//
// Usage:
//   node nop-compat/tools/check-model-hashes.mjs \
//     [--inventory <json>] [--nop-dir <dir>] [--data <mbt>] [--pin <commit>]
//
// Assertion face (adjudication ⑥): the reconciliation baseline is the mirror's
// own declaration (per-item `sha256` in
// nop-compat/suite/inventories/nop-builtin-models.json) recomputed over the
// nopDir-checkable subset — the src-first source items only. Pin-era build
// copies (`target`/`_tmp` path segments) are registered carriers under the
// parity WI3 adjudication (carrier parity-wi4) and are NEVER part of the hash
// recompute assertion.
//
// Drift attribution (adjudication ⑦): the shared worktree's moving HEAD is
// not the lock face. If the nopDir HEAD equals the inventory pinnedCommit,
// every src-subset mismatch is a hard failure (exit 1). If the HEAD has
// drifted, mismatches are attributed to the pin drift, listed explicitly and
// registered under the parity-wi4 carrier (regeneration at the new pin) —
// exit 0 with a named report, never a silent pass.
//
// Exit codes: 0 ok; 1 hash/presence mismatch; 2 usage/environment error.
// No third-party dependencies.
import process from 'process';
import { readFile } from 'fs/promises';
import { existsSync } from 'fs';
import path from 'path';
import { execFile as execFileCb } from 'child_process';
import { promisify } from 'util';
import { createHash } from 'crypto';
import { fileURLToPath } from 'url';

const execFile = promisify(execFileCb);
const HERE = path.dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = path.resolve(HERE, '..', '..');
const DEFAULT_INVENTORY = path.join(
  REPO_ROOT,
  'nop-compat/suite/inventories/nop-builtin-models.json',
);
const DEFAULT_DATA = path.join(REPO_ROOT, 'nop-compat/runner/model_inventory_data.mbt');

export function sha256(buf) {
  return createHash('sha256').update(buf).digest('hex');
}

// src-first source vs pin-era build copy (same rule as
// reconcile-model-families.mjs / model_inventory_data.mbt).
export function isBuildCopy(itemPath) {
  const segs = itemPath.split('/');
  return segs.includes('target') || segs.some((s) => s.startsWith('_tmp'));
}

function embeddedJson(dataText) {
  const m = dataText.match(
    /pub fn model_inventory_text\(\) -> String \{\r?\n  "((?:[^"\\]|\\.)*)"\r?\n\}/,
  );
  if (!m) throw new Error('cannot locate model_inventory_text() JSON block in data file');
  return JSON.parse(`"${m[1]}"`);
}

async function gitHead(nopDir) {
  const { stdout } = await execFile('git', ['rev-parse', 'HEAD'], { cwd: nopDir });
  return stdout.trim();
}

export async function main(argv = process.argv.slice(2)) {
  let inventoryPath = DEFAULT_INVENTORY;
  let dataPath = DEFAULT_DATA;
  let nopDirOverride = null;
  let pinOverride = null;
  for (let i = 0; i < argv.length; i++) {
    if (argv[i] === '--inventory') inventoryPath = argv[++i];
    else if (argv[i] === '--data') dataPath = argv[++i];
    else if (argv[i] === '--nop-dir') nopDirOverride = argv[++i];
    else if (argv[i] === '--pin') pinOverride = argv[++i];
    else {
      console.error(`[check-model-hashes] unknown argument: ${argv[i]}`);
      process.exit(2);
    }
  }
  let inv;
  try {
    inv = JSON.parse(await readFile(inventoryPath, 'utf8'));
  } catch (e) {
    console.error(`[check-model-hashes] cannot read inventory: ${e.message}`);
    process.exit(2);
  }
  let nopDir = nopDirOverride ?? inv.nopDir;
  nopDir = path.resolve(REPO_ROOT, nopDir);
  if (!existsSync(nopDir)) {
    console.error(`[check-model-hashes] nopDir does not exist: ${nopDir}`);
    process.exit(2);
  }
  const table = JSON.parse(embeddedJson(await readFile(dataPath, 'utf8')));
  if (table.pinnedCommit !== inv.pinnedCommit) {
    console.error(
      `[check-model-hashes] pinnedCommit drift: inventory ${inv.pinnedCommit} vs data face ${table.pinnedCommit}`,
    );
    process.exit(1);
  }

  const head = pinOverride ?? (await gitHead(nopDir));
  const atPin = head === inv.pinnedCommit;

  const missing = [];
  const mismatch = [];
  let checked = 0;
  let skippedBuild = 0;
  for (const item of inv.items) {
    if (isBuildCopy(item.path)) {
      skippedBuild += 1;
      continue; // registered carrier parity-wi4; never hash-recomputed
    }
    const full = path.join(nopDir, item.path);
    if (!existsSync(full)) {
      missing.push(item.path);
      continue;
    }
    checked += 1;
    const digest = sha256(await readFile(full));
    if (digest !== item.sha256) mismatch.push(item.path);
  }

  // Presence of a src item is always a hard failure regardless of HEAD.
  if (missing.length > 0) {
    console.error(`[check-model-hashes] FAIL: ${missing.length} src item(s) missing from nopDir (first: ${missing[0]})`);
    process.exit(1);
  }

  if (mismatch.length === 0) {
    console.log(
      `[check-model-hashes] ok: ${checked} src items sha256-verified against the inventory declaration ` +
        `(${skippedBuild} build copies skipped — registered carrier parity-wi4); ` +
        `nopDir HEAD ${head}${atPin ? ' (at pin)' : ' (drifted from pin, zero src-subset drift)'}.`,
    );
    process.exit(0);
  }

  if (atPin) {
    console.error(
      `[check-model-hashes] FAIL: nopDir HEAD is at the inventory pin ${inv.pinnedCommit} but ` +
        `${mismatch.length}/${checked} src item(s) drift from the declared sha256 (first: ${mismatch[0]})`,
    );
    process.exit(1);
  }

  // HEAD drift: named report, registered carrier, exit 0 (adjudication ⑦ —
  // the moving HEAD is not the lock face; regeneration belongs to parity-wi4).
  console.log(
    `[check-model-hashes] ok (drift-registered): nopDir HEAD ${head} drifted from inventory pin ` +
      `${inv.pinnedCommit}; ${mismatch.length}/${checked} src item(s) differ from the declared sha256 ` +
      `and are attributed to the pin drift, registered under carrier parity-wi4 ` +
      `(parity WI3 adjudication; regeneration at the new pin is that carrier's face). ` +
      `First drifted: ${mismatch[0]}.`,
  );
  for (const p of mismatch) console.log(`  drifted: ${p}`);
  process.exit(0);
}

const isDirect =
  process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);
if (isDirect) {
  await main();
}
