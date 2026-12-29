# 剩余模块清扫：datav / duckdb / pdf / ai-gateway

> 何时读我：要补齐 `platform-landscape.md` 里未单独展开的模块，或判断它们的哪部分能移植到 MoonBit 时。
> 证据：`~/app/nop-entropy/docs-for-ai/03-modules/{nop-datav,nop-duckdb,nop-pdf,nop-ai-gateway}.md`。`[S]` 官方文档。
> 已交付实现：本文上游研究面中 DuckDB 可移植面（SQL 文本生成/CSV 解析/结果集模型）已落 `modules/nop-duckdb`（状态权威：`docs/architecture/nop-moonbit-module-map.md` §6.7）。
> 已交付实现：本文上游研究面中 nop-datav 可移植面（四配置模型/快照投影/ScreenLayoutParser）已落 `modules/nop-datav`、nop-pdf 可移植面（TOC 检测/backfill/Block 族/tabula 几何基元）已落 `modules/nop-pdf`（状态权威：`docs/architecture/nop-moonbit-module-map.md` §6.5/§6.6）。
> 已交付实现：nop-datav 平台数据引擎兼容 DELTA（AlertThresholdComparator 边界真值表 + 错误门序契约块）已落 `modules/nop-datav`（nop-engine-compat WI5，状态权威：`docs/plans/nop-engine-compat/2026-12-29-9800-wi5-engine-platform-data-compat-plan.md`）。

## 总表

| 模块 | 一句话 | 可移植核心 | MoonBit 相关性 |
| --- | --- | --- | --- |
| `nop-datav` | 运行时数据可视化与报表交付 | Dashboard/Screen/AlertRule/ReportTask 的配置模型、快照结构 | 中–高（模型），低（调度/导出） |
| `nop-duckdb` | 进程内列存分析执行层（DuckDB） | SQL 分析模型、CSV/Parquet 解析、结果集模型 | 中（引擎是宿主） |
| `nop-pdf` | 基于 PDFBox 的 PDF 工具箱 | PDF 解析/抽取的模型层 | 中（解析可移植，渲染靠宿主） |
| `nop-ai-gateway` | LLM failover + channel 网关 + 扫码登录编排 | 错误分类、failover 状态机、账号选择策略、流式切换窗口 | **高**（纯逻辑），低（HTTP/账号） |

## nop-datav

运行时数据可视化与报表交付 `[S]`：

- Dashboard（看板：Panel/Tab/DatasetRef/FilterState 子对象，发布快照）
- Screen（大屏：生成器 executor + 快照历史）
- AlertRule（告警规则：评估调度 + 通知）
- ReportTask（报表任务：cron 调度 + 导出交付）
- ChatBI（自然语言 → 查询/看板/大屏，工具链 + 会话历史）
- 导出交付（ExportTask/ReportDelivery 异步执行 + stuck 扫描恢复）

owner doc 目前是最小版（并发契约为主）。可移植：看板/大屏/告警的**配置与快照模型**、ChatBI 的工具/会话数据结构；不可移植：调度、导出、通知、并发扫描。

## nop-duckdb

以 DuckDB（进程内列存分析引擎，`duckdb_jdbc` 1.5.6.0，MIT）为执行层 `[S]`：

- **范围硬边界**：持久层 = 开放数据文件（CSV/Parquet）；`.duckdb` 文件只作任务级工作集/结果缓存（单写者），不作长期归档。
- 执行层 = 本模块；编排层 = `nop-task`（`DuckDbSqlTaskStep`）；业务库写回一律走 `nop-dao/ORM`。
- 不做多源联邦；JSON 结构化查询用 `nop-jq`。

MoonBit：DuckDB 引擎本身是宿主；可移植的是 SQL 文本生成、CSV/Parquet 解析（Parquet 已在 flux/mizchi 生态里有实现参考）、结果集模型。

## nop-pdf

基于 Apache PDFBox 3.0.8 的通用 PDF 工具箱 `[S]`，三面：

- **导出**：`nop-report-pdf` 报表 → PDF
- **装配**：已有 PDF 的后处理
- **抽取**：PDF → 结构化数据

模块依赖：`nop-format/nop-pdf`（nop-xlang、pdfbox、jts-core、snakeyaml）与 `nop-report/nop-report-pdf`。

MoonBit：PDF 是二进制格式，解析/对象模型/文本抽取是可移植的字节解析工作（参考 `data-formats-and-records.md`）；渲染与字体是宿主。

## nop-ai-gateway

AI 网关 `[S]`：

- AI 请求格式转换、网关形态的路由拦截。
- **透明账号切换（failover）**：访问 AI 后端失败（429 限额/限流、402 余额、401 key 失效、连接中断/超时）时自动切到下一个可用账号，可同时切模型与协议风格，对前端透明。
- 两种部署形态共享同一套能力：独立网关（拦截器链）与本地 `IChatService` 适配器。
- 主动 + 被动触发：请求前检查并发上限，失败后按错误分类决定切换/重试/失败。
- **流式 failover**：首段缓冲窗口（前 N 元素 / T 毫秒）内失败 → 从头重订阅新账号；已转发数据后失败 → 断流报错（无法透明）。
- **模型类路由组 + 可插拔选择策略**（默认健康度 + 并发感知 + 声明序）。
- 指标族 `nop.ai.gateway.failover.*`。

这是剩余模块里**最适合 MoonBit** 的一个：错误分类、账号选择、failover 状态机、流式切换窗口都是纯逻辑，可完全离线测试；HTTP 调用与账号凭据是宿主。

## 移植建议

| 模块 | 建议 |
| --- | --- |
| `nop-ai-gateway` | 先移植错误分类 + 选择策略 + failover 状态机 |
| `nop-datav` | 配置/快照模型 |
| `nop-duckdb` | SQL 生成 + CSV/Parquet 解析 |
| `nop-pdf` | 解析/抽取模型，渲染不迁 |

## AI 常见错误

| 不要 | 要 |
| --- | --- |
| 把 duckdb_jdbc 搬进 MoonBit | 宿主引擎，只移植模型/解析 |
| 在 MoonBit 里渲染 PDF | 解析可移植，渲染靠宿主 |
| datav 连调度一起移植 | 只移植模型/快照 |
| ai-gateway 直接搬 HTTP/账号 | 先移植纯策略与状态机 |
| 忽略流式 failover 的“已转发不可透明” | 明确 buffer 窗口语义 |

## 证据

- `~/app/nop-entropy/docs-for-ai/03-modules/nop-datav.md`
- `~/app/nop-entropy/docs-for-ai/03-modules/nop-duckdb.md`
- `~/app/nop-entropy/docs-for-ai/03-modules/nop-pdf.md`
- `~/app/nop-entropy/docs-for-ai/03-modules/nop-ai-gateway.md`
- 平台全景：`platform-landscape.md`；格式解析：`data-formats-and-records.md`
