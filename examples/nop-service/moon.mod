// nop-service-example root module manifest (§4.4 form; nop-ai-toolchain precedent).
// Data-service vertical-slice example (M2-WI12): STANDALONE nested moon module.
// The root `moon` commands skip it (same isolation as examples/nop-kernel,
// examples/nop-ai-toolchain) — member-level gates only, run from this
// directory. Workspace members are the unpublished sibling modules via up-tree
// paths (mooncakes registry does not carry entropy-cloud modules yet); the
// root moon.work is untouched, so tree-level test counts stay unchanged.
name = "entropy-cloud/nop-service-example"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "service", "data", "example", "vertical-slice" ]

preferred_target = "wasm"

source = "src"

description = "Data-service vertical-slice example for the nop platform port: CrudBiz (nop-biz) over a SQL-backed BizStore emitting SqlDesc through a nop-dao Driver, action/data permission hooks (nop-auth) on the invoke and query paths, and the structured query chain (nop-query -> nop-eql SqlDesc) with a live nop-postgres bridge behind the NOP_PG_LIVE_TESTS gate."

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
  "entropy-cloud/nop-dao@0.1.0",
  "entropy-cloud/nop-orm-model@0.1.0",
  "entropy-cloud/nop-query@0.1.0",
  "entropy-cloud/nop-biz@0.1.0",
  "entropy-cloud/nop-auth@0.1.0",
  "entropy-cloud/nop-postgres@0.1.0",
  "moonbit-community/postgres@0.1.4",
  "moonbitlang/async@0.22.5",
}
