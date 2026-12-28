# 流处理引擎（nop-stream）

> 何时读我：要移植 Nop 的流处理/CEP、理解 GraphIR 与算子模型，或判断流处理里哪些部分是 MoonBit 可承受的。
> 证据：`~/app/nop-entropy/docs-for-ai/03-modules/nop-stream.md`（owner doc）、`nop-stream-user-guide.md`、`nop-stream-sql.md`、`nop-stream-connectors.md`、`~/app/nop-entropy/nop-stream/` 源码结构。`[S]` 官方文档/源码。
> 已交付实现：本文上游研究面中 nop-stream-core 可移植面（GraphIR/normalize/算子/CEP）已落 `modules/nop-stream`（状态权威：`docs/architecture/nop-moonbit-module-map.md` §6.5；runtime/checkpoint 存储/rocksdb/connectors=宿主）。WI4（nop-engine-compat）增量交付：流 SQL 前端**声明面**（表达式 parse/聚合目录/语句 compile 投影到算子与窗口声明面；完整 SQL 引擎=宿主边界）、session/merging 窗口契约（WindowingStrategy + MergingWindowAssigner 语义）、SharedBuffer 显式投影（Lockable/Node/Accessor）、计时器契约（InternalTimerService/HeapInternalTimerService/TimerServiceManager）、能力边界 fail-closed 断言（CEP×RocksDB、SKIP_GAP，见 §6）。

## 1. 模块与规模

- 13 个子模块：`core`、`runtime`、`cep`、`flow`、`sql`、`rocksdb`、`format-avro`、`connector` 族（batch/jdbc/debezium/kafka）、`fraud-example` 等。
- 实测 Java 行数：`nop-stream-core` 130,601、`nop-stream-runtime` 111,420、`nop-stream-sql` 10,887。

这是 Nop 里最大的纯计算引擎，也是最值得“只取核心”的一个。

## 2. 架构分层（来自 owner doc）

| 层 | 关键内容 | MoonBit 相关性 |
| --- | --- | --- |
| **GraphIR**（图 IR） | `io.nop.stream.core.model.graph`：纯数据类型 `GraphIR/GraphNode/GraphStream/EdgePartitioning/KeyingSpec/WindowSpec/GraphSourceSpec/GraphSinkSpec/GraphStateDecl/GraphPatternSpec`；canonical JSON、归一化、指纹哈希 | **高**（纯数据 + 纯函数） |
| **normalize 编译器** | `StreamModelNormalizer`：`stream.xml` 声明树 → GraphIR，纯函数；`GraphIRBuilder` 程序化通路与 DSL 通路互钉 | **高** |
| **装配/Provider** | `io.nop.stream.core.assembly`：`StreamJobBuilder` + `AssemblyContext` → `JobAssembly`；算子按 `OperatorProvider` 装配 | 中（契约可移植，生命周期靠宿主） |
| **运行时** | checkpoint/restore、状态后端、watermark、定时器、任务循环、内存预算 | 低（并发/持久化靠宿主） |
| **CEP** | 模式匹配、NFA、SharedBuffer | **高**（匹配算法） |
| **SQL 前端** | `nop-stream-sql`：流 SQL 解析/展开 | **高**（解析器；MoonBit 侧已交付声明面投影，完整引擎=宿主） |
| **连接器** | Kafka/JDBC/Debezium/batch | 否（宿主 I/O） |

## 3. 值得移植的核心

1. **GraphIR 数据模型 + 归一化**：纯函数 `normalize(xnode : XNode) -> GraphIR`，加上 canonical JSON 与指纹哈希。这部分完全不依赖运行时，可以完整单测。
2. **CEP 模式匹配**：NFA 构造 + 事件匹配 + 时间窗口。纯算法，MoonBit 很适合。
3. **窗口/聚合算子**：tumbling/sliding/session 窗口的切分与聚合计算。
4. **SQL 前端**：解析流 SQL 到 IR（可复用 `moonyacc` 或手写 RD）。
5. **Source/Sink 的协议编解码**：Kafka 消息格式、Avro 解码等。

## 4. 不适合移植的部分

- 分布式调度、TaskManager、checkpoint 协调、状态后端（RocksDB）、网络 shuffle。
- 线程模型与背压（`EdgeConfig` 容量、receive window、mailbox）——MoonBit 的 async 语义不同，必须重新设计。
- 连接器与运行时 I/O。

## 5. MoonBit 设计草图

```moonbit
///|
pub(all) enum NodeKind {
  Source
  Transform
  Window
  Aggregate
  Join
  Cep
  Sink
}

///|
pub(all) struct GraphNode {
  id : String
  kind : NodeKind
  params : Map[String, String]
}

///|
pub(all) struct GraphIR {
  nodes : Array[GraphNode]
  edges : Array[(String, String)]
  requirements : Array[GraphRequirement]
}

///|
pub fn normalize(model : XNode) -> GraphIR raise StreamModelError {
  // 纯函数：摊平 keyBy、内联窗口、显式化默认值、按 id 排序
  ...
}
```

- `GraphIR` 全用 struct/enum，`Map` 保持插入序，排序规则显式。
- 指纹用稳定序列化 + 哈希（`@crypto` 或手写 canonical JSON + hash）。
- CEP 用 `enum Pattern { Sequence(...); Or(...); Repetition(...) }` + NFA 状态集。

## 6. 能力边界（移植时要知道的真实限制）

owner doc 的“能力边界与限制”节 `[S]`：

- CEP × RocksDB 状态后端当前不可用（SharedBuffer 不可 JSON 序列化），CEP 生产使用限 Memory 后端。**MoonBit 侧已升级为测试可见的 fail-closed 断言**（`check_cep_state_backend`，`modules/nop-stream/src/cep/sharedbuffer.mbt`，锚 upstream sharedbuffer/SharedBuffer.java（50、167-171 行））。
- `MemoryBudget` 是 record-only，不构成容量硬保证。
- SUSPEND 恢复的 `SKIP_GAP` 目前只支持 `CollectionReplayableSource`。**已作为 registered limitation 落入交付面**（`resolve_suspend_seek`：其余 ReplayableSource typed 启动期拒绝，`modules/nop-stream/src/timers/timers.mbt`，锚 upstream checkpoint/SuspendDataPolicy.java（26-51 行））。
- CEP 的 `bufferedEvents` 计数在 restore 后从 0 起算。
- 连接器全族（batch/jdbc/debezium/kafka：KafkaSourceFunction/KafkaTwoPhaseCommitSink 等）为宿主 I/O 边界，不移植（声明行见 module README 降级表）。

移植时不要假设这些限制不存在；前两条已在交付面 fail-closed 断言钉定。

## 7. 移植建议

| 波次 | 内容 | 验收 |
| --- | --- | --- |
| 1 | GraphIR + normalize + 指纹 | canonical JSON 金样 |
| 2 | 窗口/聚合算子 | 原项目测试向量 |
| 3 | CEP 匹配 | 模式用例 |
| 4 | SQL 前端 | 解析快照 |
| 5 | 简单 source/sink 编解码 | 字节级 golden |

运行时、checkpoint、状态后端、连接器留在宿主。

## 8. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 一开始就搬 runtime | 先 GraphIR + 算子 |
| 把线程/背压模型直译 | 重新设计 async 边界 |
| 忽略能力边界 | 记录 CEP/RocksDB 等限制 |
| 在 IR 里放运行时对象 | IR 保持纯数据 |
| 省略 canonical 排序 | 指纹依赖确定性 |
| 把 connector 当算法 | 宿主 I/O |

## 9. 证据

- `~/app/nop-entropy/docs-for-ai/03-modules/nop-stream.md`
- `~/app/nop-entropy/docs-for-ai/03-modules/{nop-stream-user-guide,nop-stream-sql,nop-stream-connectors}.md`
- `~/app/nop-entropy/nop-stream/{nop-stream-core,nop-stream-runtime,nop-stream-cep,nop-stream-sql,nop-stream-flow}`
