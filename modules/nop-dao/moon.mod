// MoonBit module manifest for nop-dao.
name = "entropy-cloud/nop-dao"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Persistence boundary for the nop platform port: minimal Driver trait (execute + transaction triple), MockDriver, with_tx scope and explicit dirty-tracking Session (INV-S2 projection)."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
}
