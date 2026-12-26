#derive(Debug, Eq)
pub(all) suberror EvalError {
  UndefinedMember(String)
}

#derive(Debug, Eq)
pub(all) enum Value {
  VInt(Int)
  VStr(String)
}

///|
pub type Binding = (String, (Value) -> Value raise EvalError)

///|
pub fn bindings() -> Array[Binding] {
  [
    (
      "inc",
      v =>
        match v {
          VInt(n) => VInt(n + 1)
          _ => raise EvalError::UndefinedMember("inc")
        },
    ),
    ("tag", _v => VStr("tagged")),
  ]
}

///|
pub fn call(table : Array[Binding], name : String, v : Value) -> Value raise EvalError {
  for entry in table {
    if entry.0 == name {
      return entry.1(v)
    }
  }
  raise EvalError::UndefinedMember(name)
}

///|
test "raise function values stored in an array and dispatched by name" {
  let table = bindings()
  assert_eq(call(table, "inc", VInt(1)), VInt(2))
  assert_eq(call(table, "tag", VInt(1)), VStr("tagged"))
}

///|
test "table-miss and member-rejection surface as typed errors" {
  let table = bindings()
  try call(table, "nope", VInt(1)) catch {
    e => assert_eq(e, EvalError::UndefinedMember("nope"))
  } noraise {
    _ => fail("expected EvalError for a table miss")
  }
  try call(table, "inc", VStr("x")) catch {
    e => assert_eq(e, EvalError::UndefinedMember("inc"))
  } noraise {
    _ => fail("expected EvalError for a rejected member")
  }
}
