// MoonBit module manifest for nop-serialization.
name = "entropy-cloud/nop-serialization"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "serialization" ]

description = "Value <-> JSON/XML/YAML/record codecs for the nop platform port, with explicit polymorphic type-tag dispatch."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
