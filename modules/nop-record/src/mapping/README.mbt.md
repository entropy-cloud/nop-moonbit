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

// WI6 DELTA faces (plan 2026-12-29-9100, Closed Adjudication (c) residues,
// zero-redo of the WI23 X1-X8/M1-M7 delivered blocks):
// - itemMapping application: FieldMapping.item_mapping carries the RESOLVED
//   RecordMapping (ref-by-name resolution = host); apply_field maps every
//   list/map element through map_object (ModelBasedRecordMapping.java:83-95
//   mapMapField/mapCollectionField; scalar shape -> EFieldNotCollectionType;
//   null -> mandatory-guard else skip).
// - itemFilterExpr application: filter_items / per-entry filter applied
//   BEFORE item mapping (declared face; evaluation = dsl WI6 carrier via
//   injected EvalFn closures).
// - flattenFrom/flattenTo: flatten_list_parse / flatten_list_generate port
//   FlattenListProcessor (`{prefix}-{index}-{prop}` wire shape; int-index
//   guard -> EFlattenBadFieldName; index ascending; empty rows dropped;
//   dotted props descend nested maps). Field booleans flattenFrom(:80) /
//   flattenTo(:87) wired into apply_field (prefix = from-or-name).
// - patternField expansion: PatternField + process_pattern_fields
//   (RecordMappingTool.java:516-560) + create_field_config (:642-653 face);
//   glob = dot-segment `*` subset of ICompiledPathMatcher (degradation).
// - reverse mapping: reverse_mapping_name (StringHelper.reverseMappingName;
//   first `_to_` swap, package prefix preserved) — reverse = same registry
//   face under the reversed name (MarkdownDslResourceLoader.java:22-64).
// - mapping-level faces: RecordMapping (name/fromClass/toClass DTO carrier/
//   ignoreUnknownFields/baseMapping declared-ref/before+afterMapping hooks/
//   fields/patternFields) + map_object (executeForObject order) +
//   check_unknown_fields (flatten prefixes consume their key families).
// - schema face: FieldMapping/PatternField `schema : String?` declared ref
//   (ISchema :172) — projected-degraded; execution = host / nop-validate
//   schema layer.
// - MessageBean: upstream pin has NO generic MessageBean data-exchange face
//   -> not-run(missing-capability) registration; NOT implemented.
// Degradations: upstream `to` expression templates with pattern-capture vars
// = literal target name here (None = keep matched name); itemMapping element
// face is map-backed (VMap rows; scalars raise); upstream ignoreUnknownFields
// enforcement points (markdown/json hosts) projected onto
// RecordMapping::check_unknown_fields.
