/// RecordMapping-level faces (WI6 Closed Adjudication (c) residue 6+8) —
/// _RecordMappingConfig.java closed field set: name(:77) / fromClass(:66) /
/// toClass(:101) / ignoreUnknownFields(:73) / baseMapping(:31) /
/// beforeMapping(:38) / afterMapping(:24) / fields(:59) / patternFields(:87).
/// DTO carrier face (adjudication (a)): DTO = fromClass/toClass class-mapping
/// carrier (upstream has NO independent DtoModel surface). NO generic
/// MessageBean face is ported — upstream pin has none (only concrete
/// RuleLogMessageBean / MqttMessageBean); registered
/// `not-run(missing-capability)`, not invented.
///
/// Mapping hooks (RecordMappingTool.executeForObject :89-99):
/// beforeMapping -> fields -> patternFields -> afterMapping; a falsy
/// beforeMapping result skips the whole mapping body. Hook projection onto
/// EvalFn.call(scope, value): scope = source map, value = target map.

///|
pub(all) struct RecordMapping {
  name : String
  from_class : String?
  to_class : String?
  ignore_unknown_fields : Bool
  base_mapping : String?
  before_mapping : EvalFn?
  after_mapping : EvalFn?
  fields : Array[FieldMapping]
  pattern_fields : Array[PatternField]
}

///|
/// RecordMapping::new — name only; upstream defaults (booleans false, sets
/// empty, hooks None).
pub fn RecordMapping::new(name : String) -> RecordMapping {
  {
    name,
    from_class: None,
    to_class: None,
    ignore_unknown_fields: false,
    base_mapping: None,
    before_mapping: None,
    after_mapping: None,
    fields: [],
    pattern_fields: [],
  }
}

///|
/// mapObject application (ModelBasedRecordMapping.mapObject + RecordMappingTool
/// executeForObject/executeForEachField0 order): beforeMapping hook ->
/// declared fields in declaration order (from-values accumulated into the
/// processed set, first dotted segment included) -> patternField expansion
/// applied immediately after -> afterMapping hook.
pub fn RecordMapping::map_object(
  self : RecordMapping,
  source : Map[String, @m.Value],
  target : Map[String, @m.Value],
  ctx : Map[String, @m.Value],
) -> Unit raise MappingError {
  match self.before_mapping {
    Some(hook) =>
      if !(hook.call)(source, @m.VMap(target)).is_truthy() {
        return
      }
    None => ()
  }
  let processed : Array[String] = []
  for field in self.fields {
    field.apply_field(source, target, ctx)
    match field.from {
      Some(from) => {
        array_add_unique(processed, from)
        let pos = find_char(from, '.')
        if pos > 0 {
          array_add_unique(processed, substring_before(from, pos))
        }
      }
      None => ()
    }
  }
  let generated = process_pattern_fields(self.pattern_fields, source, processed)
  apply_fields(generated, source, target, ctx)
  match self.after_mapping {
    Some(hook) => {
      let _ = (hook.call)(source, @m.VMap(target))
    }
    None => ()
  }
}

///|
/// Unknown-field contract (mapping-level ignoreUnknownFields :73 — the
/// record-mapping-level data-exchange face; the json/xml package surfaces own
/// their codec-level unknown handling, record codec rows documented in the
/// nop-serialization/record README). Returns the source keys not consumed by
/// any declared field from/pattern. ignoreUnknownFields=true: unknown keys are
/// dropped silently (round-trip keeps only mapped fields). false: raises
/// EUnknownFields.
pub fn RecordMapping::check_unknown_fields(
  self : RecordMapping,
  source : Map[String, @m.Value],
) -> Array[String] raise MappingError {
  let consumed : Array[String] = []
  for field in self.fields {
    match field.from {
      Some(from) => {
        array_add_unique(consumed, from)
        let pos = find_char(from, '.')
        if pos > 0 {
          array_add_unique(consumed, substring_before(from, pos))
        }
      }
      None => ()
    }
    // flattenFrom consumes the whole `{prefix}-{index}-{prop}` key family
    if field.flatten_from {
      let prefix = field.from_or_name() + "-"
      for k, _ in source {
        if starts_with(k, prefix) {
          array_add_unique(consumed, k)
        }
      }
    }
  }
  for pf in self.pattern_fields {
    match pf.from_pattern {
      Some(pattern) =>
        for k, _ in source {
          if !array_contains(consumed, k) && glob_match(pattern, k) {
            array_add_unique(consumed, k)
          }
        }
      None => ()
    }
  }
  let unknown : Array[String] = []
  for k, _ in source {
    if !array_contains(consumed, k) {
      unknown.push(k)
    }
  }
  if !self.ignore_unknown_fields && !unknown.is_empty() {
    raise MappingError::EUnknownFields(unknown)
  }
  unknown
}

///|
/// Reverse mapping name (WI6 Closed Adjudication (c) residue 5) —
/// MarkdownDslResourceLoader.java:22-64 reverse face:
/// StringHelper.reverseMappingName swaps the segments around the FIRST "_to_"
/// occurrence, preserving the package prefix up to the last '.' BEFORE that
/// occurrence ("pkg.a_to_b" -> "pkg.b_to_a"; no "_to_" -> unchanged;
/// no package -> "b_to_a"). The reverse direction applies the SAME mapping
/// registry face under the reversed name (serialize = MappingBasedMarkdown
/// Generator over the reverse mapping) — not an independent config surface.
pub fn reverse_mapping_name(mapping_name : String) -> String {
  if mapping_name == "" {
    return mapping_name
  }
  let to_index = find_substring(mapping_name, "_to_")
  if to_index < 0 {
    return mapping_name
  }
  let last_dot = last_index_before(mapping_name, '.', to_index)
  let pkg_prefix = if last_dot >= 0 {
    substring_range(mapping_name, 0, last_dot + 1)
  } else {
    ""
  }
  let from_part = substring_range(mapping_name, last_dot + 1, to_index)
  let to_part = substring_from(mapping_name, to_index + 4)
  pkg_prefix + to_part + "_to_" + from_part
}

///|
fn find_substring(s : String, needle : String) -> Int32 {
  let n = s.length()
  let m = needle.length()
  if m == 0 || m > n {
    return -1
  }
  let mut i = 0
  while i + m <= n {
    let mut ok = true
    let mut k = 0
    while k < m {
      if s[i + k].to_int() != needle[k].to_int() {
        ok = false
        break
      }
      k = k + 1
    }
    if ok {
      return i
    }
    i = i + 1
  }
  -1
}

///|
fn find_char(s : String, c : Int32) -> Int32 {
  let mut i = 0
  while i < s.length() {
    if s[i].to_int() == c {
      return i
    }
    i = i + 1
  }
  -1
}

///|
fn last_index_before(s : String, c : Int32, before : Int32) -> Int32 {
  let mut i = before - 1
  while i >= 0 {
    if s[i].to_int() == c {
      return i
    }
    i = i - 1
  }
  -1
}

///|
fn substring_range(s : String, start : Int32, end : Int32) -> String {
  let buf = StringBuilder()
  let mut i = start
  while i < end && i < s.length() {
    buf.write_char(Int32::unsafe_to_char(s[i].to_int()))
    i = i + 1
  }
  buf.to_string()
}

///|
fn substring_from(s : String, start : Int32) -> String {
  substring_range(s, start, s.length())
}

///|
fn substring_before(s : String, pos : Int32) -> String {
  substring_range(s, 0, pos)
}

///|
fn array_contains(items : Array[String], key : String) -> Bool {
  for item in items {
    if item == key {
      return true
    }
  }
  false
}

///|
fn array_add_unique(items : Array[String], key : String) -> Unit {
  if !array_contains(items, key) {
    items.push(key)
  }
}
