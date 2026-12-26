#!/usr/bin/env node
// docmeta-e2e assertion script (WI40 A-6).
// Runs `moon run cmd/main -- doc-extract` in lenient/strict variants over the
// prototype fixtures and asserts:
//   1. the feature inventory entries from the fixtures,
//   2. the GENERATED header + schema keys of the delta yaml artifact,
//   3. the lenient (warn-only) / strict (fatal, nonzero exit) difference on
//      the negative fixture file.
// Exits nonzero on any assertion failure.
import { spawnSync } from "node:child_process";
import { readFileSync, rmSync, mkdirSync } from "node:fs";
import { join } from "node:path";

const REPO = new URL("..", import.meta.url).pathname;
const FIXTURES = "examples/prototypes/doc_meta/fixtures";
const NEGATIVE = `${FIXTURES}/negative_sample.mbt`;
const OUT = "_tmp/docmeta_e2e";
const MODULE = "docmeta_fixtures";
const MOON = join(process.env.HOME ?? "", ".moon", "bin", "moon");

let failures = 0;
function check(label, cond, detail = "") {
  if (cond) {
    console.log(`ok  ${label}`);
  } else {
    failures += 1;
    console.error(`FAIL ${label}${detail ? ` :: ${detail}` : ""}`);
  }
}

function run(args) {
  const r = spawnSync(MOON, ["run", "cmd/main", "--", ...args], {
    cwd: REPO,
    encoding: "utf8",
    timeout: 300000,
  });
  return { status: r.status, stdout: r.stdout ?? "", stderr: r.stderr ?? "" };
}

// --- 1. lenient full run: exit 0, feature entries present, delta written ---
rmSync(OUT, { recursive: true, force: true });
mkdirSync(OUT, { recursive: true });
const lenient = run(["doc-extract", FIXTURES, "--out", OUT, "--module", MODULE]);
check("lenient run exits 0", lenient.status === 0, lenient.stderr);
check(
  "feature entry core-threshold present",
  lenient.stdout.includes("core-threshold"),
);
check("feature entry svc-dispatch present", lenient.stdout.includes("svc-dispatch"));
check(
  "lenient diagnostics rendered as file:line:col: kind: message",
  /[\w/.-]+\.mbt:\d+:\d+: E\w+: /.test(lenient.stdout),
);

const yamlPath = join(REPO, OUT, `${MODULE}.docmeta.delta.reflect.yaml`);
let yaml = "";
try {
  yaml = readFileSync(yamlPath, "utf8");
  check("delta yaml written", true);
} catch {
  check("delta yaml written", false, yamlPath);
}
check("delta yaml has GENERATED header", yaml.startsWith("# GENERATED — DO NOT EDIT"));
check("delta yaml has module key", yaml.includes(`module: ${MODULE}`));
check("delta yaml has delta section", yaml.includes("delta:"));
check("delta yaml has schema keys", yaml.includes("key: ServiceConfig") && yaml.includes("granularity: props") && yaml.includes("access: read"));

// --- 2. strict full run: same diagnostics become fatal (nonzero exit) ---
const strict = run(["doc-extract", FIXTURES, "--out", OUT, "--module", MODULE, "--strict"]);
check("strict full run exits nonzero", strict.status !== 0, `status=${strict.status}`);

// --- 3. negative fixture lenient: warns only, exit 0, all four kinds ---
const negLenient = run(["doc-extract", NEGATIVE]);
check("negative lenient exits 0", negLenient.status === 0, `status=${negLenient.status}`);
for (const kind of ["EOrphanDoc", "EUnknownTag", "ESignatureMismatch", "EBadAttr"]) {
  check(`negative lenient warns ${kind}`, negLenient.stdout.includes(`${kind}: `));
}

// --- 4. negative fixture strict: fatal diagnostics, nonzero exit ---
const negStrict = run(["doc-extract", NEGATIVE, "--strict"]);
check("negative strict exits nonzero", negStrict.status !== 0, `status=${negStrict.status}`);
check("negative strict still reports EUnknownTag", negStrict.stdout.includes("EUnknownTag: "));
check("negative strict still reports ESignatureMismatch", negStrict.stdout.includes("ESignatureMismatch: "));

if (failures > 0) {
  console.error(`check-docmeta-e2e: ${failures} assertion(s) failed`);
  process.exit(1);
}
console.log("check-docmeta-e2e: all assertions passed");
