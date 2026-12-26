/// WI32 契约验收测试（plan Phase 2 清单 ①–⑥ 逐条对应，owner 方案 02-time-series.md
/// §6 A-1…A-10 中 WI32 落地子集 + §4 语义规格）：
/// ① 降采样确定性（INV-T6/A-2：同输入序列多次求值恒等）
/// ② 分桶边界（INV-T2/A-3：ts==start / ts==start+intervalMs / 窗口末尾正反例，
///    整数除法截断语义）+ A-3 显式拒绝（ts<start / 非数值 INV-T7 / 空窗口 / .agg_）
/// ③ A-5 最新值查询（query_latest_batch per-device rn=1 + stable 平手，INV-T3）
/// ④ 下推 SQL（A-6：PG ROW_NUMBER rn=1 子查询 + TDengine 拉回分桶过滤形态，
///    参数化 INV-T5——值不进 SQL 文本）
/// ⑤ 背压（INV-T4/A-4：队列满丢弃计数递增不静默）
/// ⑥ 逐位一致对拍向量（INV-T1：kernel 分桶/降采样 vs 两族 SQL 语义预期断言；
///    R-1 avg ULP 容差口径登记；真连对拍偏离 owner A-7 字面 exit-0 标准已登记于
///    plan ## Deferred But Adjudicated）
/// 另有结构面 1 测试（分桶辅助：占位符计数与 Int64 文本化，bucket.mbt 内）。

///|
fn row(
  device : String,
  metric : String,
  ts : Int64,
  v : Double?,
) -> TelemetryRow {
  {
    tenant_id: "tenant-a",
    device_id: device,
    metric_name: metric,
    ts,
    value: v,
  }
}

///|
fn assert_agg(
  got : AggRow,
  device : String,
  metric : String,
  bucket : Int64,
  ws : Int64,
  we : Int64,
  count : Int64,
  sum : Double,
  max : Double,
  min : Double,
) -> Unit raise {
  assert_eq(got.device_id, device)
  assert_eq(got.metric_name, metric)
  assert_eq(got.bucket, bucket)
  assert_eq(got.window_start, ws)
  assert_eq(got.window_end, we)
  assert_eq(got.count, count)
  assert_eq(got.sum, sum)
  assert_eq(got.max, max)
  assert_eq(got.min, min)
}

///|
/// ⑥ 对拍向量组输入（注释化向量表；[start,end)=[1000,3000)，intervalMs=500）：
/// | # | device | metric       | ts   | value | 说明 |
/// |---|--------|--------------|------|-------|------|
/// | 1 | dev1   | temp         | 1000 | 1.5   | 桶 0 下界（ts==start） |
/// | 2 | dev1   | temp         | 1499 | 2.5   | 桶 0（截断语义 499/500=0） |
/// | 3 | dev1   | temp         | 1500 | 3.0   | 桶 1 下界（ts==start+intervalMs） |
/// | 4 | dev1   | temp         | 2000 | 4.0   | 桶 2 下界 |
/// | 5 | dev1   | temp         | 999  | 9.9   | ts<start → 拒绝（不入任何桶） |
/// | 6 | dev1   | temp         | 1600 | None  | 非数值 → INV-T7 排除 |
/// | 7 | dev1   | temp.agg_1h  | 1200 | 100.0 | `.agg_` → INV-T7 排除 |
/// | 8 | dev2   | hum          | 1400 | 10.0  | 桶 0（跨设备隔离） |
/// | 9 | dev1   | temp         | 3000 | 5.0   | ts==end → 排除（[start,end) 半开） |
/// 预期（升序）：dev1/temp 桶0(count=2,sum=4.0,max=2.5,min=1.5,ws=1000) /
/// 桶1(count=1,sum=3.0,ws=1500) / 桶2(count=1,sum=4.0,ws=2000)；
/// dev2/hum 桶0(count=1,sum=10.0,max=min=10.0,ws=1000)。
/// R-1 口径登记：对拍逐位面 = bucket/count/sum/max/min（本包 AggRow 无 avg 列，
/// avg=sum/count 允许 ULP 级偏差）；真连对拍归生产化后续（A-7 偏离已登记 Deferred）。
fn vector_rows() -> Array[TelemetryRow] {
  [
    row("dev1", "temp", 1000L, Some(1.5)),
    row("dev1", "temp", 1499L, Some(2.5)),
    row("dev1", "temp", 1500L, Some(3.0)),
    row("dev1", "temp", 2000L, Some(4.0)),
    row("dev1", "temp", 999L, Some(9.9)),
    row("dev1", "temp", 1600L, None),
    row("dev1", "temp.agg_1h", 1200L, Some(100.0)),
    row("dev2", "hum", 1400L, Some(10.0)),
    row("dev1", "temp", 3000L, Some(5.0)),
  ]
}

///|
/// ① 降采样确定性（INV-T6/A-2）：同一输入序列多次求值结果恒等（逐位）。
test "① 降采样确定性：同输入序列三次求值逐位恒等" {
  let rows = vector_rows()
  let r1 = downsample(rows, 1000L, 3000L, 500L)
  let r2 = downsample(rows, 1000L, 3000L, 500L)
  let r3 = downsample(rows, 1000L, 3000L, 500L)
  assert_eq(r1.length(), 4)
  assert_eq(agg_array_eq_bits(r1, r2), true)
  assert_eq(agg_array_eq_bits(r2, r3), true)
  // 首桶逐位面：bucket/count/sum/max/min（INV-T1 对拍面）
  assert_agg(r1[0], "dev1", "temp", 0L, 1000L, 1500L, 2L, 4.0, 2.5, 1.5)
}

///|
/// ② 分桶边界（INV-T2/A-3）：ts==start / ts==start+intervalMs / 窗口末尾正反例，
/// 整数除法截断语义；窗口起点 start + n*intervalMs。
test "② 分桶边界：ts==start/start+intervalMs/截断语义/窗口末尾归属" {
  // 桶序号：整数除法截断（1499 与 1500 跨桶）
  match bucket_index(1000L, 1000L, 500L) {
    Some(b) => assert_eq(b, 0L)
    None => fail("ts==start must map to bucket 0")
  }
  match bucket_index(1499L, 1000L, 500L) {
    Some(b) => assert_eq(b, 0L)
    None => fail("ts==1499 must map to bucket 0")
  }
  match bucket_index(1500L, 1000L, 500L) {
    Some(b) => assert_eq(b, 1L)
    None => fail("ts==start+intervalMs must map to bucket 1")
  }
  match bucket_index(2999L, 1000L, 500L) {
    Some(b) => assert_eq(b, 3L)
    None => fail("ts==2999 must map to bucket 3")
  }
  // 窗口起点对齐：start + n*intervalMs（窗口终点 = 起点 + intervalMs）
  assert_eq(window_start(0L, 1000L, 500L), 1000L)
  assert_eq(window_start(2L, 1000L, 500L), 2000L)
  // 窗口末尾归属正反例：ts==end 排除（半开 [start,end)）
  let only_end = [row("dev1", "temp", 3000L, Some(7.0))]
  assert_eq(downsample(only_end, 1000L, 3000L, 500L).length(), 0)
  let in_window = [row("dev1", "temp", 2999L, Some(7.0))]
  let got = downsample(in_window, 1000L, 3000L, 500L)
  assert_eq(got.length(), 1)
  assert_agg(got[0], "dev1", "temp", 3L, 2500L, 3000L, 1L, 7.0, 7.0, 7.0)
}

///|
/// ② A-3 显式拒绝（INV-T7）：ts<start 拒绝、非数值排除、空窗口、`.agg_` 排除、
/// interval_ms<=0 拒绝（bucket_index None + downsample 空输出）。
test "② A-3 显式拒绝：ts<start/非数值/空窗口/.agg_/interval<=0" {
  // ts < start 拒绝（bucket_index None；downsample 同面排除）
  match bucket_index(999L, 1000L, 500L) {
    Some(_) => fail("ts<start must be rejected")
    None => ()
  }
  let before = [row("dev1", "temp", 999L, Some(9.9))]
  assert_eq(downsample(before, 1000L, 3000L, 500L).length(), 0)
  // interval_ms <= 0 显式拒绝（无除零/负窗口）
  match bucket_index(2000L, 1000L, 0L) {
    Some(_) => fail("interval_ms<=0 must be rejected")
    None => ()
  }
  match bucket_index(2000L, 1000L, -500L) {
    Some(_) => fail("negative interval_ms must be rejected")
    None => ()
  }
  assert_eq(downsample(vector_rows(), 1000L, 3000L, 0L).length(), 0)
  // 空窗口不产生结果行（区间内无数据 + end<=start）
  let none_in_range = [row("dev1", "temp", 500L, Some(1.0))]
  assert_eq(downsample(none_in_range, 1000L, 3000L, 500L).length(), 0)
  assert_eq(downsample(vector_rows(), 3000L, 3000L, 500L).length(), 0)
  assert_eq(downsample(vector_rows(), 3000L, 1000L, 500L).length(), 0)
  // 非数值排除（INV-T7：仅数值计入聚合）
  let non_numeric = [row("dev1", "temp", 1200L, None)]
  assert_eq(downsample(non_numeric, 1000L, 3000L, 500L).length(), 0)
  // `.agg_` 排除（INV-T7：防重复聚合）
  let agg_rows = [row("dev1", "temp.agg_1h", 1200L, Some(100.0))]
  assert_eq(downsample(agg_rows, 1000L, 3000L, 500L).length(), 0)
  let agg_suffix = [row("dev1", "xx.agg_5m", 1200L, Some(1.0))]
  assert_eq(downsample(agg_suffix, 1000L, 3000L, 500L).length(), 0)
}

///|
/// ③ A-5 最新值查询（INV-T3）：per-device rn=1（ts 最大）+ stable 平手
/// （同 device 同 ts 取输入序先出现者）+ devices 序输出/越面行排除。
test "③ A-5 最新值查询：per-device rn=1 + stable 平手" {
  let r1 = row("dev1", "temp", 100L, Some(1.0))
  let r2 = row("dev1", "temp", 200L, Some(2.0))
  let r2_dup = row("dev1", "temp", 200L, Some(3.0))
  let r3 = row("dev2", "hum", 50L, Some(4.0))
  let r4 = row("dev4", "pres", 999L, Some(5.0))
  let got = query_latest_batch([r1, r2, r2_dup, r3, r4], [
    "dev1", "dev2", "dev3",
  ])
  // dev1：rn=1 = ts 最大（200）；平手取输入序先出现者（value=2.0，非 3.0）
  assert_eq(got.length(), 2)
  assert_eq(got[0].device_id, "dev1")
  assert_eq(got[0].ts, 200L)
  assert_eq(got[0].value, Some(2.0))
  // dev2：唯一行即 rn=1
  assert_eq(got[1].device_id, "dev2")
  assert_eq(got[1].ts, 50L)
  // dev3 无数据 → 跳过；dev4 不在 devices → 排除
  // 平手裁决与传入序无关（stable 钉死）：逆转输入序后仍取先出现者=后输入的 r2
  let got_rev = query_latest_batch([r1, r2_dup, r2, r3], ["dev1"])
  assert_eq(got_rev.length(), 1)
  assert_eq(got_rev[0].value, Some(3.0))
}

///|
/// ④ 下推 SQL（A-6/INV-T5）：PG ROW_NUMBER rn=1 子查询与 PG 分桶下推 +
/// TDengine 拉回分桶过滤形态；参数化——占位符数==绑定值数，值不进 SQL 文本；
/// 方言判定 bucket_pushdown 一位收敛。
test "④ 下推 SQL：PG ROW_NUMBER 子查询（参数化，值不进文本）" {
  let desc = latest_pushdown_pg("tenant-a", ["d1", "d2"], "temp")
  // ANSI ROW_NUMBER rn=1 子查询形态（PgTelemetryStore.java:263-271 同构，非 DISTINCT ON）
  assert_eq(
    contains_str(
      desc.sql,
      "row_number() over (partition by o.device_id order by o.ts desc) as rn",
    ),
    true,
  )
  assert_eq(contains_str(desc.sql, "where t.rn = 1"), true)
  assert_eq(contains_str(desc.sql, "DISTINCT ON"), false)
  // IN 列表占位符与设备数一致 + 绑定值序 = tenant, d1, d2, metric
  assert_eq(sql_desc_parameterized(desc), true)
  assert_eq(desc.values.length(), 4)
  assert_eq(desc.values[1], SVStr("d1"))
  assert_eq(desc.values[3], SVStr("temp"))
  // 值不进 SQL 文本（INV-T5）
  assert_eq(contains_str(desc.sql, "tenant-a"), false)
  assert_eq(contains_str(desc.sql, "d1"), false)
  assert_eq(contains_str(desc.sql, "temp"), false)
  // 同设备数 → 同 SQL 形态（生成纯函数确定性）
  let desc2 = latest_pushdown_pg("tenant-a", ["d1", "d2"], "temp")
  assert_eq(desc.sql == desc2.sql, true)
}

///|
/// ④ 下推 SQL：PG 分桶下推（aggregate_desc）+ TDengine 拉回分桶过滤形态
/// （bucket_pushdown_tdengine = tdengine_filter_desc；无 INTERVAL）。
test "④ 下推 SQL：PG 分桶下推 + TDengine 拉回过滤（无 INTERVAL，参数化）" {
  // 方言判定：一位收敛（owner §3c-A）
  assert_eq(bucket_pushdown(Postgres), true)
  assert_eq(bucket_pushdown(Tdengine), false)
  // PG 轨：(o.ts - ?)/? 分桶表达式下推 + `.agg_` 排除 + value 非空（:374-389 同构）
  let pg = aggregate_desc("tenant-a", "d1", "temp", 1000L, 3000L, 500L)
  assert_eq(contains_str(pg.sql, "(o.ts - ?) / ? as bucket"), true)
  assert_eq(contains_str(pg.sql, "not like '%.agg_%'"), true)
  assert_eq(contains_str(pg.sql, "value_double is not null"), true)
  assert_eq(sql_desc_parameterized(pg), true)
  assert_eq(pg.values.length(), 7)
  assert_eq(contains_str(pg.sql, "1000"), false)
  // TDengine 轨：仅过滤下推，无 INTERVAL，拉回 (ts, value_double)（:40-42 裁决）
  let td = bucket_pushdown_tdengine("tenant-a", "d1", "temp", 1000L, 3000L)
  assert_eq(contains_str(td.sql, "INTERVAL"), false)
  assert_eq(contains_str(td.sql, "ts >= ?"), true)
  assert_eq(contains_str(td.sql, "ts < ?"), true)
  assert_eq(contains_str(td.sql, "select ts, value_double from"), true)
  assert_eq(sql_desc_parameterized(td), true)
  assert_eq(td.values.length(), 5)
  assert_eq(contains_str(td.sql, "tenant-a"), false)
  assert_eq(contains_str(td.sql, "3000"), false)
  // tdengine_filter_desc = bucket_pushdown_tdengine 实名别名（同一 SQL 形态逐字相等）
  let td_alias = tdengine_filter_desc("tenant-a", "d1", "temp", 1000L, 3000L)
  assert_eq(td.sql == td_alias.sql, true)
  assert_eq(td.values == td_alias.values, true)
}

///|
/// ⑤ 背压（INV-T4/A-4）：容量边界、队列满丢弃计数递增不静默、drain FIFO、
/// 丢弃计数不随 drain 重置、排空后可再入。
test "⑤ 背压：队列满丢弃计数递增不静默（capacity=2 三件套）" {
  let q = match BoundedWriteQueue::new(2) {
    Ok(q) => q
    Err(_) => fail("capacity=2 must construct")
  }
  match BoundedWriteQueue::new(0) {
    Err(_) => ()
    Ok(_) => fail("capacity=0 must be rejected")
  }
  let r1 = row("dev1", "temp", 1L, Some(1.0))
  let r2 = row("dev1", "temp", 2L, Some(2.0))
  let r3 = row("dev1", "temp", 3L, Some(3.0))
  assert_eq(q.offer(r1), true)
  assert_eq(q.offer(r2), true)
  // 队列满：即刻成败拒绝（AbortPolicy 非阻塞同族），丢弃计数递增（可观测，不静默）
  assert_eq(q.offer(r3), false)
  assert_eq(q.dropped_count(), 1L)
  // drain FIFO 排空；dropped 不清零（INV-T4）
  let drained = q.drain()
  assert_eq(drained.length(), 2)
  assert_eq(drained[0].ts, 1L)
  assert_eq(drained[1].ts, 2L)
  assert_eq(q.drain().length(), 0)
  assert_eq(q.dropped_count(), 1L)
  // 排空后可再入；计数继续保留（不随 drain 重置）
  let r4 = row("dev1", "temp", 4L, Some(4.0))
  assert_eq(q.offer(r4), true)
  assert_eq(q.dropped_count(), 1L)
  // 再次溢出：r4 占一槽，第 6 行入队成功、第 7 行拒绝（计数累加至 2）
  assert_eq(q.offer(row("dev1", "temp", 5L, Some(5.0))), true)
  assert_eq(q.offer(row("dev1", "temp", 6L, Some(6.0))), false)
  assert_eq(q.dropped_count(), 2L)
}

///|
/// ⑥ 逐位一致对拍向量（INV-T1）：kernel 降采样结果 vs 两族 SQL 语义预期断言——
/// PG 轨语义面（分桶表达式 (ts-?)/? + window_start=start+bucket*intervalMs，
/// PgTelemetryStore.java:383-385）与 TDengine 轨语义面（过滤下推拉回 (ts,value)
/// 后 kernel bucketRows 分桶，TdengineTelemetryStore.java:550-565）对同一向量
/// 逐位一致（bucket/count/sum/max/min）；R-1 avg ULP 容差口径登记（AggRow 无
/// avg 列）；真连对拍偏离 owner A-7 字面 exit-0 标准已登记 plan Deferred。
test "⑥ 逐位一致对拍向量：kernel vs PG/TDengine 两族 SQL 语义预期" {
  let rows = vector_rows()
  let start = 1000L
  let end = 3000L
  let interval = 500L
  // kernel 轨（TDengine 拉回执行路径：过滤下推后 kernel 分桶）
  let kernel = downsample(rows, start, end, interval)
  assert_eq(kernel.length(), 4)
  // PG 轨语义预期：逐向量人工核算值（向量表见 vector_rows 注释）逐位断言
  assert_agg(kernel[0], "dev1", "temp", 0L, 1000L, 1500L, 2L, 4.0, 2.5, 1.5)
  assert_agg(kernel[1], "dev1", "temp", 1L, 1500L, 2000L, 1L, 3.0, 3.0, 3.0)
  assert_agg(kernel[2], "dev1", "temp", 2L, 2000L, 2500L, 1L, 4.0, 4.0, 4.0)
  assert_agg(kernel[3], "dev2", "hum", 0L, 1000L, 1500L, 1L, 10.0, 10.0, 10.0)
  // SQL 形态派生不变量：window_start = start + bucket*intervalMs、
  // window_end = window_start + intervalMs（两族共同的窗口起点对齐语义，INV-T2）
  for agg in kernel {
    assert_eq(agg.window_start, window_start(agg.bucket, start, interval))
    assert_eq(
      agg.window_end,
      window_start(agg.bucket, start, interval) + interval,
    )
    assert_eq(agg.bucket, (agg.window_start - start) / interval)
  }
  // TDengine 轨语义面：拉回行集 = tdengine_filter_desc 过滤语义
  // （ts ∈ [start,end) 且 value 非空）→ kernel 分桶 → 与 PG 轨预期逐位一致（INV-T1）
  let pulled_back : Array[TelemetryRow] = []
  for r in rows {
    if r.ts >= start && r.ts < end {
      match r.value {
        Some(_) => pulled_back.push(r)
        None => ()
      }
    }
  }
  let td_rail = downsample(pulled_back, start, end, interval)
  assert_eq(agg_array_eq_bits(td_rail, kernel), true)
  // kernel 侧再跑一遍（模拟对拍基准复现）：逐位恒等（INV-T6）
  assert_eq(
    agg_array_eq_bits(downsample(rows, start, end, interval), kernel),
    true,
  )
}
