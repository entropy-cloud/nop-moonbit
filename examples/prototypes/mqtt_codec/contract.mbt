/// WI31 契约验收测试（plan Phase 2 清单 ①–⑥ 逐条对应，owner 方案 01-protocol-parsing.md
/// §4 MQTT 行切分线 / §6 A-10 MQTT 负载向量）：
/// ① 帧往返恒等（PUBLISH QoS0/QoS1 packetId 非零/CONNECT/PUBACK/PINGREQ/PINGRESP/DISCONNECT）
/// ② varint 边界（127/16383/2097151 + 超 4 字节拒绝）
/// ③ 负载校验（合法/非法 JSON + INV-5 缺 metric / 缺 value 各自拒收）
/// ④ topic 校验（订阅通配合法/非法、发布禁通配符、层级匹配正反例）
/// ⑤ ACL 订阅判定正反例
/// ⑥ 错误分类可区分（截断帧/varint 越界/协议违规）
/// 超出子集差异清单：QoS2/TLS/SUBSCRIBE·SUBACK 编解码/downlink 分块切分（归 host）。

///|
fn payload_bytes(s : String) -> FixedArray[Byte] {
  let bs = @utf8.encode(s)
  let fa : FixedArray[Byte] = FixedArray::make(bs.length(), b'\x00')
  for i in 0..<bs.length() {
    fa[i] = bs[i]
  }
  fa
}

///|
/// ① 帧往返恒等：PUBLISH QoS0（含 payload）/ QoS1（packetId 非零）encode→decode 恒等
test "① publish round-trip qos0/qos1" {
  let p0 = PublishFrame::{
    qos: 0,
    topic: "devices/dev1/telemetry",
    packet_id: 0,
    payload: payload_bytes("{\"metric\":\"temp\",\"value\":25.5}"),
  }
  let e0 = encode_frame(FPublish(p0))
  let d0 = match e0 {
    Ok(b) => decode_frame(b)
    Err(_) => fail("encode qos0 failed: Err(..)")
  }
  match d0 {
    Ok(FPublish(got)) => {
      assert_eq(got.qos, 0)
      assert_eq(got.topic, "devices/dev1/telemetry")
      assert_eq(got.packet_id, 0)
      assert_eq(got.payload.length(), p0.payload.length())
      for i in 0..<p0.payload.length() {
        assert_eq(got.payload[i], p0.payload[i])
      }
    }
    _ => fail("decode qos0 wrong frame")
  }
  let p1 = PublishFrame::{
    qos: 1,
    topic: "devices/dev2/telemetry",
    packet_id: 42,
    payload: payload_bytes("{\"metric\":\"hum\",\"value\":80}"),
  }
  let e1 = encode_frame(FPublish(p1))
  let d1 = match e1 {
    Ok(b) => decode_frame(b)
    Err(_) => fail("encode qos1 failed: Err(..)")
  }
  match d1 {
    Ok(FPublish(got)) => {
      assert_eq(got.qos, 1)
      assert_eq(got.topic, "devices/dev2/telemetry")
      assert_eq(got.packet_id, 42)
      assert_eq(got.payload.length(), p1.payload.length())
    }
    _ => fail("decode qos1 wrong frame")
  }
}

///|
/// ① 其余帧型往返恒等：CONNECT/CONNACK/PUBACK/PINGREQ/PINGRESP/DISCONNECT
test "① other frames round-trip identity" {
  let e = encode_frame(FConnect({ client_id: "dev-1", keepalive: 60, }))
  match e {
    Ok(b) =>
      match decode_frame(b) {
        Ok(FConnect(got)) => {
          assert_eq(got.client_id, "dev-1")
          assert_eq(got.keepalive, 60)
        }
        _ => fail("connect round-trip wrong frame")
      }
    Err(_) => fail("connect encode failed: Err(..)")
  }
  let ea = encode_frame(FConnAck({ session_present: false, return_code: 0, }))
  match ea {
    Ok(b) =>
      match decode_frame(b) {
        Ok(FConnAck(got)) => {
          assert_eq(got.session_present, false)
          assert_eq(got.return_code, 0)
        }
        _ => fail("connack round-trip wrong frame")
      }
    Err(_) => fail("connack encode failed: Err(..)")
  }
  let ep = encode_frame(FPubAck({ packet_id: 7, }))
  match ep {
    Ok(b) =>
      match decode_frame(b) {
        Ok(FPubAck(got)) => assert_eq(got.packet_id, 7)
        _ => fail("puback round-trip wrong frame")
      }
    Err(_) => fail("puback encode failed: Err(..)")
  }
  let ping = encode_frame(FPingReq)
  match ping {
    Ok(b) => assert_eq(decode_frame(b), Ok(FPingReq))
    Err(_) => fail("pingreq encode failed: Err(..)")
  }
  let presp = encode_frame(FPingResp)
  match presp {
    Ok(b) => assert_eq(decode_frame(b), Ok(FPingResp))
    Err(_) => fail("pingresp encode failed: Err(..)")
  }
  let disc = encode_frame(FDisconnect)
  match disc {
    Ok(b) => assert_eq(decode_frame(b), Ok(FDisconnect))
    Err(_) => fail("disconnect encode failed: Err(..)")
  }
}

///|
/// ② varint 边界：127（1B）/ 16383（2B）/ 2097151（3B）/ 268435455（4B 上限）
/// 编解码往返恒等 + 编码侧/解码侧越界拒绝
test "② varint boundaries and overflow rejection" {
  let buf : FixedArray[Byte] = FixedArray::make(8, b'\x00')
  for v in [127, 16383, 2097151, 268435455] {
    let er = encode_varint(v, buf, 0)
    let n = match er {
      Ok(k) => k
      Err(_) => fail("encode \{v} failed: Err(..)")
    }
    assert_eq(n, varint_len(v))
    let dr = decode_varint(buf, 0)
    match dr {
      Ok(pair) => {
        let (got, used) = pair
        assert_eq(got, v)
        assert_eq(used, n)
      }
      Err(_) => fail("decode \{v} failed: Err(..)")
    }
  }
  assert_eq(varint_len(127), 1)
  assert_eq(varint_len(16383), 2)
  assert_eq(varint_len(2097151), 3)
  assert_eq(varint_len(268435455), 4)
  // 编码侧越界：268435456 超 4 字节上限 → VarintOverflow
  assert_eq(encode_varint(268435456, buf, 0), Err(VarintOverflow(268435456)))
  // 解码侧越界：4 字节全部带 continuation 位 → VarintOverflow（>4 字节拒绝）
  let four_cont : FixedArray[Byte] = FixedArray::make(4, b'\xFF')
  assert_eq(decode_varint(four_cont, 0), Err(VarintOverflow(-1)))
  // PUBLISH 携带 16383 字节 payload 的帧级 varint 往返（2 字节边界落实体）
  let big : FixedArray[Byte] = FixedArray::make(16383, b'\x41')
  let ep = encode_frame(
    FPublish({ qos: 0, topic: "t", packet_id: 0, payload: big, }),
  )
  match ep {
    Ok(b) =>
      match decode_frame(b) {
        Ok(FPublish(got)) => assert_eq(got.payload.length(), 16383)
        _ => fail("big payload round-trip wrong frame")
      }
    Err(_) => fail("big payload encode failed: Err(..)")
  }
}

///|
/// ③ 负载校验：合法 JSON 通过（metric + value）；非法 JSON → PayloadNotJson
/// （对齐 IotMqttHandler.parseJsonPayload :357-365 JSON.parse 异常 → null → 拒收语义）
test "③ payload json valid/invalid" {
  let ok = validate_payload(
    payload_bytes("{\"metric\":\"temp\",\"value\":25.5,\"ts\":1}"),
  )
  match ok {
    Ok(c) => {
      assert_eq(c.metric, "temp")
      assert_eq(c.value.stringify(), "25.5")
    }
    Err(_) => fail("valid payload rejected: Err(..)")
  }
  assert_eq(validate_payload(payload_bytes("not-json{")), Err(PayloadNotJson))
  // 非 JSON 对象（合法 JSON 标量）同样拒收（parseJsonPayload 只收 Map）
  assert_eq(validate_payload(payload_bytes("[1,2]")), Err(PayloadNotJson))
  // 空负载拒收（parseJsonPayload 对空字节数组返回 null）
  assert_eq(validate_payload(FixedArray::make(0, b'\x00')), Err(PayloadNotJson))
}

///|
/// ③ INV-5 必填拒收：缺 metric / 缺 value 各自拒收（MqttTelemetryIngestor
/// :186-191 rejectedPayloads 拒收计数语义）
test "③ INV-5 missing metric/value rejection" {
  assert_eq(
    validate_payload(payload_bytes("{\"value\":1}")),
    Err(MissingMetric),
  )
  assert_eq(
    validate_payload(payload_bytes("{\"metric\":\"temp\"}")),
    Err(MissingValue),
  )
  // value 显式 null 同样视为缺失（值面不可为空 null 混入遥测）
  assert_eq(
    validate_payload(payload_bytes("{\"metric\":\"temp\",\"value\":null}")),
    Err(MissingValue),
  )
  // metric 非字符串（数字形态）视为缺失（类型面拒绝）
  assert_eq(
    validate_payload(payload_bytes("{\"metric\":3,\"value\":1}")),
    Err(MissingMetric),
  )
}

///|
/// ④ topic 校验：订阅通配符合法/非法（`#` 非末位拒绝、`+`/`#` 须独占一级）
test "④ subscribe wildcard validation" {
  for legal in ["sport/+/score1", "sport/#", "#", "+", "+/+", "sport", "a/b/c"] {
    assert_eq(validate_subscribe_topic(legal), Ok(()))
  }
  // `#` 非末位拒绝
  assert_eq(
    validate_subscribe_topic("sport/#/score1"),
    Err(InvalidTopic("sport/#/score1")),
  )
  // `#`/`+` 不独占一级拒绝
  assert_eq(validate_subscribe_topic("sport#"), Err(InvalidTopic("sport#")))
  assert_eq(validate_subscribe_topic("sp+ort/x"), Err(InvalidTopic("sp+ort/x")))
  // 空 filter 拒绝
  assert_eq(validate_subscribe_topic(""), Err(InvalidTopic("")))
}

///|
/// ④ 发布端禁通配符
test "④ publish wildcard forbidden" {
  assert_eq(validate_publish_topic("devices/d1/telemetry"), Ok(()))
  assert_eq(
    validate_publish_topic("devices/+/telemetry"),
    Err(InvalidTopic("devices/+/telemetry")),
  )
  assert_eq(validate_publish_topic("devices/#"), Err(InvalidTopic("devices/#")))
  assert_eq(validate_publish_topic(""), Err(InvalidTopic("")))
}

///|
/// ④ 层级匹配正反例：`sport/+/score1` 匹配 `sport/tennis/score1`，
/// 不匹配 `sport/tennis/score2`；`sport/#` 匹配 `sport` 本身与任意深层
test "④ hierarchical matching positive/negative" {
  assert_eq(topic_matches("sport/+/score1", "sport/tennis/score1"), true)
  assert_eq(topic_matches("sport/+/score1", "sport/tennis/score2"), false)
  assert_eq(topic_matches("sport/+/score1", "sport/score1"), false)
  assert_eq(topic_matches("sport/#", "sport"), true)
  assert_eq(topic_matches("sport/#", "sport/tennis/score1"), true)
  assert_eq(topic_matches("sport/tennis", "sport/tennis"), true)
  assert_eq(topic_matches("sport/tennis", "sport/tennis/extra"), false)
  assert_eq(topic_matches("sport/+/score1", "devices/d1/telemetry"), false)
}

///|
/// ⑤ ACL 订阅判定正反例（fail-closed，MqttSubscribeAcl 语义：判负 = 拒绝/断连）
test "⑤ subscribe ACL decision" {
  let patterns = ["devices/+/telemetry", "shadow/#"]
  // 正例：单层 + 匹配与 # 深层匹配均放行
  assert_eq(acl_subscribe(patterns, "devices/d1/telemetry"), true)
  assert_eq(acl_subscribe(patterns, "shadow/d1/desired"), true)
  // 反例：层级错位/越权 topic 拒绝
  assert_eq(acl_subscribe(patterns, "devices/d1/telemetry/extra"), false)
  assert_eq(acl_subscribe(patterns, "ota/d1/chunk"), false)
  // 空白名单 = 全拒（fail-closed）
  assert_eq(acl_subscribe([], "devices/d1/telemetry"), false)
}

///|
/// ⑥ 错误分类可区分：截断帧 / varint 长度越界 / 协议违规三类互异且各归其类
test "⑥ error classification distinguishable" {
  // 截断帧：固定头声明 remaining 大于实际可用 → TruncatedFrame
  let short : FixedArray[Byte] = FixedArray::make(3, b'\x00')
  short[0] = b'\x30'
  short[1] = b'\x0A'
  short[2] = b'\x00'
  let r1 = decode_frame(short)
  assert_eq(r1, Err(TruncatedFrame(12)))
  // varint 长度越界：4 字节 continuation → VarintOverflow（≠ 截断帧）
  let overflow : FixedArray[Byte] = FixedArray::make(8, b'\xFF')
  overflow[0] = b'\x30'
  assert_eq(decode_frame(overflow), Err(VarintOverflow(-1)))
  // 协议违规：未知类型码 0x0 → ProtocolViolation（≠ 上两类）
  let badtype : FixedArray[Byte] = FixedArray::make(2, b'\x00')
  badtype[0] = b'\x00'
  badtype[1] = b'\x00'
  assert_eq(
    decode_frame(badtype),
    Err(ProtocolViolation("unknown packet type code 0")),
  )
  // 协议违规（子集外）：SUBSCRIBE 编解码不在子集 → ProtocolViolation
  let sub : FixedArray[Byte] = FixedArray::make(2, b'\x00')
  sub[0] = b'\x82'
  sub[1] = b'\x00'
  assert_eq(
    decode_frame(sub),
    Err(ProtocolViolation("subscribe out of subset")),
  )
  // QoS1 packetId 非零约束：packetId=0 编码 → InvalidPacketId（≠ 协议违规字符串类）
  assert_eq(
    encode_frame(
      FPublish({
        qos: 1,
        topic: "t",
        packet_id: 0,
        payload: FixedArray::make(0, b'\x00'),
      }),
    ),
    Err(InvalidPacketId(0)),
  )
  // QoS2 超子集 → ProtocolViolation（QoS/会话归 host，差异登记）
  assert_eq(
    encode_frame(
      FPublish({
        qos: 2,
        topic: "t",
        packet_id: 1,
        payload: FixedArray::make(0, b'\x00'),
      }),
    ),
    Err(ProtocolViolation("qos 2 out of subset")),
  )
  // 三类错误构造器互异（分类可判定，INV-4）
  assert_eq(VarintOverflow(-1) == TruncatedFrame(12), false)
  assert_eq(ProtocolViolation("x") == ProtocolViolation("x"), true)
}
