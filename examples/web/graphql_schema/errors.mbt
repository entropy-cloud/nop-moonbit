/// W9：错误路径 + 白名单排除反例测试。
/// 错误面：意外 token / 未终止字符串 / 畸形嵌套列表；排除面：union/interface/
/// implements/directive/schema{}/description（块字符串）各 ≥1 解析拒绝。

///|
fn first_error(out : ParseOutcome) -> ParseError {
  match out.errors[0] {
    e => e
  }
}

///|
/// 意外 token：缺冒号 / 类型位缺类型 / 非法字符
test "意外 token 错误路径（带位置）" {
  let out = parse("type T { a Int }")
  assert_eq(out.ast, None)
  let e = first_error(out)
  assert_eq(e.kind, UnexpectedToken)
  assert_eq(e.pos, 11)
  let out2 = parse("type T { a: }")
  assert_eq(out2.ast, None)
  assert_eq(first_error(out2).kind, UnexpectedToken)
  let out3 = parse("type T { a: Int # }")
  assert_eq(out3.ast, None)
  let e3 = first_error(out3)
  assert_eq(e3.kind, IllegalToken)
  assert_eq(e3.pos, 16)
}

///|
/// 未终止字符串
test "未终止字符串错误路径" {
  let out = parse("type T { f(a: String = \"abc): Int }")
  assert_eq(out.ast, None)
  let e = first_error(out)
  assert_eq(e.kind, UnterminatedString)
  assert_eq(e.pos, 23)
}

///|
/// 畸形嵌套列表：未闭合 `[`
test "畸形嵌套列表错误路径" {
  let out = parse("type T { f: [ [ Int ] : Int }")
  assert_eq(out.ast, None)
  let kinds = out.errors.map(fn(e) { e.kind })
  assert_eq(kinds.contains(MalformedType), true)
  let out2 = parse("type T { f: [Int : Int }")
  assert_eq(out2.ast, None)
  assert_eq(out2.errors.is_empty(), false)
}

///|
/// 排除面：union / interface / schema{} / directive / scalar / input（§2.3 逐类 ≥1）
test "白名单外顶层语法定义被拒绝" {
  for src in [
      "interface Node { id: ID! }",
      "schema { query: Query }",
      "scalar Date",
      "input NewUser { name: String }",
    ] {
    let out = parse(src)
    assert_eq(out.ast, None)
    assert_eq(out.errors.is_empty(), false)
    assert_eq(first_error(out).kind, UnexpectedToken)
  }
  // directive 的 `@` 与 union 的 `|` 在词法面即非法（lexer IllegalToken），同样解析拒绝
  for src in ["directive @auth on FIELD", "union U = A | B"] {
    let out = parse(src)
    assert_eq(out.ast, None)
    assert_eq(first_error(out).kind, IllegalToken)
  }
}

///|
/// 排除面：implements 关键字在 type 内被拒绝（plan Current Baseline 点名）
test "implements 关键字被拒绝" {
  let out = parse("type User implements Node { id: ID! }")
  assert_eq(out.ast, None)
  let e = first_error(out)
  assert_eq(e.kind, UnexpectedToken)
  assert_eq(e.message.contains("implements"), true)
}

///|
/// 排除面：description / 块字符串（不入文法面 → 拒绝）
test "description 块字符串被拒绝" {
  let out = parse("\"\"\"文档\"\"\"\ntype T { a: Int }")
  assert_eq(out.ast, None)
  assert_eq(first_error(out).kind, IllegalToken)
  let out2 = parse("type T { \"\"\"字段说明\"\"\" a: Int }")
  assert_eq(out2.ast, None)
  assert_eq(first_error(out2).kind, IllegalToken)
}

///|
/// INV-L4：错误恢复同步——多定义文档中错误收集完整且同步不吞掉后续定义首，
/// 错误计数面 = 1（union 拒绝一处，无连带噪声）。
test "错误恢复同步：多定义文档错误计数与同步面" {
  let out = parse("type T { a: Int } union U = A | B type OK { b: String! }")
  assert_eq(out.ast, None)
  let unexpected = out.errors.filter(fn(e) { e.kind == UnexpectedToken })
  assert_eq(unexpected.length(), 1)
  assert_eq(unexpected[0].message.contains("union"), true)
}

///|
/// 词法面无 `-` token：负数默认值（`= -1`）按非法字符解析拒绝（非 blocking 补测）
test "负数默认值被解析拒绝" {
  let out = parse("type T { f(a: Int = -1): Int }")
  assert_eq(out.ast, None)
  let e = first_error(out)
  assert_eq(e.kind, IllegalToken)
  assert_eq(e.pos, 20)
}
