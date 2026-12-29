// orm-closure-guards.test.mjs — node --test self-test for the WI2 orm-model
// closure guard pure faces (check-orm-closure.mjs). Fixture-based, no
// nopDir reads: pairing path mapping, delta strip, module layering, booted
// VFS override/fallback resolution, XML structural parse and the
// default-value extraction face (plan Closed Adjudication ①②③④).
import test from 'node:test';
import assert from 'node:assert/strict';
import {
  EXPECTED_ORM_COUNT,
  EXPECTED_SRC_COUNT,
  EXPECTED_BUILD_COUNT,
  EXPECTED_EDGE_DICT,
  EXPECTED_EDGE_EXTENDS,
  EXPECTED_EDGE_ITEMS,
  isBuildCopy,
  pairCounterpart,
  stripDelta,
  moduleLayer,
  parseXml,
  extractDefaultFace,
  extractEdges,
  BootedVfs,
} from './check-orm-closure.mjs';
import { ormReferenceEdges } from './gen-inventory.mjs';

test('adjudication probe constants are frozen', () => {
  assert.equal(EXPECTED_ORM_COUNT, 162);
  assert.equal(EXPECTED_SRC_COUNT, 82);
  assert.equal(EXPECTED_BUILD_COUNT, 80);
  assert.equal(EXPECTED_EDGE_DICT, 278);
  assert.equal(EXPECTED_EDGE_EXTENDS, 64);
  assert.equal(EXPECTED_EDGE_ITEMS, 98);
});

test('isBuildCopy splits src-first source from pin-era build copies', () => {
  assert.equal(isBuildCopy('m/src/main/resources/_vfs/a.orm.xml'), false);
  assert.equal(isBuildCopy('m/src/test/resources/_vfs/a.orm.xml'), false);
  assert.equal(isBuildCopy('m/target/classes/_vfs/a.orm.xml'), true);
  assert.equal(isBuildCopy('m/_tmp/x/a.orm.xml'), true);
});

test('pairCounterpart maps per path, never per relPath (adjudication ①②)', () => {
  assert.equal(
    pairCounterpart('m/target/classes/_vfs/nop/x/app.orm.xml'),
    'm/src/main/resources/_vfs/nop/x/app.orm.xml',
  );
  assert.equal(
    pairCounterpart('m/target/test-classes/_vfs/nop/test/orm/app.orm.xml'),
    'm/src/test/resources/_vfs/nop/test/orm/app.orm.xml',
  );
  assert.equal(pairCounterpart('m/src/main/resources/_vfs/a.orm.xml'), null);
  assert.equal(pairCounterpart('m/target/other/a.orm.xml'), null);
});

test('stripDelta removes every _delta/<layer>/ segment pair', () => {
  assert.equal(stripDelta('a/b/c.xml'), 'a/b/c.xml');
  assert.equal(stripDelta('a/_delta/default/b/c.xml'), 'a/b/c.xml');
  assert.equal(stripDelta('_delta/x/y.xml'), 'y.xml');
});

test('moduleLayer keys one VFS layer per module resource root', () => {
  assert.equal(
    moduleLayer('nop-auth/nop-auth-dao/src/main/resources/_vfs/nop/auth/orm/app.orm.xml'),
    'nop-auth/nop-auth-dao',
  );
  assert.equal(
    moduleLayer('nop-auth/nop-auth-dao/target/classes/_vfs/nop/auth/orm/app.orm.xml'),
    'nop-auth/nop-auth-dao',
  );
});

test('BootedVfs resolves delta overrides and cross-layer fallbacks (adjudication ③)', () => {
  const mk = (path, relPath) => ({ path, relPath, family: 'orm' });
  const items = [
    mk('mA/src/main/resources/_vfs/nop/x/app.orm.xml', 'nop/x/app.orm.xml'),
    mk('mA/src/main/resources/_vfs/_delta/default/nop/x/app.orm.xml', '_delta/default/nop/x/app.orm.xml'),
    mk('mB/src/main/resources/_vfs/nop/x/_app.orm.xml', 'nop/x/_app.orm.xml'),
    mk('mC/src/test/resources/_vfs/_delta/default/nop/x/_app.orm.xml', '_delta/default/nop/x/_app.orm.xml'),
  ];
  const vfs = new BootedVfs('/nonexistent', items);
  // own layer: the delta override shadows the base resource
  const own = vfs.resolve('nop/x/app.orm.xml', 'mA');
  assert.equal(own.item.path, 'mA/src/main/resources/_vfs/_delta/default/nop/x/app.orm.xml');
  assert.equal(own.overridden, true);
  // own layer delta override wins over direct base (recorded)
  const v2 = new BootedVfs('/nonexistent', [items[0], items[1]]);
  const hit = v2.resolve('nop/x/app.orm.xml', 'mOther');
  assert.equal(hit.overridden, true);
  assert.equal(hit.item.path, 'mA/src/main/resources/_vfs/_delta/default/nop/x/app.orm.xml');
  // cross-layer delta override wins globally (production delta = tenant
  // overlay over the whole classpath VFS), even from a later layer
  const v3 = new BootedVfs('/nonexistent', items);
  const fb = v3.resolve('nop/x/_app.orm.xml', 'mA');
  assert.equal(fb.item.path, 'mC/src/test/resources/_vfs/_delta/default/nop/x/_app.orm.xml');
  assert.equal(fb.overridden, true);
  assert.equal(v3.crossLayerFallbacks, 1);
  // plain cross-layer fallback keeps deterministic module order
  const v4 = new BootedVfs('/nonexistent', [items[0], items[2]]);
  const ov = v4.resolve('nop/x/_app.orm.xml', 'mA');
  assert.equal(ov.item.path, 'mB/src/main/resources/_vfs/nop/x/_app.orm.xml');
  assert.equal(ov.overridden, false);
  assert.equal(v4.crossLayerFallbacks, 1);
  assert.equal(v4.resolve('nop/x/missing.orm.xml', 'mA'), null);
});

test('parseXml is structural and strict', () => {
  const tree = parseXml(
    `<?xml version="1.0"?><!-- c --><orm x:schema="/nop/schema/orm/orm.xdef"><entities><entity name="E" createTimeProp="t"/><column default="1"/></entities></orm>`,
    'fixture',
  );
  assert.equal(tree.tag, 'orm');
  assert.equal(tree.attrs['x:schema'], '/nop/schema/orm/orm.xdef');
  assert.equal(tree.children[0].children[0].attrs.name, 'E');
  assert.throws(() => parseXml('<a><b></a></b>', 'f2'), /mismatched close tag/);
  assert.throws(() => parseXml('<a></b>', 'f3'), /mismatched close tag/);
  assert.throws(() => parseXml('<a x=></a>', 'f4'), /lacks quoted value/);
});

test('extractDefaultFace pins the *Prop default-attribute family (adjudication ④)', () => {
  const tree = parseXml(
    '<orm><entities><entity name="A" createTimeProp="t" versionProp="v"/><entity name="B" createTimeProp="t"/><entity name="C"/><column default="1"/></entities></orm>',
    'f5',
  );
  const face = extractDefaultFace(tree);
  assert.equal(face.entitiesTotal, 3);
  assert.equal(face.entitiesWithDefaultProps, 2);
  assert.deepEqual(face.defaultProps, ['createTimeProp', 'versionProp']);
  assert.equal(face.columnDefaults, 1);
});

test('extractEdges uses the inventory ormReferenceEdges caliber (one fact one surface)', () => {
  const text = '<orm x:extends="_app.orm.xml"><column ext:dict="auth/gender" dict="core/active"/></orm>';
  const edges = extractEdges(null, text);
  assert.deepEqual(edges, ormReferenceEdges(text));
  assert.equal(edges.some((e) => e.type === 'extends' && e.target === '_app.orm.xml'), true);
});
