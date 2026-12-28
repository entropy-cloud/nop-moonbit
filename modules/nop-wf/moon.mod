// MoonBit module manifest for nop-wf.
name = "entropy-cloud/nop-wf"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Workflow / approval pure-logic core (step lifecycle, exec-group vote aggregation, delegation, seq signing, sub-flow / signal projection, timeout + scanner backoff) for the nop platform port."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-xlang@0.1.0",
}
