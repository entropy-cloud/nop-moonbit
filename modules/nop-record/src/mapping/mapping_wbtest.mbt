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

/// WI6 DELTA 测试（Closed Adjudication (c) 八条 residue）：X9 itemMapping
/// 应用（list/map 元素逐项 mapObject）/ X10 itemFilterExpr 过滤应用 /
/// X11 flattenFrom/flattenTo FlattenListProcessor 语义 / X12 patternField
/// 展开 / X13 反向映射命名 / X14 mapping 级面（before/afterMapping、
/// ignoreUnknownFields、fromClass/toClass DTO 载体、baseMapping 声明）/
/// X15 schema 投影降级面 / X16 组合往返（flatten + itemMapping + 未知字段）。

///|
test "X9 itemMapping application: list + map element mapObject" {
  // element mapping: v -> out (doubling via injected valueExpr)
  let item_map = {
    ..RecordMapping::new("itemMap"),
    fields: [
      {
        ..FieldMapping::new("out"),
        from: Some("v"),
        value_expr: Some({
          call: fn(_s, v : @m.Value) {
            match v {
              @m.VInt(n) => @m.VInt(n * 2L)
              _ => v
            }
          },
        }),
      },
    ],
  }
  let f = {
    ..FieldMapping::new("items"),
    from: Some("list"),
    item_mapping: Some(item_map),
  }
  let source : Map[String, @m.Value] = Map([
    (
      "list",
      @m.VList([
        @m.VMap(Map([("v", @m.VInt(1L))])),
        @m.VMap(Map([("v", @m.VInt(2L))])),
      ]),
    ),
  ])
  let target : Map[String, @m.Value] = Map([])
  f.apply_field(source, target, Map([]))
  assert_eq(
    target.get("items"),
    Some(
      @m.VList([
        @m.VMap(Map([("out", @m.VInt(2L))])),
        @m.VMap(Map([("out", @m.VInt(4L))])),
      ]),
    ),
  )
  // map branch: per-entry keyed application
  let f2 = {
    ..FieldMapping::new("entries"),
    from: Some("map"),
    item_mapping: Some(item_map),
  }
  let source2 : Map[String, @m.Value] = Map([
    ("map", @m.VMap(Map([("a", @m.VMap(Map([("v", @m.VInt(5L))])))]))),
  ])
  let target2 : Map[String, @m.Value] = Map([])
  f2.apply_field(source2, target2, Map([]))
  assert_eq(
    target2.get("entries"),
    Some(@m.VMap(Map([("a", @m.VMap(Map([("out", @m.VInt(10L))])))]))),
  )
  // scalar shape -> ERR_RECORD_FIELD_NOT_COLLECTION_TYPE
  let source3 : Map[String, @m.Value] = Map([("list", @m.VInt(1L))])
  match
    attempt(fn() raise MappingError { f.apply_field(source3, Map([]), Map([])) }) {
    Some(MappingError::EFieldNotCollectionType(name, label)) => {
      assert_eq(name, "items")
      assert_eq(label, "1")
    }
    _ => assert_false(true)
  }
  // null + mandatory -> mandatory error; null + non-mandatory -> skipped
  let fnull = {
    ..FieldMapping::new("items"),
    from: Some("zzz"),
    item_mapping: Some(item_map),
    mandatory: true,
  }
  match
    attempt(fn() raise MappingError {
      fnull.apply_field(Map([]), Map([]), Map([]))
    }) {
    Some(MappingError::EFieldMandatory(_)) => ()
    _ => assert_false(true)
  }
  let fskip = {
    ..FieldMapping::new("items"),
    from: Some("zzz"),
    item_mapping: Some(item_map),
  }
  let t3 : Map[String, @m.Value] = Map([])
  fskip.apply_field(Map([]), t3, Map([]))
  assert_eq(t3.get("items"), None)
}

///|
test "X10 itemFilterExpr applied per element before item mapping" {
  let item_map = {
    ..RecordMapping::new("itemMap"),
    fields: [{ ..FieldMapping::new("out"), from: Some("v"), }],
  }
  let keep_odd = {
    call: fn(_s, value : @m.Value) {
      match value {
        @m.VMap(m) =>
          match m.get("v") {
            Some(@m.VInt(n)) => @m.VBool(n % 2L == 1L)
            _ => @m.VBool(false)
          }
        _ => @m.VBool(false)
      }
    },
  }
  let f = {
    ..FieldMapping::new("items"),
    from: Some("list"),
    item_mapping: Some(item_map),
    item_filter_expr: Some(keep_odd),
  }
  let source : Map[String, @m.Value] = Map([
    (
      "list",
      @m.VList([
        @m.VMap(Map([("v", @m.VInt(1L))])),
        @m.VMap(Map([("v", @m.VInt(2L))])),
        @m.VMap(Map([("v", @m.VInt(3L))])),
      ]),
    ),
  ])
  let target : Map[String, @m.Value] = Map([])
  f.apply_field(source, target, Map([]))
  assert_eq(
    target.get("items"),
    Some(
      @m.VList([
        @m.VMap(Map([("out", @m.VInt(1L))])),
        @m.VMap(Map([("out", @m.VInt(3L))])),
      ]),
    ),
  )
}

///|
test "X11 flattenFrom/flattenTo FlattenListProcessor semantics" {
  // flattenFrom: `{prefix}-{index}-{prop}` keys -> ordered list of maps
  let source : Map[String, @m.Value] = Map([
    ("addr-2-street", @m.VString("Oak")),
    ("addr-1-street", @m.VString("Main")),
    ("addr-1-zip", @m.VString("111")),
    ("unrelated", @m.VInt(1L)),
  ])
  let rows = flatten_list_parse("addr", source)
  assert_eq(rows.length(), 2)
  assert_eq(rows[0].get("street"), Some(@m.VString("Main")))
  assert_eq(rows[0].get("zip"), Some(@m.VString("111")))
  assert_eq(rows[1].get("street"), Some(@m.VString("Oak")))
  // malformed keys -> EFlattenBadFieldName (non-int index / no index)
  match
    attempt(fn() raise MappingError {
      ignore(flatten_list_parse("addr", Map([("addr-x-street", @m.VNull)])))
    }) {
    Some(MappingError::EFlattenBadFieldName(_)) => ()
    _ => assert_false(true)
  }
  match
    attempt(fn() raise MappingError {
      ignore(flatten_list_parse("addr", Map([("addr-", @m.VNull)])))
    }) {
    Some(MappingError::EFlattenBadFieldName(_)) => ()
    _ => assert_false(true)
  }
  match
    attempt(fn() raise MappingError {
      ignore(flatten_list_parse("addr", Map([("addr-1", @m.VNull)])))
    }) {
    Some(MappingError::EFlattenBadFieldName(_)) => ()
    _ => assert_false(true)
  }
  // flattenTo: list of maps -> `{prefix}-{index}-{prop}` keys (1-based)
  let target : Map[String, @m.Value] = Map([])
  flatten_list_generate(
    "out",
    [Map([("a", @m.VInt(1L))]), Map([("b", @m.VString("x"))])],
    target,
  )
  assert_eq(target.get("out-1-a"), Some(@m.VInt(1L)))
  assert_eq(target.get("out-2-b"), Some(@m.VString("x")))
  // dotted prop path generates nested maps on generate
  let target2 : Map[String, @m.Value] = Map([])
  flatten_list_generate("f", [Map([("p.q", @m.VBool(true))])], target2)
  assert_eq(target2.get("f-1-p"), Some(@m.VMap(Map([("q", @m.VBool(true))]))))
  // field-level wiring: flattenFrom replaces the from-lookup
  let fm = {
    ..FieldMapping::new("addr"),
    flatten_from: true,
    item_mapping: Some({
      ..RecordMapping::new("row"),
      fields: [{ ..FieldMapping::new("street"), from: Some("street"), }],
    }),
  }
  let t3 : Map[String, @m.Value] = Map([])
  fm.apply_field(source, t3, Map([]))
  assert_eq(
    t3.get("addr"),
    Some(
      @m.VList([
        @m.VMap(Map([("street", @m.VString("Main"))])),
        @m.VMap(Map([("street", @m.VString("Oak"))])),
      ]),
    ),
  )
  // flattenTo writes flattened keys instead of the field name
  let ft = {
    ..FieldMapping::new("addr"),
    flatten_from: true,
    flatten_to: true,
  }
  let t4 : Map[String, @m.Value] = Map([])
  ft.apply_field(source, t4, Map([]))
  assert_eq(t4.get("addr"), None)
  assert_eq(t4.get("addr-1-street"), Some(@m.VString("Main")))
  assert_eq(t4.get("addr-2-street"), Some(@m.VString("Oak")))
}

///|
test "X12 patternField expansion (glob match, ignore, dynamic gen)" {
  let pf = {
    ..PatternField::new(),
    from_pattern: Some("dyn.*"),
    to: Some("renamed"),
    compute_expr: Some(const_eval(@m.VString("gen"))),
  }
  let pf_ignore = {
    ..PatternField::new(),
    from_pattern: Some("skip.*"),
    ignore: true,
  }
  let pf_dyn = {
    ..PatternField::new(),
    to: Some("only"),
    compute_expr: Some(const_eval(@m.VInt(7L))),
  }
  let source : Map[String, @m.Value] = Map([
    ("dyn.a", @m.VInt(1L)),
    ("dyn.b", @m.VInt(2L)),
    ("skip.me", @m.VInt(3L)),
    ("plain", @m.VInt(4L)),
  ])
  let processed : Array[String] = []
  let generated = process_pattern_fields(
    [pf, pf_ignore, pf_dyn],
    source,
    processed,
  )
  // both matched dyn.* fields generate (to applied), skip.* consumed by
  // ignore (no config), the no-pattern dynamic gen emits `only`
  assert_eq(generated.length(), 3)
  assert_eq(generated[0].name, "renamed")
  assert_eq(generated[0].from, Some("dyn.a"))
  assert_eq(generated[1].name, "renamed")
  assert_eq(generated[1].from, Some("dyn.b"))
  assert_eq(generated[2].name, "only")
  assert_eq(generated[2].from, None)
  assert_eq(processed, ["dyn.a", "dyn.b", "skip.me"])
  // application through map_object: declared fields first, generated after
  let mapping = {
    ..RecordMapping::new("m"),
    fields: [{ ..FieldMapping::new("keep"), from: Some("plain"), }],
    pattern_fields: [pf, pf_ignore, pf_dyn],
  }
  let target : Map[String, @m.Value] = Map([])
  mapping.map_object(source, target, Map([]))
  assert_eq(target.get("keep"), Some(@m.VInt(4L)))
  assert_eq(target.get("renamed"), Some(@m.VString("gen")))
  assert_eq(target.get("only"), Some(@m.VInt(7L)))
  assert_eq(target.get("skip.me"), None)
  // glob: `*` matches exactly one dot segment
  assert_true(glob_match("a.*.c", "a.b.c"))
  assert_false(glob_match("a.*.c", "a.b.d"))
  assert_false(glob_match("a.*", "a.b.c"))
  assert_true(glob_match("*", "anything"))
}

///|
test "X13 reverse mapping name (MarkdownDslResourceLoader face)" {
  assert_eq(reverse_mapping_name("pkg.sub.a_to_b"), "pkg.sub.b_to_a")
  assert_eq(reverse_mapping_name("a_to_b"), "b_to_a")
  // package prefix ends at the last dot BEFORE the _to_
  assert_eq(reverse_mapping_name("pkg.v1_to_v2"), "pkg.v2_to_v1")
  assert_eq(reverse_mapping_name("no.to.marker"), "no.to.marker")
  assert_eq(reverse_mapping_name("plain_to"), "plain_to")
  assert_eq(reverse_mapping_name(""), "")
  // the FIRST _to_ wins and the rest stays in the to-part
  assert_eq(reverse_mapping_name("a_to_b_to_c"), "b_to_c_to_a")
}

///|
test "X14 mapping-level faces: hooks, ignoreUnknownFields, DTO carrier, baseMapping" {
  let order : Array[String] = []
  let before = {
    call: fn(_s, _v : @m.Value) {
      order.push("before")
      @m.VBool(true)
    },
  }
  let skip_all = {
    call: fn(_s, _v : @m.Value) {
      order.push("before")
      @m.VBool(false)
    },
  }
  let after = {
    call: fn(_s, _v : @m.Value) {
      order.push("after")
      @m.VNull
    },
  }
  let mapping = {
    ..RecordMapping::new("dto"),
    // DTO carrier face: fromClass/toClass class-mapping carrier (no generic
    // MessageBean surface upstream — not-run(missing-capability) registration)
    from_class: Some("io.nop.FromDto"),
    to_class: Some("io.nop.ToDto"),
    base_mapping: Some("baseMappingName"),
    ignore_unknown_fields: true,
    before_mapping: Some(before),
    after_mapping: Some(after),
    fields: [{ ..FieldMapping::new("a"), from: Some("a"), }],
  }
  assert_eq(mapping.from_class, Some("io.nop.FromDto"))
  assert_eq(mapping.to_class, Some("io.nop.ToDto"))
  assert_eq(mapping.base_mapping, Some("baseMappingName"))
  let source : Map[String, @m.Value] = Map([
    ("a", @m.VInt(1L)),
    ("extra", @m.VString("x")),
  ])
  let target : Map[String, @m.Value] = Map([])
  mapping.map_object(source, target, Map([]))
  assert_eq(order, ["before", "after"])
  assert_eq(target.get("a"), Some(@m.VInt(1L)))
  // ignoreUnknownFields=true: unknown source keys dropped silently
  let unknown = mapping.check_unknown_fields(source)
  assert_eq(unknown, ["extra"])
  // falsy beforeMapping skips the body entirely (no fields, no after)
  let blocked = { ..mapping, before_mapping: Some(skip_all), }
  let order2 : Array[String] = []
  let _ = order2
  let target2 : Map[String, @m.Value] = Map([])
  blocked.map_object(source, target2, Map([]))
  assert_eq(target2.get("a"), None)
  // ignoreUnknownFields=false raises EUnknownFields
  let strict = { ..RecordMapping::new("strict"), fields: mapping.fields, }
  match
    attempt(fn() raise MappingError {
      ignore(
        strict.check_unknown_fields(Map([("a", @m.VNull), ("zzz", @m.VNull)])),
      )
    }) {
    Some(MappingError::EUnknownFields(names)) => assert_eq(names, ["zzz"])
    _ => assert_false(true)
  }
  // clean source passes
  assert_eq(strict.check_unknown_fields(Map([("a", @m.VNull)])), [])
}

///|
test "X15 schema projected-declared face (degraded, host execution)" {
  // ISchema(:172) is carried as a declared reference only; execution =
  // host / nop-validate schema layer (Closed Adjudication (c) residue 7)
  let f = {
    ..FieldMapping::new("s"),
    from: Some("a"),
    schema: Some("io.nop.schemas.MySchema"),
  }
  assert_eq(f.schema, Some("io.nop.schemas.MySchema"))
  // schema declaration does not alter the apply pipeline
  let source : Map[String, @m.Value] = Map([("a", @m.VInt(3L))])
  let target : Map[String, @m.Value] = Map([])
  f.apply_field(source, target, Map([]))
  assert_eq(target.get("s"), Some(@m.VInt(3L)))
  // pattern fields carry the declared schema into generated configs
  let pf = {
    ..PatternField::new(),
    from_pattern: Some("d"),
    schema: Some("schemaRef"),
    when: Some(const_eval(@m.VBool(true))),
  }
  let generated = process_pattern_fields([pf], Map([("d", @m.VNull)]), [])
  assert_eq(generated.length(), 1)
  assert_eq(generated[0].schema, Some("schemaRef"))
  assert_eq(generated[0].when is Some(_), true)
}

///|
test "X16 composed round trip: flatten in, itemMapping, flatten out, unknown fields" {
  let row_map = {
    ..RecordMapping::new("row"),
    ignore_unknown_fields: true,
    fields: [
      { ..FieldMapping::new("name"), from: Some("name"), },
      {
        ..FieldMapping::new("age"),
        from: Some("age"),
        data_type: Some(@m.DTInt),
      },
    ],
  }
  let mapping = {
    ..RecordMapping::new("people"),
    ignore_unknown_fields: true,
    fields: [
      {
        ..FieldMapping::new("people"),
        flatten_from: true,
        item_mapping: Some(row_map),
        flatten_to: true,
      },
    ],
  }
  // wire shape: p-{index}-{prop} rows with an extra (dropped) column
  let source : Map[String, @m.Value] = Map([
    ("people-1-name", @m.VString("ann")),
    ("people-1-age", @m.VString("31")),
    ("people-1-extra", @m.VString("dropped")),
    ("people-2-name", @m.VString("bob")),
    ("people-2-age", @m.VString("27")),
  ])
  let target : Map[String, @m.Value] = Map([])
  mapping.map_object(source, target, Map([]))
  assert_eq(target.get("people-1-name"), Some(@m.VString("ann")))
  assert_eq(target.get("people-1-age"), Some(@m.VInt(31L)))
  assert_eq(target.get("people-2-name"), Some(@m.VString("bob")))
  assert_eq(target.get("people-2-age"), Some(@m.VInt(27L)))
  // unknown columns dropped silently (mapping-level ignoreUnknownFields)
  assert_eq(target.get("people-1-extra"), None)
  assert_eq(target.get("p-1-name"), None)
  // all wire keys consumed through the flatten prefix -> no unknown fields
  let strict = { ..mapping, ignore_unknown_fields: false, }
  assert_eq(strict.check_unknown_fields(source), [])
  // a key outside the flatten prefix raises on the strict variant
  let source2 : Map[String, @m.Value] = Map([
    ("people-1-name", @m.VString("ann")),
    ("people-1-age", @m.VString("31")),
    ("note", @m.VString("unconsumed")),
  ])
  match
    attempt(fn() raise MappingError {
      ignore(strict.check_unknown_fields(source2))
    }) {
    Some(MappingError::EUnknownFields(names)) => assert_eq(names, ["note"])
    _ => assert_false(true)
  }
  // ... and is dropped silently when ignoreUnknownFields=true
  assert_eq(mapping.check_unknown_fields(source2), ["note"])
}
