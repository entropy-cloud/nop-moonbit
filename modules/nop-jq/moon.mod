// MoonBit module manifest for nop-jq.
name = "entropy-cloud/nop-jq"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "jq" ]

description = "jq 1.7.1 subset query engine for the nop platform port: closed-grammar lexer/parser -> streaming generator evaluator over nop-core Value with a closed builtin set. Public jq 1.7.1 spec semantics; upstream nop-tools/nop-jq used as structural reference only."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-serialization@0.1.0",
}
