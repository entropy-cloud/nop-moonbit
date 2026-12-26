#!/usr/bin/env bash
# PA4 — fix prototype for the red `moon test --target all` gate.
#
# Exports HEAD into a scratch directory and measures the gate twice:
#   step 1  HEAD as-is;
#   step 2  HEAD + `supported_targets = "native+wasm"` on the two web example packages
#           that pull moonback / core-async-http into EVERY backend.
#
# The repository itself is never modified: moon.mod / moon.pkg are a protected
# area (plan-first), so the candidate fix is only demonstrated, not applied.
#
# `moon test` also runs the live-PostgreSQL tests of examples/web/pg_crud (9) and
# examples/web/graphql_exec (3). The connection URLs are pointed at a CLOSED port so a
# missing database fails fast (`pgpool.AcquireError.AttemptsFailed`) instead of hanging:
# with the documented default URL and no PostgreSQL behind the port, the run never
# terminates. Step 2 therefore ends with exactly those 12 tests failing.
set -u
export PATH="$HOME/.moon/bin:$PATH"

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/nop-moonbit-pa4.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

git -C "$ROOT" archive HEAD | tar -x -C "$WORK"
cp -R "$ROOT/.mooncakes" "$WORK/.mooncakes"
export PG_CRUD_URL=postgres://abc@127.0.0.1:1/web_frameworks_w7
export PG_EXEC_URL=postgres://abc@127.0.0.1:1/web_frameworks_w7

gate() {
  for target in wasm wasm-gc js native; do
    ( cd "$WORK" && moon check --deny-warn --target "$target" ) >/dev/null 2>&1
    echo "  moon check --deny-warn --target $target -> exit=$?"
  done
  ( cd "$WORK" && moon test --target all 2>&1 ) \
    | sed $'s/\e\\[[0-9;]*m//g' \
    | grep -E '^(Total tests|Error: failed|Failed with)' | sort | uniq \
    | sed 's/^/  /'
  echo "  moon test --target all -> exit=${PIPESTATUS[0]}"
}

echo "== PA4 step 1: HEAD as-is =="
gate

for pkg in examples/web/minimal_http/moon.pkg examples/web/http_router_wasm_probe/moon.pkg; do
  tmp="$WORK/$pkg.pa4"
  { echo 'supported_targets = "native+wasm"'; cat "$WORK/$pkg"; } > "$tmp"
  mv "$tmp" "$WORK/$pkg"
done

echo "== PA4 step 2: HEAD + supported_targets on the two web example packages =="
gate
