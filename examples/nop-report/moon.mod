name = "entropy-cloud/nop-report-example"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "report", "example", "vertical-slice" ]

preferred_target = "wasm"

source = "src"

description = "Report vertical-slice example for the nop platform port: rule tree decision (injected predicates) -> record FieldMapping assembly over an explicit value-domain adapter (nop-core Value -> nop-record Value) -> report TableExpander row/col expansion -> excel cell-ref/serial-date output projection -> pdf geometry/TOC verification projection, error faces throughout."

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-xlang@0.1.0",
  "entropy-cloud/nop-rule@0.1.0",
  "entropy-cloud/nop-record@0.1.0",
  "entropy-cloud/nop-report@0.1.0",
  "entropy-cloud/nop-excel@0.1.0",
  "entropy-cloud/nop-pdf@0.1.0",
}
