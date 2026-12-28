// Field-mapping package (Closed Adjudication (b)+(c)): the record-mapping
// transform face from upstream nop-kernel/nop-record-mapping (24 main java)
// as pure structs + apply functions. Field semantics from
// model/_gen/_RecordFieldMappingConfig.java — copy/rename = from(:94) /
// name(:143) / alias set, transform = mapping(:136) / valueExpr(:193) /
// computeExpr(:45), type = IGenericType _type(:186) / IValueMapper
// _valueMapper(:200), trim/clip family = ignoreWhenEmpty / flattenFrom /
// flattenTo / optional / virtual / varName / defaultValue / mandatory. The
// executor = impl/ModelBasedRecordMapping.java (mapField0 ordering ported
// into FieldMapping::apply_field; sub-mapping traversal mapObjectField /
// mapMapField / mapCollectionField + RecordMappingTool = host orchestration,
// ESubMappingHost fail-closed). Condition adjudication (c):
// record-mapping when/computeExpr/valueExpr/itemFilterExpr are
// io.nop.core.lang.eval.IEvalFunction = @xlang expressions — the delivered
// nop-xlang evaluator is INJECTED here as first-class closures (EvalFn); no
// own predicate face for mapping. The peek-match DSL parser + text-buffer
// checker (PeekMatchRuleParser grammar: GET(offset,length) == value, and /
// or / not / parentheses / wildcard rules, ModelBasedTextRecordDeserializer
// .java:136-169 TextDataPeekChecker peek(offset,length) equality) live here
// as the OWN restricted predicate face for nop-record switchOnRule.
// StdDataType.convert projection = the text-deserializer conversion matrix
// (string -> boolean/int/long/float/double + passthrough,
// ModelBasedTextRecordDeserializer.java:120-124 convertByStdDataType).
//
// Package import: entropy-cloud/nop-record/model only (as @m). The declared
// nop-core / nop-xlang module deps are consumed by no package (WI11
// declared-unconsumed registration). XML/XDSL mapping parsing (record-mapping
// .xdef / RecordModelParseHelper) = host; md/ markdown DSL loader = host.
