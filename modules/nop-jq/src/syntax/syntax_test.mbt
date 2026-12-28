// nop-jq syntax 包黑盒测试：封闭文法解析矩阵 + 错误/降级路径（真实 jq 查询形态，无虚构语义）。

///|
fn ok_parse(q : String) -> Bool raise {
  let _ = @syntax.parse(q)
  true
}

///|
fn is_parse_error(q : String) -> Bool {
  let _ = @syntax.parse(q) catch {
    @syntax.EParse(..) => return true
    _ => return false
  }
  false
}

///|
test "INV-Q2 字面量与恒等：. / null / true / false / 数字（整数+小数）/ 字符串转义" {
  assert_true(ok_parse("."))
  assert_true(ok_parse("null"))
  assert_true(ok_parse("true"))
  assert_true(ok_parse("false"))
  assert_true(ok_parse("42"))
  assert_true(ok_parse("-3"))
  assert_true(ok_parse("1.5"))
  assert_true(ok_parse("2.5e2"))
  assert_true(ok_parse("\"a\\n\\t\\u0041\\\"\\\\\""))
}

///|
test "INV-Q3 字段访问矩阵：.foo / .foo? / .\"foo\" / 链式" {
  match @syntax.parse(".user.name") {
    @syntax.NField(@syntax.NField(@syntax.NIdentity, n1), n2) => {
      assert_eq(n1, "user")
      assert_eq(n2, "name")
    }
    _ => assert_true(false)
  }
  // .foo? = NOptional(NField(...))
  match @syntax.parse(".foo?") {
    @syntax.NOptional(@syntax.NField(@syntax.NIdentity, n)) =>
      assert_eq(n, "foo")
    _ => assert_true(false)
  }
  // ."foo-bar" 引号字段
  match @syntax.parse(".\"foo-bar\"") {
    @syntax.NField(@syntax.NIdentity, n) => assert_eq(n, "foo-bar")
    _ => assert_true(false)
  }
  // 后缀字段：map(.x)
  assert_true(ok_parse("map(.x)"))
}

///|
test "INV-Q3 索引/迭代/切片 AST 形" {
  match @syntax.parse(".[]") {
    @syntax.NIterate(@syntax.NIdentity) => assert_true(true)
    _ => assert_true(false)
  }
  match @syntax.parse(".[0]") {
    @syntax.NIndex(@syntax.NIdentity, @syntax.NLiteral(@value.VInt(0L))) =>
      assert_true(true)
    _ => assert_true(false)
  }
  match @syntax.parse(".[1:3]") {
    @syntax.NSlice(
      @syntax.NIdentity,
      Some(@syntax.NLiteral(@value.VInt(1L))),
      Some(@syntax.NLiteral(@value.VInt(3L))),
    ) => assert_true(true)
    _ => assert_true(false)
  }
  // 开放端切片
  assert_true(ok_parse(".[2:]"))
  assert_true(ok_parse(".[:2]"))
  // 迭代后管道
  assert_true(ok_parse(".[] | .x"))
}

///|
test "INV-Q3 优先级：pipe < comma < // < or < and < 比较 < +- < */ " {
  match @syntax.parse("1,2 | .+1") {
    @syntax.NPipe(@syntax.NComma(_, _), @syntax.NBinop(@syntax.BAdd, _, _)) =>
      assert_true(true)
    _ => assert_true(false)
  }
  // 乘法优先于加法
  match @syntax.parse("1 + 2 * 3") {
    @syntax.NBinop(
      @syntax.BAdd,
      @syntax.NLiteral(@value.VInt(1L)),
      @syntax.NBinop(@syntax.BMul, _, _),
    ) => assert_true(true)
    _ => assert_true(false)
  }
  // // 右结合
  match @syntax.parse("a // b // c") {
    @syntax.NAlt(
      @syntax.NCall("a", _),
      @syntax.NAlt(@syntax.NCall("b", _), @syntax.NCall("c", _)),
    ) => assert_true(true)
    _ => assert_true(false)
  }
  // or/and
  assert_true(ok_parse("true and false or true"))
  // 括号覆盖
  match @syntax.parse("(1 + 2) * 3") {
    @syntax.NBinop(@syntax.BMul, @syntax.NBinop(@syntax.BAdd, _, _), _) =>
      assert_true(true)
    _ => assert_true(false)
  }
}

///|
test "INV-Q3 对象构造五形：{k:v} / {\"k\":v} / {$x} / {(e):v} / {(e)}" {
  match @syntax.parse("{\"a\": 1}") {
    @syntax.NObject(entries) => {
      assert_eq(entries.length(), 1)
      match entries[0] {
        @syntax.OKey(k, @syntax.NLiteral(@value.VInt(1L))) => assert_eq(k, "a")
        _ => assert_true(false)
      }
    }
    _ => assert_true(false)
  }
  match @syntax.parse("{k: .v}") {
    @syntax.NObject(entries) =>
      match entries[0] {
        @syntax.OKey("k", _) => assert_true(true)
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
  match @syntax.parse("{$x}") {
    @syntax.NObject(entries) =>
      match entries[0] {
        @syntax.OVar("x") => assert_true(true)
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
  match @syntax.parse("{(.k): .v}") {
    @syntax.NObject(entries) =>
      match entries[0] {
        @syntax.OExprKey(_, Some(_)) => assert_true(true)
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
  match @syntax.parse("{(.k)}") {
    @syntax.NObject(entries) =>
      match entries[0] {
        @syntax.OExprKey(_, None) => assert_true(true)
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
  // 空对象与多键
  match @syntax.parse("{}") {
    @syntax.NObject(entries) => assert_eq(entries.length(), 0)
    _ => assert_true(false)
  }
  assert_true(ok_parse("{\"a\": 1, $x, (.k): 2}"))
}

///|
test "INV-Q3 if-elif-else-end / else 缺省" {
  assert_true(ok_parse("if . < 0 then \"n\" else \"p\" end"))
  assert_true(
    ok_parse("if . > 0 then \"a\" elif . < 0 then \"b\" else \"z\" end"),
  )
  // else 缺省 → NIf(branches, None)
  match @syntax.parse("if . then \"y\" end") {
    @syntax.NIf(_, None) => assert_true(true)
    _ => assert_true(false)
  }
}

///|
test "INV-Q3 reduce / foreach（含 extract）/ as 绑定 / def" {
  match @syntax.parse("reduce .[] as $x (0; . + $x)") {
    @syntax.NReduce(
      @syntax.NIterate(@syntax.NIdentity),
      v,
      @syntax.NLiteral(@value.VInt(0L)),
      _,
    ) => {
      assert_eq(v, "x")
      assert_true(true)
    }
    _ => assert_true(false)
  }
  assert_true(ok_parse("foreach .[] as $x (0; . + $x)"))
  assert_true(ok_parse("foreach .[] as $x (0; . + $x; [$x, .])"))
  match @syntax.parse("1 as $x | $x + 1") {
    @syntax.NAsBind(_, name, _) => {
      assert_eq(name, "x")
      assert_true(true)
    }
    _ => assert_true(false)
  }
  match @syntax.parse("def f: . + 1; f") {
    @syntax.NDef(name, params, _, @syntax.NCall("f", _)) => {
      assert_eq(name, "f")
      assert_eq(params.length(), 0)
    }
    _ => assert_true(false)
  }
  match @syntax.parse("def g($a): $a * 2; g(3)") {
    @syntax.NDef(_, params, _, @syntax.NCall("g", args)) => {
      assert_eq(params, ["a"])
      assert_eq(args.length(), 1)
    }
    _ => assert_true(false)
  }
}

///|
test "INV-Q3 调用与多参（; 分隔）/ 一元负号 / 后缀 ?" {
  assert_true(ok_parse("select(. > 1)"))
  assert_true(ok_parse("has(\"a\")"))
  assert_true(ok_parse("range(1; 5)"))
  assert_true(ok_parse("join(\",\")"))
  match @syntax.parse("-.a") {
    @syntax.NNeg(@syntax.NField(@syntax.NIdentity, "a")) => assert_true(true)
    _ => assert_true(false)
  }
  assert_true(ok_parse(".[]?"))
  assert_true(ok_parse("[.[] | select(. > 1)]"))
}

///|
test "INV-Q3 错误路径：未闭合括号/花括号、坏 token、意外结尾" {
  assert_true(is_parse_error("("))
  assert_true(is_parse_error("[1, 2"))
  assert_true(is_parse_error("{\"a\": 1"))
  assert_true(is_parse_error("1 +"))
  assert_true(is_parse_error(".foo bar)"))
  assert_true(is_parse_error("\"unterminated"))
  assert_true(is_parse_error("if . then 1"))
}

///|
test "INV-Q3 降级面显式拒绝：try/..、@format、插值、as 解构、赋值、#" {
  // 注释：jq `#` 注释合法
  assert_true(ok_parse("1 + 2 # comment"))
  assert_true(is_parse_error("try error catch ."))
  assert_true(is_parse_error(".."))
  assert_true(is_parse_error("@base64"))
  assert_true(is_parse_error("\"a\\(1)\""))
  assert_true(is_parse_error(".[$a, $b] as [$x] | $x"))
  assert_true(is_parse_error(".a = 1"))
  assert_true(is_parse_error(".a |= 2"))
}
