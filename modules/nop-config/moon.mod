// MoonBit module manifest for nop-config.
name = "entropy-cloud/nop-config"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "config" ]

description = "Config sources (props/key-file/profile/composite), dynamic config change application (diff/coalescing/pattern subscriptions) and value enhancement (placeholder + plain conversion) for the nop platform port."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-serialization@0.1.0",
}
