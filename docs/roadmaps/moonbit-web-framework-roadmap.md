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

- [x] W5 推荐方案总纲：分层架构裁决（HTTP 服务骨架 = async/http 或 moonback；路由 = http_router；数据访问 = postgres.mbt + SqlDesc 投影；GraphQL = 自研 schema→executor；IoC = 显式注册表编译期装配）+ 各层否决理由与后端矩阵（Owner: `05-recommended-architecture.md`；deps: W2,W3,W4）
- [x] W6 示例：最小 HTTP 服务（async/http + http_router：路由/中间件/JSON 响应，native+js 后端验证）（Owner: `examples/web/minimal_http/`；deps: W5）
- [x] W7 示例：postgres CRUD（postgres.mbt client/pgpool 连真实 PostgreSQL：建表/插入/分页查询/事务，SqlDesc 绑定经 Value 出口）（Owner: `examples/web/pg_crud/`；deps: W5）
- [x] W8 示例：fullstack 参考（moonback+rabbita fullstack-moonbit 变体：SSR+hydration，native/wasm 服务分发）（Owner: `examples/web/fullstack_notes/`；deps: W5）

### M3 — GraphQL 原型

- [x] W9 GraphQL schema 子集 parser：type/field/argument/非空/列表语法 → enum AST（手写 RD，复用 eql_subset/enum_vm 基建与测试模式）（Owner: `modules/nop-graphql-schema/`，WI18 起示例副本已删除；deps: W5）
- [x] W10 executor + resolver 绑定：query/mutation 执行模型 + resolver 注册表（IoC 范式：显式注册表编译期装配，承袭 state_machine 谓词注册表）+ postgres resolver 原型（SqlDesc 投影）（Owner: `examples/web/graphql_exec/`；deps: W9,W7）

### M4 — 收口

- [x] W11 横向一致性检查与完成总结：跨文档/跨示例接口与术语一致性、README 索引、遗留事项登记（Owner: `docs/moonbit-guide/08-web-frameworks/` + `docs/logs/`；deps: W6,W7,W8,W10）

## Framework / Platform Reuse

- 语料：`~/ai/moonbit/`（800 仓库本地克隆，`_research/CATALOG.md` 为总目录；禁改）
- porting-difficulties 已交付资产直接复用：`examples/prototypes/value_and_errors`（Value/Dec/错误模型）、`eql_subset`（参数化 SqlDesc/方言）、`ts_query`（分桶聚合/下推）、`state_machine`（谓词注册表 IoC 范式）
- 工具链：`moon check --deny-warn`、`moon test --target all`；原型包 module-less 共根 moon.mod（包级验证口径登记见 07-porting-difficulties/index.md §5）

## Current Baseline

- **HTTP 服务端能力存在**：`moonbitlang/core/async` 提供 `async/http`（客户端与服务端，含 CONNECT 代理）、`async/websocket`、`async/tls`（OpenSSL/Schannel）、`async/socket`——见 `docs/moonbit-guide/03-engineering/async-and-concurrency.md` §1.1 对照表。
- **社区服务端框架**（本地已克隆）：`http-server-mbt`（26.8k 行）、`moonhttp`（26.2k 行，2026-12-21 仍活跃）、`http_router`（高性能路由，1.2k 行轻量）；全栈组合 `moonback`（服务端，6.2k 行）+ `rabbita`（前端框架，108.7k 行）+ `warren` CLI（dev/build，SSR+hydration，服务端可 native 或 wasm 分发——`fullstack-moonbit` todo 示例实证）。
- **数据库驱动存在**：`postgres.mbt`（PostgreSQL client + pgpool 连接池；client/pgpool 支持 `native` 与 classic `wasm` 目标；protocol 包后端无关）；`sqlite3.mbt`。
- **GraphQL 现状（W4 修正后口径）**：W1 取证时的「语料 grep 0 命中、无现成 GraphQL 框架」前提已被 W4 证伪——`~/ai/moonbit/ecosystem/moonbitstack/moongql`（0.12.8，活跃至 2026-12-21）实存，W1 grep 未覆盖 `ecosystem/moonbitstack/` 包名面。W5 三案对比裁决后仍维持自研子集（性质为「有意收窄」：moongql 依赖树 15 包含 standalone async 与 core/async 同名类型冲突、Json resolver 契约塌缩 `VDec` 定点精度、语料内无 live 传输适配）；parser/AST/求值器基建已由 porting-difficulties 原型验证（修正登记见 `docs/moonbit-guide/08-web-frameworks/11-closeout.md` §5）。
- **关键后端约束（实证）**：postgres.mbt README 明示 WasmGC 缺 socket/TLS runtime，live 连接仅 native + classic wasm 可用（与 porting-difficulties WI22/WI10 切分线结论一致）。
- **无运行期反射**：IoC 必须是编译期显式注册表装配（`state_machine` 谓词注册表范式已验证），配置变更 = 重新生成 + 重编译。
- 交付根：本 roadmap 的示例与文档在本仓库交付；执行期按 git 纪律拆独立 worktree。

## Recommended Implementation（结论摘要，W11 定稿）

1. **HTTP 服务骨架**：moonback（官方仓、统一 404/500 边界 + 优雅停机 + TypedKey DI + 中间件声明序链），路由随内建 trie——`http_router` 与 moonback 不可叠加（W2 §6.6 硬约束，其 wasm 可构建性已实测登记）；全栈 SSR 场景 moonback+rabbita（warren 工作流）。后端面 native + classic wasm（js 无服务端、wasm-gc 不可用）。**需要 db 的场景其 HTTP 绑定 deferred**：moonback 绑 core/async，与 postgres.mbt 的 standalone async 构成 dual-scheduler 结构性互斥（W8 §3 同进程不可行实测 + 源码级根因），重开条件三条见 08-fullstack-notes.md §3。
2. **数据访问**：postgres.mbt（pgpool 并发 / client FIFO 单会话），SQL 投影复用 porting-difficulties 参数化 `SqlDesc` + Value 绑定（INV-S6 值不进文本，`?`→`$n` 适配收口于统一适配层）；wasm-gc 目标不做 live 连接（切分线承袭 W3 §4：native=C stub / classic wasm=moonrun 宿主导入 / wasm-gc 不参与编译）；与 moonback 同进程装配不可行（§1 dual-scheduler 修订），standalone-async 侧以独立进程/脚本面使用。
3. **GraphQL**：自研子集——schema parser（W9，手写 RD + enum AST，W4 §2.2 白名单面）→ executor + resolver 显式注册表（W10，`"Type.field"` 键 + duplicate-reject，mutation 每文档一次 `with_transaction`）→ postgres resolver 绑定（SqlDesc 读路径 + 原生参数化写路径）。moongql 复用/混合被 W5 §3 三案对比否决（依赖重量/Value 出口精度/IoC 范式契合三维度结构性胜出，否决理由在案）；不做 federation/subscription（W4 §2.3 排除清单与重开条件维持）。
4. **IoC**：显式注册表编译期装配（无反射约束下唯一已验证范式族）：App 级 moonback `TypedKey` DI、请求级 `Context` userdata、GraphQL resolver 字符串键注册表；配置变更 = 重编译，不做运行期热替换。
5. **wasm-gc 定位**：离线-only（parser/AST/SqlDesc/protocol 编解码离线单测任意后端含 wasm-gc）；live 网络/数据库连接仅 native + classic wasm（切分线见 §2）。

## 验收标准

- 每个 W 的交付物均需：四后端（或明示不支持的后端矩阵）`moon test --target all` 通过、文档含语料证据路径、独立评审 + 独立闭环审计（AGE 流水线同 porting-difficulties-roadmap）。
- W7 必须连真实 PostgreSQL 实例验证（mock 不算数——porting-difficulties WI10 的 mock-only 是已登记缺口，此处补上）。
