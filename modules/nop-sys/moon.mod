// MoonBit module manifest for nop-sys (WI12 nop-engines-formats).
name = "entropy-cloud/nop-sys"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "System-support pure-logic core for the nop platform port (WI12 nop-engines-formats): code-rule pattern template rendering over the closed 9-variable {@var:options} set (date variables/randNumber/seq/prop, MAX_COUNT=20, seq-overflow explicit throw) + sequence segment advance (cacheSize/stepSize/nextValue window; NO reset cycle — schema-only upstream, not ported), flat Dict→DictOption model with validation projection, (locale,key,value) i18n triple with locale-bucket registration, Maker-Checker 23-prop record face with PENDING→APPROVED/REJECTED projection + SoD guard (upstream has no status enum and no checker side — fidelity note in README) and lock lease/fencing predicates (version monotonic, holderId-conditioned renew/release). DB atomic allocation/lock threads/resource loading/REST = host."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
