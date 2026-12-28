# src/normalize — stream.xml normalize 变换

上游唯一实现在 nop-stream-flow（StreamModelNormalizer.java 1150 行）@5b0e96ca；
输入以原生 XNode 声明树投影（nop-serialization 声明未消费，WI11 登记）。

- keyBy 摊平：X→keyBy 边按下游 id 序扇出 HASH 派生边（首边保 id、派生边
  id@downstream、冲突 fail），keyBy→consumer 边元数据/partition typed reject；
  命名流 as=/input= 绑定（通道冲突/缺生产者/源有入边/汇有出边全 fail）；
  虚拟 window 消除（内联 WindowSpec 到唯一 aggregate/reduce 消费者）。
- 端点合同：params/outputType/inputType/maxParallelism>0/负 rateLimit
  typed reject；consistencyCapability→commitProtocol canonical 连字符名。
- cep pattern registry 展开与重复 id fail；sql/sqlTransform EUnsupported
  （流 SQL 前端 CUT，闭裁决 (e)）。
- canonical 排序 + derive_ir + typed 合同校验收口；同语义等价声明序
  → 指纹逐字节相同（INV-N6）。
