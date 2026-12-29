/// WI1 (nop-api-compat) visibility trimming face — branch-declared semantics only
/// (lesson-15: each branch enumerated, no universal-quantifier claim):
/// 上游无独立 trim 面——BuiltinSchemaLoader L73-85 的 introspection 条件装载即上游
/// 可见性控制（gate 关 → introspection.graphql 不装载，`__Schema` 等类型不出现在
/// builtin schema）。MoonBit 侧裁剪按 09 文档排除清单投影，逐分支登记：
///
/// | 分支 | 语义 | 载点 |
/// | --- | --- | --- |
/// | ① 未 published 属性 | build 面跳过 | build.mbt prop_to_field |
/// | ② 复合点分名 | build 面跳过 | build.mbt prop_to_field |
/// | ③ 无类型面字段 | build 面跳过（ignore-field-without-type） | build.mbt |
/// | ④ introspection gate 关 | introspection 投影面整体拒绝（BuiltinSchemaLoader 条件装载投影） | introspect.mbt resolve_builtin |
/// | ⑤ 显式 excluded_types/excluded_fields 规则 | 本函数按名剔除（声明面，无发明执行强制） | trim.mbt |
///
/// 本函数只承载分支⑤：调用方显式给规则 → 按名剔除对象/enum 类型与
/// `Obj.field` 字段；规则外零行为（无静默裁剪、无递归联动——引用了被剔除类型的
/// 字段保持原样，由调用方规则完整性负责，declared semantics，不做发明校验）。

///|
#derive(Eq, Debug)
pub(all) struct VisibilityRules {
  /// 按名剔除的整类型（对象或 enum）
  excluded_types : Array[String]
  /// 按名剔除的字段，`Obj.field` 点分形
  excluded_fields : Array[String]
}

///|
fn field_excluded(
  obj_name : String,
  field_name : String,
  rules : VisibilityRules,
) -> Bool {
  let full = "\{obj_name}.\{field_name}"
  rules.excluded_fields.contains(full)
}

///|
/// 分支⑤：按显式规则剔除类型与字段（query/mutation 根同样受规则约束——根被剔除
/// 即从对象集移除，`__schema` 投影面由调用方不再引用，本面不做根指针改写）。
pub fn apply_visibility(
  schema : SchemaModel,
  rules : VisibilityRules,
) -> SchemaModel {
  let objects : Array[ObjModel] = []
  for o in schema.objects {
    if rules.excluded_types.contains(o.name) {
      continue
    }
    let fields : Array[FieldModel] = []
    for f in o.fields {
      if !field_excluded(o.name, f.name, rules) {
        fields.push(f)
      }
    }
    objects.push({ name: o.name, fields, })
  }
  let enums : Array[EnumModel] = []
  for e in schema.enums {
    if !rules.excluded_types.contains(e.name) {
      enums.push(e)
    }
  }
  let q = schema.query
  let query = if rules.excluded_types.contains(q.name) {
    q
  } else {
    let fields : Array[FieldModel] = []
    for f in q.fields {
      if !field_excluded(q.name, f.name, rules) {
        fields.push(f)
      }
    }
    { name: q.name, fields, }
  }
  {
    objects,
    enums,
    query,
    mutation: schema.mutation,
    subscription: schema.subscription,
  }
}
