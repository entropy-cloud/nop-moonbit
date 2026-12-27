#!/usr/bin/env bash
# nop-compat/tools/ci-report.sh — local full-chain CI report fixture (WI13).
#
# Usage:
#   bash nop-compat/tools/ci-report.sh [--self-test]
#
# Full chain (exit 0 on success):
#   1. validate-suite corpus validation (+ tool self-tests);
#   2. embed-suite regeneration sync check (committed registry_generated.mbt
#      must equal a fresh --matrix regeneration — the embedded registry and
#      the support matrix may never drift from the corpus/port declaration);
#   3. support-matrix validation (schema, vocabulary, coverage, no dangling
#      overrides) against the real suite;
#   4. moon test on the runner package (all four backends);
#   5. report capture through the dedicated report entry point
#      (moon run nop-compat/report-cli — machine-readable nop-compat-report/1
#      JSON on stdout, never moon test stdout parsing), captured into
#      nop-compat/reports/runs/<timestamp>-moonbit-report.json (gitignored);
#   6. report validation: nop-compat-report/1 shape/counts/aggregation
#      (validate-suite --report) + matrix↔registry↔report cross-check and
#      not-run vocabulary (check-support-matrix --report);
#   7. committed summary refresh: nop-compat/reports/latest.json;
#   8. summary print (per-status counts + aggregate).
#
# --self-test exercises the validation logic with corrupted fixtures and
# requires every negative to be rejected (nonzero validator exit).
#
# CI note (ISS-0042): the GitHub remote is unconnected; the workflow template
# .github/workflows/nop-compat-report.yml.disabled documents the future CI
# wiring and stays disabled until remote activation is decided by a human.

set -euo pipefail

SELF_TEST=0
if [[ "${1:-}" == "--self-test" ]]; then
  SELF_TEST=1
elif [[ $# -gt 0 ]]; then
  echo "[ci-report] Usage: bash nop-compat/tools/ci-report.sh [--self-test]" >&2
  exit 2
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
export PATH="$HOME/.moon/bin:$PATH"

SUITE=nop-compat/suite
RUNNER=nop-compat/runner
TOOLS=nop-compat/tools
REPORTS=nop-compat/reports
RUNS_DIR="$REPORTS/runs"
RUNNER_PKG="nop-compat/runner"
REPORT_CLI="nop-compat/report-cli"

if [[ "$SELF_TEST" -eq 1 ]]; then
  echo "== [ci-report] self-test: validation logic must reject corrupted fixtures"
  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT

  expect_fail() {
    local label="$1"; shift
    local out
    if out=$("$@" 2>&1); then
      echo "[ci-report] SELF-TEST FAILURE: '$label' was accepted but must be rejected" >&2
      echo "$out" >&2
      exit 1
    fi
    echo "[ci-report] self-test ok: '$label' rejected"
  }

  GOOD_REPORT="$TMP/good.json"
  node "$TOOLS/embed-suite.mjs" "$SUITE" "$TMP/regen.mbt" --matrix "$RUNNER/support-matrix.json" >/dev/null
  moon run nop-compat/report-cli > "$GOOD_REPORT"

  # 1. wrong schema constant
  sed 's/nop-compat-report\/1/nop-compat-report\/2/' "$GOOD_REPORT" > "$TMP/bad-schema.json"
  expect_fail "wrong report schema" \
    node "$TOOLS/check-support-matrix.mjs" "$SUITE" "$RUNNER/support-matrix.json" --report "$TMP/bad-schema.json"
  expect_fail "wrong report schema (validate-suite)" \
    node "$TOOLS/validate-suite.mjs" "$SUITE" --report "$TMP/bad-schema.json"

  # 2. tampered summary count
  node -e '
    const fs = require("fs");
    const r = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
    r.summary["not-run"] += 1;
    fs.writeFileSync(process.argv[2], JSON.stringify(r, null, 2));
  ' "$GOOD_REPORT" "$TMP/bad-count.json"
  expect_fail "tampered summary count" \
    node "$TOOLS/check-support-matrix.mjs" "$SUITE" "$RUNNER/support-matrix.json" --report "$TMP/bad-count.json"

  # 3. dropped result (incomplete registry coverage)
  node -e '
    const fs = require("fs");
    const r = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
    r.results.pop();
    const s = r.summary;
    s["not-run"] -= 1;
    s.status = "pass";
    fs.writeFileSync(process.argv[2], JSON.stringify(r, null, 2));
  ' "$GOOD_REPORT" "$TMP/missing-case.json"
  expect_fail "dropped result (coverage gap)" \
    node "$TOOLS/check-support-matrix.mjs" "$SUITE" "$RUNNER/support-matrix.json" --report "$TMP/missing-case.json"

  # 4. not-run without a frozen-enum reason
  node -e '
    const fs = require("fs");
    const r = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
    delete r.results[0].reason;
    fs.writeFileSync(process.argv[2], JSON.stringify(r, null, 2));
  ' "$GOOD_REPORT" "$TMP/bad-reason.json"
  expect_fail "not-run without reason" \
    node "$TOOLS/check-support-matrix.mjs" "$SUITE" "$RUNNER/support-matrix.json" --report "$TMP/bad-reason.json"
  expect_fail "not-run without reason (validate-suite)" \
    node "$TOOLS/validate-suite.mjs" "$SUITE" --report "$TMP/bad-reason.json"

  # 5. dangling matrix override
  node -e '
    const fs = require("fs");
    const m = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
    m.backends.moonbit.caseOverrides["dsl:xdef#ghost-case"] = { status: "pass" };
    fs.writeFileSync(process.argv[2], JSON.stringify(m, null, 2));
  ' "$RUNNER/support-matrix.json" "$TMP/bad-matrix.json"
  expect_fail "dangling matrix override" \
    node "$TOOLS/check-support-matrix.mjs" "$SUITE" "$TMP/bad-matrix.json"

  # 6. embedded-registry drift
  cp "$RUNNER/registry_generated.mbt" "$TMP/committed.mbt"
  node "$TOOLS/embed-suite.mjs" "$SUITE" "$TMP/fresh.mbt" --matrix "$TMP/bad-matrix.json" >/dev/null
  moonfmt < "$TMP/fresh.mbt" > "$TMP/fresh.pretty.mbt"
  if diff -q "$TMP/committed.mbt" "$TMP/fresh.pretty.mbt" >/dev/null; then
    echo "[ci-report] SELF-TEST FAILURE: drifted matrix regeneration unexpectedly matched" >&2
    exit 1
  fi
  echo "[ci-report] self-test ok: 'registry drift' detected"
  echo "== [ci-report] self-test passed"
  exit 0
fi

echo "== [ci-report] 1/6 validate-suite corpus + tool self-tests"
node "$TOOLS/validate-suite.mjs" "$SUITE"
node --test "$TOOLS/validate-suite.test.mjs" >/dev/null
node --test "$TOOLS/embed-suite.test.mjs" >/dev/null
node --test "$TOOLS/check-support-matrix.test.mjs" >/dev/null

echo "== [ci-report] 2/6 embed regeneration sync check"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
node "$TOOLS/embed-suite.mjs" "$SUITE" "$TMP/regen.mbt" --matrix "$RUNNER/support-matrix.json" >/dev/null
# the committed file is moonfmt-normalized; normalize the regen before diffing
moonfmt < "$TMP/regen.mbt" > "$TMP/regen.pretty.mbt"
if ! diff -q "$TMP/regen.pretty.mbt" "$RUNNER/registry_generated.mbt" >/dev/null; then
  echo "[ci-report] FAIL: committed $RUNNER/registry_generated.mbt drifts from a fresh embed-suite --matrix regeneration" >&2
  diff "$TMP/regen.mbt" "$RUNNER/registry_generated.mbt" >&2 || true
  exit 1
fi

echo "== [ci-report] 3/6 support-matrix validation (real suite)"
node "$TOOLS/check-support-matrix.mjs" "$SUITE" "$RUNNER/support-matrix.json"

echo "== [ci-report] 4/6 moon test (runner, all backends)"
moon test -p "$RUNNER_PKG" --target all

echo "== [ci-report] 5/6 report capture + validation"
mkdir -p "$RUNS_DIR"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
RUN_FILE="$RUNS_DIR/$TS-moonbit-report.json"
moon run "$REPORT_CLI" > "$RUN_FILE"
node "$TOOLS/validate-suite.mjs" "$SUITE" --report "$RUN_FILE"
node "$TOOLS/check-support-matrix.mjs" "$SUITE" "$RUNNER/support-matrix.json" --report "$RUN_FILE"

echo "== [ci-report] 6/6 committed summary refresh + totals"
cp "$RUN_FILE" "$REPORTS/latest.json"
node -e '
  const fs = require("fs");
  const r = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
  const s = r.summary;
  console.log(
    `[ci-report] nop-compat-report/1 suite v${r.suiteVersion} digest ${r.suiteDigest.slice(0, 12)}…: ` +
      `pass=${s.pass} fail=${s.fail} not-run=${s["not-run"]} error=${s.error} aggregate=${s.status}`,
  );
  console.log(`[ci-report] committed summary: ${process.argv[2]}; detailed run: ${process.argv[3]}`);
' "$RUN_FILE" "$REPORTS/latest.json" "$RUN_FILE"

echo "[ci-report] fixture green (exit 0)."
