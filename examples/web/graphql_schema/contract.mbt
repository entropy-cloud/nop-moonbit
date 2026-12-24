/// W9：契约验收测试——文法产生式正例（每条 ≥2）。
/// 产生式面：type 定义 / enum 定义 / field（含 args）/ argument（含默认值）/
/// 类型包装（Named / NonNull / List / 嵌套非空列表）/ 默认值字面量六类。

///|
/// 解析并断言零错误，返回 AST
fn parse_ok(src : String) -> GDocument raise Error {
  let out = parse(src)
  assert_eq(out.errors, [])
  match out.ast {
    Some(d) => d
    None => fail("expected AST")
  }
}

///|
/// ① type 定义：最小 + 多 field + Query 根约定
test "type 定义正例（最小 / 多 field / Query 根约定）" {
  let d = parse_ok("type Point { x: Int y: Int }")
  assert_eq(
    d,
    { defs: [
        DType(
          { name: "Point", fields: [
              { name: "x", args: [], field_type: TNamed("Int") },
              { name: "y", args: [], field_type: TNamed("Int") },
            ] },
        ),
      ] },
  )
  let q = parse_ok("type Query { user(id: String!): User }")
  match q.defs[0] {
    DType(t) => {
      assert_eq(t.name, "Query")
      assert_eq(t.fields.length(), 1)
      assert_eq(t.fields[0].args.length(), 1)
    }
    _ => fail("expected type def")
  }
}

///|
/// ② enum 定义：单值 + 多值（含逗号分隔变体）
test "enum 定义正例" {
  let d = parse_ok("enum Color { RED }")
  assert_eq(d, { defs: [DEnum({ name: "Color", values: ["RED"] })] })
  let s = parse_ok("enum Status { ACTIVE, INACTIVE PENDING }")
  match s.defs[0] {
    DEnum(e) => assert_eq(e.values, ["ACTIVE", "INACTIVE", "PENDING"])
    _ => fail("expected enum def")
  }
}

///|
/// ③ field：带参数 + 不带参数；多 argument
test "field 正例（含 argument 列表）" {
  let d = parse_ok("type Q { a: Int b(x: Int, y: String): Bool! }")
  match d.defs[0] {
    DType(t) => {
      assert_eq(t.fields.length(), 2)
      assert_eq(t.fields[1].name, "b")
      assert_eq(t.fields[1].args.length(), 2)
      assert_eq(t.fields[1].field_type, TNonNull(TNamed("Bool")))
    }
    _ => fail("expected type def")
  }
  let d2 = parse_ok("type Q { c: String }")
  match d2.defs[0] {
    DType(t) => assert_eq(t.fields[0].args.length(), 0)
    _ => fail("expected type def")
  }
}

///|
/// ④ 类型包装四态：Named / NonNull / List / 嵌套非空列表 `[ [ T! ]! ]!`
test "类型包装正例（Named/NonNull/List/嵌套）" {
  let d = parse_ok("type T { a: Int b: Int! c: [Int] d: [ [ Int! ]! ]! }")
  match d.defs[0] {
    DType(t) => {
      assert_eq(t.fields[0].field_type, TNamed("Int"))
      assert_eq(t.fields[1].field_type, TNonNull(TNamed("Int")))
      assert_eq(t.fields[2].field_type, TList(TNamed("Int")))
      assert_eq(
        t.fields[3].field_type,
        TNonNull(TList(TNonNull(TList(TNonNull(TNamed("Int")))))),
      )
    }
    _ => fail("expected type def")
  }
  let d2 = parse_ok("type T { e: [String!] }")
  match d2.defs[0] {
    DType(t) => assert_eq(t.fields[0].field_type, TList(TNonNull(TNamed("String"))))
    _ => fail("expected type def")
  }
}

///|
/// ⑤ argument 默认值字面量六类：Int/Float/String/bool/null/enum 值
test "默认值字面量正例（六类全覆盖）" {
  let d = parse_ok(
    "type T { f(a: Int = 1, b: Float = 2.5, c: String = \"hi\", d: Boolean = true, e: Color = RED, g: Int = null): Int }",
  )
  match d.defs[0] {
    DType(t) => {
      let args = t.fields[0].args
      assert_eq(args[0].default, Some(VInt(1)))
      assert_eq(args[1].default, Some(VFloat(2.5)))
      assert_eq(args[2].default, Some(VString("hi")))
      assert_eq(args[3].default, Some(VBool(true)))
      assert_eq(args[4].default, Some(VEnum("RED")))
      assert_eq(args[5].default, Some(VNull))
    }
    _ => fail("expected type def")
  }
  let d2 = parse_ok("type T { f(x: Boolean = false): Int }")
  match d2.defs[0] {
    DType(t) => assert_eq(t.fields[0].args[0].default, Some(VBool(false)))
    _ => fail("expected type def")
  }
}

///|
/// ⑥ 混合文档：type + enum 并存；标量引用面（内建五标量 + 对象类型）
test "混合文档正例" {
  let d = parse_ok("enum Role { ADMIN USER } type User { id: ID! name: String role: Role }")
  assert_eq(d.defs.length(), 2)
  let d2 = parse_ok("type A { x: Float } type B { y: [A!]! }")
  assert_eq(d2.defs.length(), 2)
}
