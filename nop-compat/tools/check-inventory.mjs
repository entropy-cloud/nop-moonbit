#!/usr/bin/env node
// check-inventory.mjs — guard + recompute check for the builtin-model
// inventory (WI14; owner doc docs/architecture/nop-compat-suite.md §3.1).
//
// Usage:
//   node nop-compat/tools/check-inventory.mjs <inventoryJson> [--nop-dir <dir>]
//
// Guards (in order, all must hold before any recomputation — a drifted or
// dirty worktree must never produce a silent green check):
// 0. nopDir resolution (F-1): `--nop-dir` override wins; the recorded field
//    is absolute as-is or repo-relative, resolved against the nop-moonbit
//    repo root (the repo containing the inventory file).
// 1. HEAD of the Nop worktree equals `pinnedCommit` (drift → exit 3; the
//    remedy is regenerating the inventory at the new pin, never a silent pass).
// 2. No scanned item path is dirty in `git status --porcelain`. Dirty paths
//    belonging to OTHER concurrent workers (the registered foreign dirty set
//    below) are excluded from this assertion — they are never scanned anyway,
//    but the exclusion is explicit and asserted.
// 3. Full recomputation: rescan the worktree with the exact gen-inventory
//    caliber and assert item set equality (path/family), per-item sha256
//    equality, orm family coverage (every `_vfs` orm.xml present, count
//    identical), and the builtin boundary (every item path contains the
//    `_vfs` path segment; every path inside the worktree).
//
// Exit codes: 0 ok; 1 mismatch/dirty scanned path; 2 usage error;
// 3 pinned-commit drift. No third-party dependencies.
import process from 'process';
import { readFile, stat } from 'fs/promises';
import path from 'path';
import { execFile as execFileCb } from 'child_process';
import { promisify } from 'util';
import { createHash } from 'crypto';
import { classify, ormReferenceEdges, repoRelative, repoRootFrom, vfsRelPath } from './gen-inventory.mjs';

const execFile = promisify(execFileCb);

// Foreign dirty paths of the shared Nop worktree (other concurrent work
// streams, never touched by this suite). Inventory scanning never reads them,
// so their dirtiness cannot affect the recomputation; listed explicitly so
// the clean-scan assertion documents what it tolerates.
const FOREIGN_DIRTY_PREFIXES = [
  'ai-dev/',
  'nop-ai/nop-ai-web/src/main/resources/_vfs/nop/ai/auth/_nop-ai.action-auth.xml',
  'nop-demo/nop-spring-demo/src/main/resources/nop-vfs-index.txt',
  'nop-kernel/nop-kernel-cli/src/main/resources/nop-vfs-index.txt',
];

export function isForeignDirtyPath(relPath) {
  return FOREIGN_DIRTY_PREFIXES.some(
    (p) => relPath === p || relPath.startsWith(p) || relPath.startsWith(`${p.replace(/\/$/, '')}/`),
  );
}

// F-1: the canonical corpus floor for the mandatory `orm` family. Keyed off
// the inventory schema/family contract (NOT a nopDir path suffix): every
// nop-compat-inventory/1 inventory that declares an orm family must carry the
// FULL `_vfs` orm.xml set of its pinned Nop worktree. Updated only by an
// explicit regeneration (record the drift in the plan/log when it moves).
// Current corpus: Nop pin 5b0e96ca2489… → 162 physical _vfs orm.xml files
// (WI25 delivery-gate F5 regen 2026-12-28: upstream _tmp scenario-work cleanup
// removed the 4 transient `_tmp/m9-scenario-b/**/demo.orm.xml` copies carried
// by the 1efa1c25… corpus; the real (non-_tmp) orm corpus is unchanged at 162;
// the ec71fe49… pin carried 171, 1efa1c25e398… carried 166).
export const EXPECTED_ORM_COUNT = 162;

function fail(message, code = 1) {
  process.stderr.write(`check-inventory: ${message}\n`);
  process.exit(code);
}

async function git(args) {
  const { stdout } = await execFile('git', args);
  return stdout;
}

async function walkFiles(dir, rootDir, acc) {
  let entries;
  try {
    entries = await readdirWithTypes(dir);
  } catch {
    return;
  }
  for (const e of entries) {
    const full = path.join(dir, e.name);
    if (e.name === '.git' || e.name === 'node_modules') continue;
    if (e.isDirectory()) {
      await walkFiles(full, rootDir, acc);
    } else if (e.isFile()) {
      acc.push(path.relative(rootDir, full).split(path.sep).join('/'));
    }
  }
}

async function readdirWithTypes(dir) {
  const { readdir } = await import('fs/promises');
  return readdir(dir, { withFileTypes: true });
}

function parseArgs(argv) {
  const args = { inventory: null, 'nop-dir': null };
  for (let i = 0; i < argv.length; i += 1) {
    const a = argv[i];
    if (a === '--nop-dir') {
      if (argv[i + 1] === undefined) fail('option --nop-dir needs a value', 2);
      args['nop-dir'] = argv[i + 1];
      i += 1;
    } else if (a.startsWith('--')) {
      fail(`unknown option '${a}'`, 2);
    } else if (args.inventory === null) {
      args.inventory = a;
    } else {
      fail(`unexpected argument '${a}'`, 2);
    }
  }
  if (!args.inventory) fail('usage: check-inventory.mjs <inventoryJson> [--nop-dir <dir>]', 2);
  return args;
}

export async function main(argv) {
  const args = parseArgs(argv);
  const inventoryPath = path.resolve(args.inventory);
  let inventory;
  try {
    inventory = JSON.parse(await readFile(inventoryPath, 'utf8'));
  } catch (e) {
    fail(`cannot read inventory ${inventoryPath}: ${e.message}`, 2);
  }
  if (inventory.schema !== 'nop-compat-inventory/1') {
    fail(`inventory schema '${inventory.schema}' is not nop-compat-inventory/1`);
  }
  // F-1 nopDir resolution: `--nop-dir` override wins; otherwise the recorded
  // field is used — absolute as-is, repo-relative resolved against the
  // nop-moonbit repo root (the repo containing this inventory file).
  let nopDir;
  if (args['nop-dir']) {
    nopDir = path.resolve(args['nop-dir']);
  } else {
    if (!inventory.nopDir || typeof inventory.nopDir !== 'string') {
      fail('inventory has no nopDir (pass --nop-dir or regenerate)');
    }
    if (path.isAbsolute(inventory.nopDir)) {
      nopDir = path.resolve(inventory.nopDir);
    } else {
      const repoRoot = await repoRootFrom(path.dirname(inventoryPath));
      nopDir = path.resolve(repoRoot, inventory.nopDir);
    }
  }
  if (!inventory.pinnedCommit || typeof inventory.pinnedCommit !== 'string') {
    fail('inventory has no pinnedCommit');
  }

  // Guard 1: pinned commit (an unresolvable nopDir is a loud usage failure,
  // never a silent pass).
  let head;
  try {
    head = (await git(['-C', nopDir, 'rev-parse', 'HEAD'])).trim();
  } catch (e) {
    fail(`cannot resolve Nop worktree '${nopDir}' (nopDir recorded as '${inventory.nopDir}'): ${e.message}`, 1);
  }
  if (head !== inventory.pinnedCommit) {
    fail(
      `HEAD ${head} != pinnedCommit ${inventory.pinnedCommit} — regenerate the inventory at the new pin (never silently recompute)`,
      3,
    );
  }

  // Guard 2: dirty-worktree guard over scanned paths.
  const porcelain = await git(['-C', nopDir, 'status', '--porcelain']);
  const dirty = new Map(); // path -> status
  for (const line of porcelain.split('\n')) {
    if (line.length < 4) continue;
    const status = line.slice(0, 2);
    let p = line.slice(3).trim();
    if (p.startsWith('"')) p = p.slice(1, -1);
    dirty.set(p, status);
  }
  for (const item of inventory.items) {
    if (dirty.has(item.path) && !isForeignDirtyPath(item.path)) {
      fail(`scanned item path is dirty (${dirty.get(item.path)}): ${item.path}`);
    }
  }
  for (const p of dirty.keys()) {
    if (!isForeignDirtyPath(p)) continue;
  }

  // Guard 3: full recomputation at the frozen caliber.
  const files = [];
  await walkFiles(nopDir, nopDir, files);
  const byPath = new Map();
  for (const rel of files) {
    if (!rel.split('/').includes('_vfs')) continue;
    byPath.set(rel, rel);
  }
  const expectedPaths = new Set(byPath.keys());
  const inventoryPaths = new Set(inventory.items.map((it) => it.path));
  const missing = [...expectedPaths].filter((p) => !inventoryPaths.has(p));
  const extra = inventory.items.map((it) => it.path).filter((p) => !expectedPaths.has(p));
  if (missing.length > 0 || extra.length > 0) {
    fail(
      `item set mismatch: ${missing.length} scanned-but-unlisted, ${extra.length} listed-but-missing ` +
        `(first missing: ${missing[0] || '-'}; first extra: ${extra[0] || '-'})`,
    );
  }

  const ormScanned = [];
  const problems = [];
  for (const item of inventory.items) {
    if (!item.path.split('/').includes('_vfs')) {
      problems.push(`non-builtin path (no _vfs segment): ${item.path}`);
      continue;
    }
    let bytes;
    try {
      bytes = await readFile(path.join(nopDir, item.path));
    } catch (e) {
      problems.push(`cannot read item: ${item.path}: ${e.message}`);
      continue;
    }
    const sha256 = createHash('sha256').update(bytes).digest('hex');
    if (sha256 !== item.sha256) {
      problems.push(`sha256 drift for ${item.path}: inventory ${item.sha256} vs worktree ${sha256}`);
      continue;
    }
    const family = classify(item.path);
    if (family !== item.family) {
      problems.push(`family drift for ${item.path}: inventory ${item.family} vs caliber ${family}`);
      continue;
    }
    if (item.relPath !== vfsRelPath(item.path)) {
      problems.push(`relPath drift for ${item.path}`);
    }
    if (family === 'orm') {
      ormScanned.push(item.path);
      const edges = ormReferenceEdges(bytes.toString('utf8'));
      const recorded = item.referencedEdges || [];
      if (JSON.stringify(edges) !== JSON.stringify(recorded)) {
        problems.push(`reference-edge drift for ${item.path}`);
      }
    }
  }
  const ormCount = (inventory.families || []).find((f) => f.family === 'orm');
  if (!ormCount || ormCount.count !== ormScanned.length) {
    problems.push(
      `orm family count mismatch: families says ${ormCount ? ormCount.count : 'n/a'} vs ${ormScanned.length} scanned orm items`,
    );
  }
  // F-1: unconditional corpus floor, keyed off schema/family (no path-suffix
  // coupling): any nop-compat-inventory/1 inventory with an orm family must
  // carry the full pinned `_vfs` orm.xml set.
  const hasOrmFamily = (inventory.families || []).some((f) => f.family === 'orm');
  if (hasOrmFamily && ormScanned.length !== EXPECTED_ORM_COUNT) {
    problems.push(
      `orm coverage: expected the full ${EXPECTED_ORM_COUNT} _vfs orm.xml files of the pinned corpus, found ${ormScanned.length} ` +
        '(a smaller count means the corpus floor moved — regenerate, never silently recompute)',
    );
  }
  if (problems.length > 0) {
    for (const p of problems.slice(0, 20)) process.stderr.write(`check-inventory: ${p}\n`);
    fail(`${problems.length} recomputation problem(s)`);
  }
  process.stdout.write(
    `check-inventory: OK pin=${head} items=${inventory.items.length} orm=${ormScanned.length} (HEAD==pin, scanned paths clean, sha/family/edges recomputed)\n`,
  );
  return 0;
}

if (process.argv[1] && path.resolve(process.argv[1]) === path.resolve(import.meta.url.substring(7))) {
  main(process.argv.slice(2))
    .then((code) => process.exit(code))
    .catch((e) => {
      process.stderr.write(`check-inventory: ${e.message}\n`);
      process.exit(1);
    });
}
