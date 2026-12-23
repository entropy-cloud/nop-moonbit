/// 最新值查询行号选择器（INV-T3，独立 API 面）。
/// 对齐语料 PgTelemetryStore.java:263-271 queryLatestBatch（ANSI ROW_NUMBER
/// `partition by device_id order by ts desc` 取 rn=1，不用 PG 专有 DISTINCT ON）。
/// SQL 侧同 device 同 ts 平手结果非确定（R-2）；MoonBit 侧钉死确定规则：
/// 平手取输入序先出现者（stable），作为双轨对拍基准。

///|
/// 批量最新值选择（owner §4 语义规格 2）：按 device 分区取 ts 最大者（rn=1）；
/// 同 device 同 ts 平手取输入序先出现者（stable，INV-T3）；devices 参数限定
/// 输出面（等价 SQL `device_id in (?, ?, …)`），按 devices 传入序输出，
/// 无数据的设备跳过、不在 devices 内的行排除。
pub fn query_latest_batch(rows : Array[TelemetryRow],
                          devices : Array[String]) -> Array[TelemetryRow] {
  let best : Map[String, TelemetryRow] = Map([])
  let best_ts : Map[String, Int64] = Map([])
  for r in rows {
    match best_ts.get(r.device_id) {
      Some(t) =>
        if r.ts > t {
          best_ts.set(r.device_id, r.ts)
          best.set(r.device_id, r)
        } else {
          // ts < t：非最大；ts == t：平手取输入序先出现者（stable，钉死 INV-T3）
        }
      None => {
        best_ts.set(r.device_id, r.ts)
        best.set(r.device_id, r)
      }
    }
  }
  let out : Array[TelemetryRow] = []
  for d in devices {
    match best.get(d) {
      Some(r) => out.push(r)
      None => ()
    }
  }
  out
}
