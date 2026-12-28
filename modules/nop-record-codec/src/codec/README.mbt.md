# @codec

WI24 二进制 record 编解码包（INV 注释钉定于各文件头；上游探针锚见 module README）。

- **INV-C1 缓冲投影**（buffer.mbt）：`ByteWriter` 可增长字节数组 + write-index、
  `ByteReader` read-index 语义；be/le 定宽 1/2/3/4/8 字节 + f64 位投影
  （上游 `IBinaryDataWriter`/`IBinaryDataReader` 家族 + record/netty ByteBuf 触点 =
  宿主，闭裁决 (c)）。
- **INV-C2 framing**（frame.mbt）：`FrameConfig`（max_frame_length/length_field_offset/
  length_field_length/length_adjustment/initial_bytes_to_strip/length_endian）+
  `determine_packet_length`（ModelBasedPacketCodec.java:96-161 判定链逐步镜像：
  不足 endOffset → NoEnoughData、raw<0 → FieldLengthNegative、< endOffset →
  FieldLengthTooSmall、> max → FieldLengthTooLarge）+ `encode_frame`/`decode_frame`
  （encode = 零填充 + 体 + 回填 `endIndex - endOffset - adjustment`，字段宽度内
  低位截断同 Netty writeShort/writeByte；decode = 单帧面，累积=宿主）。
- **INV-C3 错误 face**（errors.mbt）：`CodecError` 十变体 suberror——RecordErrors
  逐码投影（TOO_LARGE/TOO_SMALL/NEGATIVE/UNSUPPORTED_PACKET_LENGTH_FIELD_LENGTH/
  DECODE_LENGTH_IS_TOO_LONG/FIELD_IS_MANDATORY/UNKNOWN_OBJ_TYPE/ATTRIBUTE_NOT_
  IMPLEMENTED）+ 投影面 NoEnoughData（上游 UNDETERMINED_LENGTH→宿主累积）/BadBytes
  （utf8 解码失败）。INV-4 可判定：有限枚举，禁字符串分类。
- **INV-C4 标量字段编码**（scalar.mbt）：闭子集 TU8/TI8/TU16/TI16/TU24/TU32/TI32/
  TU64/TI64/TF64/TBool/TFixedStr(n)/TLVBytes——上游 codec/impl LVFieldBinaryCodec
  （len<=0→空；len>max → DecodeLengthTooLong）+ AbstractFixedLengthAsciiCodec
  （不足补空格、超长显式失败投影）。FLOAT(f32)=超子集降级（module README）。
- **INV-C5 record 闭面**（record.mbt）：`RecordSchema`/`FieldSchema`/`RecordValue`/
  `FieldValue` + encode_record/decode_record（字段序 = schema 序；缺字段 →
  FieldMissing；类型不匹配 → UnknownFieldType）。
- **INV-C6 零 import**：moon.mod 声明 nop-core + nop-record（owner 行），包级
  零 import——WI11「声明未消费」口径（闭裁决 (e)：record face 为局部闭面投影、
  type decider 为注入闭包）。
