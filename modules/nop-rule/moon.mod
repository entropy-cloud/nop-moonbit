// MoonBit module manifest for nop-rule.
name = "entropy-cloud/nop-rule"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Deterministic decision-tree / decision-matrix rule engine (multi-output + aggregation) for the nop platform port."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-xlang@0.1.0",
}
