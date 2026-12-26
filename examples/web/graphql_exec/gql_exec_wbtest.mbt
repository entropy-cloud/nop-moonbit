/// W10 graphql_exec: 真库集成测试（wbtest，无 mock）。
/// 隔离策略（W7 口径）：每测试唯一表名，先 drop 后 create；跨测试持久数据
/// 只进专表 `gql_exec_proof`（供 psql 侧独立复核一条 mutation 落库）。
/// 离线面（parser/validator/registry）不触网；live 面走 with_pool。
///
/// Gate（ISS-0001 / V-03）：3 个 live 测试在 `NOP_PG_LIVE_TESTS` ≠ `1` 时于
/// `with_pool` 之前提前返回；默认 `moon test --target all` 不建任何连接。

///|
fn[T] fail(msg : String) -> T raise {
  raise GqlExecError::Invalid(msg)
}

///|
fn user_schema() -> @gql.GDocument raise {
  match @gql.parse(users_schema_text) {
    { ast: Some(doc), .. } => doc
    _ => fail("users_schema_text must parse (W9 contract)")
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
async test "querydoc parser: heart shape accepted; fragment/variable/alias explicitly rejected" {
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
  // 负例 ①：变量（$）→ 词法面 IllegalToken → 显式拒绝
  assert_true(
    parse_query_doc("query ($x: Int) { users { id } }") is DocErr(_, _),
  )
  // 负例 ②：fragment spread（...）→ 同路径拒绝
  assert_true(parse_query_doc("query { users { id ...f } }") is DocErr(_, _))
  // 负例 ③：别名（alias: field）→ 选择集上下文显式拒绝
  assert_true(parse_query_doc("query { u: users { id } }") is DocErr(_, _))
  // 负例 ④：操作名不在心形内
  assert_true(parse_query_doc("query Q1 { users { id } }") is DocErr(_, _))
  // 负例 ⑤：空选择集 / 尾随内容
  assert_true(parse_query_doc("query { }") is DocErr(_, _))
  assert_true(parse_query_doc("query { users { id } } extra") is DocErr(_, _))
}

///|
async test "validator: pos/neg with dotted paths" {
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
async test "registry: register/lookup/duplicate-reject" {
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
async test "check_root_resolvers: fail-closed root反查 + 子对象字段投影豁免" {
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

///|
async test "end-to-end query: get + list paging edges over real pool" {
  if !pg_live_tests_enabled() {
    return
  }
  let table = "wb_gql_users_q"
  let schema = user_schema()
  let reg = make_users_registry(table)
  with_pool(pg_url(), pool => {
    drop_table(pool, table)
    ensure_users_schema(pool, table)
    // 造 5 行（经 mutation 注册表真实写入）
    for i in 0..<5 {
      let doc_m = "mutation { createUser(name: \"u\{i}\", age: \{20 + i}, balance: 1.5) { id } }"
      let resp = execute_mutation_tx(pool, schema, parse_ok(doc_m), reg)
      assert_true(resp.errors.is_empty())
      assert_true(resp.data is Some(_))
    }
    assert_eq(count_users(pool, table), 5L)
    // e2e get：id=1 → name u0 + VDec 定点 balance
    let q_get = parse_ok("query { user(id: 1) { id name age active balance } }")
    let resp1 = execute_query(pool, schema, q_get, reg)
    assert_true(resp1.errors.is_empty())
    match resp1.data {
      Some(@vae.VMap(m)) =>
        match m.get("user") {
          Some(@vae.VMap(u)) => {
            assert_eq(u.get("name"), Some(@vae.VStr("u0")))
            assert_eq(u.get("age"), Some(@vae.VInt(20L)))
            assert_eq(u.get("active"), Some(@vae.VBool(true)))
            assert_eq(
              u.get("balance"),
              Some(@vae.VDec(@vae.Dec::{ unscaled: 150L, scale: 2, })),
            )
          }
          _ => fail("user row missing")
        }
      _ => fail("data missing")
    }
    // e2e miss：可空字段 → VNull 直通、errors 空
    let q_miss = parse_ok("query { user(id: 999999) { id } }")
    let resp_miss = execute_query(pool, schema, q_miss, reg)
    assert_true(resp_miss.errors.is_empty())
    match resp_miss.data {
      Some(@vae.VMap(m)) => assert_eq(m.get("user"), Some(@vae.VNull))
      _ => fail("data missing")
    }
    // e2e list 分页边界：limit=2 offset=0 → 2 行；offset=4 → 1 行；offset=100 → 空
    let p1 = execute_query(
      pool,
      schema,
      parse_ok("query { users(limit: 2, offset: 0) { id name } }"),
      reg,
    )
    if !p1.errors.is_empty() {
      fail("list p1 errors: \{p1.errors[0].path} \{p1.errors[0].message}")
    }
    match p1.data {
      Some(@vae.VMap(m)) =>
        match m.get("users") {
          Some(@vae.VList(items)) => {
            assert_eq(items.length(), 2)
            match items[0] {
              @vae.VMap(u) => assert_eq(u.get("name"), Some(@vae.VStr("u0")))
              _ => fail("row shape")
            }
          }
          _ => fail("users missing")
        }
      _ => fail("data missing")
    }
    let p3 = execute_query(
      pool,
      schema,
      parse_ok("query { users(limit: 2, offset: 4) { id } }"),
      reg,
    )
    match p3.data {
      Some(@vae.VMap(m)) =>
        match m.get("users") {
          Some(@vae.VList(items)) => assert_eq(items.length(), 1)
          _ => fail("users missing")
        }
      _ => fail("data missing")
    }
    let p_end = execute_query(
      pool,
      schema,
      parse_ok("query { users(limit: 2, offset: 100) { id } }"),
      reg,
    )
    match p_end.data {
      Some(@vae.VMap(m)) =>
        match m.get("users") {
          Some(@vae.VList(items)) => assert_eq(items.length(), 0)
          _ => fail("users missing")
        }
      _ => fail("data missing")
    }
    // 校验负例端到端：未知字段 → data None + errors 带 path（不触 resolver）
    let resp_bad = execute_query(
      pool,
      schema,
      parse_ok("query { user(id: 1) { wat } }"),
      reg,
    )
    assert_true(resp_bad.data is None)
    assert_eq(resp_bad.errors.length(), 1)
    assert_eq(resp_bad.errors[0].path, "user.wat")
    // 注册表 miss fail-closed：空注册表 → unregistered 错误
    let empty_reg = ResolverRegistry::new()
    let resp_unreg = execute_query(pool, schema, q_get, empty_reg)
    assert_eq(resp_unreg.errors.length(), 1)
    assert_true(resp_unreg.errors[0].message.contains("no resolver registered"))
    drop_table(pool, table)
  })
}

///|
async test "mutation: one with_transaction per document; rollback leaves data unchanged" {
  if !pg_live_tests_enabled() {
    return
  }
  let table = "wb_gql_users_m"
  let schema = user_schema()
  let reg = make_users_registry(table)
  with_pool(pg_url(), pool => {
    drop_table(pool, table)
    ensure_users_schema(pool, table)
    // 多根字段同一事务：create + update + delete 一文档内提交
    let doc_ok = "mutation { createUser(name: \"tx-a\", age: 1) { id } createUser(name: \"tx-b\", age: 2) { id } updateUser(id: 1, name: \"tx-a2\") { name } deleteUser(id: 2) }"
    let resp = execute_mutation_tx(pool, schema, parse_ok(doc_ok), reg)
    assert_true(resp.errors.is_empty())
    assert_eq(count_users(pool, table), 1L)
    match resp.data {
      Some(@vae.VMap(m)) => {
        assert_eq(m.get("deleteUser"), Some(@vae.VBool(true)))
        match m.get("updateUser") {
          Some(@vae.VMap(u)) =>
            assert_eq(u.get("name"), Some(@vae.VStr("tx-a2")))
          _ => fail("updateUser missing")
        }
      }
      _ => fail("data missing")
    }
    // 回滚：createUser + updateUser(不存在 id → 业务 Err) → 根字段错误 →
    // 整文档回滚 → 计数不变（W4 缺口⑥「每个操作文档一次 with_transaction」
    // 实证）；deleteUser(missing id) 走 VBool(false) 直通（affected 计数面，
    // 不报错），故回滚触发器选 updateUser。
    let before = count_users(pool, table)
    let doc_rb = "mutation { createUser(name: \"rb\", age: 9) { id } updateUser(id: 424242, name: \"ghost\") { name } }"
    let resp_rb = execute_mutation_tx(pool, schema, parse_ok(doc_rb), reg)
    if !(resp_rb.data is None) {
      fail(
        "rollback resp should have data=None, errors=\{resp_rb.errors.length()}",
      )
    }
    if resp_rb.errors.length() != 1 {
      fail(
        "rollback errors expected 1, got \{resp_rb.errors.length()}: \{resp_rb.errors[0].path} \{resp_rb.errors[0].message}",
      )
    }
    assert_true(resp_rb.errors[0].message.contains("transaction rolled back"))
    assert_eq(count_users(pool, table), before)
    // 回滚后重做同文档去掉坏字段 → 成功
    let doc_rb2 = "mutation { createUser(name: \"rb2\", age: 9) { id } }"
    let resp_ok2 = execute_mutation_tx(pool, schema, parse_ok(doc_rb2), reg)
    assert_true(resp_ok2.errors.is_empty())
    assert_eq(count_users(pool, table), before + 1L)
    // query 文档误入 mutation 通道 → 显式拒绝
    let resp_wrong = execute_mutation_tx(
      pool,
      schema,
      parse_ok("query { users { id } }"),
      reg,
    )
    assert_eq(resp_wrong.errors.length(), 1)
    assert_true(
      resp_wrong.errors[0].message.contains("must run via execute_query"),
    )
    drop_table(pool, table)
  })
}

///|
async test "mutation persists to gql_exec_proof table for psql cross-check" {
  if !pg_live_tests_enabled() {
    return
  }
  let table = "gql_exec_proof"
  let schema = user_schema()
  let reg = make_users_registry(table)
  with_pool(pg_url(), pool => {
    drop_table(pool, table)
    ensure_users_schema(pool, table)
    let resp = execute_mutation_tx(
      pool,
      schema,
      parse_ok(
        "mutation { createUser(name: \"w10-gql-exec-proof\", age: 42, balance: 7.25) { id name } }",
      ),
      reg,
    )
    assert_true(resp.errors.is_empty())
    assert_eq(count_users(pool, table), 1L)
    // 数据有意保留（不 drop）：供 psql 侧独立复核
  })
}
