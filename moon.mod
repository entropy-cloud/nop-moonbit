// MoonBit module manifest for nop-moonbit.
// Docs: https://docs.moonbitlang.com/en/latest/toolchain/moon/module.html
name = "entropy-cloud/nop-moonbit"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ ]

preferred_target = "wasm"

description = "Nop platform reference implementation on MoonBit + ecosystem seed, AGE-governed."

import {
  "moonbitlang/moonback@0.10.0",
  "moonbit-community/postgres@0.1.4",
  "moonbitlang/async@0.22.5",
  "moonbit-community/rabbita@0.20.0",
  "moonbit-community/bundle@0.1.0",
  "moonbit-community/yaml@0.0.10",
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-config@0.1.0",
  "entropy-cloud/nop-rule@0.1.0",
  "entropy-cloud/nop-serialization@0.1.0",
  "entropy-cloud/nop-record@0.1.0",
  "entropy-cloud/nop-datav@0.1.0",
  "entropy-cloud/nop-xpl@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
  "entropy-cloud/nop-graphql-schema@0.1.0",
  "entropy-cloud/nop-graphql-exec@0.1.0",
  "entropy-cloud/nop-postgres@0.1.0",
}
