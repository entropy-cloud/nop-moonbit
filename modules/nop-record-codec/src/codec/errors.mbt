/// INV-C3 错误 face：CodecError = 上游 RecordErrors 逐码投影（闭裁决 (b)）。
/// ERR_RECORD_FIELD_LENGTH_IS_TOO_LARGE(:96)/TOO_SMALL(:99)/NEGATIVE(:101)/
/// ERR_RECORD_UNSUPPORTED_PACKET_LENGTH_FIELD_LENGTH(:92)/
/// ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG(:71)/ERR_RECORD_FIELD_IS_MANDATORY(:86)/
/// ERR_RECORD_UNKNOWN_OBJ_TYPE(:104)/ERR_RECORD_ATTRIBUTE_NOT_IMPLEMENTED(:127)。
/// NoEnoughData = 上游 determinePacketLength UNDETERMINED_LENGTH 的单帧 decode
/// 显式失败投影（累积=PacketCodecHandler 宿主）；BadBytes = FixedStr utf8 解码
/// 失败（本包投影面）。INV-4 有限枚举可判定，禁字符串错误分类。

///|
#derive(Eq, Debug)
pub(all) suberror CodecError {
  /// ERR_RECORD_FIELD_LENGTH_IS_TOO_LARGE（帧长超 maxFrameLength）
  FieldLengthTooLarge(Int64, Int32)
  /// ERR_RECORD_FIELD_LENGTH_IS_TOO_SMALL（帧长 < lengthFieldEndOffset / strip）
  FieldLengthTooSmall(Int64, Int32)
  /// ERR_RECORD_FIELD_LENGTH_IS_NEGATIVE（raw 长度字段为负）
  FieldLengthNegative(Int64)
  /// ERR_RECORD_UNSUPPORTED_PACKET_LENGTH_FIELD_LENGTH（lengthFieldLength∉{1,2,3,4,8}）
  UnsupportedPacketLengthFieldLength(Int32)
  /// ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG（LVFieldBinaryCodec len > max）
  DecodeLengthTooLong(Int32, Int32, Int32)
  /// 单帧 decode 输入不足（上游 UNDETERMINED_LENGTH→宿主累积的显式投影）
  NoEnoughData(Int32, Int32)
  /// ERR_RECORD_FIELD_IS_MANDATORY（record 缺 schema 必填字段）
  FieldMissing(String)
  /// ERR_RECORD_UNKNOWN_OBJ_TYPE / UNKNOWN_FIELD_TYPE（类型面不可判定）
  UnknownFieldType(String)
  /// ERR_RECORD_ATTRIBUTE_NOT_IMPLEMENTED（initialBytesToStrip != 0 构造即报）
  AttributeNotImplemented(String, Int32)
  /// FixedStr 定长字段 utf8 解码失败（本包投影面）
  BadBytes(String)
}
