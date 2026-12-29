/// INV-J2 AnchorRepeatTrigger 投影测试（语义锚见 anchor.mbt 头注）。

///|
/// 构造期 Guard：every<1 → EBadEvery（否则取模 ArithmeticException）；
/// 非法 unit → EBadUnit（非法原先静默按 day 执行，typed 拒绝）；非法
/// anchorDate → EBadAnchor。
test "anchor/constructor_guards" {
  try {
    let _ = make_anchor_repeat(0, "day", "2026-01-01")
    assert_true(false)
  } catch {
    EBadEvery(m) =>
      assert_eq(m, "AnchorRepeatTrigger: every must be >= 1, got: 0")
    _ => assert_true(false)
  }
  try {
    let _ = make_anchor_repeat(2, "month", "2026-01-01")
    assert_true(false)
  } catch {
    EBadUnit(m) =>
      assert_eq(
        m, "AnchorRepeatTrigger: unit must be 'day' or 'week', got: month",
      )
    _ => assert_true(false)
  }
  try {
    let _ = make_anchor_repeat(2, "day", "2026-13-01")
    assert_true(false)
  } catch {
    EBadAnchor(_) => ()
    _ => assert_true(false)
  }
  try {
    let _ = make_anchor_repeat(2, "day", "2026-02-30")
    assert_true(false)
  } catch {
    EBadAnchor(_) => ()
    _ => assert_true(false)
  }
  let ok = make_anchor_repeat(2, "week", "2026-01-01")
  assert_eq(ok.week_unit, true)
}

///|
/// ISO 日期解析：合法值 civil 日序（2026-01-01 = 20454）；格式/数字
/// 非法拒绝。
test "anchor/parse_anchor_date" {
  assert_eq(parse_anchor_date("2026-01-01"), days_from_civil(2026, 1, 1))
  assert_eq(parse_anchor_date("2024-02-29"), days_from_civil(2024, 2, 29))
  for bad in ["20260101", "2026-1-01", "xxxx-01-01", "2026-00-10"] {
    try {
      let _ = parse_anchor_date(bad)
      assert_true(false)
    } catch {
      EBadAnchor(_) => ()
      _ => assert_true(false)
    }
  }
}

///|
/// matchesAnchor：day 单位整日差 mod every == 0；fire 日 < 锚点日 →
/// false（锚点前永不触发）。
test "anchor/matches_day_unit" {
  let a = make_anchor_repeat(3, "day", "2026-01-01")
  // 2026-01-01T00:00:00Z
  let day = fn(off : Int32) -> Int64 {
    days_from_civil(2026, 1, 1 + off).to_int64() * 86400L
  }
  assert_eq(a.matches_anchor(day(0)), true)
  assert_eq(a.matches_anchor(day(1)), false)
  assert_eq(a.matches_anchor(day(2)), false)
  assert_eq(a.matches_anchor(day(3)), true)
  assert_eq(a.matches_anchor(day(6)), true)
  assert_eq(a.matches_anchor(day(7)), false)
  // 锚点日之前（2025-12-31）→ false
  assert_eq(
    a.matches_anchor(days_from_civil(2025, 12, 31).to_int64() * 86400L),
    false,
  )
  // 当日内非零时刻（同日历日）仍匹配
  assert_eq(a.matches_anchor(day(0) + 3L * 3600L), true)
}

///|
/// matchesAnchor week 单位：floor(整日差/7) mod every == 0（「每 N 周内
/// 多天」周奇偶锚定；RP-04 向量判别 day/week——同 every=2 下 day 面差 2
/// 日命中而 week 面差 14 日才命中）。
test "anchor/matches_week_unit_rp04" {
  let w = make_anchor_repeat(2, "week", "2026-01-01")
  let day = fn(off : Int32) -> Int64 {
    days_from_civil(2026, 1, 1 + off).to_int64() * 86400L
  }
  // 第 0 周（差 0..6 日）命中
  assert_eq(w.matches_anchor(day(0)), true)
  assert_eq(w.matches_anchor(day(6)), true)
  // 第 1 周（差 7..13）不命中
  assert_eq(w.matches_anchor(day(7)), false)
  assert_eq(w.matches_anchor(day(13)), false)
  // 第 2 周（差 14）命中
  assert_eq(w.matches_anchor(day(14)), true)
  // 第 0 周整周命中（floor(diff/7)=0 ≡ 0 mod 2）
  assert_eq(w.matches_anchor(day(2)), true)
  // RP-04 判别：第 1 周内差 8 日——day 面命中（8%2==0），week 面不命中
  // （floor(8/7)=1 ≢ 0 mod 2）
  let d2 = make_anchor_repeat(2, "day", "2026-01-01")
  assert_eq(d2.matches_anchor(day(8)), true)
  assert_eq(w.matches_anchor(day(8)), false)
}

///|
/// nextScheduleTime 过滤：内层 cron 每日 03:00（`0 0 3 * * ?`），every=2
/// day 锚点 2026-01-01 → 仅偶数日差命中；结果仍为内层触发的整秒时刻
/// （严格 AFTER 边界保持）。
test "anchor/next_filtered_by_inner_cron" {
  let a = make_anchor_repeat(2, "day", "2026-01-01")
  let cron = parse_cron("0 0 3 * * ?")
  let inner = fn(after : Int64) -> Int64 raise CronError {
    next_fire(cron, after)
  }
  // 从 2026-01-01T00:00:00 起：首触发 01-01（差 0，命中）
  let t0 = days_from_civil(2026, 1, 1).to_int64() * 86400L
  let t1 = anchor_next(a, inner~, t0)
  assert_eq(t1, t0 + 3L * 3600L)
  // 再下一次：01-02 不命中（差 1）→ 01-03 03:00（差 2 命中）
  let t2 = anchor_next(a, inner~, t1)
  assert_eq(t2, t0 + 86400L * 2L + 3L * 3600L)
  // 每个产出均满足锚点匹配与 is_satisfied_by（严格之后语义）
  assert_eq(a.matches_anchor(t2), true)
  assert_eq(is_satisfied_by(cron, t2), true)
}

///|
/// 内层耗尽 → -1 透传；永不匹配 → MAX_SCAN=36600 上限 → -1（触发层终止
/// 约定，同 LimitTimeTrigger）。
test "anchor/next_exhausted_and_scan_cap" {
  let a = make_anchor_repeat(3, "day", "2026-01-01")
  let t1 = anchor_next(a, inner=fn(_after : Int64) { -1L }, 0L)
  assert_eq(t1, -1L)
  // 永不匹配：inner 停滞在不匹配时刻（持续不匹配）→ 扫描上限 -1
  let mut steps = 0
  let stuck = days_from_civil(2026, 1, 2).to_int64() * 86400L
  let t2 = anchor_next(
    a,
    inner=fn(_after : Int64) {
      steps += 1
      stuck
    },
    days_from_civil(2026, 1, 10).to_int64() * 86400L,
  )
  assert_eq(t2, -1L)
  assert_eq(steps > 36600, true)
}
