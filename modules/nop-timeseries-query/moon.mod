// MoonBit module manifest for nop-timeseries-query.
name = "entropy-cloud/nop-timeseries-query"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Time-series query kernel for the nop platform port: bucketing/downsampling, latest-value selection, bounded write queue with backpressure and pushdown SQL generation over @eql.SqlDesc/@value.Value."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
}
