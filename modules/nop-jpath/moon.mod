// MoonBit module manifest for nop-jpath.
name = "entropy-cloud/nop-jpath"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "jpath" ]

description = "JPath path-query / property-access over Value object trees for the nop platform port: pinned grammar parse -> segment optimize -> executor with pinned list propagation. Read face only; write path and full regex engine degraded."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-serialization@0.1.0",
}
