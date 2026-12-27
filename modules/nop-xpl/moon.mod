// MoonBit module manifest for nop-xpl.
name = "entropy-cloud/nop-xpl"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "xpl", "template" ]

description = "XPL/XLib template layer for the nop platform port: template AST (text / ${expr} interpolation / tag call / attribute-template), XNode->AST parsing with interpolation scanning and xlib declaration faces, and an evaluation/render engine with an injectable ExprEvaluator defaulting to nop-xlang::eval, named-slot machinery, and an XplRenderer implementing nop-codegen's TemplateRenderer contract."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-serialization@0.1.0",
  "entropy-cloud/nop-xlang@0.1.0",
  "entropy-cloud/nop-codegen@0.1.0",
}
