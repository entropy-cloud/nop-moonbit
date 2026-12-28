# 可复用业务模块

> 何时读我：要在 MoonBit 里复用 Nop 的通用业务能力（报表、规则、批处理、工作流、流处理、元数据…），或判断某个模块哪些部分可移植时。
> 证据：`~/app/nop-entropy/docs-for-ai/01-repo-map/module-groups.md`、`03-modules/` 各 owner doc、源码目录。`[S]` 官方文档/源码。
> 已交付实现：本文上游研究面中各模块可移植面已逐项落 `modules/nop-task`、`modules/nop-job`、`modules/nop-batch`、`modules/nop-retry`、`modules/nop-tcc`、`modules/nop-sys`、`modules/nop-dyn`、`modules/nop-metadata`、`modules/nop-stream`、`modules/nop-report`、`modules/nop-datav`、`modules/nop-file`、`modules/nop-credential`（状态权威：`docs/architecture/nop-moonbit-module-map.md` §6.5）。

## 1. 总表

| 模块 | 作用 | 可移植核心 | MoonBit 相关性 |
| --- | --- | --- | --- |
| `nop-sys` | 序列号、数据字典、国际化、Maker-Checker 审批、分布式锁、事件队列 | 字典/序列号/i18n 的数据模型与算法 | 中–高 |
| `nop-report` | 报表引擎（Excel/PDF/DOCX；图表可选） | 报表模型、表达式、布局 | 中–高 |
| `nop-rule` | 规则引擎（决策树/决策矩阵） | 规则模型 + 求值 | **高** |
| `nop-batch` | 批处理（chunk、断点续传） | 分片/检查点状态机 | 中–高 |
| `nop-dyn` | 动态表单/实体（运行时定义） | 动态模型 + 校验 | 高 |
| `nop-file` | 文件上传/下载/去重 | 去重哈希、元数据 | 中 |
| `nop-credential` | 凭证管理（存储/OAuth 流程） | 模型/授权判定 | 低–中 |
| `nop-retry` | 分布式重试 | 重试策略/退避算法 | 高 |
| `nop-tcc` | TCC 分布式事务 | 状态机/补偿模型 | 中 |
| `nop-metadata` | 联邦元数据、BI 语义层、血缘、质量、对账 | 元数据模型、SQL 血缘抽取 | **高** |
| `nop-stream` | 分布式流处理（core/runtime/cep/flow/sql/rocksdb/connectors） | DAG、算子、窗口、CEP 匹配 | **高** |
| `nop-wf` | 工作流引擎 | 流程定义/状态机/任务路由 | 中–高 |
| `nop-job` | 定时任务调度 | 调度表达式/依赖 | 中 |
| `nop-task` | 任务编排 | DAG/状态机 | 高 |
| `nop-message` | 消息（Kafka/Pulsar） | 消息模型 | 低（宿主） |

## 2. 各模块的“可移植核心”与“宿主部分”

### nop-sys
- 可移植：数据字典模型（dict → items）、序列号生成规则、i18n 消息解析、Maker-Checker 审批状态机。
- 宿主：分布式锁（Redis/ZK）、事件队列、数据库。

### nop-rule
- 决策树/决策矩阵是**纯数据结构 + 求值**，非常适合 MoonBit：`enum RuleNode { Condition(...); Leaf(...) }` + `eval(context) -> Result`。
- 宿主：规则库存储、热更新。

### nop-batch
- 可移植：chunk 切分、检查点（断点续传）状态机、失败重试策略。
- 宿主：调度、持久化、事务边界。

### nop-stream（重点）
- 可移植：DAG 拓扑、算子接口、窗口（tumbling/sliding/session）、水位线、CEP 模式匹配、流 SQL 解析。
- 不可移植：分布式调度、RocksDB 状态后端、Kafka/JDBC 连接器、线程/背压模型（需按 MoonBit async 重新设计）。
- 详见 `stream-engine.md` 与 `~/app/nop-entropy/docs-for-ai/03-modules/nop-stream.md`。

### nop-metadata
- 五类职责：元数据目录、BI 语义层（Measure/Dimension）、血缘（SQL AST → 表级/列级/指标级）、数据质量、数据对账。
- 可移植：元数据模型、SQL AST 血缘抽取（又是编译器类工作）、语义层查询翻译。
- 宿主：跨 JDBC 数据源、cron 调度、实际数据比对。

### nop-report / nop-format
- 可移植：报表模型、表达式、表格/文档模型、Excel/OOXML 解析。
- 宿主：PDF 渲染/字体、图表（ECharts/GraalJS）。

### nop-wf / nop-task
- 可移植：流程定义模型、状态机、任务 DAG、条件路由。
- 宿主：持久化、调度器、用户任务 UI。

## 3. 移植优先级（可复用的部分）

1. `nop-rule`、`nop-retry`、`nop-task` 的 DAG/状态机：小、纯、MoonBit 强项。
2. `nop-stream-core` 的算子/窗口/CEP 子集（不是整个 runtime）。
3. `nop-metadata` 的模型与 SQL 血缘。
4. `nop-report` 的模型/表达式与 `nop-format` 的文档解析。
5. `nop-wf` 的状态机。
6. `nop-sys` 的字典/序列号/i18n。

## 4. 通用模式

这些模块共享同一套 Nop 模式：

- 标准分层：api / codegen / dao / meta / service / web / app。
- 模型驱动：`*.orm.xml` → 生成 → 保留层。
- xmeta 定义对象与权限，xbiz 定义 action。
- BizModel 承载服务，`I*Biz` 是接口。
- Delta 定制与多租户/逻辑删除。

在 MoonBit 里，这套模式的“数据与算法部分”可以统一成一个 kernel（模型、校验、合并、查询谓词、状态机），而“运行时部分”留给宿主。

## 5. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 把整个模块（含 DAO/Web）搬过来 | 只取核心数据 |
| 把调度器/消息队列当库移植 | 交给宿主 |
| 用线程模型直接翻译 stream | 按 MoonBit async 重新设计 |
| 忽略 Delta/多租户/逻辑删除 | 在查询层显式建模 |
| 移植报表却包含 PDF 渲染 | 模型可移植，渲染靠宿主 |

## 6. 证据

- `~/app/nop-entropy/docs-for-ai/01-repo-map/module-groups.md`
- `~/app/nop-entropy/docs-for-ai/03-modules/`（各模块 owner doc）
- `~/app/nop-entropy/nop-rule/`、`nop-stream/`、`nop-wf/`、`nop-task/`、`nop-metadata/`、`nop-report/`、`nop-sys/`
