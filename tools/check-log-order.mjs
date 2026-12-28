#!/usr/bin/env node
// Lesson 13 promotion (AGENTS rule 9, third strike WI16 F-4):
// date-group monotonicity guard for append-only daily logs.
// Rule: within each docs/logs/**/*.md, `### YYYY-MM-DD` sections must be
// non-strictly decreasing in date and all sections of one date contiguous.
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join } from "node:path";

const ROOT = join(process.cwd(), "docs", "logs");
let bad = 0;

function walk(dir) {
  for (const e of readdirSync(dir)) {
    const p = join(dir, e);
    if (statSync(p).isDirectory()) walk(p);
    else if (e.endsWith(".md")) check(p);
  }
}

function check(file) {
  const dates = [];
  for (const line of readFileSync(file, "utf8").split("\n")) {
    const m = /^###\s+(\d{4}-\d{2}-\d{2})\b/.exec(line);
    if (m) dates.push(m[1]);
  }
  const errors = [];
  for (let i = 1; i < dates.length; i++) {
    if (dates[i] > dates[i - 1]) errors.push(`line-order: ${dates[i - 1]} -> ${dates[i]} (date increases)`);
  }
  const seen = new Map();
  dates.forEach((d, i) => {
    if (seen.has(d) && seen.get(d) !== i - 1) errors.push(`contiguity: ${d} re-appears after a different date group`);
    seen.set(d, i);
  });
  if (errors.length) {
    bad++;
    console.error(`FAIL ${file}`);
    for (const e of [...new Set(errors)]) console.error(`  - ${e}`);
  }
}

walk(ROOT);
if (bad) {
  console.error(`check-log-order: ${bad} file(s) failed`);
  process.exit(1);
}
console.log("check-log-order: all log date groups monotonic and contiguous");
