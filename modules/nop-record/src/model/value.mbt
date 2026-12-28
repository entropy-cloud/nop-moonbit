/// Record value face — the dynamic value domain carried by record fields and
/// mapping results (upstream record values are java.lang.Object over
/// Map/List/scalars; here a closed JSON-shaped enum).

///|
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VBool(Bool)
  VInt(Int64)
  VFloat(Double)
  VString(String)
  VList(Array[Value])
  VMap(Map[String, Value])
}

///|
/// Upstream StringHelper.isEmptyObject projection: null, "", empty list or
/// empty map count as empty (ModelBasedRecordMapping mapField0
/// ignoreWhenEmpty guard / mandatory guard semantics).
pub fn Value::is_empty(self : Value) -> Bool {
  match self {
    VNull => true
    VString("") => true
    VList(items) => items.is_empty()
    VMap(entries) => entries.length() == 0
    _ => false
  }
}

///|
/// xlang truthiness projection used by injected `when` evaluators: VNull and
/// VBool(false) are falsy, everything else truthy (documented projection —
/// upstream delegates truthiness to the injected IEvalFunction result).
pub fn Value::is_truthy(self : Value) -> Bool {
  match self {
    VNull => false
    VBool(false) => false
    _ => true
  }
}

///|
/// Scalar comparison used by value-equality checks in tests and by the
/// peek-match string face. Structural equality on the closed enum.
pub fn Value::scalar_label(self : Value) -> String {
  match self {
    VNull => "null"
    VBool(true) => "true"
    VBool(false) => "false"
    VInt(n) => n.to_string()
    VFloat(f) => f.to_string()
    VString(s) => s
    VList(_) => "list"
    VMap(_) => "map"
  }
}
