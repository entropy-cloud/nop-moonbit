///|
/// In-memory map-backed input port (test projection of the input port face).
struct MapRecordInput {
  data : Map[String, Value]
}

///|
impl ModelBasedRecordInput for MapRecordInput with fn read_field(input, field) {
  let key = match field.prop_name {
    Some(p) => p
    None => field.name
  }
  match input.data.get(key) {
    Some(v) => v
    None => {
      if field.mandatory {
        raise RecordError::EFieldMandatory(field.name)
      }
      match field.default_value {
        Some(d) => d
        None => VNull
      }
    }
  }
}

///|
/// In-memory map-backed output port (test projection of the output port face).
struct MapRecordOutput {
  data : Map[String, Value]
}

///|
fn MapRecordOutput::new() -> MapRecordOutput {
  { data: Map([]), }
}

///|
impl ModelBasedRecordOutput for MapRecordOutput with fn write_field(
  output,
  field,
  value,
) {
  let key = match field.prop_name {
    Some(p) => p
    None => field.name
  }
  output.data.set(key, value)
}

///|
/// Raising-block capture (moonc removed `try?`): run a raising closure and
/// yield the error if any.
fn attempt(f : () -> Unit raise RecordError) -> RecordError? {
  try {
    f()
    None
  } catch {
    e => Some(e)
  }
}
/// INV-M1~M6 测试（黑盒）：Value 面（empty/truthy/label）+ 概念面模型构造
/// （simple/field/object/type-meta switch 含 * 缺省）+ 序列化端口形状
/// （MapRecordInput/MapRecordOutput 读写字段、mandatory/default 语义）+
/// peek-match AST 求值（and/or/not 短路、first-match 分发、wildcard 缺省）+
/// RecordError 变体面。

///|
test "M1 value face: is_empty / is_truthy / scalar_label" {
  assert_eq(VNull.is_empty(), true)
  assert_eq(VString("").is_empty(), true)
  assert_eq(VList([]).is_empty(), true)
  assert_eq(VMap(Map([])).is_empty(), true)
  assert_eq(VString("x").is_empty(), false)
  assert_eq(VInt(0).is_empty(), false)
  assert_eq(VNull.is_truthy(), false)
  assert_eq(VBool(false).is_truthy(), false)
  assert_eq(VBool(true).is_truthy(), true)
  assert_eq(VInt(7).is_truthy(), true)
  assert_eq(VString("abc").scalar_label(), "abc")
  assert_eq(VInt(42).scalar_label(), "42")
}

///|
test "M2 model construction: simple field / field meta / object meta" {
  let simple = RecordSimpleFieldMeta::new("amount")
  let f1 = RecordFieldMeta::new({ ..simple, mandatory: true, })
  let f2 = RecordFieldMeta::new({
    ..RecordSimpleFieldMeta::new("flag"),
    std_data_type: Some(DTBoolean),
  })
  let obj : RecordObjectMeta = { name: "TradeRecord", fields: [f1, f2], }
  assert_eq(obj.name, "TradeRecord")
  assert_eq(obj.fields.length(), 2)
  assert_eq(obj.fields[0].simple.name, "amount")
  assert_eq(obj.fields[0].simple.mandatory, true)
  assert_eq(obj.fields[1].simple.std_data_type, Some(DTBoolean))
  // hook slots start empty (injected per-instance per adjudication (c))
  assert_eq(obj.fields[0].after_read is None, true)
  assert_eq(obj.fields[0].switch_on_rule is None, true)
}

///|
test "M3 type meta switch: explicit key + * wildcard default" {
  let tm : RecordTypeMeta = {
    switch_field: Some("kind"),
    type_map: Map([("A", "TypeA"), ("B", "TypeB"), ("*", "DefaultType")]),
  }
  assert_eq(tm.resolve(Some("A")), Some("TypeA"))
  assert_eq(tm.resolve(Some("Z")), Some("DefaultType"))
  assert_eq(tm.resolve(None), Some("DefaultType"))
}

///|
test "M4 port shapes: MapRecordInput read + mandatory/default, MapRecordOutput write" {
  let input : MapRecordInput = { data: Map([("amount", VInt(10L))]), }
  let plain = RecordSimpleFieldMeta::new("amount")
  let missing = RecordSimpleFieldMeta::new("gone")
  let with_default = {
    ..RecordSimpleFieldMeta::new("gone"),
    default_value: Some(VString("d")),
  }
  let mandatory = { ..RecordSimpleFieldMeta::new("gone"), mandatory: true, }
  let prop = {
    ..RecordSimpleFieldMeta::new("gone"),
    prop_name: Some("amount"),
  }
  assert_eq(ModelBasedRecordInput::read_field(input, plain), VInt(10L))
  assert_eq(ModelBasedRecordInput::read_field(input, missing), VNull)
  assert_eq(
    ModelBasedRecordInput::read_field(input, with_default),
    VString("d"),
  )
  assert_eq(ModelBasedRecordInput::read_field(input, prop), VInt(10L))
  match
    attempt(fn() raise RecordError {
      ignore(ModelBasedRecordInput::read_field(input, mandatory))
    }) {
    Some(RecordError::EFieldMandatory(name)) => assert_eq(name, "gone")
    _ => assert_false(true)
  }
  let output = MapRecordOutput::new()
  ModelBasedRecordOutput::write_field(output, plain, VInt(10L))
  ModelBasedRecordOutput::write_field(output, prop, VBool(true))
  // prop_name routes the write to "amount" (upstream propOrFieldName)
  assert_eq(output.data.get("gone"), None)
  assert_eq(output.data.get("amount"), Some(VBool(true)))
}

///|
test "M5 peek-match AST eval: and/or/not short-circuit + wildcard" {
  let fixed : Map[String, Bool] = Map([("AB", true), ("ZZ", false)])
  let check = fn(cond : PeekCondition) {
    match condition_key(cond) {
      Some(k) =>
        match fixed.get(k) {
          Some(b) => b
          None => false
        }
      None => false
    }
  }
  let hit = PCond({ offset: 0, length: 2, value: PVStr("AB"), })
  let miss = PCond({ offset: 0, length: 2, value: PVStr("ZZ"), })
  assert_eq(POr(miss, hit).eval(check), true)
  assert_eq(POr(miss, miss).eval(check), false)
  assert_eq(PAnd(hit, hit).eval(check), true)
  assert_eq(PAnd(hit, miss).eval(check), false)
  assert_eq(PNot(miss).eval(check), true)
  assert_eq(PAnd(PNot(miss), hit).eval(check), true)
  assert_eq(PWildcard.eval(check), true)
  // short-circuit: the right side of `or` is not consulted when left is true
  let calls = [0]
  let counting = fn(_cond : PeekCondition) {
    calls[0] = calls[0] + 1
    true
  }
  let _ = POr(hit, miss).eval(counting)
  assert_eq(calls[0], 1)
  let _ = PAnd(hit, miss).eval(counting)
  // and with true left evaluates the right side too (calls: 1 + 1 + 1)
  assert_eq(calls[0], 3)
}

///|
test "M6 match_rule: first-match dispatch + wildcard fallback" {
  let fixed : Map[String, Bool] = Map([("A", true), ("B", false)])
  let check = fn(cond : PeekCondition) {
    match condition_key(cond) {
      Some(k) =>
        match fixed.get(k) {
          Some(b) => b
          None => false
        }
      None => false
    }
  }
  let rule : PeekMatchRule = {
    rules: [
      {
        cond: Some(PCond({ offset: 0, length: 1, value: PVStr("X"), })),
        result_type: "Never",
      },
      {
        cond: Some(PCond({ offset: 0, length: 1, value: PVStr("A"), })),
        result_type: "TypeA",
      },
      {
        cond: Some(PCond({ offset: 0, length: 1, value: PVStr("B"), })),
        result_type: "TypeB",
      },
      { cond: None, result_type: "Default", },
    ],
  }
  assert_eq(rule.match_rule(check), Some("TypeA"))
  let miss_rule : PeekMatchRule = {
    rules: [
      {
        cond: Some(PCond({ offset: 0, length: 1, value: PVStr("Z"), })),
        result_type: "Z",
      },
      { cond: None, result_type: "Default", },
    ],
  }
  assert_eq(miss_rule.match_rule(check), Some("Default"))
  let none_rule : PeekMatchRule = {
    rules: [{ cond: Some(PWildcard), result_type: "W", }],
  }
  assert_eq(none_rule.match_rule(check), Some("W"))
  let no_match : PeekMatchRule = {
    rules: [
      {
        cond: Some(PCond({ offset: 0, length: 1, value: PVStr("Q"), })),
        result_type: "Q",
      },
    ],
  }
  assert_eq(no_match.match_rule(check), None)
}

///|
fn condition_key(cond : PeekCondition) -> String? {
  match cond.value {
    PVStr(s) => Some(s)
    PVBytes(_) => None
  }
}

///|
test "M7 RecordError variant face" {
  let e1 : RecordError = RecordError::EFieldMandatory("f")
  let e2 : RecordError = RecordError::EUnknownRecordType("k")
  let e3 : RecordError = RecordError::EFieldValueType("n", "x")
  let e4 : RecordError = RecordError::EReadFailed("io")
  let e5 : RecordError = RecordError::EWriteFailed("io")
  match e1 {
    EFieldMandatory(name) => assert_eq(name, "f")
    _ => assert_false(true)
  }
  match e2 {
    EUnknownRecordType(k) => assert_eq(k, "k")
    _ => assert_false(true)
  }
  match e3 {
    EFieldValueType(n, _) => assert_eq(n, "n")
    _ => assert_false(true)
  }
  match (e4, e5) {
    (EReadFailed(_), EWriteFailed(_)) => assert_true(true)
    _ => assert_false(true)
  }
}
