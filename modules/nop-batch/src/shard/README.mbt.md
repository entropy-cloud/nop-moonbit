# nop-batch/shard

分片切分纯逻辑包。契约来源：`/Volumes/data2/app/nop-entropy-wt/
nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
`nop-batch/nop-batch-core/src/main/java/io/nop/batch/core/utils/
RangeSplitUtils.java`（224 行；文件头自证 DataX 衍生）。

## 面（闭裁决 (a)：唯一 range 切分，无 list-shard 切分器）

- `long_range_split(left, right, n)` —— `doLongSplit`(:47-55) over
  `doBigIntegerSplit`(:57-101)：n<1 → `EBadCount`；left==right → 退化
  `[left,right]`（:69-71，非错误）；逆序自动交换（:73-78）；
  step=gap/n、remainder 按边界序 **+1 分给前 remainder 个边界**（:86-95）；
  step==0 → n 收缩为 remainder（:83-85）。Int64 全域经
  moonbitlang/core/bigint 承载上游 BigInteger（Long.MIN/MAX 端点无溢出）。
- `ascii_range_split(left, right, n)` —— `doAsciiStringSplit`(:33-45)，
  radix=128 仅 ASCII（`stringToBigInteger` :132-167 char≥128 →
  `ENonAscii`）；**端点串原样保留**（:37-39），内部边界经
  `bigIntegerToString`(:172-199) 除余还原（数字位 = code 0..127 字符）。
- `min_max_char_code` —— `getMinAndMaxCharacter`(:207-220) 投影（上游
  isPureAscii 对 char≥127 判非 ASCII；空串无 min/max → `ENonAscii`）。
- `EDegenerate` 为上游「端点 null」错误类（:62-65）的保留位：MoonBit
  端点类型化非空，不可达；退化切分按上游原样返回而非报错。

纯函数、无随机性；INV-S1。测试 14：余数 +1 分布精确向量、自动交换、
退化、step==0 收缩、Int64 端极大值、端点保留、位权展开、错误路径。
