/// INV-C5 record 闭面：上游 record→bytes 编码 =
/// ModelBasedBinaryRecordSerializer（字段序/类型由 RecordObjectMeta 驱动），
/// bytes→record 解码 = ModelBasedBinaryRecordDeserializer +
/// ModelBasedPacketCodec.decodeFromBuf(:167)；decode/encodeTypeDecider =
/// IEvalFunction 注入（闭裁决 (e)）。本包以闭面 schema/value structs 承载
/// （WI11 声明未消费口径——moon.mod 声明 nop-core + nop-record、包级零 import）。

///|
/// 字段 schema 闭面（RecordFieldMeta name/type 投影子集）。
#derive(Eq, Debug)
pub(all) struct FieldSchema {
  name : String
  ftype : FieldType
}

///|
/// record 类型 schema（RecordObjectMeta 字段序承载——encode/decode 按 fields 序）。
#derive(Eq, Debug)
pub(all) struct RecordSchema {
  type_name : String
  fields : Array[FieldSchema]
}

///|
/// record 值（字段名→值，编码按 schema 序取值；多余字段忽略 = 上游仅写
/// model 声明字段语义）。
#derive(Eq, Debug)
pub(all) struct RecordValue {
  type_name : String
  values : Array[(String, FieldValue)]
}

///|
fn lookup(record : RecordValue, name : String) -> FieldValue raise CodecError {
  for pair in record.values {
    if pair.0 == name {
      return pair.1
    }
  }
  raise CodecError::FieldMissing(name)
}

///|
/// encode_record（ModelBasedBinaryRecordSerializer writeObject 闭面投影）：
/// schema 字段序逐字段编码；缺字段 → FieldMissing；类型不匹配 → UnknownFieldType。
pub fn encode_record(
  schema : RecordSchema,
  record : RecordValue,
) -> FixedArray[Byte] raise CodecError {
  if schema.type_name != record.type_name {
    raise CodecError::UnknownFieldType(
      "record type mismatch: " + schema.type_name,
    )
  }
  let w = ByteWriter::new(cap=64)
  for f in schema.fields {
    encode_field(w, f.ftype, lookup(record, f.name))
  }
  w.to_bytes()
}

///|
/// decode_record（ModelBasedBinaryRecordDeserializer readObject 闭面投影）：
/// schema 字段序逐字段解码；数据不足 → NoEnoughData。
pub fn decode_record(
  schema : RecordSchema,
  bytes : FixedArray[Byte],
) -> RecordValue raise CodecError {
  let r = ByteReader::new(bytes)
  let values : Array[(String, FieldValue)] = []
  for f in schema.fields {
    values.push((f.name, decode_field(r, f.ftype)))
  }
  { type_name: schema.type_name, values, }
}

///|
/// 组合面：encode_record + encode_frame（packet codec 闭链——上游
/// ModelBasedPacketCodec.encodeToBuf 语义）。
pub fn encode_packet(
  schema : RecordSchema,
  record : RecordValue,
  cfg : FrameConfig,
) -> FixedArray[Byte] raise CodecError {
  encode_frame(encode_record(schema, record), cfg)
}

///|
/// 组合面：decode_frame + decode_record（decodeFromBuf :167 闭链）。
pub fn decode_packet(
  schema : RecordSchema,
  bytes : FixedArray[Byte],
  cfg : FrameConfig,
) -> RecordValue raise CodecError {
  decode_record(schema, decode_frame(bytes, cfg))
}
