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

## Contract fixture roster (WI16)

命名组文件 = `codec_contract_fixtures_wbtest.mbt`（上游行锚 pin
`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，`nop-format/nop-record/src/main/java/io/nop/record/…`；
`[V]` = 本仓断言实锚向量 / `[S]` = 上游源码行锚 / `[U]` = 不可达或宿主声明形）。
WI8/WI10 按组名引用：

| 组 | 面 | 等级 |
| --- | --- | --- |
| codec-frame | framing 参数矩阵 lengthFieldLength 1\|2\|3\|4\|8 × endian × offset × adjustment 往返 + 逐字节向量（u32be `00 00 00 03`、u16le `03 00`、u24）+ 判定链逐分支（negative/too-small/too-large/unsupported/strip 拒绝）+ encode 宽度内低位截断（体 300、1 字节长度字段 → `0x2C`） | [V] |
| codec-buffer | 定宽 be/le 家族逐字节向量（u8/u16/u24/u32/u64 + f64be(1.5)=`3F F8`、f64le(-2.5) 尾 `C0`）+ read 越界 NoEnoughData | [V]（ByteBuf 触点 = 宿主 [S]） |
| codec-scalar | TU8–TI64/TF64/TBool 闭域逐类型字节向量 + 往返 + 值域越界 typed 拒绝（TU8 300 / TU16 65536 → DecodeLengthTooLong） | [V]（StdDataType 二进制子集 [S]） |
| codec-field | FixedStr(5) 补空格 `61 62 20 20 20`/裁尾空格/超长失败 + LV 空体 `00 00`（len<=0 → 空投影）/roundtrip/超 u16 拒绝 | [V]（AbstractFixedLengthAsciiCodec L47-61、LVFieldBinaryCodec L28-48 [S]） |
| codec-record | schema 序往返（值乱序仍按 schema 序）+ FieldMissing/UnknownFieldType 拒绝 + 零字段 schema 形 | [V]（Serializer writeField0 L31-49、Deserializer readField0 L119-145 [S]） |
| codec-convert | 帧 → RecordValue → JSON 文本投影往返 + 损失规则 L1–L5 显式钉定（FixedStr pad 不入投影 / LV len=0 空投影 / TU64 Int64 承载位形保留 / TF64 文本稳定环 / TBool 归一）+ 零字段 schema `{}` 形 + truncated 帧 typed 拒绝声明；嵌套 record = 元模型面 [U] 不冒充 | [V]（nop-record StdDataType 矩阵面 [S]） |

宿主边界声明（各组头注 + module README 降级表，absence = fail-loud）：
Netty 传输/粘包累积/ByteBuf、RecordObjectMeta 元模型驱动、IEvalFunction type
decider、lengthFieldCodec 自定义、BitmapTag/CountArray/Dyn*/EOL/Static/Bean
codec 全家、字段 hooks；FLOAT(f32)→DOUBLE 承载损失点向量显式标注（D-34，
不新增位级投影）。
