/// PUBLISH 负载校验（INV-5 拒收面语义保留）：非 JSON / 缺 metric / 缺 value 拒收。
/// 对齐语料 IotMqttHandler.parseJsonPayload 语义（:357 JSON.parse 异常 → null → 拒收）
/// 与 MqttTelemetryIngestor 拒收计数（rejectedPayloads，:186-191 缺 metric/value 拒收）。
/// 本包不 import @vae（评审裁定：无跨包 Value 依赖，负载校验用本地 JSON 检查）；
/// value 以 @json.Json 承载（合法 JSON 即通过，不做 WI22 Value 投影——该投影仅存于
/// WI22 scratch，不可导入；登记为与 owner §3d-C 的落地差异）。

///|
/// 负载校验产物：metric 名 + value（Json 形态）。
#derive(Eq, Debug)
pub(all) struct PayloadCheck {
  metric : String
  value : @json.Json
}

///|
/// 负载校验纯函数：字节 → UTF-8 → JSON → 必填字段检查。
/// - 非 UTF-8/解析异常/非对象 → PayloadNotJson（对齐 parseJsonPayload 返回 null 即拒收）
/// - 缺 `metric`（或非字符串）→ MissingMetric
/// - 缺 `value`（或为 Null）→ MissingValue
/// 空负载：parseJsonPayload 对空字节数组返回 null → 同为拒收（PayloadNotJson）。
pub fn validate_payload(
  payload : FixedArray[Byte]
) -> Result[PayloadCheck, MqttError] {
  if payload.length() == 0 {
    return Err(PayloadNotJson)
  }
  let text = @utf8.decode(Bytes::from_array(payload)) catch {
    _ => return Err(PayloadNotJson)
  }
  let json = @json.parse(text) catch {
    _ => return Err(PayloadNotJson)
  }
  let obj = match json {
    @json.Object(map) => map
    _ => return Err(PayloadNotJson)
  }
  let metric = match obj.get("metric") {
    Some(@json.String(s)) => s
    _ => return Err(MissingMetric)
  }
  let value = match obj.get("value") {
    Some(@json.Null) | None => return Err(MissingValue)
    Some(v) => v
  }
  Ok({ metric, value })
}
