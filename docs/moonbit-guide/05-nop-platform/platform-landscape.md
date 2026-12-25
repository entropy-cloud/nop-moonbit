# Nop 平台全景梳理（nop-entropy）

> 何时读我：要理解 Nop 平台到底包含什么、哪些部分与 MoonBit 移植相关、以及本指南后续文档如何分工。
> 证据：`~/app/nop-entropy/docs-for-ai/`（平台自己的 AI 文档）、`~/app/nop-entropy` 源码目录与行数实测（2026-12-22）。`[S]` 源码/官方文档。

## 1. 数字画像

- **约 2.44 万个 Java 源文件**（不含 target；2026-12-22 实测约 24.4k，数量会随仓库演进漂移，仅作规模参考）。
- 60+ 个顶层模块组；最大的几组：`nop-kernel` 3,380 文件、`nop-stream` 1,995、`nop-ai` ≈1.8k、`nop-persistence` ≈1.47k、`nop-tools` 1,222、`nop-format` 1,220、`nop-service-framework` 683、`nop-code` ≈617、`nop-metadata` 487、`nop-auth` 451、`nop-wf` 317、`nop-rule` 107。
- 双宿主：`nop-spring/` 与 `nop-quarkus/`。
- 平台自己的 AI 文档入口：`~/app/nop-entropy/docs-for-ai/INDEX.md`。

## 2. 分层

```
应用项目（nop-app-erp / nop-app-iot / nop-chaos-flux 前端）
        │  业务域、页面、凭证/成本/告警/遥测…
        ▼
可复用业务模块（auth sys job task wf rule batch dyn file report metadata stream …）
        │
        ▼
服务框架（BizModel · GraphQL · Gateway · REST）
        │
        ▼
持久化（ORM · DAO · EQL/SQL · 事务 · 迁移）
        │
        ▼
核心框架（IoC · Config · Boot · Plugin · Security · Log）
        │
        ▼
内核（XLang · XDef/XMeta · JSON/XML · Graph · JPath · Codegen · Parser）
        │
        ▼
宿主（Spring Boot / Quarkus） + 集群/网络/集成
```

**模型驱动**是贯穿全栈的主线：`*.orm.xml` 等模型是唯一真相源 → xmeta/xdef 元数据 → codegen 生成 Java/XML/SQL → Delta 定制在运行时差量合并。`~/app/nop-entropy/docs-for-ai/02-core-guides/model-first-development.md` 是这条线的 owner doc。

## 3. 模块分组与移植相关性

相关性是“对 MoonBit 移植的价值”：**高** = 纯计算、MoonBit 强项；**中** = 核心算法可移植但需重新设计宿主；**低/否** = 绑定 JVM/Spring/浏览器。

| 分组 | 路径 | 作用 | MoonBit 相关性 |
| --- | --- | --- | --- |
| 基础内核 | `nop-kernel/` | XLang、core、JSON/XML、parser、graph、jpath、dataset、codegen | **高** |
| 核心框架 | `nop-core-framework/` | IoC、Config、Boot、Plugin、Security、Log | 中（反射/DI 需重设计） |
| 持久化 | `nop-persistence/` | DAO、ORM、迁移、DBTool | 中（模型是数据，JDBC 不可） |
| 服务框架 | `nop-service-framework/` | BizModel、GraphQL、Gateway | 中（执行器可移植，HTTP 宿主不可） |
| 业务骨架 | `nop-auth` `nop-job` `nop-task` `nop-wf` | 标准业务模块样板 | 中 |
| 双宿主 | `nop-spring/` `nop-quarkus/` | Spring Boot / Quarkus 适配 | 低/否 |
| 可复用模块 | `nop-sys` `nop-report` `nop-rule` `nop-batch` `nop-dyn` `nop-file` `nop-credential` `nop-retry` `nop-tcc` `nop-metadata` | 系统管理、报表、规则、批处理、动态表单、文件、凭证、重试、分布式事务、元数据 | 中–高（算法与模型） |
| AI 子系统 | `nop-ai/` | LLM 调用、agent DSL、工具、RAG、shell、MCP、网关 | 中（协议/DSL 可移植，HTTP 宿主不可） |
| 流处理 | `nop-stream/` | 分布式流处理（core/runtime/cep/flow/sql/rocksdb/connectors） | 高（计算引擎，见 `nop-stream` 文档） |
| 集群基础设施 | `nop-cluster/` | 选主、服务发现、限流、集群 RPC | 低 |
| 图算法 | `nop-graph/` | BFS/PageRank/Tarjan SCC 等 | 高 |
| 开发者工具链 | `nop-tools/` | rg/find/jq/tree-sitter/lint/refactor/bytecode/ib/git | **高**（本身就是解析/编译类工具） |
| 分析执行层 | `nop-duckdb/` | DuckDB 分析 | 低 |
| 格式引擎 | `nop-format/` | Excel/OOXML/PDF/Word/图表/Canvas2D/表记录 | **高**（文档解析） |
| 调试工具 | `nop-dev-tools/` | XLang 在线调试、录制回放、actuator | 中 |
| 代码智能 | `nop-code/` | 多语言代码索引与分析（Java/Python/TS/Go/Rust/C#） | 高（图 + 语言适配器） |
| 前端支持 | `nop-frontend-support/` | AMIS / Flux 前端集成 | 否（TS/React） |
| 测试与示例 | `nop-autotest/` `nop-demo/` `demo/` `nop-entropy-e2e/` | 测试基建、示例、E2E | 中（测试方法论可移植） |
| Runner/CLI | `nop-runner/` `scripts/` | CLI、runner | 低 |

## 4. 双宿主与前端

- **Spring Boot**（`nop-spring-*`）与 **Quarkus**（`nop-quarkus-*`）：同一套业务代码两种宿主。IoT 项目明确用 Quarkus。
- **前端**：AMIS（低代码页面）+ **Flux**（nop-chaos-flux，新型渲染器）。Flux 的纯 TS 内核是本指南 `04-porting/` 的重点。

## 5. 应用项目

| 项目 | 位置 | 技术要点 | 指南文档 |
| --- | --- | --- | --- |
| `nop-app-erp` | `~/app/nop-app-erp` | 18 个业务域（采购/销售/库存/财务/资产/制造/HR/项目/质量/合同/CRM/客服/物流/维修/B2B/APS…）、模型驱动 + Delta、凭证引擎、成本引擎（5 种已裁决成本法；LIFO 与全月一次加权平均是 Non-Goal）、跨域 DAG 独立部署、AMIS 前端 | [erp-landscape.md](../06-applications/erp-landscape.md) |
| `nop-app-iot` | `~/app/nop-app-iot` | Quarkus、MQTT 接入、nop-stream CEP、时序存储（PostgreSQL/TimescaleDB/TDengine）、Kafka/Pulsar、多租户、边缘计算、协议适配、告警、看板、AMIS+Flux | [iot-landscape.md](../06-applications/iot-landscape.md) |

两个项目都是 AGE 工作流的实践者：文档是唯一事实来源，有 `docs/context/`、roadmaps、plans、audits。

## 6. 本目录文档如何分工

| 主题 | 文档 |
| --- | --- |
| 平台全景（本文） | `platform-landscape.md` |
| 内核：IoC/config/bean/plugin/security/log | `kernel-core.md` |
| 模型驱动与代码生成 | `model-first-and-codegen.md` |
| 持久化与 ORM | `persistence-and-orm.md` |
| 服务框架与权限 | `service-framework.md` |
| 可复用业务模块 | `reusable-modules.md` |
| 宿主、集群、集成 | `hosts-and-runtime.md` |
| AI 与开发者工具链 | `ai-and-tooling.md` |
| ERP / IoT / 应用共性 / 业务域惯用法 | `../06-applications/` |

## 7. 移植筛选原则

1. **纯计算优先**：解析、合并、图算法、表达式、流算子、文档格式、代码索引。
2. **模型优先于运行时**：ORM 模型、xdef/xmeta、DSL schema 是可移植的数据；JDBC/Spring/Quarkus 不是。
3. **先算法后框架**：先把独立算法搬成一个 MoonBit 包并验证，再考虑与服务框架的接缝。
4. **UI 不迁**：AMIS/Flux 渲染层保持 TS；只迁纯逻辑（见 `../04-porting/ts-react-to-moonbit.md`）。
5. **每块有验收**：原项目测试或 golden 数据是移植的验收标准。

## 8. 证据索引

| 主题 | 路径 |
| --- | --- |
| 平台模块分组 | `~/app/nop-entropy/docs-for-ai/01-repo-map/module-groups.md` |
| 平台总览 | `~/app/nop-entropy/docs-for-ai/00-start-here/platform-overview.md` |
| 模型驱动 | `~/app/nop-entropy/docs-for-ai/02-core-guides/model-first-development.md` |
| 服务层 | `~/app/nop-entropy/docs-for-ai/02-core-guides/service-layer.md` |
| ERP 概览 | `~/app/nop-app-erp/README.md` |
| IoT 概览 | `~/app/nop-app-iot/README.md` |
