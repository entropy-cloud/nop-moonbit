/// W16 (M5-WI16) nop-graphql-exec: 包内白盒离线测试（沿示例 wbtest 习惯）。
/// 迁移自 `examples/web/graphql_exec/gql_exec_wbtest.mbt` 的 4 个离线测试：
/// `querydoc parser` 与 `registry` 原样迁；`validator` 与 `check_root_resolvers`
/// 改自带 schema 文本 fixture（原依赖示例 `users.mbt` 的 `users_schema_text`，
/// 应用级演示文件不进发布 module——module map §2 注裁决）。
/// 3 个 live 测试不迁（示例级，WI18 归口）；executor 会话路径
/// （`execute_query`/`execute_mutation_tx`）首参为 `pgpool.GenericClient`
/// 对象类型，离线无法构造——离线覆盖仅限纯函数/错误路径面，live 面记
/// README「覆盖边界」。

///|
/// 测试失败出口：`raise Failure`（与示例 `GqlExecError::Invalid` 同路径的
/// 包内最小变体——示例错误类型不进发布 module）。
fn[T] fail(msg : String) -> T raise {
  raise Failure(msg)
}

///|
/// 校验器/反查测试自带 schema fixture（文案自示例 users.mbt 的
/// users_schema_text 逐字拷贝，非 import——users.mbt 不进 module）。
let users_schema_text_fixture : String = "type User { id: Int! name: String! age: Int! active: Boolean! balance: Float! } type Query { user(id: Int!): User users(limit: Int = 10, offset: Int = 0): [User!] } type Mutation { createUser(name: String!, age: Int!, active: Boolean = true, balance: Float = 0): User! updateUser(id: Int!, name: String, age: Int): User deleteUser(id: Int!): Boolean! }"

///|
fn user_schema() -> @gql.GDocument raise {
  match @gql.parse(users_schema_text_fixture) {
    { ast: Some(doc), .. } => doc
    _ => fail("users_schema_text_fixture must parse (W9 contract)")
  }
}

///|
fn nested_schema() -> @gql.GDocument raise {
  match
    @gql.parse(
      "type User { id: Int! name: String! notes: [Note!] } type Note { title: String! } type Query { user(id: Int!): User } type Mutation { noop: Boolean! }",
    ) {
    { ast: Some(doc), .. } => doc
    _ => fail("nested schema must parse")
  }
}

///|
fn parse_ok(src : String) -> QOperation raise {
  match parse_query_doc(src) {
    DocOk(op) => op
    DocErr(msg, pos) => fail("parse failed @\{pos}: \{msg}")
  }
}

///|
test "querydoc parser: heart shape accepted; variable/alias/operation-name/fragment faces supported (WI2 F3 flip, additive)" {
  // 正例：query + mutation 心形，含参数与子选择集
  match
    parse_query_doc("query { user(id: 1) { id name } users(limit: 2) { id } }") {
    DocOk(op) => {
      guard op.op is OpQuery else { fail("expected query op") }
      assert_eq(op.root.length(), 2)
      assert_eq(op.root[0].name, "user")
      assert_eq(op.root[0].args.length(), 1)
      assert_eq(op.root[0].args[0].0, "id")
      assert_eq(op.root[0].sel.length(), 2)
    }
    DocErr(msg, pos) => fail("expected ok, got @\{pos}: \{msg}")
  }
  match
    parse_query_doc("mutation { createUser(name: \"bob\", age: 3) { id } }") {
    DocOk(op) => {
      guard op.op is OpMutation else { fail("expected mutation op") }
      assert_eq(op.root[0].name, "createUser")
    }
    DocErr(msg, pos) => fail("expected ok, got @\{pos}: \{msg}")
  }
  // WI2 翻转（评审 F3 承接，additive）：以下四形自 WI16 显式拒转为支持
  // ①变量定义 + 变量引用；②fragment spread（定义体展开）；③别名；④操作名
  match
    parse_query_doc(
      "query Q1($lim: Int = 2) { u: users(limit: $lim) { id ...uFields } } fragment uFields on User { name }",
    ) {
    DocOk(op) => {
      assert_eq(op.name, Some("Q1"))
      assert_eq(op.var_defs.length(), 1)
      assert_eq(op.var_defs[0].name, "lim")
      assert_eq(op.fragments.length(), 1)
      assert_eq(op.root[0].alias_name, Some("u"))
      assert_eq(op.root[0].sel.length(), 2) // id + 展开的 name
      assert_eq(op.root[0].sel[1].name, "name")
    }
    DocErr(msg, pos) => fail("WI2 flip expected ok, got @\{pos}: \{msg}")
  }
  // 负例（genuinely-unsupported，维持显式拒）：空选择集 / 尾随内容
  assert_true(parse_query_doc("query { }") is DocErr(_, _))
  assert_true(parse_query_doc("query { users { id } } extra") is DocErr(_, _))
}

///|
test "querydoc rejection surface: negative literal / inline list / unterminated selection set rejected with position (new offline case)" {
  // 负数无 `-` token → 词法面拒绝
  match parse_query_doc("query { user(id: -1) { id } }") {
    DocErr(msg, _) => assert_true(msg.contains("unsupported/invalid"))
    DocOk(_) => fail("negative literal must be rejected")
  }
  // 内联列表字面量 → 显式拒绝（心形排除）
  match parse_query_doc("query { users(ids: [1, 2]) { id } }") {
    DocErr(msg, _) => assert_true(msg.contains("unsupported/invalid"))
    DocOk(_) => fail("inline list literal must be rejected")
  }
  // 未闭合选择集 → 带位置拒绝
  match parse_query_doc("query { user(id: 1) { id") {
    DocErr(_, _) => ()
    DocOk(_) => fail("unterminated selection set must be rejected")
  }
}

///|
test "validator: pos/neg with dotted paths" {
  let schema = user_schema()
  let nested = nested_schema()
  // 正例：user + 子选择集全通过
  let q_ok = parse_ok("query { user(id: 1) { id name } }")
  assert_true(validate(schema, q_ok) is Ok(_))
  // 正例 2：可选参数缺省（users 默认 limit/offset 回填）
  let q_def = parse_ok("query { users { id } }")
  match validate(schema, q_def) {
    Ok(vop) => assert_eq(vop.root[0].args.get("limit"), Some(@gql.VInt(10)))
    Err(errs) => fail("default arg backfill failed: \{errs.length()} errors")
  }
  // 负例 ①：未知字段（路径 = user.wat）
  match validate(schema, parse_ok("query { user(id: 1) { wat } }")) {
    Err(errs) => {
      assert_eq(errs.length(), 1)
      assert_eq(errs[0].path, "user.wat")
    }
    Ok(_) => fail("unknown field must fail")
  }
  // 负例 ②：必填参数缺失（user 无 id）
  match validate(schema, parse_ok("query { user { id } }")) {
    Err(errs) =>
      assert_true(errs[0].message.contains("missing required argument `id`"))
    Ok(_) => fail("missing required arg must fail")
  }
  // 负例 ③：未知参数 + 类型不匹配（id: "str"）
  match validate(schema, parse_ok("query { user(id: 1, wat: 2) { id } }")) {
    Err(errs) => assert_true(errs[0].message.contains("unknown argument"))
    Ok(_) => fail("unknown arg must fail")
  }
  match validate(schema, parse_ok("query { user(id: \"str\") { id } }")) {
    Err(errs) => assert_true(errs[0].message.contains("type mismatch"))
    Ok(_) => fail("type mismatch must fail")
  }
  // 负例 ④：对象字段缺子选择集 / 叶子带子选择集
  assert_true(validate(schema, parse_ok("query { user(id: 1) }")) is Err(_))
  assert_true(
    validate(schema, parse_ok("query { user(id: 1) { id { deep } } }"))
    is Err(_),
  )
  // 负例 ⑤：嵌套点分路径 user.notes.titel（嵌套对象 schema）
  match
    validate(nested, parse_ok("query { user(id: 1) { notes { titel } } }")) {
    Err(errs) => {
      assert_true(errs[0].message.contains("unknown field"))
      assert_true(errs[0].path.contains("notes"))
    }
    Ok(_) => fail("nested unknown field must fail")
  }
  // 正例 3：嵌套对象路径成立
  assert_true(
    validate(nested, parse_ok("query { user(id: 1) { notes { title } } }"))
    is Ok(_),
  )
}

///|
test "validator path-error surface: exact dotted paths for nested typo / leaf-with-selection / unknown root type (new offline case)" {
  let nested = nested_schema()
  // 嵌套 typo 的完整点分路径逐字断言（不止 contains）
  match
    validate(nested, parse_ok("query { user(id: 1) { notes { titel } } }")) {
    Err(errs) => assert_eq(errs[0].path, "user.notes.titel")
    Ok(_) => fail("nested unknown field must fail")
  }
  // 叶子带选择集：错误落在该叶子自身路径
  let schema = user_schema()
  match validate(schema, parse_ok("query { user(id: 1) { id { deep } } }")) {
    Err(errs) => {
      assert_eq(errs[0].path, "user.id")
      assert_true(errs[0].message.contains("takes no selection set"))
    }
    Ok(_) => fail("leaf with selection must fail")
  }
  // 根类型缺失：错误 path = 根类型名
  match @gql.parse("type User { id: Int! } type Mutation { noop: Boolean! }") {
    { ast: Some(doc), .. } =>
      match validate(doc, parse_ok("query { user(id: 1) { id } }")) {
        Err(errs) => {
          assert_eq(errs[0].path, "Query")
          assert_true(errs[0].message.contains("root type `Query` not defined"))
        }
        Ok(_) => fail("missing root type must fail")
      }
    _ => fail("fixture schema must parse")
  }
}

///|
test "registry: register/lookup/duplicate-reject" {
  let reg = ResolverRegistry::new()
  let stub : ResolverFn = fn(_c, _args) { Ok(@vae.VNull) }
  assert_true(reg.register("Query.user", stub) is Ok(_))
  assert_true(reg.register("Mutation.createUser", stub) is Ok(_))
  assert_eq(reg.size(), 2)
  assert_true(reg.lookup("Query.user") is Some(_))
  assert_true(reg.lookup("Query.missing") is None)
  // duplicate-reject：同键二次注册 → Err，不静默覆盖
  match reg.register("Query.user", stub) {
    Err(msg) => assert_true(msg.contains("duplicate resolver registration"))
    Ok(_) => fail("duplicate registration must be rejected")
  }
  assert_eq(reg.size(), 2)
}

///|
test "registry duplicate-reject: second key collision keeps first registration and reports the key (new offline case)" {
  let reg = ResolverRegistry::new()
  let stub_a : ResolverFn = fn(_c, _args) { Ok(@vae.VInt(1L)) }
  let stub_b : ResolverFn = fn(_c, _args) { Ok(@vae.VInt(2L)) }
  assert_true(reg.register("Query.first", stub_a) is Ok(_))
  // 第二个键冲突：Err 消息带键名；注册表仍指向首个实现
  match reg.register("Query.first", stub_b) {
    Err(msg) =>
      assert_true(msg.contains("duplicate resolver registration: Query.first"))
    Ok(_) => fail("duplicate registration must be rejected")
  }
  assert_eq(reg.size(), 1)
  assert_true(reg.lookup("Query.first") is Some(_))
  // 空表 lookup fail-closed 面：miss = None
  assert_true(ResolverRegistry::new().lookup("Query.anything") is None)
}

///|
test "check_root_resolvers: fail-closed root反查 + 子对象字段投影豁免" {
  let doc = user_schema()
  let reg = ResolverRegistry::new()
  let stub : ResolverFn = fn(_c, _args) { Ok(@vae.VNull) }
  // 未注册任何 resolver → 每个根字段一条 unregistered 错误（fail-closed）
  let errs = check_root_resolvers(
    doc,
    parse_ok("query { user(id: 1) { id } }"),
    reg,
  )
  assert_eq(errs.length(), 1)
  assert_true(errs[0].message.contains("unregistered resolver: Query.user"))
  // 注册 Query.user 后反查通过
  assert_true(reg.register("Query.user", stub) is Ok(_))
  assert_true(
    check_root_resolvers(doc, parse_ok("query { user(id: 1) { id } }"), reg)
    is [],
  )
  // mutation 根同样反查
  let errs_m = check_root_resolvers(
    doc,
    parse_ok("mutation { createUser(name: \"a\", age: 1) { id } }"),
    reg,
  )
  assert_eq(errs_m.length(), 1)
  assert_true(errs_m[0].message.contains("Mutation.createUser"))
  // 子对象字段无需 resolver（投影语义）：user 注册后，notes 子字段不报错
  let nested = nested_schema()
  assert_true(reg.register("Mutation.createUser", stub) is Ok(_))
  assert_true(
    check_root_resolvers(
      nested,
      parse_ok("query { user(id: 1) { notes { title } } }"),
      reg,
    )
    is [],
  )
}
