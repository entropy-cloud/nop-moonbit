# nop-codec

`entropy-cloud/nop-codec` 是 nop 平台 MoonBit 移植的通用字节级编解码工具 module：
LEB128 varint、u16/u32 长度前缀读写、CRC32/Adler-32 纯查表校验和、十六进制与字节序辅助，
以及上游 `IPacketCodec` 帧契约投影（determinePacketLength / UNDETERMINED_LENGTH=-1 /
CORRUPTED_FRAME=-2 / encode·decode 族）与 `IBinaryCodec` 策略接口（encode/decode bytes +
buf 默认面）。

## 包布局（`source = "src"`）

无根包；两个子包（包 id `entropy-cloud/nop-codec/<pkg>`）：

- `src/prims/`：字节级纯计算原语——varint（LEB128，UInt 载体）、u16/u32 大端长度前缀读写、
  CRC32/Adler-32（标准查表法，非密码学）、hex 编解码、字节序辅助（swap/大端/小端）、
  `CodecError` 有限错误枚举。
- `src/frames/`：`IPacketCodec` 契约投影——帧编解码（长度前缀 + payload 组帧/解帧）、
  `determine_packet_length` 语义（数据不全 → UNDETERMINED_LENGTH，长度非法 →
  CORRUPTED_FRAME）、`IBinaryCodec` 策略 trait（注入编解码器）+ bytes↔buf 适配投影。

依赖：`moon.mod` 声明 `entropy-cloud/nop-core@0.1.0`（§4.4 元数据形态）；两包当前零
nop 包 import（prims 纯计算，frames 仅 import `entropy-cloud/nop-codec/prims`），
另 import `moonbitlang/core/debug`（`#derive(Debug)`）。

## prims/ 出 derivation 声明（非上游锚）

上游 `nop-network/nop-codec`（见下探针钉）**不含任何 varint / 长度前缀 / 校验和实现**
（上游 6 文件 grep 零命中，实态复核）。`prims/` 的出处是 roadmap M1-WI1 行综合的
通用工具面（"长度前缀/varint/校验和等纯计算"，owner `docs/architecture/nop-moonbit-module-map.md`
§6.7 nop-codec 行），不是上游逐类投影；上游锚落在 `frames/` 的契约面。

## 契约来源与保真/降级表

上游探针钉（path@commit 存在且为 HEAD 祖先形，ISS-0045；pin 存在且为
worktree HEAD `ba7f7075abc46444d593ca31c698c0528e6b5d71` 祖先，codec 子树零漂移实测）：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
下 `nop-network/nop-codec/src/main/java/io/nop/codec/`：

| 上游锚（path@pin） | 本 module 面 | 保真/降级 |
| --- | --- | --- |
| `IPacketCodec.java` | `frames/` `determine_packet_length` + `UNDETERMINED_LENGTH`(-1) / `CORRUPTED_FRAME`(-2) 常量逐字 + `encode_to_bytes`/`decode_from_bytes` 族 | 保真（语义投影：T=纯字节 payload；泛型 T → 注入策略） |
| `IBinaryCodec.java` | `frames/` `BinaryCodec` trait：`encode_bytes`/`decode_bytes` + `encode_buf`/`decode_buf` 默认面 | 保真（buf 载体=字节投影） |
| `support/AbstractByteBufCodec.java` | `BinaryCodec` trait 的 bytes↔buf 默认适配（bytes→buf→bytes 单点适配） | 投影（抽象类继承 → trait 默认方法） |
| `compress/GZipCompressCodec.java`、`compress/DeflateCompressCodec.java` | 未落地 | **宿主降级**：压缩算法本体归宿主压缩库（教义同哈希先例：算法本体不实现） |
| `util/ByteBufHelper.java` | 未落地 | **宿主降级**：上游实态 = 3 个宿主流/通道 I/O 方法（writeFully/writeBuf×2，GatheringByteChannel/OutputStream），非读写原语面 → 归宿主流/通道 I/O |
| Netty `ByteBuf` 抽象（各文件 import） | 未落地 | **宿主降级**：buf 载体以字节投影（`FixedArray[Byte]`）承载，缓冲区语义归宿主 |

`prims/` 内 varint/长度前缀/校验和为 roadmap 综合通用工具面（非上游），测试用公开标准向量
钉定：varint RFC 已知值（0→`0x00`、300→`0xAC 0x02`、-1 32 位→`0xFF 0xFF 0xFF 0xFF 0x07`）、
CRC32 `"123456789"`→`0xCBF43926`、Adler-32 `"Wikipedia"`→`0x11E60398`。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                # workspace 全树四后端
cd modules/nop-codec && moon test --target all        # 成员级四后端
```

INV 注释见两包主文件头（`prims.mbt` INV-C1~C4、`contract.mbt` INV-F1~F5）；
`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
