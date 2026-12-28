/// INV-J1 cron 表达式解析/next-fire/匹配纯计算（上游只读探针锚，path@commit
/// 全形钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-job/nop-job-core/src/main/java/io/nop/job/core/utils/
///     CronExpression.java（685 行；Spring CronExpression 衍生 + Quartz
///     兼容扩展）：
///     :84-86 DAY_DYNAMIC/WEEK_NTH/WEEK_LAST 正则锚——**单 token 限定**
///     :128-130 TimeZone 构造入参（null→TimeZone.getDefault()；MoonBit
///       投影为注入 tz_offset_min 偏移，默认 0=UTC，闭裁决 (b)）
///     :166 getTimeAfter——毫秒清零后求下一匹配；结果==原时刻则 +1s 重算
///       （**严格「之后」/排他边界**，整秒返回，闭裁决 (b)）
///     :188-247 doNext——年→月→日→时→分→秒逐位前进 + 低位复位；年位
///       穷尽抛 ERR_JOB_TRIGGER_PARSE_CRON_EXPR_FAIL（"year exhausted"）；
///       findNextDay 366 日上限 → "Overflow in day"——**永不匹配的日面
///       （如 `0 0 0 30 2 ?`）构造期放行、求值期才溢出**（闭裁决 (a)）
///     :250-315 findNext/findNextDay/reset——域内 nextSetBit、越界回卷
///       下一高位并复位低位
///     :334-352 parse——tokenize 后必须恰 6 或 7 字段（sec min hour dom
///       month dow [year]）
///     :354-367 doParse——字段集闭面；DOW 位 7 折叠为 0（Sunday 可写
///       0 或 7）
///     :371-384 setDaysOfMonth——DAY_DYNAMIC 动态日（L/LW/L-n/nW）写入
///       动态描述符，否则 setNumberHits(1..32)；`?` 折叠为 `*`
///     :386-417 setDaysOfWeek——`L`（单发=Saturday）/`d#N`（N 1..5）/
///       `dL`（d==7→0）；ordinal 替换 SUN,MON,...,SAT；否则
///       setNumberHits(0..8)
///     :419-433 setYears——`?` 禁入 year 位；1970..2099 绝对值解析后按
///       1970 偏移存储
///     :441-458 validateDynamicDayBounds——L-n：n≥31 一律拒绝；n≥29 且
///       月集全为 2 月时拒绝（2 月最长 29 天），其余运行期判定
///     :460-523 matchesDay/matchesDayOfMonth/matchesDayOfWeek/nearestWeekdayOf
///       ——**dom∧dow AND 语义**；W 就近工作日不跨月界（Sat→−1 日
///       （月初则 +2），Sun→+1 日（月末则 −2））
///     :525-638 setMonths/setNumberHits/getRange——`*` `-` `,` `/` 闭集
///       解析：`a/b` 无 `-` 时 hi=max−1；delta≤0 拒绝；范围越界/倒挂拒绝
///     ICronExpression.java:44-52 isSatisfiedBy——毫秒清零、回退 1s 后
///       getTimeAfter 等值判定（MoonBit 投影：next_fire(at−1)==at）
///
/// 投影裁决：tz 以偏移分钟注入（上游 TimeZone 全程经 GregorianCalendar，
/// 纯计算面等价于固定偏移）；调度线程/选主/持久化 = 宿主（闭裁决 (e)/(g)）。

///|
/// cron 解析/求值错误面（ERR_JOB_TRIGGER_PARSE_CRON_EXPR_FAIL 投影）。
#derive(Eq)
#derive(Debug)
pub(all) suberror CronError {
  /// 字段数 ≠ 6/7、空表达式、token 非数字
  EBadField(String)
  /// 范围越界（≥max / <min）或倒挂
  EBadRange(String)
  /// 步进段 >2 或 delta≤0
  EBadStep(String)
  /// 动态日/周 token 形非法、year 位 `?`、L-n 静态边界
  EBadSpecial(String)
  /// 求值期溢出：年份穷尽 / 日面永不匹配（构造期放行，闭裁决 (a)）
  EExhausted(String)
}

///|
/// cron 表达式闭面结构（CronExpression.java 字段闭面投影）。
/// 位集沿用上游存储口径：seconds/minutes 长度 60（index=值）、hours 24、
/// days_of_month 32（index=1..31）、days_of_week 8（0=SUN..6=SAT，7 折叠）、
/// months 12（index 0..11 = JAN..DEC）、years 130（index=year−1970）。
#derive(Eq)
#derive(Debug)
pub(all) struct CronExpr {
  /// 原文（错误回报/toString 面）
  expression : String
  seconds : Array[Bool]
  minutes : Array[Bool]
  hours : Array[Bool]
  days_of_month : Array[Bool]
  months : Array[Bool]
  days_of_week : Array[Bool]
  /// 第 7 位存在才为 true（无 year 位 = 不限年）
  has_years : Bool
  /// index=year−1970（1970..2099）
  years : Array[Bool]
  /// `L`/`L-n`（−1=无）；`L`→0
  last_day_offset : Int32
  /// `nW`（−1=无）
  nearest_weekday : Int32
  /// `LW`
  last_weekday_of_month : Bool
  /// `d#N` 的 d（−1=无）
  nth_weekday_dow : Int32
  /// `d#N` 的 N（1..5）
  nth_weekday_n : Int32
  /// `dL`（−1=无）
  last_dow_of_month : Int32
  /// DOW 位单 `L`（=Saturday）
  dow_last_flag : Bool
}

///|
/// 解析 cron 表达式（CronExpression.java:334 parse + doParse 投影）：
/// 6 或 7 个空白分隔字段 = second minute hour day-of-month month
/// day-of-week [year]。
pub fn parse_cron(expression : String) -> CronExpr raise CronError {
  if expression.is_empty() {
    raise CronError::EBadField("empty cron expression")
  }
  let fields : Array[String] = []
  for tok in expression.split(" ") {
    let t = tok.trim().to_owned()
    if t != "" {
      fields.push(t)
    }
  }
  if fields.length() != 6 && fields.length() != 7 {
    raise CronError::EBadField(
      "Cron expression must consist of 6 or 7 fields (found \{fields.length()} in \"\{expression}\")",
    )
  }
  let seconds : Array[Bool] = Array::make(60, false)
  let minutes : Array[Bool] = Array::make(60, false)
  let hours : Array[Bool] = Array::make(24, false)
  set_number_hits(seconds, fields[0], 0, 60)
  set_number_hits(minutes, fields[1], 0, 60)
  set_number_hits(hours, fields[2], 0, 24)
  // day-of-month（setDaysOfMonth 投影：动态日单 token，`?`→`*`）
  let days_of_month : Array[Bool] = Array::make(32, false)
  let mut last_day_offset = -1
  let mut nearest_weekday = -1
  let mut last_weekday_of_month = false
  let dom = fields[3].trim().to_owned()
  if dom == "L" {
    last_day_offset = 0
  } else if dom == "LW" {
    last_weekday_of_month = true
  } else if dom.length() > 2 && dom[0:2] == "L-" {
    let n = parse_int(dom[2:dom.length()].to_owned(), dom)
    // validateDynamicDayBounds 静态拒绝边界：n≥31 一律拒绝（:441-458）
    if n >= 31 {
      raise CronError::EBadSpecial("day offset L-\{n} never matches")
    }
    last_day_offset = n
  } else if ends_with(dom, "W") {
    let n = parse_int(dom[0:dom.length() - 1].to_owned(), dom)
    if n < 1 || n > 31 {
      raise CronError::EBadSpecial("day out of range (1-31) for W: '\{dom}'")
    }
    nearest_weekday = n
  } else {
    set_number_hits(
      days_of_month,
      if dom.contains("?") {
        "*"
      } else {
        dom
      },
      1,
      32,
    )
  }
  // month（setMonths 投影：ordinal 替换后 1..12 平移到 0..11）
  let months : Array[Bool] = Array::make(12, false)
  let mtemp : Array[Bool] = Array::make(13, false)
  set_number_hits(mtemp, replace_ordinals(fields[4], month_names(), 1), 1, 13)
  for i in 1..<13 {
    if mtemp[i] {
      months[i - 1] = true
    }
  }
  // day-of-week（setDaysOfWeek 投影）
  let days_of_week : Array[Bool] = Array::make(8, false)
  let mut nth_weekday_dow = -1
  let mut nth_weekday_n = -1
  let mut last_dow_of_month = -1
  let mut dow_last_flag = false
  let dow_f = replace_ordinals(fields[5].trim().to_owned(), dow_names(), 0)
  if dow_f == "L" {
    // Quartz 语义：DOW 位单 `L` = 一周最后一日（Saturday）
    dow_last_flag = true
  } else if dow_f.contains("#") {
    let parts = dow_f.split("#").collect()
    if parts.length() != 2 {
      raise CronError::EBadSpecial("bad nth weekday token: '\{fields[5]}'")
    }
    let d = parse_int(parts[0].to_owned(), dow_f)
    let n = parse_int(parts[1].to_owned(), dow_f)
    if d < 0 || d > 7 {
      raise CronError::EBadSpecial("weekday out of range (0-7): '\{fields[5]}'")
    }
    if n < 1 || n > 5 {
      raise CronError::EBadSpecial(
        "nth weekday index out of range (1-5): '\{fields[5]}'",
      )
    }
    nth_weekday_dow = if d == 7 { 0 } else { d }
    nth_weekday_n = n
  } else if ends_with(dow_f, "L") {
    let d = parse_int(dow_f[0:dow_f.length() - 1].to_owned(), dow_f)
    if d < 0 || d > 7 {
      raise CronError::EBadSpecial("weekday out of range (0-7): '\{fields[5]}'")
    }
    last_dow_of_month = if d == 7 { 0 } else { d }
  } else {
    set_number_hits(
      days_of_week,
      if dow_f.contains("?") {
        "*"
      } else {
        dow_f
      },
      0,
      8,
    )
    // Sunday 可表示为 0 或 7（doParse 折叠）
    if days_of_week[7] {
      days_of_week[0] = true
      days_of_week[7] = false
    }
  }
  // year（setYears 投影：`?` 禁入；1970..2099 按 1970 偏移存储）
  let years : Array[Bool] = Array::make(130, false)
  let mut has_years = false
  if fields.length() == 7 {
    has_years = true
    let yf = fields[6].trim()
    if yf.contains("?") {
      raise CronError::EBadSpecial(
        "'?' is not allowed in the year field: '\{fields[6]}'",
      )
    }
    let ytemp : Array[Bool] = Array::make(2100, false)
    set_number_hits(ytemp, yf.to_owned(), 1970, 2100)
    for i in 1970..<2100 {
      if ytemp[i] {
        years[i - 1970] = true
      }
    }
  }
  // validateDynamicDayBounds：允许月集全为 2 月时 L-n≥29 拒绝
  if last_day_offset >= 29 && only_feb_allowed(months) {
    raise CronError::EBadSpecial(
      "day offset L-\{last_day_offset} never matches in February",
    )
  }
  {
    expression,
    seconds,
    minutes,
    hours,
    days_of_month,
    months,
    days_of_week,
    has_years,
    years,
    last_day_offset,
    nearest_weekday,
    last_weekday_of_month,
    nth_weekday_dow,
    nth_weekday_n,
    last_dow_of_month,
    dow_last_flag,
  }
}

///|
/// 下一个触发时刻：严格 AFTER（排他边界）、整秒、按注入 tz 偏移计算
/// （getTimeAfter/doNext 投影；tz_offset_min=0 → UTC，对应上游
/// null→TimeZone.getDefault() 在宿主默认 UTC 的裁定）。
/// 年位穷尽/日面永不匹配 → EExhausted（求值期溢出，闭裁决 (a)/(b)）。
pub fn next_fire(
  expr : CronExpr,
  after : Int64,
  tz_offset_min~ : Int32 = 0,
) -> Int64 raise CronError {
  // getTimeAfter：毫秒清零 + 结果==原时刻则 +1s 重算 ≡ 从 after+1s 起
  // 找最小匹配整秒。
  let mut t = after + 1
  let mut day_tries = 0
  let mut budget = 0
  while budget < 200000 {
    budget += 1
    let dt = to_local(t, tz_offset_min)
    let base = local_of(dt, tz_offset_min)
    // 年位（doNext 年跳递归投影）
    if expr.has_years && !expr.years[dt.year - 1970] {
      let mut ny = -1
      for i in (dt.year - 1970 + 1)..<expr.years.length() {
        if expr.years[i] {
          ny = i
          break
        }
      }
      if ny < 0 {
        raise CronError::EExhausted("year exhausted")
      }
      t = local_of(year_jump(1970 + ny), tz_offset_min)
      continue
    }
    // 月位：本年内无下一允许月 → 次年 1 月 1 日（年位在循环顶重查）
    if !expr.months[dt.month - 1] {
      let mut nm = -1
      for i in dt.month..<12 {
        if expr.months[i] {
          nm = i
          break
        }
      }
      let ndt = if nm < 0 {
        month_jump(dt.year + 1, 1)
      } else {
        month_jump(dt.year, nm + 1)
      }
      t = local_of(ndt, tz_offset_min)
      continue
    }
    // 日位：dom∧dow AND；当月内逐日扫描，无匹配 → 次月 1 日
    //（findNextDay 366 日溢出上限投影）
    let dim = days_in_month(dt.year, dt.month)
    let mut d = dt.day
    let mut found = false
    while d <= dim {
      if matches_day(expr, dt.year, dt.month, d) {
        found = true
        break
      }
      d += 1
    }
    if !found {
      day_tries += dim - dt.day + 1
      if day_tries > 366 {
        raise CronError::EExhausted("Overflow in day for expression")
      }
      let (ny, nm) = if dt.month == 12 {
        (dt.year + 1, 1)
      } else {
        (dt.year, dt.month + 1)
      }
      t = local_of(month_jump(ny, nm), tz_offset_min)
      continue
    }
    if d != dt.day {
      day_tries += d - dt.day
      t = local_of(day_jump(dt, d), tz_offset_min)
      continue
    }
    // 时位：域内找 ≥ 当前值，溢出回卷次日 00:00（findNext 越界回卷投影）
    if !expr.hours[dt.hour] {
      let mut nh = -1
      for i in (dt.hour + 1)..<24 {
        if expr.hours[i] {
          nh = i
          break
        }
      }
      t = if nh < 0 {
        base - (tod_seconds(dt) - 86400).to_int64()
      } else {
        local_of(hour_jump(dt, nh), tz_offset_min)
      }
      continue
    }
    // 分位：溢出回卷下一小时 00 分
    if !expr.minutes[dt.minute] {
      let mut nm2 = -1
      for i in (dt.minute + 1)..<60 {
        if expr.minutes[i] {
          nm2 = i
          break
        }
      }
      t = if nm2 < 0 {
        base + (3600 - dt.minute * 60 - dt.second).to_int64()
      } else {
        local_of(minute_jump(dt, nm2), tz_offset_min)
      }
      continue
    }
    // 秒位：溢出回卷下一分钟 00 秒
    if !expr.seconds[dt.second] {
      let mut ns = -1
      for i in (dt.second + 1)..<60 {
        if expr.seconds[i] {
          ns = i
          break
        }
      }
      t = if ns < 0 {
        base + (60 - dt.second).to_int64()
      } else {
        t + (ns - dt.second).to_int64()
      }
      continue
    }
    return t
  }
  raise CronError::EExhausted("led to runaway search for next fire")
}

///|
/// 直接匹配判定（epoch 整秒是否满足表达式，tz 注入；不含 −1s 回退）。
pub fn matches(
  expr : CronExpr,
  epoch : Int64,
  tz_offset_min~ : Int32 = 0,
) -> Bool {
  let dt = to_local(epoch, tz_offset_min)
  expr.seconds[dt.second] &&
  expr.minutes[dt.minute] &&
  expr.hours[dt.hour] &&
  expr.months[dt.month - 1] &&
  matches_day(expr, dt.year, dt.month, dt.day)
}

///|
/// isSatisfiedBy 投影（ICronExpression.java:44-52）：回退 1s 后
/// getTimeAfter 等值判定。
pub fn is_satisfied_by(
  expr : CronExpr,
  epoch : Int64,
  tz_offset_min~ : Int32 = 0,
) -> Bool raise CronError {
  next_fire(expr, epoch - 1, tz_offset_min~) == epoch
}

///|
fn only_feb_allowed(months : Array[Bool]) -> Bool {
  let mut any = false
  for i in 0..<12 {
    if months[i] {
      any = true
      if i != 1 {
        return false
      }
    }
  }
  any
}

///|
/// dom∧dow AND 日匹配（matchesDay 投影：两者皆须匹配，闭裁决 (a)）。
fn matches_day(
  expr : CronExpr,
  year : Int32,
  month : Int32,
  day : Int32,
) -> Bool {
  let dim = days_in_month(year, month)
  // matchesDayOfMonth：动态日描述符优先于位集
  let dom_ok = if expr.last_day_offset >= 0 {
    day == dim - expr.last_day_offset
  } else if expr.nearest_weekday > 0 {
    day == nearest_weekday_of(expr.nearest_weekday, year, month)
  } else if expr.last_weekday_of_month {
    day == nearest_weekday_of(dim, year, month)
  } else {
    expr.days_of_month[day]
  }
  // matchesDayOfWeek：dow 以 Sunday=0 计（上游 calendar.get(DAY_OF_WEEK)−1）
  let dow = day_of_week(days_from_civil(year, month, day))
  let dow_ok = if expr.nth_weekday_dow >= 0 {
    dow == expr.nth_weekday_dow && (day - 1) / 7 + 1 == expr.nth_weekday_n
  } else if expr.last_dow_of_month >= 0 {
    dow == expr.last_dow_of_month && day + 7 > dim
  } else if expr.dow_last_flag {
    dow == 6
  } else {
    expr.days_of_week[dow]
  }
  dom_ok && dow_ok
}

///|
/// 就近工作日（W）：周末回退/前进一日，不跨月界
///（nearestWeekdayOf 投影：Sat→target−1（月初则 +2），Sun→target+1
///（月末则 −2））。
fn nearest_weekday_of(target : Int32, year : Int32, month : Int32) -> Int32 {
  let dow = day_of_week(days_from_civil(year, month, target))
  let dim = days_in_month(year, month)
  if dow == 6 {
    if target > 1 {
      target - 1
    } else {
      target + 2
    }
  } else if dow == 0 {
    if target < dim {
      target + 1
    } else {
      target - 2
    }
  } else {
    target
  }
}

///|
/// `* - , /` 闭集位集解析（setNumberHits 投影）：`a/b` 无 `-` 时
/// hi=max−1；delta≤0 → EBadStep；范围越界/倒挂 → EBadRange。
fn set_number_hits(
  bits : Array[Bool],
  value : String,
  min : Int32,
  max : Int32,
) -> Unit raise CronError {
  for field in value.split(",") {
    let field = field.to_owned()
    if !field.contains("/") {
      let (lo, hi) = get_range(field, min, max)
      let mut i = lo
      while i <= hi {
        bits[i] = true
        i += 1
      }
    } else {
      let split = field.split("/").collect()
      if split.length() > 2 {
        raise CronError::EBadStep(
          "Incrementer has more than two fields: '\{field}'",
        )
      }
      let (lo0, hi0) = get_range(split[0].to_owned(), min, max)
      let (lo, hi) = if !split[0].to_owned().contains("-") {
        (lo0, max - 1)
      } else {
        (lo0, hi0)
      }
      let delta = parse_int(split[1].to_owned(), field)
      if delta <= 0 {
        raise CronError::EBadStep(
          "Incrementer delta must be 1 or higher: '\{field}'",
        )
      }
      let mut i = lo
      while i <= hi {
        bits[i] = true
        i += delta
      }
    }
  }
}

///|
/// 范围解析（getRange 投影）。
fn get_range(
  field : String,
  min : Int32,
  max : Int32,
) -> (Int32, Int32) raise CronError {
  if field.contains("*") {
    return (min, max - 1)
  }
  let mut lo = 0
  let mut hi = 0
  if field.contains("-") {
    let split = field.split("-").collect()
    if split.length() > 2 {
      raise CronError::EBadRange("Range has more than two fields: '\{field}'")
    }
    lo = parse_int(split[0].to_owned(), field)
    hi = parse_int(split[1].to_owned(), field)
  } else {
    lo = parse_int(field, field)
    hi = lo
  }
  if lo >= max || hi >= max {
    raise CronError::EBadRange("Range exceeds maximum (\{max}): '\{field}'")
  }
  if lo < min || hi < min {
    raise CronError::EBadRange("Range less than minimum (\{min}): '\{field}'")
  }
  if lo > hi {
    raise CronError::EBadRange("Invalid inverted range: '\{field}'")
  }
  (lo, hi)
}

///|
/// 非负十进制整数 token 解析（NumberFormatException → EBadField）。
fn parse_int(s : String, field : String) -> Int32 raise CronError {
  if s.is_empty() {
    raise CronError::EBadField("non-numeric field: '\{field}'")
  }
  let mut v = 0
  for c in s {
    if c < '0' || c > '9' {
      raise CronError::EBadField("non-numeric field: '\{field}'")
    }
    v = v * 10 + (c.to_int() - 48)
  }
  v
}

///|
/// 英文前三字母 ordinal 替换（replaceOrdinals 投影，大小写不敏感）。
fn replace_ordinals(
  value : String,
  names : Array[String],
  base : Int32,
) -> String {
  let mut v = value.to_upper()
  for i, name in names {
    v = replace_all(v, name, (i + base).to_string())
  }
  v
}

///|
fn replace_all(s : String, from : String, to : String) -> String {
  let parts = s.split(from).collect()
  let mut out = ""
  for i, p in parts {
    if i > 0 {
      out = out + to
    }
    out = out + p.to_owned()
  }
  out
}

///|
fn month_names() -> Array[String] {
  [
    "JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV",
    "DEC",
  ]
}

///|
fn dow_names() -> Array[String] {
  ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
}

///|
/// 本地分解时刻（tz 偏移分钟注入；month 1..12，dow 0=SUN..6=SAT）。
#derive(Eq)
#derive(Debug)
pub(all) struct LocalTime {
  year : Int32
  /// 1..12
  month : Int32
  day : Int32
  hour : Int32
  minute : Int32
  second : Int32
  /// 0=SUN..6=SAT
  dow : Int32
}

///|
/// epoch 整秒 → 注入 tz 偏移的本地分解时刻。
pub fn to_local_time(epoch : Int64, tz_offset_min~ : Int32 = 0) -> LocalTime {
  to_local(epoch, tz_offset_min)
}

///|
fn to_local(epoch : Int64, tz_offset_min : Int32) -> LocalTime {
  let t = epoch + (tz_offset_min * 60).to_int64()
  let days = Int64::to_int(t / 86400L)
  let rem = Int64::to_int(t % 86400L)
  let (y, m, d) = civil_from_days(days)
  let dow = (days + 4) % 7
  {
    year: y,
    month: m,
    day: d,
    hour: rem / 3600,
    minute: rem % 3600 / 60,
    second: rem % 60,
    dow,
  }
}

///|
fn local_of(dt : LocalTime, tz_offset_min : Int32) -> Int64 {
  // days*86400 以 Int64 计算（求值期搜索可跨 Int32 边界）
  days_from_civil(dt.year, dt.month, dt.day).to_int64() * 86400L +
  tod_seconds(dt).to_int64() -
  (tz_offset_min * 60).to_int64()
}

///|
fn tod_seconds(dt : LocalTime) -> Int32 {
  dt.hour * 3600 + dt.minute * 60 + dt.second
}

///|
fn dt_with_time(
  year : Int32,
  month : Int32,
  day : Int32,
  hour : Int32,
  minute : Int32,
  second : Int32,
) -> LocalTime {
  {
    year,
    month,
    day,
    hour,
    minute,
    second,
    dow: day_of_week(days_from_civil(year, month, day)),
  }
}

///|
/// 年跳：目标年 1 月 1 日 00:00:00。
fn year_jump(year : Int32) -> LocalTime {
  dt_with_time(year, 1, 1, 0, 0, 0)
}

///|
/// 月跳：目标月 1 日 00:00:00。
fn month_jump(year : Int32, month : Int32) -> LocalTime {
  dt_with_time(year, month, 1, 0, 0, 0)
}

///|
/// 日跳：当月目标日 00:00:00。
fn day_jump(dt : LocalTime, day : Int32) -> LocalTime {
  dt_with_time(dt.year, dt.month, day, 0, 0, 0)
}

///|
/// 时跳：当日目标时 00 分 00 秒。
fn hour_jump(dt : LocalTime, hour : Int32) -> LocalTime {
  dt_with_time(dt.year, dt.month, dt.day, hour, 0, 0)
}

///|
/// 分跳：当时目标分 00 秒。
fn minute_jump(dt : LocalTime, minute : Int32) -> LocalTime {
  dt_with_time(dt.year, dt.month, dt.day, dt.hour, minute, 0)
}

///|
fn days_in_month(year : Int32, month : Int32) -> Int32 {
  let leap = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
  match month {
    2 => if leap { 29 } else { 28 }
    4 | 6 | 9 | 11 => 30
    _ => 31
  }
}

///|
/// 周内日序：civil 日序 → 0=SUN..6=SAT（1970-01-01=周四=4）。
fn day_of_week(days : Int32) -> Int32 {
  (days + 4) % 7
}

///|
/// Howard Hinnant days_from_civil（month 1..12）。
fn days_from_civil(year : Int32, month : Int32, day : Int32) -> Int32 {
  let y = if month <= 2 { year - 1 } else { year }
  let era = y / 400
  let yoe = y - era * 400
  let mp = (month + 9) % 12
  let doy = (153 * mp + 2) / 5 + day - 1
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
  era * 146097 + doe - 719468
}

///|
/// Howard Hinnant civil_from_days → (year, month 1..12, day)。
fn civil_from_days(days : Int32) -> (Int32, Int32, Int32) {
  let z = days + 719468
  let era = z / 146097
  let doe = z - era * 146097
  let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
  let y = yoe + era * 400
  let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
  let mp = (5 * doy + 2) / 153
  let d = doy - (153 * mp + 2) / 5 + 1
  let m = if mp < 10 { mp + 3 } else { mp - 9 }
  let year = if m <= 2 { y + 1 } else { y }
  (year, m, d)
}

///|
/// 后缀判定（StringView 切片等值封装）。
fn ends_with(s : String, suffix : String) -> Bool {
  s.length() >= suffix.length() &&
  s[s.length() - suffix.length():s.length()].to_owned() == suffix
}
