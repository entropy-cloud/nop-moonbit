/// exec 包端到端测试：模板→渲染文本矩阵（插值/循环/条件/嵌套/转义）+
/// slot 机制 + xpl:is 动态派发 + 渲染契约换装（nop-codegen render/task 面）。

///|
fn evalr() -> &@exec.ExprEvaluator {
  let ev : @exec.XlangEvaluator = @exec.XlangEvaluator::new()
  ev
}

///|
/// 负例 helper：错误类名归一（错误面断言不引入 Result 返回面）。
fn err_class(f : () -> String raise @parse.XplError) -> String {
  try {
    let _ = f()
    "none"
  } catch {
    @parse.PEval(_) => "eval"
    @parse.PSlot(_) => "slot"
    @parse.PUnsupportedTag(_) => "unsupported"
    @parse.PSyntax(_) => "syntax"
  }
}

///|
fn err_class_render(f : () -> String raise @render.RenderError) -> String {
  try {
    let _ = f()
    "none"
  } catch {
    @render.RSyntax(_) | @render.RUnknownVar(_) => "syntax"
    @render.RUnsupported(_) => "unsupported"
  }
}

///|
fn render_text(
  tpl : String,
  entries : Array[(String, @value.Value)],
) -> String raise @parse.XplError {
  let model = @parse.parse_model_text(text=tpl)
  let engine = @exec.XplEngine::new(evaluator=evalr())
  engine.render(model~, scope=@exec.Scope::root(entries~))
}

///|
test "interpolation: ${expr} text output (raw face)" {
  assert_eq(
    render_text("<c:unit>Hello ${name}!</c:unit>", [
      ("name", @value.VStr("XPL")),
    ]),
    "Hello XPL!",
  )
}

///|
test "c:for items form: loop var + index scoping" {
  assert_eq(
    render_text(
      "<c:unit><c:for var=\"x\" index=\"i\" items=\"xs\">[${x},${i}]</c:for></c:unit>",
      [("xs", @value.VList([@value.VStr("a"), @value.VStr("b")]))],
    ),
    "[a,0][b,1]",
  )
}

///|
test "c:for begin/end/step range form (inclusive, step default 1)" {
  assert_eq(
    render_text(
      "<c:unit><c:for var=\"i\" begin=\"1\" end=\"4\">${i}</c:for></c:unit>",
      [],
    ),
    "1234",
  )
  assert_eq(
    render_text(
      "<c:unit><c:for var=\"i\" begin=\"1\" end=\"9\" step=\"2\">${i}</c:for></c:unit>",
      [],
    ),
    "13579",
  )
}

///|
test "c:for loop var shadows outer same-name var (child scope)" {
  assert_eq(
    render_text(
      "<c:unit><c:var name=\"x\" value=\"'outer'\"/><c:for var=\"x\" items=\"xs\">${x}</c:for>${x}</c:unit>",
      [("xs", @value.VList([@value.VStr("in")]))],
    ),
    "inouter",
  )
}

///|
test "c:for negative: items must be list; step must not be zero" {
  let bad_items = () => {
    render_text("<c:unit><c:for var=\"x\" items=\"n\"/></c:unit>", [
      ("n", @value.VInt(3L)),
    ])
  }
  assert_eq(err_class(bad_items), "eval")
  let zero_step = () => {
    render_text(
      "<c:unit><c:for var=\"i\" begin=\"1\" end=\"3\" step=\"0\"/></c:unit>",
      [],
    )
  }
  assert_eq(err_class(zero_step), "eval")
}

///|
test "c:if truthiness (falsy = null/empty/0/false)" {
  assert_eq(
    render_text("<c:unit><c:if test=\"n\">Y</c:if></c:unit>", [
      ("n", @value.VInt(1L)),
    ]),
    "Y",
  )
  assert_eq(
    render_text("<c:unit><c:if test=\"n\">Y</c:if>N</c:unit>", [
      ("n", @value.VInt(0L)),
    ]),
    "N",
  )
  assert_eq(
    render_text("<c:unit><c:if test=\"s\">Y</c:if>N</c:unit>", [
      ("s", @value.VStr("")),
    ]),
    "N",
  )
}

///|
test "c:choose = when arms + otherwise slot" {
  assert_eq(
    render_text(
      "<c:unit><c:choose><c:when test=\"n == 1\">one</c:when><c:when test=\"n == 2\">two</c:when><c:otherwise>many</c:otherwise></c:choose></c:unit>",
      [("n", @value.VInt(2L))],
    ),
    "two",
  )
  assert_eq(
    render_text(
      "<c:unit><c:choose><c:when test=\"n == 1\">one</c:when><c:otherwise>many</c:otherwise></c:choose></c:unit>",
      [("n", @value.VInt(7L))],
    ),
    "many",
  )
}

///|
test "c:var assignment + expression evaluation through nop-xlang::eval" {
  assert_eq(
    render_text(
      "<c:unit><c:var name=\"n\" value=\"2 + 3\"/><c:var name=\"m\" value=\"n * 4\"/>${m}</c:unit>",
      [],
    ),
    "20",
  )
}

///|
test "c:out escape default xml / escape=none / c:print raw face" {
  assert_eq(
    render_text("<c:unit><c:out value=\"v\"/></c:unit>", [
      ("v", @value.VStr("<b>&")),
    ]),
    "&lt;b&gt;&amp;",
  )
  assert_eq(
    render_text("<c:unit><c:out value=\"v\" escape=\"none\"/></c:unit>", [
      ("v", @value.VStr("<b>")),
    ]),
    "<b>",
  )
  assert_eq(
    render_text("<c:unit><c:print>${v}</c:print></c:unit>", [
      ("v", @value.VStr("<b>")),
    ]),
    "<b>",
  )
}

///|
test "c:break / c:continue control flow" {
  assert_eq(
    render_text(
      "<c:unit><c:for var=\"i\" begin=\"1\" end=\"5\">${i}<c:if test=\"i == 3\"><c:break/></c:if></c:for></c:unit>",
      [],
    ),
    "123",
  )
  assert_eq(
    render_text(
      "<c:unit><c:for var=\"i\" begin=\"1\" end=\"5\"><c:if test=\"i % 2 == 0\"><c:continue/></c:if>${i}</c:for></c:unit>",
      [],
    ),
    "135",
  )
}

///|
test "nesting matrix: for in if in for (interp/cond/loop nested)" {
  assert_eq(
    render_text(
      "<c:unit><c:for var=\"row\" items=\"rows\"><c:if test=\"row > 0\"><c:for var=\"c\" begin=\"1\" end=\"row\">${row}.${c} </c:for></c:if></c:for></c:unit>",
      [
        (
          "rows",
          @value.VList([@value.VInt(0L), @value.VInt(2L), @value.VInt(1L)]),
        ),
      ],
    ),
    "2.1 2.2 1.1 ",
  )
}

///|
test "negative: break/continue outside loop raises PEval" {
  let stray_break = () => render_text("<c:unit><c:break/></c:unit>", [])
  assert_eq(err_class(stray_break), "eval")
}

///|
test "named slot machinery: injected SlotImpl rendered at decl site with slotScope binding" {
  let model = @parse.parse_model_text(
    text="<c:unit><footer xpl:slot=\"footer\" xpl:slotScope=\"page,n\">[def]</footer></c:unit>",
  )
  let impl_body = @parse.parse_model_text(
      text="<c:unit>page=${page}#${n}</c:unit>",
    ).nodes
  let args : Map[String, @value.Value] = Map::from_array([
    ("page", @value.VStr("home")),
    ("n", @value.VInt(3L)),
  ])
  let slots : Map[String, @exec.SlotImpl] = Map::from_array([
    ("footer", { body: impl_body, args, }),
  ])
  let engine = @exec.XplEngine::new(evaluator=evalr(), slots~)
  assert_eq(engine.render(model~, scope=@exec.Scope::root()), "page=home#3")
}

///|
test "negative: missing slot implementation raises PSlot" {
  let model = @parse.parse_model_text(
    text="<c:unit><f xpl:slot=\"footer\"/></c:unit>",
  )
  let engine = @exec.XplEngine::new(evaluator=evalr())
  let missing_slot = () => engine.render(model~, scope=@exec.Scope::root())
  assert_eq(err_class(missing_slot), "slot")
}

///|
test "xpl:is dynamic tag dispatch (ATTR_XPL_IS face)" {
  // 求值标签名 c:print → 体原样直出（print 无转义面）。
  assert_eq(
    render_text(
      "<c:unit xpl:is=\"'c:print'\"><c:out value=\"v\" escape=\"none\"/></c:unit>",
      [("v", @value.VStr("<b>"))],
    ),
    "<b>",
  )
  // 求值到未知标签 → 显式 XplError。
  let bad_is = () => {
    render_text(
      "<c:unit><c:out xpl:is=\"'c:foreach'\" value=\"v\"/></c:unit>",
      [],
    )
  }
  assert_eq(err_class(bad_is), "unsupported")
}

///|
test "xpl:ignoreTag verbatim output with attribute template evaluation" {
  assert_eq(
    render_text(
      "<c:unit><div xpl:ignoreTag=\"\" class=\"box-${k}\" data-n=\"${n}\">t</div></c:unit>",
      [("k", @value.VStr("red")), ("n", @value.VInt(2L))],
    ),
    "<div class=\"box-red\" data-n=\"2\">t</div>",
  )
}

///|
test "renderer contract swap: XplRenderer implements TemplateRenderer (orphan impl)" {
  let r : @exec.XplRenderer = @exec.XplRenderer::new(evaluator=evalr())
  let scope : Map[String, @value.Value] = Map::from_array([
    ("name", @value.VStr("codegen")),
    ("n", @value.VInt(3L)),
  ])
  let text = @render.TemplateRenderer::render(
    r,
    tpl="<c:unit>hi ${name} x${n}</c:unit>",
    scope~,
  ) catch {
    e => fail("render failed: " + (e : Error).to_string())
  }
  assert_eq(text, "hi codegen x3")
}

///|
test "renderer error mapping: unknown tag → RUnsupported / bad xml → RSyntax" {
  let r : @exec.XplRenderer = @exec.XplRenderer::new(evaluator=evalr())
  let bad = () => {
    @render.TemplateRenderer::render(r, tpl="<foo/>", scope=Map::from_array([]))
  }
  assert_eq(err_class_render(bad), "unsupported")
  let unclosed = () => {
    @render.TemplateRenderer::render(
      r,
      tpl="<c:unit>",
      scope=Map::from_array([]),
    )
  }
  assert_eq(err_class_render(unclosed), "syntax")
}
