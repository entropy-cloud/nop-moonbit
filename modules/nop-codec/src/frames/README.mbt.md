# nop-codec/frames

上游 nop-network/nop-codec 帧契约投影包。上游探针钉（path@commit 存在且为 HEAD
祖先形，ISS-0045）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
下 `nop-network/nop-codec/src/main/java/io/nop/codec/{IPacketCodec.java,
IBinaryCodec.java,support/AbstractByteBufCodec.java}`。

## 投影面（INV-F1~F5 见 `contract.mbt` 头注）

- `UNDETERMINED_LENGTH`(-1)/`CORRUPTED_FRAME`(-2) 常量逐字；`determine_packet_length`
  = `determinePacketLength` 投影（数据不全 → UNDETERMINED，长度非法/前缀宽度非法 →
  CORRUPTED）。
- `frame_encode`/`frame_decode` = encodeToBuf/decodeFromBuf（及 encodeToBytes/
  decodeFromBytes）投影：大端长度前缀 + payload；解帧错误 `FUndetermined`/
  `FCorrupted` 对齐两常量语义。
- `BinaryCodec` trait = `IBinaryCodec` 投影（encode_bytes/decode_bytes 抽象面）；
  `encode_buf_default`/`decode_buf_default` 与 `encode_buf_obj` = `encodeBuf`/
  `decodeBuf` 默认面的等价投影（AbstractByteBufCodec bytes↔buf 单点适配；本工具链
  trait 无默认方法体，等价落为 trait 上界通用函数——投影声明登记）。
- 注入形态三种：泛型 `T : BinaryCodec`（`encode_frame_with`/`decode_frame_with`）、
  trait 对象 `&BinaryCodec`（`encode_frame_obj`/`decode_frame_obj`）、`PacketCodec`
  策略函数注入（struct 字段 + determine/encode/decode 方法面）。内置
  `IdentityCodec`/`HexCodec` 两策略。
- Netty `ByteBuf` 归宿主（buf 载体=字节投影 `FixedArray[Byte]`）；GZip/Deflate
  压缩本体归宿主压缩库（module README 保真/降级表）。

## 差异登记

- CORRUPTED 面仅 u32 前缀可达（u16 上限 0xFFFF 恒小于 `MAX_FRAME_LENGTH`）；
  u16 长度未收全一律 UNDETERMINED_LENGTH。
- `MAX_FRAME_LENGTH`(16 MiB) 为防荒谬长度的本地面（上游 javadoc「长度不正确」面投影）。

## 测试矩阵（`contract_wbtest.mbt`）

帧往返（u16/u32 恒等 + hex 策略线形逐字）、截断逐字节 → UNDETERMINED、损坏长度 →
CORRUPTED_FRAME、非法前缀宽度、u16 超限拒绝、注入策略三形态 + 策略错误透传
`FCodec`、buf 适配面恒等。
