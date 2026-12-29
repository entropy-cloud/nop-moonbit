#!/usr/bin/env node
// check-xbiz-closure.mjs — 912-item builtin xbiz (BizModel) closure guard
// (WI4, model-compat; plan
// docs/plans/nop-model-compat/2026-12-29-8800-wi4-model-xbiz-compat-plan.md
// Closed Adjudication ①–⑧). Same shape as WI2 check-orm-closure.mjs.
//
// Usage:
//   node nop-compat/tools/check-xbiz-closure.mjs [--inventory <json>] [--nop-dir <dir>]
//
// Adjudication faces (all fail-closed, zero silent omission, no skip
// downgrade — adjudication ⑥):
// ① 912 = 456 src (445 src/main + 11 src/test) + 456 build copies over 20
//   upstream modules; 456 unique relPaths pair 1:1 (each relPath exactly one
//   src + one target path item) — pairing stays per path item, never
//   per-relPath aggregation.
// ② build-456 endorsement-by-pairing (WI2 adjudication ② mechanism verbatim):
//   every build copy (`/target/classes/`↔`/src/main/resources/`,
//   `/target/test-classes/`↔`/src/test/resources/`) must pair with its src
//   side item and match by LIVE on-disk sha256 (never pin text), also
//   reconciled against the inventory record (three-way equality). Paired +
//   same-sha ⇒ the item counts as validated WITHOUT semantic recompute.
//   Unpaired / sha-mismatch ⇒ exit 1.
// ③ src-456 full load = the WI bar (zero sampling): strict XML parse → root
//   `<biz>` → `x:schema="/nop/schema/biz/xbiz.xdef"` mount contract →
//   required faces (action/loader/arg `name`, tcc `cancelMethod`, observe
//   `id/from/eventPattern`) → boolean default faces (`!boolean=false` family
//   restricted to true/false) → `x:extends` wire-only chain resolution
//   (relative sibling `_X.xbiz` fragments / absolute paths / `super` → delta
//   stripped base; the xdef:default-extends target
//   `/nop/core/defaults/default.xbiz` does NOT exist anywhere in the repo —
//   XDefinition.java:70-75 ignore-unknown-default-extends face, recorded and
//   pinned: if the resource appears, exit 1). Deep semantic faces
//   (bo:/auth/txn/tcc/maker-checker/cache/interceptor/observes) are
//   PROJECTION LEVEL: attribute/child presence + type face only — no state
//   machine execution, no txn wrapping, no auth enforcement (service-runtime
//   WI2/WI4 boundary, adjudication ⑤).
// ④ Operation projection face: query/mutation/subscription project graphql
//   operations; the internal `action` (xbiz.xdef L79 note verbatim 「内部函数，
//   不对外暴露为graphql操作」) is registered, NEVER projected — counted
//   separately here.
// ⑤ Guard liveness: constants frozen here; count drift / pairing drift /
//   unresolved extends / tampered disk bytes ⇒ exit 1.
//
// Upstream anchors (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2):
//   nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/biz/xbiz.xdef (116 lines)
//   nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/schema/auth.xdef
//   nop-service-framework/nop-biz/src/main/java/io/nop/biz/model/
//
// The Nop worktree (nopDir) is READ-ONLY. Exit codes: 0 ok; 1 guard
// violation; 2 usage/environment error. No third-party dependencies.
import process from 'process';
import { readFile } from 'fs/promises';
import path from 'path';
import { fileURLToPath } from 'url';
import {
  isBuildCopy,
  pairCounterpart,
  stripDelta,
  sha256,
  parseXml,
} from './check-orm-closure.mjs';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = path.resolve(HERE, '..', '..');
const DEFAULT_INVENTORY = path.join(
  REPO_ROOT,
  'nop-compat/suite/inventories/nop-builtin-models.json',
);

export const EXPECTED_XBIZ_COUNT = 912;
export const EXPECTED_SRC_COUNT = 456;
export const EXPECTED_SRC_MAIN_COUNT = 445;
export const EXPECTED_SRC_TEST_COUNT = 11;
export const EXPECTED_BUILD_COUNT = 456;
export const EXPECTED_UNIQUE_REL_PATHS = 456;
export const EXPECTED_DELTA_XBIZ_ITEMS = 10;
export const EXPECTED_DELTA_SRC_ITEMS = 5;
export const EXPECTED_EXTENDS_MODELS = 230;
export const EXPECTED_EXTENDS_FRAGMENTS = 220;
export const EXPECTED_EXTENDS_RESOLVED_EDGES = 228;
export const EXPECTED_EXTENDS_SUPER_EDGES = 4;
// Operation projection face counts over the src corpus (adjudication ③/④,
// reviewer-measured): internal action registered-not-projected.
export const EXPECTED_QUERY_ACTIONS = 15;
export const EXPECTED_MUTATION_ACTIONS = 62;
export const EXPECTED_SUBSCRIPTION_ACTIONS = 0;
export const EXPECTED_INTERNAL_ACTIONS = 1;
export const EXPECTED_LOADERS = 2;
export const EXPECTED_AUTH_DECLS = 66; // actions+loaders root-declared <auth> (raw element count)
export const EXPECTED_TRIGGER_MUTATIONS = 2;
export const EXPECTED_GEN_EXTENDS = 224;
export const EXPECTED_POST_EXTENDS = 225;
export const EXPECTED_BO_DECL_ELEMENTS = 4;
export const EXPECTED_STATE_MACHINES = 2;

export const XBI_SCHEMA = '/nop/schema/biz/xbiz.xdef';
export const XDEF_DEFAULT_EXTENDS = '/nop/core/defaults/default.xbiz';
export const XDEF_CHECK_NS = 'graphql,task,bo';

// Boolean default faces (`!boolean=false` family / plain boolean): the value
// must be exactly true|false when present (type face, adjudication ③).
const BOOL_FACES = new Map([
  ['query', ['disabled', 'idempotent', 'safe', 'async', 'bizSequential']],
  ['mutation', ['disabled', 'idempotent', 'safe', 'async', 'bizSequential', 'bo:triggerStateChange']],
  ['subscription', ['disabled', 'idempotent', 'safe', 'async', 'bizSequential']],
  ['action', ['disabled', 'idempotent', 'safe', 'async', 'bizSequential']],
  ['loader', ['disabled', 'autoCreateField']],
  ['auth', ['publicAccess', 'skipWhenNoAuth']],
  ['txn', ['transactional']],
]);
// Required faces (`!attr`): parse-time fail-closed.
const REQUIRED_FACES = new Map([
  ['query', ['name']],
  ['mutation', ['name']],
  ['subscription', ['name']],
  ['action', ['name']],
  ['loader', ['name']],
  ['arg', ['name']],
  ['tcc', ['cancelMethod']],
  ['observe', ['id', 'from', 'eventPattern']],
  ['interceptor', ['name']],
]);

function walkElements(el, fn) {
  fn(el);
  for (const c of el.children) walkElements(c, fn);
}

// Root-level `x:extends` comma-separated multi-target list (corpus-proven
// form: `_NopMetaDataContract.xbiz, /nop/wf/base/approval-support.xbiz`).
export function extractExtendsTargets(text) {
  const m = /<biz\b[^>]*x:extends="([^"]*)"/.exec(text);
  if (!m) return [];
  return m[1]
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);
}

// x:extends wire-only resolution (adjudication ③): `super` on a `_delta`
// model resolves the delta-stripped base resource (production delta
// semantics); `super` on a base model is the xdsl super-prototype namespace
// face (recorded, never unresolved); relative targets join the model's
// non-delta directory; absolute targets are vfs relPaths. Unresolved ⇒ Error
// (fail-closed at the caller).
export function resolveExtendsTarget(target, homeRelPath, hasRel) {
  if (target === 'super') {
    if (homeRelPath.startsWith('_delta/')) {
      const base = stripDelta(homeRelPath);
      if (!hasRel(base)) {
        throw Error(`xbiz-closure: unresolved x:extends='super' base '${base}' from ${homeRelPath}`);
      }
      return { kind: 'super-base', target: base };
    }
    return { kind: 'super-namespace', target };
  }
  const dest = target.startsWith('/')
    ? target.slice(1)
    : (() => {
        const segs = stripDelta(homeRelPath).split('/');
        segs.pop();
        const dir = segs.join('/');
        return dir === '' ? target : `${dir}/${target}`;
      })();
  if (!hasRel(dest)) {
    throw Error(
      `xbiz-closure: unresolved x:extends '${target}' from ${homeRelPath} (looked up ${dest})`,
    );
  }
  return { kind: 'resolved', target: dest };
}

// Required-face + boolean-face check over one parsed model tree. Returns an
// array of violation strings (empty = green).
export function faceViolations(tree) {
  const out = [];
  walkElements(tree, (el) => {
    const req = REQUIRED_FACES.get(el.tag);
    if (req) {
      for (const attr of req) {
        const v = el.attrs[attr];
        if (v === undefined) out.push(`${el.tag}: missing required attr '${attr}'`);
        else if (v === '') out.push(`${el.tag}: empty required attr '${attr}'`);
      }
    }
    const bools = BOOL_FACES.get(el.tag);
    if (bools) {
      for (const attr of bools) {
        const v = el.attrs[attr];
        if (v !== undefined && v !== 'true' && v !== 'false') {
          out.push(`${el.tag}: attr '${attr}'='${v}' violates boolean face`);
        }
      }
    }
    if (el.tag === 'interceptor') {
      const order = el.attrs.order;
      if (order !== undefined && !/^-?\d+$/.test(order)) {
        out.push(`interceptor: attr 'order'='${order}' violates !int face`);
      }
    }
  });
  return out;
}

// Unique-attr face: arg.name unique per action/loader (xdef:unique-attr).
export function uniqueAttrViolations(tree) {
  const out = [];
  const perAction = (el, scope) => {
    const seen = new Set();
    for (const c of el.children) {
      if (c.tag !== 'arg') continue;
      const name = c.attrs.name ?? '';
      if (seen.has(name)) out.push(`${scope}.${el.tag}.${name}: duplicate arg name`);
      seen.add(name);
    }
  };
  walkElements(tree, (el) => {
    if (['query', 'mutation', 'subscription', 'action', 'loader'].includes(el.tag)) {
      perAction(el, tree.relPathHint ?? 'model');
    }
  });
  return out;
}

function argValue(argv, flag) {
  const i = argv.indexOf(flag);
  return i >= 0 ? argv[i + 1] : undefined;
}

function err(msg) {
  process.stderr.write(`[check-xbiz-closure] FAIL: ${msg}\n`);
  process.exit(1);
}

export async function main(argv = process.argv.slice(2)) {
  const inventoryPath = argValue(argv, '--inventory') ?? DEFAULT_INVENTORY;
  const nopDir = argValue('--nop-dir') ?? '../nop-entropy-wt/nop-entropy-master';
  if (argv.some((a) => a.startsWith('--') && !['--inventory', '--nop-dir'].includes(a))) {
    process.stderr.write('usage: check-xbiz-closure.mjs [--inventory <json>] [--nop-dir <dir>]\n');
    process.exit(2);
  }

  const inv = JSON.parse(await readFile(inventoryPath, 'utf8'));
  if (inv.schema !== 'nop-compat-inventory/1') {
    err(`inventory schema '${inv.schema}' is not nop-compat-inventory/1`);
  }
  const xbiz = inv.items.filter((it) => it.family === 'xbiz');
  // Adjudication ⑥ fail-closed count guard
  if (xbiz.length !== EXPECTED_XBIZ_COUNT) {
    err(`xbiz family count ${xbiz.length} != EXPECTED_XBIZ_COUNT ${EXPECTED_XBIZ_COUNT}`);
  }
  const src = xbiz.filter((it) => !isBuildCopy(it.path));
  const build = xbiz.filter((it) => isBuildCopy(it.path));
  const srcMain = src.filter((it) => it.path.includes('/src/main/'));
  const srcTest = src.filter((it) => it.path.includes('/src/test/'));
  if (
    src.length !== EXPECTED_SRC_COUNT ||
    build.length !== EXPECTED_BUILD_COUNT ||
    srcMain.length !== EXPECTED_SRC_MAIN_COUNT ||
    srcTest.length !== EXPECTED_SRC_TEST_COUNT
  ) {
    err(
      `src/build split ${src.length}/${build.length} (src/main ${srcMain.length}, src/test ${srcTest.length}) ` +
        `!= ${EXPECTED_SRC_COUNT}/${EXPECTED_BUILD_COUNT} (${EXPECTED_SRC_MAIN_COUNT}+${EXPECTED_SRC_TEST_COUNT})`,
    );
  }
  const relCounts = new Map();
  for (const it of xbiz) relCounts.set(it.relPath, (relCounts.get(it.relPath) ?? 0) + 1);
  for (const [rel, n] of relCounts) {
    if (n !== 2) err(`relPath '${rel}' has ${n} path items, expected exactly 2 (1:1 pairing)`);
  }
  if (relCounts.size !== EXPECTED_UNIQUE_REL_PATHS) {
    err(`unique relPaths ${relCounts.size} != ${EXPECTED_UNIQUE_REL_PATHS}`);
  }
  const deltaItems = xbiz.filter((it) => it.path.includes('_delta'));
  if (deltaItems.length !== EXPECTED_DELTA_XBIZ_ITEMS) {
    err(`_delta xbiz items ${deltaItems.length} != ${EXPECTED_DELTA_XBIZ_ITEMS}`);
  }
  const deltaSrc = deltaItems.filter((it) => !isBuildCopy(it.path));
  if (deltaSrc.length !== EXPECTED_DELTA_SRC_ITEMS) {
    err(`_delta src xbiz items ${deltaSrc.length} != ${EXPECTED_DELTA_SRC_ITEMS}`);
  }

  // Adjudication ② build-456 endorsement-by-pairing (LIVE disk sha equality,
  // three-way with the inventory record)
  const byPath = new Map(xbiz.map((it) => [it.path, it]));
  let paired = 0;
  for (const it of build) {
    const counterpart = pairCounterpart(it.path);
    if (!counterpart) err(`build item '${it.path}' has no pairing segment pair (adjudication ②)`);
    const srcItem = byPath.get(counterpart);
    if (!srcItem) err(`build item '${it.path}' has no src counterpart '${counterpart}'`);
    const buildSha = sha256(await readFile(path.join(nopDir, it.path)));
    const srcSha = sha256(await readFile(path.join(nopDir, srcItem.path)));
    if (buildSha !== srcSha) {
      err(`pairing sha mismatch: '${it.path}' (${buildSha}) vs '${srcItem.path}' (${srcSha})`);
    }
    if (srcItem.sha256 !== srcSha || it.sha256 !== buildSha) {
      err(`inventory sha drift for '${it.path}' / '${srcItem.path}'`);
    }
    paired += 1;
  }
  if (paired !== EXPECTED_BUILD_COUNT) {
    err(`endorsed pairs ${paired} != ${EXPECTED_BUILD_COUNT}`);
  }

  // Booted VFS face over the xbiz family (resolution map: all 912 path items)
  const relPaths = new Set(xbiz.map((it) => it.relPath));

  // src-456 full load (adjudication ③, zero sampling)
  const stats = {
    parsed: 0,
    schemaMounted: 0,
    extendsModels: 0,
    extendsResolved: 0,
    extendsSuper: 0,
    fragments: 0,
    queries: 0,
    mutations: 0,
    subscriptions: 0,
    internalActions: 0,
    loaders: 0,
    authDecls: 0,
    triggerMutations: 0,
    genExtends: 0,
    postExtends: 0,
    boDeclElements: 0,
    stateMachines: 0,
  };
  for (const it of src) {
    const text = await readFile(path.join(nopDir, it.path), 'utf8');
    const tree = parseXml(text, it.relPath);
    tree.relPathHint = it.relPath;
    if (tree.tag !== 'biz') {
      err(`model '${it.relPath}' root tag is '${tree.tag}', expected 'biz' (xdef-validate)`);
    }
    const schema = tree.attrs['x:schema'];
    if (!schema) err(`model '${it.relPath}' lacks x:schema (mount contract, adjudication ③)`);
    if (schema !== XBI_SCHEMA) {
      err(`model '${it.relPath}' x:schema '${schema}' != '${XBI_SCHEMA}'`);
    }
    stats.schemaMounted += 1;
    const violations = [...faceViolations(tree), ...uniqueAttrViolations(tree)];
    if (violations.length > 0) {
      err(`model '${it.relPath}' face violations: ${violations.join('; ')}`);
    }
    stats.parsed += 1;
    const base = it.relPath.split('/').pop();
    if (base.startsWith('_')) stats.fragments += 1;
    if (it.path.includes('_delta')) stats.deltaSrcModels = (stats.deltaSrcModels ?? 0) + 1;
    const targets = extractExtendsTargets(text);
    if (targets.length > 0) stats.extendsModels += 1;
    for (const target of targets) {
      const r = resolveExtendsTarget(target, it.relPath, (rel) => relPaths.has(rel));
      if (r.kind === 'resolved') stats.extendsResolved += 1;
      else stats.extendsSuper += 1;
    }
    const actions = tree.children.find((c) => c.tag === 'actions');
    if (actions) {
      for (const c of actions.children) {
        if (c.tag === 'query') stats.queries += 1;
        else if (c.tag === 'mutation') {
          stats.mutations += 1;
          if (c.attrs['bo:triggerStateChange'] === 'true') stats.triggerMutations += 1;
        } else if (c.tag === 'subscription') stats.subscriptions += 1;
        else if (c.tag === 'action') stats.internalActions += 1;
      }
    }
    const loaders = tree.children.find((c) => c.tag === 'loaders');
    if (loaders) stats.loaders += loaders.children.filter((c) => c.tag === 'loader').length;
    const countTag = (el, prefix) => {
      let n = el.tag.startsWith(prefix) ? 1 : 0;
      for (const c of el.children) n += countTag(c, prefix);
      return n;
    };
    stats.boDeclElements += countTag(tree, 'bo:');
    // auth declared directly on root-level actions/loaders children
    // (projection face == raw element count in this corpus)
    let authDeclared = 0;
    for (const group of ['actions', 'loaders']) {
      const g = tree.children.find((c) => c.tag === group);
      if (!g) continue;
      for (const el of g.children) {
        authDeclared += el.children.filter((c) => c.tag === 'auth').length;
      }
    }
    stats.authDecls += authDeclared;
    if (tree.children.some((c) => c.tag === 'x:gen-extends')) stats.genExtends += 1;
    if (tree.children.some((c) => c.tag === 'x:post-extends')) stats.postExtends += 1;
    if (tree.children.some((c) => c.tag === 'state-machine')) stats.stateMachines += 1;
  }
  if (stats.parsed !== EXPECTED_SRC_COUNT) {
    err(`src models parsed ${stats.parsed} != ${EXPECTED_SRC_COUNT} (zero silent omission)`);
  }
  // Frozen corpus anchors (adjudication ③/④ reviewer-measured, live recount)
  const anchors = {
    extendsModels: [stats.extendsModels, EXPECTED_EXTENDS_MODELS],
    fragments: [stats.fragments, EXPECTED_EXTENDS_FRAGMENTS],
    extendsResolved: [stats.extendsResolved, EXPECTED_EXTENDS_RESOLVED_EDGES],
    extendsSuper: [stats.extendsSuper, EXPECTED_EXTENDS_SUPER_EDGES],
    queries: [stats.queries, EXPECTED_QUERY_ACTIONS],
    mutations: [stats.mutations, EXPECTED_MUTATION_ACTIONS],
    subscriptions: [stats.subscriptions, EXPECTED_SUBSCRIPTION_ACTIONS],
    internalActions: [stats.internalActions, EXPECTED_INTERNAL_ACTIONS],
    loaders: [stats.loaders, EXPECTED_LOADERS],
    authDecls: [stats.authDecls, EXPECTED_AUTH_DECLS],
    triggerMutations: [stats.triggerMutations, EXPECTED_TRIGGER_MUTATIONS],
    genExtends: [stats.genExtends, EXPECTED_GEN_EXTENDS],
    postExtends: [stats.postExtends, EXPECTED_POST_EXTENDS],
    boDeclElements: [stats.boDeclElements, EXPECTED_BO_DECL_ELEMENTS],
    stateMachines: [stats.stateMachines, EXPECTED_STATE_MACHINES],
  };
  for (const [k, [got, want]] of Object.entries(anchors)) {
    if (got !== want) err(`corpus anchor ${k} = ${got} != frozen ${want}`);
  }

  // Mounted contract face: the xdef itself + the ignore-unknown default-extends
  // observable fact (adjudication ③; if the resource ever exists, exit 1 —
  // the pin forbids inventing the file).
  const xdefItem = inv.items.find((it) => it.relPath === 'nop/schema/biz/xbiz.xdef');
  if (!xdefItem) err('mounted xdef contract missing: /nop/schema/biz/xbiz.xdef');
  const xdefTree = parseXml(await readFile(path.join(nopDir, xdefItem.path), 'utf8'), xdefItem.relPath);
  if (xdefTree.tag !== 'biz') err(`xbiz.xdef root tag '${xdefTree.tag}' != 'biz'`);
  if (xdefTree.attrs['xdef:check-ns'] !== XDEF_CHECK_NS) {
    err(`xbiz.xdef xdef:check-ns '${xdefTree.attrs['xdef:check-ns']}' != '${XDEF_CHECK_NS}'`);
  }
  if (xdefTree.attrs['graphql:base'] !== 'csv-set') {
    err(`xbiz.xdef graphql:base '${xdefTree.attrs['graphql:base']}' != 'csv-set'`);
  }
  const defExt = xdefTree.attrs['xdef:default-extends'];
  if (defExt !== XDEF_DEFAULT_EXTENDS) {
    err(`xbiz.xdef xdef:default-extends '${defExt}' != '${XDEF_DEFAULT_EXTENDS}'`);
  }
  const defExtDisk = path.join(nopDir, '_vfs', XDEF_DEFAULT_EXTENDS.replace(/^\//, ''));
  let defExtExists = false;
  try {
    await readFile(defExtDisk);
    defExtExists = true;
  } catch {
    defExtExists = false;
  }
  if (relPaths.has(XDEF_DEFAULT_EXTENDS.replace(/^\//, ''))) defExtExists = true;
  if (defExtExists) {
    err(`xdef:default-extends target '${XDEF_DEFAULT_EXTENDS}' exists — ignore-unknown face violated (pin: resource must NOT exist)`);
  }

  const summary = {
    schema: 'nop-compat-xbiz-closure/1',
    pinnedCommit: inv.pinnedCommit,
    inventoryPath: path.relative(REPO_ROOT, inventoryPath),
    expectedXbizCount: EXPECTED_XBIZ_COUNT,
    xbizTotal: xbiz.length,
    srcTotal: src.length,
    srcMain: srcMain.length,
    srcTest: srcTest.length,
    buildTotal: build.length,
    pairedEndorsed: paired,
    uniqueRelPaths: relCounts.size,
    deltaItems: deltaItems.length,
    deltaSrcItems: deltaSrc.length,
    closure: {
      modelsParsed: stats.parsed,
      schemaMounted: stats.schemaMounted,
      extendsModels: stats.extendsModels,
      extendsResolved: stats.extendsResolved,
      extendsSuper: stats.extendsSuper,
      fragments: stats.fragments,
      queries: stats.queries,
      mutations: stats.mutations,
      subscriptions: stats.subscriptions,
      internalRegistered: stats.internalActions,
      loaders: stats.loaders,
      authDecls: stats.authDecls,
      triggerMutations: stats.triggerMutations,
      genExtends: stats.genExtends,
      postExtends: stats.postExtends,
      boDeclElements: stats.boDeclElements,
      stateMachines: stats.stateMachines,
      unresolved: 0,
    },
    projection: {
      level: 'model-contract-only',
      runtimeBoundary: 'nop-service-runtime-compat WI2 (invoke/txn/auth enforcement) + modules/nop-biz runtime face',
      graphqlSchemaGeneration: 'api WI1',
      codegenGenerateHalf: 'WI5',
    },
    defaultExtendsFace: {
      target: XDEF_DEFAULT_EXTENDS,
      existsOnDisk: defExtExists,
      semantic: 'XDefinition.java:70-75 nop.xdef.ignore-unknown-default-extends (missing resource ignored)',
    },
    xdefContract: {
      relPath: 'nop/schema/biz/xbiz.xdef',
      checkNs: XDEF_CHECK_NS,
      graphqlBase: 'csv-set',
    },
  };
  process.stdout.write(
    `[check-xbiz-closure] 912/912 closed: src 456 full-load/xdef-validated ` +
      `(extends 230 models → 228 resolved + 4 super, fragments 220, delta src 5, unresolved 0) + ` +
      `build 456/456 same-sha pairing endorsed (three-way with inventory)\n` +
      `[check-xbiz-closure] projection face: query 15 / mutation 62 (bo:triggerStateChange 2) / ` +
      `subscription 0 / internal registered 1 (not projected) / loader 2 / auth 66 / ` +
      `gen-extends 224 / post-extends 225 / bo: decl elements 4 / state-machine 2\n` +
      `[check-xbiz-closure] default-extends face: '${XDEF_DEFAULT_EXTENDS}' absent on disk → ` +
      `ignored (XDefinition.java:70-75)\n`,
  );
  process.exit(0);
}

const isMain = process.argv[1] && path.resolve(process.argv[1]) === path.resolve(fileURLToPath(import.meta.url));
if (isMain) {
  await main();
}
