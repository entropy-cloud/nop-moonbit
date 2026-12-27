// segment 包测试：钉定语法面正/负例逐项（绑定约束①②④）+ 融合优化。

///|
fn segs_of(expr : String) -> Array[@segment.Segment] raise @segment.ParseIssue {
  @segment.optimize(@segment.parse(expr))
}

///|
fn catch_parse(expr : String) -> @segment.ParseIssue? {
  try {
    let _ = @segment.parse(expr)
    None
  } catch {
    issue => Some(issue)
  }
}

///|
fn filter_of(expr : String) -> @segment.Filter raise @segment.ParseIssue {
  match segs_of(expr)[1] {
    @segment.FilterPredicate(inner) => inner
    _ => abort("expected filter segment")
  }
}

///|
test "INV-J1 语法面：$ 根 + .prop + .a.b 融合（绑定约束④）" {
  assert_eq(segs_of("$"), [@segment.Root])
  assert_eq(segs_of("$.a"), [@segment.Root, @segment.Property("a")])
  // 连续 2 个 @segment.Property → @segment.FusedProperty
  assert_eq(segs_of("$.a.b"), [
    @segment.Root,
    @segment.FusedProperty(["a", "b"]),
  ])
  assert_eq(segs_of("$.a.b.c.d"), [
    @segment.Root,
    @segment.FusedProperty(["a", "b", "c", "d"]),
  ])
  // 非 @segment.Property 段打断融合：单 @segment.Property 保持原样
  assert_eq(segs_of("$.a[0].c"), [
    @segment.Root,
    @segment.Property("a"),
    @segment.ArrayIndex(0, true),
    @segment.Property("c"),
  ])
}

///|
test "INV-J1 语法面：下标/负索引/冒号切片（绑定约束①）" {
  assert_eq(segs_of("$[0]"), [@segment.Root, @segment.ArrayIndex(0, true)])
  assert_eq(segs_of("$[-1]"), [@segment.Root, @segment.ArrayIndex(-1, true)])
  assert_eq(segs_of("$.a[-3]"), [
    @segment.Root,
    @segment.Property("a"),
    @segment.ArrayIndex(-3, true),
  ])
  // 冒号切片：闭端 / 开放端（end_open=true）/ 负端
  assert_eq(segs_of("$[1:3]"), [@segment.Root, @segment.RangeSlice(1, 3, false)])
  assert_eq(segs_of("$[1:]"), [@segment.Root, @segment.RangeSlice(1, 0, true)])
  assert_eq(segs_of("$[:-1]"), [
    @segment.Root,
    @segment.RangeSlice(0, -1, false),
  ])
  assert_eq(segs_of("$[-2:-1]"), [
    @segment.Root,
    @segment.RangeSlice(-2, -1, false),
  ])
  assert_eq(segs_of("$.items[0:2].x"), [
    @segment.Root,
    @segment.Property("items"),
    @segment.RangeSlice(0, 2, false),
    @segment.Property("x"),
  ])
}

///|
test "INV-J1 语法面：通配四形（.*、[*]、[]、.[]）" {
  assert_eq(segs_of("$.*"), [@segment.Root, @segment.WildCard])
  assert_eq(segs_of("$[*]"), [@segment.Root, @segment.WildCard])
  // 空括号 = 数组迭代器（上游实态）
  assert_eq(segs_of("$[]"), [@segment.Root, @segment.WildCard])
  // 绑定约束②：`.[]` = 通配（上游报错，钉定偏差）
  assert_eq(segs_of("$.[]"), [@segment.Root, @segment.WildCard])
  assert_eq(segs_of("$.a[*]"), [
    @segment.Root,
    @segment.Property("a"),
    @segment.WildCard,
  ])
}

///|
test "INV-J1 语法面：属性三形（['a']、[\"a\"]、裸 [a]）+ 转义" {
  assert_eq(segs_of("$['a']"), [@segment.Root, @segment.Property("a")])
  assert_eq(segs_of("$[\"a-b\"]"), [@segment.Root, @segment.Property("a-b")])
  // 绑定约束②：裸 [a] 可用（上游 readPropertyName 缺 `]` 终止符，钉定偏差）
  assert_eq(segs_of("$[bare_name]"), [
    @segment.Root,
    @segment.Property("bare_name"),
  ])
  assert_eq(segs_of("$['it\\'s']"), [@segment.Root, @segment.Property("it's")])
  assert_eq(segs_of("$[\"q\\\"x\"]"), [@segment.Root, @segment.Property("q\"x")])
}

///|
test "INV-J1 语法面：深扫三形（..name、..[...]、..* / ..）（绑定约束②）" {
  assert_eq(segs_of("$..name"), [@segment.Root, @segment.DeepScan(Some("name"))])
  assert_eq(segs_of("$..['a b']"), [
    @segment.Root,
    @segment.DeepScan(Some("a b")),
  ])
  assert_eq(segs_of("$..[bare]"), [
    @segment.Root,
    @segment.DeepScan(Some("bare")),
  ])
  assert_eq(segs_of("$..[*]"), [@segment.Root, @segment.DeepScan(None)])
  // `..*` = scan-all（上游读字面名 "*"，钉定偏差）
  assert_eq(segs_of("$..*"), [@segment.Root, @segment.DeepScan(None)])
  // 尾随 `..` = scan-all（上游 parseDeepScan 实态）
  assert_eq(segs_of("$.."), [@segment.Root, @segment.DeepScan(None)])
  // 深扫可出现在中段
  assert_eq(segs_of("$.a..name[0]"), [
    @segment.Root,
    @segment.Property("a"),
    @segment.DeepScan(Some("name")),
    @segment.ArrayIndex(0, true),
  ])
}

///|
fn mk_cmp(
  prop : String,
  op : @segment.CmpOp,
  v : @segment.FilterValue,
) -> @segment.Filter {
  @segment.FCmp(prop, op, v)
}

///|
test "INV-J2 谓词语法：比较 op 七面 + 单 = 视同 ==" {
  assert_eq(
    filter_of("$[?(@.x == 'v')]"),
    mk_cmp("x", @segment.CEq, @segment.FStr("v")),
  )
  // 单 `=` 视同 `==`（上游实态）
  assert_eq(
    filter_of("$[?(@.x = 3)]"),
    mk_cmp("x", @segment.CEq, @segment.FNum(3.0)),
  )
  assert_eq(
    filter_of("$[?(@.x != 'v')]"),
    mk_cmp("x", @segment.CNe, @segment.FStr("v")),
  )
  assert_eq(
    filter_of("$[?(@.n < 1.5)]"),
    mk_cmp("n", @segment.CLt, @segment.FNum(1.5)),
  )
  assert_eq(
    filter_of("$[?(@.n <= 2)]"),
    mk_cmp("n", @segment.CLe, @segment.FNum(2.0)),
  )
  assert_eq(
    filter_of("$[?(@.n > 0)]"),
    mk_cmp("n", @segment.CGt, @segment.FNum(0.0)),
  )
  assert_eq(
    filter_of("$[?(@.n >= -7)]"),
    mk_cmp("n", @segment.CGe, @segment.FNum(-7.0)),
  )
  // 负小数
  assert_eq(
    filter_of("$[?(@.n = -0.5)]"),
    mk_cmp("n", @segment.CEq, @segment.FNum(-0.5)),
  )
}

///|
test "INV-J2 谓词语法：正则 =~（子集）+ 逻辑 && || 左结合" {
  assert_eq(filter_of("$[?(@.s =~ 'ab')]"), @segment.FRegex("s", "ab"))
  assert_eq(filter_of("$[?(@.s =~ '^ab')]"), @segment.FRegex("s", "^ab"))
  assert_eq(filter_of("$[?(@.s =~ 'ab$')]"), @segment.FRegex("s", "ab$"))
  // &&
  assert_eq(
    filter_of("$[?(@.a = 1 && @.b = 'x')]"),
    @segment.FLogic(
      mk_cmp("a", @segment.CEq, @segment.FNum(1.0)),
      @segment.LAnd,
      mk_cmp("b", @segment.CEq, @segment.FStr("x")),
    ),
  )
  // ||
  assert_eq(
    filter_of("$[?(@.a = 1 || @.b = 2)]"),
    @segment.FLogic(
      mk_cmp("a", @segment.CEq, @segment.FNum(1.0)),
      @segment.LOr,
      mk_cmp("b", @segment.CEq, @segment.FNum(2.0)),
    ),
  )
  // 左结合：(a && b) || c
  match filter_of("$[?(@.a = 1 && @.b = 2 || @.c = 3)]") {
    @segment.FLogic(@segment.FLogic(_, @segment.LAnd, _), @segment.LOr, _) => ()
    _ => abort("expected left-assoc logic tree")
  }
}

///|
test "INV-J2 谓词语法：过滤内空格容忍" {
  assert_eq(
    filter_of("$[?( @.x   ==   'v' )]"),
    @segment.FCmp("x", @segment.CEq, @segment.FStr("v")),
  )
}

///|
test "INV-J2 负例：语法错误带位置" {
  // 缺 $ → @segment.PSyntax 位置 0
  assert_eq(
    catch_parse("a.b"),
    Some(@segment.PSyntax("expected '$' root, found 'a'", 0)),
  )
  // 空路径
  assert_eq(
    catch_parse(""),
    Some(@segment.PSyntax("empty path: expected '$'", 0)),
  )
  // '...' 拒绝（上游保真）
  match catch_parse("$...a") {
    Some(@segment.PSyntax(_, pos)) => assert_eq(pos, 3)
    _ => abort("expected PSyntax for '...'")
  }
  // 未终止字符串
  match catch_parse("$['abc") {
    Some(@segment.PSyntax("unterminated string", _)) => ()
    _ => abort("expected unterminated string")
  }
  // 缺 ]
  match catch_parse("$['abc'") {
    Some(@segment.PSyntax(msg, _)) => assert_true(msg.contains("]"))
    _ => abort("expected missing ]")
  }
  // 意外字符（'.' 后 EOF → 空属性名；' ' 非 $ 首字符 → unexpected character）
  match catch_parse("$ x") {
    Some(@segment.PSyntax("unexpected character: ' '", _)) => ()
    _ => abort("expected unexpected character")
  }
  match catch_parse("$.") {
    Some(@segment.PSyntax("expected property name", _)) => ()
    _ => abort("expected empty property name")
  }
  // read_int 缺数字
  match catch_parse("$[-]") {
    Some(@segment.PSyntax("expected integer", _)) => ()
    _ => abort("expected integer error")
  }
  // 谓词未闭合
  match catch_parse("$[?(@.x = 1") {
    Some(@segment.PSyntax(_, _)) => ()
    _ => abort("expected unclosed filter error")
  }
  // 谓词意外 op
  match catch_parse("$[?(@.x ! 1)]") {
    Some(@segment.PSyntax(msg, _)) => assert_true(msg.contains("operator"))
    _ => abort("expected unexpected operator")
  }
}

///|
test "INV-J2 负例：裸 @ 拒绝（绑定约束②）" {
  match catch_parse("$[?(@ = 1)]") {
    Some(@segment.PSyntax(msg, _)) => assert_true(msg.contains("'.'"))
    _ => abort("expected bare @ rejection")
  }
  match catch_parse("$[?(@ == 1)]") {
    Some(@segment.PSyntax(_, _)) => ()
    _ => abort("expected bare @ rejection (==)")
  }
}

///|
test "INV-J2 降级面：bool/null 过滤值 → @segment.PUnsupported（绑定约束②）" {
  match catch_parse("$[?(@.x == true)]") {
    Some(@segment.PUnsupported(msg, _)) =>
      assert_true(msg.contains("bool/null degraded"))
    _ => abort("expected @segment.PUnsupported for bool value")
  }
  match catch_parse("$[?(@.x == null)]") {
    Some(@segment.PUnsupported(_, _)) => ()
    _ => abort("expected PUnsupported for null value")
  }
  // 谓词值缺失
  match catch_parse("$[?(@.x ==)]") {
    Some(@segment.PUnsupported(_, _)) => ()
    _ => abort("expected PUnsupported for missing value")
  }
}

///|
test "INV-J2 降级面：正则元字符 → @segment.PUnsupported（regex 引擎降级声明）" {
  match catch_parse("$[?(@.s =~ 'a.*')]") {
    Some(@segment.PUnsupported(msg, _)) => assert_true(msg.contains("degraded"))
    _ => abort("expected @segment.PUnsupported for .* pattern")
  }
  match catch_parse("$[?(@.s =~ '(a|b)')]") {
    Some(@segment.PUnsupported(_, _)) => ()
    _ => abort("expected PUnsupported for alternation pattern")
  }
  match catch_parse("$[?(@.s =~ 'a^b')]") {
    Some(@segment.PUnsupported(_, _)) => ()
    _ => abort("expected PUnsupported for internal ^")
  }
}

///|
test "INV-J3 融合优化：flush 时机与单 @segment.Property 不融合" {
  // 空序列
  assert_eq(@segment.optimize([]), [])
  // 纯 @segment.Property 序列
  assert_eq(@segment.optimize([@segment.Property("a")]), [
    @segment.Property("a"),
  ])
  assert_eq(
    @segment.optimize([@segment.Property("a"), @segment.Property("b")]),
    [@segment.FusedProperty(["a", "b"])],
  )
  // 非 @segment.Property 打断
  assert_eq(
    @segment.optimize([
      @segment.Property("a"),
      @segment.WildCard,
      @segment.Property("b"),
      @segment.Property("c"),
    ]),
    [
      @segment.Property("a"),
      @segment.WildCard,
      @segment.FusedProperty(["b", "c"]),
    ],
  )
  // @segment.parse+@segment.optimize 集成：无连续 @segment.Property 时逐段保留
  assert_eq(segs_of("$.a[*].b..c"), [
    @segment.Root,
    @segment.Property("a"),
    @segment.WildCard,
    @segment.Property("b"),
    @segment.DeepScan(Some("c")),
  ])
}
