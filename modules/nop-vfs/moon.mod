// MoonBit module manifest for nop-vfs.
name = "entropy-cloud/nop-vfs"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "vfs" ]

description = "Layered virtual filesystem for the nop platform port: path normalization, in-memory resource store, delta prefix routing, and explicit tenant prefix composition."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
