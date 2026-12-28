// MoonBit module manifest for nop-orm-model.
name = "entropy-cloud/nop-orm-model"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "orm" ]

description = "ORM model surface for the nop platform port: closed Entity/Column/Relation(ToOne/ToMany)/UniqueKey/Index struct family, stdSqlType<->stdDataType two-way mapping (28 verbatim pairs + WI9a aliases), private-emission CREATE TABLE/ALTER DDL and the closed eight-op migration diff — no runtime ORM (ISS-0009 projection layer)."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
}
