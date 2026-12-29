/// WI1 (nop-api-compat) schema build projection face: BizModel-ish fixture →
/// visible SchemaModel, per upstream ObjMetaToGraphQLDefinition.toObjectDefinition
/// semantics (pin 5b0e96ca2489, L60-79 + toFieldDefinition):
/// - published=false 属性跳过（L61-64）
/// - 复合点分名 `a.b.c` 跳过（L66-68）
/// - mandatory → NonNull 包装、list schema → List 包装（toGraphQLType）
/// - 查不到类型面的字段跳过（L70-73 ignore-field-without-type）
/// - 操作投影为 `{bizObj}__{action}` 根字段（service-runtime WI2 operationName 体系）
///
/// 拒绝分支（lesson-15 逐分支）：
/// - 非 extend 重复对象定义 → DuplicateObjDef（GraphQLDocumentHelper L39 同路径）
/// - union 子类型非对象类型 → SubTypeOfUnionMustBeObjType（L254）
/// - union 子类型全为对象类型 → **排除声明**：union 定义本身在 W9 文法白名单外
///   （09 文档 §4.2），schema 面不产出 union 定义，仅登记校验分支（Deferred：执行期随 api WI2）。

///|
/// BizModel 属性的标量/引用目标面（guessType 投影：String 缺省面在 fixture 侧显式化）
#derive(Eq, Debug)
pub(all) enum BizTypeSpec {
  BString
  BInt
  BFloat
  BBool
  /// 具名对象/enum 引用
  BObj(String)
  /// union 形：子类型必须全为对象类型引用（L254 校验分支）
  BUnion(String, Array[BizTypeSpec])
  /// 无类型面 → 字段跳过（ignore-field-without-type 分支）
  BUntyped
}

///|
#derive(Eq, Debug)
pub(all) struct BizArg {
  name : String
  mandatory : Bool
  list : Bool
  item : BizTypeSpec
  default : @gsdl.GValue?
}

///|
/// BizModel 属性/操作返回面：published/mandatory/list + 目标类型
#derive(Eq, Debug)
pub(all) struct BizProp {
  name : String
  published : Bool
  mandatory : Bool
  list : Bool
  item : BizTypeSpec
  args : Array[BizArg]
}

///|
/// BizModel fixture：对象属性面 + 操作面（操作投影为 `{obj}__{action}` 根字段）
#derive(Eq, Debug)
pub(all) struct BizModel {
  obj_name : String
  props : Array[BizProp]
  /// action 名 + 返回面（操作参数面随 api WI2 执行接线，schema 面登记 args）
  actions : Array[(String, BizProp)]
}

///|
/// BizTypeSpec → @gsdl.GType 包装投影（mandatory→NonNull、list→List，可嵌套组合）。
fn wrap_type(spec : BizTypeSpec, mandatory : Bool, list : Bool) -> @gsdl.GType? {
  let base : @gsdl.GType = match spec {
    BString => @gsdl.TNamed("String")
    BInt => @gsdl.TNamed("Int")
    BFloat => @gsdl.TNamed("Float")
    BBool => @gsdl.TNamed("Boolean")
    BObj(name) => @gsdl.TNamed(name)
    BUnion(_, _) | BUntyped => return None
  }
  let wrapped = if list { @gsdl.TList(base) } else { base }
  Some(if mandatory { @gsdl.TNonNull(wrapped) } else { wrapped })
}

///|
fn prop_to_field(prop : BizProp) -> FieldModel? {
  // 未 published → 跳过（L61-64）
  if !prop.published {
    return None
  }
  // 复合点分名 → 跳过（L66-68）
  if prop.name.contains(".") {
    return None
  }
  // 无类型面 → 跳过（L70-73 ignore-field-without-type）
  let field_type = match wrap_type(prop.item, prop.mandatory, prop.list) {
    Some(t) => t
    None => return None
  }
  let args : Array[ArgModel] = []
  for a in prop.args {
    let arg_type = match wrap_type(a.item, a.mandatory, a.list) {
      Some(t) => t
      None => return None
    }
    args.push({ name: a.name, arg_type, default: a.default, description: "", })
  }
  Some({ name: prop.name, args, field_type, description: "", })
}

///|
/// schema 构建投影入口：BizModel fixture 集 → 可见 SchemaModel（Query 根 =
/// 全部 `{obj}__{action}` 操作字段；mutation 根 = 无——本 WI fixture 面无 mutation
/// 装载，上游 ReflectionBizModelBuilder 按 Mutation 定义装载，宿主接线随 api WI2）。
pub fn build_schema(
  models : Array[BizModel],
) -> Result[SchemaModel, SchemaRejection] {
  let objects : Array[ObjModel] = []
  let query_fields : Array[FieldModel] = []
  for model in models {
    // 非 extend 重复对象定义 → 拒绝（DocumentHelper L39 同路径，branch-declared）
    let mut dup = false
    for o in objects {
      if o.name == model.obj_name {
        dup = true
      }
    }
    if dup {
      return Err(DuplicateObjDef(model.obj_name))
    }
    let fields : Array[FieldModel] = []
    for prop in model.props {
      // union 校验分支（L254）：子类型非对象引用 → 拒绝；全为对象引用 →
      // 排除声明（union 定义不产出，白名单外），仅登记校验已执行。
      match prop.item {
        BUnion(_, subs) =>
          for s in subs {
            match s {
              BObj(_) => ()
              _ => return Err(SubTypeOfUnionMustBeObjType)
            }
          }
        _ => ()
      }
      match prop_to_field(prop) {
        Some(f) => fields.push(f)
        None => ()
      }
    }
    objects.push({ name: model.obj_name, fields, })
    for action in model.actions {
      let action_name = action.0
      let ret = action.1
      let op_field = {
        name: "\{model.obj_name}__\{action_name}",
        published: ret.published,
        mandatory: ret.mandatory,
        list: ret.list,
        item: ret.item,
        args: ret.args,
      }
      match prop_to_field(op_field) {
        Some(f) => query_fields.push(f)
        None => ()
      }
    }
  }
  Ok({
    objects,
    enums: [],
    query: { name: "Query", fields: query_fields, },
    mutation: None,
    subscription: None,
  })
}

///|
/// enum 类型登记面（fixture 侧显式声明；文法面 `enum` 已 DELIVERED）
pub fn with_enum(schema : SchemaModel, enum_def : EnumModel) -> SchemaModel {
  {
    objects: schema.objects,
    enums: schema.enums + [enum_def],
    query: schema.query,
    mutation: schema.mutation,
    subscription: schema.subscription,
  }
}
