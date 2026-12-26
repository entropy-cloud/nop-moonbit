# 08-web-frameworks 索引

> MoonBit Web/服务框架调研与实现文档集的唯一入口。目标：为「GraphQL 服务 + ORM 访问 PostgreSQL + IoC 配置式管理」类后端服务机制沉淀生态调研、推荐方案与示例实现。
> 配套 roadmap：[docs/roadmaps/moonbit-web-framework-roadmap.md](../../roadmaps/moonbit-web-framework-roadmap.md)（11 个 WI，M1–M4）。
> 证据基线：本地语料 `~/ai/moonbit/`（只读；实际子根为 `~/ai/moonbit/official/`、`~/ai/moonbit/community/`、`~/ai/moonbit/ecosystem/`，总目录 `~/ai/moonbit/_research/CATALOG.md`）。文中所有 `~/ai/moonbit/<路径>` 均为相对该语料根的路径。

## 0. 60 秒用法

- 新会话冷启动：读本文件 + roadmap，即可知道每个 WI 的交付物路径与当前状态。
- 想看生态现状（哪个库能用、什么后端可用）：读 [01-ecosystem-matrix.md](01-ecosystem-matrix.md)。
- 领到某个 WI：查 §3「全量 WI→交付物映射」找到 Owner 路径。
- 状态只在本文件与各文档中更新；实现先验收，roadmap 勾选由 coordinator 侧流程在验收后执行（accept-then-tick）。

## 1. 状态图例

| 图标 | 含义 |
| --- | --- |
| ⏳ 计划中 | WI 已入 roadmap，文档未开始 |
| 🚧 调研中 | 证据收集/调研落盘中 |
| ✅ 已交付 | 交付物已落盘且验证通过（验收勾选以 roadmap 为准） |

证据等级（沿用 [docs/moonbit-guide/index.md](../index.md) 惯例）：`[V]` 本仓库/语料实测 · `[S]` 官方文档/源码直接支持 · `[U]` 未验证（推断、待确认）。

## 2. 标签约定

roadmap 行标签 `W<n>` ↔ 本台账（plan `work-item` key）规范形 `M<section>-WI<n>`，如 W11 ↔ M4-WI11。下表「WI」列使用 roadmap 标签 `W<n>`。

## 3. 全量 WI→交付物映射（M1–M4，11 个 WI）

| WI | 里程碑 | 交付物 | Owner 路径 | 依赖 | 状态 |
| --- | --- | --- | --- | --- | --- |
| W1 | M1 | 生态能力矩阵（10+ 目标项目 × API 形态 × 后端可用性 × 活跃度） | [01-ecosystem-matrix.md](01-ecosystem-matrix.md) | — | ✅ 已交付 |
| W2 | M1 | 服务端模型深读（async/http handler、moonback 路由/会话、warren 工作流） | [02-server-models.md](02-server-models.md) | W1 | ✅ 已交付 |
| W3 | M1 | 数据访问深读（postgres.mbt client/pgpool、事务/流语义、wasm-gc 约束实证） | [03-data-access.md](03-data-access.md) | W1 | ✅ 已交付 |
| W4 | M1 | GraphQL/ORM 现状裁决（自研范围 + ORM 复用面；含候选 moongql 实证） | [04-graphql-orm-status.md](04-graphql-orm-status.md) | W1 | ✅ 已交付 |
| W5 | M2 | 推荐方案总纲（分层架构裁决 + 否决理由 + 后端矩阵） | [05-recommended-architecture.md](05-recommended-architecture.md) | W2, W3, W4 | ✅ 已交付 |
| W6 | M2 | 示例：最小 HTTP 服务（moonback 骨架 + 3 路由 + 日志/404 中间件；http_router wasm 实测） | [06-minimal-http.md](06-minimal-http.md) | W5 | ✅ 已交付 |
| W7 | M2 | 示例：postgres CRUD（连真实 PostgreSQL） | [07-pg-crud.md](07-pg-crud.md) | W5 | ✅ 已交付 |
| W8 | M2 | 示例：fullstack 参考（moonback+rabbita 变体） | [08-fullstack-notes.md](08-fullstack-notes.md) | W5 | ✅ 已交付 |
| W9 | M3 | GraphQL schema 子集 parser | [09-graphql-schema.md](09-graphql-schema.md) | W5 | ✅ 已交付 |
| W10 | M3 | executor + resolver 绑定（IoC 显式注册表） | [10-graphql-exec.md](10-graphql-exec.md)（`examples/web/graphql_exec/`） | W9, W7 | ✅ 已交付 |
| W11 | M4 | 横向一致性检查与完成总结 | [11-closeout.md](11-closeout.md)（完成快照）+ `docs/logs/` | W6, W7, W8, W10 | ✅ 已交付 |

计数核对：11 行（M1×4、M2×4、M3×2、M4×1），与 roadmap 一一对应。尚未落盘的文档路径以代码路径占位、不加 markdown 链接，避免悬空引用；落盘时改为实链。

## 4. 复用资产指针

- porting-difficulties 已交付资产（本仓库 `examples/prototypes/`）：`value_and_errors`（Value/Dec/错误模型）、`eql_subset`（参数化 SqlDesc/SQL 方言）、`ts_query`（分桶聚合/查询下推）、`state_machine`（谓词注册表 IoC 范式）。索引见 [docs/moonbit-guide/07-porting-difficulties/index.md](../07-porting-difficulties/index.md) §3 WI26–WI32。
- 关键约束切分线（承袭 porting-difficulties WI9/WI10/WI22）：wasm-gc 无 socket/TLS runtime → 网络与 live 数据库连接只做 native + classic wasm；wasm-gc/js 后端不做 live 连接（矩阵 [01-ecosystem-matrix.md](01-ecosystem-matrix.md) §2/§3 已按项目实证）。
- IoC 范式：无运行期反射 → 显式注册表编译期装配（`state_machine` 谓词注册表已验证，见 roadmap Current Baseline）。
