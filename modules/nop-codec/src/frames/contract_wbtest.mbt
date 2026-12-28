/// frames 契约测试：帧往返 / 截断→UNDETERMINED / 损坏长度→CORRUPTED_FRAME /
/// 注入策略（trait 泛型 + trait 对象 + PacketCodec 函数注入）/ bytes↔buf 适配。

///|
fn bytes_of(hex : String) -> FixedArray[Byte] {
  match @prims.hex_decode(hex) {
    Ok(b) => b
    Err(_) => abort("test fixture hex 解码失败")
  }
}

///|
fn bytes_eq(a : FixedArray[Byte], b : FixedArray[Byte]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for i in 0..<a.length() {
    if a[i] != b[i] {
      return false
    }
  }
  true
}

///|
/// 帧往返恒等：恒等策略 + u16/u32 两种前缀宽度 encode→decode 恒等；
/// 线形 = 大端前缀 + payload 逐字核对。
test "frame roundtrip u16/u32 identity strategy" {
  let payload = bytes_of("cafebabe")
  let f16 = match frame_encode(2, payload) {
    Ok(b) => b
    Err(_) => fail("frame_encode u16 failed")
  }
  assert_true(bytes_eq(f16, bytes_of("0004cafebabe")))
  assert_eq(frame_decode(2, f16), Ok(payload))
  let f32 = match frame_encode(4, payload) {
    Ok(b) => b
    Err(_) => fail("frame_encode u32 failed")
  }
  assert_true(bytes_eq(f32, bytes_of("00000004cafebabe")))
  assert_eq(frame_decode(4, f32), Ok(payload))
  // 注入泛型策略往返（恒等）
  let rt = encode_frame_with(IdentityCodec::{ }, 2, payload)
  let decoded = match rt {
    Ok(b) => decode_frame_with(IdentityCodec::{ }, 2, b)
    Err(_) => fail("encode_frame_with failed")
  }
  assert_eq(decoded, Ok(payload))
  // 注入 hex 策略：encode_bytes=hex_decode∘hex_encode（字节恒等），线形 = 前缀 + payload
  let hx = encode_frame_with(HexCodec::{ }, 2, payload)
  let hx_bytes = match hx {
    Ok(b) => b
    Err(_) => fail("hex strategy encode failed")
  }
  assert_true(bytes_eq(hx_bytes, bytes_of("0004cafebabe")))
  let hx_back = match decode_frame_with(HexCodec::{ }, 2, hx_bytes) {
    Ok(b) => b
    Err(_) => fail("hex strategy decode failed")
  }
  assert_true(bytes_eq(hx_back, payload))
}

///|
/// 截断 → UNDETERMINED_LENGTH（头部不足 / 帧未收全两段）；解帧 → FUndetermined。
test "truncated buffer -> UNDETERMINED_LENGTH" {
  let full = bytes_of("0004cafebabe")
  assert_eq(determine_packet_length(full, 2), 6)
  for k in 0..<6 {
    let cut : FixedArray[Byte] = FixedArray::make(k, b'\x00')
    for i in 0..<k {
      cut[i] = full[i]
    }
    assert_eq(determine_packet_length(cut, 2), UNDETERMINED_LENGTH)
    assert_eq(frame_decode(2, cut), Err(FUndetermined))
  }
  // u32 前缀：头部 3 字节仍 UNDETERMINED
  let head3 : FixedArray[Byte] = FixedArray::make(3, b'\x00')
  assert_eq(determine_packet_length(head3, 4), UNDETERMINED_LENGTH)
}

///|
/// 损坏长度 → CORRUPTED_FRAME（前缀超 MAX_FRAME_LENGTH）；解帧 → FCorrupted；
/// 非法前缀宽度 → CORRUPTED_FRAME / FCorrupted；u16 组帧 payload 超 0xFFFF 拒绝。
test "corrupted length -> CORRUPTED_FRAME" {
  // CORRUPTED 面仅在 u32 前缀可达（u16 上限 0xFFFF 恒小于 MAX_FRAME_LENGTH——
  // 差异登记：u16 截断一律 UNDETERMINED_LENGTH，与上游「长度不正确」面按宽度切分）
  let bad32 = bytes_of("ffffffff00000000")
  assert_eq(determine_packet_length(bad32, 4), CORRUPTED_FRAME)
  assert_eq(frame_decode(4, bad32), Err(FCorrupted))
  let ok = bytes_of("0004cafebabe")
  assert_eq(determine_packet_length(ok, 3), CORRUPTED_FRAME)
  assert_eq(frame_encode(3, bytes_of("aa")), Err(FCorrupted))
  let big : FixedArray[Byte] = FixedArray::make(0x10000, b'\x00')
  assert_eq(frame_encode(2, big), Err(FCorrupted))
}

///|
/// 注入策略三形态：泛型 T:BinaryCodec、trait 对象 &BinaryCodec、PacketCodec 函数注入
/// （策略错误透传 FCodec + determine_packet_length 方法面）。
test "injected strategies: generic / trait object / PacketCodec" {
  let payload = bytes_of("00ff")
  // trait 对象形态
  let obj_enc = encode_frame_obj(IdentityCodec::{ } as &BinaryCodec, 2, payload)
  let obj_bytes = match obj_enc {
    Ok(b) => b
    Err(_) => fail("encode_frame_obj failed")
  }
  let obj_back = decode_frame_obj(
    IdentityCodec::{ } as &BinaryCodec,
    2,
    obj_bytes,
  )
  assert_eq(obj_back, Ok(payload))
  // buf 默认面（AbstractByteBufCodec 适配投影）：装箱 + 泛型两形态恒等
  let buf_out = encode_buf_obj(IdentityCodec::{ } as &BinaryCodec, payload)
  assert_eq(buf_out, Ok(payload))
  assert_eq(encode_buf_default(IdentityCodec::{ }, payload), Ok(payload))
  let dflt = decode_buf_default(HexCodec::{ }, bytes_of("00ff"))
  assert_eq(dflt, Ok(bytes_of("00ff")))
  // PacketCodec 函数注入（恒等策略）
  let pc : PacketCodec = {
    prefix_bytes: 2,
    encode_fn: fn(data) { Ok(data) },
    decode_fn: fn(data) { Ok(data) },
  }
  assert_eq(pc.determine_packet_length(bytes_of("0004aabbccdd")), 6)
  let pc_enc = pc.encode_frame(payload)
  let pc_bytes = match pc_enc {
    Ok(b) => b
    Err(_) => fail("PacketCodec encode failed")
  }
  assert_eq(pc.decode_frame(pc_bytes), Ok(payload))
  // 策略错误透传 FCodec
  let bad : PacketCodec = {
    prefix_bytes: 2,
    encode_fn: fn(_data) { Err(@prims.EUnknown("inject fail")) },
    decode_fn: fn(_data) { Err(@prims.EUnknown("inject fail")) },
  }
  assert_eq(
    bad.encode_frame(payload),
    Err(FCodec(@prims.EUnknown("inject fail"))),
  )
  assert_eq(
    bad.decode_frame(bytes_of("0002aabb")),
    Err(FCodec(@prims.EUnknown("inject fail"))),
  )
}

///|
/// hex 策略便捷出口往返（hex_frame_roundtrip 常规消费面）。
test "strategy convenience roundtrips" {
  let payload = bytes_of("deadbeef")
  assert_eq(hex_frame_roundtrip(2, payload), Ok(payload))
  assert_eq(hex_frame_roundtrip(4, payload), Ok(payload))
  assert_eq(frame_roundtrip(2, payload), Ok(payload))
}
