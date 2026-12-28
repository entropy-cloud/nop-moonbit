/// INV-J1 cron 包测试：解析向量（字段/特殊字符全闭面：`* , - / ?`、
/// DOM L/L-n/nW/LW、DOW d#N/dL/L、ordinal 月/周名、7 位年份步进）、
/// next-fire 固定转移向量（月末日 L、dom∧dow AND、闰年、nW 月界、
/// tz 偏移）、is_satisfied_by 等价扫描、年份穷尽/日面溢出、错误路径
/// （EBadField/EBadRange/EBadStep/EBadSpecial）。

///|
fn ep(
  year : Int32,
  month : Int32,
  day : Int32,
  hour~ : Int32 = 0,
  min~ : Int32 = 0,
  sec~ : Int32 = 0,
) -> Int64 {
  // 独立换算基准（逐年/逐月累加，不复用包内 civil 算法路径）
  let mut days = 0
  let mut y = 1970
  while y < year {
    days += if y % 4 == 0 && (y % 100 != 0 || y % 400 == 0) { 366 } else { 365 }
    y += 1
  }
  let dim = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
  for m in 1..<month {
    days += if m == 2 && year % 4 == 0 && (year % 100 != 0 || year % 400 == 0) {
      29
    } else {
      dim[m - 1]
    }
  }
  ((days + day - 1) * 86400 + hour * 3600 + min * 60 + sec).to_int64()
}

///|

///|
fn err_kind2(e : Error) -> String {
  match e {
    EBadField(_) => "field"
    EBadRange(_) => "range"
    EBadStep(_) => "step"
    EBadSpecial(_) => "special"
    EExhausted(_) => "exhausted"
    _ => "other"
  }
}

///|
fn expect_err(
  f : () -> Unit raise CronError,
  want : String,
) -> Unit raise Error {
  try {
    f()
    assert_true(false)
  } catch {
    e => assert_eq(err_kind2(e), want)
  }
}

///|
test "parse vectors — plain fields/special chars/ranges/steps" {
  // 全部构造期放行（CronExpression.java 示例向量）
  let ok : Array[String] = [
    "0 0 * * * *", "*/10 * * * * *", "0 0 8-10 * * *", "0 0 6,19 * * *", "0 0/30 8-10 * * *",
    "0 0 9-17 * * MON-FRI", "0 0 0 25 12 ?", "0 0 0 L * ?", "0 0 0 L-3 * ?", "0 0 0 15W * ?",
    "0 0 0 LW * ?", "0 0 0 ? * FRIL", "0 0 0 ? * 6#3", "0 0 0 ? * L", "0 0 0 1 1 ? 2026/2",
    "0 0 0 1 JAN ?", "0 0 0 ? * mon",
    // 永不匹配日面构造期放行（闭裁决 (a)）；月集非全 2 月时 L-29 亦放行
     "0 0 0 30 2 ?", "0 0 0 L-29 * ?",
  ]
  for e in ok {
    ignore(parse_cron(e))
  }
  // dow 位 7 折叠为 0（Sunday 可写 0 或 7）
  assert_eq(
    parse_cron("0 0 0 ? * 0").days_of_week,
    parse_cron("0 0 0 ? * 7").days_of_week,
  )
}

///|
test "parse error paths" {
  expect_err(fn() raise CronError { ignore(parse_cron("0 0 * * *")) }, "field")
  expect_err(fn() raise CronError { ignore(parse_cron("")) }, "field")
  expect_err(
    fn() raise CronError { ignore(parse_cron("0 0 0 abc 1 ?")) },
    "field",
  )
  expect_err(
    fn() raise CronError { ignore(parse_cron("60 * * * * *")) },
    "range",
  )
  expect_err(
    fn() raise CronError { ignore(parse_cron("0 0 0 0 1 ?")) },
    "range",
  )
  expect_err(
    fn() raise CronError { ignore(parse_cron("0 0 0 32 1 ?")) },
    "range",
  )
  expect_err(
    fn() raise CronError { ignore(parse_cron("0 0 10-5 * * *")) },
    "range",
  )
  expect_err(
    fn() raise CronError { ignore(parse_cron("1/0 * * * * *")) },
    "step",
  )
  expect_err(
    fn() raise CronError { ignore(parse_cron("1/2/3 * * * * *")) },
    "step",
  )
  expect_err(
    fn() raise CronError { ignore(parse_cron("0 0 0 L-31 * ?")) },
    "special",
  )
  // 月集全为 2 月时 L-n≥29 拒绝（validateDynamicDayBounds）
  expect_err(
    fn() raise CronError { ignore(parse_cron("0 0 0 L-29 2 ?")) },
    "special",
  )
  expect_err(
    fn() raise CronError { ignore(parse_cron("0 0 0 ? * 6#6")) },
    "special",
  )
  expect_err(
    fn() raise CronError { ignore(parse_cron("0 0 0 ? * 8L")) },
    "special",
  )
  expect_err(
    fn() raise CronError { ignore(parse_cron("0 0 0 1 1 ? ?")) },
    "special",
  )
}

///|
fn nf(expr : String, after : Int64) -> Int64 raise CronError {
  next_fire(parse_cron(expr), after)
}

///|
test "next-fire vectors — fixed known transitions (UTC)" {
  // 顶部整点：13:45:00 → 次日 00:00
  assert_eq(
    nf("0 0 * * * *", ep(2026, 1, 10, hour=13, min=45)),
    ep(2026, 1, 10, hour=14),
  )
  // 秒步进 + 严格之后（排他边界）
  assert_eq(nf("*/10 * * * * *", 100L), 110L)
  assert_eq(nf("*/10 * * * * *", 109L), 110L)
  assert_eq(nf("*/10 * * * * *", 110L), 120L)
  assert_eq(nf("*/10 * * * * *", 111L), 120L)
  // 月末日 L：1 月末 31、2 月末 28（2026 非闰）
  assert_eq(nf("0 0 0 L * ?", ep(2026, 1, 15)), ep(2026, 1, 31))
  assert_eq(nf("0 0 0 L * ?", ep(2026, 2, 1)), ep(2026, 2, 28))
  // 闰年 2 月末 L=29
  assert_eq(nf("0 0 0 L 2 ?", ep(2024, 2, 1)), ep(2024, 2, 29))
  // L-n：2 月倒数第 3 日
  assert_eq(nf("0 0 0 L-2 2 ?", ep(2026, 1, 1)), ep(2026, 2, 26))
  // nW：2 月 1 日=周日 → 就近工作日 2 月 2 日（不跨月界）
  assert_eq(nf("0 0 0 1W * ?", ep(2026, 1, 1)), ep(2026, 2, 2))
  // LW：2 月末（28 日=周六）→ 就近工作日 27 日（周五）
  assert_eq(nf("0 0 0 LW 2 ?", ep(2026, 1, 1)), ep(2026, 2, 27))
  // dom∧dow AND：Friday the 13th（2026-02-13）
  assert_eq(nf("0 0 0 13 * FRI", ep(2026, 1, 1)), ep(2026, 2, 13))
  // d#N（0=SUN..6=SAT 口径，7 折叠 0）：6#3 = 1 月第 3 个周六（2026-01-17）
  assert_eq(nf("0 0 0 ? * 6#3", ep(2026, 1, 1)), ep(2026, 1, 17))
  // dL：1 月最后一个周五（2026-01-30）
  assert_eq(nf("0 0 0 ? * FRIL", ep(2026, 1, 1)), ep(2026, 1, 30))
  // DOW 单 L = Saturday：2026 年首个周六（01-03）
  assert_eq(nf("0 0 0 ? * L", ep(2026, 1, 1)), ep(2026, 1, 3))
  // 闰年 2-29（2027 之后首个 = 2028）
  assert_eq(nf("0 0 0 29 2 ?", ep(2027, 1, 1)), ep(2028, 2, 29))
  // 年份步进 a/n：2026 后隔年（2028-01-01）
  assert_eq(nf("0 0 0 1 1 ? 2026/2", ep(2026, 12, 25)), ep(2028, 1, 1))
  // 时区面：+01:00 下本地 12:00 = 11:00Z；默认 0 = UTC 本地 12:00
  assert_eq(
    next_fire(parse_cron("0 0 12 * * *"), ep(2026, 1, 1), tz_offset_min=60),
    ep(2026, 1, 1, hour=11),
  )
  assert_eq(nf("0 0 12 * * *", ep(2026, 1, 1)), ep(2026, 1, 1, hour=12))
}

///|
test "is_satisfied_by equivalence with next_fire" {
  let expr = parse_cron("0 0/5 9-17 * * MON-FRI")
  let start = ep(2026, 3, 2)
  for s in start..<(start + 40000L) {
    let sat = is_satisfied_by(expr, s)
    // −1s 回退等值路径 与 直接匹配路径 对拍
    assert_eq(sat, matches(expr, s))
  }
}

///|
test "exhaustion — year exhausted and never-matching day part" {
  // 年份穷尽（闭裁决 (b)）
  expect_err(
    fn() raise CronError {
      ignore(next_fire(parse_cron("0 0 0 1 1 ? 2026"), ep(2027, 1, 1)))
    },
    "exhausted",
  )
  // 永不匹配日面构造期放行、求值期溢出（闭裁决 (a)）
  expect_err(
    fn() raise CronError {
      ignore(next_fire(parse_cron("0 0 0 30 2 ?"), ep(2026, 1, 1)))
    },
    "exhausted",
  )
  // 直接匹配面正常（不触发 next 计算）
  assert_false(matches(parse_cron("0 0 0 30 2 ?"), ep(2026, 2, 28)))
}
