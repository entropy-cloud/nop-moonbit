// serial 黑盒/白盒测试：模式解析逐变量向量、render 日期/rand/seq/prop、
// seq 溢出显式抛、MAX_COUNT 双守、SeqItem 段推进/cache 窗口/DB 回写/回退项、
// 错误路径（INV-S1~S10）。

///|
/// 渲染探针：普通数据承载（result_error_return lint——Result 出口 API 形态
/// 禁忌，借 nop-plugin TrOutcome 同款普通 enum 形态，匹配/判别不变）。
#derive(Eq, Debug)
enum SerialOutcome {
  Landed(String)
  Rejected(SerialError)
}

///|
fn attempt(pat : String, vars : RuleVars) -> SerialOutcome {
  (render(pat, vars) catch { e => return Rejected(e) }) |> Landed
}

///|
fn mk_now() -> DateTimeParts {
  { year: 2026, month: 12, day_of_month: 28, hour: 9, minute: 5, second: 3, }
}

///|
test "parse_pattern: literal-only pattern is one Lit token" {
  let tokens = parse_pattern("FIXED-")
  assert_eq(tokens, [Lit("FIXED-")])
}

///|
test "parse_pattern: each of the 9 closed-set variables splits name/options with trim (INV-S1/S2)" {
  let cases : Array[(String, String, String)] = [
    ("{@year}", "year", ""),
    ("{@month}", "month", ""),
    ("{@dayOfMonth}", "dayOfMonth", ""),
    ("{@hour}", "hour", ""),
    ("{@minute}", "minute", ""),
    ("{@second}", "second", ""),
    ("{@randNumber:5}", "randNumber", "5"),
    ("{@seq:10}", "seq", "10"),
    ("{@prop:path,4}", "prop", "path,4"),
  ]
  for c in cases {
    let (pat, name, options) = c
    let tokens = parse_pattern(pat)
    assert_eq(tokens, [Var(name, options)])
  }
  assert_eq(cases.length(), 9)
}

///|
test "parse_pattern: mixed literal + variable + unclosed prefix passthrough" {
  assert_eq(parse_pattern("A{@seq:3}B"), [Lit("A"), Var("seq", "3"), Lit("B")])
  // 非闭合 {@ 按字面量透传（上游 renderTemplate2 文本处理）
  assert_eq(parse_pattern("X{@seq:3"), [Lit("X{@seq:3")])
  // 前导冒号不分段（上游 indexOf(':') > 0 同形）
  assert_eq(parse_pattern("{@:3}"), [Var(":3", "")])
}

///|
test "render: date variables pad per constructor registration (year 4, rest 2)" {
  let vars = RuleVars::new(mk_now())
  assert_eq(attempt("{@year}", vars), Landed("2026"))
  assert_eq(attempt("{@month}", vars), Landed("12"))
  assert_eq(attempt("{@dayOfMonth}", vars), Landed("28"))
  assert_eq(attempt("{@hour}", vars), Landed("09"))
  assert_eq(attempt("{@minute}", vars), Landed("05"))
  assert_eq(attempt("{@second}", vars), Landed("03"))
  assert_eq(attempt("{@year}{@month}{@dayOfMonth}", vars), Landed("20261228"))
}

///|
test "render: literal passthrough + seq left-pad (INV-S6)" {
  let vars = RuleVars::new(mk_now())
  let vars = { ..vars, seq: Some(42L), }
  assert_eq(attempt("ORD-{@seq:6}", vars), Landed("ORD-000042"))
}

///|
test "render: randNumber projects host decimal string (substring/leftPad)" {
  let vars = RuleVars::new(mk_now())
  let v1 = { ..vars, rand: Some("123456789"), }
  assert_eq(attempt("{@randNumber:4}", v1), Landed("1234"))
  let v2 = { ..vars, rand: Some("7"), }
  assert_eq(attempt("{@randNumber:4}", v2), Landed("0007"))
}

///|
test "render: prop short left-pad / long right-take (INV-S5)" {
  let vars = RuleVars::new(mk_now())
  vars.props.set("tenant", "ab")
  vars.props.set("shop", "ABCDEF")
  assert_eq(attempt("{@prop:tenant,4}", vars), Landed("00ab"))
  assert_eq(attempt("{@prop:shop,4}", vars), Landed("CDEF"))
  // 无 len：原值透传；缺失 prop 值=上游 toString(...,"") 空串
  assert_eq(attempt("{@prop:tenant}", vars), Landed("ab"))
  assert_eq(attempt("[{@prop:missing}]", vars), Landed("[]"))
}

///|
test "render: seq overflow throws explicitly, no silent wrap (INV-S4)" {
  let vars = RuleVars::new(mk_now())
  let vars = { ..vars, seq: Some(12345L), }
  let err = attempt("{@seq:4}", vars)
  assert_eq(err, Rejected(ESeqValueExceed(12345L, "{@seq:4}", 4)))
  // 恰好等宽不抛
  assert_eq(attempt("{@seq:5}", vars), Landed("12345"))
}

///|
test "render: MAX_COUNT=20 guard on both randNumber and seq (INV-S3/S4)" {
  let vars = RuleVars::new(mk_now())
  let err_rand = attempt("{@randNumber:21}", vars)
  assert_eq(err_rand, Rejected(ECharCountExceed("randNumber", 21)))
  let err_seq = attempt("{@seq:21}", vars)
  assert_eq(err_seq, Rejected(ECharCountExceed("seq", 21)))
  // 20 恰好不触发 MAX_COUNT 守卫（值注入后可渲染）
  let v2 = RuleVars::new(mk_now())
  let v2 = { ..v2, rand: Some("1"), }
  assert_eq(attempt("{@randNumber:20}", v2), Landed(left_pad("1", 20)))
}

///|
test "render: unknown variable throws EUnknownVariable (:130-133)" {
  let vars = RuleVars::new(mk_now())
  let err = attempt("{@uuid}", vars)
  assert_eq(err, Rejected(EUnknownVariable("{@uuid}", "uuid")))
}

///|
test "render: missing injected seq/rand value throws EValueMissing" {
  let vars = RuleVars::new(mk_now())
  let e1 = attempt("{@seq:4}", vars)
  assert_eq(e1, Rejected(EValueMissing("seq")))
  let e2 = attempt("{@randNumber:4}", vars)
  assert_eq(e2, Rejected(EValueMissing("randNumber")))
}

///|
test "render: bad option (non-numeric) throws EBadOption" {
  let vars = RuleVars::new(mk_now())
  let vars = { ..vars, seq: Some(1L), }
  let err = attempt("{@seq:xx}", vars)
  assert_eq(err, Rejected(EBadOption("seq", "xx")))
}

///|
test "SeqItem::from_entity: defaults project update() (:113-127)" {
  let item = SeqItem::from_entity(
    name="ord",
    seq_type="seq",
    is_uuid=false,
    next_value=None,
    step_size=None,
    cache_size=None,
  )
  assert_eq(item.step_size, 1)
  assert_eq(item.next_value, 0L)
  assert_eq(item.cache_size, 0)
  assert_eq(item.load_name, "ord")
  // stepSize<=0 归 1
  let item2 = SeqItem::from_entity(
    name="ord",
    seq_type="seq",
    is_uuid=false,
    next_value=Some(1000L),
    step_size=Some(-3),
    cache_size=Some(5),
  )
  assert_eq(item2.step_size, 1)
  assert_eq(item2.next_value, 1000L)
  // snowflake 路由标记
  let sf = SeqItem::from_entity(
    name="sf",
    seq_type="snowflake",
    is_uuid=false,
    next_value=Some(0L),
    step_size=Some(1),
    cache_size=Some(0),
  )
  assert_eq(sf.snowflake, true)
}

///|
test "SeqItem::take: cache window advance + exhaustion -> None (INV-S8)" {
  let item = SeqItem::from_entity(
    name="ord",
    seq_type="seq",
    is_uuid=false,
    next_value=Some(1000L),
    step_size=Some(10),
    cache_size=Some(3),
  )
  let r1 = item.take()
  assert_eq(r1, Some((1000L, { ..item, used_count: 1L, next_value: 1010L, })))
  let (v1, item1) = r1.unwrap()
  let _ignore_v1 = v1
  let r2 = item1.take()
  assert_eq(r2, Some((1010L, { ..item, used_count: 2L, next_value: 1020L, })))
  let (v2, item2) = r2.unwrap()
  let _ignore_v2 = v2
  let r3 = item2.take()
  assert_eq(r3, Some((1020L, { ..item, used_count: 3L, next_value: 1030L, })))
  // 段耗尽：宿主 DB 取段
  let (v3, item3) = r3.unwrap()
  let _ignore_v3 = v3
  assert_eq(item3.take(), None)
  // cacheSize=0：无窗口，直接 None
  let no_cache = SeqItem::from_entity(
    name="ord",
    seq_type="seq",
    is_uuid=false,
    next_value=Some(5L),
    step_size=Some(1),
    cache_size=Some(0),
  )
  assert_eq(no_cache.take(), None)
}

///|
test "SeqItem::sync_from_db: window projection with used_count=1 (INV-S9)" {
  let item = SeqItem::from_entity(
    name="ord",
    seq_type="seq",
    is_uuid=false,
    next_value=Some(0L),
    step_size=Some(10),
    cache_size=Some(0),
  )
  // cacheSize=100, DB nextValue=1000：ret=1000，item.nextValue=1000+10（单步，
  // :315-316）；DB 行回写 2000=1000+100*10（宿主面）
  let (ret, item2) = item.sync_from_db(1000L, 100)
  assert_eq(ret, 1000L)
  assert_eq(item2.used_count, 1L)
  assert_eq(item2.cache_size, 100)
  assert_eq(item2.next_value, 1010L)
  // 窗口内续取（首个值 = item.nextValue = 1010）
  assert_eq(
    item2.take(),
    Some((1010L, { ..item2, used_count: 2L, next_value: 1020L, })),
  )
  // cacheSize=0：同样单步推进（窗口项仅影响 DB 行写=宿主）
  let (ret0, item3) = item.sync_from_db(7L, 0)
  assert_eq(ret0, 7L)
  assert_eq(item3.next_value, 17L)
}

///|
test "SeqItem::copy_config_from: SEQ_DEFAULT fallback forces cacheSize=0 (INV-S10)" {
  let default_item = SeqItem::from_entity(
    name="SEQ_DEFAULT",
    seq_type="seq",
    is_uuid=false,
    next_value=Some(500L),
    step_size=Some(2),
    cache_size=Some(50),
  )
  let fallback = SeqItem::from_entity(
    name="cold",
    seq_type="seq",
    is_uuid=false,
    next_value=Some(0L),
    step_size=Some(1),
    cache_size=Some(1),
  ).copy_config_from(default_item)
  assert_eq(fallback.name, "cold")
  assert_eq(fallback.load_name, "SEQ_DEFAULT")
  assert_eq(fallback.step_size, 2)
  assert_eq(fallback.cache_size, 0)
  assert_eq(fallback.used_count, 0L)
  assert_eq(fallback.next_value, 0L)
  // 首取不走窗口
  assert_eq(fallback.take(), None)
}
