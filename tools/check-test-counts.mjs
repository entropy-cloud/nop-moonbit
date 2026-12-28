#!/usr/bin/env node
// WI30 F-1 (ISS-0044 promotion chain): reconciles live moon test counts against
// the roadmap-declared baseline for the nop-kernel-runtime roadmap.
// Usage: node tools/check-test-counts.mjs [expected=1031,992,994,1036]
// Prints raw `moon test --target <t> | tail -1` lines (Lesson 09 rule 1) and
// fails if any backend total deviates from expected. Unsupported counts are
// reported but not compared (target-dependent).
import { execSync } from 'node:child_process';
const expected = (process.argv[2] ?? '1031,992,994,1036').split(',').map(Number);
const targets = ['wasm', 'wasm-gc', 'js', 'native'];
let fail = false;
for (let i = 0; i < targets.length; i++) {
  const t = targets[i];
  const out = execSync(`moon test --target ${t} 2>&1 | tail -1`, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim();
  console.log(`${t}: ${out}`);
  const m = out.match(/Total tests:\s*(\d+)/);
  if (!m) { console.error(`  !! cannot parse total for ${t}`); fail = true; continue; }
  const got = Number(m[1]);
  if (got !== expected[i]) { console.error(`  !! ${t}: got ${got}, expected ${expected[i]}`); fail = true; }
}
process.exit(fail ? 1 : 0);
