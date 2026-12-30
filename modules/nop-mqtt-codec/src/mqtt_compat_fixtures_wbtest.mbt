/// WI9 mqtt-compat 契约夹具（plan
/// docs/plans/nop-engine-compat/2026-12-30-11800-wi9-mqtt-protocol-byte-compat-plan.md）：
/// 命名组 `mqtt-compat` 四族——compat-frame / compat-reject / compat-topic / compat-acl。
/// additive 新文件：contract.mbt 既有 10 test 块零触碰；本文件零新 pub 面。
/// 锚定模式（owner doc docs/moonbit-guide/05-nop-platform/network-and-protocols.md §8，偏差 D-1）：
/// 上游 MQTT 帧面承载于 Vert.x/netty 宿主栈，无纯 Java 帧编解码 oracle——帧字节锚 =
/// 分段锚（router/MqttTopicMatcher.java 实锚 + MQTT 3.1.1 规范 + INV 契约注释，
/// prototype examples/prototypes/mqtt_codec 逐字沿用）。
/// 等级：[V] = 上游源码行锚直证；[S] = 分段锚（3.1.1 规范/INV 契约注释推导）；
/// [U] = 未确证（显式声明）。
/// 宿主面显式拒绝声明（fail-loud，零降级零冒充）：MQTT 网络传输/TCP 连接生命周期/
/// broker 会话/QoS 重传/超时/keepalive = 宿主（ISS-0054 族，owner doc §8.3 channel-gap
/// 唯一 carrier 行）；QoS2/TLS/SUBSCRIBE·SUBACK 编解码/downlink 分块 = 宿主（module
/// README 降级表钉定）——编解码侧 QoS2 与 SUBSCRIBE 类型码显式 ProtocolViolation
/// （compat-reject 族钉死）；kernel-cli/quarkus 零 MQTT 通道（pin `5b0e96ca` 全树
/// grep -il mqtt 零命中），协议面零 case 可跑——无 case 面不宣称兼容。

///|
/// 字节期望断言助手：got 与 want（十进制字节字面量）逐字节比对。
fn expect_bytes(got : FixedArray[Byte], want : Array[Int32]) -> Unit raise {
  assert_eq(got.length(), want.length())
  for i in 0..<want.length() {
    assert_eq(got[i].to_int(), want[i])
  }
}

///|
/// 兼容帧族 f1：PUBLISH QoS0 字节级钉死——固定头 0x30（type=3, flags=qos<<1=0），
/// remaining=7（topic "a/b" 2B 长度前缀 0x00 0x03 + 3 字节 + payload "hi" 2 字节）。
/// [V] 锚：frame.mbt encode_fixed_header byte0 = type<<4|flags（errors.mbt :packet_type_code
/// Publish=3）；MQTT 3.1.1 spec §2.2.1/§2.2.3 固定头 + Remaining Length。
test "mqtt-compat/compat-frame/f1 publish qos0 byte-exact" {
  let e = encode_frame(
    FPublish({
      qos: 0,
      topic: "a/b",
      packet_id: 0,
      payload: payload_bytes("hi"),
    }),
  )
  match e {
    Ok(b) =>
      expect_bytes(b, [0x30, 0x07, 0x00, 0x03, 0x61, 0x2F, 0x62, 0x68, 0x69])
    Err(_) => fail("f1 encode failed: Err(..)")
  }
}

///|
/// 兼容帧族 f2：PUBLISH QoS1 字节级钉死——固定头 0x32（flags=qos<<1=2），packetId
/// 0x00 0x05 紧随 topic。上行语料形态（topic devices/{deviceKey}/telemetry，INV-3）。
/// [V] 锚：encode_publish_body（frame.mbt：qos>0 写 packetId u16）；3.1.1 §3.3.2.1。
test "mqtt-compat/compat-frame/f2 publish qos1 packetId byte-exact" {
  let e = encode_frame(
    FPublish({
      qos: 1,
      topic: "a/b",
      packet_id: 5,
      payload: payload_bytes("hi"),
    }),
  )
  match e {
    Ok(b) =>
      expect_bytes(b, [
        0x32, 0x09, 0x00, 0x03, 0x61, 0x2F, 0x62, 0x00, 0x05, 0x68, 0x69,
      ])
    Err(_) => fail("f2 encode failed: Err(..)")
  }
}

///|
/// 兼容帧族 f3：CONNECT 最小形字节级钉死——固定头 0x10，body = "MQTT"（2B 长度
/// 0x00 0x04 + 4 字节）+ level 0x04 + connect flags 0x02（clean session）+ keepalive
/// 0x00 0x3C（60）+ clientId 0x00 0x02 "d1"。
/// [V] 锚：encode_connect_body（frame.mbt CONNECT_FIXED_LEN=10/PROTOCOL_LEVEL=4/
/// CONNECT_FLAGS_CLEAN_SESSION=0x02）；3.1.1 §3.1.2/§3.1.3。
test "mqtt-compat/compat-frame/f3 connect minimal byte-exact" {
  let e = encode_frame(FConnect({ client_id: "d1", keepalive: 60, }))
  match e {
    Ok(b) =>
      expect_bytes(b, [
        0x10, 0x0E, 0x00, 0x04, 0x4D, 0x51, 0x54, 0x54, 0x04, 0x02, 0x00, 0x3C, 0x00,
        0x02, 0x64, 0x31,
      ])
    Err(_) => fail("f3 encode failed: Err(..)")
  }
}

///|
/// 兼容帧族 f4：PUBACK / PINGREQ / PINGRESP / DISCONNECT 最小形字节级钉死
/// （0x40 0x02 0x00 0x07 / C0 00 / D0 00 / E0 00）+ 原始字节解码侧验证（verify 方向）：
/// 构造字节 → decode_frame → 字段逐项。
/// [V] 锚：packet_type_code PubAck=4/PingReq=12/PingResp=13/Disconnect=14（errors.mbt）；
/// 3.1.1 §3.4（PUBACK body=packetId）/§3.12/§3.13/§3.14（零 body）。
test "mqtt-compat/compat-frame/f4 puback ping disconnect byte-exact + raw decode" {
  match encode_frame(FPubAck({ packet_id: 7, })) {
    Ok(b) => expect_bytes(b, [0x40, 0x02, 0x00, 0x07])
    Err(_) => fail("f4 puback encode failed: Err(..)")
  }
  match encode_frame(FPingReq) {
    Ok(b) => expect_bytes(b, [0xC0, 0x00])
    Err(_) => fail("f4 pingreq encode failed: Err(..)")
  }
  match encode_frame(FPingResp) {
    Ok(b) => expect_bytes(b, [0xD0, 0x00])
    Err(_) => fail("f4 pingresp encode failed: Err(..)")
  }
  match encode_frame(FDisconnect) {
    Ok(b) => expect_bytes(b, [0xE0, 0x00])
    Err(_) => fail("f4 disconnect encode failed: Err(..)")
  }
  // verify 方向：原始构造字节 → decode → 字段逐项（record 侧读回；含 payload "hi"）
  let raw : FixedArray[Byte] = FixedArray::make(11, b'\x00')
  let want = [0x32, 0x09, 0x00, 0x03, 0x61, 0x2F, 0x62, 0x00, 0x05, 0x68, 0x69]
  for i in 0..<want.length() {
    raw[i] = want[i].to_byte()
  }
  match decode_frame(raw) {
    Ok(FPublish(got)) => {
      assert_eq(got.qos, 1)
      assert_eq(got.topic, "a/b")
      assert_eq(got.packet_id, 5)
      assert_eq(got.payload.length(), 2)
    }
    _ => fail("f4 raw decode wrong frame")
  }
}

///|
/// 兼容帧族 f5：varint 四界字节形 + 编解码双侧越界拒绝。
/// [V] 锚：encode_varint/decode_varint（errors.mbt VARINT_MAX=268435455）；3.1.1 §2.2.3
/// Remaining Length（每字节低 7 位 + continuation 位，最多 4 字节）。
test "mqtt-compat/compat-frame/f5 varint boundaries byte-exact" {
  let buf : FixedArray[Byte] = FixedArray::make(8, b'\x00')
  match encode_varint(127, buf, 0) {
    Ok(n) => {
      assert_eq(n, 1)
      expect_bytes(buf, [0x7F, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00])
    }
    Err(_) => fail("f5 varint 127 failed: Err(..)")
  }
  match encode_varint(16383, buf, 0) {
    Ok(n) => {
      assert_eq(n, 2)
      expect_bytes(buf, [0xFF, 0x7F, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00])
    }
    Err(_) => fail("f5 varint 16383 failed: Err(..)")
  }
  match encode_varint(2097151, buf, 0) {
    Ok(n) => {
      assert_eq(n, 3)
      expect_bytes(buf, [0xFF, 0xFF, 0x7F, 0x00, 0x00, 0x00, 0x00, 0x00])
    }
    Err(_) => fail("f5 varint 2097151 failed: Err(..)")
  }
  match encode_varint(268435455, buf, 0) {
    Ok(n) => {
      assert_eq(n, 4)
      expect_bytes(buf, [0xFF, 0xFF, 0xFF, 0x7F, 0x00, 0x00, 0x00, 0x00])
    }
    Err(_) => fail("f5 varint 268435455 failed: Err(..)")
  }
  // 编码侧越界：268435456 需第 5 字节 → VarintOverflow
  assert_eq(encode_varint(268435456, buf, 0), Err(VarintOverflow(268435456)))
  // 解码侧越界：4 字节全带 continuation 位 → VarintOverflow（>4 字节拒绝）
  let four_cont : FixedArray[Byte] = FixedArray::make(4, b'\xFF')
  assert_eq(decode_varint(four_cont, 0), Err(VarintOverflow(-1)))
}

///|
/// 兼容帧族 f6：encode→decode 往返恒等（帧全集：CONNECT/CONNACK/PUBLISH QoS0/QoS1/
/// PUBACK/PINGREQ/PINGRESP/DISCONNECT）。
/// [V] 锚：decode_frame 各类型 body 解析与 encode 对称（frame.mbt）；3.1.1 各包章节。
test "mqtt-compat/compat-frame/f6 roundtrip identity frame set" {
  let frames : Array[MqttFrame] = [
    FConnect({ client_id: "dev-9", keepalive: 30, }),
    FConnAck({ session_present: true, return_code: 0, }),
    FPublish({
      qos: 0,
      topic: "devices/d1/telemetry",
      packet_id: 0,
      payload: payload_bytes("{\"metric\":\"temp\",\"value\":1}"),
    }),
    FPublish({
      qos: 1,
      topic: "devices/d1/telemetry",
      packet_id: 99,
      payload: payload_bytes("{}x"),
    }),
    FPubAck({ packet_id: 12, }),
    FPingReq,
    FPingResp,
    FDisconnect,
  ]
  for f in frames {
    match encode_frame(f) {
      Ok(b) =>
        match decode_frame(b) {
          Ok(got) => assert_eq(got == f, true)
          Err(_) => fail("f6 decode failed: Err(..)")
        }
      Err(_) => fail("f6 encode failed: Err(..)")
    }
  }
}

///|
/// 拒绝族 r1：帧边界截断——固定头不足 / remaining 声明超出实际可用。
/// [V] 锚：decode_fixed_header offset+1>=length → TruncatedFrame(offset+2)；
/// decode_frame total>buf.length() → TruncatedFrame(total)（frame.mbt）；3.1.1 包必须完整。
test "mqtt-compat/compat-reject/r1 truncated frame" {
  // 仅类型字节：固定头不足 → TruncatedFrame(2)
  let h : FixedArray[Byte] = FixedArray::make(1, b'\x30')
  assert_eq(decode_frame(h), Err(TruncatedFrame(2)))
  // remaining 声明 5 > 实际可用 → TruncatedFrame(7)
  let t : FixedArray[Byte] = FixedArray::make(5, b'\x00')
  t[0] = b'\x30'
  t[1] = b'\x05'
  t[2] = b'\x00'
  t[3] = b'\x01'
  t[4] = b'\x61'
  assert_eq(decode_frame(t), Err(TruncatedFrame(7)))
  // varint 中途截断：0x30 后 1 个 continuation 字节即流尽 → TruncatedFrame(3)
  let v : FixedArray[Byte] = FixedArray::make(2, b'\x00')
  v[0] = b'\x30'
  v[1] = b'\xFF'
  assert_eq(decode_frame(v), Err(TruncatedFrame(3)))
}

///|
/// 拒绝族 r2：varint 越界（帧级）——4 字节 continuation → VarintOverflow（≠ 截断）。
/// [V] 锚：decode_varint 显式 4 级展开后 VarintOverflow(-1)（errors.mbt）。
test "mqtt-compat/compat-reject/r2 varint overflow at frame level" {
  let b : FixedArray[Byte] = FixedArray::make(5, b'\xFF')
  b[0] = b'\x30'
  assert_eq(decode_frame(b), Err(VarintOverflow(-1)))
}

///|
/// 拒绝族 r3：协议违规逐码——未知类型码 0x0 / SUBSCRIBE·SUBACK 子集外 / QoS2·QoS3 /
/// CONNECT 协议名与 level / packetId=0（QoS1 编码+PUBACK 解码双侧）。
/// [V] 锚：decode_frame/packet_type_from_code/check_publish_frame/decode_publish
/// （frame.mbt 各分支字符串即分类说明，INV-4 分类判定靠枚举变体而非字符串）；
/// 宿主面 fail-loud 声明：SUBSCRIBE 编解码 = 宿主差异面（module README 降级表）。
test "mqtt-compat/compat-reject/r3 protocol violations per-code" {
  let z : FixedArray[Byte] = FixedArray::make(2, b'\x00')
  assert_eq(
    decode_frame(z),
    Err(ProtocolViolation("unknown packet type code 0")),
  )
  let sub : FixedArray[Byte] = FixedArray::make(2, b'\x00')
  sub[0] = b'\x82'
  assert_eq(
    decode_frame(sub),
    Err(ProtocolViolation("subscribe out of subset")),
  )
  let sack : FixedArray[Byte] = FixedArray::make(2, b'\x00')
  sack[0] = b'\x90'
  assert_eq(decode_frame(sack), Err(ProtocolViolation("suback out of subset")))
  // QoS2 解码（0x30|0x04=0x34）与编码双侧 → ProtocolViolation
  let q2 : FixedArray[Byte] = FixedArray::make(2, b'\x00')
  q2[0] = b'\x34'
  assert_eq(decode_frame(q2), Err(ProtocolViolation("qos 2 out of subset")))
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
  // QoS3 保留 → ProtocolViolation（0x30|0x06=0x36）
  let q3 : FixedArray[Byte] = FixedArray::make(2, b'\x00')
  q3[0] = b'\x36'
  assert_eq(decode_frame(q3), Err(ProtocolViolation("qos 3 reserved")))
  // CONNECT 协议名/level 面拒绝
  let badname : FixedArray[Byte] = FixedArray::make(16, b'\x00')
  badname[0] = b'\x10'
  badname[1] = b'\x0E'
  badname[3] = b'\x04'
  badname[4] = b'\x4D'
  badname[5] = b'\x51'
  badname[6] = b'\x54'
  badname[7] = b'\x54'
  badname[8] = b'\x05'
  assert_eq(decode_frame(badname), Err(ProtocolViolation("protocol level 5")))
  // QoS1 packetId=0：编码侧与 PUBACK 解码侧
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
  let pa0 : FixedArray[Byte] = FixedArray::make(4, b'\x00')
  pa0[0] = b'\x40'
  pa0[1] = b'\x02'
  assert_eq(decode_frame(pa0), Err(InvalidPacketId(0)))
}

///|
/// 拒绝族 r4：非法 topic（解码路径 PUBLISH 通配符 topic → InvalidTopic）。
/// [V] 锚：decode_publish validate_publish_topic（frame.mbt）；MqttTopicMatcher.java
/// :16-17 通配符仅 filter 侧合法；3.1.1 §3.3.2.1 发布 topic 禁通配符。
test "mqtt-compat/compat-reject/r4 illegal publish topic in decode" {
  // topic "a/+"（0x61 0x2F 0x2B）remaining = 2+3 = 5
  let b : FixedArray[Byte] = FixedArray::make(7, b'\x00')
  b[0] = b'\x30'
  b[1] = b'\x05'
  b[2] = b'\x00'
  b[3] = b'\x03'
  b[4] = b'\x61'
  b[5] = b'\x2F'
  b[6] = b'\x2B'
  assert_eq(decode_frame(b), Err(InvalidTopic("a/+")))
}

///|
/// 拒绝族 r5：INV-5 负载拒收逐码——缺 metric / 缺 value / 非 JSON / 空负载。
/// [V] 锚：validate_payload（payload.mbt）对齐 IotMqttHandler.parseJsonPayload
/// :356-368（空/非 Map/异常→null 拒收）与 MqttTelemetryIngestor :186-191
/// rejectedPayloads 缺 metric/value 拒收计数；INV-5（porting-difficulties
/// nop-app-iot §2）。
test "mqtt-compat/compat-reject/r5 inv5 payload rejects per-code" {
  assert_eq(
    validate_payload(payload_bytes("{\"value\":1}")),
    Err(MissingMetric),
  )
  assert_eq(
    validate_payload(payload_bytes("{\"metric\":\"temp\"}")),
    Err(MissingValue),
  )
  assert_eq(validate_payload(payload_bytes("not-json{")), Err(PayloadNotJson))
  assert_eq(validate_payload(payload_bytes("[1,2]")), Err(PayloadNotJson))
  assert_eq(validate_payload(FixedArray::make(0, b'\x00')), Err(PayloadNotJson))
}

///|
/// 拒绝族 r6：errors.mbt 错误模型变体清单收口——公开通道可达变体逐码互异；
/// LengthError 为防御性变体（payload 负长度，公开 encode/decode 通道不可达构造，
/// [U] 显式声明：无公开输入可触发）。
/// [V] 锚：errors.mbt MqttError 九变体；INV-4 有限枚举禁字符串分类。
test "mqtt-compat/compat-reject/r6 error model variant closure" {
  // 公开通道可达八变体互异（构造器相等性判定）
  assert_eq(TruncatedFrame(2) == VarintOverflow(-1), false)
  assert_eq(VarintOverflow(-1) == ProtocolViolation("x"), false)
  assert_eq(ProtocolViolation("x") == InvalidPacketId(0), false)
  assert_eq(InvalidPacketId(0) == InvalidTopic("x"), false)
  assert_eq(InvalidTopic("x") == PayloadNotJson, false)
  assert_eq(PayloadNotJson == MissingMetric, false)
  assert_eq(MissingMetric == MissingValue, false)
  assert_eq(MissingValue == TruncatedFrame(2), false)
}

///|
/// topic 族 t1：'+' 单层正反例双侧（上游 Java 行为锚 + MoonBit match 实现）。
/// [V] 锚：MqttTopicMatcher.java :16（'+'）、:45-47（'+' 或逐 token 相等）、:54-55
/// （fLast != tLast → false，层级数不一致不匹配）。
test "mqtt-compat/compat-topic/t1 single-level plus" {
  // 正例
  assert_eq(topic_matches("sport/+/score1", "sport/tennis/score1"), true)
  assert_eq(topic_matches("+", "anything"), true)
  assert_eq(topic_matches("+/tennis", "sport/tennis"), true)
  // 反例：'+' 不跨层
  assert_eq(topic_matches("sport/+/score1", "sport/tennis/score2"), false)
  assert_eq(topic_matches("sport/+/score1", "sport/score1"), false)
  assert_eq(topic_matches("a/+", "a"), false)
}

///|
/// topic 族 t2：'#' 多层尾部正反例 + 父层匹配语义。
/// [V] 锚：MqttTopicMatcher.java :40-43（'#' 末 token 匹配一切）与 :52-53
/// （topic 已尽而 filter 余层恰为 '#' 含父层匹配——"sport/#" 匹配 "sport" 本身）。
test "mqtt-compat/compat-topic/t2 multi-level hash tail" {
  assert_eq(topic_matches("#", "a/b/c"), true)
  assert_eq(topic_matches("sport/#", "sport"), true)
  assert_eq(topic_matches("sport/#", "sport/tennis/score1"), true)
  // '#' 不在末位 = 非法 filter → validate 拒绝；匹配器 fail-closed 返回 false
  assert_eq(topic_matches("sport/#/score1", "sport/tennis/score1"), false)
}

///|
/// topic 族 t3：'/' 分隔与层级数不一致反例（exact 双侧）。
/// [V] 锚：MqttTopicMatcher.java :15（SEPARATOR='/')、:49-50（fLast && tLast）、
/// :54-55（fLast != tLast → false）。
test "mqtt-compat/compat-topic/t3 separator and level-count" {
  assert_eq(topic_matches("sport/tennis", "sport/tennis"), true)
  assert_eq(topic_matches("sport/tennis", "sport/tennis/extra"), false)
  assert_eq(topic_matches("sport", "sport/extra"), false)
  assert_eq(topic_matches("sport/+/score1", "devices/d1/telemetry"), false)
}

///|
/// topic 族 t4：'$share' 剥离口径——上游匹配器不感知 $share 前缀（javadoc :20
/// 「"$share/g/a/b" 已剥离后」入参），剥离由调用方完成；MoonBit 匹配器对各级
/// 不特判（同为 opaque 级），调用方剥离前后语义一致。projection 差异钉 D-3 族。
/// [S] 锚：MqttTopicMatcher.java :20 javadoc；共享订阅剥离面 = 宿主/路由载体
/// （本包无 $share 剥离函数，显式登记非遗漏）。
test "mqtt-compat/compat-topic/t4 share-prefix opaque levels" {
  assert_eq(topic_matches("$share/g/sport/+", "$share/g/sport/x"), true)
  assert_eq(topic_matches("$share/g/sport/+", "$share/g/sport/a/b"), false)
  assert_eq(topic_matches("$share/g/sport/+", "sport/x"), false)
  // filter 形态校验对 $share 前缀形态同样适用（opaque 级校验）
  assert_eq(validate_subscribe_topic("$share/g/sport/+"), Ok(()))
}

///|
/// topic 族 t5：topic 合法性（订阅 filter 校验正反例）。
/// [V] 锚：validate_subscribe_topic（topic.mbt：'#' 末位、'+/#' 独占一级、
/// 空 filter 拒绝）；3.1.1 §4.7.1 通配符规则。
test "mqtt-compat/compat-topic/t5 subscribe filter legality" {
  for
    legal in [
      "sport/+/score1", "sport/#", "#", "+", "+/+", "sport", "a/b/c", "$share/g/a/+",
    ] {
    assert_eq(validate_subscribe_topic(legal), Ok(()))
  }
  assert_eq(
    validate_subscribe_topic("sport/#/score1"),
    Err(InvalidTopic("sport/#/score1")),
  )
  assert_eq(validate_subscribe_topic("sport#"), Err(InvalidTopic("sport#")))
  assert_eq(validate_subscribe_topic("sp+ort/x"), Err(InvalidTopic("sp+ort/x")))
  assert_eq(validate_subscribe_topic("#a"), Err(InvalidTopic("#a")))
  assert_eq(validate_subscribe_topic(""), Err(InvalidTopic("")))
}

///|
/// topic 族 t6：发布端禁通配符（正反例）。
/// [V] 锚：validate_publish_topic（topic.mbt）；MqttTopicRoute 路由键面；3.1.1 §3.3.2.1。
test "mqtt-compat/compat-topic/t6 publish wildcard prohibition" {
  assert_eq(validate_publish_topic("devices/d1/telemetry"), Ok(()))
  assert_eq(
    validate_publish_topic("devices/+/telemetry"),
    Err(InvalidTopic("devices/+/telemetry")),
  )
  assert_eq(validate_publish_topic("devices/#"), Err(InvalidTopic("devices/#")))
  assert_eq(validate_publish_topic(""), Err(InvalidTopic("")))
}

///|
/// ACL 族 a1：订阅 ACL 投影正反例（fail-closed）。
/// [V] 锚：acl_subscribe（topic.mbt 空白名单=全拒）；语义锚 SimpleMqttAuthChecker.java
/// :30-37（fail-closed 拒绝链）；语料锚 MqttSubscribeAcl.java :23-25 containsWildcard
/// fail-closed 预检、:31-34 allows 自身设备主题语义（投影偏差钉 owner doc §8.4 D-3）。
test "mqtt-compat/compat-acl/a1 subscribe acl projection" {
  let patterns = ["devices/+/telemetry", "shadow/#"]
  // 正例：单层匹配与 '#' 深层匹配放行
  assert_eq(acl_subscribe(patterns, "devices/d1/telemetry"), true)
  assert_eq(acl_subscribe(patterns, "shadow/d1/desired"), true)
  // 反例：层级错位/越权 topic 拒绝
  assert_eq(acl_subscribe(patterns, "devices/d1/telemetry/extra"), false)
  assert_eq(acl_subscribe(patterns, "ota/d1/chunk"), false)
  // 空白名单 = 全拒（fail-closed，SimpleMqttAuthChecker :30-34 拒绝链语义同形）
  assert_eq(acl_subscribe([], "devices/d1/telemetry"), false)
  // 非法 pattern fail-closed 拒绝（MqttSubscribeAcl containsWildcard 预检语义同形）
  assert_eq(acl_subscribe(["sport/#/x"], "sport/tennis/x"), false)
}
