#!/bin/bash
# L-01 probe: compile the *landed* §3 quickcheck example of testing.md verbatim.
# Evidence for ISS-0011 exit: the fixed snippet (single-parameter, tuple form)
# must pass `moon check --deny-warn` and `moon test --target all` on a scratch
# package that imports moonbitlang/core/quickcheck for "test".
set -u
export PATH="$HOME/.moon/bin:$PATH"
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
DOC="$ROOT/docs/moonbit-guide/03-engineering/testing.md"
SCRATCH="$ROOT/_tmp/l01-probe-scratch"

rm -rf "$SCRATCH"
mkdir -p "$SCRATCH/src"

# Extract the first moonbit fence after the "## 3. 属性测试" heading, verbatim.
awk '/^## 3\. 属性测试/{f=1} f&&/^```moonbit$/{inblock=1;next} f&&/^```$/{exit} inblock{print}' \
  "$DOC" > "$SCRATCH/src/lib.mbt"

if ! grep -q '@quickcheck.check' "$SCRATCH/src/lib.mbt"; then
  echo "l01 probe: failed to extract quickcheck snippet from $DOC" >&2
  exit 9
fi

cat > "$SCRATCH/src/moon.pkg" <<'EOF'
import {
  "moonbitlang/core/quickcheck",
}
EOF
cat > "$SCRATCH/moon.mod" <<'EOF'
name = "entropy-cloud/nop-moonbit-l01-probe"
version = "0.1.0"
EOF

echo "== landed snippet =="; cat "$SCRATCH/src/lib.mbt"
echo "== moon check --deny-warn =="
cd "$SCRATCH" || exit 9
moon check --deny-warn || { echo "l01: check FAILED exit=$?"; exit 1; }
echo "== moon test --target all =="
moon test --target all || { echo "l01: test FAILED exit=$?"; exit 1; }
echo "l01 probe: PASS (landed testing.md §3 snippet compiles and tests clean)"
