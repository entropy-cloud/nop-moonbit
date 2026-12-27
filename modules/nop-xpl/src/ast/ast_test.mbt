/// ast 包测试：内置标签面钉定 / XplTagName 拆分 / 模型节点四面。

///|
test "INV-A1 内置标签面钉定（Draft Review 约束③：11 内置 + when/otherwise 臂面）" {
  let builtins = [
    "c:unit", "c:for", "c:if", "c:choose", "c:when", "c:otherwise", "c:var", "c:out",
    "c:print", "c:break", "c:continue",
  ]
  for t in builtins {
    assert_true(@ast.is_builtin_tag(t))
  }
  // 上游编译器注册但非本期执行面（InternalTagCompilers 其余族）→ false。
  assert_false(@ast.is_builtin_tag("c:foreach"))
  assert_false(@ast.is_builtin_tag("c:script"))
  assert_false(@ast.is_builtin_tag("c:while"))
  assert_false(@ast.is_builtin_tag("c:try"))
  assert_false(@ast.is_builtin_tag("macro:var"))
  assert_false(@ast.is_builtin_tag("ui:button"))
}

///|
test "XplTagName 拆分面（XplTagName.parse 投影：空 namespace → default）" {
  assert_eq(@ast.parse_tag_name("c:for"), ("c", "for"))
  assert_eq(@ast.parse_tag_name("unit"), ("default", "unit"))
}

///|
test "XplNode 四面构造（text/interp/tag/verbatim 属性模板段）" {
  let model = @ast.XplModel::of([
    @ast.NText("a"),
    @ast.NInterp(@xlang.EVar("x")),
    @ast.NTag(@ast.TBreak),
    @ast.NVerbatim({
      tag: "div",
      attrs: [("class", [@ast.AText("box"), @ast.AExpr(@xlang.EVar("k"))])],
      body: [],
    }),
  ])
  assert_eq(model.nodes.length(), 4)
  match model.nodes[3] {
    @ast.NVerbatim(v) => {
      assert_eq(v.tag, "div")
      assert_eq(v.attrs.length(), 1)
      assert_eq(v.attrs[0].1.length(), 2)
    }
    _ => fail("expected NVerbatim")
  }
}

///|
test "c:for 六属性面任务树（var/items/index/begin/end/step）" {
  let f : @ast.ForTask = {
    var_: "x",
    index: Some("i"),
    items: Some(@xlang.EVar("xs")),
    begin: None,
    end: None,
    step: None,
    body: [],
  }
  match @ast.NTag(@ast.TFor(f)) {
    @ast.NTag(@ast.TFor(f2)) => {
      assert_eq(f2.var_, "x")
      assert_eq(f2.index, Some("i"))
      assert_true(f2.items is Some(_))
      assert_true(f2.begin is None)
    }
    _ => fail("expected TFor")
  }
}
