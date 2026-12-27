// MoonBit module manifest for nop-cache.
name = "entropy-cloud/nop-cache"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "cache" ]

description = "ICache contract (atomic put_if_absent / compute_if_absent semantics) + local LRU/LFU/TTL cache algorithms + tiered two-level composition for the nop platform port."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
