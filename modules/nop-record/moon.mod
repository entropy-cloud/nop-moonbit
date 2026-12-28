// MoonBit module manifest for nop-record (WI23 nop-engines-formats).
name = "entropy-cloud/nop-record"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Record/table data model + record-mapping field transform and condition-validation pure-logic core for the nop platform port (WI23 nop-engines-formats): the concept-face record/table model projected from the nop-format/nop-record model/_gen meta classes (14 classes; upstream has NO named IRecord/ITable interface — concept face only, Closed Adjudication (a)) with the record input/output serialization port shapes (IModelBasedRecordInput/IModelBasedRecordOutput projections), the record-mapping field transform face ported from nop-kernel/nop-record-mapping (24 main java; the executor ModelBasedRecordMapping lives upstream in nop-kernel, NOT nop-record — key finding) as pure structs + apply functions: copy-by-from / alias naming / valueExpr / computeExpr with the expression evaluator INJECTED as a first-class function (upstream record-mapping when/computeExpr/valueExpr/itemFilterExpr are io.nop.core.lang.eval.IEvalFunction = @xlang expressions, adjudication (c) — the delivered nop-xlang evaluator is injected, no own predicate face for mapping), the IValueMapper projection, the StdDataType conversion matrix subset used by the text deserializer (string -> boolean/int/long/float/double + passthrough, StdDataType.convert projection), and the OWN restricted peek-match predicate face for nop-record switchOnRule (GET(offset,length) == value + and/or/not + wildcard rules, PeekMatchRuleParser grammar ported with a text-buffer checker, adjudication (c)). XML/XDSL mapping parsing = host; binary codec = WI24; Excel = WI25; io/reader + io/writer = host. The declared nop-core and nop-xlang deps are consumed by no package (evaluators are injected closures; the conversion matrix is hand-ported) — WI11 declared-unconsumed registration (Closed Adjudication (d))."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-xlang@0.1.0",
}
