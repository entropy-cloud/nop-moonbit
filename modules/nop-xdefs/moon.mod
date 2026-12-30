// MoonBit module manifest for nop-xdefs.
name = "entropy-cloud/nop-xdefs"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "xdefs", "xdef", "meta-model" ]

description = "xdef meta-model for the nop platform port: XDefinition/XDefNode/XDefAttribute/XDefProp structs with upstream-faithful BodyType (list/union/map) and SchemaKind (simple/list/map/obj/union) enums and the full 8-value XDefOverride family + XNode->meta-model parser bound to the schema-declared namespace (never a hardcoded xdef: literal) with the attribute type-decl prefix grammar (~!/&# prefixes, stdDomain[domain], :options, =default, @attr:) + doc-level check tables (check-unique/ref/mutex/require/def-type) + compile (local/external xdef-ref resolution via injected registry) and instance validation engine (structure/attr/std-domain minimal string-int-bool subset with injected handler contract, unknown-tag/attr + check-ns policy, check families) collecting all violations through nop-validate ValidationCollector with dotted node paths + x:extends inheritance and delta merge semantic contracts (8-override DeltaMerger projection with child-implicit merge-replace and final guard, OverrideHelper merge-operator table, super:{currentPath} extends chain with gen/post-extends phases, JSON delta face, _delta/{layer}/{same-path} first-hit path mapping wired to the WI2 LayeredVfs faces, loud ERR_XDSL_NOT_FIND_SUPER_NODE missing-base rejection, frozen silent-whole-file-replace divergence registration). + xmeta model-side compat (WI5: .xmeta validation entry bound to the mounted xmeta.xdef contract via the generic xdsl-loader registration form (root <meta> + xdef:ref schema/obj-schema.xdef) reusing the WI3 compile/validate faces with the {exitCode, files, summary} envelope, x:extends inheritance + _-prefix delta base resolution wired to the WI4 delta faces over the LayeredVfs loader, and the graphql:*/dict metadata declaration projection face (obj-schema.xdef L97-100 + schema.xdef:30 dict, projection-only)."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-serialization@0.1.0",
  "entropy-cloud/nop-validate@0.1.0",
  "entropy-cloud/nop-vfs@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
  "entropy-cloud/nop-orm-model@0.1.0",
}
