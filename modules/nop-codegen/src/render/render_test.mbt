///|
/// INV-R1/R2 语义钉定测试矩阵：{{var}} 直出 / 未知变量宽松+strict /
/// each 嵌套遮蔽 / if falsy 定义 / `{{` 转义 / 语法面 fail-loud /
/// 非标量 unsupported（Draft Review 约束②逐项）。

///|
fn scope_of(pairs : Array[(String, @value.Value)]) -> Map[String, @value.Value] {
  Map::from_array(pairs)
}

///|
fn render_ok(tpl~ : String, scope~ : Map[String, @value.Value]) -> String raise {
  @render.TemplateRenderer::render(@render.MinimalRenderer::new(), tpl~, scope~)
}

///|
fn render_strict(
  tpl~ : String,
  scope~ : Map[String, @value.Value],
) -> String raise {
  @render.TemplateRenderer::render(
    @render.MinimalRenderer::new(strict=true),
    tpl~,
    scope~,
  )
}

///|
test "INV-R1 {{var}} 直出无转义（约束①）" {
  let out = render_ok(
    tpl="hello {{name}}!",
    scope=scope_of([("name", @value.VStr("<b>&x"))]),
  )
  inspect(out, content="hello <b>&x!")
}

///|
test "INV-R1 未知变量 = 空串宽松缺省（约束④）" {
  let out = render_ok(tpl="a{{missing}}b", scope=scope_of([]))
  inspect(out, content="ab")
}

///|
test "INV-R1 strict 模式未知变量 raise RUnknownVar（约束④）" {
  let result = try {
    let _ = render_strict(tpl="a{{missing}}b", scope=scope_of([]))
    "no-raise"
  } catch {
    e =>
      match e {
        @render.RenderError::RUnknownVar(name) => "unknown:" + name
        _ => "other"
      }
  }
  inspect(result, content="unknown:missing")
}

///|
test "INV-R1 known VNull = 已知变量，strict 亦空串" {
  let out = render_strict(tpl="a{{x}}b", scope=scope_of([("x", @value.VNull)]))
  inspect(out, content="ab")
}

///|
test "INV-R1 if falsy 五族：None/空串/空列表/0/false（约束③）" {
  let cases : Array[(@value.Value, String)] = [
    (@value.VNull, "else"),
    (@value.VStr(""), "else"),
    (@value.VList([]), "else"),
    (@value.VInt(0L), "else"),
    (@value.VBool(false), "else"),
    (@value.VStr("x"), "then"),
    (@value.VStr(" "), "then"),
    (@value.VInt(1L), "then"),
    (@value.VBool(true), "then"),
    (@value.VList([@value.VNull]), "then"),
    (@value.VMap(Map::from_array([])), "then"),
  ]
  for (v, want) in cases {
    let out = render_ok(
      tpl="{{#if x}}then{{else}}else{{/if}}",
      scope=scope_of([("x", v)]),
    )
    if out != want {
      abort("falsy case failed: " + want)
    }
  }
  let n = cases.length()
  inspect(n, content="11")
}

///|
test "INV-R1 小数零 falsy、非零小数 truthy（约束③ 0 面）" {
  let f = render_ok(
    tpl="{{#if x}}then{{else}}else{{/if}}",
    scope=scope_of([("x", @value.VDec({ unscaled: 0L, scale: 2, }))]),
  )
  let t = render_ok(
    tpl="{{#if x}}then{{else}}else{{/if}}",
    scope=scope_of([("x", @value.VDec({ unscaled: 5L, scale: 1, }))]),
  )
  inspect(f + "/" + t, content="else/then")
}

///|
test "INV-R1 if 无 else 分支 falsy 输出空" {
  let out = render_ok(
    tpl="a{{#if x}}T{{/if}}b",
    scope=scope_of([("x", @value.VBool(false))]),
  )
  inspect(out, content="ab")
}

///|
test "INV-R2 each 基本迭代 + 元素标量" {
  let out = render_ok(
    tpl="{{#each xs}}[{{xs}}]{{/each}}",
    scope=scope_of([("xs", @value.VList([@value.VInt(1L), @value.VInt(2L)]))]),
  )
  inspect(out, content="[1][2]")
}

///|
test "INV-R2 each 内层遮蔽外层同名变量（约束②）" {
  let tpl = "{{name}}:{{#each fields}}{{name}}={{type}};{{/each}}"
  let fields = @value.VList([
    @value.VMap(
      Map::from_array([
        ("name", @value.VStr("id")),
        ("type", @value.VStr("String")),
      ]),
    ),
    @value.VMap(
      Map::from_array([
        ("name", @value.VStr("age")),
        ("type", @value.VStr("Int")),
      ]),
    ),
  ])
  let out = render_ok(
    tpl~,
    scope=scope_of([("name", @value.VStr("User")), ("fields", fields)]),
  )
  inspect(out, content="User:id=String;age=Int;")
}

///|
test "INV-R2 嵌套 each + 双层遮蔽（约束②嵌套）" {
  // 外层元素为 VMap{ name, subs: VList }；内外都用 `name` 作循环变量 →
  // 内层 each 将元素绑定回同名变量，验证遮蔽链：内层读到的 name = 内层元素。
  let tpl = "{{#each row}}{{#each cell}}{{name}}({{name}}){{/each}}{{/each}}"
  let cell_a = @value.VMap(
    Map::from_array([("name", @value.VStr("a")), ("cell", @value.VList([]))]),
  )
  let cell_b = @value.VMap(
    Map::from_array([("name", @value.VStr("b")), ("cell", @value.VList([]))]),
  )
  let row = @value.VList([
    @value.VMap(
      Map::from_array([
        ("name", @value.VStr("row1")),
        ("cell", @value.VList([cell_a, cell_b])),
      ]),
    ),
  ])
  let out = render_ok(tpl~, scope=scope_of([("row", row)]))
  inspect(out, content="a(a)b(b)")
}

///|
test "INV-R2 each over VNull = 零次迭代（宽松）" {
  let out = render_ok(
    tpl="x{{#each xs}}Y{{/each}}z",
    scope=scope_of([("xs", @value.VNull)]),
  )
  inspect(out, content="xz")
}

///|
test "INV-R2 each over 标量 = RUnsupported" {
  let result = try {
    let _ = render_ok(
      tpl="{{#each xs}}Y{{/each}}",
      scope=scope_of([("xs", @value.VInt(1L))]),
    )
    "no-raise"
  } catch {
    e =>
      match e {
        @render.RenderError::RUnsupported(_) => "unsupported"
        _ => "other"
      }
  }
  inspect(result, content="unsupported")
}

///|
test "INV-R2 each unknown 变量 strict raise（约束④）" {
  let result = try {
    let _ = render_strict(tpl="{{#each xs}}Y{{/each}}", scope=scope_of([]))
    "no-raise"
  } catch {
    e =>
      match e {
        @render.RenderError::RUnknownVar(name) => "unknown:" + name
        _ => "other"
      }
  }
  inspect(result, content="unknown:xs")
}

///|
test "INV-R1 `\\{{` 转义输出字面 `{{`（约束⑤）" {
  let out = render_ok(
    tpl="\\{{name}} {{name}}",
    scope=scope_of([("name", @value.VStr("N"))]),
  )
  inspect(out, content="{{name}} N")
}

///|
test "INV-R1 未闭合标签 RSyntax fail-loud" {
  let result = try {
    let _ = render_ok(
      tpl="a{{name",
      scope=scope_of([("name", @value.VStr("N"))]),
    )
    "no-raise"
  } catch {
    e =>
      match e {
        @render.RenderError::RSyntax(_) => "syntax"
        _ => "other"
      }
  }
  inspect(result, content="syntax")
}

///|
test "INV-R1 缺失闭块标签 RSyntax fail-loud" {
  let result = try {
    let _ = render_ok(
      tpl="{{#if x}}T",
      scope=scope_of([("x", @value.VBool(true))]),
    )
    "no-raise"
  } catch {
    e =>
      match e {
        @render.RenderError::RSyntax(_) => "syntax"
        _ => "other"
      }
  }
  inspect(result, content="syntax")
}

///|
test "INV-R1 非标量变量直出 = RUnsupported" {
  let result = try {
    let _ = render_ok(tpl="{{xs}}", scope=scope_of([("xs", @value.VList([]))]))
    "no-raise"
  } catch {
    e =>
      match e {
        @render.RenderError::RUnsupported(_) => "unsupported"
        _ => "other"
      }
  }
  inspect(result, content="unsupported")
}

///|
test "INV-R1 if/each 同模板混合 + 同类嵌套深度计数" {
  let tpl = "{{#if xs}}{{#each xs}}*{{xs}}{{/each}}{{/if}}"
  let out = render_ok(
    tpl~,
    scope=scope_of([("xs", @value.VList([@value.VStr("a"), @value.VStr("b")]))]),
  )
  let out_empty = render_ok(tpl~, scope=scope_of([("xs", @value.VList([]))]))
  inspect(out + "/" + out_empty, content="*a*b/")
}

///|
/// INV-R1 契约可换装：stub renderer 走同一 trait 面。
enum StubEchoRenderer {
  StubEchoRenderer
}

///|
pub impl @render.TemplateRenderer for StubEchoRenderer with fn render(
  self,
  tpl~ : String,
  scope~ : Map[String, @value.Value],
) -> String raise @render.RenderError {
  let _ = self
  let _ = scope
  "echo:" + tpl
}

///|
test "INV-R1 契约可换装：stub renderer 走同一 trait 面" {
  let out = @render.TemplateRenderer::render(
    StubEchoRenderer,
    tpl="t",
    scope=scope_of([]),
  )
  inspect(out, content="echo:t")
}
