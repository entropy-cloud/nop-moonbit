// MoonBit module manifest for nop-metadata (WI14 nop-engines-formats).
name = "entropy-cloud/nop-metadata"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Metadata semantic-layer / SQL lineage / data-quality reconciliation pure-logic core for the nop platform port (WI14 nop-engines-formats): scoped SQL-subset AST + column→source lineage extraction (direct/aggregated/derived three-value transformType, alias scope resolution, unresolved explicit marking, CTE recursive penetration with cycle guard, WITH RECURSIVE / multi-statement / non-SELECT explicit errors, edge-set projection — no in-memory graph), lineage tag-propagation closure, quality rule face + four-state PASS/FAIL/ERROR/SKIP judgment, reconciliation MATCHED/UNMATCHED/MULTIPLE/MANUAL decision with 50-candidate cap, and semantic-layer minimal faces (Measure/Dimension/SemanticType). Upstream lineage parses via nop-orm-eql (io.nop.orm.eql), NOT nop-eql — nop-eql is declared per the owner row but consumed nowhere (WI11 declared-unconsumed registration). Metadata storage / visualization / scheduler / alert / scorer / candidate matching = host."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
}
