/// WI31 原型：MQTT v3.1.1 报文编解码纯函数子集（examples/prototypes/mqtt_codec/）。
/// 对应 docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md
/// §4 切分线（负载校验/topic 路由/ACL 入 kernel 纯函数，连接/QoS 会话归 host）
/// 与 §6 A-10 MQTT 负载向量（IotMqttHandler.parseJsonPayload 语义）。
/// 切分线（INV-1）：本包全部纯函数无 IO；连接生命周期/QoS 重传/超时归 host。
/// 本包错误枚举为**本包新定义**（WI22 的 FrameError/TelemetryEvent 仅存于其 _tmp
/// scratch，不可导入）；不 import @vae（无跨包 Value 依赖，负载校验用本地 JSON 检查）。
/// INV-4 错误分类可判定：有限枚举，禁止字符串错误消息分类。

///|
/// 错误分类（INV-4 有限枚举）：长度错 / varint 越界 / 截断帧 / 协议违规 /
/// 非法包标识 / 非法 topic / 负载校验失败（含 INV-5 缺 metric·value）。
#derive(Eq, Debug)
pub(all) enum MqttError {
  /// 帧长度错（期望长度, 实际可用长度）
  LengthError(Int32, Int32)
  /// Remaining Length varint 超 4 字节上限（268435455）
  VarintOverflow(Int32)
  /// 字节流提前截断（仍需字节数）
  TruncatedFrame(Int32)
  /// MQTT 协议违规（包类型未知/QoS 越界/保留位错等）
  ProtocolViolation(String)
  /// QoS1 packetId 非零约束被违反（spec 规则，携带实际值）
  InvalidPacketId(Int32)
  /// topic 不合法（携带 topic 文本）
  InvalidTopic(String)
  /// 负载不是合法 JSON 对象（对齐 IotMqttHandler.parseJsonPayload：解析异常 → null → 拒收）
  PayloadNotJson
  /// INV-5：负载缺 `metric` 必填字段（MqttTelemetryIngestor 拒收计数语义）
  MissingMetric
  /// INV-5：负载缺 `value` 必填字段
  MissingValue
}

///|
/// 固定头包类型（MQTT v3.1.1 Control Packet type，高 4 位）。
/// SUBSCRIBE(8)/SUBACK(9) 编解码超出本子集（差异登记），仅保留类型码识别为协议违规面。
#derive(Eq, Debug)
pub(all) enum PacketType {
  Connect
  ConnAck
  Publish
  PubAck
  Subscribe
  SubAck
  PingReq
  PingResp
  Disconnect
}

///|
/// 包类型 → 线上类型码（固定头高 4 位）
pub fn packet_type_code(t : PacketType) -> Int32 {
  match t {
    Connect => 1
    ConnAck => 2
    Publish => 3
    PubAck => 4
    Subscribe => 8
    SubAck => 9
    PingReq => 12
    PingResp => 13
    Disconnect => 14
  }
}

///|
/// 线上类型码 → 包类型（未知码 = 协议违规）
pub fn packet_type_from_code(code : Int32) -> Result[PacketType, MqttError] {
  match code {
    1 => Ok(Connect)
    2 => Ok(ConnAck)
    3 => Ok(Publish)
    4 => Ok(PubAck)
    8 => Ok(Subscribe)
    9 => Ok(SubAck)
    12 => Ok(PingReq)
    13 => Ok(PingResp)
    14 => Ok(Disconnect)
    _ => Err(ProtocolViolation("unknown packet type code \{code}"))
  }
}

///|
/// MQTT v3.1.1 varint 上限：4 字节 × 7 位 = 268435455（0xFF,0xFF,0xFF,0x7F）。
const VARINT_MAX : Int32 = 268435455

///|
/// Remaining Length 变长编码长度（1–4 字节；越界返回 5 供调用方判越界）
pub fn varint_len(value : Int32) -> Int32 {
  let mut v = value
  let mut n = 0
  while v > 0 {
    v = v / 128
    n = n + 1
  }
  if n == 0 {
    1
  } else {
    n
  }
}

///|
/// Remaining Length varint 编码写入 buf[offset..]，返回写入字节数。
/// 超过 4 字节上限 → VarintOverflow（编码侧越界拒绝）。
pub fn encode_varint(
  value : Int32,
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[Int32, MqttError] {
  if value < 0 || value > VARINT_MAX {
    return Err(VarintOverflow(value))
  }
  let mut v = value
  let mut n = 0
  while v > 0 {
    let mut digit = v % 128
    v = v / 128
    if v > 0 {
      digit = digit + 128
    }
    buf[offset + n] = digit.to_byte()
    n = n + 1
  }
  if n == 0 {
    buf[offset] = b'\x00'
    n = 1
  }
  Ok(n)
}

///|
/// Remaining Length varint 解码：返回 (值, 消耗字节数)。
/// 连续 4 字节仍带 continuation 位 → VarintOverflow（解码侧 >4 字节拒绝）。
/// 显式展开 4 级（无 loop-continuation，2.1 工具链最稳形态）。
pub fn decode_varint(
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[(Int32, Int32), MqttError] {
  let mut value = 0
  let mut mult = 1
  for k in 0..<4 {
    if offset + k >= buf.length() {
      return Err(TruncatedFrame(offset + k + 1))
    }
    let byte = buf[offset + k].to_int()
    value = value + (byte & 127) * mult
    if byte < 128 {
      return Ok((value, k + 1))
    }
    mult = mult * 128
  }
  Err(VarintOverflow(-1))
}

///|
/// 固定头编码：byte0 = type<<4 | flags，随后 Remaining Length varint。
/// 返回写入字节数。flags 为包类型专属标志位（PUBLISH 为 dup<<3|qos<<1|retain）。
pub fn encode_fixed_header(
  t : PacketType,
  flags : Int32,
  remaining : Int32,
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[Int32, MqttError] {
  buf[offset] = ((packet_type_code(t) << 4) | (flags & 0x0F)).to_byte()
  encode_varint(remaining, buf, offset + 1)
}

///|
/// 固定头解码：返回 (包类型, flags, remaining, 消耗字节数)。
/// 需要至少 offset+2 字节可用（类型字节 + 至少 1 字节 varint）。
pub fn decode_fixed_header(
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[(PacketType, Int32, Int32, Int32), MqttError] {
  if offset + 1 >= buf.length() {
    return Err(TruncatedFrame(offset + 2))
  }
  let first = buf[offset].to_int()
  let code = (first >> 4) & 0x0F
  let flags = first & 0x0F
  let t = match packet_type_from_code(code) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let vr = decode_varint(buf, offset + 1)
  let (remaining, consumed) = match vr {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  Ok((t, flags, remaining, consumed + 1))
}
