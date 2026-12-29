/// WI1 (nop-api-compat) introspection response projection face:
/// - 配置门禁 CFG_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED（GraphQLConfigs.java L52，
///   `nop.graphql.schema.introspection-enabled`）——消费语义按 GraphQLEngine.java
///   L366-371：`__` 前缀名在 gate 关 → IntrospectionNotEnabled；gate 开但非
///   `__schema`/`__type` → UnknownBuiltinType（门禁检查先于具名解析）。
/// - `__schema`/`__type` 响应形按 introspection.graphql 的 __Schema/__Type/__Field/
///   __InputValue/__EnumValue/__Directive/__TypeKind 面（BuiltinSchemaLoader
///   L116-137 fetcher 注册语义：types/queryType/mutationType/subscriptionType/directives）。
/// - 深度守卫：GraphQLEngine L276 —— introspection 查询 maxDepth 10（graphql-ui
///   的 `__schema` 查询深度为 7，上限放宽到 10），常量面显式登记。
/// - `__typename` builtin 边界：GraphQLSelectionResolver L381-388 合成 String 标量
///   字段 + FixedValueFetcher(typeDef.getName()) —— 返回所属类型名的常量面，
///   **不注册为 Nop 系统对象字段**（GraphQLConstants.java L95 PROP___TYPENAME）。

///|
/// introspection 查询深度守卫（GraphQLEngine.java L276，逐字 10）
pub const MAX_INTROSPECTION_DEPTH : Int32 = 10

///|
/// builtin 标量集（base.graphql 内建标量面的 MoonBit 侧定集）
pub fn builtin_scalars() -> Array[String] {
  ["String", "Int", "Float", "Boolean"]
}

///|
/// `__typename` 合成面：FixedValueFetcher(typeDef.getName()) 语义——返回所属类型名。
/// 该函数不查 SchemaModel：`__typename` 不是任何系统对象的字段。
pub fn typename_fixed_value(type_name : String) -> String {
  type_name
}

///|
/// `__` 前缀名解析（GraphQLEngine L366-371 分支序）：gate 关 → IntrospectionNotEnabled；
/// gate 开 + `__schema` → schema 投影；gate 开 + 其它 → UnknownBuiltinType。
/// （`__type` 带参走 introspect_type，不经此入口——声明面见 introspect_type。）
pub fn resolve_builtin(
  schema : SchemaModel,
  introspection_enabled : Bool,
  name : String,
) -> Result[@json.Json?, SchemaRejection] {
  if !name.has_prefix("__") {
    return Ok(None)
  }
  if !introspection_enabled {
    return Err(IntrospectionNotEnabled(name))
  }
  match name {
    "__schema" => Ok(Some(project_schema(schema)))
    _ => Err(UnknownBuiltinType(name))
  }
}

///|
/// `__type(name:)` 投影（gate 语义同 resolve_builtin；未知名 → None 即 data 命令面 null）
pub fn introspect_type(
  schema : SchemaModel,
  introspection_enabled : Bool,
  name : String,
) -> Result[@json.Json?, SchemaRejection] {
  if !introspection_enabled {
    return Err(IntrospectionNotEnabled("__type"))
  }
  match schema.obj(name) {
    Some(o) => Ok(Some(project_object_type(schema, o)))
    None =>
      match schema.kind_of(name) {
        Some(KEnum) => Ok(Some(project_enum_type(schema, name)))
        Some(KScalar) =>
          Ok(
            Some(
              @json.Json::object({
                "kind": @json.Json::string("SCALAR"),
                "name": @json.Json::string(name),
              }),
            ),
          )
        _ => Ok(None)
      }
  }
}

///|
/// GType 包装投影：__Type 的 kind/ofType 递归面（NON_NULL/LIST 恒无名 +
/// ofType，具名面查 SchemaModel 定 kind）。
pub fn project_type_ref(
  schema : SchemaModel,
  gtype : @gsdl.GType,
) -> @json.Json {
  match gtype {
    @gsdl.TNonNull(inner) =>
      @json.Json::object({
        "kind": @json.Json::string("NON_NULL"),
        "name": @json.Json::null(),
        "ofType": project_type_ref(schema, inner),
      })
    @gsdl.TList(inner) =>
      @json.Json::object({
        "kind": @json.Json::string("LIST"),
        "name": @json.Json::null(),
        "ofType": project_type_ref(schema, inner),
      })
    @gsdl.TNamed(name) => {
      let kind = match schema.kind_of(name) {
        Some(k) => k.name()
        // 未注册具名引用按 SCALAR 投影声明（build 面已过滤不可解析字段；
        // 命中即声明面缺口，登记为投影缺省而非错误——README 保真表）
        None => "SCALAR"
      }
      @json.Json::object({
        "kind": @json.Json::string(kind),
        "name": @json.Json::string(name),
        "ofType": @json.Json::null(),
      })
    }
  }
}

///|
/// 默认值字面量 → defaultValue 字符串（__InputValue.defaultValue：GraphQL 字面量形，
/// 字符串重加引号——BuiltinSchemaLoader L313/350 GraphQLSourcePrinter 缺省值打印面）
pub fn default_value_literal(v : @gsdl.GValue) -> String {
  match v {
    VInt(n) => n.to_string()
    VFloat(f) => f.to_string()
    VString(s) => "\"\{s}\""
    VBool(b) => if b { "true" } else { "false" }
    VNull => "null"
    VEnum(name) => name
  }
}

///|
/// __Field 投影：name/args(__InputValue)/type/isDeprecated（无 deprecated 面 → 恒 false）
pub fn project_field(schema : SchemaModel, field : FieldModel) -> @json.Json {
  let args : Array[@json.Json] = []
  for a in field.args {
    args.push(
      @json.Json::object({
        "name": @json.Json::string(a.name),
        "type": project_type_ref(schema, a.arg_type),
        "defaultValue": match a.default {
          Some(v) => @json.Json::string(default_value_literal(v))
          None => @json.Json::null()
        },
      }),
    )
  }
  @json.Json::object({
    "name": @json.Json::string(field.name),
    "args": @json.Json::array(args),
    "type": project_type_ref(schema, field.field_type),
    "isDeprecated": @json.Json::boolean(false),
    "deprecationReason": @json.Json::null(),
  })
}

///|
/// OBJECT kind 的 __Type 投影（fields 面完整；interfaces/possibleTypes/inputFields
/// 为 None——OBJECT/INTERFACE 与 INPUT_OBJECT 限定面，登记为 null）
pub fn project_object_type(schema : SchemaModel, obj : ObjModel) -> @json.Json {
  let fields : Array[@json.Json] = []
  for f in obj.fields {
    fields.push(project_field(schema, f))
  }
  @json.Json::object({
    "kind": @json.Json::string("OBJECT"),
    "name": @json.Json::string(obj.name),
    "fields": @json.Json::array(fields),
    "enumValues": @json.Json::null(),
    "inputFields": @json.Json::null(),
    "ofType": @json.Json::null(),
  })
}

///|
/// ENUM kind 的 __Type 投影（__EnumValue：name/isDeprecated=false）
pub fn project_enum_type(schema : SchemaModel, name : String) -> @json.Json {
  let values : Array[@json.Json] = []
  for e in schema.enums {
    if e.name == name {
      for v in e.values {
        values.push(
          @json.Json::object({
            "name": @json.Json::string(v),
            "isDeprecated": @json.Json::boolean(false),
            "deprecationReason": @json.Json::null(),
          }),
        )
      }
    }
  }
  @json.Json::object({
    "kind": @json.Json::string("ENUM"),
    "name": @json.Json::string(name),
    "fields": @json.Json::null(),
    "enumValues": @json.Json::array(values),
    "inputFields": @json.Json::null(),
    "ofType": @json.Json::null(),
  })
}

///|
/// __Schema 投影：types/queryType/mutationType/subscriptionType/directives
/// （BuiltinSchemaLoader L116-137 fetcher 注册面逐项；directives 恒 [] ——
/// 自定义 directive 定义在 W9 文法白名单外，无 directive 定义可投影）。
pub fn project_schema(schema : SchemaModel) -> @json.Json {
  let types : Array[@json.Json] = []
  for o in schema.objects {
    types.push(project_object_type(schema, o))
  }
  for e in schema.enums {
    types.push(project_enum_type(schema, e.name))
  }
  for s in builtin_scalars() {
    types.push(
      @json.Json::object({
        "kind": @json.Json::string("SCALAR"),
        "name": @json.Json::string(s),
      }),
    )
  }
  @json.Json::object({
    "types": @json.Json::array(types),
    "queryType": project_object_type(schema, schema.query),
    "mutationType": match schema.mutation {
      Some(m) => project_object_type(schema, m)
      None => @json.Json::null()
    },
    "subscriptionType": @json.Json::null(),
    "directives": @json.Json::array([]),
  })
}

///|
/// 响应信封投影（suite graphql:Query case 形）：成功 `{"data": ...}`；拒绝
/// `{"data": null, "extensions": {"nop-error-code", "nop-msg", "nop-status"}}`
/// —— 与 nop-compat suite `introspection-auth-gate` case.json 断言形逐字段同构
/// （json-pointer-equals/exists 形状断言消费面）。
pub fn introspection_response(
  result : Result[@json.Json?, SchemaRejection],
) -> @json.Json {
  match result {
    Ok(Some(data)) => @json.Json::object({ "data": data })
    Ok(None) => @json.Json::object({ "data": @json.Json::null() })
    Err(rej) =>
      @json.Json::object({
        "data": @json.Json::null(),
        "extensions": @json.Json::object({
          "nop-error-code": @json.Json::string(rej.code()),
          "nop-msg": @json.Json::string(rej.message()),
          "nop-status": @json.Json::number(rej.nop_status().to_double()),
        }),
      })
  }
}
