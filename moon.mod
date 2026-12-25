// MoonBit module manifest for nop-moonbit.
// Docs: https://docs.moonbitlang.com/en/latest/toolchain/moon/module.html
name = "entropy-cloud/nop-moonbit"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

keywords = [ ]

preferred_target = "wasm"

description = "AGE-governed MoonBit development workspace and AI development guide."

import {
  "moonbitlang/moonback@0.10.0",
  "moonbit-community/postgres@0.1.4",
  "moonbitlang/async@0.22.5",
  "moonbit-community/rabbita@0.20.0",
  "moonbitlang/x@0.5.10",
  "moonbit-community/bundle@0.1.0",
}
