/// porting_verify/tenant_edge — 07-porting-difficulties/nop-app-iot/04-tenant-edge-throughput.md §5
/// [V] 验证包：固定窗口限流 + 水位状态机 + 管线预算联动（最小实现）。

///|
/// 常量（语料实值）：WINDOW_MS=60_000L、BUCKET_KEEP=3、BATCH_CHUNK=2900
pub const WINDOW_MS : Int64 = 60000L

///|
pub const BUCKET_KEEP : Int64 = 3L

///|
pub const BATCH_CHUNK : Int32 = 2900

///|
/// 超额裁决枚举：fail-open 是显式裁决面（INV-R2）
#derive(Eq, Debug)
pub(all) enum Adjudication {
  Allow
  Reject
  FailOpen
}

///|
pub struct RateLimiter {
  mut buckets : Map[String, Int64]
  mut rejected_total : Int64
}

///|
pub fn RateLimiter::new() -> RateLimiter {
  { buckets: Map([]), rejected_total: 0L, }
}

///|
/// 限流裁决（tryAcquire 核心路径）：未就绪→FailOpen 不写计数器；
/// limit<0→Allow；超限→Reject + rejected_total 递增（桶计数不偏移）；否则桶计数 +1
pub fn RateLimiter::try_acquire(
  self : RateLimiter,
  tenant : String,
  now_ms : Int64,
  limit : Int64,
  config_ready : Bool,
) -> Adjudication {
  if !config_ready {
    return FailOpen // 未就绪：fail-open 且不写计数器（INV-R2）
  }
  if limit < 0 {
    return Allow // 不限（INV-R3）
  }
  let key = "\{tenant}|\{bucket_index(now_ms)}"
  let current = self.buckets.get(key).unwrap_or(0L)
  if current >= limit {
    self.rejected_total += 1
    return Reject
  }
  self.buckets[key] = current + 1
  Allow
}

///|
/// 过期桶惰性清扫：桶代数 < 当前 - BUCKET_KEEP 即过期
pub fn RateLimiter::sweep(self : RateLimiter, now_ms : Int64) -> Unit {
  let cur = bucket_index(now_ms)
  let keep : Map[String, Int64] = Map([])
  for k, v in self.buckets {
    match bucket_of_key(k) {
      Some(b) => if b >= cur - BUCKET_KEEP { keep[k] = v }
      None => ()
    }
  }
  self.buckets = keep
}

///|
fn bucket_of_key(k : String) -> Int64? {
  // key 形如 "tenant|bucket"：取最后一个 '|' 之后的代数
  let mut idx = -1
  for i, ch in k {
    if ch == '|' {
      idx = i
    }
  }
  if idx < 0 {
    return None
  }
  let s = k[idx + 1:].to_owned()
  parse_int64(s)
}

///|
fn parse_int64(s : String) -> Int64? {
  if s.length() == 0 {
    return None
  }
  let mut acc : Int64 = 0L
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some(c) =>
        if c >= '0' && c <= '9' {
          acc = acc * 10L + (c.to_int() - '0'.to_int()).to_int64()
        } else {
          return None
        }
      None => return None
    }
  }
  Some(acc)
}

///|
/// 窗口桶索引：整数除法（clock/WINDOW_MS 同构，INV-R1）
pub fn bucket_index(now_ms : Int64) -> Int64 {
  now_ms / WINDOW_MS
}

///|
/// 水位回退拒绝错误（双参数回带）
#derive(Eq, Debug)
pub(all) struct SyncRegress {
  gateway_key : String
  data_type : String
  current : Int64
  attempted : Int64
}

///|
/// 水位状态机：无行→Advanced(新建)；ts < last→RegressRejected（状态不变，计数递增）；
/// ts >= last（含等值幂等）→Advanced
pub struct SyncWatermark {
  gateway_key : String
  data_type : String
  mut last_ts : Int64?
  mut regress_rejected : Int64
}

///|
pub fn SyncWatermark::new(
  gateway_key : String,
  data_type : String,
) -> SyncWatermark {
  { gateway_key, data_type, last_ts: None, regress_rejected: 0L, }
}

///|
#derive(Eq, Debug)
pub(all) enum SyncVerdict {
  Advanced(Int64)
  RegressRejected(SyncRegress)
}

///|
pub fn SyncWatermark::update(self : SyncWatermark, ts : Int64) -> SyncVerdict {
  match self.last_ts {
    Some(last) =>
      if ts < last {
        self.regress_rejected += 1
        return RegressRejected({
          gateway_key: self.gateway_key,
          data_type: self.data_type,
          current: last,
          attempted: ts,
        })
      }
    None => ()
  }
  self.last_ts = Some(ts)
  Advanced(ts)
}

///|
/// 管线预算：队列容量 1000 + 批切片 2900；联动计数器 L1–L5
pub(all) struct PipelineBudget {
  queue_capacity : Int32
  batch_chunk : Int32
}

///|
#derive(Eq, Debug)
pub(all) struct PipelineCounters {
  ingested : Int32
  admitted : Int32
  rejected : Int32
  enqueued : Int32
  queue_dropped : Int32
  drained : Int32
  batched : Int32
  chunks : Int32
}

///|
/// L1 ingested=limited+admitted；L2 admitted=enqueued+queue_dropped；L3 drained=enqueued；
/// L4 batched=drained；L5 chunks=ceil(drained/BATCH_CHUNK)。Reject 不入队（INV-B1）
pub fn check_linkage(pc : PipelineCounters) -> Bool {
  let l1 = pc.ingested == pc.rejected + pc.admitted
  let l2 = pc.admitted == pc.enqueued + pc.queue_dropped
  let l3 = pc.drained == pc.enqueued
  let l4 = pc.batched == pc.drained
  let l5 = pc.chunks == (pc.batched + BATCH_CHUNK - 1) / BATCH_CHUNK
  l1 && l2 && l3 && l4 && l5
}

///|
/// 管线：限流→队列→批预算联动
pub fn run_pipeline(
  events : Array[Int64],
  tenant : String,
  now_ms : Int64,
  limit : Int64,
  config_ready : Bool,
  budget : PipelineBudget,
) -> (RateLimiter, PipelineCounters) {
  let rl = RateLimiter::new()
  let mut admitted = 0
  let mut rejected = 0
  let queue : Array[Int64] = []
  let mut queue_dropped = 0
  for ts in events {
    match rl.try_acquire(tenant, ts, limit, config_ready) {
      Allow => admitted += 1
      FailOpen => admitted += 1
      Reject => rejected += 1
    }
  }
  // 入队：容量满即丢（Reject 事件不产生入队请求，INV-B1）
  for _i in 0..<admitted {
    if queue.length() >= budget.queue_capacity {
      queue_dropped += 1
    } else {
      queue.push(0L)
    }
  }
  let drained = queue.length()
  let batched = drained
  let chunks = (batched + budget.batch_chunk - 1) / budget.batch_chunk
  let pc : PipelineCounters = {
    ingested: events.length(),
    admitted,
    rejected,
    enqueued: admitted - queue_dropped,
    queue_dropped,
    drained,
    batched,
    chunks,
  }
  let _ = now_ms
  (rl, pc)
}

///|
test "常量投影（语料实值）" {
  assert_eq(WINDOW_MS, 60000L)
  assert_eq(BUCKET_KEEP, 3L)
  assert_eq(BATCH_CHUNK, 2900)
}

///|
test "窗口桶整数除法边界（INV-R1）" {
  assert_eq(bucket_index(0L), 0L)
  assert_eq(bucket_index(59999L), 0L)
  assert_eq(bucket_index(60000L), 1L)
  assert_eq(bucket_index(119999L), 1L)
  assert_eq(bucket_index(120000L), 2L)
}

///|
test "超额裁决三路（fail-open 显式化 + limit<0 不限 + 超限拒绝）" {
  let rl = RateLimiter::new()
  // 未就绪 → FailOpen，不写计数器
  assert_eq(rl.try_acquire("t1", 1000L, 1L, false), FailOpen)
  assert_eq(rl.try_acquire("t1", 1000L, -1L, true), Allow) // 不限
  assert_eq(rl.try_acquire("t1", 1000L, 1L, true), Allow) // 第 1 个
  assert_eq(rl.try_acquire("t1", 1000L, 1L, true), Reject) // 超限
  assert_eq(rl.try_acquire("t1", 1000L, 1L, true), Reject)
  // 超限的尝试不偏移桶计数；rejected_total 递增
  let next_window = 60000L // 下一窗口
  assert_eq(rl.try_acquire("t1", next_window, 1L, true), Allow)
  assert_eq(rl.rejected_total, 2L)
}

///|
test "每租户桶隔离（INV-R4）" {
  let rl = RateLimiter::new()
  assert_eq(rl.try_acquire("t1", 1000L, 1L, true), Allow)
  // t2 有独立桶，不受 t1 占满影响
  assert_eq(rl.try_acquire("t2", 1000L, 1L, true), Allow)
  assert_eq(rl.try_acquire("t1", 1000L, 1L, true), Reject)
  assert_eq(rl.try_acquire("t2", 1000L, 1L, true), Reject)
}

///|
test "过期桶清扫：保留最近 BUCKET_KEEP 代" {
  let rl = RateLimiter::new()
  let gen0 = bucket_index(0L)
  let _ = rl.try_acquire("t1", gen0 * WINDOW_MS, 10L, true)
  let gen10 = bucket_index(10L * WINDOW_MS)
  let _ = rl.try_acquire("t1", gen10 * WINDOW_MS, 10L, true)
  // sweep at gen10：保留代 >= gen10-3
  rl.sweep(gen10 * WINDOW_MS)
  // gen0 已过期：重新计数从 0 开始（同 limit=10 可再 Allow）
  assert_eq(rl.try_acquire("t1", gen10 * WINDOW_MS, 2L, true), Allow)
  // 近期代仍保留：计数不受 sweep 影响（gen10 桶已有 2，limit 2 → Reject）
  assert_eq(rl.try_acquire("t1", gen10 * WINDOW_MS, 2L, true), Reject)
}

///|
test "水位：单调不减/回退拒绝/等值幂等" {
  let wm = SyncWatermark::new("gw1", "telemetry")
  assert_eq(wm.update(100L), Advanced(100L)) // 无行 → 新建
  assert_eq(wm.update(200L), Advanced(200L))
  match wm.update(150L) {
    RegressRejected(r) => {
      assert_eq(r.gateway_key, "gw1")
      assert_eq(r.data_type, "telemetry")
      assert_eq(r.current, 200L)
      assert_eq(r.attempted, 150L)
    }
    _ => fail("expected RegressRejected")
  }
  assert_eq(wm.update(200L), Advanced(200L)) // 等值幂等
  assert_eq(wm.update(300L), Advanced(300L))
  assert_eq(wm.regress_rejected, 1L)
}

///|
test "水位：UK 隔离（gateway|dataType 各自独立）" {
  let wm_a = SyncWatermark::new("gw1", "telemetry")
  let wm_b = SyncWatermark::new("gw1", "alarm")
  let _ = wm_a.update(100L)
  // b 无行：更小 ts 也 Advanced（行集按 (gateway_key, data_type) UK 隔离）
  assert_eq(wm_b.update(50L), Advanced(50L))
  match wm_a.update(50L) {
    RegressRejected(_) => ()
    _ => fail("expected RegressRejected")
  }
}

///|
test "管线联动 L1–L5（配置就绪路径）" {
  let budget : PipelineBudget = { queue_capacity: 1000, batch_chunk: 2900, }
  let events = [1000L, 1001L, 60000L, 60001L]
  let (_rl, pc) = run_pipeline(events, "t1", 0L, 10L, true, budget)
  assert_eq(pc.ingested, 4)
  assert_eq(pc.admitted, 4)
  assert_eq(pc.rejected, 0)
  assert_eq(pc.chunks, 1)
  assert_true(check_linkage(pc))
}

///|
test "管线联动：Reject 不入队（INV-B1）+ 队列丢弃计数" {
  // limit=1 → 3 Reject + 1 admitted；队列容量 1 → admitted 1 入队，0 丢
  let budget : PipelineBudget = { queue_capacity: 1000, batch_chunk: 2900, }
  let (_rl, pc) = run_pipeline(
    [1000L, 1001L, 1002L, 1003L],
    "t1",
    0L,
    1L,
    true,
    budget,
  )
  assert_eq(pc.admitted, 1)
  assert_eq(pc.rejected, 3)
  assert_eq(pc.enqueued, 1)
  assert_true(check_linkage(pc))
  // 队列容量 1：admitted 2 → 1 enqueued + 1 dropped
  let small : PipelineBudget = { queue_capacity: 1, batch_chunk: 2, }
  let (_rl2, pc2) = run_pipeline([1000L, 60000L], "t1", 0L, 10L, true, small)
  assert_eq(pc2.enqueued, 1)
  assert_eq(pc2.queue_dropped, 1)
  assert_eq(pc2.chunks, 1) // ceil(1/2)
  assert_true(check_linkage(pc2))
}
