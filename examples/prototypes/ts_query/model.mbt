/// WI32 原型：时序查询模型（examples/prototypes/ts_query/）。
/// 对应 docs/moonbit-guide/07-porting-difficulties/nop-app-iot/02-time-series.md
/// §4 语义规格（分桶/行号选择/背压/SqlDesc）与 §6 A-1…A-10（WI32 落地子集）。
/// 切分线（WI23 裁决）：本包全部纯函数无 IO；真实数据库连接/JDBC 驱动归 host，
/// kernel 只见 SqlDesc 与拉回行集；TDengine 轨分桶拉回 kernel（INTERVAL 不下推）。
/// 本包全部类型为**本包新定义**（WI22/WI8/WI10 的 TelemetryEvent/Value/SqlDesc 正式
/// 定义不在本模块，不可导入——mqtt_codec 先例：局部最小投影，不私跨包依赖）。
/// owner §4 命名表面映射注记：bucket_pushdown / tdengine_filter_desc /
/// aggregate_desc / event_to_row 四表面在本包实名落地；latest_pushdown_pg 与
/// bucket_pushdown_tdengine 为 plan 命名的同型表面（后者=tdengine_filter_desc 别名）。

///|
/// 存储行模型（语料 TelemetryRecord 最小投影：租户/设备/指标/ts/数值）。
/// value = None 表示非数值记录（INV-T7：仅数值计入聚合）。
#derive(Eq)
pub(all) struct TelemetryRow {
  tenant_id : String
  device_id : String
  metric_name : String
  ts : Int64
  value : Double?
}

///|
/// WI22 TelemetryEvent 出口的最小投影（本包新定义，非 WI22 正式类型）。
#derive(Eq)
pub(all) struct TelemetryEvent {
  device_id : String
  metric_name : String
  ts : Int64
  value : Double?
}

///|
/// 分桶聚合行（owner A-7 契约：count/sum/max/min——**非** rn=1 取最新）。
/// 无 avg 列：R-1 口径——avg（=sum/count）允许 ULP 级偏差，不进逐位对拍面；
/// 真连对拍归生产化后续（plan ## Deferred But Adjudicated 已登记偏离）。
pub(all) struct AggRow {
  device_id : String
  metric_name : String
  bucket : Int64
  window_start : Int64
  window_end : Int64
  mut count : Int64
  mut sum : Double
  mut max : Double
  mut min : Double
}

///|
/// 绑定值（INV-T5：SqlDesc.values 元素；本包最小投影，非 WI8 Value 全量）。
#derive(Eq, Debug)
pub(all) enum SqlValue {
  SVStr(String)
  SVInt(Int64)
}

///|
/// SqlDesc（INV-T5，WI10 契约同型）：占位符 SQL + 绑定值，值永不拼接进 SQL 文本。
#derive(Eq, Debug)
pub(all) struct SqlDesc {
  sql : String
  values : Array[SqlValue]
}

///|
/// 方言判定位（owner §3c-A：差异收敛为一位判定；PG=true 分桶表达式下推；
/// TDengine=false 过滤下推 + 拉回 kernel 分桶，TdengineTelemetryStore.java:40-42 裁决）。
#derive(Eq, Debug)
pub(all) enum Dialect {
  Postgres
  Tdengine
}

///|
/// 分桶是否下推（owner §4 命名表面 bucket_pushdown）。
pub fn bucket_pushdown(d : Dialect) -> Bool {
  match d {
    Postgres => true
    Tdengine => false
  }
}

///|
/// 投影：WI22 TelemetryEvent → 存储行（写入口 ITelemetryIngestMessage →
/// writeAsync(TelemetryRecord) 的对应；owner §4 命名表面 event_to_row）。
pub fn event_to_row(event : TelemetryEvent, tenant_id : String) -> TelemetryRow {
  {
    tenant_id,
    device_id: event.device_id,
    metric_name: event.metric_name,
    ts: event.ts,
    value: event.value,
  }
}
