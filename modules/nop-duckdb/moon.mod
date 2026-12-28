// MoonBit module manifest for nop-duckdb.
name = "entropy-cloud/nop-duckdb"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "duckdb" ]

description = "DuckDB analytics-layer portable face for the nop platform port: SQL text generation (upstream-anchored statement envelopes plus roadmap-synthesized select/aggregate builders), RFC4180 CSV parsing with a closed type-inference set, and a tabular result-set model. DuckDB engine execution / JDBC bridging is host domain (duckdb_jdbc 1.5.6.0); Parquet parsing is an explicit adjudicated degradation to the host engine read_parquet()."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
