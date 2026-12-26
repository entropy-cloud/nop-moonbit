#!/usr/bin/env bash
# One-command re-run of every probe that backs the audit report
# docs/analysis/2026-12-26-1400-docs-design-deep-audit.md.
#
#   ./run-all.sh                 # fast probes (about 1-2 minutes with a warm _build)
#   ./run-all.sh --with-fix      # + PA4 fix prototype (exports HEAD, full 4-backend build)
#   ./run-all.sh --with-network  # + PB8 YAML library probe (first run needs `moon add`)
#
# Every probe prints [matches] when the observed result equals the baseline recorded
# on 2026-12-26 with moon 0.1.20261207 / moonc v1.0.0-rc2, and [DRIFT] otherwise.
# A DRIFT line means the toolchain or the repository changed since the audit: read it,
# then update the baseline here. Exit code: 0 = everything matches, 1 = drift.
#
# The root-level probes read the repository as-is and never modify it.
set -u
export PATH="$HOME/.moon/bin:$PATH"

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
WITH_FIX=0
WITH_NETWORK=0
for arg in "$@"; do
  case "$arg" in
    --with-fix) WITH_FIX=1 ;;
    --with-network) WITH_NETWORK=1 ;;
    *) echo "unknown option: $arg (supported: --with-fix --with-network)"; exit 2 ;;
  esac
done

OK=0
DRIFT=0
strip() { sed $'s/\e\\[[0-9;]*m//g'; }

moon version --all 2>/dev/null | tr '\n' ';' | sed 's/;$//' | sed 's/^/toolchain: /'

# capture <dir> <command...>  ->  $RC (exit code), $OUT (ANSI-stripped output)
capture() {
  local dir="$1"; shift
  local tmp
  tmp="$(mktemp)"
  ( cd "$dir" && "$@" ) >"$tmp" 2>&1
  RC=$?
  OUT="$(strip <"$tmp")"
  rm -f "$tmp"
}

# verdict <id> <expect: zero|nonzero> <ERE or -> ; uses $RC / $OUT
verdict() {
  local id="$1" expect="$2" pattern="$3" good=1 evidence
  case "$expect" in
    zero) [ "$RC" -eq 0 ] || good=0 ;;
    nonzero) [ "$RC" -ne 0 ] || good=0 ;;
  esac
  evidence=""
  if [ "$pattern" != "-" ]; then
    evidence="$(grep -E -- "$pattern" <<<"$OUT" | head -1 | sed -E 's/^[│┆[:space:]]*╰[─ ]*//' | cut -c1-100)"
    [ -n "$evidence" ] || good=0
  fi
  [ -n "$evidence" ] || evidence="$(head -1 <<<"$OUT" | sed -E 's/^[│┆[:space:]]*╰[─ ]*//' | cut -c1-100)"
  if [ "$good" -eq 1 ]; then
    OK=$((OK + 1))
    printf '[matches] %-5s exit=%-3s | %s\n' "$id" "$RC" "$evidence"
  else
    DRIFT=$((DRIFT + 1))
    printf '[DRIFT]   %-5s expected exit=%s + /%s/, observed exit=%s\n' "$id" "$expect" "$pattern" "$RC"
    sed 's/^/          /' <<<"$OUT" | head -6
  fi
}

# probe <id> <dir> <zero|nonzero> <ERE or -> -- <command...>
probe() {
  local id="$1" dir="$2" expect="$3" pattern="$4"
  shift 4
  [ "$1" = "--" ] && shift
  capture "$dir" "$@"
  verdict "$id" "$expect" "$pattern"
}

# probe4 <id> <package-dir> [wasm-gc-unsupported=N] — `moon test --target all` must exit 0
# and report `failed: 0` once per backend (exactly four lines).
probe4() {
  local id="$1" pkg="$2" unsupported="${3:-}" lines
  capture "$HERE" moon test --target all "$pkg"
  lines="$(grep -cE 'Total tests: .*failed: 0' <<<"$OUT")"
  local good=1
  [ "$RC" -eq 0 ] && [ "$lines" -eq 4 ] || good=0
  if [ -n "$unsupported" ] && ! grep -qE "unsupported: $unsupported\. \[wasm-gc\]" <<<"$OUT"; then
    good=0
  fi
  if [ "$good" -eq 1 ]; then
    OK=$((OK + 1))
    printf '[matches] %-5s exit=0   | 4/4 backends failed: 0%s\n' "$id" "${unsupported:+ (wasm-gc unsupported: $unsupported)}"
  else
    DRIFT=$((DRIFT + 1))
    printf '[DRIFT]   %-5s expected exit=0 with four "failed: 0" lines%s, observed exit=%s lines=%s\n' \
      "$id" "${unsupported:+ and wasm-gc unsupported: $unsupported}" "$RC" "$lines"
    sed 's/^/          /' <<<"$OUT" | head -8
  fi
}

echo
echo "== root repository (documented verification commands, run as-is) =="
probe R1 "$ROOT" nonzero 'failed when formatting project' -- moon fmt --check
for target in wasm wasm-gc js native; do
  case "$target" in wasm|native) expect=zero ;; *) expect=nonzero ;; esac
  probe "R2-$target" "$ROOT" "$expect" - -- moon check --deny-warn --target "$target"
done
probe R3 "$ROOT" nonzero 'The type @http\.ServerConnection is undefined' -- moon test --target all
probe R4 "$ROOT" nonzero 'Failed to calculate build plan|No such file' -- \
  moon check --deny-warn -p entropy-cloud/nop-moonbit-audit-probes/pa5a_unused_var

echo
echo "== A. gate semantics (project-context.md verification table / dev guide G rules) =="
probe PA5a "$HERE" nonzero 'unused_value\): Unused variable' -- moon check --deny-warn pa5a_unused_var
probe PA5b "$HERE" nonzero 'lib.mbt.*|Expr Type Mismatch' -- moon check --deny-warn pa5b_test_type_error
probe PA5d "$HERE" nonzero 'blackbox_test.mbt' -- moon check --deny-warn pa5d_blackbox_type_error
probe PA5e "$HERE" nonzero 'whitebox_wbtest.mbt' -- moon check --deny-warn pa5e_whitebox_type_error
probe PA5c "$HERE" nonzero 'ambiguous_braces' -- moon check --deny-warn pa5c_ambiguous_braces
probe PA7 "$HERE" nonzero 'Int32' -- moon fmt --check pa7_fmt_int_alias
probe4 PA8 pa8_unsupported_tests 1
probe PB6a "$HERE" zero 'arg\[1\]=reflect-gen' -- moon run pb6_argv -- reflect-gen --out x
probe PB6b "$HERE" zero 'arg\[2\]=reflect-gen' -- moon run --target js pb6_argv -- reflect-gen

echo
echo "== B. language facts the nop architecture depends on =="
probe PB1 "$HERE" nonzero 'Cannot implement foreign trait .* for foreign type' -- moon check --deny-warn pb1_gen
probe4 PB1b pb1b_gen_wrapper
probe PB2a "$HERE" nonzero "because it is readonly" -- moon check --deny-warn pb2a_readonly_trait_plugin
probe4 PB2b pb2b_open_trait_app
probe PB2c "$HERE" nonzero 'is a trait, not a type' -- moon check --deny-warn pb2c_bare_trait_field
probe4 PB3 pb3_raise_fn_types
probe PB4 "$HERE" zero 'Finished' -- moon check --deny-warn pb4_mbti_surface
MBTI="$HERE/pb4_mbti_surface/pkg.generated.mbti"
mbti_line() { grep -F -- "$1" "$MBTI" | head -1 | sed -E 's/^[[:space:]]*//'; }
if [ -n "$(mbti_line 'mut y : Int32')" ] && [ -n "$(mbti_line 'raise LoadError')" ] \
  && [ -n "$(mbti_line 'pub struct Narrow')" ] && [ -n "$(mbti_line 'pub(all) struct Wide')" ] \
  && [ -z "$(mbti_line 'helper')" ]; then
  OK=$((OK + 1))
  printf '[matches] PB4b  .mbti  | mut=%s | %s | %s | private fn absent\n' \
    "$(mbti_line 'mut y : Int32')" "$(mbti_line 'pub fn Wide::read')" "$(mbti_line 'pub struct Narrow')"
else
  DRIFT=$((DRIFT + 1)); echo "[DRIFT]   PB4b  .mbti surface changed:"; sed 's/^/          /' "$MBTI"
fi
probe4 PB4c pb4b_cross_pkg_write
probe PB4d "$HERE" nonzero 'Cannot create values of the read-only type' -- moon check --deny-warn pb4c_readonly_construct
probe PB4e "$HERE" nonzero 'record field x is immutable' -- moon check --deny-warn pb4d_immutable_field_write
probe4 PB5a pb5_derive_builtin
probe PB5b "$HERE" nonzero "Don't know how to derive trait BeanOps" -- moon check --deny-warn pb5_derive_custom
probe PB7a "$HERE" zero 'Finished' -- moon check --deny-warn pb7a_using_alias
probe PB7b "$HERE" nonzero 'Parse error' -- moon check --deny-warn pb7b_pub_using_members
probe PB7c "$HERE" nonzero 'Parse error' -- moon check --deny-warn pb7c_pub_using_alias
probe PB7d "$HERE" nonzero 'Value hi not found in package' -- moon check --deny-warn pb7d_facade_consumer

echo
echo "== C. guide snippets compiled verbatim (lesson 01: normative code needs compile evidence) =="
probe PC1a "$HERE" nonzero 'expects 1 argument\(s\), but is given 2' -- moon check --deny-warn pc1a_quickcheck_two_args
probe4 PC1b pc1b_quickcheck_tuple
probe PC2a "$HERE" nonzero "unexpected token `:`" -- moon check --deny-warn pc2a_xlang_enum_verbatim
probe4 PC2b pc2b_xlang_enum_corrected
probe PC3a "$HERE" zero 'Finished' -- moon check --deny-warn pc3a_empty_map_argument
probe PC3b "$HERE" nonzero 'ambiguous_braces' -- moon check --deny-warn pc3b_empty_map_let
probe4 PC4 pc4_async_without_experimental_option 1

if [ "$WITH_FIX" -eq 1 ]; then
  echo
  echo "== D. fix prototype (PA4, scratch export of HEAD; needs a few minutes) =="
  OUT="$("$HERE/scripts/pa4_supported_targets_fix.sh" 2>&1 | strip)"
  STEP2="$(sed -n '/step 2/,$p' <<<"$OUT")"
  printf '%s\n' "$OUT" | sed 's/^/          /'
  if [ "$(grep -c -- '-> exit=0' <<<"$STEP2")" -eq 4 ] \
    && grep -q -- 'moon test --target all -> exit=2' <<<"$STEP2" \
    && grep -q -- 'failed: 12' <<<"$STEP2"; then
    OK=$((OK + 1))
    echo "[matches] PA4   | 4/4 backends check green after supported_targets; only the 12 live-PostgreSQL tests stay red"
  else
    DRIFT=$((DRIFT + 1)); echo "[DRIFT]   PA4   expected 4 x check exit=0 and test exit=2 with failed: 12 in step 2"
  fi
fi

if [ "$WITH_NETWORK" -eq 1 ]; then
  echo
  echo "== E. YAML library probe (PB8, scratch module + moon add) =="
  "$HERE/scripts/pb8_yaml_library.sh" 2>&1 | sed 's/^/          /'
fi

echo
echo "probes matching the 2026-12-26 baseline: $OK; drifted: $DRIFT"
[ "$DRIFT" -eq 0 ]
