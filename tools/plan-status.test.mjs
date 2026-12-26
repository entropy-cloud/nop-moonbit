#!/usr/bin/env node
// tools/plan-status.test.mjs — self-tests for the `--roadmap` structural
// checks (docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md
// Phase 1), following the tools/commit-plan.test.mjs pattern: node:test +
// spawnSync against temp fixtures under _tmp/ (removed after each case).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../', import.meta.url));
const tool = join(root, 'tools', 'plan-status.mjs');

function runRoadmap(fixturePath) {
  return spawnSync(process.execPath, [tool, '--roadmap', fixturePath], { encoding: 'utf8' });
}

function fixture(t, name, text) {
  const scratch = join(root, '_tmp', 'plan-status-roadmap');
  mkdirSync(scratch, { recursive: true });
  const dir = mkdtempSync(join(scratch, `${name}-`));
  const file = join(dir, 'fixture-roadmap.md');
  writeFileSync(file, text);
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  return file;
}

test('valid fixture: counting output preserved, exit 0', (t) => {
  const file = fixture(
    t,
    'valid',
    ['# Road', '', '## Work Item Status', '', '### M1 — First', '', '- [x] WI1 done thing', '- [ ] WI2 open thing', ''].join('\n'),
  );
  const r = runRoadmap(file);
  assert.equal(r.status, 0, r.stderr);
  assert.match(r.stdout, /work items: 1\/2 done \(50%\)/);
  assert.match(r.stdout, /remaining:\n {2}- \[ \] WI2 open thing/);
  assert.doesNotMatch(r.stdout, /structural errors/);
});

test('duplicate work-item id is rejected', (t) => {
  const file = fixture(
    t,
    'dup',
    ['### M1 — First', '', '- [ ] WI1 first use', '- [ ] WI1 second use'].join('\n'),
  );
  const r = runRoadmap(file);
  assert.equal(r.status, 2);
  assert.match(r.stderr, /duplicate work-item id "WI1"/);
  assert.match(r.stderr, /first seen line 1\b|first seen line 3\b/);
});

test('column-0 checkbox outside a milestone block is rejected', (t) => {
  const file = fixture(
    t,
    'outside',
    ['## Work Item Status', '', '- [ ] WI1 orphan item', '', '### M1 — First', '', '- [ ] WI2 inside item'].join('\n'),
  );
  const r = runRoadmap(file);
  assert.equal(r.status, 2);
  assert.match(r.stderr, /outside a "### M<n>" milestone block: WI1 orphan item/);
  assert.doesNotMatch(r.stderr, /WI2 inside item/);
});

test('code fences and indented lines are immune', (t) => {
  const file = fixture(
    t,
    'fence',
    [
      '### M1 — First',
      '',
      '- [ ] WI1 real item',
      '',
      '```md example',
      '- [ ] WI1 fenced duplicate-looking line',
      '```',
      '',
      '  - [ ] indented not-a-work-item',
      '',
      '## Notes',
      '',
      '```',
      '### M99 — fake header in fence',
      '- [ ] WI1 fenced again',
      '```',
      '',
      '- [ ] WI2 this one IS outside (after heading + fence)',
    ].join('\n'),
  );
  const r = runRoadmap(file);
  assert.equal(r.status, 2);
  // Fenced/indented lines neither count nor trip duplicate/outside checks.
  assert.match(r.stdout, /work items: 0\/2 done/);
  assert.doesNotMatch(r.stderr, /duplicate work-item id/);
  assert.match(r.stderr, /outside a "### M<n>" milestone block: WI2/);
});

test('malformed milestone heading is rejected', (t) => {
  const file = fixture(t, 'malformed', ['### M0.3 — dotted milestone', '', '- [ ] WI1 item'].join('\n'));
  const r = runRoadmap(file);
  assert.equal(r.status, 2);
  assert.match(r.stderr, /malformed milestone heading/);
});

test('non-milestone heading closes the milestone block', (t) => {
  const file = fixture(
    t,
    'closed',
    ['### M1 — First', '', '- [ ] WI1 inside', '', '### Deep Audit Record', '', '- [ ] WI2 after heading'].join('\n'),
  );
  const r = runRoadmap(file);
  assert.equal(r.status, 2);
  assert.doesNotMatch(r.stderr, /WI1 inside/);
  assert.match(r.stderr, /outside a "### M<n>" milestone block: WI2/);
});
