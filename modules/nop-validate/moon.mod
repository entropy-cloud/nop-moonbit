// MoonBit module manifest for nop-validate.
name = "entropy-cloud/nop-validate"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "validate" ]

description = "Layered validation model for the nop platform port: structured ValidationError{code,message,path} + explicit ValidationCollector (collect-all default / fail_fast raising through the nop-core ErrCtx/suberror raise-style bridge) + built-in rule library (required/range/min-max length/pattern subset with regex degradation/enum/custom) with and/or/not combinators + when conditional triggers + declarative field-to-rules schema executor over nop-core Value trees."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
