#!/bin/bash
# L-11b probe: in `for a, b in xs` the first variable is the INDEX, the second
# the element. Compile-verified minimal scratch on all four backends.
set -u
export PATH="$HOME/.moon/bin:$PATH"
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
SCRATCH="$ROOT/_tmp/l11b-for-pair-scratch"

rm -rf "$SCRATCH"
mkdir -p "$SCRATCH/src"

cat > "$SCRATCH/src/lib.mbt" <<'EOF'
///|
test "for a, b in xs: a is the index, b is the element" {
  let xs = ["x", "y", "z"]
  let pairs : Array[(Int, String)] = []
  for a, b in xs {
    pairs.push((a, b))
  }
  assert_true(pairs.length() == 3)
  assert_true(pairs[0] == (0, "x"))
  assert_true(pairs[1] == (1, "y"))
  assert_true(pairs[2] == (2, "z"))
}
EOF
cat > "$SCRATCH/src/moon.pkg" <<'EOF'
// no imports
EOF
cat > "$SCRATCH/moon.mod" <<'EOF'
name = "entropy-cloud/nop-moonbit-l11b-probe"
version = "0.1.0"
EOF

cd "$SCRATCH" || exit 9
for t in wasm wasm-gc js native; do
  echo "== moon check --deny-warn --target $t =="
  moon check --deny-warn --target "$t" || { echo "l11b: check $t FAILED exit=$?"; exit 1; }
done
echo "== moon test --target all =="
moon test --target all || { echo "l11b: test FAILED exit=$?"; exit 1; }
echo "l11b probe: PASS (for a, b in xs: first var is index)"
