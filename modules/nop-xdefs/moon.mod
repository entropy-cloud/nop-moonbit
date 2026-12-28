// MoonBit module manifest for nop-xdefs.
name = "entropy-cloud/nop-xdefs"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "xdefs", "xdef", "meta-model" ]

description = "xdef meta-model for the nop platform port: XDefinition/XDefNode/XDefAttribute/XDefProp structs with upstream-faithful BodyType (list/union/map) and SchemaKind (simple/list/map/obj/union) enums and the full 8-value XDefOverride family + XNode->meta-model parser bound to the schema-declared namespace (never a hardcoded xdef: literal) with the attribute type-decl prefix grammar (~!/&# prefixes, stdDomain[domain], :options, =default, @attr:) + doc-level check tables (check-unique/ref/mutex/require/def-type) + compile (local/external xdef-ref resolution via injected registry) and instance validation engine (structure/attr/std-domain minimal string-int-bool subset with injected handler contract, unknown-tag/attr + check-ns policy, check families) collecting all violations through nop-validate ValidationCollector with dotted node paths."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-serialization@0.1.0",
  "entropy-cloud/nop-validate@0.1.0",
  "entropy-cloud/nop-vfs@0.1.0",
}
