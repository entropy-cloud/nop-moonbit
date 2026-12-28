/// INV-C2 framing：length-field 前缀闭面（ModelBasedPacketCodec.java:58-77 构造 +
/// :96-161 determinePacketLength + writeUnadjustedFrameLength 镜像）。
/// 粘包/拆包累积 = PacketCodecHandler 宿主语义（Non-Goals）——本包为单帧
/// encode/decode 纯面；上游不足 UNDETERMINED_LENGTH 交宿主累积，本包显式
/// NoEnoughData 失败投影。

///|
/// length-field 前缀帧配置（ModelBasedPacketCodec 构造参数闭面投影）。
/// initial_bytes_to_strip 须为 0（非零构造即 ERR_RECORD_ATTRIBUTE_NOT_IMPLEMENTED，
/// :70-73）；length_field_length ∈ {1,2,3,4,8}（否则
/// ERR_RECORD_UNSUPPORTED_PACKET_LENGTH_FIELD_LENGTH）。
#derive(Eq, Debug)
pub(all) struct FrameConfig {
  max_frame_length : Int32
  length_field_offset : Int32
  length_field_length : Int32
  length_adjustment : Int32
  initial_bytes_to_strip : Int32
  length_endian : Endian
}

///|
/// 缺省：u32be 长度字段、无调整、maxFrameLength=0（不限，上游 maxFrameLength>0
/// 才启用判定）。
pub fn FrameConfig::default() -> FrameConfig {
  {
    max_frame_length: 0,
    length_field_offset: 0,
    length_field_length: 4,
    length_adjustment: 0,
    initial_bytes_to_strip: 0,
    length_endian: Big,
  }
}

///|
/// 构造期硬限制校验（:70-73 strip 非零 + default 分支 unsupported 长度投影）。
pub fn FrameConfig::validate(self : FrameConfig) -> Unit raise CodecError {
  if self.initial_bytes_to_strip != 0 {
    raise CodecError::AttributeNotImplemented(
      "initialBytesToStrip",
      self.initial_bytes_to_strip,
    )
  }
  match self.length_field_length {
    1 | 2 | 3 | 4 | 8 => ()
    n => raise CodecError::UnsupportedPacketLengthFieldLength(n)
  }
}

///|
fn end_offset(cfg : FrameConfig) -> Int32 {
  cfg.length_field_offset + cfg.length_field_length
}

///|
/// getUnadjustedFrameLength 镜像：绝对 offset 处无符号读（1/2/3/4 字节）、
/// 8 字节有符号 long；其余 unsupported。
fn unadjusted_frame_length(
  buf : FixedArray[Byte],
  offset : Int32,
  length : Int32,
  endian : Endian,
) -> Int64 raise CodecError {
  let r = ByteReader::new(buf)
  r.skip(offset)
  match length {
    1 => r.read_u8().to_int64()
    2 =>
      (if endian is Big { r.read_u16be() } else { r.read_u16le() }).to_int64()
    3 =>
      (if endian is Big { r.read_u24be() } else { r.read_u24le() }).to_int64()
    4 => r.read_u32(endian~)
    8 => r.read_i64(endian~)
    n => raise CodecError::UnsupportedPacketLengthFieldLength(n)
  }
}

///|
/// 写定宽长度字段（writeUnadjustedFrameLength 镜像：Netty writeByte/writeShort/
/// writeMedium/writeInt/writeLong——字段宽度内低 N 位截断）。
fn write_unadjusted_frame_length(
  w : ByteWriter,
  length : Int32,
  frame_length : Int64,
  endian : Endian,
) -> Unit raise CodecError {
  match length {
    1 => w.write_u8(frame_length.to_int() & 0xFF)
    2 => {
      let v = frame_length.to_int() & 0xFFFF
      if endian is Big {
        w.write_u16be(v)
      } else {
        w.write_u16le(v)
      }
    }
    3 => {
      let v = frame_length.to_int() & 0xFFFFFF
      if endian is Big {
        w.write_u24be(v)
      } else {
        w.write_u24le(v)
      }
    }
    4 => {
      let v = frame_length.to_int()
      if endian is Big {
        w.write_u32be(v.reinterpret_as_uint())
      } else {
        w.write_u32le(v.reinterpret_as_uint())
      }
    }
    8 =>
      if endian is Big {
        w.write_u64be(frame_length)
      } else {
        w.write_u64le(frame_length)
      }
    n => raise CodecError::UnsupportedPacketLengthFieldLength(n)
  }
}

///|
/// determinePacketLength（:96-161 判定链逐步镜像）：不足 endOffset →
/// NoEnoughData；raw<0 → FieldLengthNegative；+adjustment+endOffset 后 <
/// endOffset → FieldLengthTooSmall；max>0 且超 → FieldLengthTooLarge；
/// strip 超 → FieldLengthTooSmall。返回帧总长（含长度字段区）。
pub fn determine_packet_length(
  buf : FixedArray[Byte],
  cfg : FrameConfig,
  pos~ : Int32 = 0,
) -> Int64 raise CodecError {
  let eoff = end_offset(cfg)
  let readable = buf.length() - pos
  if readable < eoff {
    raise CodecError::NoEnoughData(eoff, readable)
  }
  let raw = unadjusted_frame_length(
    buf,
    pos + cfg.length_field_offset,
    cfg.length_field_length,
    cfg.length_endian,
  )
  if raw < 0L {
    raise CodecError::FieldLengthNegative(raw)
  }
  let frame_length = raw + cfg.length_adjustment.to_int64() + eoff.to_int64()
  if frame_length < eoff.to_int64() {
    raise CodecError::FieldLengthTooSmall(frame_length, eoff)
  }
  if cfg.max_frame_length > 0 && frame_length > cfg.max_frame_length.to_int64() {
    raise CodecError::FieldLengthTooLarge(frame_length, cfg.max_frame_length)
  }
  if cfg.initial_bytes_to_strip.to_int64() > frame_length {
    raise CodecError::FieldLengthTooSmall(
      frame_length,
      cfg.initial_bytes_to_strip,
    )
  }
  frame_length
}

///|
/// encode_frame（encodeToBuf :216 镜像）：先落 endOffset 个零 + record 体，
/// 回填长度字段 = endIndex - endOffset - adjustment（Netty 语义：字段宽度内
/// 低 N 位截断）。record 体长度 - adjustment < 0 → FieldLengthNegative 显式
/// 失败投影（上游该路径假定为正）。
pub fn encode_frame(
  payload : FixedArray[Byte],
  cfg : FrameConfig,
) -> FixedArray[Byte] raise CodecError {
  cfg.validate()
  let eoff = end_offset(cfg)
  let len = payload.length() - cfg.length_adjustment
  if len < 0 {
    raise CodecError::FieldLengthNegative(len.to_int64())
  }
  let w = ByteWriter::new(cap=eoff + payload.length())
  for _ in 0..<eoff {
    w.write_u8(0)
  }
  w.write_bytes(payload)
  // 回填长度字段（encodeToBuf：writerIndex 回退到 lengthFieldOffset 重写零区，
  // 再恢复到 endIndex）——就地覆写缓冲前缀。
  w.truncate(cfg.length_field_offset)
  write_unadjusted_frame_length(
    w,
    cfg.length_field_length,
    len.to_int64(),
    cfg.length_endian,
  )
  w.truncate(eoff + payload.length())
  w.to_bytes()
}

///|
/// decode_frame（decodeFromBuf :167 单帧面）：skipBytes(endOffset) 后取
/// frameLength - endOffset - strip 字节 record 体。粘包/拆包累积=宿主。
pub fn decode_frame(
  buf : FixedArray[Byte],
  cfg : FrameConfig,
) -> FixedArray[Byte] raise CodecError {
  cfg.validate()
  let eoff = end_offset(cfg)
  let frame_length = determine_packet_length(buf, cfg)
  if buf.length() < frame_length.to_int() {
    raise CodecError::NoEnoughData(frame_length.to_int(), buf.length())
  }
  let body_len = frame_length.to_int() - eoff - cfg.initial_bytes_to_strip
  let r = ByteReader::new(buf)
  r.skip(eoff + cfg.initial_bytes_to_strip)
  r.read_bytes(body_len)
}
