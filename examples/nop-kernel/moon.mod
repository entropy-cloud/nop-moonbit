// Kernel vertical-slice example (M5-WI25): STANDALONE nested moon module.
// The root `moon` commands skip it (same isolation as examples/registry and
// examples/audit_probes) — member-level gates only, run from this directory.
// Workspace members are the unpublished sibling modules via up-tree paths
// (mooncakes registry does not carry entropy-cloud modules yet); the root
// moon.work is untouched, so tree-level test counts stay unchanged.
name = "entropy-cloud/nop-kernel-example"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "kernel", "example", "vertical-slice" ]

preferred_target = "wasm"

source = "src"

description = "Kernel vertical-slice example for the nop platform port: nop-boot startup_sequence driving config (profile+composite) -> ioc registry -> plugin lifecycle to app-ready, with nop-serialization JSON and nop-xdefs schema-validation smokes."

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-config@0.1.0",
  "entropy-cloud/nop-ioc@0.1.0",
  "entropy-cloud/nop-plugin@0.1.0",
  "entropy-cloud/nop-serialization@0.1.0",
  "entropy-cloud/nop-validate@0.1.0",
  "entropy-cloud/nop-xdefs@0.1.0",
  "entropy-cloud/nop-boot@0.1.0",
}
