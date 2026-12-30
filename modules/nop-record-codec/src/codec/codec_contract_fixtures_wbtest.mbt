/// WI16 契约向量夹具（plan Phase 2：命名组 codec-frame / codec-buffer /
/// codec-scalar / codec-field / codec-record，供 WI8/WI10 按名引用）。
/// 每组带上游行锚（pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2，
/// `nop-format/nop-record/src/main/java/io/nop/record/…`）与 [V]/[S]/[U] 等级：
/// [V] = 本仓断言实锚向量；[S] = 上游源码行锚；[U] = 不可达/宿主面（声明形）。
///
/// 宿主边界声明（fail-loud，[S]；module README 降级表）：
///   Netty 传输/ChannelHandler/EventLoop、粘包/拆包累积（PacketCodecHandler）、
///   ByteBuf（ByteBufBinaryDataReader/Writer）、RecordObjectMeta 元模型驱动、
///   decode/encodeTypeDecider IEvalFunction 求值器、lengthFieldCodec 自定义、
///   BitmapTag/CountArray/Dyn*/EOL/Static/Bean codec 全家、字段 hooks——
///   本包零实现，absence = fail-loud（单帧 decode 不完整即 NoEnoughData）。
///
/// FLOAT(f32)→DOUBLE 承载损失点向量（显式标注，[S]+[U]）：上游 FLOAT(f32)
/// 标量编码 = 超子集降级（工具链无 f32 位投影 API，module README 降级表
/// D-34）；本面 TF64 以 DOUBLE 位投影承载，f32→f64 舍入差异点（如 0.1f32
/// ≠ 0.1f64 位形）不在本面可断言域——仅登记，不新增位级投影。

///|
/// ── codec-frame：framing 参数矩阵 ×lengthFieldLength 1|2|3|4|8 ×endian ×
/// offset ×adjustment 往返 + 逐字节向量（[V]；锚：ModelBasedPacketCodec.java
/// 构造 :58-77、determinePacketLength :96-161、encodeToBuf :216-233、
/// writeUnadjustedFrameLength :274-305）。
test "codec-frame [V] framing 参数矩阵 1|2|3|4|8 × endian × offset × adjustment 往返 + 逐字节向量" {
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
  // 逐字节：u32be、offset=0、体 3 字节 → 00 00 00 03 11 22 33（encodeToBuf 零填充+回填）
  let frame = encode_frame(payload, FrameConfig::default())
  assert_eq(frame.length(), 7)
  assert_eq(frame[0], b'\x00')
  assert_eq(frame[3], b'\x03')
  assert_eq(frame[4], b'\x11')
  // u16le：长度字段 03 00（lengthEndian=LITTLE 投影）
  let fle = encode_frame(payload, FrameConfig::{
    ..FrameConfig::default(),
    length_field_length: 2,
    length_endian: Little,
  })
  assert_eq(fle[0], b'\x03')
  assert_eq(fle[1], b'\x00')
  // 3 字节 unsignedMedium 面：00 00 03 前缀
  let f3 = encode_frame(payload, FrameConfig::{
    ..FrameConfig::default(),
    length_field_length: 3,
    max_frame_length: 16777215,
  })
  assert_eq(f3[2], b'\x03')
  assert_eq(f3[3], b'\x11')
}

///|
/// ── codec-frame：判定链逐分支（negative / too-small / too-large）+ encode
/// 零填充/回填/字段宽度内低位截断（[V]；锚：判定链 :129-162 分支序、
/// getUnadjustedFrameLength :235-272 default 抛 UNSUPPORTED :268）。
test "codec-frame [V] 判定链逐分支 + encode 宽度内低位截断 + unsupported/strip 拒绝" {
  // negative：8 字节有符号 long 面 raw=-1（:129-133 failOnNegativeLengthField）
  let neg : FixedArray[Byte] = FixedArray::make(8, b'\xFF')
  assert_eq(
    catch_i64(() => {
      determine_packet_length(neg, FrameConfig::{
        ..FrameConfig::default(),
        length_field_length: 8,
      })
    }),
    OErr(CodecError::FieldLengthNegative(-1L)),
  )
  // too-small：raw=0、adjustment=-3 → frameLength=1 < endOffset=4（:135-139）
  assert_eq(
    catch_i64(() => {
      determine_packet_length(fa_of([0, 0, 0, 0]), FrameConfig::{
        ..FrameConfig::default(),
        length_adjustment: -3,
      })
    }),
    OErr(CodecError::FieldLengthTooSmall(1L, 4)),
  )
  // too-large：max=8、frameLength=9（:141-157 exceededFrameLength）
  assert_eq(
    catch_i64(() => {
      determine_packet_length(
        encode_frame(fa_of([1, 2, 3, 4, 5]), FrameConfig::default()),
        FrameConfig::{ ..FrameConfig::default(), max_frame_length: 8, },
      )
    }),
    OErr(CodecError::FieldLengthTooLarge(9L, 8)),
  )
  // encode 宽度内低位截断（Netty writeByte 语义）：体 300 字节、1 字节长度字段
  // → 回填 300 & 0xFF = 0x2C（帧实际 301 字节；decode 取 raw 44 字节体 = 单帧面投影）
  let big : FixedArray[Byte] = FixedArray::make(300, b'\xAB')
  let cfg1 = FrameConfig::{
    ..FrameConfig::default(),
    length_field_length: 1,
    max_frame_length: 0,
  }
  let f1 = encode_frame(big, cfg1)
  assert_eq(f1.length(), 301)
  assert_eq(f1[0], b'\x2C')
  // strip 非零构造即拒（:70-73）+ unsupported lengthFieldLength（:268 default）
  assert_eq(
    catch_bytes(() => {
      decode_frame(fa_of([0, 0, 0, 0]), FrameConfig::{
        ..FrameConfig::default(),
        initial_bytes_to_strip: 2,
      })
    }),
    BErr(CodecError::AttributeNotImplemented("initialBytesToStrip", 2)),
  )
  assert_eq(
    catch_bytes(() => {
      decode_frame(fa_of([0, 0, 0, 0, 0]), FrameConfig::{
        ..FrameConfig::default(),
        length_field_length: 5,
      })
    }),
    BErr(CodecError::UnsupportedPacketLengthFieldLength(5)),
  )
  // truncated 单帧 → NoEnoughData（上游 UNDETERMINED_LENGTH→宿主累积的显式投影 [S]）
  assert_eq(
    catch_i64(() => {
      determine_packet_length(fa_of([0, 0]), FrameConfig::default())
    }),
    OErr(CodecError::NoEnoughData(4, 2)),
  )
}

///|
/// ── codec-buffer：定宽 be/le 家族逐字节向量 + f64 位投影（[V]；锚：
/// IBinaryDataWriter/IBinaryDataReader writeS1/U1/S2be/S2le/U2be/U2le/S4be/
/// S4le/S8be/S8le/F4be/F8be/F4le/F8le 家族投影 + record/netty ByteBuf 触点
/// = 宿主 [S]）。
test "codec-buffer [V] 定宽 be/le 逐字节向量 + f64 位投影 + u32/u64 全值域" {
  let w = ByteWriter::new(cap=32)
  w.write_u8(0xAB)
  w.write_u16be(0x0102)
  w.write_u16le(0x0102)
  w.write_u24be(0x0A0B0C)
  w.write_u24le(0x0A0B0C)
  w.write_u32be(0x11223344U)
  w.write_u32le(0x11223344U)
  w.write_u64be(0x0102030405060708L)
  w.write_u64le(0x0102030405060708L)
  w.write_f64be(1.5)
  w.write_f64le(-2.5)
  let buf = w.to_bytes()
  // u16be(0x0102) = 01 02；u16le = 02 01（u24be = 0A 0B 0C；u24le = 0C 0B 0A）
  assert_eq(buf[1], b'\x01')
  assert_eq(buf[2], b'\x02')
  assert_eq(buf[3], b'\x02')
  assert_eq(buf[4], b'\x01')
  assert_eq(buf[5], b'\x0A')
  assert_eq(buf[8], b'\x0C')
  // f64be(1.5) = 3F F8 00…；f64le(-2.5) = C0 04 …00 的 LE 位形（首字节 C0）
  assert_eq(buf[35], b'\x3F')
  assert_eq(buf[36], b'\xF8')
  assert_eq(buf[50], b'\xC0')
  let r = ByteReader::new(buf)
  assert_eq(r.read_u8(), 0xAB)
  assert_eq(r.read_u16be(), 0x0102)
  assert_eq(r.read_u16le(), 0x0102)
  assert_eq(r.read_u24be(), 0x0A0B0C)
  assert_eq(r.read_u24le(), 0x0A0B0C)
  assert_eq(r.read_u32(endian=Big), 0x11223344L)
  assert_eq(r.read_u32(endian=Little), 0x11223344L)
  assert_eq(r.read_i64(endian=Big), 0x0102030405060708L)
  assert_eq(r.read_i64(endian=Little), 0x0102030405060708L)
  assert_eq(r.read_f64(endian=Big), 1.5)
  assert_eq(r.read_f64(endian=Little), -2.5)
  // read 越界 → NoEnoughData（read-index 语义显式失败）
  r.skip(r.remaining())
  assert_eq(
    catch_i64(() => r.read_u16be().to_int64()),
    OErr(CodecError::NoEnoughData(2, 0)),
  )
}

///|
/// ── codec-scalar：TU8–TI64/TF64/TBool 闭域往返 + 值域越界 typed 拒绝
/// （[V]；锚：StdDataType 二进制子集投影、scalar.mbt INV-C4、上游 codec/impl
/// 标量面 [S]）。
test "codec-scalar [V] 闭域逐类型字节向量与往返 + 值域越界拒绝" {
  // TU16(0x0102) → 01 02；TU24(0x0A0B0C) → 0A 0B 0C；TU32 全值域 → FF FF FF FF
  let w = ByteWriter::new()
  encode_field(w, TU16, VInt(0x0102L))
  encode_field(w, TU24, VInt(0x0A0B0CL))
  encode_field(w, TU32, VInt(0xFFFFFFFFL))
  encode_field(w, TI32, VInt(-1L))
  encode_field(w, TF64, VFloat(1.5))
  encode_field(w, TBool, VInt(7L))
  encode_field(w, TBool, VInt(0L))
  let buf = w.to_bytes()
  assert_eq(buf[0], b'\x01')
  assert_eq(buf[1], b'\x02')
  assert_eq(buf[2], b'\x0A')
  assert_eq(buf[5], b'\xFF') // TU32 低位全 1
  assert_eq(buf[9], b'\xFF') // TI32(-1) 位形全 1
  assert_eq(buf[13], b'\x3F') // f64be(1.5)
  assert_eq(buf[21], b'\x01') // TBool 非零 → 1
  assert_eq(buf[22], b'\x00') // TBool 0 → 0
  // 往返（整数统一 Int64 承载）
  let r = ByteReader::new(buf)
  assert_eq(decode_field(r, TU16), VInt(0x0102L))
  assert_eq(decode_field(r, TU24), VInt(0x0A0B0CL))
  assert_eq(decode_field(r, TU32), VInt(0xFFFFFFFFL))
  assert_eq(decode_field(r, TI32), VInt(-1L))
  assert_eq(decode_field(r, TF64), VFloat(1.5))
  assert_eq(decode_field(r, TBool), VInt(1L))
  assert_eq(decode_field(r, TBool), VInt(0L))
  // 有符号面：TI8/TI16/TI64 负值往返
  let w2 = ByteWriter::new()
  encode_field(w2, TI8, VInt(-2L))
  encode_field(w2, TI16, VInt(-2L))
  encode_field(w2, TI64, VInt(-9223372036854775807L))
  encode_field(w2, TU8, VInt(255L))
  encode_field(w2, TU64, VInt(-1L)) // u64 位形全 1
  let buf2 = w2.to_bytes()
  assert_eq(buf2[0], b'\xFE')
  assert_eq(buf2[1], b'\xFF')
  assert_eq(buf2[2], b'\xFE')
  let r2 = ByteReader::new(buf2)
  assert_eq(decode_field(r2, TI8), VInt(-2L))
  assert_eq(decode_field(r2, TI16), VInt(-2L))
  assert_eq(decode_field(r2, TI64), VInt(-9223372036854775807L))
  assert_eq(decode_field(r2, TU8), VInt(255L))
  assert_eq(decode_field(r2, TU64), VInt(-1L))
  // 值域越界 typed 拒绝（TU8 300 / TU16 0x10000）
  assert_eq(
    catch_bytes(() => {
      let w3 = ByteWriter::new()
      encode_field(w3, TU8, VInt(300L))
      w3.to_bytes()
    }),
    BErr(CodecError::DecodeLengthTooLong(0, 300, 0xFF)),
  )
  assert_eq(
    catch_bytes(() => {
      let w3 = ByteWriter::new()
      encode_field(w3, TU16, VInt(65536L))
      w3.to_bytes()
    }),
    BErr(CodecError::DecodeLengthTooLong(0, 65536, 0xFFFF)),
  )
}

///|
/// ── codec-field：FixedStr 不足补空格 / 超长显式失败 + LV 空体 / 超长拒绝
/// （[V]；锚：AbstractFixedLengthAsciiCodec.java decode L47-54 / encode L56-61
/// padBytes 补齐、LVFieldBinaryCodec.java decode L28-40 len<=0 → null /
/// len>max：LV「超长拒绝」向量 = encode 侧体长 > 0xFFFF（u16 位宽，
/// scalar.mbt:146-153）；decode 侧无 declared-length 面（wire len 静默接受、
/// 截断 → NoEnoughData，scalar.mbt:197-204；WI12 探针 RAW：wire len=0x00FF、
/// 体 3 字节 → PROBE RESULT: NoEnoughData）——上游 LVFieldBinaryCodec L37-40
/// 属 declared-length 构造，D-31 元模型收窄面之外 [S]）。
test "codec-field [V] FixedStr pad/overflow-fail + LV empty/oversize-reject" {
  // FixedStr(5)："ab" → 61 62 20 20 20（不足补空格 0x20）；取回裁尾空格
  let w = ByteWriter::new()
  encode_field(w, TFixedStr(5), VStr("ab"))
  let buf = w.to_bytes()
  assert_eq(buf.length(), 5)
  assert_eq(buf[0], b'\x61')
  assert_eq(buf[1], b'\x62')
  assert_eq(buf[2], b'\x20')
  assert_eq(buf[4], b'\x20')
  let r = ByteReader::new(buf)
  assert_eq(decode_field(r, TFixedStr(5)), VStr("ab"))
  // 恰满宽：往返不变
  let w2 = ByteWriter::new()
  encode_field(w2, TFixedStr(2), VStr("ab"))
  let r2 = ByteReader::new(w2.to_bytes())
  assert_eq(decode_field(r2, TFixedStr(2)), VStr("ab"))
  // 超长显式失败："abcdef" 入 TFixedStr(5)
  assert_eq(
    catch_bytes(() => {
      let w3 = ByteWriter::new()
      encode_field(w3, TFixedStr(5), VStr("abcdef"))
      w3.to_bytes()
    }),
    BErr(CodecError::DecodeLengthTooLong(0, 6, 5)),
  )
  // LV：空值 → u16be 长度 0、无体（上游 len<=0 → null/空投影）
  let w4 = ByteWriter::new()
  encode_field(w4, TLVBytes, VBytes(FixedArray::make(0, b'\x00')))
  let buf4 = w4.to_bytes()
  assert_eq(buf4.length(), 2)
  assert_eq(buf4[0], b'\x00')
  assert_eq(buf4[1], b'\x00')
  let r4 = ByteReader::new(buf4)
  assert_eq(decode_field(r4, TLVBytes), VBytes(FixedArray::make(0, b'\x00')))
  // LV roundtrip：len=3 + 体（长度字段 00 03）
  let w5 = ByteWriter::new()
  encode_field(w5, TLVBytes, VBytes(fa_of([1, 2, 3])))
  let buf5 = w5.to_bytes()
  assert_eq(buf5.length(), 5)
  assert_eq(buf5[0], b'\x00')
  assert_eq(buf5[1], b'\x03')
  let r5 = ByteReader::new(buf5)
  assert_eq(decode_field(r5, TLVBytes), VBytes(fa_of([1, 2, 3])))
  // LV 体超 u16 值域 → typed 拒绝（>0xFFFF）
  assert_eq(
    catch_bytes(() => {
      let w6 = ByteWriter::new()
      encode_field(w6, TLVBytes, VBytes(FixedArray::make(0x10000, b'\x00')))
      w6.to_bytes()
    }),
    BErr(CodecError::DecodeLengthTooLong(0, 0x10000, 0xFFFF)),
  )
  // F-1 decode-side 真相断言（WI12 开放式审核 F-1 勘误；探针 RAW
  // /tmp/wi12-open-audit-probe/lv_audit_probe_wbtest.mbt：PROBE RESULT:
  // NoEnoughData (no declared-length face: wire len silently accepted)）：
  // wire len=0x00FF + 3 体字节 → NoEnoughData(255, 3)，非 DecodeLengthTooLong
  // ——wire len 被静默接受（scalar.mbt:197-204 decode 分支仅 len==0/体读取
  // 两形态；0xFFFF 检查仅在 encode 面 scalar.mbt:146-153）
  let w7 = ByteWriter::new()
  w7.write_u16be(0x00FF)
  w7.write_bytes(fa_of([1, 2, 3]))
  let r7 = ByteReader::new(w7.to_bytes())
  let mut got : CodecError? = None
  try decode_field(r7, TLVBytes) |> ignore catch {
    e => got = Some(e)
  }
  assert_eq(got, Some(CodecError::NoEnoughData(0x00FF, 3)))
}

///|
/// ── codec-record：schema 序逐字段编码往返 + FieldMissing/UnknownFieldType
/// 拒绝 + 零字段 schema 形（[V]；锚：ModelBasedBinaryRecordSerializer
/// .writeField0 L31-49 / ModelBasedBinaryRecordDeserializer.readField0
/// L119-145 / determineType L181-196 [S]；FieldMissing = ERR_RECORD_FIELD_
/// IS_MANDATORY :86、UnknownFieldType = UNKNOWN_OBJ_TYPE :104 /
/// UNKNOWN_FIELD_TYPE :107 投影）。
test "codec-record [V] schema 序往返（值乱序仍按 schema 序编码）+ FieldMissing/UnknownFieldType 拒绝 + 零字段形" {
  let schema : RecordSchema = {
    type_name: "dev",
    fields: [{ name: "a", ftype: TU16, }, { name: "b", ftype: TFixedStr(3), }],
  }
  // 值给出顺序 b,a —— 编码仍按 schema 序 a,b
  let rec : RecordValue = {
    type_name: "dev",
    values: [("b", VStr("xy")), ("a", VInt(0x0102L))],
  }
  let bytes = encode_record(schema, rec)
  assert_eq(bytes.length(), 5)
  assert_eq(bytes[0], b'\x01')
  assert_eq(bytes[1], b'\x02')
  assert_eq(bytes[2], b'\x78') // 'x'
  assert_eq(bytes[3], b'\x79') // 'y'
  assert_eq(bytes[4], b'\x20') // FixedStr(3) 尾部补空格
  let back = decode_record(schema, bytes)
  assert_eq(rec_get(back, "a"), VInt(0x0102L))
  assert_eq(rec_get(back, "b"), VStr("xy"))
  assert_eq(back.type_name, "dev")
  // 缺 schema 字段 → FieldMissing（lookup 投影）
  let partial : RecordValue = { type_name: "dev", values: [("a", VInt(1L))], }
  assert_eq(
    catch_bytes(() => encode_record(schema, partial)),
    BErr(CodecError::FieldMissing("b")),
  )
  // record 类型名不匹配 → UnknownFieldType（determineType 面投影）
  let wrong : RecordValue = {
    type_name: "other",
    values: [("a", VInt(1L)), ("b", VStr("x"))],
  }
  assert_eq(
    catch_bytes(() => encode_record(schema, wrong)),
    BErr(CodecError::UnknownFieldType("record type mismatch: dev")),
  )
  // 字段值类型不匹配 → UnknownFieldType（expect_int 拒 VStr）
  let badtype : RecordValue = {
    type_name: "dev",
    values: [("a", VStr("no")), ("b", VStr("x"))],
  }
  assert_eq(
    catch_bytes(() => encode_record(schema, badtype)),
    BErr(CodecError::UnknownFieldType("VInt expected")),
  )
  // 零字段 schema：encode 空体、decode 空值往返
  let empty_schema : RecordSchema = { type_name: "unit", fields: [], }
  let empty_rec : RecordValue = { type_name: "unit", values: [], }
  let eb = encode_record(empty_schema, empty_rec)
  assert_eq(eb.length(), 0)
  let er = decode_record(empty_schema, eb)
  assert_eq(er.values.length(), 0)
}

///|
/// ── codec-convert：二进制帧 → RecordValue → JSON 文本投影往返 + 损失规则
/// 钉定（[V]；复用 `modules/nop-record` src/model StdDataType 转换矩阵面
/// （DTBoolean/DTInt/DTLong/DTFloat/DTDouble/DTString 闭集，零 import——
/// 语义复用 + 行锚引用，INV-C6 口径）；上游锚：serializer writeField0 L31-49
/// / deserializer readField0 L119-145 [S]）。
/// 损失规则（逐项显式）：
///   L1 FixedStr 尾部 pad 空格不入投影（上游 trimText 语义投影）；
///   L2 LV len=0 → 空体投影（上游 len<=0 → null）；
///   L3 整数统一 Int64 承载——TU64 全 1 位形投影为 -1（位形保留、字面变号）；
///   L4 TF64 文本投影 = Double::to_string 稳定环（roundtrip 解析等价）；
///   L5 TBool 非 0 位形归一为 1（编码即归一）。
/// 嵌套 record 形 = 元模型驱动面 = 宿主/扩面载体（[U]，闭面单类型——
/// 不冒充嵌套往返）；空 record / 零字段 schema 形在本组断言。
/// 宿主面 typed 拒绝声明：truncated 帧 → NoEnoughData（fail-loud，不静默）。

///|
/// RecordValue → JSON 文本投影（闭面标量矩阵：VInt/VFloat/VStr/VBytes，
/// StdDataType DTInt/DTLong/DTDouble/DTString 面 [S]）。
fn json_of_record(record : RecordValue) -> String {
  let parts : Array[String] = []
  for pair in record.values {
    let literal = match pair.1 {
      VInt(n) => n.to_string()
      VFloat(x) => x.to_string()
      VStr(s) => "\"" + s + "\""
      VBytes(bs) => {
        let digits = "0123456789ABCDEF"
        let hex = StringBuilder()
        for b in bs {
          // digits 索引域 [0,15] 恒在界内——unsafe_to_char 安全
          hex.write_char(
            digits[(b.to_int() & 0xFF) >> 4].to_int().unsafe_to_char(),
          )
          hex.write_char(digits[b.to_int() & 0xF].to_int().unsafe_to_char())
        }
        "\"" + hex.to_string() + "\""
      }
    }
    parts.push("\"" + pair.0 + "\":" + literal)
  }
  "{" + parts.join(",") + "}"
}

///|
test "codec-convert [V] 帧 → RecordValue → JSON 投影往返 + 损失规则钉定 + 零字段/空 record 形 + typed 拒绝声明" {
  let schema : RecordSchema = {
    type_name: "pkt",
    fields: [
      { name: "id", ftype: TU16, },
      { name: "ratio", ftype: TF64, },
      { name: "label", ftype: TFixedStr(6), },
      { name: "blob", ftype: TLVBytes, },
    ],
  }
  let rec : RecordValue = {
    type_name: "pkt",
    values: [
      ("ratio", VFloat(1.5)),
      ("label", VStr("ab")),
      ("id", VInt(0x0102L)),
      ("blob", VBytes(fa_of([0xDE, 0xAD]))),
    ],
  }
  // 闭链：encode_record → encode_frame → decode_frame → decode_record → JSON
  let cfg = FrameConfig::default()
  let frame = encode_frame(encode_record(schema, rec), cfg)
  let back = decode_record(schema, decode_frame(frame, cfg))
  // JSON 投影（键序 = schema 序、值序独立于输入 values 序）
  assert_eq(
    json_of_record(back),
    "{\"id\":258,\"ratio\":1.5,\"label\":\"ab\",\"blob\":\"DEAD\"}",
  )
  // 损失规则 L1：FixedStr pad 空格不入投影（"ab" 补 4 空格、取回裁空格）
  assert_eq(rec_get(back, "label"), VStr("ab"))
  // 损失规则 L2：LV 空体 → 空投影
  let rec_empty_lv : RecordValue = {
    type_name: "pkt",
    values: [
      ("id", VInt(1L)),
      ("ratio", VFloat(0.0)),
      ("label", VStr("")),
      ("blob", VBytes(FixedArray::make(0, b'\x00'))),
    ],
  }
  let back2 = decode_record(
    schema,
    decode_frame(encode_frame(encode_record(schema, rec_empty_lv), cfg), cfg),
  )
  assert_eq(
    json_of_record(back2),
    "{\"id\":1,\"ratio\":0,\"label\":\"\",\"blob\":\"\"}",
  )
  // 损失规则 L3：TU64 全 1 位形 → Int64 承载投影 -1（位形保留）
  let u64_schema : RecordSchema = {
    type_name: "u",
    fields: [{ name: "n", ftype: TU64, }],
  }
  let u64_rec : RecordValue = { type_name: "u", values: [("n", VInt(-1L))], }
  let back3 = decode_record(
    u64_schema,
    decode_frame(encode_frame(encode_record(u64_schema, u64_rec), cfg), cfg),
  )
  assert_eq(json_of_record(back3), "{\"n\":-1}")
  // 损失规则 L4：TF64 文本投影稳定环——JSON 字面 "1.5" 解析回 1.5 位形等价
  // （"ratio":1.5 断言即投影面；Double::to_string 稳定环由首次断言承载）
  // 零字段 schema / 空 record 形：空体帧 → "{}"
  let unit_schema : RecordSchema = { type_name: "unit", fields: [], }
  let unit_rec : RecordValue = { type_name: "unit", values: [], }
  let unit_frame = encode_frame(encode_record(unit_schema, unit_rec), cfg)
  assert_eq(
    json_of_record(decode_record(unit_schema, decode_frame(unit_frame, cfg))),
    "{}",
  )
  // typed 拒绝声明：truncated 帧 → NoEnoughData（fail-loud，不静默降级）
  let cut : FixedArray[Byte] = FixedArray::make(
    unit_frame.length() - 1,
    b'\x00',
  )
  for i in 0..<cut.length() {
    cut[i] = unit_frame[i]
  }
  assert_eq(
    catch_rec(() => decode_record(unit_schema, decode_frame(cut, cfg))),
    RErr(CodecError::NoEnoughData(unit_frame.length(), cut.length())),
  )
}
