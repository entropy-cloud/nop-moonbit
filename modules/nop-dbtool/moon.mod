// MoonBit module manifest for nop-dbtool.
name = "entropy-cloud/nop-dbtool"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Database metadata container + schema diff/sync DDL text generation for the nop platform port: closed DataBaseMeta wrapper (tables reuse nop-orm-model entity structs), private DbProbe trait (JDBC discovery = host), OrmDbDiffer-ordered sync SQL generation over the WI3 closed diff surface, plus WI4 external-output contract faces (diff/useless-diff/type-change external shapes, reverse-db boundary with oracle-reverse vocabulary + fail-closed rejection, CLI command-name projections) — no JDBC connection, no migration CLI execution (host surfaces)."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-config@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
  "entropy-cloud/nop-orm-model@0.1.0",
}
