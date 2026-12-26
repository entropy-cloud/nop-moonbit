// MoonBit module manifest for nop-eql.
name = "entropy-cloud/nop-eql"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "EQL subset engine for the nop platform port: lexer, parser, AST, SQL generation and driver contract."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
