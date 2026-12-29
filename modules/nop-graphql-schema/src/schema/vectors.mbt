/// WI1 (nop-api-compat) contract evidence vectors: 8-face case-shape form aligned
/// with the nop-compat suite graphql:Query cases (json-pointer-equals / exists
/// shape assertions over the introspection_response envelope — no new assertion
/// types invented, plan「证据形态对齐」).
///
/// BizModel fixture mirrors the WI2 bizsem operationName face (`{bizObj}__{action}`).

///|
fn json_array_len(j : @json.Json) -> Int32 {
  match j {
    Array(a) => a.length()
    _ => 0
  }
}

///|
fn fixture() -> SchemaModel {
  let user = {
    obj_name: "NopAuthUser",
    props: [
      {
        name: "id",
        published: true,
        mandatory: true,
        list: false,
        item: BString,
        args: [],
      },
      {
        name: "name",
        published: true,
        mandatory: false,
        list: false,
        item: BString,
        args: [],
      },
      {
        // 复合点分名 → build 面跳过（分支②）
        name: "meta.lang",
        published: true,
        mandatory: false,
        list: false,
        item: BString,
        args: [],
      },
      {
        // 未 published → build 面跳过（分支①）
        name: "secret",
        published: false,
        mandatory: false,
        list: false,
        item: BString,
        args: [],
      },
    ],
    actions: [
      (
        "findPage",
        {
          name: "items",
          published: true,
          mandatory: false,
          list: true,
          item: BObj("NopAuthUser"),
          args: [
            {
              name: "limit",
              mandatory: false,
              list: false,
              item: BInt,
              default: Some(VInt(10)),
            },
          ],
        },
      ),
    ],
  }
  let schema = build_schema([user])
  match schema {
    Ok(s) =>
      with_enum(s, { name: "UserStatus", values: ["ACTIVE", "DISABLED"], })
    Err(_) => abort("fixture build must succeed")
  }
}

///|
/// 向量 1（case-shape: introspection-authed）：/body/data/__schema/queryType/name == "Query"
test "introspection authed exposes query type name" {
  let schema = fixture()
  let resp = introspection_response(resolve_builtin(schema, true, "__schema"))
  assert_eq(
    pointer_get(resp, "/data/queryType/name"),
    Some(@json.Json::string("Query")),
  )
  // /body/data 形（信封外层为 body 时 pointer 前缀 /data——同构声明）
  assert_true(
    pointer_get(resp, "/data/types") is Some(Array(types)) && types.length() > 0,
  )
}

///|
/// 向量 2（case-shape: introspection-auth-gate 的配置门分支）：gate 关 → data null +
/// extensions nop-error-code = nop.err.graphql.introspection-not-enabled + nop-status 400 +
/// nop-msg exists（鉴权 gate 本体 = api WI3 宿主面，此处为配置门禁投影）
test "introspection gate disabled is loud" {
  let schema = fixture()
  let resp = introspection_response(resolve_builtin(schema, false, "__schema"))
  assert_eq(pointer_get(resp, "/data"), Some(@json.Json::null()))
  assert_eq(
    pointer_get(resp, "/extensions/nop-error-code"),
    Some(@json.Json::string("nop.err.graphql.introspection-not-enabled")),
  )
  assert_eq(
    pointer_get(resp, "/extensions/nop-status"),
    Some(@json.Json::number(400.0)),
  )
  assert_true(pointer_get(resp, "/extensions/nop-msg") is Some(String(_)))
}

///|
/// 向量 3（case-shape: orm-user-type-introspection）：/body/data/__type/name 形
test "introspect type by name projects object shape" {
  let schema = fixture()
  let resp = introspection_response(
    introspect_type(schema, true, "NopAuthUser"),
  )
  assert_eq(
    pointer_get(resp, "/data/name"),
    Some(@json.Json::string("NopAuthUser")),
  )
  assert_eq(pointer_get(resp, "/data/kind"), Some(@json.Json::string("OBJECT")))
  // 可见字段面：meta.lang / secret 已裁剪
  let fields = pointer_get(resp, "/data/fields")
  assert_true(fields is Some(Array(_)) && json_array_len(fields.unwrap()) == 2)
}

///|
/// 向量 4：未知 `__` 前缀 builtin（gate 开）→ unknown-builtin-type（Engine L366-371）
test "unknown builtin type rejected when enabled" {
  let schema = fixture()
  let resp = introspection_response(resolve_builtin(schema, true, "__unknown"))
  assert_eq(
    pointer_get(resp, "/extensions/nop-error-code"),
    Some(@json.Json::string("nop.err.graphql.unknown-builtin-type")),
  )
  assert_eq(
    pointer_get(resp, "/extensions/nop-status"),
    Some(@json.Json::number(500.0)),
  )
}

///|
/// 向量 5：`__typename` builtin 边界——合成 FixedValueFetcher 常量面，非系统对象字段
test "typename is synthesized fixed value not a system field" {
  assert_eq(typename_fixed_value("NopAuthUser"), "NopAuthUser")
  // 不是 Nop 系统对象：schema 投影的 types 集合中无 __typename 条目
  let schema = fixture()
  let resp = introspection_response(resolve_builtin(schema, true, "__schema"))
  let types = match pointer_get(resp, "/data/types") {
    Some(Array(ts)) => ts
    _ => abort("types must be an array")
  }
  for t in types {
    match t {
      Object(m) =>
        match m.get("name") {
          Some(String(n)) => assert_true(n != "__typename")
          _ => assert_true(true)
        }
      _ => assert_true(true)
    }
  }
}

///|
/// 向量 6：类型包装投影（mandatory+list → [T] 的 NON_NULL/LIST/ofType 链）+ 默认值
test "type wrappers project non-null list ofType chains" {
  let schema = fixture()
  let resp = introspection_response(resolve_builtin(schema, true, "__schema"))
  // Query.NopAuthUser__findPage.type = [NopAuthUser]（list, 非 mandatory）
  let t = pointer_get(resp, "/data/queryType/fields/0/type")
  assert_eq(
    t,
    Some(
      @json.Json::object({
        "kind": @json.Json::string("LIST"),
        "name": @json.Json::null(),
        "ofType": @json.Json::object({
          "kind": @json.Json::string("OBJECT"),
          "name": @json.Json::string("NopAuthUser"),
          "ofType": @json.Json::null(),
        }),
      }),
    ),
  )
  // NopAuthUser.id = String!（mandatory → NON_NULL）
  let id_type = pointer_get(
    introspection_response(introspect_type(schema, true, "NopAuthUser")),
    "/data/fields/0/type",
  )
  assert_eq(
    id_type,
    Some(
      @json.Json::object({
        "kind": @json.Json::string("NON_NULL"),
        "name": @json.Json::null(),
        "ofType": @json.Json::object({
          "kind": @json.Json::string("SCALAR"),
          "name": @json.Json::string("String"),
          "ofType": @json.Json::null(),
        }),
      }),
    ),
  )
  // args 默认值字面量：limit = 10 → defaultValue "10"
  let default_value = pointer_get(
    resp, "/data/queryType/fields/0/args/0/defaultValue",
  )
  assert_eq(default_value, Some(@json.Json::string("10")))
}

///|
/// 向量 7：enum 投影（__EnumValue 面 + __TypeKind 名字集）
test "enum values project with typekind names" {
  let schema = fixture()
  let resp = introspection_response(introspect_type(schema, true, "UserStatus"))
  assert_eq(pointer_get(resp, "/data/kind"), Some(@json.Json::string("ENUM")))
  let values = pointer_get(resp, "/data/enumValues")
  assert_true(values is Some(Array(_)) && json_array_len(values.unwrap()) == 2)
  // __TypeKind 八字面名全集登记（lesson-15：逐分支列全再断言）
  let all_kinds = [
    (KScalar, "SCALAR"),
    (KObject, "OBJECT"),
    (KInterface, "INTERFACE"),
    (KUnion, "UNION"),
    (KEnum, "ENUM"),
    (KInputObject, "INPUT_OBJECT"),
    (KList, "LIST"),
    (KNonNull, "NON_NULL"),
  ]
  for pair in all_kinds {
    assert_eq(pair.0.name(), pair.1)
  }
}

///|
/// 向量 8：__Schema fetcher 注册面（types/queryType/mutationType/subscriptionType/
/// directives 五键齐全；mutation/subscription 无装载 → null）
test "schema projection carries five fetcher keys" {
  let schema = fixture()
  let resp = introspection_response(resolve_builtin(schema, true, "__schema"))
  for
    key in [
      "types", "queryType", "mutationType", "subscriptionType", "directives",
    ] {
    assert_true(pointer_get(resp, "/data/\{key}") is Some(_))
  }
  assert_eq(
    pointer_get(resp, "/data/subscriptionType"),
    Some(@json.Json::null()),
  )
}

///|
/// 拒绝分族登记：五个错误字 literal 逐字 + duplicate-obj-def / sub-type-of-union /
/// unsupported-ast 分支触发
test "rejection family literals and build branches" {
  assert_eq(
    UnknownBuiltinType("__x").code(),
    "nop.err.graphql.unknown-builtin-type",
  )
  assert_eq(
    IntrospectionNotEnabled("__schema").code(),
    "nop.err.graphql.introspection-not-enabled",
  )
  assert_eq(
    UnsupportedAst("fragment").code(),
    "nop.err.graphql.unsupported-ast",
  )
  assert_eq(
    DuplicateObjDef("NopAuthUser").code(),
    "nop.err.graphql.duplicate-obj-def",
  )
  assert_eq(
    SubTypeOfUnionMustBeObjType.code(),
    "nop.err.graphql.sub-type-of-union-must-be-obj-type",
  )
  // 非 extend 重复对象定义 → DuplicateObjDef
  let m : BizModel = { obj_name: "A", props: [], actions: [], }
  assert_eq(build_schema([m, m]), Err(DuplicateObjDef("A")))
  // union 子类型非对象引用 → SubTypeOfUnionMustBeObjType
  let u : BizModel = {
    obj_name: "U",
    props: [
      {
        name: "payload",
        published: true,
        mandatory: false,
        list: false,
        item: BUnion("UPayload", [BString]),
        args: [],
      },
    ],
    actions: [],
  }
  assert_eq(build_schema([u]), Err(SubTypeOfUnionMustBeObjType))
  // unsupported-ast 登记面：typed reject 可构造（执行期消费随 api WI2）
  let rej : SchemaRejection = UnsupportedAst("GraphQLFragmentSelection")
  assert_true(rej.message().contains("目前不支持的语法节点"))
}

///|
/// 门禁分支序：gate 关时 `__` 前缀任何名（含未知名）先落 introspection-not-enabled
/// （Engine L366-371 分支序——先 gate 后具名解析）
test "gate check precedes name resolution" {
  let schema = fixture()
  match resolve_builtin(schema, false, "__anything-unknown") {
    Err(IntrospectionNotEnabled(n)) => assert_eq(n, "__anything-unknown")
    _ => abort("gate must reject first")
  }
}

///|
/// 深度守卫常量面：MAX_INTROSPECTION_DEPTH = 10（GraphQLEngine L276）
test "introspection depth guard declared at 10" {
  assert_eq(MAX_INTROSPECTION_DEPTH, 10)
}

///|
/// 可见性裁剪分支⑤：excluded_types / excluded_fields 按名剔除；规则外零行为
test "visibility rules trim declared branches" {
  let schema = fixture()
  let trimmed = apply_visibility(schema, {
    excluded_types: ["UserStatus"],
    excluded_fields: ["NopAuthUser.name"],
  })
  assert_true(trimmed.obj("UserStatus") is None)
  let user = match trimmed.obj("NopAuthUser") {
    Some(u) => u
    None => abort("NopAuthUser must survive trim")
  }
  let names = user.fields.map(fn(f) { f.name })
  assert_true(names.contains("id"))
  assert_false(names.contains("name"))
  // 规则外零行为：空规则 = 恒等
  let identity = apply_visibility(fixture(), {
    excluded_types: [],
    excluded_fields: [],
  })
  assert_eq(identity, fixture())
}

///|
/// default_value_literal 面（__InputValue.defaultValue 字面量形）
test "default value literal forms" {
  assert_eq(default_value_literal(VInt(10)), "10")
  assert_eq(default_value_literal(VFloat(1.5)), "1.5")
  assert_eq(default_value_literal(VString("ab")), "\"ab\"")
  assert_eq(default_value_literal(VBool(true)), "true")
  assert_eq(default_value_literal(VNull), "null")
  assert_eq(default_value_literal(VEnum("ACTIVE")), "ACTIVE")
}

///|
/// pointer_get 面负例：未命中段 → None
test "pointer miss yields none" {
  let j = @json.Json::object({
    "data": @json.Json::object({ "a": @json.Json::number(1.0) }),
  })
  assert_true(pointer_get(j, "/data/a") is Some(_))
  assert_true(pointer_get(j, "/data/b") is None)
  assert_true(pointer_get(j, "/data/a/deeper") is None)
}
