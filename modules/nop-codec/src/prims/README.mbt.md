# nop-codec/prims

字节级纯计算原语包（roadmap M1-WI1 综合通用工具面——**非上游逐类投影**：上游
`nop-network/nop-codec` 6 文件 grep 零 varint/长度前缀/校验和，见 module README
derivation 声明）。上游探针钉（path@commit 存在且为 HEAD 祖先形，ISS-0045）：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`。

## 面清单（INV-C1~C4 见 `prims.mbt` 头注）

- `prims.mbt`：LEB128 varint 编解码（`UInt` 载体，32 位无符号，至多 5 字节）+
  `int32_bits`（Int32 补码位形 → 无符号输入，-1 → 0xFFFFFFFF）+ `CodecError`
  有限错误枚举（`EBounds`/`ETruncated`/`EBadVarint`/`EUnknown`）。
- `byteorder.mbt`：u16/u32 大端/小端读写 + `byte_swap_u16`/`byte_swap_u32`。
- `prefix.mbt`：大端 u16/u32 长度前缀读写（帧头语义别名，u16 写侧范围校验）。
- `checksum.mbt`：CRC32（IEEE 查表法，poly 0xEDB88320，增量式 `crc32_update`）+
  Adler-32（RFC 1950）；非密码学，不在哈希红线内。
- `hex.mbt`：字节组 ↔ hex 文本（小写输出，解码大小写均收）。

## 测试向量（`prims_wbtest.mbt`）

- varint RFC 已知值：0→`00`、300→`ac02`、127/128/16383 边界、-1 32 位→`ffffffff0f`
  （委托向量「-1 32-bit → FF FF FF FF 07 系 0x7FFFFFFF 形；int32_bits(-1) 实为 FF FF FF FF 0F（双形钉测）」的数学实态为 0x7FFFFFFF 的编码，两形均钉测）。
- CRC32 `"123456789"`→`0xCBF43926`；Adler-32 `"Wikipedia"`→`0x11E60398`；空输入向量。
- 往返性质（含 32 位负数位形抽样）+ 错误路径（截断/越界/坏 varint/坏 hex）。
