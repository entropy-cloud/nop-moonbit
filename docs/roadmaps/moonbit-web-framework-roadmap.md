---
audit-rounds: 0
---

# MoonBit Web/服务框架调研与实现 Roadmap

> 目标：调研 MoonBit 生态的 HTTP/Web/数据库/服务组装现状，确定「GraphQL 服务 + ORM 访问 PostgreSQL + IoC 配置式管理」这类后端服务机制的推荐实现方案，并交付示例实现。
> 来源：用户 2026-12-24 需求（基于 porting-difficulties-roadmap 35/35 收口后的后续方向）。
> 文档根：`docs/moonbit-guide/08-web-frameworks/`（新建）；示例根：`examples/web/`（新建）。
> 证据基线：本地语料 `~/ai/moonbit`（800 仓库已克隆，含 `community/`、`official/`、`_research/CATALOG.md`）。

## Work Item Status

### M1 — 生态调研与选型

- [x] W1 生态能力矩阵：逐一验证 `moonbitlang/core/async`（http/websocket/tls/socket/fs）、`http-server-mbt`、`moonhttp`、`http_router`、`moonback`+`rabbita`+`warren` CLI、`proton`、`otelmoonback`、`postgres.mbt`（client/pgpool）、`sqlite3.mbt` 的 API 形态与可用后端（Owner: `docs/moonbit-guide/08-web-frameworks/01-ecosystem-matrix.md`）
- [x] W2 服务端模型深读：async/http 服务端 handler 形态（请求/响应/中间件抽象）、moonback 的路由与会话模型、warren dev/build 工作流（Owner: `02-server-models.md`；deps: W1）
- [x] W3 数据访问深读：postgres.mbt client（FIFO 单会话）与 pgpool（多会话并发）API、事务/流语义、`wasm-gc 无 socket/TLS runtime` 约束实证（Owner: `03-data-access.md`；deps: W1）
- [x] W4 GraphQL/ORM 现状裁决：生态内无现成 GraphQL 框架（本地语料 grep 0 命中）→ 自研范围裁决（schema parser/executor 分层），ORM 层复用 porting-difficulties 已交付的 SqlDesc/eql_subset/ts_query 成果（Owner: `04-graphql-orm-status.md`；deps: W1）

### M2 — 推荐方案与示例

- [ ] W5 推荐方案总纲：分层架构裁决（HTTP 服务骨架 = async/http 或 moonback；路由 = http_router；数据访问 = postgres.mbt + SqlDesc 投影；GraphQL = 自研 schema→executor；IoC = 显式注册表编译期装配）+ 各层否决理由与后端矩阵（Owner: `05-recommended-architecture.md`；deps: W2,W3,W4）
- [ ] W6 示例：最小 HTTP 服务（async/http + http_router：路由/中间件/JSON 响应，native+js 后端验证）（Owner: `examples/web/minimal_http/`；deps: W5）
- [ ] W7 示例：postgres CRUD（postgres.mbt client/pgpool 连真实 PostgreSQL：建表/插入/分页查询/事务，SqlDesc 绑定经 Value 出口）（Owner: `examples/web/pg_crud/`；deps: W5）
- [ ] W8 示例：fullstack 参考（moonback+rabbita fullstack-moonbit 变体：SSR+hydration，native/wasm 服务分发）（Owner: `examples/web/fullstack_notes/`；deps: W5）

### M3 — GraphQL 原型

- [ ] W9 GraphQL schema 子集 parser：type/field/argument/非空/列表语法 → enum AST（手写 RD，复用 eql_subset/enum_vm 基建与测试模式）（Owner: `examples/web/graphql_schema/`；deps: W5）
- [ ] W10 executor + resolver 绑定：query/mutation 执行模型 + resolver 注册表（IoC 范式：显式注册表编译期装配，承袭 state_machine 谓词注册表）+ postgres resolver 原型（SqlDesc 投影）（Owner: `examples/web/graphql_exec/`；deps: W9,W7）

### M4 — 收口

- [ ] W11 横向一致性检查与完成总结：跨文档/跨示例接口与术语一致性、README 索引、遗留事项登记（Owner: `docs/moonbit-guide/08-web-frameworks/` + `docs/logs/`；deps: W6,W7,W8,W10）

## Framework / Platform Reuse

- 语料：`~/ai/moonbit/`（800 仓库本地克隆，`_research/CATALOG.md` 为总目录；禁改）
- porting-difficulties 已交付资产直接复用：`examples/prototypes/value_and_errors`（Value/Dec/错误模型）、`eql_subset`（参数化 SqlDesc/方言）、`ts_query`（分桶聚合/下推）、`state_machine`（谓词注册表 IoC 范式）
- 工具链：`moon check --deny-warn`、`moon test --target all`；原型包 module-less 共根 moon.mod（包级验证口径登记见 07-porting-difficulties/index.md §5）

## Current Baseline

- **HTTP 服务端能力存在**：`moonbitlang/core/async` 提供 `async/http`（客户端与服务端，含 CONNECT 代理）、`async/websocket`、`async/tls`（OpenSSL/Schannel）、`async/socket`——见 `docs/moonbit-guide/03-engineering/async-and-concurrency.md` §1.1 对照表。
- **社区服务端框架**（本地已克隆）：`http-server-mbt`（26.8k 行）、`moonhttp`（26.2k 行，2026-12-21 仍活跃）、`http_router`（高性能路由，1.2k 行轻量）；全栈组合 `moonback`（服务端，6.2k 行）+ `rabbita`（前端框架，108.7k 行）+ `warren` CLI（dev/build，SSR+hydration，服务端可 native 或 wasm 分发——`fullstack-moonbit` todo 示例实证）。
- **数据库驱动存在**：`postgres.mbt`（PostgreSQL client + pgpool 连接池；client/pgpool 支持 `native` 与 classic `wasm` 目标；protocol 包后端无关）；`sqlite3.mbt`。
- **GraphQL 无现成框架**（语料 grep 0 命中）——需自研，但 parser/AST/求值器基建已由 porting-difficulties 原型验证。
- **关键后端约束（实证）**：postgres.mbt README 明示 WasmGC 缺 socket/TLS runtime，live 连接仅 native + classic wasm 可用（与 porting-difficulties WI22/WI10 切分线结论一致）。
- **无运行期反射**：IoC 必须是编译期显式注册表装配（`state_machine` 谓词注册表范式已验证），配置变更 = 重新生成 + 重编译。
- 交付根：本 roadmap 的示例与文档在本仓库交付；执行期按 git 纪律拆独立 worktree。

## Recommended Implementation（结论摘要，W5 后定稿）

1. **HTTP 服务骨架**：首选 `async/http`（官方、与 socket/tls/websocket 同族）；若需成熟路由/中间件生态再叠 `http_router`；全栈 SSR 场景选 moonback+rabbita（warren 工作流）。
2. **数据访问**：首选 `postgres.mbt`（client 单会话 FIFO / pgpool 并发），SQL 构造复用 porting-difficulties 的参数化 `SqlDesc` + Value 绑定（防注入）；wasm-gc 目标不做 live 连接（切分线承袭）。
3. **GraphQL**：自研三件套——schema parser（RD，复用 parser 基建）→ executor（resolver 显式注册表）→ 与 postgres resolver 绑定；不做 federation/subscription（超出首期）。
4. **IoC**：显式注册表编译期装配（数据驱动模型表 + trait 分派），配置变更走「离线生成器 + 重编译」，不做运行期热替换。

## 验收标准

- 每个 W 的交付物均需：四后端（或明示不支持的后端矩阵）`moon test --target all` 通过、文档含语料证据路径、独立评审 + 独立闭环审计（AGE 流水线同 porting-difficulties-roadmap）。
- W7 必须连真实 PostgreSQL 实例验证（mock 不算数——porting-difficulties WI10 的 mock-only 是已登记缺口，此处补上）。
