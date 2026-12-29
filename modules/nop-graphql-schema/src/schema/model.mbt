/// WI1 (nop-api-compat) schema model face: the visible schema observable built from
/// a BizModel-ish fixture, mirroring the upstream ObjMetaToGraphQLDefinition
/// toObjectDefinition projection (pin 5b0e96ca2489,
/// schema/meta/ObjMetaToGraphQLDefinition.java L60-79) and the introspection type
/// faces (schema/introspection/__TypeKind.java: SCALAR OBJECT INTERFACE UNION ENUM
/// INPUT_OBJECT LIST NON_NULL — 8 literal names, registered verbatim).
///
/// Type wrappers (non-null `!`, list `[T]`, named refs) reuse the root package AST
/// `@gsdl.GType` — the W9 grammar face is not redone (plan DELIVERED vs DELTA ①).

///|
/// __TypeKind face — literal names per upstream __TypeKind.java.
#derive(Eq, Debug)
pub(all) enum TypeKind {
  KScalar
  KObject
  KInterface
  KUnion
  KEnum
  KInputObject
  KList
  KNonNull
}

///|
pub fn TypeKind::name(self : TypeKind) -> String {
  match self {
    KScalar => "SCALAR"
    KObject => "OBJECT"
    KInterface => "INTERFACE"
    KUnion => "UNION"
    KEnum => "ENUM"
    KInputObject => "INPUT_OBJECT"
    KList => "LIST"
    KNonNull => "NON_NULL"
  }
}

///|
/// argument 定义投影（__InputValue face：name/type/defaultValue）
#derive(Eq, Debug)
pub(all) struct ArgModel {
  name : String
  arg_type : @gsdl.GType
  default : @gsdl.GValue?
  description : String
}

///|
/// field 定义投影（__Field face：name/args/type；description 面保留）
#derive(Eq, Debug)
pub(all) struct FieldModel {
  name : String
  args : Array[ArgModel]
  field_type : @gsdl.GType
  description : String
}

///|
/// 对象类型投影（kind=OBJECT）
#derive(Eq, Debug)
pub(all) struct ObjModel {
  name : String
  fields : Array[FieldModel]
}

///|
/// enum 类型投影（kind=ENUM，__EnumValue face = values）
#derive(Eq, Debug)
pub(all) struct EnumModel {
  name : String
  values : Array[String]
}

///|
/// 可见 schema observable：对象/enum 类型集 + 根操作类型。
/// subscription root 恒 None：`subscription` 顶层构造在 W9 文法面即被拒绝
/// （09 文档 §4.2 同路径排除登记），schema 面不发明 subscription 语义。
#derive(Eq, Debug)
pub(all) struct SchemaModel {
  objects : Array[ObjModel]
  enums : Array[EnumModel]
  query : ObjModel
  mutation : ObjModel?
  subscription : ObjModel?
}

///|
/// 按名取对象类型（`__type(name:)` 投影用）。
pub fn SchemaModel::obj(self : SchemaModel, name : String) -> ObjModel? {
  for o in self.objects {
    if o.name == name {
      return Some(o)
    }
  }
  None
}

///|
/// 按名取类型 kind：对象/enum 已注册；builtin 标量集 {String, Int, Float, Boolean}
/// → SCALAR（上游 base.graphql 内建标量面的 MoonBit 侧定集，README 保真表登记）。
pub fn SchemaModel::kind_of(self : SchemaModel, name : String) -> TypeKind? {
  if self.obj(name) is Some(_) {
    return Some(KObject)
  }
  for e in self.enums {
    if e.name == name {
      return Some(KEnum)
    }
  }
  match name {
    "String" | "Int" | "Float" | "Boolean" => Some(KScalar)
    _ => None
  }
}
