// MoonBit module manifest for nop-xlang.
name = "entropy-cloud/nop-xlang"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "XLang expression frontend for the nop platform port: enum AST, instruction compiler, stack VM and tree-walk evaluator over nop-core values."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
