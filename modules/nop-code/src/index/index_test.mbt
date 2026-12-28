///|
// index 包测试：真实 XLang 表达式文本（nop-xpl 解析复用 + 调用层回退）→
// A2 封闭索引模型的精确符号/引用/边集断言。

///|
test "INV-I1 多单元调用链 a→b→c：单元/符号/引用/边精确集" {
  let b = @index.IndexBuilder::new()
  b.add_unit_text("a", "b(x + 1)")
  b.add_unit_text("b", "c(2, true)")
  b.add_unit_text("c", "n + 1")
  let idx = b.finish()
  assert_eq(idx.units, [{ unit_id: "a", }, { unit_id: "b", }, { unit_id: "c", }])
  assert_eq(idx.symbols, [
    { id: "s0", kind: @index.SymbolKind::Unit, name: "a", unit_id: "a", },
    { id: "s1", kind: @index.SymbolKind::CallTarget, name: "b", unit_id: "a", },
    { id: "s2", kind: @index.SymbolKind::Variable, name: "x", unit_id: "a", },
    { id: "s3", kind: @index.SymbolKind::Unit, name: "b", unit_id: "b", },
    { id: "s4", kind: @index.SymbolKind::CallTarget, name: "c", unit_id: "b", },
    { id: "s5", kind: @index.SymbolKind::Unit, name: "c", unit_id: "c", },
    { id: "s6", kind: @index.SymbolKind::Variable, name: "n", unit_id: "c", },
  ])
  assert_eq(idx.refs, [
    {
      kind: @index.SymbolKind::Variable,
      name: "x",
      unit_id: "a",
      resolved: true,
    },
    {
      kind: @index.SymbolKind::Variable,
      name: "n",
      unit_id: "c",
      resolved: true,
    },
  ])
  assert_eq(idx.call_edges, [
    { caller_unit: "a", callee_name: "b", resolved: true, },
    { caller_unit: "b", callee_name: "c", resolved: true, },
  ])
  assert_true(idx.has_unit("b"))
  assert_false(idx.has_unit("z"))
}

///|
test "INV-I1 成员链 + 变量引用：EMember→Member ref（恒未解析）、EVar→Variable ref" {
  let b = @index.IndexBuilder::new()
  b.add_unit_text("m", "user.profile.name")
  let idx = b.finish()
  assert_eq(idx.symbols, [
    { id: "s0", kind: @index.SymbolKind::Unit, name: "m", unit_id: "m", },
    { id: "s1", kind: @index.SymbolKind::Variable, name: "user", unit_id: "m", },
    {
      id: "s2",
      kind: @index.SymbolKind::Member,
      name: "profile",
      unit_id: "m",
    },
    { id: "s3", kind: @index.SymbolKind::Member, name: "name", unit_id: "m", },
  ])
  assert_eq(idx.refs, [
    {
      kind: @index.SymbolKind::Variable,
      name: "user",
      unit_id: "m",
      resolved: true,
    },
    {
      kind: @index.SymbolKind::Member,
      name: "profile",
      unit_id: "m",
      resolved: false,
    },
    {
      kind: @index.SymbolKind::Member,
      name: "name",
      unit_id: "m",
      resolved: false,
    },
  ])
  assert_eq(idx.call_edges, [])
}

///|
test "INV-I1 字面量/逻辑/三元/合并构造子：零符号产生，递归覆盖" {
  let b = @index.IndexBuilder::new()
  b.add_unit_text("l", "flag ? a ?? b : !(x > 1) && (y <= 2 || z == \"s\")")
  let idx = b.finish()
  // 符号 = @index.Unit + 自由变量 a/b/x/y/z（字面量不产生符号）
  let names : Array[String] = []
  for s in idx.symbols {
    if s.kind == @index.SymbolKind::Variable {
      names.push(s.name)
    }
  }
  assert_eq(names, ["flag", "a", "b", "x", "y", "z"])
  assert_eq(idx.call_edges, [])
  // 全部变量引用 resolved=true（Expr 无绑定构造 → 自由变量面）
  for r in idx.refs {
    assert_true(r.resolved)
  }
}

///|
test "INV-I2 调用层回退适配器：嵌套调用/多参/字符串参/成员链调用" {
  // 纯委托（无调用点）与 nop-xpl 直解一致
  assert_eq(
    @index.parse_call_expr("1 + 2"),
    @xlang.EBin("+", @xlang.ENum("1"), @xlang.ENum("2")),
  )
  // 基本调用
  assert_eq(
    @index.parse_call_expr("b(1)"),
    @xlang.ECall("b", [@xlang.ENum("1")]),
  )
  assert_eq(@index.parse_call_expr("b()"), @xlang.ECall("b", []))
  // 调用点嵌于运算符表达式（改写 → xpl 解析 → 回填）
  assert_eq(
    @index.parse_call_expr("f(x + 1) * 2"),
    @xlang.EBin(
      "*",
      @xlang.ECall("f", [@xlang.EBin("+", @xlang.EVar("x"), @xlang.ENum("1"))]),
      @xlang.ENum("2"),
    ),
  )
  // 嵌套调用参数
  assert_eq(
    @index.parse_call_expr("f(g(1), 2)"),
    @xlang.ECall("f", [@xlang.ECall("g", [@xlang.ENum("1")]), @xlang.ENum("2")]),
  )
  // 字符串参数（引号内逗号/括号不误切）
  assert_eq(
    @index.parse_call_expr("greet(\"hi(x)\")"),
    @xlang.ECall("greet", [@xlang.EStr("hi(x)")]),
  )
  // 成员链调用 → callee_name = 完整点链（单元匹配按全名）
  assert_eq(@index.parse_call_expr("a.b()"), @xlang.ECall("a.b", []))
  // 参数表达式仍含成员链
  assert_eq(
    @index.parse_call_expr("send(u.email)"),
    @xlang.ECall("send", [@xlang.EMember(@xlang.EVar("u"), "email", false)]),
  )
}

///|
test "INV-I3 EDuplicateUnit：重复单元 id fail-loud" {
  let b = @index.IndexBuilder::new()
  b.add_expr("a", @xlang.EVar("x"))
  let r = Ok(b.add_expr("a", @xlang.EVar("y"))) catch { e => Err(e) }
  match r {
    Err(@index.CodeError::EDuplicateUnit("a")) => ()
    _ => abort("expected EDuplicateUnit(a)")
  }
}

///|
test "INV-I2 未知 callee：resolved=false 边（可调用面闭）" {
  let b = @index.IndexBuilder::new()
  b.add_unit_text("u", "ghost()")
  b.add_unit_text("v", "1")
  let idx = b.finish()
  assert_eq(idx.call_edges, [
    { caller_unit: "u", callee_name: "ghost", resolved: false, },
  ])
}
