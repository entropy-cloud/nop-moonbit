// reflect_gen spec model (reflection-metadata-codegen.md §3.2).
// Pure data + pure functions; zero I/O lives here by contract (plan Phase 1).

///|
pub(all) struct Diag {
  mut path : String
  mut message : String
}

///|
pub fn Diag::to_string(self : Diag) -> String {
  "\{self.path}: \{self.message}"
}

///|
/// One reflect yaml document (baseline if `after` is empty, delta otherwise).
pub(all) struct Document {
  mut file : String
  mut after : String
  mut module_name : String
  /// WI41: true when this document was adapted from a docmeta delta artifact
  /// (`<module>.docmeta.delta.reflect.yaml`, comment-metadata §4.2). Such
  /// documents omit `after:` and claim the globally unique first delta slot.
  mut docmeta : Bool
  types : Map[String, TypeEntry]
  functions : Map[String, FnEntry]
}

///|
/// Presence flags record which key paths a delta explicitly set, so merge can
/// do key-path whole replacement (INV-R5) instead of field-wise inheritance.
pub(all) struct TypeEntry {
  mut reflect : String
  mut has_reflect : Bool
  mut depth : Int32
  mut has_depth : Bool
  props : Map[String, PropEntry]
  methods : Map[String, MethodEntry]
  mut annotations : Array[Annotation]
  mut has_annotations : Bool
  mut ctor : Constructor?
}

///|
pub(all) struct PropEntry {
  mut access : String
  mut doc : String
}

///|
pub(all) struct MethodEntry {
  mut access : String
  mut arity : Int32
  mut raises : Bool
}

///|
pub(all) struct Annotation {
  mut name : String
  mut args : Array[(String, String)]
}

///|
pub(all) struct Constructor {
  fields : Array[String]
  inject : Array[String]
}

///|
pub(all) struct FnEntry {
  mut as_ : String
  mut ns : String
  mut arity : Int32
  mut raises : Bool
}

///|
/// Fully merged spec: one baseline + its after-chain of deltas (INV-R5).
pub(all) struct Merged {
  mut module_name : String
  types : Map[String, TypeEntry]
  functions : Map[String, FnEntry]
}

///|
/// `.mbti` pub-surface summary (INV-R4 single validation channel).
pub(all) struct MbtiField {
  mut name : String
  mut is_mut : Bool
  mut ty : String
}

///|
pub(all) struct MbtiStruct {
  mut name : String
  mut visibility : String
  fields : Array[MbtiField]
}

///|
pub(all) struct MbtiFn {
  /// Owning type for `T::name` methods, empty for top-level functions.
  mut owner : String
  mut name : String
  params : Array[String]
  mut ret : String
  mut raises : Bool
}

///|
pub(all) struct Mbti {
  structs : Map[String, MbtiStruct]
  fns : Map[String, MbtiFn]
}

///|
/// Member access gate for props: none | read | write | read_write (§3.3).
pub(all) enum PropAccess {
  PANone
  PARead
  PAWrite
  PAReadWrite
}

///|
pub fn parse_prop_access(s : String) -> PropAccess? {
  match s {
    "none" => Some(PANone)
    "read" => Some(PARead)
    "write" => Some(PAWrite)
    "read_write" => Some(PAReadWrite)
    _ => None
  }
}

///|
pub fn prop_access_to_string(a : PropAccess) -> String {
  match a {
    PANone => "none"
    PARead => "read"
    PAWrite => "write"
    PAReadWrite => "read_write"
  }
}

///|
/// Member access gate for methods/functions: none | call (§3.3).
pub(all) enum CallAccess {
  CANone
  CACall
}

///|
pub fn parse_call_access(s : String) -> CallAccess? {
  match s {
    "none" => Some(CANone)
    "call" => Some(CACall)
    _ => None
  }
}

///|
pub fn call_access_to_string(a : CallAccess) -> String {
  match a {
    CANone => "none"
    CACall => "call"
  }
}

///|
pub fn parse_reflect_gate(s : String) -> String? {
  match s {
    "none" | "props" | "full" => Some(s)
    _ => None
  }
}

///|
/// Sorted keys of a map, for deterministic iteration everywhere.
pub fn[V] sorted_keys(m : Map[String, V]) -> Array[String] {
  let ks : Array[String] = []
  for k, _ in m {
    ks.push(k)
  }
  let out = sort_strings(ks)
  for i, k in out {
    ks[i] = k
  }
  ks
}

///|
/// Sorted distinct values.
pub fn sorted_unique(xs : Array[String]) -> Array[String] {
  let out : Array[String] = []
  for x in xs {
    if !out.contains(x) {
      out.push(x)
    }
  }
  let sorted = sort_strings(out)
  out.clear()
  for x in sorted {
    out.push(x)
  }
  out
}

///|
/// Internal fail-fast error carrying the offending entry path.
pub(all) suberror SpecError {
  Bad(Diag)
}

///|
pub fn SpecError::diag(self : SpecError) -> Diag {
  match self {
    Bad(d) => d
  }
}

///|
/// Run a raising pipeline and surface the first SpecError as a Result.
pub fn[T] try_spec(f : () -> T raise SpecError) -> Result[T, Diag] {
  Ok(f()) catch {
    Bad(d) => Err(d)
  }
}

///|
/// Join names with an arrow, for cycle diagnostics.
pub fn stack_join(stack : Array[String]) -> String {
  let buf = StringBuilder()
  for i, s in stack {
    if i > 0 {
      buf.write_string(" -> ")
    }
    buf.write_string(s)
  }
  buf.to_string()
}

///|
/// Join strings with a separator.
pub fn join(parts : Array[String], sep? : String) -> String {
  let sep = match sep {
    Some(s) => s
    None => ", "
  }
  let buf = StringBuilder()
  for i, p in parts {
    if i > 0 {
      buf.write_string(sep)
    }
    buf.write_string(p)
  }
  buf.to_string()
}

///|
/// Explicit lexicographic comparison (the default String compare in this
/// core build orders by length first, which is not what deterministic
/// emission needs).
pub fn str_cmp(a : String, b : String) -> Int32 {
  let mut i = 0
  let la = a.length()
  let lb = b.length()
  let n = if la < lb { la } else { lb }
  while i < n {
    match (a.get_char(i), b.get_char(i)) {
      (Some(x), Some(y)) => if x != y { return x.to_int() - y.to_int() }
      _ => ()
    }
    i = i + 1
  }
  la - lb
}

///|
/// Insertion sort by str_cmp (this toolchain's Array::sort/sort_by does not
/// order multi-char strings reliably on all backends).
pub fn sort_strings(ks : Array[String]) -> Array[String] {
  let out = ks.copy()
  for i in 1..<out.length() {
    let key = out[i]
    let mut j = i - 1
    while j >= 0 && str_cmp(out[j], key) > 0 {
      out[j + 1] = out[j]
      j = j - 1
    }
    out[j + 1] = key
  }
  out
}
