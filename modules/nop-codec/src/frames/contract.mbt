/// frames/：上游 nop-network/nop-codec 帧契约投影（IPacketCodec + IBinaryCodec +
/// AbstractByteBufCodec 适配）。探针钉（path@commit 存在且为 HEAD 祖先形，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
/// 下 nop-network/nop-codec/src/main/java/io/nop/codec/{IPacketCodec.java,IBinaryCodec.java,
/// support/AbstractByteBufCodec.java}。
/// INV-F1：`UNDETERMINED_LENGTH`/`CORRUPTED_FRAME` 常量逐字（-1/-2）；
///   determine_packet_length 数据不全 → UNDETERMINED_LENGTH，长度非法 → CORRUPTED_FRAME。
/// INV-F2：帧 = 大端长度前缀 + payload；前缀宽度仅 2（u16）/4（u32）。
/// INV-F3：`BinaryCodec` trait = IBinaryCodec 投影：encode_bytes/decode_bytes 为抽象面，
///   encode_buf/decode_buf 为默认面（bytes↔buf 单点适配，AbstractByteBufCodec 投影）。
/// INV-F4：本包纯函数无 IO；Netty ByteBuf/缓冲区语义归宿主（buf 载体=字节投影）。
/// INV-F5：错误面有限枚举 `FrameError`（可判定分类），禁止字符串分类。

///|
/// 上游 IPacketCodec 常量逐字：数据不全（还无法确定长度）/ 帧损坏。
pub const UNDETERMINED_LENGTH : Int32 = -1

///|
/// 上游 IPacketCodec 常量逐字：帧损坏（长度非法）。
pub const CORRUPTED_FRAME : Int32 = -2

///|
/// 防御上限：长度前缀超过此值视为损坏帧（CORRUPTED_FRAME），防止荒谬长度分配
///（上游 javadoc「长度不正确 → CORRUPTED_FRAME」的投影面）。
pub const MAX_FRAME_LENGTH : Int32 = 16777216

///|
/// 帧错误（INV-F5 有限枚举）：数据不全 / 帧损坏 / 注入编解码器错误透传。
#derive(Eq, @debug.Debug)
pub(all) enum FrameError {
  /// 数据不全（对齐 UNDETERMINED_LENGTH 语义）
  FUndetermined
  /// 帧损坏（对齐 CORRUPTED_FRAME 语义）
  FCorrupted
  /// 注入编解码器报错（透传 prims.CodecError）
  FCodec(@prims.CodecError)
}

///|
/// 上游 `determinePacketLength` 投影：返回帧总长（前缀 + payload）。
/// 可用字节少于前缀宽度或帧未收全 → `UNDETERMINED_LENGTH`；
/// 长度前缀非法（超过 MAX_FRAME_LENGTH）→ `CORRUPTED_FRAME`。
pub fn determine_packet_length(
  buf : FixedArray[Byte],
  prefix_bytes : Int32,
) -> Int32 {
  if prefix_bytes != 2 && prefix_bytes != 4 {
    return CORRUPTED_FRAME
  }
  if buf.length() < prefix_bytes {
    return UNDETERMINED_LENGTH
  }
  let max_frame = MAX_FRAME_LENGTH.reinterpret_as_uint()
  let length : UInt32 = if prefix_bytes == 2 {
    match @prims.read_prefix_u16(buf, 0) {
      Ok(v) => v.reinterpret_as_uint()
      Err(_) => return CORRUPTED_FRAME
    }
  } else {
    match @prims.read_prefix_u32(buf, 0) {
      Ok(v) => v
      Err(_) => return CORRUPTED_FRAME
    }
  }
  if length > max_frame {
    return CORRUPTED_FRAME
  }
  if buf.length() < prefix_bytes + length.reinterpret_as_int() {
    return UNDETERMINED_LENGTH
  }
  prefix_bytes + length.reinterpret_as_int()
}

///|
/// IBinaryCodec 投影（INV-F3）：encode_bytes/decode_bytes 抽象面 +
/// encode_buf/decode_buf 默认面（bytes→buf→bytes 单点适配，AbstractByteBufCodec 投影；
/// buf 载体=字节投影 `FixedArray[Byte]`，Netty ByteBuf 归宿主）。
pub(open) trait BinaryCodec {
  /// IBinaryCodec.encodeBytes：对象面 T=字节 payload 的策略编码
  fn encode_bytes(Self, FixedArray[Byte]) -> Result[
    FixedArray[Byte],
    @prims.CodecError,
  ]
  /// IBinaryCodec.decodeBytes
  fn decode_bytes(Self, FixedArray[Byte]) -> Result[
    FixedArray[Byte],
    @prims.CodecError,
  ]
}

///|
/// IBinaryCodec.encodeBuf 默认面的等价投影（AbstractByteBufCodec 抽象类把默认面
/// 上提为单一适配点；本工具链 trait 无默认方法体，等价落为 trait 上界的通用适配函数）：
/// bytes→buf→encode_bytes 单点适配。
pub fn[T : BinaryCodec] encode_buf_default(
  codec : T,
  data : FixedArray[Byte],
) -> Result[FixedArray[Byte], @prims.CodecError] {
  codec.encode_bytes(data)
}

///|
/// IBinaryCodec.decodeBuf 默认面的等价投影：bytes→buf→decode_bytes。
pub fn[T : BinaryCodec] decode_buf_default(
  codec : T,
  data : FixedArray[Byte],
) -> Result[FixedArray[Byte], @prims.CodecError] {
  codec.decode_bytes(data)
}

///|
/// 恒等编解码器（透传策略，测试与默认组帧用）。
pub(all) struct IdentityCodec {}

///|
impl BinaryCodec for IdentityCodec with fn encode_bytes(_self, data) {
  Ok(data)
}

///|
impl BinaryCodec for IdentityCodec with fn decode_bytes(_self, data) {
  Ok(data)
}

///|
/// hex 编解码策略（IBinaryCodec 注入示例：bytes↔hex 文本语义）。
pub(all) struct HexCodec {}

///|
impl BinaryCodec for HexCodec with fn encode_bytes(_self, data) {
  @prims.hex_decode(@prims.hex_encode(data))
}

///|
impl BinaryCodec for HexCodec with fn decode_bytes(_self, data) {
  @prims.hex_decode(@prims.hex_encode(data))
}

///|
/// hex 策略帧往返便捷出口（HexCodec 注入示例的常规消费面：encode_bytes 策略组帧 +
/// decode_bytes 策略解帧）。
pub fn hex_frame_roundtrip(
  prefix_bytes : Int32,
  payload : FixedArray[Byte],
) -> Result[FixedArray[Byte], FrameError] {
  match encode_frame_with(HexCodec::{ }, prefix_bytes, payload) {
    Err(e) => Err(e)
    Ok(wire) => decode_frame_with(HexCodec::{ }, prefix_bytes, wire)
  }
}

///|
/// 恒等策略帧往返便捷出口（IdentityCodec 注入示例的常规消费面：encode_bytes 策略组帧 +
/// decode_bytes 策略解帧）。
pub fn frame_roundtrip(
  prefix_bytes : Int32,
  payload : FixedArray[Byte],
) -> Result[FixedArray[Byte], FrameError] {
  match encode_frame_with(IdentityCodec::{ }, prefix_bytes, payload) {
    Err(e) => Err(e)
    Ok(wire) => decode_frame_with(IdentityCodec::{ }, prefix_bytes, wire)
  }
}

///|
/// 泛型组帧（IPacketCodec.encodeToBuf 投影，注入策略 T: BinaryCodec）：
/// encode_bytes(payload) 后加大端长度前缀。策略报错 → FCodec 透传。
pub fn[T : BinaryCodec] encode_frame_with(
  _codec : T,
  prefix_bytes : Int32,
  payload : FixedArray[Byte],
) -> Result[FixedArray[Byte], FrameError] {
  let body = match T::encode_bytes(_codec, payload) {
    Ok(b) => b
    Err(e) => return Err(FCodec(e))
  }
  frame_encode(prefix_bytes, body)
}

///|
/// 泛型解帧（IPacketCodec.decodeFromBuf 投影，注入策略 T: BinaryCodec）。
pub fn[T : BinaryCodec] decode_frame_with(
  _codec : T,
  prefix_bytes : Int32,
  buf : FixedArray[Byte],
) -> Result[FixedArray[Byte], FrameError] {
  match frame_decode(prefix_bytes, buf) {
    Err(e) => Err(e)
    Ok(body) =>
      match T::decode_bytes(_codec, body) {
        Ok(b) => Ok(b)
        Err(e) => Err(FCodec(e))
      }
  }
}

///|
/// trait 对象形态解帧（IPacketCodec.decodeFromBuf 投影，注入 &BinaryCodec）。
pub fn decode_frame_obj(
  codec : &BinaryCodec,
  prefix_bytes : Int32,
  buf : FixedArray[Byte],
) -> Result[FixedArray[Byte], FrameError] {
  match frame_decode(prefix_bytes, buf) {
    Err(e) => Err(e)
    Ok(body) =>
      match codec.decode_bytes(body) {
        Ok(b) => Ok(b)
        Err(e) => Err(FCodec(e))
      }
  }
}

///|
/// trait 对象形态组帧（IPacketCodec.encodeToBuf 投影，注入 &BinaryCodec）。
pub fn encode_frame_obj(
  codec : &BinaryCodec,
  prefix_bytes : Int32,
  payload : FixedArray[Byte],
) -> Result[FixedArray[Byte], FrameError] {
  match codec.encode_bytes(payload) {
    Err(e) => Err(FCodec(e))
    Ok(body) => frame_encode(prefix_bytes, body)
  }
}

///|
/// trait 对象形态 buf 默认面（AbstractByteBufCodec 适配投影的装箱形态）。
pub fn encode_buf_obj(
  codec : &BinaryCodec,
  data : FixedArray[Byte],
) -> Result[FixedArray[Byte], @prims.CodecError] {
  codec.encode_bytes(data)
}

///|
/// 恒等组帧：大端长度前缀 + payload（IPacketCodec.encodeToBuf/encodeToBytes 投影，
/// T=字节 payload）。前缀宽度非法或 payload 超上限 → FCorrupted；写前缀越界不可能
///（缓冲按需构造），仍透传为 FCorrupted 以保总面有限。
pub fn frame_encode(
  prefix_bytes : Int32,
  payload : FixedArray[Byte],
) -> Result[FixedArray[Byte], FrameError] {
  if prefix_bytes != 2 && prefix_bytes != 4 {
    return Err(FCorrupted)
  }
  if payload.length() > MAX_FRAME_LENGTH {
    return Err(FCorrupted)
  }
  if prefix_bytes == 2 && payload.length() > 0xFFFF {
    return Err(FCorrupted)
  }
  let total = prefix_bytes + payload.length()
  let out : FixedArray[Byte] = FixedArray::make(total, b'\x00')
  let written = if prefix_bytes == 2 {
    match @prims.write_prefix_u16(out, 0, payload.length()) {
      Ok(n) => n
      Err(_) => return Err(FCorrupted)
    }
  } else {
    match
      @prims.write_prefix_u32(out, 0, payload.length().reinterpret_as_uint()) {
      Ok(n) => n
      Err(_) => return Err(FCorrupted)
    }
  }
  for i in 0..<payload.length() {
    out[written + i] = payload[i]
  }
  Ok(out)
}

///|
/// 恒等解帧：读大端长度前缀 + 取 payload（IPacketCodec.decodeFromBuf/
/// decodeFromBytes 投影）。数据不全 → FUndetermined（UNDETERMINED_LENGTH 对齐）；
/// 长度非法 → FCorrupted（CORRUPTED_FRAME 对齐）。
pub fn frame_decode(
  prefix_bytes : Int32,
  buf : FixedArray[Byte],
) -> Result[FixedArray[Byte], FrameError] {
  let total = determine_packet_length(buf, prefix_bytes)
  if total == UNDETERMINED_LENGTH {
    return Err(FUndetermined)
  }
  if total == CORRUPTED_FRAME {
    return Err(FCorrupted)
  }
  let payload : FixedArray[Byte] = FixedArray::make(
    total - prefix_bytes,
    b'\x00',
  )
  for i in 0..<payload.length() {
    payload[i] = buf[prefix_bytes + i]
  }
  Ok(payload)
}

///|
/// PacketCodec：IPacketCodec 注入面（策略函数注入形态——编码/解码策略以函数字段
/// 装入 struct；trait 值装箱另见 `&BinaryCodec` 形态）。前缀宽度 2/4；策略报错 → FCodec 透传。
pub(all) struct PacketCodec {
  prefix_bytes : Int32
  encode_fn : (FixedArray[Byte]) -> Result[FixedArray[Byte], @prims.CodecError]
  decode_fn : (FixedArray[Byte]) -> Result[FixedArray[Byte], @prims.CodecError]
}

///|
/// PacketCodec::determinePacketLength 投影。
pub fn PacketCodec::determine_packet_length(
  self : PacketCodec,
  buf : FixedArray[Byte],
) -> Int32 {
  determine_packet_length(buf, self.prefix_bytes)
}

///|
/// PacketCodec::encodeToBytes 投影。
pub fn PacketCodec::encode_frame(
  self : PacketCodec,
  payload : FixedArray[Byte],
) -> Result[FixedArray[Byte], FrameError] {
  let body = match (self.encode_fn)(payload) {
    Ok(b) => b
    Err(e) => return Err(FCodec(e))
  }
  frame_encode(self.prefix_bytes, body)
}

///|
/// PacketCodec::decodeFromBytes 投影。
pub fn PacketCodec::decode_frame(
  self : PacketCodec,
  buf : FixedArray[Byte],
) -> Result[FixedArray[Byte], FrameError] {
  match frame_decode(self.prefix_bytes, buf) {
    Err(e) => Err(e)
    Ok(body) =>
      match (self.decode_fn)(body) {
        Ok(b) => Ok(b)
        Err(e) => Err(FCodec(e))
      }
  }
}
