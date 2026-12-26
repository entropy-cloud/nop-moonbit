#!/bin/bash
# L-02 probe: compile the *landed* §3 L1 `enum Expr` block of xlang-porting.md
# verbatim on all four backends. Evidence for ISS-0012 exit.
#
# The landed block references `Value`, `Ident`, `BinaryOp`, which the same doc
# section describes (L133 value enum etc.). The preamble below only supplies
# those supporting definitions; the enum block itself is the extracted text.
set -u
export PATH="$HOME/.moon/bin:$PATH"
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
DOC="$ROOT/docs/moonbit-guide/01-parsing/xlang-porting.md"
SCRATCH="$ROOT/_tmp/l02-probe-scratch"

rm -rf "$SCRATCH"
mkdir -p "$SCRATCH/src"

cat > "$SCRATCH/src/lib.mbt" <<'EOF'
// Preamble: supporting definitions referenced by the L1 AST block in the doc.
#derive(Debug)
pub(all) enum Value {
  VInt(Int)
}

///|
#derive(Debug)
pub(all) struct Ident {
  name : String
}

///|
#derive(Debug)
pub(all) enum BinaryOp {
  Add
  Sub
}

EOF

# Extract the first moonbit fence after "### L1 AST 数据模型", verbatim.
awk '/^### L1 AST 数据模型/{f=1} f&&/^```moonbit$/{inblock=1;next} f&&/^```$/{exit} inblock{print}' \
  "$DOC" >> "$SCRATCH/src/lib.mbt"

if ! grep -q 'enum Expr' "$SCRATCH/src/lib.mbt"; then
  echo "l02 probe: failed to extract enum block from $DOC" >&2
  exit 9
fi

cat > "$SCRATCH/src/moon.pkg" <<'EOF'
// no imports
EOF
cat > "$SCRATCH/moon.mod" <<'EOF'
name = "entropy-cloud/nop-moonbit-l02-probe"
version = "0.1.0"
EOF

echo "== landed block tail =="; tail -12 "$SCRATCH/src/lib.mbt"
cd "$SCRATCH" || exit 9
for t in wasm wasm-gc js native; do
  echo "== moon check --deny-warn --target $t =="
  moon check --deny-warn --target "$t" || { echo "l02: check $t FAILED exit=$?"; exit 1; }
done
echo "l02 probe: PASS (landed xlang-porting.md L1 enum compiles on wasm/wasm-gc/js/native)"
