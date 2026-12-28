// MoonBit module manifest for nop-code.
name = "entropy-cloud/nop-code"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "code-index", "call-graph" ]

description = "Multi-language code indexing / call-graph / dead-code analysis subset for the nop platform port: closed index model (Unit/Symbol/Ref/CallEdge) over XLang expression units, adapter anchored on nop-xpl parse reuse, call graph over nop-graph InMemoryGraph with explicit-entry BFS reachability and dead-unit complement."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-graph@0.1.0",
  "entropy-cloud/nop-xlang@0.1.0",
  "entropy-cloud/nop-xpl@0.1.0",
}
