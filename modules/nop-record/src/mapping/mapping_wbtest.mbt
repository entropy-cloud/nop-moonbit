///|
/// Raising-block capture (moonc removed `try?`): run a raising closure and
/// yield the error if any.
fn attempt(f : () -> Unit raise MappingError) -> MappingError? {
  try {
    f()
    None
  } catch {
    e => Some(e)
  }
}
/// INV-X1~X8 测试（黑盒）：字段 apply 向量（from 拷贝 / alias 命名 / valueExpr
/// 与 computeExpr 注入求值器 / when 过滤 / ignoreWhenEmpty / mandatory /
/// defaultValue / varName 上下文写 / 子映射宿主 fail-closed / prop-path）+
/// StdDataType.convert 矩阵 + peek-match DSL 解析（GET/==/and/or/not/括号/
/// wildcard/hex）+ 文本缓冲 checker + 错误路径（mandatory/convert/parse/
/// sub-mapping）。

///|
fn const_eval(v : @m.Value) -> EvalFn {
  { call: fn(_scope, _value) { v }, }
}

///|
test "X1 apply: from copy + name target set" {
  let source : Map[String, @m.Value] = Map([
    ("a", @m.VInt(1L)),
    ("n", @m.VMap(Map([("b", @m.VString("deep"))]))),
  ])
  let target : Map[String, @m.Value] = Map([])
  let ctx : Map[String, @m.Value] = Map([])
  let f = { ..FieldMapping::new("out"), from: Some("a"), }
  f.apply_field(source, target, ctx)
  assert_eq(target.get("out"), Some(@m.VInt(1L)))
  // prop path descent
  let f2 = { ..FieldMapping::new("deep"), from: Some("n.b"), }
  f2.apply_field(source, target, ctx)
  assert_eq(target.get("deep"), Some(@m.VString("deep")))
  // absent from + no default -> @m.VNull
  let f3 = { ..FieldMapping::new("none"), from: Some("zzz"), }
  f3.apply_field(source, target, ctx)
  assert_eq(target.get("none"), Some(@m.VNull))
}

///|
test "X2 apply: alias naming writes every alias" {
  let source : Map[String, @m.Value] = Map([("a", @m.VString("v"))])
  let target : Map[String, @m.Value] = Map([])
  let f = {
    ..FieldMapping::new("out"),
    from: Some("a"),
    aliases: ["alias1", "alias2"],
  }
  f.apply_field(source, target, Map([]))
  assert_eq(target.get("out"), Some(@m.VString("v")))
  assert_eq(target.get("alias1"), Some(@m.VString("v")))
  assert_eq(target.get("alias2"), Some(@m.VString("v")))
}

///|
test "X3 apply: valueExpr + computeExpr via injected evaluator" {
  let source : Map[String, @m.Value] = Map([("a", @m.VInt(2L))])
  let target : Map[String, @m.Value] = Map([])
  // valueExpr doubles the from-value (injected closure = xlang evaluator face)
  let double = {
    call: fn(_scope, value : @m.Value) {
      match value {
        @m.VInt(n) => @m.VInt(n * 2L)
        _ => value
      }
    },
  }
  let f = {
    ..FieldMapping::new("doubled"),
    from: Some("a"),
    value_expr: Some(double),
  }
  f.apply_field(source, target, Map([]))
  assert_eq(target.get("doubled"), Some(@m.VInt(4L)))
  // computeExpr ignores from and computes from scope
  let compute = const_eval(@m.VString("computed"))
  let f2 = {
    ..FieldMapping::new("c"),
    from: Some("a"),
    compute_expr: Some(compute),
  }
  f2.apply_field(source, target, Map([]))
  assert_eq(target.get("c"), Some(@m.VString("computed")))
  // valueMapper applied after valueExpr
  let upper = {
    map_fn: fn(value : @m.Value) {
      match value {
        @m.VString(s) => @m.VString(s.to_upper())
        _ => value
      }
    },
  }
  let source3 : Map[String, @m.Value] = Map([("a", @m.VString("ab"))])
  let f3 = {
    ..FieldMapping::new("m"),
    from: Some("a"),
    value_mapper: Some(upper),
  }
  f3.apply_field(source3, target, Map([]))
  assert_eq(target.get("m"), Some(@m.VString("AB")))
}

///|
test "X4 apply: when guard skips field" {
  let source : Map[String, @m.Value] = Map([("a", @m.VInt(1L))])
  let target : Map[String, @m.Value] = Map([])
  let truthy = const_eval(@m.VBool(true))
  let falsy = const_eval(@m.VBool(false))
  let f_on = { ..FieldMapping::new("on"), from: Some("a"), when: Some(truthy), }
  f_on.apply_field(source, target, Map([]))
  assert_eq(target.get("on"), Some(@m.VInt(1L)))
  let f_off = {
    ..FieldMapping::new("off"),
    from: Some("a"),
    when: Some(falsy),
  }
  f_off.apply_field(source, target, Map([]))
  assert_eq(target.get("off"), None)
  // itemFilterExpr projection
  let keep_odd = {
    call: fn(_scope, value : @m.Value) {
      match value {
        @m.VInt(n) => @m.VBool(n % 2L == 1L)
        _ => @m.VBool(false)
      }
    },
  }
  let fm = { ..FieldMapping::new("f"), item_filter_expr: Some(keep_odd), }
  let kept = fm.filter_items([@m.VInt(1L), @m.VInt(2L), @m.VInt(3L)])
  assert_eq(kept, [@m.VInt(1L), @m.VInt(3L)])
  // no filter -> passthrough
  let fm2 = FieldMapping::new("f")
  assert_eq(fm2.filter_items([@m.VNull]), [@m.VNull])
}

///|
test "X5 apply: guards — ignoreWhenEmpty / mandatory / defaultValue / varName" {
  let empty_source : Map[String, @m.Value] = Map([("e", @m.VString(""))])
  let target : Map[String, @m.Value] = Map([])
  // ignoreWhenEmpty skips empty values
  let f = {
    ..FieldMapping::new("skip"),
    from: Some("e"),
    ignore_when_empty: true,
  }
  f.apply_field(empty_source, target, Map([]))
  assert_eq(target.get("skip"), None)
  // mandatory raises on empty
  let fm = { ..FieldMapping::new("req"), from: Some("e"), mandatory: true, }
  match
    attempt(fn() raise MappingError {
      fm.apply_field(empty_source, Map([]), Map([]))
    }) {
    Some(MappingError::EFieldMandatory(name)) => assert_eq(name, "req")
    _ => assert_false(true)
  }
  // defaultValue fills the gap
  let fd = {
    ..FieldMapping::new("d"),
    from: Some("e"),
    default_value: Some(@m.VInt(0L)),
  }
  fd.apply_field(empty_source, target, Map([]))
  assert_eq(target.get("d"), Some(@m.VInt(0L)))
  // varName routes to ctx instead of target
  let fv = {
    ..FieldMapping::new("v"),
    from: Some("e"),
    var_name: Some("varx"),
  }
  let ctx : Map[String, @m.Value] = Map([])
  fv.apply_field(empty_source, Map([]), ctx)
  assert_eq(ctx.get("varx"), Some(@m.VString("")))
  assert_eq(target.get("v"), None)
}

///|
test "X6 apply: sub-mapping ref fail-closed + apply_fields order" {
  let f = { ..FieldMapping::new("sub"), mapping: Some("otherMapping"), }
  match
    attempt(fn() raise MappingError { f.apply_field(Map([]), Map([]), Map([])) }) {
    Some(MappingError::ESubMappingHost(name)) => assert_eq(name, "sub")
    _ => assert_false(true)
  }
  // apply_fields runs in declaration order, first failure stops
  let ok1 = {
    ..FieldMapping::new("f1"),
    compute_expr: Some(const_eval(@m.VInt(1L))),
  }
  let bad = { ..FieldMapping::new("bad"), mandatory: true, }
  let ok2 = {
    ..FieldMapping::new("f2"),
    compute_expr: Some(const_eval(@m.VInt(2L))),
  }
  let target : Map[String, @m.Value] = Map([])
  match
    attempt(fn() raise MappingError {
      apply_fields([ok1, bad, ok2], Map([]), target, Map([]))
    }) {
    Some(MappingError::EFieldMandatory(_)) => ()
    _ => assert_false(true)
  }
  assert_eq(target.get("f1"), Some(@m.VInt(1L)))
  assert_eq(target.get("f2"), None)
}

///|
test "X7 StdDataType convert matrix + error paths" {
  // passthrough set (null decl / STRING / ANY) — deserializer :120-124
  assert_eq(std_convert("f", @m.VString("x"), None), @m.VString("x"))
  assert_eq(
    std_convert("f", @m.VString("x"), Some(@m.DTString)),
    @m.VString("x"),
  )
  assert_eq(std_convert("f", @m.VString("x"), Some(@m.DTAny)), @m.VString("x"))
  // string -> scalar parses
  assert_eq(
    std_convert("f", @m.VString("true"), Some(@m.DTBoolean)),
    @m.VBool(true),
  )
  assert_eq(
    std_convert("f", @m.VString("0"), Some(@m.DTBoolean)),
    @m.VBool(false),
  )
  assert_eq(std_convert("f", @m.VString("-42"), Some(@m.DTInt)), @m.VInt(-42L))
  assert_eq(
    std_convert("f", @m.VString("123456789012"), Some(@m.DTLong)),
    @m.VInt(123456789012L),
  )
  assert_eq(
    std_convert("f", @m.VString("1.5"), Some(@m.DTDouble)),
    @m.VFloat(1.5),
  )
  assert_eq(
    std_convert("f", @m.VString("2e3"), Some(@m.DTFloat)),
    @m.VFloat(2000.0),
  )
  // numeric widening
  assert_eq(std_convert("f", @m.VInt(3L), Some(@m.DTDouble)), @m.VFloat(3.0))
  assert_eq(std_convert("f", @m.VFloat(2.5), Some(@m.DTInt)), @m.VInt(2L))
  // bool -> int/string stringification
  assert_eq(
    std_convert("f", @m.VBool(true), Some(@m.DTInt)),
    @m.VString("true"),
  )
  assert_eq(std_convert("f", @m.VInt(5L), Some(@m.DTString)), @m.VInt(5L))
  // error path: bad parse raises EConvertFailed
  match
    attempt(fn() raise MappingError {
      ignore(std_convert("num", @m.VString("abc"), Some(@m.DTInt)))
    }) {
    Some(MappingError::EConvertFailed(name, text)) => {
      assert_eq(name, "num")
      assert_eq(text, "abc")
    }
    _ => assert_false(true)
  }
  match
    attempt(fn() raise MappingError {
      ignore(std_convert("b", @m.VString("yes"), Some(@m.DTBoolean)))
    }) {
    Some(MappingError::EConvertFailed(_, _)) => ()
    _ => assert_false(true)
  }
  match
    attempt(fn() raise MappingError {
      ignore(std_convert("d", @m.VString("1.2.3"), Some(@m.DTDouble)))
    }) {
    Some(MappingError::EConvertFailed(_, _)) => ()
    _ => assert_false(true)
  }
  // through apply_field with data_type set
  let source : Map[String, @m.Value] = Map([("s", @m.VString("7"))])
  let target : Map[String, @m.Value] = Map([])
  let f = {
    ..FieldMapping::new("n"),
    from: Some("s"),
    data_type: Some(@m.DTInt),
  }
  f.apply_field(source, target, Map([]))
  assert_eq(target.get("n"), Some(@m.VInt(7L)))
  // get_prop_path multi-hop + miss
  let nested : Map[String, @m.Value] = Map([
    ("a", @m.VMap(Map([("b", @m.VMap(Map([("c", @m.VInt(9L))])))]))),
  ])
  assert_eq(get_prop_path(nested, "a.b.c"), Some(@m.VInt(9L)))
  assert_eq(get_prop_path(nested, "a.b.x"), None)
  assert_eq(get_prop_path(nested, "a.b.c.d"), None)
}

///|
test "X8 peek DSL: parse + text buffer match (GET/and/or/not/wildcard/hex)" {
  let buf = TextPeekBuffer::new("ABCD1234")
  // string condition
  let r1 = parse_peek_match_rule(
    "GET(0,2) == 'AB' => TypeA\nGET(0,2) == 'ZZ' => TypeB\n* => Default",
  )
  assert_eq(r1.match_rule(buf.checker()), Some("TypeA"))
  let r2 = parse_peek_match_rule("GET(0,2) == 'ZZ' => TypeB\n* => Default")
  assert_eq(r2.match_rule(buf.checker()), Some("Default"))
  // and / or / not composition
  let r3 = parse_peek_match_rule(
    "GET(0,2) == 'AB' and GET(2,2) == 'CD' => Both",
  )
  assert_eq(r3.match_rule(buf.checker()), Some("Both"))
  let r4 = parse_peek_match_rule(
    "GET(0,2) == 'XX' or GET(4,4) == '1234' => Either",
  )
  assert_eq(r4.match_rule(buf.checker()), Some("Either"))
  let r5 = parse_peek_match_rule("!GET(0,2) == 'XX' => NotX")
  assert_eq(r5.match_rule(buf.checker()), Some("NotX"))
  let r6 = parse_peek_match_rule(
    "GET(0,2) == 'XX' and GET(2,2) == 'CD' => ShortCircuit",
  )
  assert_eq(r6.match_rule(buf.checker()), None)
  // parentheses
  let r7 = parse_peek_match_rule(
    "(GET(0,2) == 'XX' or GET(0,2) == 'AB') and GET(2,2) == 'CD' => Grouped",
  )
  assert_eq(r7.match_rule(buf.checker()), Some("Grouped"))
  // bare identifier value
  let r8 = parse_peek_match_rule("GET(0,2) == AB => Ident")
  assert_eq(r8.match_rule(buf.checker()), Some("Ident"))
  // out-of-range window -> no match
  let r9 = parse_peek_match_rule("GET(6,4) == '1234' => OutOfRange")
  assert_eq(r9.match_rule(buf.checker()), None)
  // hex bytes compare byte-wise against peeked text
  let r10 = parse_peek_match_rule("GET(0,2) == 0x4142 => HexAB")
  assert_eq(r10.match_rule(buf.checker()), Some("HexAB"))
  let r11 = parse_peek_match_rule("GET(0,2) == 0x4143 => HexAB")
  assert_eq(r11.match_rule(buf.checker()), None)
  // case-insensitive get/and/or keywords
  let r12 = parse_peek_match_rule(
    "get(0,2) == 'AB' AND GET(2,2) == 'CD' OR get(0,2) == 'ZZ' => Case",
  )
  assert_eq(r12.match_rule(buf.checker()), Some("Case"))
  // parse errors
  match
    attempt(fn() raise MappingError { ignore(parse_peek_match_rule("GET(0,")) }) {
    Some(MappingError::EPeekParse(_)) => ()
    _ => assert_false(true)
  }
  match
    attempt(fn() raise MappingError {
      ignore(parse_peek_match_rule("GET(0,2) = 'AB' => A"))
    }) {
    Some(MappingError::EPeekParse(_)) => ()
    _ => assert_false(true)
  }
  match attempt(fn() raise MappingError { ignore(parse_peek_match_rule("")) }) {
    Some(MappingError::EPeekParse(_)) => ()
    _ => assert_false(true)
  }
  match
    attempt(fn() raise MappingError {
      ignore(parse_peek_match_rule("GET(0,2) == 0x414 => A"))
    }) {
    Some(MappingError::EPeekParse(_)) => ()
    _ => assert_false(true)
  }
  // peek_next boundary semantics
  assert_eq(buf.peek_next(0, 2), Some("AB"))
  assert_eq(buf.peek_next(6, 4), None)
  assert_eq(buf.peek_next(-1, 2), None)
  assert_eq(buf.peek_next(8, 0), Some(""))
}
