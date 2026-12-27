// MoonBit module manifest for nop-xpath.
name = "entropy-cloud/nop-xpath"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "xpath", "xt" ]

description = "XPath subset evaluation + XT tree transformation for the nop platform port: a pinned XPath subset AST/parser/evaluator over XNode trees (root/child/wildcard/current/parent/cascade/index/attr-exists/attr-equality/xlang-expr predicate/union steps with @attr/text()/value/tag terminal operators) and an XT rule engine (rule table Array[(pattern, transform)] + recursive XNode rewrite) with the 8 landed instructions If/Choose/Each/Value/ValueOutput/CopyNode/CopyBody/Script, expression evaluation delegated to nop-xlang::eval."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-serialization@0.1.0",
  "entropy-cloud/nop-xlang@0.1.0",
}
