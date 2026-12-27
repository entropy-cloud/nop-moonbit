/// parse 包测试：逐内置标签正面 + 未知标签负例 + 插值扫描 + 属性模板 +
/// xlib 声明面 + 表达式子集解析。

///|
/// 负例 helpers（错误类名归一，避免 Result 返回面 lint）。
fn err_class_model(t : String) -> String {
  try {
    let _ = @parse.parse_model_text(text=t)
    "none"
  } catch {
    @parse.PSyntax(_) => "syntax"
    @parse.PUnsupportedTag(_) => "unsupported"
    _ => "other"
  }
}

///|
fn err_class_expr(s : String) -> String {
  try {
    let _ = @parse.parse_expr_text(s)
    "none"
  } catch {
    @parse.PSyntax(_) => "syntax"
    _ => "other"
  }
}

///|
fn err_class_xlib(t : String) -> String {
  try {
    let _ = @parse.parse_xlib_text(text=t)
    "none"
  } catch {
    @parse.PSyntax(_) => "syntax"
    _ => "other"
  }
}

///|
/// 未知标签 → 显式 XplError::PUnsupportedTag（Draft Review 约束③）。
test "negative: unknown tag raises PUnsupportedTag" {
  assert_eq(err_class_model("<foo/>"), "unsupported")
}

///|
test "negative: c:foreach does not exist upstream (review constraint 1)" {
  assert_eq(
    err_class_model("<c:foreach var=\"x\" items=\"xs\"/>"),
    "unsupported",
  )
}

///|
test "c:unit body flatten + text/interp segments" {
  let m = @parse.parse_model_text(text="<c:unit>a${x}b</c:unit>")
  assert_eq(m.nodes.length(), 3)
  match m.nodes[0] {
    @ast.NText(s) => assert_eq(s, "a")
    _ => fail("expected NText")
  }
  match m.nodes[1] {
    @ast.NInterp(e) => assert_eq(e, @xlang.EVar("x"))
    _ => fail("expected NInterp")
  }
}

///|
test "interpolation escape decision table: ${'$'}{x} = literal ${x}" {
  let segs = @parse.parse_text_segments("${'$'}{x}")
  assert_eq(segs.length(), 2)
  match segs[0] {
    @ast.NInterp(e) => assert_eq(e, @xlang.EStr("$"))
    _ => fail("expected interpolation of '$'")
  }
  match segs[1] {
    @ast.NText(s) => assert_eq(s, "{x}")
    _ => fail("expected literal text {x}")
  }
}

///|
test "negative: unclosed interpolation raises PSyntax" {
  assert_eq(err_class_model("<c:unit>${x</c:unit>"), "syntax")
}

///|
test "c:for items form (var/index attrs)" {
  let m = @parse.parse_model_text(
    text="<c:for var=\"x\" index=\"i\" items=\"xs\">${x}</c:for>",
  )
  match m.nodes[0] {
    @ast.NTag(@ast.TFor(f)) => {
      assert_eq(f.var_, "x")
      assert_eq(f.index, Some("i"))
      assert_true(f.items is Some(_))
      assert_true(f.begin is None && f.end is None)
      assert_eq(f.body.length(), 1)
    }
    _ => fail("expected TFor")
  }
}

///|
test "c:for begin/end/step range form" {
  let m = @parse.parse_model_text(
    text="<c:for var=\"i\" begin=\"1\" end=\"9\" step=\"2\"/>",
  )
  match m.nodes[0] {
    @ast.NTag(@ast.TFor(f)) => {
      assert_true(f.items is None)
      assert_true(f.begin is Some(_) && f.end is Some(_) && f.step is Some(_))
    }
    _ => fail("expected TFor")
  }
}

///|
test "negative: c:for items + begin/end conflict (ForTagCompiler face)" {
  assert_eq(
    err_class_model("<c:for var=\"x\" items=\"xs\" begin=\"1\" end=\"2\"/>"),
    "syntax",
  )
}

///|
test "negative: c:for unknown attr / missing var (checkArgNames face)" {
  assert_eq(
    err_class_model("<c:for var=\"x\" items=\"xs\" foo=\"1\"/>"),
    "syntax",
  )
  assert_eq(err_class_model("<c:for items=\"xs\"/>"), "syntax")
}

///|
test "c:if + c:var parse" {
  let m = @parse.parse_model_text(
    text="<c:if test=\"n > 0\"><c:var name=\"k\" value=\"n * 2\"/></c:if>",
  )
  match m.nodes[0] {
    @ast.NTag(@ast.TIf(cond, _)) =>
      assert_eq(cond, @xlang.EBin(">", @xlang.EVar("n"), @xlang.ENum("0")))
    _ => fail("expected TIf")
  }
}

///|
test "c:choose = when children + otherwise slot (review constraint 2)" {
  let m = @parse.parse_model_text(
    text="<c:choose><c:when test=\"a\">A</c:when><c:otherwise>O</c:otherwise></c:choose>",
  )
  match m.nodes[0] {
    @ast.NTag(@ast.TChoose(whens, otherwise)) => {
      assert_eq(whens.length(), 1)
      assert_eq(whens[0].cond, @xlang.EVar("a"))
      assert_true(otherwise is Some(_))
    }
    _ => fail("expected TChoose")
  }
}

///|
test "negative: c:choose without when / duplicate otherwise" {
  assert_eq(
    err_class_model("<c:choose><c:otherwise>x</c:otherwise></c:choose>"),
    "syntax",
  )
  assert_eq(
    err_class_model(
      "<c:choose><c:when test=\"a\">A</c:when><c:otherwise>1</c:otherwise><c:otherwise>2</c:otherwise></c:choose>",
    ),
    "syntax",
  )
}

///|
test "c:out value/body + escape default xml" {
  let m = @parse.parse_model_text(text="<c:out value=\"x\"/>")
  match m.nodes[0] {
    @ast.NTag(@ast.TOut(o)) => {
      assert_true(o.value is Some(_))
      assert_true(o.body is None)
      assert_eq(o.escape, @ast.EXml)
    }
    _ => fail("expected TOut")
  }
  let m2 = @parse.parse_model_text(text="<c:out escape=\"none\">body</c:out>")
  match m2.nodes[0] {
    @ast.NTag(@ast.TOut(o)) => {
      assert_eq(o.escape, @ast.ENone)
      assert_true(o.body is Some(_))
    }
    _ => fail("expected TOut")
  }
}

///|
test "negative: c:out value + children (ERR_XPL_OUT_TAG_NOT_ALLOW_CHILD)" {
  assert_eq(err_class_model("<c:out value=\"x\">y</c:out>"), "syntax")
}

///|
test "c:print / c:break / c:continue parse" {
  let m = @parse.parse_model_text(
    text="<c:unit><c:print>t</c:print><c:break/><c:continue/></c:unit>",
  )
  assert_eq(m.nodes.length(), 3)
  match m.nodes[0] {
    @ast.NTag(@ast.TPrint(_)) => ()
    _ => fail("expected TPrint")
  }
  match m.nodes[1] {
    @ast.NTag(@ast.TBreak) => ()
    _ => fail("expected TBreak")
  }
  match m.nodes[2] {
    @ast.NTag(@ast.TContinue) => ()
    _ => fail("expected TContinue")
  }
}

///|
test "xpl:slot + xpl:slotScope declaration face" {
  let m = @parse.parse_model_text(
    text="<c:unit><buttons xpl:slot=\"footer\" xpl:slotScope=\"a,b\"/></c:unit>",
  )
  match m.nodes[0] {
    @ast.NTag(@ast.TSlotDecl(d)) => {
      assert_eq(d.name, "footer")
      assert_eq(d.scope_vars, ["a", "b"])
    }
    _ => fail("expected TSlotDecl")
  }
}

///|
test "xpl:is dynamic tag attribute (ATTR_XPL_IS, XplCompiler:186 face)" {
  let m = @parse.parse_model_text(
    text="<c:unit><c:out xpl:is=\"'c:print'\" value=\"v\"/></c:unit>",
  )
  match m.nodes[0] {
    @ast.NTag(@ast.TDynamic(expr, _)) => assert_eq(expr, @xlang.EStr("c:print"))
    _ => fail("expected TDynamic")
  }
}

///|
test "xpl:ignoreTag verbatim + attribute template" {
  let m = @parse.parse_model_text(
    text="<c:unit><div xpl:ignoreTag=\"\" class=\"pre{k}post\">t</div></c:unit>",
  )
  match m.nodes[0] {
    @ast.NVerbatim(v) => {
      assert_eq(v.tag, "div")
      assert_eq(v.attrs.length(), 1)
      assert_eq(v.attrs[0].1.length(), 3)
      assert_eq(v.body.length(), 1)
    }
    _ => fail("expected NVerbatim")
  }
}

///|
test "attribute template scanning (parseAttrTemplateExpr same-source face)" {
  let segs = @parse.parse_attr_template("pre{n}mid{m + 1}post")
  assert_eq(segs.length(), 5)
  match segs[1] {
    @ast.AExpr(e) => assert_eq(e, @xlang.EVar("n"))
    _ => fail("expected AExpr")
  }
  match segs[3] {
    @ast.AExpr(e) =>
      assert_eq(e, @xlang.EBin("+", @xlang.EVar("m"), @xlang.ENum("1")))
    _ => fail("expected AExpr")
  }
}

///|
test "xlib declaration parsing (faces only, implementations injected)" {
  let lib = @parse.parse_xlib_text(
    text="<lib><tag name=\"ui:button\"><attr name=\"label\" mandatory=\"true\"/><attr name=\"size\" default=\"10\"/><slot name=\"content\" mandatory=\"false\" slotScope=\"row, col\"/></tag></lib>",
  )
  let tag = match lib.tags.get("ui:button") {
    Some(t) => t
    None => fail("tag missing")
  }
  assert_eq(tag.attrs.length(), 2)
  assert_eq(tag.attrs[0].name, "label")
  assert_true(tag.attrs[0].mandatory)
  assert_eq(tag.attrs[1].default_value, Some("10"))
  assert_eq(tag.slots.length(), 1)
  assert_eq(tag.slots[0].scope_vars, ["row", "col"])
}

///|
test "negative: xlib unknown element raises PSyntax" {
  assert_eq(err_class_xlib("<lib><widget name=\"w\"/></lib>"), "syntax")
}

///|
test "expression subset: precedence / ternary / member chain / string escape" {
  assert_eq(
    @parse.parse_expr_text("1 + 2 * 3"),
    @xlang.EBin(
      "+",
      @xlang.ENum("1"),
      @xlang.EBin("*", @xlang.ENum("2"), @xlang.ENum("3")),
    ),
  )
  assert_eq(
    @parse.parse_expr_text("a.b.c"),
    @xlang.EMember(@xlang.EMember(@xlang.EVar("a"), "b", false), "c", false),
  )
  assert_eq(
    @parse.parse_expr_text("x > 0 ? 'pos' : \"neg\""),
    @xlang.ETernary(
      @xlang.EBin(">", @xlang.EVar("x"), @xlang.ENum("0")),
      @xlang.EStr("pos"),
      @xlang.EStr("neg"),
    ),
  )
  assert_eq(@parse.parse_expr_text("'it\\'s'"), @xlang.EStr("it's"))
  assert_eq(
    @parse.parse_expr_text("a and b or c"),
    @xlang.ELog(
      "||",
      @xlang.ELog("&&", @xlang.EVar("a"), @xlang.EVar("b")),
      @xlang.EVar("c"),
    ),
  )
  assert_eq(
    @parse.parse_expr_text("(1 + 2) * 3 == 9"),
    @xlang.EBin(
      "==",
      @xlang.EBin(
        "*",
        @xlang.EBin("+", @xlang.ENum("1"), @xlang.ENum("2")),
        @xlang.ENum("3"),
      ),
      @xlang.ENum("9"),
    ),
  )
  assert_eq(
    @parse.parse_expr_text("null ?? true"),
    @xlang.ECoalesce(@xlang.ENull, @xlang.EBool(true)),
  )
}

///|
test "negative: expression trailing input raises PSyntax" {
  assert_eq(err_class_expr("1 +"), "syntax")
}
