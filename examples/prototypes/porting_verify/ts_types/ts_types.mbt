/// porting_verify/ts_types — 07-porting-difficulties/nop-chaos-flux/03-ts-types.md §5
/// [V] 验证包：TS 类型系统 → MoonBit 七类映射（最小实现）。

///|
/// (a1) 字符串字面量 union → enum（`schema.ts` 第 40 行）
#derive(Eq, Debug)
pub(all) enum ValidationTrigger {
  Change
  Blur
  Submit
}

///|
/// 反序列化边界收窄
pub fn ValidationTrigger::parse(s : String) -> ValidationTrigger? {
  match s {
    "change" => Some(Change)
    "blur" => Some(Blur)
    "submit" => Some(Submit)
    _ => None
  }
}

///|
#derive(Eq, Debug)
pub(all) enum ValueShape {
  SText
  SNumber
}

///|
/// (a2) 判别 union → enum（`schema.ts` 第 338 行，kind 折叠为构造器标签）
#derive(Eq, Debug)
pub(all) enum Slot {
  Prop(String, ValueShape?)
  Region(String, Bool)
  Event(String, ValueShape?)
}

///|
/// (a3) 开放 union → enum + Other(String)（`schema.ts` 第 171 行）
#derive(Eq, Debug)
pub(all) enum SlotRuleKind {
  PropKind
  RegionKind
  ActionKind
  Other(String)
}

///|
/// 开放 union 反序列化：已知 kind 收窄为变体，未知字符串进 Other
pub fn SlotRuleKind::parse(s : String) -> SlotRuleKind {
  match s {
    "prop" => PropKind
    "region" => RegionKind
    "action" => ActionKind
    other => Other(other)
  }
}

///|
/// (b) `?:` → T? 字段（`schema.ts` 第 80 行/90/194）
#derive(Eq, Debug)
pub(all) struct SlotRuleLike {
  key : String?
  shape : ValueShape?
  boolean_like : Bool?
  triggers : Array[ValidationTrigger]?
}

///|
/// (c1) Omit<T,'kind'> & { kind: K } → 手写 struct（`schema.ts` 第 281 行）
#derive(Eq, Debug)
pub(all) struct SchemaDefRule {
  key : String?
  shape : ValueShape?
  boolean_like : Bool?
  kind : SlotRuleKind
}

///|
/// (c2) Partial patch 合并：Some 字段覆盖，None 字段保留 base
pub fn patch(base : SlotRuleLike, p : SlotRuleLike) -> SlotRuleLike {
  {
    key: match p.key {
      Some(_) => p.key
      None => base.key
    },
    shape: match p.shape {
      Some(_) => p.shape
      None => base.shape
    },
    boolean_like: match p.boolean_like {
      Some(_) => p.boolean_like
      None => base.boolean_like
    },
    triggers: match p.triggers {
      Some(_) => p.triggers
      None => base.triggers
    },
  }
}

///|
/// (d) <S extends BaseSchema> → trait 约束（`renderer-definition-types.ts` 第 132 行）
pub(open) trait SchemaLike {
  fn type_name(Self) -> String
  fn slot_keys(Self) -> Array[String]
}

///|
/// 键表完整性函数：泛型约束替代 `extends`（条件类型裁剪后的投影）
pub fn[T : SchemaLike] compile_slot_keys(schema : T) -> Array[String] {
  schema.slot_keys()
}

///|
/// 示例 schema：显式 impl SchemaLike（structural→trait 需显式声明）
pub(all) struct FormSchema {
  name : String
  keys : Array[String]
}

///|
impl SchemaLike for FormSchema with fn type_name(self) {
  self.name
}

///|
impl SchemaLike for FormSchema with fn slot_keys(self) {
  self.keys
}

///|
/// (N1) unknown/any → Value 叶子（对齐 WI8）+ per-site 例外逃逸口
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VBool(Bool)
  VInt(Int64)
  VStr(String)
  VList(Array[Value])
  VMap(Map[String, Value])
}

///|
pub fn Value::as_str(self : Value) -> String? {
  match self {
    VStr(s) => Some(s)
    _ => None
  }
}

///|
pub fn Value::as_int(self : Value) -> Int64? {
  match self {
    VInt(i) => Some(i)
    _ => None
  }
}

///|
test "① literal union enum（含 parse + 缺省）" {
  assert_eq(ValidationTrigger::parse("blur"), Some(Blur))
  assert_true(ValidationTrigger::parse("nope") is None)
  // unwrap_or 缺省：未识别触发器回退 Change
  let t = match ValidationTrigger::parse("nope") {
    Some(t) => t
    None => Change
  }
  assert_eq(t, Change)
}

///|
test "② discriminated union enum（穷尽 match 替代判别收窄）" {
  let slots = [
    Prop("name", Some(SText)),
    Region("grid", true),
    Event("click", None),
  ]
  let mut prop_count = 0
  let mut region_count = 0
  let mut event_count = 0
  for slot in slots {
    match slot {
      Prop(_, _) => prop_count += 1
      Region(_, _) => region_count += 1
      Event(_, _) => event_count += 1
    }
  }
  assert_eq([prop_count, region_count, event_count], [1, 1, 1])
}

///|
test "③ 开放 union Other(String) 往返" {
  assert_eq(SlotRuleKind::parse("prop"), PropKind)
  assert_eq(SlotRuleKind::parse("action"), ActionKind)
  assert_eq(SlotRuleKind::parse("custom-thing"), Other("custom-thing"))
}

///|
test "④ optional→Option（None 缺省 vs Some 显式值）" {
  let implicit : SlotRuleLike = {
    key: None,
    shape: None,
    boolean_like: None,
    triggers: None,
  }
  let explicit : SlotRuleLike = {
    key: Some("k1"),
    shape: Some(SNumber),
    boolean_like: Some(false),
    triggers: Some([Change]),
  }
  assert_true(implicit.key is None)
  assert_eq(explicit.key, Some("k1"))
  assert_eq(explicit.boolean_like, Some(false))
}

///|
test "⑤ 工具类型对应：Omit 手写 struct + Partial patch 合并 + 显式 impl" {
  let base : SlotRuleLike = {
    key: Some("k"),
    shape: Some(SText),
    boolean_like: None,
    triggers: Some([Submit]),
  }
  let p : SlotRuleLike = {
    key: None,
    shape: Some(SNumber),
    boolean_like: None,
    triggers: None,
  }
  let merged = patch(base, p)
  assert_eq(merged.key, Some("k")) // patch None → base 保留
  assert_eq(merged.shape, Some(SNumber)) // patch Some → 覆盖
  assert_eq(merged.triggers, Some([Submit]))
  let rule : SchemaDefRule = {
    key: Some("k"),
    shape: Some(SNumber),
    boolean_like: None,
    kind: PropKind,
  }
  assert_eq(rule.kind, PropKind)
}

///|
test "⑥ 泛型 trait 约束 + 键表完整性函数" {
  let schema = FormSchema::{ name: "form", keys: ["a", "b"], }
  assert_eq(compile_slot_keys(schema), ["a", "b"])
  assert_eq(SchemaLike::type_name(schema), "form")
}

///|
test "⑦ Value 叶子 + per-site 例外（as_* 正反例）" {
  assert_eq(VStr("x").as_str(), Some("x"))
  assert_true(VInt(3L).as_str() is None)
  assert_eq(VInt(3L).as_int(), Some(3L))
  assert_true(VBool(true).as_int() is None)
}
