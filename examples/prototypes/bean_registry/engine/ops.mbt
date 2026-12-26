// BeanOps open trait + Value model + registry (reflection-metadata-codegen.md §4).
// `pub(open)` is required: a plain `pub trait` is readonly-sealed, so the
// generated package could not implement it from another package (INV-R4).

///|
pub(all) suberror EvalError {
  UndefinedMember(String)
  UndefinedFn(String)
  UndefinedVariable(String)
  TypeMismatch(String)
}

///|
pub(open) trait BeanOps {
  fn get_prop(Self, String) -> Value raise EvalError
  fn set_prop(Self, String, Value) -> Unit raise EvalError
  fn call_method(Self, String, Array[Value]) -> Value raise EvalError
  fn type_name(Self) -> String
}

///|
/// WI41: read projection for `Map[String, String]` props surfaced by the
/// docmeta access expansion; the emitter wraps map-typed prop reads in
/// `@engine.map_projection(...)`. Keys project as VStr values.
priv struct MapProjection {
  m : Map[String, String]
}

///|
impl BeanOps for MapProjection with fn type_name(self) {
  ignore(self)
  "Map"
}

///|
impl BeanOps for MapProjection with fn get_prop(self, name) {
  match self.m.get(name) {
    Some(v) => VStr(v)
    None => raise EvalError::UndefinedMember(name)
  }
}

///|
impl BeanOps for MapProjection with fn set_prop(self, name, v) {
  match v {
    VStr(s) => self.m[name] = s
    _ => raise EvalError::TypeMismatch(name)
  }
}

///|
impl BeanOps for MapProjection with fn call_method(self, name, _args) {
  ignore(self)
  raise EvalError::UndefinedMember("\{name}")
}

///|
/// WI41: wrap a string map as a BeanOps projection value.
pub fn map_projection(m : Map[String, String]) -> &BeanOps {
  let boxed : MapProjection = { m, }
  boxed as &BeanOps
}

///|
pub(all) enum Value {
  VNull
  VBool(Bool)
  VInt(Int32)
  VInt64(Int64)
  VStr(String)
  VObj(&BeanOps)
  VFun((Array[Value]) -> Value raise EvalError)
}

///|
pub(all) enum PropAccess {
  PANone
  PRead
  PWrite
  PReadWrite
}

///|
pub fn PropAccess::readable(self : PropAccess) -> Bool {
  match self {
    PRead | PReadWrite => true
    _ => false
  }
}

///|
/// Annotation payload carried into the meta table (INV-5/6).
pub(all) struct MAnnotation {
  name : String
  args : Map[String, String]
}

///|
/// PropMeta row: the (b) meta-table artifact element.
pub(all) struct PropMeta {
  type_name : String
  name : String
  access : PropAccess
  doc : String
  annotations : Array[MAnnotation]
}

///|
/// Functions-layer / namespaces-layer registration entry (`as` name).
pub(all) struct FnEntry {
  name : String
  ns : String
  arity : Int32
  raises : Bool
  f : (Array[Value]) -> Value raise EvalError
}

///|
/// Member binding: key "Type.member", self passed explicitly as first arg.
pub(all) struct Binding {
  key : String
  arity : Int32
  f : (Array[Value]) -> Value raise EvalError
}

///|
/// Index metas by type_name for projection and lookup (A-6/A-7).
pub fn meta_index(metas : Array[PropMeta]) -> Map[String, Array[PropMeta]] {
  let out : Map[String, Array[PropMeta]] = Map([])
  for m in metas {
    match out.get(m.type_name) {
      Some(arr) => arr.push(m)
      None => out[m.type_name] = [m]
    }
  }
  out
}

///|
/// Look up an annotation by name on a type's prop metas (A-6).
pub fn annotation_args(
  metas : Array[PropMeta],
  type_name : String,
  prop : String,
  annotation : String,
) -> Map[String, String]? {
  for m in metas {
    if m.type_name == type_name && m.name == prop {
      for a in m.annotations {
        if a.name == annotation {
          return Some(a.args)
        }
      }
    }
  }
  None
}

///|
/// IoC registry assembly face (INV-1/2/3): insertion order = topo order.
pub struct BeanRegistry {
  beans : Map[String, Value]
  order : Array[String]
}

///|
pub fn BeanRegistry::new() -> BeanRegistry {
  { beans: Map([]), order: [], }
}

///|
pub fn BeanRegistry::register(
  self : BeanRegistry,
  name : String,
  v : Value,
) -> Unit {
  if !self.beans.contains(name) {
    self.order.push(name)
  }
  self.beans[name] = v
}

///|
pub fn BeanRegistry::get(self : BeanRegistry, name : String) -> Value? {
  self.beans.get(name)
}

///|
pub fn BeanRegistry::names(self : BeanRegistry) -> Array[String] {
  self.order.copy()
}

///|
/// INV-1: resolution by name must succeed for assembled beans.
pub fn BeanRegistry::resolve(
  self : BeanRegistry,
  name : String,
) -> Value raise EvalError {
  match self.beans.get(name) {
    Some(v) => v
    None => raise EvalError::UndefinedMember("bean:\{name}")
  }
}

///|
/// Serialize a Value to Json. VObj values are projected through their metas
/// (readable props only), recursing into nested objects (A-7).
pub fn value_to_json(
  v : Value,
  metas : Map[String, Array[PropMeta]],
) -> @json.Json {
  match v {
    VNull => @json.Json::null()
    VBool(b) => @json.Json::boolean(b)
    VInt(i) => @json.Json::number(i.to_double())
    VInt64(i) => @json.Json::number(i.to_double())
    VStr(s) => @json.Json::string(s)
    VObj(o) => project_json(o, metas)
    VFun(_) => @json.Json::null()
  }
}

///|
/// A-7 projection: readable props of the object's type, as a Json object.
pub fn project_json(
  obj : &BeanOps,
  metas : Map[String, Array[PropMeta]],
) -> @json.Json {
  let fields : Map[String, @json.Json] = Map([])
  match metas.get(obj.type_name()) {
    Some(rows) =>
      for m in rows {
        if m.access.readable() {
          let v = Some(obj.get_prop(m.name)) catch { _ => None }
          if v is Some(val) {
            fields[m.name] = value_to_json(val, metas)
          }
        }
      }
    None => ()
  }
  let sorted : Map[String, @json.Json] = Map([])
  for k in sorted_keys(fields) {
    sorted[k] = fields[k]
  }
  @json.Json::object(sorted)
}

///|
fn[V] sorted_keys(m : Map[String, V]) -> Array[String] {
  let ks : Array[String] = []
  for k, _ in m {
    ks.push(k)
  }
  let out : Array[String] = []
  for i in 0..<ks.length() {
    let key = ks[i]
    let mut j = out.length() - 1
    let mut stop = false
    while j >= 0 && !stop {
      if str_cmp(out[j], key) > 0 {
        j = j - 1
      } else {
        stop = true
      }
    }
    out.insert(j + 1, key)
  }
  out
}

///|
/// Explicit lexicographic comparison for deterministic ordering.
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
/// Sorted keys of a Json object (canonical golden rendering, A-7).
pub fn sorted_object_keys(obj : Map[String, @json.Json]) -> Array[String] {
  let ks : Array[String] = []
  for k, _ in obj {
    ks.push(k)
  }
  insertion_sorted(ks)
}

///|
/// Insertion sort by str_cmp (toolchain sort is not reliable for
/// multi-char strings on every backend).
pub fn insertion_sorted(ks : Array[String]) -> Array[String] {
  let out : Array[String] = []
  for k in ks {
    let mut j = out.length() - 1
    let mut stop = false
    while j >= 0 && !stop {
      if str_cmp(out[j], k) > 0 {
        j = j - 1
      } else {
        stop = true
      }
    }
    out.insert(j + 1, k)
  }
  out
}
