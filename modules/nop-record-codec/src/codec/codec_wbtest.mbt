/// WI24 契约验收测试（plan Phase 1 清单对应，闭裁决 (a)-(e) 逐项）：
/// ① 缓冲投影 be/le 定宽 + f64 位投影往返（INV-C1）
/// ② 标量类型 roundtrip 向量（INV-C4：u8..u64/i8/i16/i32/i64/f64/bool）
/// ③ FixedStr 定长补空格/超长失败 + LV 空体/roundtrip + 类型不匹配（INV-C4）
/// ④ framing 参数矩阵（offset/length 1|2|3|4|8/adjustment/endian）（INV-C2）
/// ⑤ maxFrameLength 越界 too-large / too-small / negative（INV-C3 RecordErrors 面）
/// ⑥ truncated 输入 NoEnoughData + unsupported lengthFieldLength +
///    initialBytesToStrip 非零 AttributeNotImplemented
/// ⑦ record 闭面 roundtrip / 缺字段 / 类型不匹配 / 空 record（INV-C5）
/// ⑧ packet 闭链 encode_packet/decode_packet 往返 + 错误面组合
/// 超出子集差异清单见 module README 降级表（FLOAT f32/自定义 lengthFieldCodec/
/// 粘包累积/传输面=宿主）。

///|
/// 测试面 Outcome enum（result_error_return lint：Result 出口→类型化承载，
/// nop-plugin TrOutcome 先例形）。
#derive(Eq, Debug)
enum I64Outcome {
  OOk(Int64)
  OErr(CodecError)
}

///|
fn catch_i64(f : () -> Int64 raise CodecError) -> I64Outcome {
  let v : Int64 = f() catch { e => return OErr(e) }
  OOk(v)
}

///|
#derive(Eq, Debug)
enum BytesOutcome {
  BOk(FixedArray[Byte])
  BErr(CodecError)
}

///|
fn catch_bytes(f : () -> FixedArray[Byte] raise CodecError) -> BytesOutcome {
  let v : FixedArray[Byte] = f() catch { e => return BErr(e) }
  BOk(v)
}

///|
#derive(Eq, Debug)
enum RecOutcome {
  ROk(RecordValue)
  RErr(CodecError)
}

///|
fn catch_rec(f : () -> RecordValue raise CodecError) -> RecOutcome {
  let v : RecordValue = f() catch { e => return RErr(e) }
  ROk(v)
}

///|
fn fa_of(values : Array[Int32]) -> FixedArray[Byte] {
  let out : FixedArray[Byte] = FixedArray::make(values.length(), b'\x00')
  for i in 0..<values.length() {
    out[i] = values[i].to_byte()
  }
  out
}

///|
fn rec_get(record : RecordValue, name : String) -> FieldValue raise CodecError {
  for pair in record.values {
    if pair.0 == name {
      return pair.1
    }
  }
  raise CodecError::FieldMissing(name)
}

///|
test "① buffer be/le 定宽往返 + f64 位投影" {
  let w = ByteWriter::new(cap=4)
  w.write_u16be(0x0102)
  w.write_u16le(0x0102)
  w.write_u24be(0x0A0B0C)
  w.write_u24le(0x0A0B0C)
  w.write_u32be(0x11223344U)
  w.write_u32le(0x11223344U)
  w.write_u64be(0x0102030405060708L)
  w.write_u64le(0x0102030405060708L)
  w.write_f64be(3.5)
  w.write_f64le(3.5)
  let buf = w.to_bytes()
  assert_eq(w.length(), 50)
  assert_eq(buf.length(), 50)
  let r = ByteReader::new(buf)
  assert_eq(r.read_u16be(), 0x0102)
  assert_eq(r.read_u16le(), 0x0102)
  assert_eq(r.read_u24be(), 0x0A0B0C)
  assert_eq(r.read_u24le(), 0x0A0B0C)
  assert_eq(r.read_u32(endian=Big), 0x11223344L)
  assert_eq(r.read_u32(endian=Little), 0x11223344L)
  assert_eq(r.read_i64(endian=Big), 0x0102030405060708L)
  assert_eq(r.read_i64(endian=Little), 0x0102030405060708L)
  assert_eq(r.read_f64(endian=Big), 3.5)
  assert_eq(r.read_f64(endian=Little), 3.5)
  // 逐字节向量：f64be(1.0) = 3F F0 00 ...（前两字节）
  let w2 = ByteWriter::new()
  w2.write_f64be(1.0)
  let v = w2.to_bytes()
  assert_eq(v[0].to_int() & 0xFF, 0x3F)
  assert_eq(v[1].to_int() & 0xFF, 0xF0)
  assert_eq(v[2].to_int() & 0xFF, 0x00)
}

///|
test "②a 无符号标量 roundtrip 向量 u8/u16/u24/u32/u64/i64" {
  let cases : Array[(FieldType, FieldValue)] = [
    (TU8, VInt(0xFFL)),
    (TU8, VInt(0L)),
    (TU16, VInt(0xFFFFL)),
    (TU24, VInt(0xFFFFFFL)),
    (TU32, VInt(0xFFFFFFFFL)),
    (TU64, VInt(-1L)),
    (TI64, VInt(-9223372036854775807L)),
  ]
  for case in cases {
    let w = ByteWriter::new()
    encode_field(w, case.0, case.1)
    let r = ByteReader::new(w.to_bytes())
    assert_eq(decode_field(r, case.0), case.1)
    assert_eq(r.remaining(), 0)
  }
}

///|
test "②b 有符号标量向量 i8/i16/i32 + u32 值域 Int64 承载" {
  let w = ByteWriter::new()
  encode_field(w, TI8, VInt(-1L))
  encode_field(w, TI16, VInt(-2L))
  encode_field(w, TI32, VInt(-3L))
  let r = ByteReader::new(w.to_bytes())
  assert_eq(decode_field(r, TI8), VInt(-1L))
  assert_eq(decode_field(r, TI16), VInt(-2L))
  assert_eq(decode_field(r, TI32), VInt(-3L))
  // u32 满值域 0xFFFFFFFF 解码为 Int64 4294967295（无符号语义）
  let w2 = ByteWriter::new()
  w2.write_u32be(0xFFFFFFFFU)
  assert_eq(
    decode_field(ByteReader::new(w2.to_bytes()), TU32),
    VInt(4294967295L),
  )
}

///|
test "②c f64/bool 标量 roundtrip" {
  let w = ByteWriter::new()
  encode_field(w, TF64, VFloat(-2.5))
  encode_field(w, TBool, VInt(0L))
  encode_field(w, TBool, VInt(7L))
  let r = ByteReader::new(w.to_bytes())
  assert_eq(decode_field(r, TF64), VFloat(-2.5))
  assert_eq(decode_field(r, TBool), VInt(0L))
  assert_eq(decode_field(r, TBool), VInt(1L))
}

///|
test "③a FixedStr 不足补空格/取回裁空格/超长显式失败" {
  let w = ByteWriter::new()
  encode_field(w, TFixedStr(6), VStr("ab"))
  let buf = w.to_bytes()
  assert_eq(buf.length(), 6)
  assert_eq(buf[0], b'a')
  assert_eq(buf[1], b'b')
  assert_eq(buf[2], b' ')
  assert_eq(decode_field(ByteReader::new(buf), TFixedStr(6)), VStr("ab"))
  let err = catch_bytes(() => {
    let w2 = ByteWriter::new()
    encode_field(w2, TFixedStr(3), VStr("abcd"))
    w2.to_bytes()
  })
  assert_eq(err, BErr(CodecError::DecodeLengthTooLong(0, 4, 3)))
}

///|
test "③b LV roundtrip + 空体（LVFieldBinaryCodec len<=0 → 空投影）" {
  let payload = fa_of([0xDE, 0xAD, 0xBE, 0xEF])
  let w = ByteWriter::new()
  encode_field(w, TLVBytes, VBytes(payload))
  let buf = w.to_bytes()
  assert_eq(buf.length(), 6)
  assert_eq(buf[0], b'\x00')
  assert_eq(buf[1], b'\x04')
  assert_eq(decode_field(ByteReader::new(buf), TLVBytes), VBytes(payload))
  let w2 = ByteWriter::new()
  encode_field(w2, TLVBytes, VBytes(FixedArray::make(0, b'\x00')))
  let empty = w2.to_bytes()
  assert_eq(empty.length(), 2)
  assert_eq(
    decode_field(ByteReader::new(empty), TLVBytes),
    VBytes(FixedArray::make(0, b'\x00')),
  )
}

///|
test "③c 类型不匹配 → UnknownFieldType（ERR_RECORD_UNKNOWN_FIELD_TYPE 投影）" {
  let bad = catch_bytes(() => {
    let w = ByteWriter::new()
    encode_field(w, TU8, VStr("x"))
    w.to_bytes()
  })
  assert_eq(bad, BErr(CodecError::UnknownFieldType("VInt expected")))
}

///|
test "④ framing 参数矩阵：lengthFieldLength 1|2|3|4|8 × endian × offset × adjustment" {
  let payload = fa_of([0x11, 0x22, 0x33])
  let configs : Array[FrameConfig] = [
    FrameConfig::{
      ..FrameConfig::default(),
      length_field_length: 1,
      max_frame_length: 255,
    },
    FrameConfig::{
      ..FrameConfig::default(),
      length_field_length: 2,
      max_frame_length: 65535,
    },
    FrameConfig::{
      ..FrameConfig::default(),
      length_field_length: 3,
      max_frame_length: 16777215,
    },
    FrameConfig::default(),
    FrameConfig::{ ..FrameConfig::default(), length_field_length: 8, },
    FrameConfig::{ ..FrameConfig::default(), length_field_offset: 2, },
    FrameConfig::{ ..FrameConfig::default(), length_adjustment: -4, },
    FrameConfig::{ ..FrameConfig::default(), length_endian: Little, },
    FrameConfig::{
      ..FrameConfig::default(),
      length_field_length: 2,
      length_endian: Little,
    },
  ]
  for cfg in configs {
    let frame = encode_frame(payload, cfg)
    let body = decode_frame(frame, cfg)
    assert_eq(body.length(), 3)
    assert_eq(body[0], b'\x11')
    assert_eq(body[2], b'\x33')
  }
  // adjustment=-4：长度字段值 = 体长 3 - (-4) = 7（帧总长仍 = endOffset + 3）
  let cfg = FrameConfig::{
    ..FrameConfig::default(),
    length_field_length: 2,
    length_adjustment: -4,
  }
  let frame = encode_frame(payload, cfg)
  assert_eq(frame.length(), 5)
  assert_eq(frame[0], b'\x00')
  assert_eq(frame[1], b'\x07')
}

///|
test "⑤a maxFrameLength 越界 → FieldLengthTooLarge" {
  let cfg = FrameConfig::{ ..FrameConfig::default(), max_frame_length: 8, }
  let frame = encode_frame(fa_of([1, 2, 3, 4, 5]), FrameConfig::default())
  assert_eq(
    catch_i64(() => determine_packet_length(frame, cfg)),
    OErr(CodecError::FieldLengthTooLarge(9L, 8)),
  )
}

///|
test "⑤b 帧长 < endOffset → FieldLengthTooSmall" {
  let buf = fa_of([0, 0, 0, 0])
  // raw=0、adjustment=-3 → frameLength = 1 < endOffset 4 报 TOO_SMALL
  let cfg = FrameConfig::{ ..FrameConfig::default(), length_adjustment: -3, }
  assert_eq(
    catch_i64(() => determine_packet_length(buf, cfg)),
    OErr(CodecError::FieldLengthTooSmall(1L, 4)),
  )
}

///|
test "⑤c 负长度字段 → FieldLengthNegative（8 字节有符号 long 面）" {
  let buf : FixedArray[Byte] = FixedArray::make(8, b'\xFF')
  let cfg = FrameConfig::{ ..FrameConfig::default(), length_field_length: 8, }
  assert_eq(
    catch_i64(() => determine_packet_length(buf, cfg)),
    OErr(CodecError::FieldLengthNegative(-1L)),
  )
}

///|
test "⑥a truncated 输入 → NoEnoughData（单帧面，累积=宿主投影）" {
  let cfg = FrameConfig::default()
  let frame = encode_frame(fa_of([9, 9, 9, 9, 9]), cfg)
  let cut : FixedArray[Byte] = FixedArray::make(frame.length() - 1, b'\x00')
  for i in 0..<cut.length() {
    cut[i] = frame[i]
  }
  assert_eq(
    catch_bytes(() => decode_frame(cut, cfg)),
    BErr(CodecError::NoEnoughData(frame.length(), cut.length())),
  )
  // 头都不足：endOffset=4 > readable
  assert_eq(
    catch_i64(() => determine_packet_length(fa_of([0, 0]), cfg)),
    OErr(CodecError::NoEnoughData(4, 2)),
  )
}

///|
test "⑥b lengthFieldLength=5 → UnsupportedPacketLengthFieldLength" {
  let cfg = FrameConfig::{ ..FrameConfig::default(), length_field_length: 5, }
  assert_eq(
    catch_bytes(() => decode_frame(fa_of([0, 0, 0, 0, 0]), cfg)),
    BErr(CodecError::UnsupportedPacketLengthFieldLength(5)),
  )
}

///|
test "⑥c initialBytesToStrip 非零 → AttributeNotImplemented（:70-73 构造即报）" {
  let cfg = FrameConfig::{
    ..FrameConfig::default(),
    initial_bytes_to_strip: 2,
  }
  assert_eq(
    catch_bytes(() => decode_frame(fa_of([0, 0, 0, 0]), cfg)),
    BErr(CodecError::AttributeNotImplemented("initialBytesToStrip", 2)),
  )
}

///|
test "⑦a record 闭面 roundtrip（schema 序 + 全标量族）" {
  let schema : RecordSchema = {
    type_name: "device",
    fields: [
      { name: "id", ftype: TU32, },
      { name: "seq", ftype: TU16, },
      { name: "temp", ftype: TF64, },
      { name: "label", ftype: TFixedStr(8), },
      { name: "flags", ftype: TBool, },
      { name: "blob", ftype: TLVBytes, },
    ],
  }
  let record : RecordValue = {
    type_name: "device",
    values: [
      ("id", VInt(305419896L)),
      ("seq", VInt(7L)),
      ("temp", VFloat(21.5)),
      ("label", VStr("dev1")),
      ("flags", VInt(1L)),
      ("blob", VBytes(fa_of([1, 2]))),
    ],
  }
  let body = encode_record(schema, record)
  let got = decode_record(schema, body)
  assert_eq(got.type_name, "device")
  assert_eq(rec_get(got, "id"), VInt(305419896L))
  assert_eq(rec_get(got, "seq"), VInt(7L))
  assert_eq(rec_get(got, "temp"), VFloat(21.5))
  assert_eq(rec_get(got, "label"), VStr("dev1"))
  assert_eq(rec_get(got, "flags"), VInt(1L))
  assert_eq(rec_get(got, "blob"), VBytes(fa_of([1, 2])))
}

///|
test "⑦b 缺 schema 必填字段 → FieldMissing（ERR_RECORD_FIELD_IS_MANDATORY 投影）" {
  let schema : RecordSchema = {
    type_name: "t",
    fields: [{ name: "a", ftype: TU8, }],
  }
  let record : RecordValue = { type_name: "t", values: [("other", VInt(1L))], }
  let err = catch_bytes(() => encode_record(schema, record))
  assert_eq(err, BErr(CodecError::FieldMissing("a")))
}

///|
test "⑦c record 类型不匹配 → UnknownFieldType（ERR_RECORD_UNKNOWN_OBJ_TYPE 投影）" {
  let schema : RecordSchema = { type_name: "t", fields: [], }
  let record : RecordValue = { type_name: "other", values: [], }
  let err = catch_bytes(() => encode_record(schema, record))
  assert_eq(err, BErr(CodecError::UnknownFieldType("record type mismatch: t")))
}

///|
test "⑦d 空 record roundtrip（零字段 schema）" {
  let schema : RecordSchema = { type_name: "empty", fields: [], }
  let record : RecordValue = { type_name: "empty", values: [], }
  let body = encode_record(schema, record)
  assert_eq(body.length(), 0)
  let got = decode_record(schema, body)
  assert_eq(got.values.length(), 0)
}

///|
test "⑧ packet 闭链 encode_packet/decode_packet 往返 + 错误面组合" {
  let schema : RecordSchema = {
    type_name: "m",
    fields: [
      { name: "code", ftype: TU16, },
      { name: "name", ftype: TFixedStr(4), },
    ],
  }
  let record : RecordValue = {
    type_name: "m",
    values: [("code", VInt(258L)), ("name", VStr("ab"))],
  }
  let cfg = FrameConfig::{
    ..FrameConfig::default(),
    length_field_offset: 0,
    length_field_length: 4,
  }
  let packet = encode_packet(schema, record, cfg)
  // 帧长 = 4 + (2 + 4) = 10（记录头 00 00 00 06）
  assert_eq(packet.length(), 10)
  assert_eq(packet[0], b'\x00')
  assert_eq(packet[3], b'\x06')
  let got = decode_packet(schema, packet, cfg)
  assert_eq(rec_get(got, "code"), VInt(258L))
  assert_eq(rec_get(got, "name"), VStr("ab"))
  // decode 路径组合错误面：maxFrameLength 越界穿透
  let small = FrameConfig::{ ..FrameConfig::default(), max_frame_length: 5, }
  let err = catch_rec(() => decode_packet(schema, packet, small))
  assert_eq(err, RErr(CodecError::FieldLengthTooLarge(10L, 5)))
}
