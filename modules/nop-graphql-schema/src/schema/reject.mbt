/// WI1 (nop-api-compat) typed rejection face: the upstream GraphQLErrors error-word
/// literals (pin 5b0e96ca2489, GraphQLErrors.java) registered as typed rejects —
/// fail-closed, no silent degrade (lesson-15: branches enumerated individually, no
/// universal quantifier claims).
///
/// | branch                        | upstream anchor                          | literal |
/// |-------------------------------|------------------------------------------|---------|
/// | unknown `__` builtin (gate on)  | GraphQLErrors.java L296 (Engine L366-371) | nop.err.graphql.unknown-builtin-type |
/// | introspection gate disabled     | GraphQLErrors.java L293 (BAD_REQUEST)     | nop.err.graphql.introspection-not-enabled |
/// | unsupported AST node            | GraphQLErrors.java L170 (Resolver L216/249)| nop.err.graphql.unsupported-ast |
/// | duplicate non-extend obj def    | GraphQLErrors.java L193 (DocumentHelper L39)| nop.err.graphql.duplicate-obj-def |
/// | union sub-type not object       | GraphQLErrors.java L254 (ObjMetaToGraphQLDefinition) | nop.err.graphql.sub-type-of-union-must-be-obj-type |

///|
#derive(Eq, Debug)
pub(all) enum SchemaRejection {
  /// `__` 前缀名在 gate 开启时非 `__schema`/`__type` → 不支持的系统对象类型 {typeName}
  UnknownBuiltinType(String)
  /// `__` 前缀名在 gate 关闭时 → introspection-not-enabled {operationName}
  IntrospectionNotEnabled(String)
  /// 白名单外 AST 节点登记面（L170；执行期消费随 api WI2 接线）
  UnsupportedAst(String)
  /// 非 extend 的重复对象定义 {objName}（DocumentHelper L39 同路径）
  DuplicateObjDef(String)
  /// union 的子类型必须为对象类型（L254；本 WI 登记投影，执行期裁决随 WI2）
  SubTypeOfUnionMustBeObjType
}

///|
/// 上游错误字 literal（GraphQLErrors.java define(...) 第一参，逐字）。
pub fn SchemaRejection::code(self : SchemaRejection) -> String {
  match self {
    UnknownBuiltinType(_) => "nop.err.graphql.unknown-builtin-type"
    IntrospectionNotEnabled(_) => "nop.err.graphql.introspection-not-enabled"
    UnsupportedAst(_) => "nop.err.graphql.unsupported-ast"
    DuplicateObjDef(_) => "nop.err.graphql.duplicate-obj-def"
    SubTypeOfUnionMustBeObjType =>
      "nop.err.graphql.sub-type-of-union-must-be-obj-type"
  }
}

///|
/// 上游消息模板面（define(...) 第二参，逐字；参数已代入）。
pub fn SchemaRejection::message(self : SchemaRejection) -> String {
  match self {
    UnknownBuiltinType(type_name) =>
      "不支持的系统对象类型：\{type_name}"
    IntrospectionNotEnabled(_) =>
      "没有开启GraphQL的introspection支持，不允许访问系统对象"
    UnsupportedAst(node) => "目前不支持的语法节点：\{node}"
    DuplicateObjDef(obj_name) => "对象定义已存在:\{obj_name}"
    SubTypeOfUnionMustBeObjType =>
      "Union类型的子类型必须是对象类型"
  }
}

///|
/// nop-status 面：introspection-not-enabled 上游绑 API_STATUS_BAD_REQUEST → 400；
/// 其余 define 无 status 绑定 → 缺省 500。
pub fn SchemaRejection::nop_status(self : SchemaRejection) -> Int32 {
  match self {
    IntrospectionNotEnabled(_) => 400
    _ => 500
  }
}
