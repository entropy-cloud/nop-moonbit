/// FlattenListProcessor projection (WI6 Closed Adjudication (c) residue 3) —
/// upstream nop-kernel/nop-record-mapping impl/FlattenListProcessor.java:
/// flatten fields carry the `{from}-{index}-{fieldName}` wire shape.
///   parseFromFlattenObj: source keys shaped `{prefix}-{index}-{sub}` are
///   gathered into an ordered list of maps (index ascending, TreeMap order;
///   invalid shape / non-int index -> ERR_RECORD_INVALID_FLATTEN_LIST_FIELD_NAME;
///   empty maps are dropped).
///   generateFlattenObj: a list of maps is written back as `{prefix}-{index}-
///   {prop}` keys (index 1-based; dotted props descend nested maps via
///   BeanTool.setComplexProperty when prop paths are enabled).
/// Field face: flattenFrom(:80) / flattenTo(:87) are booleans on
/// _RecordFieldMappingConfig; prefix = from-or-name; flattenFrom replaces the
/// from-lookup in getFromValue (RecordMappingTool.java:170-172), flattenTo
/// replaces the direct target set (:361-363).

///|
/// FlattenListProcessor.parseFromFlattenObj projection over a map-backed
/// source: top-level keys starting `{prefix}-{index}-` are parsed; sub-field
/// paths (dots) descend nested maps. Malformed keys raise EFlattenBadFieldName.
pub fn flatten_list_parse(
  prefix : String,
  obj : Map[String, @m.Value],
) -> Array[Map[String, @m.Value]] raise MappingError {
  let full_prefix = prefix + "-"
  // TreeMap<Integer, Map> -> ordered insertion by index
  let indexes : Array[Int32] = []
  let buckets : Array[Map[String, @m.Value]] = []
  for key, value in obj {
    if !starts_with(key, full_prefix) {
      continue
    }
    let base = full_prefix.length()
    let pos = find_char_from(key, '-', base)
    if pos < 0 || pos == key.length() - 1 {
      raise MappingError::EFlattenBadFieldName(key)
    }
    let index_text = substring_range(key, base, pos)
    let index = match parse_int(index_text) {
      Some(n) => n
      None => raise MappingError::EFlattenBadFieldName(key)
    }
    let sub_field = substring_from(key, pos + 1)
    let mut bucket : Map[String, @m.Value]? = None
    let mut slot = 0
    while slot < indexes.length() {
      if indexes[slot] == index {
        bucket = Some(buckets[slot])
        break
      }
      slot = slot + 1
    }
    match bucket {
      Some(map) => set_complex_prop(map, sub_field, value)
      None => {
        let map : Map[String, @m.Value] = Map([])
        set_complex_prop(map, sub_field, value)
        ordered_insert(indexes, buckets, index, map)
      }
    }
  }
  let out : Array[Map[String, @m.Value]] = []
  for i in 0..<buckets.length() {
    if buckets[i].length() > 0 {
      out.push(buckets[i])
    }
  }
  out
}

///|
/// FlattenListProcessor.generateFlattenObj projection: write each item's map
/// entries as `{prefix}-{index}-{prop}` keys into the target map (index
/// 1-based; dotted props descend nested maps). Empty prefix segment list
/// entries produce no keys (upstream: null itemValues skipped).
pub fn flatten_list_generate(
  prefix : String,
  items : Array[Map[String, @m.Value]],
  target : Map[String, @m.Value],
) -> Unit {
  let mut index = 1
  for item in items {
    for k, v in item {
      let key = prefix + "-" + index.to_string() + "-" + k
      set_complex_prop(target, key, v)
    }
    index = index + 1
  }
}

///|
/// BeanTool.setComplexProperty projection: dotted path descends/creates nested
/// @m.VMap levels; last segment receives the value.
fn set_complex_prop(
  target : Map[String, @m.Value],
  path : String,
  value : @m.Value,
) -> Unit {
  let segs = split_on_dot(path)
  let mut cur = target
  let mut i = 0
  let last = segs.length() - 1
  while i < last {
    match cur.get(segs[i]) {
      Some(@m.VMap(next)) => cur = next
      _ => {
        let next : Map[String, @m.Value] = Map([])
        cur.set(segs[i], @m.VMap(next))
        cur = next
      }
    }
    i = i + 1
  }
  cur.set(segs[last], value)
}

///|
fn starts_with(s : String, prefix : String) -> Bool {
  if prefix.length() > s.length() {
    return false
  }
  let mut i = 0
  while i < prefix.length() {
    if s[i].to_int() != prefix[i].to_int() {
      return false
    }
    i = i + 1
  }
  true
}

///|
fn find_char_from(s : String, c : Int32, start : Int32) -> Int32 {
  let mut i = start
  while i < s.length() {
    if s[i].to_int() == c {
      return i
    }
    i = i + 1
  }
  -1
}

///|
fn parse_int(s : String) -> Int32? {
  if s == "" {
    return None
  }
  let mut acc = 0
  let mut i = 0
  while i < s.length() {
    let code = s[i].to_int()
    if code >= 48 && code <= 57 {
      acc = acc * 10 + (code - 48)
    } else {
      return None
    }
    i = i + 1
  }
  Some(acc)
}

///|
/// Sorted insertion (TreeMap order projection): keep indexes ascending and
/// buckets aligned.
fn ordered_insert(
  indexes : Array[Int32],
  buckets : Array[Map[String, @m.Value]],
  index : Int32,
  bucket : Map[String, @m.Value],
) -> Unit {
  let mut pos = 0
  while pos < indexes.length() && indexes[pos] < index {
    pos = pos + 1
  }
  indexes.insert(pos, index)
  buckets.insert(pos, bucket)
}
