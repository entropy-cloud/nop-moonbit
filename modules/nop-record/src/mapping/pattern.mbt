/// patternField expansion (WI6 Closed Adjudication (c) residue 4) —
/// _RecordPatternFieldConfig.java closed field set: fromPattern(:80) / to(:179)
/// / ignore(:94) / ignoreWhenEmpty(:101) / mandatory / when / computeExpr(:44)
/// / valueExpr(:193) / schema(:172 projected-degraded) / type / defaultValue
/// / valueMapper / mapping(:142) / itemMapping(:121) / keyProp(:122) /
/// flattenFrom / flattenTo / beforeFieldMapping / afterFieldMapping(:31/24).
/// Application = RecordMappingTool.processPatternFields(:516-560) +
/// createFieldConfigFromPattern(:642-653): a pattern field generates dynamic
/// RecordFieldMappingConfigs — either fully dynamic (no fromPattern; target
/// name from `to`) or per source field matching fromPattern (matched fields
/// are consumed into the processed set; ignore=true consumes without mapping).
///
/// Declared degradations (README): upstream `to` supports expression templates
/// with pattern capture variables (evaluateToExpression) — projected as a
/// literal target name (None = keep the matched field name); upstream
/// ICompiledPathMatcher supports ant-style path patterns — projected as the
/// dot-segment glob subset (per-segment `*` wildcard).

///|
pub(all) struct PatternField {
  from_pattern : String?
  to : String?
  ignore : Bool
  ignore_when_empty : Bool
  mandatory : Bool
  when : EvalFn?
  compute_expr : EvalFn?
  value_expr : EvalFn?
  schema : String?
  data_type : @m.StdDataType?
  default_value : @m.Value?
  value_mapper : ValueMapper?
  mapping : String?
  item_mapping : RecordMapping?
  flatten_from : Bool
  flatten_to : Bool
  key_prop : String?
}

///|
/// PatternField::new — no pattern, no `to`; upstream defaults.
pub fn PatternField::new() -> PatternField {
  {
    from_pattern: None,
    to: None,
    ignore: false,
    ignore_when_empty: false,
    mandatory: false,
    when: None,
    compute_expr: None,
    value_expr: None,
    schema: None,
    data_type: None,
    default_value: None,
    value_mapper: None,
    mapping: None,
    item_mapping: None,
    flatten_from: false,
    flatten_to: false,
    key_prop: None,
  }
}

///|
/// RecordMappingTool.createFieldConfigFromPattern(:642-653) projection: the
/// pattern field's declared face is copied onto a dynamic FieldMapping with
/// name = target field name and from = matched source field name (None when
/// fully dynamic).
pub fn PatternField::create_field_config(
  self : PatternField,
  target_field_name : String,
  source_field_name : String?,
) -> FieldMapping {
  {
    ..FieldMapping::new(target_field_name),
    from: source_field_name,
    mapping: self.mapping,
    compute_expr: self.compute_expr,
    value_expr: self.value_expr,
    when: self.when,
    schema: self.schema,
    item_mapping: self.item_mapping,
    value_mapper: self.value_mapper,
    data_type: self.data_type,
    default_value: self.default_value,
    mandatory: self.mandatory,
    ignore_when_empty: self.ignore_when_empty,
    flatten_from: self.flatten_from,
    flatten_to: self.flatten_to,
    is_virtual: self.key_prop is Some(_),
  }
}

///|
/// RecordMappingTool.processPatternFields(:516-560) projection: iterate the
/// pattern fields in declaration order against the source field names;
/// matched fields are appended to `processed` (consumed, never re-matched by a
/// later pattern). Generated configs are returned in generation order; the
/// caller applies them immediately (map_object does).
pub fn process_pattern_fields(
  pattern_fields : Array[PatternField],
  source : Map[String, @m.Value],
  processed : Array[String],
) -> Array[FieldMapping] {
  let generated : Array[FieldMapping] = []
  for pf in pattern_fields {
    match pf.from_pattern {
      None =>
        // fully dynamic generation (no source matching): `to` names the
        // target; a missing `to` yields no field (upstream evaluateToExpression
        // null -> continue).
        match pf.to {
          Some(target) => generated.push(pf.create_field_config(target, None))
          None => ()
        }
      Some(pattern) =>
        for name, _ in source {
          if array_contains(processed, name) {
            continue
          }
          if glob_match(pattern, name) {
            if pf.ignore {
              array_add_unique(processed, name)
              continue
            }
            let target = match pf.to {
              Some(t) => t
              None => name
            }
            generated.push(pf.create_field_config(target, Some(name)))
            array_add_unique(processed, name)
          }
        }
    }
  }
  generated
}

///|
/// Dot-segment glob subset of ICompiledPathMatcher: the pattern and the field
/// name split on '.'; `*` matches any single segment, everything else is exact.
pub fn glob_match(pattern : String, name : String) -> Bool {
  let p_segs = split_on_dot(pattern)
  let n_segs = split_on_dot(name)
  if p_segs.length() != n_segs.length() {
    return false
  }
  for i in 0..<p_segs.length() {
    if p_segs[i] != "*" && p_segs[i] != n_segs[i] {
      return false
    }
  }
  true
}

///|
fn split_on_dot(s : String) -> Array[String] {
  let segs : Array[String] = []
  let buf = StringBuilder()
  for i in 0..<s.length() {
    let code = s[i].to_int()
    if code == 46 {
      segs.push(buf.to_string())
      buf.reset()
    } else {
      buf.write_char(Int32::unsafe_to_char(code))
    }
  }
  segs.push(buf.to_string())
  segs
}
