/// Injected-evaluator faces (Closed Adjudication (c)): upstream
/// record-mapping conditions are io.nop.core.lang.eval.IEvalFunction —
/// MoonBit receives the delivered nop-xlang evaluator as a first-class
/// closure (scope, value) -> value. Compiling / loading @xlang expressions =
/// host; this face only carries the injection shape.

///|
pub(all) struct EvalFn {
  call : (Map[String, @m.Value], @m.Value) -> @m.Value raise MappingError
}

///|
/// IValueMapper projection (_RecordFieldMappingConfig.java:200
/// IValueMapper<String,Object>): a named map step applied to the from-value
/// before target set. Upstream mapper registry = host; the shape is ported.
pub(all) struct ValueMapper {
  map_fn : (@m.Value) -> @m.Value raise MappingError
}

///|
/// FieldMapping struct — the _RecordFieldMappingConfig closed field set
/// relevant to the pure apply face: name(:143) / from(:94) / alias set /
/// mapping ref(:136) / valueExpr(:193) / computeExpr(:45) / when(:221) /
/// itemFilterExpr(:108) / defaultValue / mandatory / ignoreWhenEmpty /
/// virtual / varName / optional-flatten family carried as booleans /
/// data_type = IGenericType(:186) projected onto the StdDataType subset.
/// WI6 DELTA slots (Closed Adjudication (c)): itemMapping(:121 resolved
/// injection — ref resolution by name = host, the RESOLVED config is injected)
/// / schema(:172 ISchema projected-declared — execution = host / nop-validate
/// schema layer) / flattenFrom(:80) / flattenTo(:87) booleans.
pub(all) struct FieldMapping {
  name : String
  from : String?
  aliases : Array[String] // upstream xml name: alias (reserved word in MoonBit — renamed)
  mapping : String?
  when : EvalFn?
  compute_expr : EvalFn?
  value_expr : EvalFn?
  item_filter_expr : EvalFn?
  value_mapper : ValueMapper?
  data_type : @m.StdDataType?
  default_value : @m.Value?
  var_name : String?
  mandatory : Bool
  ignore_when_empty : Bool
  is_virtual : Bool
  schema : String?
  item_mapping : RecordMapping?
  flatten_from : Bool
  flatten_to : Bool
}

///|
/// FieldMapping::new — name only; upstream defaults (booleans false, sets
/// empty, exprs None).
pub fn FieldMapping::new(name : String) -> FieldMapping {
  {
    name,
    from: None,
    aliases: [],
    mapping: None,
    when: None,
    compute_expr: None,
    value_expr: None,
    item_filter_expr: None,
    value_mapper: None,
    data_type: None,
    default_value: None,
    var_name: None,
    mandatory: false,
    ignore_when_empty: false,
    is_virtual: false,
    schema: None,
    item_mapping: None,
    flatten_from: false,
    flatten_to: false,
  }
}

///|
/// itemFilterExpr projection (model/_gen/_RecordFieldMappingConfig.java:108
/// — 当 Map 或者 Collection 结构进行映射时，可以判断每个条目是否需要映射):
/// keep the entries for which the injected evaluator returns a truthy value.
pub fn FieldMapping::filter_items(
  self : FieldMapping,
  items : Array[@m.Value],
) -> Array[@m.Value] raise MappingError {
  match self.item_filter_expr {
    None => items
    Some(f) => {
      let kept : Array[@m.Value] = []
      for item in items {
        if (f.call)(Map([]), item).is_truthy() {
          kept.push(item)
        }
      }
      kept
    }
  }
}
