/// 查询下推 SqlDesc 生成（INV-T5 参数化不可退化 + WI19/WI21 二分范式）。
/// PG 轨：过滤/分桶表达式/ROW_NUMBER rn=1 全部下推（PgTelemetryStore.java
/// :263-271 queryLatestBatch / :374-389 aggregate 同构）；
/// TDengine 轨：过滤下推（tag 列+时间窗+value_double 非空），拉回 (ts,value) 后
/// kernel downsample 分桶——TDengine 原生 INTERVAL() 按历元对齐、端界语义与 PG
/// 整数除法不一致故不下推分桶（TdengineTelemetryStore.java:40-42 裁决，
/// bucketRows :550-565 拉回分桶同型）。
/// owner §4 命名表面映射注记：aggregate_desc / tdengine_filter_desc /
/// bucket_pushdown / event_to_row 实名落地于本包与 model.mbt；
/// plan 命名的 latest_pushdown_pg / bucket_pushdown_tdengine 同型对齐。

///|
/// PG 轨聚合下推（owner §4 命名表面 aggregate_desc；PgTelemetryStore.java
/// :374-389 同构）：(o.ts - ?)/? 分桶表达式下推 + 过滤 + `.agg_` 排除 +
/// value_double 非空；绑定值序 = 分桶参数(start, intervalMs)、tenant、
/// device、metric、时间窗(start, end)——值永不进 SQL 文本（INV-T5）。
pub fn aggregate_desc(
  tenant : String,
  device : String,
  metric : String,
  start : Int64,
  end : Int64,
  interval_ms : Int64,
) -> @eql.SqlDesc {
  let values : Array[@value.Value] = [
    VInt(start),
    VInt(interval_ms),
    VStr(tenant),
    VStr(device),
    VStr(metric),
    VInt(start),
    VInt(end),
  ]
  let sql = "select bucket, max(v), min(v), count(*), sum(v) from (select (o.ts - ?) / ? as bucket, o.value_double as v from iot_telemetry_record o where o.nop_tenant_id = ? and o.device_id = ? and o.metric_name = ? and o.ts >= ? and o.ts < ? and o.value_double is not null and o.metric_name not like '%.agg_%') t group by bucket order by bucket asc"
  { sql, values, }
}

///|
/// 批量最新值下推（plan 命名 latest_pushdown_pg；PgTelemetryStore.java:263-271
/// 同构）：ANSI ROW_NUMBER rn=1 子查询，不用 PG 专有 DISTINCT ON；绑定值序 =
/// tenant、device_ids…、metric（语料 args[0]=tenant/中间=设备/末位=metric 同构）；
/// 值永不进 SQL 文本（INV-T5）。
pub fn latest_pushdown_pg(
  tenant : String,
  device_ids : Array[String],
  metric : String,
) -> @eql.SqlDesc {
  let values : Array[@value.Value] = [VStr(tenant)]
  let in_list = StringBuilder()
  for i in 0..<device_ids.length() {
    if i > 0 {
      in_list.write_string(",")
    }
    in_list.write_string("?")
    values.push(VStr(device_ids[i]))
  }
  values.push(VStr(metric))
  let sb = StringBuilder()
  sb.write_string(
    "select device_id, metric_name, ts, value_double from (select o.*, row_number() over (partition by o.device_id order by o.ts desc) as rn from iot_telemetry_record o where o.nop_tenant_id = ? and o.device_id in (",
  )
  sb.write_string(in_list.to_string())
  sb.write_string(
    ") and o.metric_name = ?) t where t.rn = 1 order by t.device_id asc",
  )
  { sql: sb.to_string(), values, }
}

///|
/// TDengine 轨过滤下推（plan 命名 bucket_pushdown_tdengine；owner §4 命名表面
/// tdengine_filter_desc 的别名表面——同一生成器，映射注记防第三命名凭空发明）：
/// 仅过滤下推（tag 列 + 时间窗 + value_double 非空），**无 INTERVAL**——
/// 分桶拉回 kernel（TdengineTelemetryStore.java:40-42 裁决 + :550-565 bucketRows
/// 拉回分桶同型）；值永不进 SQL 文本（INV-T5）。
pub fn bucket_pushdown_tdengine(
  tenant : String,
  device : String,
  metric : String,
  start : Int64,
  end : Int64,
) -> @eql.SqlDesc {
  let values : Array[@value.Value] = [
    VStr(tenant),
    VStr(device),
    VStr(metric),
    VInt(start),
    VInt(end),
  ]
  let sql = "select ts, value_double from iot_telemetry.telemetry where tenant_id = ? and device_id = ? and metric_name = ? and ts >= ? and ts < ? and value_double is not null"
  { sql, values, }
}

///|
/// TDengine 过滤下推（owner §4 命名表面 tdengine_filter_desc）：
/// bucket_pushdown_tdengine 的实名别名（同一 SQL 形态，逐字相等）。
pub fn tdengine_filter_desc(
  tenant : String,
  device : String,
  metric : String,
  start : Int64,
  end : Int64,
) -> @eql.SqlDesc {
  bucket_pushdown_tdengine(tenant, device, metric, start, end)
}
