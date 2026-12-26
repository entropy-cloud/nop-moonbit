// MoonBit module manifest for nop-postgres.
name = "entropy-cloud/nop-postgres"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "SqlDesc-to-PostgreSQL adapter for the nop platform port: ?-to-$n placeholder rewrite, Value boxing/unboxing, DecText/NumericDec codecs, unified PgAdapterError, and pool/client connection helpers over moonbit-community/postgres."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
  "moonbit-community/postgres@0.1.4",
  "moonbitlang/async@0.22.5",
}
