/// INV-J2 AnchorRepeatTrigger 锚点周期过滤装饰器投影（WI3 闭裁决 (c) 切片
/// 3；上游只读探针锚，path@commit 钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-job/nop-job-core/src/main/java/io/nop/job/core/trigger/
///   AnchorRepeatTrigger.java：
///   构造期 Guard——every<1 抛 IllegalArgumentException（否则 matchesAnchor
///   取模 ArithmeticException）；unit 必须为 'day'/'week'（非法原先静默按
///   day 执行，构造期 fail-fast typed）；anchorDate = LocalDate.parse。
///   nextScheduleTime——t = inner.nextScheduleTime(after)；while t>=0 且
///   不匹配锚点：扫描超 MAX_SCAN=36600 → 返回 -1（触发层终止约定，同
///   LimitTimeTrigger）。
///   matchesAnchor——fire 的日历日 < anchorDate → false；day 单位：整日差
///   mod every == 0；week 单位：floor(整日差/7) mod every == 0（Windows
///   任务计划程序「每 N 周内多天」周奇偶锚定；RP-04 向量判别 day/week）。
///
/// 投影裁决：时刻以 epoch 秒承载（本包 next_fire 同口径，上游毫秒的纯
/// 比例面）；日历日经 cron 包 to_local 注入 tz 偏移（上游
/// ZoneId.systemDefault 的纯计算等价面）；内层触发器 = 注入闭包
/// `(Int64) -> Int64 raise CronError`（返回 -1 = 耗尽）；调度线程/持久化
/// = 宿主（闭裁决 (e)/(g) 同前）。

///|
/// INV-J2 锚点周期触发器错误面（构造期 Guard 投影）。
#derive(Eq)
#derive(Debug)
pub(all) suberror AnchorError {
  /// every < 1（否则取模 ArithmeticException，构造期 fail-fast）
  EBadEvery(String)
  /// unit 非 'day'/'week'（非法原先静默按 day，构造期 typed 拒绝）
  EBadUnit(String)
  /// anchorDate 非 ISO LocalDate（YYYY-MM-DD）
  EBadAnchor(String)
}

///|
/// INV-J2 锚点周期描述符（AnchorRepeatTrigger 字段投影）：every ≥ 1、
/// week_unit=true 表 week 单位（否则 day）、anchor_days = 锚点日 civil 日
/// 序（LocalDate 承载的纯投影）。
#derive(Eq)
#derive(Debug)
pub(all) struct AnchorRepeat {
  every : Int32
  week_unit : Bool
  anchor_days : Int32
}

///|
/// INV-J2 ISO 日期解析（LocalDate.parse 投影）：严格 YYYY-MM-DD，非法
/// 月份/日期值拒绝。
pub fn parse_anchor_date(s : String) -> Int32 raise AnchorError {
  if s.length() != 10 || s[4:5].to_owned() != "-" || s[7:8].to_owned() != "-" {
    raise AnchorError::EBadAnchor("bad anchor date: '\{s}'")
  }
  let y = anchor_num(s[0:4].to_owned(), s)
  let m = anchor_num(s[5:7].to_owned(), s)
  let d = anchor_num(s[8:10].to_owned(), s)
  if m < 1 || m > 12 {
    raise AnchorError::EBadAnchor("bad month in anchor date: '\{s}'")
  }
  let dim = days_in_month(y, m)
  if d < 1 || d > dim {
    raise AnchorError::EBadAnchor("bad day in anchor date: '\{s}'")
  }
  days_from_civil(y, m, d)
}

///|
fn anchor_num(s : String, origin : String) -> Int32 raise AnchorError {
  if s.length() != 4 && s.length() != 2 {
    raise AnchorError::EBadAnchor("bad anchor date: '\{origin}'")
  }
  let mut v = 0
  for c in s {
    if c < '0' || c > '9' {
      raise AnchorError::EBadAnchor("bad anchor date: '\{origin}'")
    }
    v = v * 10 + (c.to_int() - 48)
  }
  v
}

///|
/// INV-J2 构造（AnchorRepeatTrigger 构造器投影）：every<1 → EBadEvery；
/// unit 必须 'day'/'week' → EBadUnit；anchorDate 严格 ISO → EBadAnchor。
pub fn make_anchor_repeat(
  every : Int32,
  unit : String,
  anchor_date : String,
) -> AnchorRepeat raise AnchorError {
  if every < 1 {
    raise AnchorError::EBadEvery(
      "AnchorRepeatTrigger: every must be >= 1, got: \{every}",
    )
  }
  if unit != "day" && unit != "week" {
    raise AnchorError::EBadUnit(
      "AnchorRepeatTrigger: unit must be 'day' or 'week', got: \{unit}",
    )
  }
  {
    every,
    week_unit: unit == "week",
    anchor_days: parse_anchor_date(anchor_date),
  }
}

///|
/// INV-J2 锚点匹配（matchesAnchor 投影）：fire 日历日 < 锚点日 → false；
/// day 单位整日差 mod every == 0；week 单位 floor(整日差/7) mod every == 0。
pub fn AnchorRepeat::matches_anchor(
  self : AnchorRepeat,
  time_epoch_s : Int64,
  tz_offset_min~ : Int32 = 0,
) -> Bool {
  let dt = to_local(time_epoch_s, tz_offset_min)
  let fire_days = days_from_civil(dt.year, dt.month, dt.day)
  if fire_days < self.anchor_days {
    return false
  }
  let diff = fire_days - self.anchor_days
  if self.week_unit {
    diff / 7 % self.every == 0
  } else {
    diff % self.every == 0
  }
}

///|
/// INV-J2 锚点过滤的下一触发时刻（nextScheduleTime 投影）：t = inner
/// (after)；while t >= 0 且不匹配锚点 → t = inner(t)；扫描超 MAX_SCAN=
/// 36600 → -1（触发层终止约定，永不匹配时不无限循环）。
pub fn anchor_next(
  anchor : AnchorRepeat,
  inner~ : (Int64) -> Int64 raise CronError,
  after : Int64,
  tz_offset_min~ : Int32 = 0,
) -> Int64 raise CronError {
  let mut t = inner(after)
  let mut scan = 0
  while t >= 0L && !anchor.matches_anchor(t, tz_offset_min~) {
    if scan >= 36600 {
      return -1L
    }
    scan += 1
    t = inner(t)
  }
  t
}
