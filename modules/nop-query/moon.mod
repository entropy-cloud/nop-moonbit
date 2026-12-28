// MoonBit module manifest for nop-query.
name = "entropy-cloud/nop-query"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Structured query (QueryBean) model, main/sub-query splitting, dimension alignment and in-memory merge for the nop platform port — pure logic face; SQL execution injected via QueryRunner (host)."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
}
