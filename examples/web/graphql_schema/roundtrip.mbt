/// W9：round-trip 测试（≥3，含嵌套非空列表）。
/// 等价性定义：print(doc) 重 parse 后 Eq 相等（AST 无 span，直接 Eq）。

///|
fn roundtrip_ok(src : String) -> Bool raise Error {
  let out = parse(src)
  assert_eq(out.errors, [])
  let doc = match out.ast {
    Some(d) => d
    None => fail("expected AST")
  }
  let printed = print_document(doc)
  let out2 = parse(printed)
  assert_eq(out2.errors, [])
  match out2.ast {
    Some(d2) => d2 == doc
    None => false
  }
}

///|
test "round-trip：单 type 带默认值参数" {
  assert_eq(
    roundtrip_ok(
      "type Query { user(id: ID!, active: Boolean = true): [User!]! }",
    ),
    true,
  )
}

///|
test "round-trip：嵌套非空列表类型" {
  assert_eq(roundtrip_ok("type T { m: [ [ Int! ]! ]! }"), true)
}

///|
test "round-trip：type + enum 混合文档" {
  assert_eq(
    roundtrip_ok("enum Role { ADMIN USER } type User { id: ID! role: Role }"),
    true,
  )
}

///|
test "round-trip：多 field 多 argument 完整 schema" {
  assert_eq(
    roundtrip_ok(
      "type Query { users(limit: Int = 10, q: String = \"\", order: Sort = DESC): [User] posts: [Post!]! }",
    ),
    true,
  )
}

///|
/// 审计 round 1 blocking 回归：含转义字符的字符串默认值——printer 须按文法
/// 转义集重转义（\" \\ \n \t），否则重 parse None
test "round-trip：转义字符字符串默认值" {
  assert_eq(
    roundtrip_ok("type T { f(c: String = \"a\\nb \\\"q\\\" \\\\z\"): Int }"),
    true,
  )
}

///|
test "round-trip：转义字符串默认值重 parse 值恒等" {
  let out = parse("type T { f(c: String = \"a\\nb\"): Int }")
  assert_eq(out.errors, [])
  let doc = match out.ast {
    Some(d) => d
    None => fail("expected AST")
  }
  match doc.defs[0] {
    DType(t) => assert_eq(t.fields[0].args[0].default, Some(VString("a\nb")))
    _ => fail("expected type def")
  }
  let printed = print_document(doc)
  let out2 = parse(printed)
  assert_eq(out2.errors, [])
  match out2.ast {
    Some(d2) => assert_eq(d2, doc)
    None => fail("re-parse failed: \{printed}")
  }
}
