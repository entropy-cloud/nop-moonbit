#!/usr/bin/env node
// check-digest-consistency.mjs — nop-compat digest/pin/branch-token reference
// consistency gate (WI24 F-7, per WI23 audit adjudication).
//
// Scans the canonical-fact reference surfaces of both repos and asserts that
// every digest / pin / canonical-branch token is either:
//   - a prefix-consistent reference to a LIVE value (suite.json suiteDigest,
//     inventory pinnedCommit, Nop canonical branch HEAD via rev-parse), or
//   - a historical mention on an explicitly allowlisted line (history/audit
//     surfaces: re-anchor judgment records, audit receipt lines, frozen logs).
//
// Live values (three sources, per Draft Review Record binding constraints):
//   1. suite digest   = nop-compat/suite/suite.json `suiteDigest`,
//                      cross-checked by `validate-suite.mjs --digest` recompute
//   2. inventory pin  = suite/inventories/nop-builtin-models.json `pinnedCommit`
//   3. canonical HEAD = `git rev-parse HEAD` of the injected Nop worktree
//                      (env NOP_COMPAT_WORKTREE, default shared worktree path)
//
// Truncated prose forms (df0e242a…, 74cb4db6, d9323957) are matched by prefix
// normalization: any 8..40 lowercase-hex token is classified by checking it as
// a prefix of / equality with each live value.
//
// Exit codes: 0 consistent · 1 live-reference mismatch · 2 missing scan file.
// Run: node nop-compat/tools/check-digest-consistency.mjs
// Self-test: node --test nop-compat/tools/check-digest-consistency.test.mjs

import { readFile, readdir } from 'fs/promises';
import { spawnSync } from 'child_process';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = path.resolve(__dirname, '..', '..');
const SUITE_DIR = path.join(REPO_ROOT, 'nop-compat', 'suite');
const DEFAULT_NOP_WORKTREE =
  '/Volumes/data2/app/nop-entropy-wt/nop-compat-migration';

const NOP_WORKTREE = process.env.NOP_COMPAT_WORKTREE || DEFAULT_NOP_WORKTREE;
// Repo root override for self-test fixtures (defaults to the checkout root).
const REPO_ROOT_OVERRIDE = process.env.NOP_COMPAT_REPO_ROOT || '';

// Scan surfaces: repo-root-relative paths. The roadmap is section-exempted
// for its Deep Audit Record (frozen audit receipts legitimately contain old
// values); every other file is scanned whole with per-line allowlists below.
const SCAN_FILES = [
  'docs/architecture/nop-compat-suite.md',
  'nop-compat/README.md',
  'README.mbt.md',
  'docs/roadmaps/nop-compat-suite-roadmap.md',
  'nop-compat/MIGRATION.md',
  'docs/moonbit-guide/04-porting/java-to-moonbit.md',
];

// Lesson files are enumerated at scan time (docs/lessons/*.md) so that future
// lessons are scanned automatically; an absent lessons directory yields no
// extra surfaces (self-test fixtures do not carry one).
async function lessonScanFiles(repoRoot) {
  try {
    const names = await readdir(path.join(repoRoot, 'docs', 'lessons'));
    return names
      .filter((n) => n.endsWith('.md'))
      .sort()
      .map((n) => `docs/lessons/${n}`);
  } catch {
    return [];
  }
}

// Nop-side injected paths (resolved against NOP_WORKTREE).
const NOP_SCAN_FILES = [
  'docs-for-ai/01-repo-map/module-groups.md',
  'docs-for-ai/03-modules/nop-compat.md',
];

// Section-level exemptions: content between the start marker and the next
// '## ' heading is historical/audit surface and is dropped before line scans.
const SECTION_EXEMPT_STARTERS = ['## Deep Audit Record'];

// Per-line allowlist: a line matching any regex is a historical mention
// (re-anchor judgment records, frozen historical narrative, audit receipts).
// Kept explicit and minimal; do not widen without a recorded adjudication.
const LINE_ALLOWLIST = [
  /重锚判定记录/, // owner §7 WI24 tag re-anchor judgment (historical anchors)
  /历史锚点记录/, // pointers to the log record of old anchors
  /原锚 `23cddc2b`/, // nop-compat/README re-anchor bullet
  /重锚至/, // MIGRATION/README re-anchor wording
  /历史.*3b07d385|3b07d385…→/, // historical narrative deltas
  /录制 pin|录制时刻/, // recording-time pin evidence (baseline provenance)
  /`820abc8e/, // recording-time baseline pin (reports/baseline-wi18.json pinnedCommit evidence)
  /`1efa1c25/, // prior pin-generation chain mention (historical narration)
  /base `[0-9a-f]{8,}`/, // canonical branch base commit (fixed migration-time fact)
  /Nop commit [0-9a-f]{8,40}/, // first-case recording commit (historical provenance)
  /`d9323957/, // pre-WI24 canonical HEAD (corpus-carrier commit, superseded by F-3 docs sync commit 687ec179)
  /2147483648/, // prose number (2^31 exponent-wrap example, lesson 15) — a decimal magnitude, never a digest/pin/branch token
  /220 case @ v1\.0\.0\/digest/, // WI20 migration acceptance criterion (historical, pinned to the v1.0.0 freeze)
  /v1\.0 冻结字节自/, // Nop-side frozen worktree docs-for-ai canonical blurb (read-only repo; superseded wording stays at v1.0.0)
  /`suiteVersion` `1\.0\.0`，digest/, // Nop-side frozen docs-for-ai digest line (read-only repo, pre-WI4 wording)
  /`1bcb9c91f6/, // WI25 F5 predecessor canonical commit (superseded by tag nop-compat-v1.1.0 @ 8d1d72abfe)
  /`f26c21bd42/, // WI4 Phase 2 corpus-freeze predecessor commit (superseded by tag nop-compat-v1.1.0)
  /为历史锚点/, // explicit historical-anchor labeling (previous frozen values kept as history)
];

// Hex token: any full lowercase-hex run of ≥8 chars, bounded by non-hex on
// both sides (the full run must be consumed, otherwise a 64-char digest could
// never match — a bounded {8,40} matcher fails its trailing lookahead inside
// the run). Truncated prose forms (8–40 chars) classify by live-value prefix.
const HEX_TOKEN = /(?<![0-9a-f])[0-9a-f]{8,}(?![0-9a-f])/g;

function isHexPrefixOf(token, full) {
  return full === token || full.startsWith(token);
}

function run(cmd, args, opts = {}) {
  return spawnSync(cmd, args, { encoding: 'utf8', ...opts });
}

async function readIfExists(p) {
  try {
    return await readFile(p, 'utf8');
  } catch {
    return null;
  }
}

function stripExemptSections(text) {
  const lines = text.split('\n');
  const out = [];
  let exempt = false;
  for (const line of lines) {
    if (/^## /.test(line)) {
      exempt = SECTION_EXEMPT_STARTERS.some((starter) =>
        line.startsWith(starter),
      );
    }
    if (!exempt) out.push(line);
  }
  return out;
}

export async function collectProblems({ repoRoot = REPO_ROOT_OVERRIDE || REPO_ROOT, nopWorktree = NOP_WORKTREE } = {}) {
  const problems = [];

  // --- Live value source 1: suite.json digest + validate-suite cross-check.
  const suiteJsonPath = path.join(repoRoot, 'nop-compat', 'suite', 'suite.json');
  const suiteRaw = await readIfExists(suiteJsonPath);
  if (suiteRaw === null) {
    problems.push({ code: 2, message: `missing scan/live file: ${suiteJsonPath}` });
    return problems;
  }
  const liveDigest = JSON.parse(suiteRaw).suiteDigest;
  const validator = run(process.execPath, [
    path.join(__dirname, 'validate-suite.mjs'),
    path.join(repoRoot, 'nop-compat', 'suite'),
    '--digest',
  ]);
  const recomputed = (validator.stdout.match(/suiteDigest ([0-9a-f]{64})/) || [])[1];
  if (recomputed !== liveDigest) {
    // Digest-identity cross-check only: full corpus validity is the
    // validate-suite gate's own job (fixtures here may be minimal).
    problems.push({
      code: 1,
      message: `validate-suite --digest recompute (${recomputed ?? 'none'}) != suite.json suiteDigest (${liveDigest})`,
    });
  }

  // --- Live value source 2: inventory pin.
  const inventoryPath = path.join(
    repoRoot,
    'nop-compat',
    'suite',
    'inventories',
    'nop-builtin-models.json',
  );
  const invRaw = await readIfExists(inventoryPath);
  if (invRaw === null) {
    problems.push({ code: 2, message: `missing scan/live file: ${inventoryPath}` });
    return problems;
  }
  const livePin = JSON.parse(invRaw).pinnedCommit;

  // --- Live value source 3: canonical branch HEAD of the injected Nop path.
  const git = run('git', ['-C', nopWorktree, 'rev-parse', 'HEAD']);
  const liveHead = (git.stdout || '').trim();
  if (git.status !== 0 || !/^[0-9a-f]{40}$/.test(liveHead)) {
    problems.push({
      code: 2,
      message: `cannot resolve canonical branch HEAD via rev-parse on ${nopWorktree}`,
    });
    return problems;
  }

  const liveValues = [
    { kind: 'digest', value: liveDigest },
    { kind: 'pin', value: livePin },
    { kind: 'branch-head', value: liveHead },
  ];

  // --- Scan surfaces.
  const lessonFiles = await lessonScanFiles(repoRoot);
  const surfaces = [
    ...SCAN_FILES.map((rel) => ({ label: rel, file: path.join(repoRoot, rel) })),
    ...lessonFiles.map((rel) => ({ label: rel, file: path.join(repoRoot, rel) })),
    ...NOP_SCAN_FILES.map((rel) => ({
      label: `${rel} (nop worktree)`,
      file: path.join(nopWorktree, rel),
    })),
  ];

  for (const surface of surfaces) {
    const raw = await readIfExists(surface.file);
    if (raw === null) {
      problems.push({ code: 2, message: `missing scan file: ${surface.file}` });
      continue;
    }
    const lines = stripExemptSections(raw);
    lines.forEach((line, i) => {
      if (LINE_ALLOWLIST.some((re) => re.test(line))) return;
      for (const match of line.matchAll(HEX_TOKEN)) {
        const token = match[0];
        const hit = liveValues.find((lv) => isHexPrefixOf(token, lv.value));
        if (!hit) {
          problems.push({
            code: 1,
            message:
              `${surface.file}:${i + 1}: hex token '${token}' matches no live ` +
              `digest/pin/branch-head and is not on the historical allowlist`,
          });
        }
      }
    });
  }

  return problems;
}

export async function main() {
  const problems = await collectProblems();
  for (const p of problems) console.error(`[check-digest-consistency] ${p.message}`);
  if (problems.length === 0) {
    console.log('[check-digest-consistency] all digest/pin/branch references consistent.');
    return 0;
  }
  const code = problems.some((p) => p.code === 2) ? 2 : 1;
  console.error(`[check-digest-consistency] exit ${code} (${problems.length} problem(s))`);
  return code;
}

if (process.argv[1] && fileURLToPath(import.meta.url) === path.resolve(process.argv[1])) {
  main().then((code) => process.exit(code));
}
