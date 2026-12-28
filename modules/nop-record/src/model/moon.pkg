// Record/table model package (Closed Adjudication (a)+(c)): the concept-face
// record/table model projected from upstream
// nop-format/nop-record/src/main/java/io/nop/record/model/_gen/ (14 meta
// classes: _RecordObjectMeta / _RecordFieldMeta / _RecordSimpleFieldMeta /
// _RecordAggregateFieldMeta / _RecordFileMeta / _RecordFileBodyMeta /
// _RecordPaginationMeta / _RecordParamMeta / _RecordTypeMeta /
// _RecordDefinitions / _RecordImportModel / _RecordTemplateModel /
// _RecordTemplateFieldModel / _PacketCodecModel) — upstream has NO named
// IRecord/ITable interface, so MoonBit ports the concept face as structs
// (closed field sets of the key meta classes). The serialization port shapes
// project serialization/IModelBasedRecordInput.java /
// IModelBasedRecordOutput.java. The peek-match predicate AST
// (match/IPeekMatchRule + PeekMatchRuleParser Condition/LogicalExpr/NotExpr
// node shapes) lives here because _RecordFieldMeta._switchOnRule references
// it; the DSL parser + buffer checker evaluator live in src/mapping.
// IEvalFunction hooks (afterRead/beforeRead/repeatUntil/switchOnExpr,
// _RecordFieldMeta.java:21-109) are projected as injected first-class
// closures (EvalHook) per Closed Adjudication (c).
//
// Zero import (Closed Adjudication (d)): moon.mod declares nop-core +
// nop-xlang per the owner row (module map §6.6) but no package consumes them
// — evaluators are injected closures and the StdDataType conversion matrix is
// hand-ported in src/mapping; WI11 declared-unconsumed registration
// (precedent WI12-WI18). XML/XDSL parsing, io/reader + io/writer, codec/ =
// host or WI24 (e).
