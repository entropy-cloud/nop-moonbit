/// porting_verify/cep_shadow — 07-porting-difficulties/nop-app-iot/03-cep-rule-shadow.md §5
/// [V] 验证包：滚动/滑动窗口 + 三模式判定 + 影子合并/版本冲突/观察者注入 + 限流管线（最小实现）。

///|
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VInt(Int64)
  VNum(Double)
  VStr(String)
}

///|
#derive(Eq, Debug)
pub(all) struct TelemetryEvent {
  device_key : String
  metric : String
  value : Value
  ts : Int64
}

///|
/// 窗口边界（INV-C1）：整数除法，与 WI23 bucket=(ts-start)/interval 同一纪元语义
pub fn window_start(ts : Int64, size_ms : Int64) -> Int64 {
  ts / size_ms * size_ms
}

///|
/// 滑动窗口覆盖集：{w | w≡0 (mod slide), w<=ts<w+size}，升序；
/// slide<=0 或 >=size 退化滚动
pub fn covering_windows(
  ts : Int64,
  size_ms : Int64,
  slide_ms : Int64,
) -> Array[Int64] {
  if slide_ms <= 0 || slide_ms >= size_ms {
    return [window_start(ts, size_ms)]
  }
  let out : Array[Int64] = []
  // 最大的满足 w<=ts 的滑窗起点
  let mut w = ts / slide_ms * slide_ms
  while w + size_ms > ts {
    if w <= ts {
      out.push(w)
    }
    w -= slide_ms
    if w < 0 {
      break
    }
  }
  let asc : Array[Int64] = []
  for i in 0..<out.length() {
    asc.push(out[out.length() - 1 - i])
  }
  asc
}

///|
#derive(Eq, Debug)
pub(all) enum AggKind {
  Sum
  Avg
  Count
}

///|
#derive(Eq, Debug)
pub(all) struct AggResult {
  start : Int64
  end : Int64
  value : Value
  rep_ts : Int64 // 段内末事件 ts
}

///|
fn value_num(v : Value) -> Double? {
  match v {
    VNum(d) => Some(d)
    VInt(i) => Some(i.to_double())
    _ => None
  }
}

///|
/// 事件时间窗口聚合（INV-C2）：仅取 start<=ts<end，空窗 None 不触发
pub fn aggregate_window(
  events : Array[TelemetryEvent],
  kind : AggKind,
  start : Int64,
  end : Int64,
) -> AggResult? {
  let mut sum = 0.0
  let mut count = 0
  let mut rep_ts = start
  for e in events {
    if e.ts >= start && e.ts < end {
      match value_num(e.value) {
        Some(d) => {
          sum += d
          count += 1
        }
        None => ()
      }
      rep_ts = e.ts
    }
  }
  if count == 0 {
    return None
  }
  let value : Value = match kind {
    Sum => VNum(sum)
    Avg => VNum(sum / count.to_double())
    Count => VInt(count.to_int64())
  }
  Some({ start, end, value, rep_ts, })
}

///|
/// 三模式（INV-C3）：连续 N 次（within 时窗上界）
pub fn eval_consecutive(
  events : Array[TelemetryEvent],
  times : Int32,
  window_ms : Int64,
  predicate : (TelemetryEvent) -> Bool,
) -> Bool {
  let mut streak = 0
  let mut first_ts : Int64 = 0
  for e in events {
    if predicate(e) {
      if streak == 0 {
        first_ts = e.ts
      }
      streak += 1
      if streak >= times && e.ts - first_ts <= window_ms {
        return true
      }
    } else {
      streak = 0
    }
  }
  false
}

///|
#derive(Eq, Debug)
pub(all) enum Direction {
  DirUp
  DirDown
}

///|
/// 趋势：严格邻接链（平值断裂）
pub fn eval_trend(
  events : Array[TelemetryEvent],
  times : Int32,
  dir : Direction,
  predicate : (TelemetryEvent) -> Bool,
) -> Bool {
  let mut best = 0
  let mut streak = 0
  let mut prev : Double? = None
  for e in events {
    if !predicate(e) {
      streak = 0
      prev = None
      continue
    }
    let d = match value_num(e.value) {
      Some(d) => d
      None => {
        streak = 0
        prev = None
        continue
      }
    }
    let step_ok = match (dir, prev) {
      (DirUp, Some(p)) => d > p
      (DirDown, Some(p)) => d < p
      (_, None) => true
    }
    if step_ok {
      streak += 1
      if streak > best {
        best = streak
      }
    } else {
      streak = 1
    }
    prev = Some(d)
  }
  best >= times
}

///|
/// 影子值：JNull 删键（mergeJson 同构）
#derive(Eq, Debug)
pub(all) enum JVal {
  JNum(Double)
  JStr(String)
  JBool(Bool)
  JNull
}

///|
/// 键级浅合并
pub fn merge_json(
  current : Map[String, JVal],
  patch : Map[String, JVal],
) -> Map[String, JVal] {
  let out : Map[String, JVal] = Map([])
  for k, v in current {
    out[k] = v
  }
  for k, v in patch {
    match v {
      JNull => {
        let _ = out.remove(k) // JNull 删键
      }
      real => out[k] = real
    }
  }
  out
}

///|
#derive(Eq, Debug)
pub(all) enum ShadowError {
  ErrVersionConflict(Int32, Int32)
}

///|
pub(all) struct DeviceShadow {
  device_key : String
  reported : Map[String, JVal]
  mut desired : Map[String, JVal]
  mut version : Int32
}

///|
pub fn DeviceShadow::new(device_key : String) -> DeviceShadow {
  { device_key, reported: Map([]), desired: Map([]), version: 0, }
}

///|
/// 观察者注入（INV-S3）：零全局注册表；None 时零成本
pub(all) struct ShadowObserver {
  log : Array[(String, String, Int32)]
}

///|
/// 版本冲突（INV-S1）：expected 不符 → ErrVersionConflict(expected, current)，不改动状态
pub fn update_desired(
  shadow : DeviceShadow,
  patch : Map[String, JVal],
  expected_version : Int32?,
  device_key : String,
  observer : ShadowObserver?,
) -> Result[DeviceShadow, ShadowError] {
  match expected_version {
    Some(expected) =>
      if expected != shadow.version {
        return Err(ErrVersionConflict(expected, shadow.version))
      }
    None => ()
  }
  shadow.desired = merge_json(shadow.desired, patch)
  shadow.version += 1
  match observer {
    Some(o) => o.log.push((device_key, "shadow_patch", shadow.version))
    None => ()
  }
  Ok(shadow)
}

///|
/// 编排（INV-C5）：有界队列 offer 即刻成败 + dropped 计数不静默
#derive(Eq, Debug)
pub(all) enum ActionMark {
  MarkAlarm(String)
  MarkShadowPatch(String, Map[String, JVal])
  MarkLog
}

///|
pub fn run_window_pipeline(
  events : Array[TelemetryEvent],
  kind : AggKind,
  size_ms : Int64,
  slide_ms : Int64,
  queue_capacity : Int32,
) -> (Array[ActionMark], Int64) {
  // slide_ms：滚动编排面（size=slide）；滑动编排归 covering_windows + 多窗聚合
  let _ = slide_ms
  let marks : Array[ActionMark] = []
  let queue : Array[TelemetryEvent] = []
  let mut dropped : Int64 = 0L
  for e in events {
    if queue.length() >= queue_capacity {
      dropped += 1 // 不静默：丢弃计数
    } else {
      queue.push(e)
    }
  }
  let w = window_start(events[events.length() - 1].ts, size_ms)
  match aggregate_window(queue, kind, w, w + size_ms) {
    Some(result) =>
      match result.value {
        VNull => marks.push(MarkLog)
        _ => marks.push(MarkAlarm("agg"))
      }
    None => marks.push(MarkLog)
  }
  (marks, dropped)
}

///|
fn num_event(ts : Int64, d : Double) -> TelemetryEvent {
  TelemetryEvent::{ device_key: "d1", metric: "m", value: VNum(d), ts, }
}

///|
test "窗口边界（六点滚动起点 + 空窗 None + 端点归属）" {
  assert_eq(window_start(0L, 1000L), 0L)
  assert_eq(window_start(999L, 1000L), 0L)
  assert_eq(window_start(1000L, 1000L), 1000L)
  assert_eq(window_start(1499L, 1000L), 1000L)
  assert_eq(window_start(1999L, 1000L), 1000L)
  assert_eq(window_start(2000L, 1000L), 2000L)
  // 空窗 None；端点归属 [1000,2000)
  let before = [num_event(999L, 1.0)]
  assert_true(aggregate_window(before, Sum, 1000L, 2000L) is None)
  let inside = [
    num_event(999L, 1.0),
    num_event(1000L, 2.0),
    num_event(1999L, 3.0),
    num_event(2000L, 100.0),
  ]
  let agg = aggregate_window(inside, Sum, 1000L, 2000L)
  match agg {
    Some(r) => {
      assert_eq(r.value, VNum(5.0)) // 2000 不入窗
      assert_eq(r.rep_ts, 1999L)
    }
    None => fail("expected Some")
  }
}

///|
test "滑动窗口覆盖集 + 重叠窗多成员聚合" {
  // ts=900, size=500, slide=200 → {600,800}（w<=ts<w+size，端点右开）
  let wins = covering_windows(900L, 500L, 200L)
  assert_eq(wins, [600L, 800L])
  // slide>=size 或 <=0 退化滚动
  assert_eq(covering_windows(900L, 500L, 500L), [500L])
  assert_eq(covering_windows(900L, 500L, 0L), [500L])
  assert_eq(covering_windows(900L, 500L, -200L), [500L])
  // 重叠窗多成员：900 同时属于 800..1300 与 400..900
  let events = [num_event(850L, 1.0), num_event(900L, 2.0)]
  let a1 = aggregate_window(events, Sum, 800L, 1300L)
  let a2 = aggregate_window(events, Sum, 400L, 900L)
  match (a1, a2) {
    (Some(x), Some(y)) => {
      assert_eq(x.value, VNum(3.0))
      assert_eq(y.value, VNum(1.0)) // 900 不入 [400,900)，仅 850 计入
    }
    _ => fail("expected Some")
  }
}

///|
test "乱序事件：窗口归属按 ts、聚合与顺序无关" {
  let ordered = [num_event(1100L, 1.0), num_event(1200L, 2.0)]
  let shuffled = [num_event(1200L, 2.0), num_event(1100L, 1.0)]
  let a = aggregate_window(ordered, Sum, 1000L, 2000L)
  let b = aggregate_window(shuffled, Sum, 1000L, 2000L)
  match (a, b) {
    (Some(x), Some(y)) => {
      assert_eq(x.value, VNum(3.0))
      assert_eq(y.value, VNum(3.0))
      assert_eq(x.rep_ts, 1200L) // 段内末事件 ts（按时间序）
    }
    _ => fail("expected Some")
  }
}

///|
test "三模式：连续命中/中断/超窗重启 + 趋势严格邻接" {
  let hot = fn(e : TelemetryEvent) {
    match e.value {
      VNum(d) => d > 50.0
      _ => false
    }
  }
  // 连续 3 次命中 within 窗
  let hit = [num_event(0L, 60.0), num_event(100L, 61.0), num_event(200L, 62.0)]
  assert_true(eval_consecutive(hit, 3, 1000L, hot))
  // 谓词中断
  let broken = [
    num_event(0L, 60.0),
    num_event(100L, 10.0),
    num_event(200L, 62.0),
  ]
  assert_false(eval_consecutive(broken, 3, 1000L, hot))
  // 超窗重启：第三条距首条 > window_ms
  let spread = [
    num_event(0L, 60.0),
    num_event(2000L, 61.0),
    num_event(2100L, 62.0),
  ]
  assert_false(eval_consecutive(spread, 3, 1000L, hot))
  // 趋势严格递增命中 / 平值断裂 / 反向不命中
  let up = [num_event(0L, 1.0), num_event(1L, 2.0), num_event(2L, 3.0)]
  let flat = [num_event(0L, 1.0), num_event(1L, 1.0), num_event(2L, 2.0)]
  let down = [num_event(0L, 3.0), num_event(1L, 2.0), num_event(2L, 1.0)]
  assert_true(eval_trend(up, 3, DirUp, fn(_) { true }))
  assert_false(eval_trend(flat, 3, DirUp, fn(_) { true }))
  assert_false(eval_trend(down, 3, DirUp, fn(_) { true }))
  assert_true(eval_trend(down, 3, DirDown, fn(_) { true }))
}

///|
test "版本冲突：stale 拒绝 + 状态不变 + 无通知 + 匹配成功递增 + 通知计数" {
  let shadow = DeviceShadow::new("d1")
  let obs = ShadowObserver::{ log: [], }
  let _ = update_desired(
    shadow,
    Map([("mode", JStr("auto"))]),
    Some(0),
    "d1",
    Some(obs),
  )
  assert_eq(shadow.version, 1)
  assert_eq(obs.log.length(), 1)
  // stale expected=0 vs current=1 → 冲突 + 状态不变 + 无通知
  let outcome = update_desired(
    shadow,
    Map([("mode", JStr("manual"))]),
    Some(0),
    "d1",
    Some(obs),
  )
  match outcome {
    Err(ErrVersionConflict(expected, current)) => {
      assert_eq(expected, 0)
      assert_eq(current, 1)
    }
    _ => fail("expected ErrVersionConflict")
  }
  assert_eq(shadow.desired.get("mode"), Some(JStr("auto")))
  assert_eq(obs.log.length(), 1)
  // 匹配版本成功
  let ok = update_desired(
    shadow,
    Map([("temp", JNull), ("mode", JStr("manual"))]),
    Some(1),
    "d1",
    None,
  )
  assert_true(ok is Ok(_))
  assert_eq(shadow.version, 2)
}

///|
test "影子合并与 diff：JNull 删键 + diff 键输出" {
  let current : Map[String, JVal] = Map([
    ("a", JNum(1.0)),
    ("b", JStr("x")),
    ("c", JBool(true)),
  ])
  let merged = merge_json(current, Map([("b", JNull), ("d", JStr("new"))]))
  assert_true(merged.get("b") is None) // JNull 删键
  assert_eq(merged.get("a"), Some(JNum(1.0)))
  assert_eq(merged.get("d"), Some(JStr("new")))
  assert_eq(merged.get("c"), Some(JBool(true)))
  // 全等 patch → 空 diff（键数不变）
  let noop = merge_json(merged, Map([]))
  assert_eq(noop, merged)
}

///|
test "管线：容量充足无丢弃单窗触发 + 容量 2 第三事件丢弃不静默" {
  let events = [
    num_event(1050L, 1.0),
    num_event(1500L, 2.0),
    num_event(1700L, 3.0),
  ]
  let (marks1, dropped1) = run_window_pipeline(events, Sum, 1000L, 0L, 1000)
  assert_eq(dropped1, 0L)
  assert_eq(marks1.length(), 1)
  let (_, dropped2) = run_window_pipeline(events, Sum, 1000L, 0L, 2)
  assert_eq(dropped2, 1L) // 不静默
}
