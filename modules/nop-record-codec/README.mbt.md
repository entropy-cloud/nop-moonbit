# nop-record-codec

`entropy-cloud/nop-record-codec` 是 nop 平台 MoonBit 移植的二进制 record 编解码
module（roadmap 名 `nop-record-netty`，ISS-0022 命名裁决改名——见关键发现①），
上游范围 = `nop-format/nop-record-netty`（9 main java）+ `nop-format/nop-record`
的 `codec/` + `serialization/` 二进制面（WI23 deferred，闭裁决归属本 WI）。

## 关键发现（闭裁决核心）

1. **上游 `nop-record-netty` 全为 Netty 传输面，无字节编解码面**：9 main java
   逐一核实——`handlers/PacketStateMachineHandler.java:12`（ChannelDuplexHandler）、
   `handlers/PacketProcess.java`、`server/ModelBasedTcpServer.java:50-70`、
   `server/ModelBasedTcpClient.java`、`server/ModelBasedTcpServerConfig.java`、
   `server/ModelBasedTcpClientConfig.java`、`proxy/TransferServerProxy.java:84-86`、
   `NettyExtConstants.java`——全为 Netty Channel/EventLoop/连接管理（宿主）。
   真正的编解码 face 在上游 `nop-record`：编码 =
   `serialization/ModelBasedBinaryRecordSerializer` + `codec/impl/*BinaryCodec`；
   解码 = `serialization/ModelBasedBinaryRecordDeserializer` +
   `codec/impl/ModelBasedPacketCodec.java:167 decodeFromBuf`（编码 `:216
   encodeToBuf`）。按 ISS-0022 裁决改名交付为 `nop-record-codec`。
2. **framing 语义 = length-field 前缀**（`ModelBasedPacketCodec.java:58-77` 构造 +
   `:96-161 determinePacketLength`）：`maxFrameLength`（<=0 不限）/`lengthFieldOffset`/
   `lengthFieldLength`（1|2|3|4|8，否则 `ERR_RECORD_UNSUPPORTED_PACKET_LENGTH_FIELD_LENGTH`）/
   `lengthAdjustment`/`initialBytesToStrip`（非零即
   `ERR_RECORD_ATTRIBUTE_NOT_IMPLEMENTED` 构造失败）/`lengthEndian`（缺省取 codecModel
   defaultEndian）；帧长 = raw + adjustment + lengthFieldEndOffset；raw<0 →
   `ERR_RECORD_FIELD_LENGTH_IS_NEGATIVE`；< endOffset →
   `ERR_RECORD_FIELD_LENGTH_IS_TOO_SMALL`；> maxFrameLength →
   `ERR_RECORD_FIELD_LENGTH_IS_TOO_LARGE`。编码侧（`:216 encodeToBuf`）先写
   lengthFieldEndOffset 个零、写 record 体、再回填长度字段 =
   `endIndex - endOffset - adjustment`（Netty 语义：字段宽度内截断低位）。
3. **缓冲投影**：上游唯一 ByteBuf 触点 = `nop-record/…/record/netty/
   ByteBufBinaryDataReader.java` / `ByteBufBinaryDataWriter.java`（宿主）；裁决 (c)
   = 注入 reader/writer 缓冲接口——本包 `ByteWriter`/`ByteReader` 以可增长字节数组
   承载 write/read-index 语义（`IBinaryDataWriter` writeS1/U1/S2be/S2le/U2be/U2le/
   S4be/S4le/S8be/S8le/F4be/F8be/F4le/F8le 家族投影）。
4. **record 面 = 局部闭面投影**：上游字段序/类型由 `RecordObjectMeta` 驱动 +
   `IEvalFunction` decode/encodeTypeDecider（nop-xlang 注入求值器，WI23 形）；
   本包以闭面 `RecordSchema`/`FieldValue` struct 承载（moon.mod 声明 nop-core +
   nop-record、包级零 import——WI11「声明未消费」口径，闭裁决 (e)）。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-format/nop-record/`
与 `…/nop-format/nop-record-netty/` @`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，上游 HEAD `640305046a` 祖先，本执行
`git merge-base --is-ancestor` 亲验；本执行仅只读探针零改动）。

| 探针文件 | 圈定面 |
| --- | --- |
| `nop-record/…/codec/impl/ModelBasedPacketCodec.java` | framing 闭面：构造 `:58-77`（strip 非零报错/endian 投影）、`determinePacketLength` `:96-161`（negative/too-small/too-large 判定链）、`decodeFromBuf` `:167`、`encodeToBuf` `:216`（零填充 + 回填 `endIndex - endOffset - adjustment`）、`getUnadjustedFrameLength`/`writeUnadjustedFrameLength`（1/2/3/4/8 + unsupported） |
| `nop-record/…/serialization/ModelBasedBinaryRecordSerializer.java` / `ModelBasedBinaryRecordDeserializer.java` | record 编/解码入口面（字段序/类型由 RecordObjectMeta 驱动；本包闭面 schema 投影） |
| `nop-record/…/codec/impl/LVFieldBinaryCodec.java` | LV 子集：len<=0 → null/空；`length>0 && len>length` → `ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG` |
| `nop-record/…/codec/impl/AbstractFixedLengthAsciiCodec.java` / `FixedLengthStringCodecFactory.java` | 定长 ASCII 字段面（本包 FixedStr：不足补空格、超长显式失败投影） |
| `nop-record/…/record/netty/ByteBufBinaryDataReader.java` / `ByteBufBinaryDataWriter.java` | ByteBuf 触点唯一面 = 宿主；接口形状投影为本包 ByteReader/ByteWriter |
| `nop-record/RecordErrors.java` | 错误 face：`ERR_RECORD_FIELD_LENGTH_IS_TOO_LARGE/TOO_SMALL/NEGATIVE`(:96-101)/`ERR_RECORD_UNSUPPORTED_PACKET_LENGTH_FIELD_LENGTH`(:92)/`ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG`(:71)/`ERR_RECORD_FIELD_IS_MANDATORY`(:86)/`ERR_RECORD_UNKNOWN_OBJ_TYPE`(:104)/`ERR_RECORD_ATTRIBUTE_NOT_IMPLEMENTED`(:127) |
| `nop-record-netty/…/handlers/PacketStateMachineHandler.java` 等 9 main java | 全 Netty 传输（宿主）——关键发现① |

## 降级表（保真/宿主面）

| 上游面 | 本 WI 处置 |
| --- | --- |
| Netty ChannelHandler/EventLoop（`PacketStateMachineHandler`/`PacketProcess`） | 宿主 |
| 网络传输（`ModelBasedTcpServer/Client` + Config/`TransferServerProxy`） | 宿主 |
| 粘包/拆包累积（`PacketCodecHandler` 累积缓冲、`aggMaxMessageSize`/`allowedDecodeErrorCount`） | 宿主语义（本包单帧 decode：不完整即 `NoEnoughData` 显式失败） |
| ByteBuf（`ByteBufBinaryDataReader/Writer`） | 宿主——注入 ByteWriter/ByteReader 数组投影 |
| `RecordObjectMeta` 元模型驱动 + `_gen` bean 模型 | 闭面 `RecordSchema`/`FieldValue` struct 投影（字段面窄于上游声明式 meta 闭集） |
| `decodeTypeDecider`/`encodeTypeDecider`（IEvalFunction） | 注入闭包面（本包最小面 = 缺省单类型；多类型分派=宿主求值器注入） |
| `lengthFieldCodec`（自定义长度字段编解码） | 超子集——固定 1/2/3/4/8 无符号定宽（8 = 有符号 long，同上游 getLong） |
| FLOAT（f32）标量编码 | 超子集（工具链无 f32 位投影 API）——DOUBLE 承载，登记降级 |
| `BitmapTagBinaryCodec`/`CountArrayBinaryCodec`/`DynCountArrayBinaryCodec`/`DynLVFieldBinaryCodec`/`EOLFieldCodec`/`StaticFieldBinaryCodecFactory`/`BeanBinaryCodec` 全家 | 超子集/模型驱动=宿主或后续 WI 扩展 |
| 字段 when/readWhen/afterRead/beforeWrite 等 IEvalFunction hooks | 宿主注入求值器 |

## 包

- `src/codec/`——framing + 缓冲投影 + 标量/LV/FixedStr 字段编码 + record 闭面
  encode/decode + CodecError（INV-C1~C6 见包 README）。
