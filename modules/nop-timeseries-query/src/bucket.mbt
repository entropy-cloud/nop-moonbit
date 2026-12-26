/// 分桶与降采样纯函数（INV-T2/T6/T7）。
/// 对齐语料 PgTelemetryStore.java:38-39/377-389 整数除法分桶
/// `(ts - start) / intervalMs`（不用 DATE_TRUNC；任意毫秒窗口起点对齐
/// start + n*intervalMs）与 TdengineTelemetryStore.java:550-565 bucketRows 拉回分桶。

///|
/// 字符数组化（逐字符迭代 `for ch in s`；`String::to_bytes` 已弃用）。
fn chars_of(s : String) -> Array[Char] {
  let a : Array[Char] = []
  for ch in s {
    a.push(ch)
  }
  a
}

///|
/// 子串包含（chars 手写，避免对 core API 的不确定依赖）。
fn contains_chars(s : Array[Char], pat : Array[Char]) -> Bool {
  if pat.length() == 0 {
    return true
  }
  if s.length() < pat.length() {
    return false
  }
  for i in 0..<=(s.length() - pat.length()) {
    let mut ok = true
    for j in 0..<pat.length() {
      if s[i + j] != pat[j] {
        ok = false
      }
    }
    if ok {
      return true
    }
  }
  false
}

///|
fn contains_str(s : String, pat : String) -> Bool {
  contains_chars(chars_of(s), chars_of(pat))
}

///|
/// `.agg_` 排除（INV-T7：`metric_name not like '%.agg_%'`，防重复聚合）。
fn is_agg_metric(metric : String) -> Bool {
  contains_str(metric, ".agg_")
}

///|
/// 整数除法分桶（INV-T2）：`ts < start` 返回 None（拒绝；SQL 轨由 WHERE ts >= ?
/// 承担同一约束）；`interval_ms <= 0` 返回 None（显式拒绝，无除零/负窗口）；
/// 否则 Some((ts - start) / interval_ms)（Int64 整除，ts>=start 保证非负）。
pub fn bucket_index(ts : Int64, start : Int64, interval_ms : Int64) -> Int64? {
  if ts < start {
    return None
  }
  if interval_ms <= 0L {
    return None
  }
  Some((ts - start) / interval_ms)
}

///|
/// 窗口起点：start + bucket*intervalMs（窗口终点 = 窗口起点 + intervalMs；
/// 语料 PgTelemetryStore.java:383-385 setWindowStart/setWindowEnd 同构）。
pub fn window_start(
  bucket : Int64,
  start : Int64,
  interval_ms : Int64,
) -> Int64 {
  start + bucket * interval_ms
}

///|
/// 降采样纯函数（INV-T6）：[start, end) 分桶累加——**分桶聚合**（count/sum/max/min，
/// owner A-7 判断表口径，非 rn=1 取最新）；空窗口不产生行；仅数值（value=Some）
/// 计入（INV-T7）；`.agg_` 指标排除（INV-T7）；ts < start / ts >= end 的行排除
/// （与 SQL 轨 `ts >= ? and ts < ?` 同一面）；输出按 deviceId/metricName/bucket
/// 升序（语料 aggregate order by 同构，PgTelemetryStore.java:380）。
pub fn downsample(
  rows : Array[TelemetryRow],
  start : Int64,
  end : Int64,
  interval_ms : Int64,
) -> Array[AggRow] {
  let out : Array[AggRow] = []
  if interval_ms <= 0L || end <= start {
    return out
  }
  let index : Map[String, Int32] = Map([])
  for r in rows {
    if r.ts < start || r.ts >= end {
      continue
    }
    if is_agg_metric(r.metric_name) {
      continue
    }
    let v = match r.value {
      Some(v) => v
      None => continue
    }
    let b = (r.ts - start) / interval_ms
    let key = r.device_id + "\u{1}" + r.metric_name + "\u{1}" + int64_to_text(b)
    let idx = match index.get(key) {
      Some(i) => i
      None => {
        let ws = window_start(b, start, interval_ms)
        out.push({
          device_id: r.device_id,
          metric_name: r.metric_name,
          bucket: b,
          window_start: ws,
          window_end: ws + interval_ms,
          count: 0L,
          sum: 0.0,
          max: v,
          min: v,
        })
        index.set(key, out.length() - 1)
        out.length() - 1
      }
    }
    let agg = out[idx]
    agg.count = agg.count + 1L
    agg.sum = agg.sum + v
    if v > agg.max {
      agg.max = v
    }
    if v < agg.min {
      agg.min = v
    }
  }
  insertion_sort_agg(out)
  out
}

///|
/// 插入排序：按 device_id / metric_name / bucket 升序（稳定，保持同键首现序）。
fn insertion_sort_agg(a : Array[AggRow]) -> Unit {
  for i in 1..<a.length() {
    let cur = a[i]
    let mut j = i - 1
    while j >= 0 && agg_less(cur, a[j]) {
      a[j + 1] = a[j]
      j = j - 1
    }
    a[j + 1] = cur
  }
}

///|
fn agg_less(x : AggRow, y : AggRow) -> Bool {
  if x.device_id != y.device_id {
    return x.device_id < y.device_id
  }
  if x.metric_name != y.metric_name {
    return x.metric_name < y.metric_name
  }
  x.bucket < y.bucket
}

///|
/// AggRow 逐位相等（bucket Int64 精确相等；count/sum/max/min Double 逐位相等，
/// INV-T1 对拍面；无 avg 列——R-1 口径见 model.mbt 注记）。
fn agg_eq_bits(a : AggRow, b : AggRow) -> Bool {
  a.device_id == b.device_id &&
  a.metric_name == b.metric_name &&
  a.bucket == b.bucket &&
  a.window_start == b.window_start &&
  a.window_end == b.window_end &&
  a.count == b.count &&
  a.sum == b.sum &&
  a.max == b.max &&
  a.min == b.min
}

///|
fn agg_array_eq_bits(a : Array[AggRow], b : Array[AggRow]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for i in 0..<a.length() {
    if !agg_eq_bits(a[i], b[i]) {
      return false
    }
  }
  true
}

///|
/// 占位符计数（'?' 逐字符统计；INV-T5：占位符个数恒等于 values.length()）。
fn count_placeholders(sql : String) -> Int32 {
  let mut n = 0
  for ch in sql {
    if ch == '?' {
      n = n + 1
    }
  }
  n
}

///|
/// INV-T5 断言辅助：占位符数 == 绑定值数 且 SQL 文本不含任何绑定值文本。
fn sql_desc_parameterized(desc : @eql.SqlDesc) -> Bool {
  if count_placeholders(desc.sql) != desc.values.length() {
    return false
  }
  for v in desc.values {
    // 绑定值统一为 @value.Value；本包生成面只产出 VStr/VInt（其余变体不检查文本面）
    let text = match v {
      VStr(s) => Some(s)
      VInt(i) => Some(int64_to_text(i))
      _ => None
    }
    match text {
      Some(t) => if contains_str(desc.sql, t) { return false }
      None => continue
    }
  }
  true
}

///|
/// Int64 → 十进制文本（手写，避免对 core ToString API 的不确定依赖；
/// 仅用于「值不进 SQL 文本」的反向断言，不用于 SQL 生成）。
fn int64_to_text(v : Int64) -> String {
  let sb = StringBuilder()
  if v < 0L {
    sb.write_char('-')
  }
  let mut rest = if v < 0L { -v } else { v }
  if rest == 0L {
    sb.write_char('0')
  }
  let digits : Array[Char] = []
  while rest > 0L {
    digits.push((48 + int64_to_int(rest % 10L)).unsafe_to_char())
    rest = rest / 10L
  }
  for i in 1..<=digits.length() {
    sb.write_char(digits[digits.length() - i])
  }
  sb.to_string()
}

///|
fn int64_to_int(v : Int64) -> Int32 {
  v.to_int()
}

///|
test "分桶辅助：占位符计数与 Int64 文本化（INV-T5 断言底座）" {
  assert_eq(count_placeholders("a = ? and b in (?, ?)"), 3)
  assert_eq(int64_to_text(0L), "0")
  assert_eq(int64_to_text(1000L), "1000")
  assert_eq(int64_to_text(-42L), "-42")
  assert_eq(contains_str("select ts from t where ts >= ?", "ts >="), true)
  assert_eq(contains_str("select ts from t", "INTERVAL"), false)
}
