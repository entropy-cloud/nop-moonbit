// MoonBit module manifest for nop-graphql-exec.
name = "entropy-cloud/nop-graphql-exec"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "GraphQL executor kernel for the nop platform port: minimal query/mutation document parser, schema validator with dotted path errors, duplicate-reject resolver registry, and resolver-driven execution with one transaction per mutation document."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-graphql-schema@0.1.0",
  "moonbit-community/postgres@0.1.4",
  "moonbitlang/async@0.22.5",
}
