/// W9：GraphQL schema 子集 AST（enum 表示）。
/// 文法面 = 04-graphql-orm-status.md §2.2 白名单：type/enum 定义、field、
/// argument（含默认值字面量）、非空 `!`、列表 `[T]`（可嵌套）。
/// span 裁决（plan Goals-3 可选项）：AST 不携带 span，位置信息仅保留在
/// ParseError/token 层——round-trip 等价性因此可直接用 Eq 比较。

///|
/// 类型引用：Named | NonNull | List，可嵌套（如 `[ [ T! ]! ]!`）
#derive(Eq, Debug)
pub(all) enum GType {
  TNamed(String)
  TNonNull(GType)
  TList(GType)
}

///|
/// 默认值/字面量值：白名单面 = Int/Float/String/布尔/null/enum 值
#derive(Eq, Debug)
pub(all) enum GValue {
  VInt(Int32)
  VFloat(Double)
  VString(String)
  VBool(Bool)
  VNull
  VEnum(String)
}

///|
/// argument 定义：name: type（= 默认值字面量可选）
#derive(Eq, Debug)
pub(all) struct GArg {
  name : String
  arg_type : GType
  default : GValue?
}

///|
/// field 定义：name(args?): type
#derive(Eq, Debug)
pub(all) struct GField {
  name : String
  args : Array[GArg]
  field_type : GType
}

///|
/// type 定义：type Name { field* }
#derive(Eq, Debug)
pub(all) struct GTypeDef {
  name : String
  fields : Array[GField]
}

///|
/// enum 定义：enum Name { VALUE* }
#derive(Eq, Debug)
pub(all) struct GEnumDef {
  name : String
  values : Array[String]
}

///|
/// document = type 定义 + enum 定义（白名单全量）
#derive(Eq, Debug)
pub(all) enum GDef {
  DType(GTypeDef)
  DEnum(GEnumDef)
}

///|
#derive(Eq, Debug)
pub(all) struct GDocument {
  defs : Array[GDef]
}
