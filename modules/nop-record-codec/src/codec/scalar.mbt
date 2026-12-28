/// INV-C4 标量字段编码闭子集：上游 codec/impl LVFieldBinaryCodec（len<=0→空、
/// len>max → ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG）+ AbstractFixedLengthAsciiCodec
/// （定长 ASCII：不足补空格）投影。FLOAT(f32)=超子集降级（module README 降级表）。
/// 类型不匹配 → UnknownFieldType（ERR_RECORD_UNKNOWN_FIELD_TYPE 投影）。

///|
/// 字段类型闭子集（StdDataType 二进制面 + codec/impl 子集投影）。
#derive(Eq, Debug)
pub(all) enum FieldType {
  TU8
  TI8
  TU16
  TI16
  TU24
  TU32
  TI32
  TU64
  TI64
  TF64
  /// u8 0/1（BOOL 位投影）
  TBool
  /// 定长 ASCII（AbstractFixedLengthAsciiCodec：不足补空格、超长显式失败）
  TFixedStr(Int32)
  /// LV 字段：u16be 长度 + 体（LVFieldBinaryCodec 闭子集投影）
  TLVBytes
}

///|
/// 字段值闭域（整数统一 Int64 承载；u32/u64 全值域可表达）。
#derive(Eq, Debug)
pub(all) enum FieldValue {
  VInt(Int64)
  VFloat(Double)
  VStr(String)
  VBytes(FixedArray[Byte])
}

///|
fn expect_int(v : FieldValue) -> Int64 raise CodecError {
  match v {
    VInt(n) => n
    _ => raise CodecError::UnknownFieldType("VInt expected")
  }
}

///|
fn expect_float(v : FieldValue) -> Double raise CodecError {
  match v {
    VFloat(x) => x
    _ => raise CodecError::UnknownFieldType("VFloat expected")
  }
}

///|
fn expect_str(v : FieldValue) -> String raise CodecError {
  match v {
    VStr(s) => s
    _ => raise CodecError::UnknownFieldType("VStr expected")
  }
}

///|
fn expect_bytes(v : FieldValue) -> FixedArray[Byte] raise CodecError {
  match v {
    VBytes(bs) => bs
    _ => raise CodecError::UnknownFieldType("VBytes expected")
  }
}

///|
fn bytes_of(s : String) -> FixedArray[Byte] {
  let bs = @utf8.encode(s)
  let out : FixedArray[Byte] = FixedArray::make(bs.length(), b'\x00')
  for i in 0..<bs.length() {
    out[i] = bs[i]
  }
  out
}

///|
fn string_of(bs : FixedArray[Byte]) -> String raise CodecError {
  @utf8.decode(Bytes::from_array(bs)) catch {
    _ => raise CodecError::BadBytes("fixed-str utf8 decode failed")
  }
}

///|
/// 单字段编码（write_u8..write_f64 面按 FieldType 分派；字段序由调用方
/// schema 驱动 = 上游 RecordObjectMeta 语义）。
pub fn encode_field(
  w : ByteWriter,
  ftype : FieldType,
  v : FieldValue,
) -> Unit raise CodecError {
  match ftype {
    TU8 => {
      let n = expect_int(v)
      if n < 0L || n > 0xFFL {
        raise CodecError::DecodeLengthTooLong(0, n.to_int(), 0xFF)
      }
      w.write_u8(n.to_int())
    }
    TI8 => w.write_u8(expect_int(v).to_int())
    TU16 => {
      let n = expect_int(v)
      if n < 0L || n > 0xFFFFL {
        raise CodecError::DecodeLengthTooLong(0, n.to_int(), 0xFFFF)
      }
      w.write_u16be(n.to_int())
    }
    TI16 => w.write_u16be(expect_int(v).to_int())
    TU24 => {
      let n = expect_int(v)
      if n < 0L || n > 0xFFFFFFL {
        raise CodecError::DecodeLengthTooLong(0, n.to_int(), 0xFFFFFF)
      }
      w.write_u24be(n.to_int())
    }
    TU32 => {
      let n = expect_int(v)
      if n < 0L || n > 0xFFFFFFFFL {
        raise CodecError::DecodeLengthTooLong(0, n.to_int(), 0x7FFFFFFF)
      }
      w.write_u32be(n.to_int().reinterpret_as_uint())
    }
    TI32 => w.write_u32be(expect_int(v).to_int().reinterpret_as_uint())
    TU64 => w.write_u64be(expect_int(v))
    TI64 => w.write_u64be(expect_int(v))
    TF64 => w.write_f64be(expect_float(v))
    TBool => {
      let n = expect_int(v)
      w.write_u8(if n == 0L { 0 } else { 1 })
    }
    TFixedStr(n) => {
      let bs = bytes_of(expect_str(v))
      if bs.length() > n {
        raise CodecError::DecodeLengthTooLong(0, bs.length(), n)
      }
      w.write_bytes(bs)
      for _ in 0..<(n - bs.length()) {
        w.write_u8(0x20)
      }
    }
    TLVBytes => {
      let bs = expect_bytes(v)
      if bs.length() > 0xFFFF {
        raise CodecError::DecodeLengthTooLong(0, bs.length(), 0xFFFF)
      }
      w.write_u16be(bs.length())
      if bs.length() > 0 {
        w.write_bytes(bs)
      }
    }
  }
}

///|
/// 单字段解码（read_u8..read_f64 面按 FieldType 分派；LV len<=0 → 空体，
/// LVFieldBinaryCodec len<=0 → null 投影）。
pub fn decode_field(
  r : ByteReader,
  ftype : FieldType,
) -> FieldValue raise CodecError {
  match ftype {
    TU8 => VInt(r.read_u8().to_int64())
    TI8 => {
      let v = r.read_u8()
      VInt(if v >= 128 { v.to_int64() - 256L } else { v.to_int64() })
    }
    TU16 => VInt(r.read_u16be().to_int64())
    TI16 => {
      let v = r.read_u16be()
      VInt((if v >= 0x8000 { v - 0x10000 } else { v }).to_int64())
    }
    TU24 => VInt(r.read_u24be().to_int64())
    TU32 => VInt(r.read_u32(endian=Big))
    TI32 => {
      let v = r.read_u32(endian=Big)
      VInt(if v > 0x7FFFFFFFL { v - 0x100000000L } else { v })
    }
    TU64 => VInt(r.read_i64(endian=Big))
    TI64 => VInt(r.read_i64(endian=Big))
    TF64 => VFloat(r.read_f64(endian=Big))
    TBool => VInt(if r.read_u8() == 0 { 0L } else { 1L })
    TFixedStr(n) => {
      let bs = r.read_bytes(n)
      let mut end = n
      while end > 0 && bs[end - 1] == b' ' {
        end = end - 1
      }
      let kept : FixedArray[Byte] = FixedArray::make(end, b'\x00')
      for i in 0..<end {
        kept[i] = bs[i]
      }
      VStr(string_of(kept))
    }
    TLVBytes => {
      let len = r.read_u16be()
      if len == 0 {
        VBytes(FixedArray::make(0, b'\x00'))
      } else {
        VBytes(r.read_bytes(len))
      }
    }
  }
}
