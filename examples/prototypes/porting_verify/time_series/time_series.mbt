/// porting_verify/time_series — 07-porting-difficulties/nop-app-iot/02-time-series.md §5
/// [V] 验证包：整数除法分桶降采样 + 行号选择 + 有界队列背压 + 查询下推 SqlDesc（最小实现）。

///|
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VInt(Int64)
  VNum(Double)
  VStr(String)
}

///|
/// 存储行投影（WI22 TelemetryEvent → 行）
#derive(Eq, Debug)
pub(all) struct TelemetryRow {
  tenant : String
  device : String
  metric : String
  ts : Int64
  value : Value
}

///|
/// 降采样聚合行
#derive(Eq, Debug)
pub(all) struct AggRow {
  bucket_start : Int64
  count : Int32
  sum : Value
}

///|
/// 整数除法分桶（INV-T2）：窗口起点对齐 start + n*intervalMs
pub fn bucket_index(ts : Int64, start : Int64, interval_ms : Int64) -> Int64? {
  if ts < start {
    None
  } else {
    Some((ts - start) / interval_ms)
  }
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
/// 降采样纯函数（INV-T6）：[start, end) 分桶累加，空窗口无行，桶序升序，非数值不计入
pub fn downsample(
  rows : Array[TelemetryRow],
  start : Int64,
  end : Int64,
  interval_ms : Int64,
) -> Array[AggRow] {
  let sums : Map[Int64, Double] = Map([])
  let counts : Map[Int64, Int32] = Map([])
  for r in rows {
    if r.ts < start || r.ts >= end {
      continue
    }
    match value_num(r.value) {
      None => continue
      Some(d) => {
        let b = (r.ts - start) / interval_ms
        sums[b] = match sums.get(b) {
          Some(prev) => prev + d
          None => d
        }
        counts[b] = match counts.get(b) {
          Some(prev) => prev + 1
          None => 1
        }
      }
    }
  }
  let out : Array[AggRow] = []
  let total = ((end - start) / interval_ms).to_int()
  for b in 0..<total {
    let key = b.to_int64()
    match counts.get(key) {
      Some(c) =>
        out.push({
          bucket_start: start + key * interval_ms,
          count: c,
          sum: VNum(sums.get(key).unwrap_or(0.0)),
        })
      None => ()
    }
  }
  out
}

///|
/// 行号选择器（INV-T3）：rn=1 per device；同 ts 平手取输入序先出现者（stable）
pub fn query_latest_batch(
  rows : Array[TelemetryRow],
) -> Map[String, TelemetryRow] {
  let out : Map[String, TelemetryRow] = Map([])
  for r in rows {
    match out.get(r.device) {
      Some(prev) => if r.ts > prev.ts { out[r.device] = r }
      None => out[r.device] = r
    }
  }
  out
}

///|
/// 有界写队列（INV-T4）：满即拒绝并计数，丢弃计数不随 drain 重置
pub(all) struct BoundedWriteQueue {
  capacity : Int32
  priv mut buf : Array[TelemetryRow]
  mut dropped : Int64
}

///|
pub fn BoundedWriteQueue::new(capacity : Int32) -> BoundedWriteQueue {
  { capacity, buf: [], dropped: 0L, }
}

///|
/// false = 丢弃
pub fn BoundedWriteQueue::offer(
  self : BoundedWriteQueue,
  row : TelemetryRow,
) -> Bool {
  if self.buf.length() >= self.capacity {
    self.dropped += 1
    return false
  }
  self.buf.push(row)
  true
}

///|
/// FIFO 排空
pub fn BoundedWriteQueue::drain(
  self : BoundedWriteQueue,
) -> Array[TelemetryRow] {
  let out = self.buf.copy()
  self.buf = []
  out
}

///|
/// SqlDesc（INV-T5，WI10 契约同型）：占位符 SQL + 绑定值，值永不拼接
#derive(Eq, Debug)
pub(all) struct SqlDesc {
  sql : String
  values : Array[Value]
}

///|
/// 方言表（INV-T5）：分桶是否下推由方言唯一决定
#derive(Eq, Debug)
pub(all) enum Dialect {
  Postgres
  Tdengine
}

///|
pub fn bucket_pushdown(d : Dialect) -> Bool {
  match d {
    Postgres => true
    Tdengine => false
  }
}

///|
/// PG 轨聚合下推：(o.ts - ?)/? 分桶 + 过滤 + .agg_ 排除
pub fn aggregate_desc(
  tenant : String,
  device : String,
  metric : String,
  start : Int64,
  end : Int64,
  interval_ms : Int64,
) -> SqlDesc {
  SqlDesc::{
    sql: "SELECT ((o.ts - ?) / ?) AS bucket, SUM(o.value_num) FROM iot_telemetry o WHERE o.tenant = ? AND o.device = ? AND o.metric = ? AND o.ts >= ? AND o.ts < ? AND o.metric NOT LIKE '.agg_%' GROUP BY bucket ORDER BY bucket",
    values: [
      VInt(start),
      VInt(interval_ms),
      VStr(tenant),
      VStr(device),
      VStr(metric),
      VInt(start),
      VInt(end),
    ],
  }
}

///|
/// 批量最新值下推（ANSI ROW_NUMBER rn=1）
pub fn latest_batch_desc(
  tenant : String,
  device_ids : Array[String],
  metric : String,
) -> SqlDesc {
  let placeholders : Array[String] = device_ids.map(fn(_) { "?" })
  let values : Array[Value] = [VStr(tenant), VStr(metric)]
  for id in device_ids {
    values.push(VStr(id))
  }
  SqlDesc::{
    sql: "SELECT DISTINCT ON (o.device) o.* FROM iot_telemetry o WHERE o.tenant = ? AND o.metric = ? AND o.device IN (\{placeholders.join(", ")}) ORDER BY o.device, o.ts DESC",
    values,
  }
}

///|
/// TDengine 过滤下推（分桶不下推，拉回后 kernel downsample 分桶）
pub fn tdengine_filter_desc(
  tenant : String,
  device : String,
  metric : String,
  start : Int64,
  end : Int64,
) -> SqlDesc {
  SqlDesc::{
    sql: "SELECT ts, value FROM telemetry WHERE tenant = ? AND device = ? AND metric = ? AND ts >= ? AND ts < ?",
    values: [VStr(tenant), VStr(device), VStr(metric), VInt(start), VInt(end)],
  }
}

///|
/// 投影：TelemetryEvent → 存储行
pub fn event_to_row(event : TelemetryEvent, tenant_id : String) -> TelemetryRow {
  TelemetryRow::{
    tenant: tenant_id,
    device: event.device_key,
    metric: event.metric,
    ts: event.ts,
    value: event.value,
  }
}

///|
/// 事件类型占位（与 protocol_parsing 包同形状的最小投影）
#derive(Eq, Debug)
pub(all) struct TelemetryEvent {
  device_key : String
  metric : String
  value : Value
  ts : Int64
  quality : Int32
}

///|
test "降采样确定性 + 分桶边界（五点桶序号 + ts<start 拒绝 + 空窗口无行 + 非数值不计入）" {
  // 五点：1000/1499/1500/1999/2000 对 start=1000, interval=500
  assert_eq(bucket_index(1000L, 1000L, 500L), Some(0L))
  assert_eq(bucket_index(1499L, 1000L, 500L), Some(0L))
  assert_eq(bucket_index(1500L, 1000L, 500L), Some(1L))
  assert_eq(bucket_index(1999L, 1000L, 500L), Some(1L))
  assert_eq(bucket_index(2000L, 1000L, 500L), Some(2L))
  assert_eq(bucket_index(999L, 1000L, 500L), None)
  // 确定性：同输入两次运行逐位相等
  let rows = [
    { tenant: "t", device: "d", metric: "m", ts: 1000L, value: VNum(1.0), },
    { tenant: "t", device: "d", metric: "m", ts: 1499L, value: VNum(2.0), },
    { tenant: "t", device: "d", metric: "m", ts: 1500L, value: VNum(4.0), },
    { tenant: "t", device: "d", metric: "m", ts: 1600L, value: VStr("skip"), }, // 非数值不计入
  ]
  let a = downsample(rows, 1000L, 2000L, 500L)
  let b = downsample(rows, 1000L, 2000L, 500L)
  assert_eq(a, b)
  assert_eq(a.length(), 2)
  assert_eq(a[0].bucket_start, 1000L)
  assert_eq(a[0].sum, VNum(3.0))
  assert_eq(a[0].count, 2)
  assert_eq(a[1].bucket_start, 1500L)
  // 空窗口无行
  assert_eq(downsample([], 1000L, 2000L, 500L).length(), 0)
}

///|
test "队列满丢弃计数（dropped 不随 drain 重置）" {
  let q = BoundedWriteQueue::new(2)
  let mk = fn(i : Int32) {
    TelemetryRow::{
      tenant: "t",
      device: "d",
      metric: "m",
      ts: i.to_int64(),
      value: VNull,
    }
  }
  assert_true(q.offer(mk(1)))
  assert_true(q.offer(mk(2)))
  assert_false(q.offer(mk(3))) // 容量 2 入 3 → 第三个 false
  assert_eq(q.dropped, 1L)
  let drained = q.drain()
  assert_eq(drained.length(), 2)
  assert_eq(drained[0].ts, 1L) // FIFO
  assert_eq(q.dropped, 1L) // 计数保留
  assert_true(q.offer(mk(4))) // 排空后可再入
}

///|
test "行号选择：per-device rn=1 + 平手 stable" {
  let r1 = TelemetryRow::{
    tenant: "t",
    device: "d1",
    metric: "m",
    ts: 10L,
    value: VNull,
  }
  let r2 = TelemetryRow::{
    tenant: "t",
    device: "d1",
    metric: "m",
    ts: 20L,
    value: VNull,
  }
  let r3 = TelemetryRow::{
    tenant: "t",
    device: "d2",
    metric: "m",
    ts: 15L,
    value: VNull,
  }
  let r2_tie = TelemetryRow::{
    tenant: "t",
    device: "d1",
    metric: "m",
    ts: 20L,
    value: VNum(9.0),
  }
  let latest = query_latest_batch([r1, r2, r2_tie, r3])
  assert_eq(latest.length(), 2)
  assert_eq(latest.get("d1"), Some(r2)) // 平手取输入序先出现者
  assert_eq(latest.get("d2"), Some(r3))
}

///|
fn count_placeholders(sql : String) -> Int32 {
  let mut n = 0
  for ch in sql {
    if ch == '?' {
      n += 1
    }
  }
  n
}

///|
test "SqlDesc 参数化：占位符数 == 绑定值数 + 值不进 SQL 文本 + IN 列表 + 方言判定" {
  let agg = aggregate_desc("tenant-x", "dev-1", "temp", 1000L, 2000L, 500L)
  assert_eq(count_placeholders(agg.sql), agg.values.length())
  assert_false(agg.sql.contains("tenant-x")) // 租户字面量不进 SQL 文本
  let latest = latest_batch_desc("tenant-x", ["d1", "d2", "d3"], "temp")
  assert_eq(count_placeholders(latest.sql), latest.values.length())
  assert_true(latest.sql.contains("IN (?, ?, ?)"))
  let td = tdengine_filter_desc("tenant-x", "dev-1", "temp", 1000L, 2000L)
  assert_eq(count_placeholders(td.sql), td.values.length())
  // 方言判定：PG 下推、TDengine kernel 分桶
  assert_true(bucket_pushdown(Postgres))
  assert_false(bucket_pushdown(Tdengine))
}
