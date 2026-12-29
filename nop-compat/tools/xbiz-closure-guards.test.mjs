// xbiz-closure-guards.test.mjs — node --test self-test for the WI4 xbiz
// (BizModel) closure guard pure faces (check-xbiz-closure.mjs). Fixture-based
// and anchor-constant assertions plus fail-closed liveness probes (count
// drift, unresolved extends, boolean-face violation, usage error, and the
// pinned default-extends observable fact). Plan Closed Adjudication ①–⑧.
import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, rm, mkdir, writeFile } from 'fs/promises';
import { tmpdir } from 'os';
import path from 'path';
import { fileURLToPath } from 'url';
import {
  EXPECTED_XBIZ_COUNT,
  EXPECTED_SRC_COUNT,
  EXPECTED_BUILD_COUNT,
  EXPECTED_DELTA_XBIZ_ITEMS,
  EXPECTED_EXTENDS_MODELS,
  EXPECTED_EXTENDS_FRAGMENTS,
  EXPECTED_INTERNAL_ACTIONS,
  XBI_SCHEMA,
  XDEF_DEFAULT_EXTENDS,
  XDEF_CHECK_NS,
  extractExtendsTargets,
  resolveExtendsTarget,
  faceViolations,
  uniqueAttrViolations,
  main,
} from './check-xbiz-closure.mjs';
import { parseXml } from './check-orm-closure.mjs';

async function runMain(fn, argv) {
  const origExit = process.exit;
  let code = null;
  process.exit = (c) => {
    throw Object.assign(new Error(`exit ${c}`), { exitCode: c });
  };
  const origErr = process.stderr.write.bind(process.stderr);
  process.stderr.write = () => true;
  try {
    await fn(argv);
    code = 0;
  } catch (e) {
    if (e.exitCode !== undefined) code = e.exitCode;
    else throw e;
  } finally {
    process.exit = origExit;
    process.stderr.write = origErr;
  }
  return code;
}

test('adjudication probe constants are frozen', () => {
  assert.equal(EXPECTED_XBIZ_COUNT, 912);
  assert.equal(EXPECTED_SRC_COUNT, 456);
  assert.equal(EXPECTED_BUILD_COUNT, 456);
  assert.equal(EXPECTED_DELTA_XBIZ_ITEMS, 10);
  assert.equal(EXPECTED_EXTENDS_MODELS, 230);
  assert.equal(EXPECTED_EXTENDS_FRAGMENTS, 220);
  assert.equal(EXPECTED_INTERNAL_ACTIONS, 1);
  assert.equal(XBI_SCHEMA, '/nop/schema/biz/xbiz.xdef');
  assert.equal(XDEF_CHECK_NS, 'graphql,task,bo');
  assert.equal(XDEF_DEFAULT_EXTENDS, '/nop/core/defaults/default.xbiz');
});

test('extractExtendsTargets parses the comma multi-target form', () => {
  assert.deepEqual(extractExtendsTargets('<biz x:schema="x"><actions/></biz>'), []);
  assert.deepEqual(
    extractExtendsTargets(
      '<biz x:extends="_NopMetaDataContract.xbiz, /nop/wf/base/approval-support.xbiz"/>',
    ),
    ['_NopMetaDataContract.xbiz', '/nop/wf/base/approval-support.xbiz'],
  );
  assert.deepEqual(extractExtendsTargets('<biz x:extends="super"/>'), ['super']);
  assert.deepEqual(extractExtendsTargets('<biz x:extends="_NopAuthUser.xbiz"/>'), ['_NopAuthUser.xbiz']);
});

test('resolveExtendsTarget: sibling fragment / absolute / super-delta / super-namespace / fail-closed', () => {
  const has = (rel) => ['nop/x/_Base.xbiz', 'nop/wf/base/approval-support.xbiz', 'nop/x/App.xbiz'].includes(rel);
  assert.deepEqual(resolveExtendsTarget('_Base.xbiz', 'nop/x/App.xbiz', has), {
    kind: 'resolved',
    target: 'nop/x/_Base.xbiz',
  });
  assert.deepEqual(
    resolveExtendsTarget('/nop/wf/base/approval-support.xbiz', 'nop/wf/model/NopWfApprovableForm/_NopWfApprovableForm.xbiz', has),
    { kind: 'resolved', target: 'nop/wf/base/approval-support.xbiz' },
  );
  assert.deepEqual(resolveExtendsTarget('super', '_delta/default/nop/x/App.xbiz', has), {
    kind: 'super-base',
    target: 'nop/x/App.xbiz',
  });
  assert.deepEqual(resolveExtendsTarget('super', 'nop/x/App.xbiz', has), {
    kind: 'super-namespace',
    target: 'super',
  });
  assert.throws(() => resolveExtendsTarget('_Nope.xbiz', 'nop/x/App.xbiz', has), /unresolved x:extends/);
  assert.throws(() => resolveExtendsTarget('super', '_delta/default/nop/x/Gone.xbiz', has), /unresolved x:extends='super'/);
});

const GOOD_XBIZ =
  '<biz x:schema="/nop/schema/biz/xbiz.xdef" xmlns:x="/nop/schema/xdsl.xdef"><actions>' +
  '<query name="q"><arg name="a"/><arg name="b"/></query>' +
  '<mutation name="m" bo:triggerStateChange="true"/>' +
  '<action name="internal"/>' +
  '</actions><loaders><loader name="l"/></loaders></biz>';

test('faceViolations / uniqueAttrViolations: green model has none', () => {
  const tree = parseXml(GOOD_XBIZ, 'x.xbiz');
  assert.deepEqual(faceViolations(tree), []);
  assert.deepEqual(uniqueAttrViolations(tree), []);
});

test('faceViolations rejects missing required names and bad boolean faces', () => {
  const bad =
    '<biz><actions><query displayName="x"/><mutation name="m" disabled="yes"/>' +
    '<loader/><action name="a"><arg name=""/></action></actions>' +
    '<observes><observe id="o" from="x"/></observes>' +
    '<interceptors><interceptor name="i" order="high"/></interceptors></biz>';
  const tree = parseXml(bad, 'x.xbiz');
  const v = faceViolations(tree);
  assert.ok(v.some((s) => s.startsWith('query: missing required attr \'name\'')));
  assert.ok(v.some((s) => s.startsWith('mutation: attr \'disabled\'=\'yes\' violates boolean face')));
  assert.ok(v.some((s) => s.startsWith('loader: missing required attr \'name\'')));
  assert.ok(v.some((s) => s.startsWith('arg: empty required attr \'name\'')));
  assert.ok(v.some((s) => s.startsWith('observe: missing required attr \'eventPattern\'')));
  assert.ok(v.some((s) => s.startsWith('interceptor: attr \'order\'=\'high\' violates !int face')));
});

test('uniqueAttrViolations flags duplicate arg names per action', () => {
  const dup =
    '<biz><actions><query name="q"><arg name="a"/><arg name="a"/></query>' +
    '<query name="r"><arg name="a"/><arg name="a"/></query></actions></biz>';
  const tree = parseXml(dup, 'x.xbiz');
  const v = uniqueAttrViolations(tree);
  assert.equal(v.length, 2);
  assert.match(v[0], /model\.query\.q?\.?a: duplicate arg name|model\.query\.a: duplicate arg name/);
  assert.match(v[1], /model\.query\.a: duplicate arg name/);
});

async function makeMiniFixture({ itemCount, corruptBuildPair = false } = {}) {
  const dir = await mkdtemp(path.join(tmpdir(), 'xbiz-closure-'));
  const nopDir = path.join(dir, 'nop');
  const body =
    '<?xml version="1.0" encoding="UTF-8" ?>\n<biz x:schema="/nop/schema/biz/xbiz.xdef"><actions><query name="q"/></actions></biz>';
  const sha = (buf) => Buffer.from(buf).toString('hex');
  const items = [];
  // NOTE: cannot satisfy the frozen 912 anchors in a mini fixture — the
  // count guard trips first (that IS the liveness probe).
  for (let i = 0; i < itemCount; i++) {
    const p = `m/src/main/resources/_vfs/nop/m/${i}.xbiz`;
    await mkdir(path.join(nopDir, path.dirname(p)), { recursive: true });
    await writeFile(path.join(nopDir, p), body);
    items.push({ path: p, relPath: `nop/m/${i}.xbiz`, family: 'xbiz', sha256: sha(Buffer.from(body)) });
  }
  const inv = {
    schema: 'nop-compat-inventory/1',
    pinnedCommit: '5b0e96ca2489a6df411fd9bd87d782e1d67149e2',
    items,
  };
  const invPath = path.join(dir, 'inv.json');
  await writeFile(invPath, JSON.stringify(inv));
  return { dir, invPath, nopDir };
}

test('guard is live: mini-fixture count drift exits 1, usage error exits 2', async () => {
  const { dir, invPath, nopDir } = await makeMiniFixture({ itemCount: 1 });
  try {
    assert.equal(await runMain(main, ['--inventory', invPath, '--nop-dir', nopDir]), 1);
    assert.equal(await runMain(main, ['--bogus']), 2);
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
});

test('guard is live: full-repo run green (real inventory + READ-ONLY nopDir)', async () => {
  const code = await runMain(main, []);
  assert.equal(code, 0);
});
