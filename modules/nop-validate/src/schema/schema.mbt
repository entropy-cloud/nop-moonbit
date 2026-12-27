/// INV-V3 条件数据化（数据化第二步）：声明式校验 schema——字段 → 规则列表的声明
/// 模型（FieldSchema/ObjectSchema，含嵌套对象 schema）+ schema 驱动校验执行器
/// （对 nop-core Value/结构体字段面：VMap 字段表逐字段取值执行规则，嵌套对象经
/// collector 嵌套路径前缀拼出 `customer.name` 式点分路径；先硬编码后数据化——
/// Evidence §4 设计要点）。

///|
/// 字段声明：字段名 → 规则列表（数据化规则载体；规则面复用 nop-validate/rules）
pub(all) struct FieldSchema {
  name : String
  rules : Array[@rules.Rule]
}

///|
/// 对象声明：字段列表 + 嵌套对象 schema（字段名 → 子 schema）。嵌套缺省为空表。
pub(all) struct ObjectSchema {
  fields : Array[FieldSchema]
  nested : Map[String, ObjectSchema]
}

///|
/// 字段声明构造
pub fn FieldSchema::of(
  name : String,
  rules : Array[@rules.Rule],
) -> FieldSchema {
  { name, rules, }
}

///|
/// 对象声明构造（无嵌套）
pub fn ObjectSchema::of(fields : Array[FieldSchema]) -> ObjectSchema {
  { fields, nested: Map([]), }
}

///|
/// 嵌套对象 schema 挂载（不可变：返回新 schema，原 schema 不变）
pub fn ObjectSchema::with_nested(
  self : ObjectSchema,
  name : String,
  child : ObjectSchema,
) -> ObjectSchema {
  let nested : Map[String, ObjectSchema] = Map([])
  for k, v in self.nested {
    nested[k] = v
  }
  nested[name] = child
  { fields: self.fields, nested, }
}

///|
/// 点分路径拼接（error 包 full_path 的执行器侧对偶；空前缀直接用字段名）
pub fn join_path(prefix : String, name : String) -> String {
  if prefix == "" {
    name
  } else {
    prefix + "." + name
  }
}

///|
/// schema 驱动执行器：对 VMap 字段表逐字段执行声明规则（context = 本对象字段表，
/// when 条件的兄弟字段面）；嵌套对象递归执行并推进路径前缀——嵌套缺失/非对象
/// 以空字段表承载（显式声明：嵌套 required 规则在嵌套路径上报缺失错误）。
/// fail_fast collector 下首错经 nop-validate/error 桥接 raise；collect-all 下
/// 全部错误收集后返回。
pub fn validate_object(
  schema : ObjectSchema,
  obj : Map[String, @value.Value],
  prefix~ : String,
  collector~ : @error.ValidationCollector,
) -> Unit raise @error.ValidateError {
  for field in schema.fields {
    let p = join_path(prefix, field.name)
    let v = obj.get(field.name)
    for rule in field.rules {
      @rules.check_rule(rule, v, context=obj, path=p, collector~)
    }
  }
  for name, child in schema.nested {
    let p = join_path(prefix, name)
    let child_obj : Map[String, @value.Value] = match obj.get(name) {
      Some(@value.VMap(m)) => m
      _ => Map([])
    }
    validate_object(child, child_obj, prefix=p, collector~)
  }
}

///|
/// 顶层入口：Value 根对象（VMap）→ 字段表执行；非 VMap 根以空字段表承载
/// （顶层 required 规则在顶层路径报缺失）。
pub fn validate_root(
  schema : ObjectSchema,
  root : @value.Value,
  collector~ : @error.ValidationCollector,
) -> Unit raise @error.ValidateError {
  let obj : Map[String, @value.Value] = match root {
    @value.VMap(m) => m
    _ => Map([])
  }
  validate_object(schema, obj, prefix="", collector~)
}
