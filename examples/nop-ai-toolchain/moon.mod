// Toolchain vertical-slice example (M3-WI7): STANDALONE nested moon module.
// The root `moon` commands skip it (same isolation as examples/nop-kernel,
// examples/registry, examples/audit_probes) — member-level gates only, run
// from this directory. Workspace members are the unpublished sibling modules
// via up-tree paths (mooncakes registry does not carry entropy-cloud modules
// yet); the root moon.work is untouched, so tree-level test counts stay
// unchanged.
name = "entropy-cloud/nop-ai-toolchain-example"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "ai", "toolchain", "example", "vertical-slice" ]

preferred_target = "wasm"

source = "src"

description = "Toolchain vertical-slice example for the nop platform port: XLang expression texts -> nop-code CodeIndex -> nop-code analysis (reachable/dead/cycles) -> JSON projection via nop-serialization -> nop-jq queries -> nop-ai contract model (AgentPlan validate + InMemoryVectorStore with index-derived vectors), with nop-codec crc32 and nop-http upload-header smokes."

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-code@0.1.0",
  "entropy-cloud/nop-jq@0.1.0",
  "entropy-cloud/nop-ai@0.1.0",
  "entropy-cloud/nop-serialization@0.1.0",
  "entropy-cloud/nop-codec@0.1.0",
  "entropy-cloud/nop-http@0.1.0",
}
