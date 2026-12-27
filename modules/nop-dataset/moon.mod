// MoonBit module manifest for nop-dataset.
name = "entropy-cloud/nop-dataset"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "dataset" ]

description = "DataSet/DataTable row-column model for the nop platform port: meta (column meta + rename/project transforms), row contract, eager in-memory DataSet with limit/transform/cache operators, and agg/sort extensions."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
