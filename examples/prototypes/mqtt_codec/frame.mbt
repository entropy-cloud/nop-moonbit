/// 帧编解码：CONNECT/CONNACK/PUBLISH(QoS 0/1)/PUBACK/PINGREQ/PINGRESP/DISCONNECT。
/// SUBSCRIBE/SUBACK 编解码超出子集（解码到类型码即报 ProtocolViolation，差异登记）。
/// QoS2（exactly-once 会话状态机）归 host（owner 方案 §3b-C 裁决），编码侧同样拒绝。
/// Result 作为普通数据出口（WI29 工具链事实：plain-enum 错误 + 显式 match 展开）。

///|
/// CONNECT 可变头：协议名 "MQTT"（2B 长度 + 4 字节）+ level 4 + connect flags +
/// keepalive(2B) + clientId（2B 长度前缀）。固定部分 10 字节。
const CONNECT_FIXED_LEN : Int32 = 10

///|
const PROTOCOL_LEVEL : Int32 = 4

///|
const CONNECT_FLAGS_CLEAN_SESSION : Int32 = 0x02

///|
#derive(Eq, Debug)
pub(all) struct ConnectFrame {
  client_id : String
  keepalive : Int32
}

///|
#derive(Eq, Debug)
pub(all) struct ConnAckFrame {
  session_present : Bool
  return_code : Int32
}

///|
/// PUBLISH 帧：qos(0/1) + topic + packetId（仅 QoS1 有效，非零约束）+ payload 字节。
/// QoS0 时 packet_id 恒为 0。
#derive(Eq, Debug)
pub(all) struct PublishFrame {
  qos : Int32
  topic : String
  packet_id : Int32
  payload : FixedArray[Byte]
}

///|
#derive(Eq, Debug)
pub(all) struct PubAckFrame {
  packet_id : Int32
}

///|
/// 帧统一出口/入口。
#derive(Eq, Debug)
pub(all) enum MqttFrame {
  FConnect(ConnectFrame)
  FConnAck(ConnAckFrame)
  FPublish(PublishFrame)
  FPubAck(PubAckFrame)
  FPingReq
  FPingResp
  FDisconnect
}

///|
fn u16_hi(v : Int32) -> Byte {
  ((v >> 8) & 0xFF).to_byte()
}

///|
fn u16_lo(v : Int32) -> Byte {
  (v & 0xFF).to_byte()
}

///|
fn write_u16(buf : FixedArray[Byte], offset : Int32, v : Int32) -> Int32 {
  buf[offset] = u16_hi(v)
  buf[offset + 1] = u16_lo(v)
  2
}

///|
fn read_u16(buf : FixedArray[Byte], offset : Int32) -> Result[Int32, MqttError] {
  if offset + 1 >= buf.length() {
    return Err(TruncatedFrame(offset + 2))
  }
  Ok(buf[offset].to_int() * 256 + buf[offset + 1].to_int())
}

///|
fn utf8_len(s : String) -> Int32 {
  @utf8.encode(s).length()
}

///|
/// MQTT 字符串：2B 长度前缀 + UTF-8 字节。返回写入字节数。
/// 长度超 u16 上限 → ProtocolViolation（v3.1.1 字符串长度域约束）。
fn write_mqtt_string(
  buf : FixedArray[Byte],
  offset : Int32,
  s : String,
) -> Result[Int32, MqttError] {
  let blen = utf8_len(s)
  if blen > 65535 {
    return Err(ProtocolViolation("string too long"))
  }
  let n = write_u16(buf, offset, blen)
  let bytes = @utf8.encode(s)
  for i in 0..<blen {
    buf[offset + n + i] = bytes[i]
  }
  Ok(n + blen)
}

///|
/// MQTT 字符串读取：返回 (字符串, 消耗字节数)。
fn read_mqtt_string(
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[(String, Int32), MqttError] {
  let r = read_u16(buf, offset)
  let blen = match r {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if offset + 2 + blen > buf.length() {
    return Err(TruncatedFrame(offset + 2 + blen))
  }
  let part : FixedArray[Byte] = FixedArray::make(blen, b'\x00')
  for i in 0..<blen {
    part[i] = buf[offset + 2 + i]
  }
  let text = @utf8.decode(Bytes::from_array(part)) catch {
    _ => return Err(PayloadNotJson)
  }
  Ok((text, 2 + blen))
}

///|
/// CONNECT 可变头+载荷编码进 body，返回消耗字节数（调用方保证容量）。
fn encode_connect_body(
  frame : ConnectFrame,
  body : FixedArray[Byte],
) -> Result[Int32, MqttError] {
  let r1 = write_mqtt_string(body, 0, "MQTT")
  let n1 = match r1 {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  body[n1] = PROTOCOL_LEVEL.to_byte()
  body[n1 + 1] = CONNECT_FLAGS_CLEAN_SESSION.to_byte()
  let n2 = n1 + 2 + write_u16(body, n1 + 2, frame.keepalive)
  let r3 = write_mqtt_string(body, n2, frame.client_id)
  match r3 {
    Ok(v) => Ok(n2 + v)
    Err(e) => Err(e)
  }
}

///|
/// PUBLISH 可变头编码进 body，返回消耗字节数。
fn encode_publish_body(
  frame : PublishFrame,
  body : FixedArray[Byte],
) -> Result[Int32, MqttError] {
  let r1 = write_mqtt_string(body, 0, frame.topic)
  let n1 = match r1 {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let mut n = n1
  if frame.qos > 0 {
    n = n + write_u16(body, n, frame.packet_id)
  }
  for i in 0..<frame.payload.length() {
    body[n + i] = frame.payload[i]
  }
  Ok(n + frame.payload.length())
}

///|
/// PUBLISH 编码前校验：QoS 越界 / packetId 非零 / 发布 topic 禁通配符。
fn check_publish_frame(frame : PublishFrame) -> Result[Unit, MqttError] {
  if frame.qos != 0 && frame.qos != 1 {
    return Err(ProtocolViolation("qos \{frame.qos} out of subset"))
  }
  if frame.qos > 0 && frame.packet_id <= 0 {
    return Err(InvalidPacketId(frame.packet_id))
  }
  validate_publish_topic(frame.topic)
}

///|
/// 帧编码：算 body → 定容量 → 固定头 + body。
pub fn encode_frame(frame : MqttFrame) -> Result[FixedArray[Byte], MqttError] {
  let packed : Result[(PacketType, Int32, FixedArray[Byte], Int32), MqttError] = match
    frame {
    FConnect(f) => {
      let body : FixedArray[Byte] = FixedArray::make(
        CONNECT_FIXED_LEN + 2 + utf8_len(f.client_id),
        b'\x00',
      )
      match encode_connect_body(f, body) {
        Ok(n) => Ok((Connect, 0, body, n))
        Err(e) => Err(e)
      }
    }
    FConnAck(f) => {
      let body : FixedArray[Byte] = FixedArray::make(2, b'\x00')
      body[0] = (if f.session_present { 1 } else { 0 }).to_byte()
      body[1] = f.return_code.to_byte()
      Ok((ConnAck, 0, body, 2))
    }
    FPublish(f) => {
      let c = check_publish_frame(f)
      match c {
        Err(e) => Err(e)
        Ok(_) => {
          let cap = 2 +
            utf8_len(f.topic) +
            (if f.qos > 0 { 2 } else { 0 }) +
            f.payload.length()
          let body : FixedArray[Byte] = FixedArray::make(cap, b'\x00')
          match encode_publish_body(f, body) {
            Ok(n) => Ok((Publish, f.qos << 1, body, n))
            Err(e) => Err(e)
          }
        }
      }
    }
    FPubAck(f) =>
      if f.packet_id <= 0 {
        Err(InvalidPacketId(f.packet_id))
      } else {
        let body : FixedArray[Byte] = FixedArray::make(2, b'\x00')
        let _ = write_u16(body, 0, f.packet_id)
        Ok((PubAck, 0, body, 2))
      }
    FPingReq => Ok((PingReq, 0, FixedArray::make(0, b'\x00'), 0))
    FPingResp => Ok((PingResp, 0, FixedArray::make(0, b'\x00'), 0))
    FDisconnect => Ok((Disconnect, 0, FixedArray::make(0, b'\x00'), 0))
  }
  let pack = match packed {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (t, flags, body, remaining) = pack
  let vlen = varint_len(remaining)
  if vlen > 4 {
    return Err(VarintOverflow(remaining))
  }
  let out : FixedArray[Byte] = FixedArray::make(1 + vlen + remaining, b'\x00')
  let hr = encode_fixed_header(t, flags, remaining, out, 0)
  let vn = match hr {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let hn = 1 + vn
  for i in 0..<remaining {
    out[hn + i] = body[i]
  }
  Ok(out)
}

///|
/// 帧解码：固定头 → 剩余长度容量校验 → 各类型 body 解析。
pub fn decode_frame(buf : FixedArray[Byte]) -> Result[MqttFrame, MqttError] {
  let hr = decode_fixed_header(buf, 0)
  let head = match hr {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (t, flags, remaining, hlen) = head
  let total = hlen + remaining
  if total > buf.length() {
    return Err(TruncatedFrame(total))
  }
  let body_at = hlen
  match t {
    Connect => {
      if flags != 0 {
        return Err(ProtocolViolation("connect reserved flags \{flags}"))
      }
      let r1 = read_mqtt_string(buf, body_at)
      let pname_res = match r1 {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      let (pname, n) = pname_res
      if pname != "MQTT" {
        return Err(ProtocolViolation("protocol name \{pname}"))
      }
      let level = buf[body_at + n].to_int()
      if level != PROTOCOL_LEVEL {
        return Err(ProtocolViolation("protocol level \{level}"))
      }
      let cflags = buf[body_at + n + 1].to_int()
      if (cflags & 0x01) != 0 {
        return Err(ProtocolViolation("connect reserved flag bit"))
      }
      let r2 = read_u16(buf, body_at + n + 2)
      let keepalive = match r2 {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      let r3 = read_mqtt_string(buf, body_at + n + 4)
      let cid_res = match r3 {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      let (client_id, _) = cid_res
      Ok(FConnect({ client_id, keepalive, }))
    }
    ConnAck => {
      if flags != 0 || remaining != 2 {
        return Err(ProtocolViolation("connack shape"))
      }
      let sp = buf[body_at].to_int()
      if sp > 1 {
        return Err(ProtocolViolation("connack session-present \{sp}"))
      }
      let rc = buf[body_at + 1].to_int()
      Ok(FConnAck({ session_present: sp == 1, return_code: rc, }))
    }
    Publish => decode_publish(buf, body_at, flags, remaining)
    PubAck => {
      if flags != 0 || remaining != 2 {
        return Err(ProtocolViolation("puback shape"))
      }
      let r = read_u16(buf, body_at)
      let pid = match r {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      if pid == 0 {
        return Err(InvalidPacketId(0))
      }
      Ok(FPubAck({ packet_id: pid, }))
    }
    PingReq => {
      if flags != 0 || remaining != 0 {
        return Err(ProtocolViolation("pingreq shape"))
      }
      Ok(FPingReq)
    }
    PingResp => {
      if flags != 0 || remaining != 0 {
        return Err(ProtocolViolation("pingresp shape"))
      }
      Ok(FPingResp)
    }
    Disconnect => {
      if flags != 0 {
        return Err(ProtocolViolation("disconnect flags \{flags}"))
      }
      Ok(FDisconnect)
    }
    Subscribe => Err(ProtocolViolation("subscribe out of subset"))
    SubAck => Err(ProtocolViolation("suback out of subset"))
  }
}

///|
/// PUBLISH body 解析：topic（发布禁通配符）→ QoS>0 packetId（非零约束）→ payload。
fn decode_publish(
  buf : FixedArray[Byte],
  body_at : Int32,
  flags : Int32,
  remaining : Int32,
) -> Result[MqttFrame, MqttError] {
  let qos = (flags >> 1) & 0x03
  if qos == 3 {
    return Err(ProtocolViolation("qos 3 reserved"))
  }
  if qos == 2 {
    return Err(ProtocolViolation("qos 2 out of subset"))
  }
  let r1 = read_mqtt_string(buf, body_at)
  let topic_res = match r1 {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (topic, n) = topic_res
  let vt = validate_publish_topic(topic)
  match vt {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  let mut pid = 0
  let mut at = body_at + n
  if qos > 0 {
    let r = read_u16(buf, at)
    let got = match r {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if got == 0 {
      return Err(InvalidPacketId(0))
    }
    pid = got
    at = at + 2
  }
  let plen = body_at + remaining - at
  if plen < 0 {
    return Err(LengthError(body_at + remaining, at))
  }
  let payload : FixedArray[Byte] = FixedArray::make(plen, b'\x00')
  for i in 0..<plen {
    payload[i] = buf[at + i]
  }
  Ok(FPublish({ qos, topic, packet_id: pid, payload, }))
}
