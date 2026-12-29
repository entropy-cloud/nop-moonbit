/// W10-graphql-exec（api WI2）：请求语义契约证据向量——suite `graphql:Query`
/// 8 case json-pointer case-shape 同构（suite 零触碰，case 增量 = parity WI4
/// 载体；本仓证据以包内白盒向量承载）。8 语义族覆盖：请求信封（单 op 强制 +
/// operationName 未知）、querydoc 扩展（变量/别名/命名 fragment/doc 级校验/
/// cycle/深度）、inline fragment 显式拒、指令消费投影、mutation 串行链、
/// 参数强制（FIELD_NULL_ARG/FIELD_EMPTY_ARG）、响应信封（extensions/locations/
/// 非空传播）。上游实名锚 pin `5b0e96ca…`（见 errors.mbt 头注）。

///|
/// 嵌套 greet schema（FIELD_EMPTY_ARG 需要 String! 非空参数位）。
let greet_schema_text : String = "type W { greet(name: String!): String! } type Query { wrap: W } type Mutation { noop: Boolean! }"

///|
fn greet_schema() -> @gql.GDocument raise {
  match @gql.parse(greet_schema_text) {
    { ast: Some(doc), .. } => doc
    _ => fail("greet_schema_text must parse")
  }
}

///|
fn expect_doc_err(src : String, code : String) -> Unit raise {
  match parse_query_doc(src) {
    DocErr(msg, _) =>
      if !msg.contains(code) {
        fail("expected \{code}, got: \{msg}")
      }
    DocOk(_) => fail("expected \{code} rejection, got ok")
  }
}

///|
fn chain_depth_doc(n : Int32) -> String {
  // f1 body = id；f_i(i≥2) body = ...f(i-1)；query spread f_n → 链深 = n
  let sb = StringBuilder()
  sb.write_string("fragment f1 on User { id } ")
  let mut i = 2
  while i <= n {
    sb.write_string("fragment f\{i} on User { ...f\{i - 1} } ")
    i = i + 1
  }
  sb.write_string("query { users { ...f\{n} } }")
  sb.to_string()
}

///|
test "contract: graphql:Query request-envelope / single-operation enforced (ERR_GRAPHQL_DOC_OPERATION_SIZE_NOT_ONE)" {
  // 上游 GraphQLEngine.parseOperationFromText :264-297 单 op 强制
  expect_doc_err(
    "query { a: users { id } } query { users { id } }",
    ERR_GRAPHQL_DOC_OPERATION_SIZE_NOT_ONE,
  )
}

///|
test "contract: graphql:Query request-envelope / operationName unknown -> ERR_GRAPHQL_UNKNOWN_OPERATION" {
  // 上游 GraphQLEngine :455：operationName 未知 → ERR_GRAPHQL_UNKNOWN_OPERATION
  let schema = user_schema()
  match
    parse_request(schema, {
      query: "query Q1 { users { id } }",
      variables: Map([]),
      operation_name: Some("Q2"),
    }) {
    RequestErr(msg, _, _) =>
      assert_true(msg.contains(ERR_GRAPHQL_UNKNOWN_OPERATION))
    RequestOk(_) => fail("unknown operationName must be rejected")
  }
  // 文档无名 + 请求 operationName → 同拒绝
  match
    parse_request(schema, {
      query: "query { users { id } }",
      variables: Map([]),
      operation_name: Some("Q1"),
    }) {
    RequestErr(msg, _, _) =>
      assert_true(msg.contains(ERR_GRAPHQL_UNKNOWN_OPERATION))
    RequestOk(_) => fail("unnamed document must not match operationName")
  }
  // 一致 → RequestOk（求值计划）
  match
    parse_request(schema, {
      query: "query Q1 { users { id } }",
      variables: Map([]),
      operation_name: Some("Q1"),
    }) {
    RequestOk(vop) => assert_eq(vop.root.length(), 1)
    RequestErr(msg, _, _) => fail("matching operationName must pass: \{msg}")
  }
}

///|
test "contract: graphql:Query variables / definition default + request override" {
  let schema = user_schema()
  match
    parse_query_doc("query Q($lim: Int = 5) { u: users(limit: $lim) { id } }") {
    DocOk(op) => {
      // 无请求变量 → 变量定义默认值 5
      match validate_with_vars(schema, op, Some(Map([]))) {
        Ok(vop) => assert_eq(vop.root[0].args.get("limit"), Some(@gql.VInt(5)))
        Err(errs) => fail("default substitution failed: \{errs.length()}")
      }
      // 请求变量覆盖默认
      let vars : Map[String, @gql.GValue] = Map([("lim", @gql.VInt(9))])
      match validate_with_vars(schema, op, Some(vars)) {
        Ok(vop) => assert_eq(vop.root[0].args.get("limit"), Some(@gql.VInt(9)))
        Err(errs) => fail("override substitution failed: \{errs.length()}")
      }
    }
    DocErr(msg, pos) => fail("variables face must parse @\{pos}: \{msg}")
  }
}

///|
test "contract: graphql:Query named-fragment + alias (F3 flip, additive)" {
  let schema = user_schema()
  match
    parse_query_doc(
      "query { u: users { ...uf } } fragment uf on User { id name }",
    ) {
    DocOk(op) =>
      match validate(schema, op) {
        Ok(vop) => {
          assert_eq(vop.root[0].alias_name, Some("u"))
          assert_eq(vop.root[0].children.length(), 2)
          assert_eq(vop.root[0].children[0].name, "id")
          assert_eq(vop.root[0].children[1].name, "name")
        }
        Err(errs) => fail("fragment expansion must validate: \{errs.length()}")
      }
    DocErr(msg, pos) => fail("fragment face must parse @\{pos}: \{msg}")
  }
}

///|
test "contract: doc-level unknown fragment -> ERR_GRAPHQL_UNKNOWN_FRAGMENT" {
  expect_doc_err(
    "query { users { id ...missing } }",
    ERR_GRAPHQL_UNKNOWN_FRAGMENT,
  )
}

///|
test "contract: fragment cycle guard -> ERR_GRAPHQL_FRAGMENT_CYCLE" {
  expect_doc_err(
    "fragment a on User { ...b } fragment b on User { ...a } query { users { ...a } }",
    ERR_GRAPHQL_FRAGMENT_CYCLE,
  )
}

///|
test "contract: fragment chain depth <= maxDepth -> ERR_GRAPHQL_QUERY_EXCEED_MAX_DEPTH" {
  // 链 f8→f7→…→f1：链深 8 > maxDepth 7（上游 checkFragmentExpansion 链深防护）
  expect_doc_err(chain_depth_doc(8), ERR_GRAPHQL_QUERY_EXCEED_MAX_DEPTH)
  // 深度 7 链内合法
  match parse_query_doc(chain_depth_doc(7)) {
    DocOk(_) => ()
    DocErr(msg, _) => fail("chain depth 7 must pass: \{msg}")
  }
  // 嵌套深防护：8 层选择集
  let deep = "query { users { users { users { users { users { users { users { users { id } } } } } } } } }"
  expect_doc_err(deep, ERR_GRAPHQL_QUERY_EXCEED_MAX_DEPTH)
}

///|
test "contract: doc-level unknown variable -> ERR_GRAPHQL_UNKNOWN_VAR" {
  expect_doc_err(
    "query { users(limit: $nope) { id } }",
    ERR_GRAPHQL_UNKNOWN_VAR,
  )
}

///|
test "contract: directive whitelist -> ERR_GRAPHQL_UNKNOWN_DIRECTIVE" {
  expect_doc_err("query { users @meta { id } }", ERR_GRAPHQL_UNKNOWN_DIRECTIVE)
}

///|
test "contract: inline fragment stays explicitly rejected (ERR_GRAPHQL_PARSE_UNSUPPORTED_INLINE_FRAGMENT)" {
  // 上游 GraphQLDocumentParser :728-736：`... on Type` 显式拒
  expect_doc_err(
    "query { users { ... on User { id } } }",
    ERR_GRAPHQL_PARSE_UNSUPPORTED_INLINE_FRAGMENT,
  )
}

///|
test "contract: directive consumption projection @skip/@include/@Exclude (field inclusion observable)" {
  let schema = user_schema()
  match
    parse_query_doc(
      "query Q($flag: Boolean) { a: users @include(if: $flag) { id } b: users @skip(if: true) { id } c: users @Exclude { id } d: users { id } }",
    ) {
    DocOk(op) => {
      // include(if: $flag=false) → 排除；skip(if: true) → 排除；@Exclude → 排除
      let vars : Map[String, @gql.GValue] = Map([("flag", @gql.VBool(false))])
      match validate_with_vars(schema, op, Some(vars)) {
        Ok(vop) => {
          assert_eq(vop.root.length(), 1)
          assert_eq(vop.root[0].alias_name, Some("d"))
        }
        Err(errs) => fail("directive projection failed: \{errs.length()}")
      }
      // include(if: $flag=true) → 包含
      let vars_t : Map[String, @gql.GValue] = Map([("flag", @gql.VBool(true))])
      match validate_with_vars(schema, op, Some(vars_t)) {
        Ok(vop) => {
          assert_eq(vop.root.length(), 2)
          assert_eq(vop.root[0].alias_name, Some("a"))
        }
        Err(errs) => fail("directive projection failed: \{errs.length()}")
      }
    }
    DocErr(msg, pos) => fail("directive face must parse @\{pos}: \{msg}")
  }
}

///|
test "contract: argument coercion FIELD_NULL_ARG (missing + null on non-null, dotted path)" {
  // 非空缺失：嵌套路径 wrap.greet（上游 GraphQLArgumentValidator :29-110）
  match validate(greet_schema(), parse_ok("query { wrap { greet } }")) {
    Err(errs) => {
      assert_eq(errs[0].code, ERR_GRAPHQL_FIELD_NULL_ARG)
      assert_eq(errs[0].path, "wrap.greet")
      assert_true(errs[0].message.contains("missing required argument `name`"))
    }
    Ok(_) => fail("missing non-null arg must fail")
  }
  // 显式 null on non-null → 同码
  match
    validate(greet_schema(), parse_ok("query { wrap { greet(name: null) } }")) {
    Err(errs) => assert_eq(errs[0].code, ERR_GRAPHQL_FIELD_NULL_ARG)
    Ok(_) => fail("null on non-null arg must fail")
  }
  // 变量未提供 → 同码（变量面缺失投影）
  match parse_query_doc("query Q($n: String!) { wrap { greet(name: $n) } }") {
    DocOk(op) =>
      match validate_with_vars(greet_schema(), op, Some(Map([]))) {
        Err(errs) => assert_eq(errs[0].code, ERR_GRAPHQL_FIELD_NULL_ARG)
        Ok(_) => fail("missing variable value must fail")
      }
    DocErr(msg, pos) => fail("must parse @\{pos}: \{msg}")
  }
}

///|
test "contract: argument coercion FIELD_EMPTY_ARG (mandatory-empty string)" {
  match
    validate(greet_schema(), parse_ok("query { wrap { greet(name: \"\") } }")) {
    Err(errs) => {
      assert_eq(errs[0].code, ERR_GRAPHQL_FIELD_EMPTY_ARG)
      assert_eq(errs[0].path, "wrap.greet")
    }
    Ok(_) => fail("mandatory-empty arg must fail")
  }
}

///|
test "contract: response envelope locations + line_col projection (GraphQLErrorBean :23)" {
  // line_col：1-based (line, col)，换行重置
  assert_eq(line_col("query {\n  bad\n}", 9), (2, 2))
  assert_eq(line_col("abc", 0), (1, 1))
  // 求值计划错误带源偏移 → locations 投影
  let schema = greet_schema()
  match
    parse_request(schema, {
      query: "query {\n  wrap { greet }\n}",
      variables: Map([]),
      operation_name: None,
    }) {
    RequestErr(msg, pos, locs) => {
      assert_true(msg.contains(ERR_GRAPHQL_FIELD_NULL_ARG))
      let (l, c) = locs[0]
      let (el, ec) = line_col("query {\n  wrap { greet }\n}", pos)
      assert_eq(l, el)
      assert_eq(c, ec)
    }
    RequestOk(_) => fail("missing greet(name) must fail")
  }
}

///|
async test "contract: mutation serial chain completion order = document order (serial判定 :387 / thenCompose :434-438)" {
  let schema = user_schema()
  match
    validate(
      schema,
      parse_ok(
        "mutation { a: deleteUser(id: 1) b: deleteUser(id: 2) c: deleteUser(id: 3) }",
      ),
    ) {
    Ok(vop) => {
      let log : Array[String] = []
      let fetch : Fetcher = fn(key, _args) {
        log.push("start:\{key}")
        log.push("done:\{key}")
        Ok(FVal(@vae.VBool(true)))
      }
      let order : Array[String] = []
      let (data, errs) = eval_fields_serial(fetch, vop.root, None, order)
      assert_true(errs.is_empty())
      // 完成序 = 文档序（alias 响应键）
      assert_eq(order, ["a", "b", "c"])
      // 串行链形：上一字段完成后下一字段才发起（start/done 严格交替）
      assert_eq(log[0], "start:Mutation.deleteUser")
      assert_eq(log[1], "done:Mutation.deleteUser")
      assert_eq(log[2], "start:Mutation.deleteUser")
      // 响应键 = alias
      assert_true(data.get("a") is Some(_))
      assert_true(data.get("c") is Some(_))
    }
    Err(errs) => fail("mutation plan must validate: \{errs.length()}")
  }
}

///|
async test "contract: query face parallel-untouched declaration (no completion-order recording)" {
  let schema = user_schema()
  match validate(schema, parse_ok("query { users { id } }")) {
    Ok(vop) => {
      let fetch : Fetcher = fn(_key, _args) { Ok(FVal(@vae.VList([]))) }
      let (data, errs) = eval_fields(fetch, vop.root, None, None)
      assert_true(errs.is_empty())
      assert_true(data.get("users") is Some(_))
    }
    Err(errs) => fail("query plan must validate: \{errs.length()}")
  }
}

///|
async test "contract: response envelope non-null propagation + error extensions (nop-status/nop-error-code)" {
  let schema = user_schema()
  match validate(schema, parse_ok("query { user(id: 1) { id } }")) {
    Ok(vop) => {
      // user 返回 {id: null}，id 声明 Int! → 非空违规进 errors、路径 user.id
      let fetch : Fetcher = fn(key, _args) {
        match key {
          "Query.user" => Ok(FVal(@vae.VMap(Map([("id", @vae.VNull)]))))
          _ => Ok(FVal(@vae.VNull))
        }
      }
      let (data, errs) = eval_fields(fetch, vop.root, None, None)
      assert_eq(errs.length(), 1)
      // 子投影错误以父字段路径冒泡（project 面）：path = user，消息带子路径
      assert_eq(errs[0].path, "user")
      assert_true(errs[0].message.contains("user.id"))
      assert_true(errs[0].message.contains("null value on non-null field"))
      // 数据位：子字段非空违规 → 该字段 VNull（错误进 errors、路径冒泡）
      assert_true(data.get("user") is Some(@vae.VNull))
      // 错误信封：extensions nop-status/nop-error-code
      let resp = error_envelope(errs)
      assert_eq(resp.extensions.get(NOP_GRAPHQL_EXTENSION_STATUS), Some("500"))
      match resp.extensions.get(NOP_GRAPHQL_EXTENSION_ERROR_CODE) {
        Some("ERR_GRAPHQL_EXEC") => ()
        _ => fail("fallback error code expected")
      }
      // 成功信封 extensions 恒空
      let ok_resp = error_envelope([])
      assert_eq(ok_resp.extensions.length(), 0)
    }
    Err(errs) => fail("plan must validate: \{errs.length()}")
  }
}

///|
async test "contract: graphql:Query end-to-end vector (variables+fragment+alias) json-pointer case shape" {
  let schema = user_schema()
  let q = "query Q($lim: Int = 2) { u: users(limit: $lim) { id ...uf } } fragment uf on User { name }"
  let vars : Map[String, @gql.GValue] = Map([("lim", @gql.VInt(2))])
  match
    parse_request(schema, {
      query: q,
      variables: vars,
      operation_name: Some("Q"),
    }) {
    RequestOk(vop) => {
      let fetch : Fetcher = fn(key, _args) {
        match key {
          "Query.users" =>
            Ok(
              FVal(
                @vae.VList([
                  @vae.VMap(
                    Map([("id", @vae.VInt(1L)), ("name", @vae.VStr("a"))]),
                  ),
                  @vae.VMap(
                    Map([("id", @vae.VInt(2L)), ("name", @vae.VStr("b"))]),
                  ),
                ]),
              ),
            )
          _ => Ok(FMiss)
        }
      }
      let (data, errs) = eval_fields(fetch, vop.root, None, None)
      assert_true(errs.is_empty())
      let root : @vae.Value = @vae.VMap(data)
      // json-pointer 断言形（suite graphql:Query case 同构）
      match value_pointer(root, "/u/0/id") {
        Some(@vae.VInt(1L)) => ()
        _ => fail("/u/0/id pointer shape mismatch")
      }
      match value_pointer(root, "/u/1/name") {
        Some(@vae.VStr("b")) => ()
        _ => fail("/u/1/name pointer shape mismatch")
      }
      // fragment 展开字段在场 + 指针 miss 面
      assert_true(value_pointer(root, "/u/0/name") is Some(_))
      assert_true(value_pointer(root, "/u/9/id") is None)
      assert_true(value_pointer(root, "/missing") is None)
    }
    RequestErr(msg, _, _) => fail("end-to-end vector must pass: \{msg}")
  }
}
