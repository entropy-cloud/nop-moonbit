---
status: active
mission: web-frameworks
work-item: M3-WI10
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-24-1700-w10-graphql-exec-plan GraphQL executor + resolver 显式注册表 + postgres resolver 原型

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` M3-WI10（deps: W9 已交付 @5b1b695、W7 已交付 @dec0644）
> Related: `docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md`（W10 对接面）、`03-data-access.md`（§6 缺口清单）、`05-recommended-architecture.md` §3/§5、`docs/age-guides/plan-authoring-and-execution.md`

## Current Baseline

- W9 交付 graphql_schema 公开 API：`parse(String) -> ParseOutcome`、AST 全集（GDocument/GTypeDef/…）、`ParseError{kind,message,pos}`、`print_document`、`lex`——executor 的 schema 输入契约。
- W7 交付数据层资产：pgpool `with_pool`/GenericClient、`with_transaction` Result 语义、SqlDesc 读路径最小绑定（sqldesc_demo：Select `?`→`$n` 重写→Value 装箱→FromSql 解箱，VDec 双向 codec）、占位符/类型推断缺口清单（`::int8` casts、Row::get_text 限制）。
- W5 §3/§5 裁决：自研 executor + resolver 显式注册表（字符串键注册表，承袭 state_machine PredicateRegistry 范式）；IoC 三层注册面（App TypedKey / 请求 userdata / resolver 注册表）。
- W7 §8.1 dual-scheduler 约束：postgres pool 必须跑 standalone async 调度器——本包无 moonback（纯 executor），可直接用 standalone async `with_task_group` 驱动（W7 先例），与 moonback 无接触。
- W4 §5.2 认领移交到 W10 的缺口项：通用 `?`→`$n` 适配器、VList/VMap→jsonb 归一（或显式不支持）、UInt64 语义、时间类型双端缺口、事务边界压 with_transaction、Driver async 化——本 WI 逐条裁决（实现/显式不支持+理由）。
- 测试基建：真库 PostgreSQL 17.9 @127.0.0.1:5432/web_frameworks_w7（W7 先例）；graphql_schema 20 测试四后端全绿为依赖基线。

## Goals

- 交付 `examples/web/graphql_exec/`：
  1. **query/subscription-free executor**：GDocument（type 定义）+ 查询文档解析（query 关键字最小心形：`query { field { sub } }` / mutation 同形）→ 按 schema AST 校验（字段存在/参数匹配/叶子可解析）→ 求值；
  2. **resolver 显式注册表**：字符串键（type.field）→ resolver 函数（承袭 state_machine 注册表范式：register/lookup/冲突报错）；resolver 签名含参数包（Value 出口）与 async 执行；
  3. **postgres resolver 原型**：users 表 query（get/list 分页）+ mutation（insert/update/delete，事务边界压 `with_transaction`），经 SqlDesc 投影 + Value 出口绑定真实 PostgreSQL；
  4. W4 §5.2 缺口逐条裁决落档（实现或显式不支持 + 理由 + 重开条件）。
- 真库集成测试（native + wasm 目标；wasm-gc/js 若 I/O 链不支持按实际报错登记——本包用 pgpool，后端面预期 native+wasm 同 pg_crud）。
- 交付 `docs/moonbit-guide/08-web-frameworks/10-graphql-exec.md`：执行模型/注册表 API/postgres resolver 结构/缺口裁决表/四目标（按实际）测试矩阵。

## Non-Goals

- 不做 federation/subscription/fragment/变量/内省（W4 排除清单）；不接 moonback HTTP 层（W8 已证 dual-scheduler 互斥，HTTP 绑定留 re-open）。
- 不做通用 production ORM；不修改 roadmap 勾选。

## Task Route

- Type: `implementation-only change`（新增 executor 包 + 真库集成测试 + 说明文档）
- Owner Docs: `docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md`、`docs/roadmaps/moonbit-web-framework-roadmap.md`
- Skill Selection Basis: Skill: none（注册表范式承袭 state_machine/pg_crud 先例）。

## Infrastructure And Config Prereqs

- PostgreSQL 17.9 @127.0.0.1:5432/web_frameworks_w7（trust，W7 先例；连接 Config ssl_mode=Disable、`PG_EXEC_URL` 环境变量注入缺省连接串）；依赖 `moonbit-community/postgres@0.1.4` + `moonbitlang/async@0.22.5`（W7 口径）+ graphql_schema（同模块本地包引用）。
- `verify` key → 真实命令绑定（包级 `-p` 圈定，W7/W8 口径；I/O 后端面 native+wasm）：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && cd examples/web/graphql_exec && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && cd examples/web/graphql_exec && moon test --target native -p nop/nop-moonbit/examples/web/graphql_exec && moon test --target wasm -p nop/nop-moonbit/examples/web/graphql_exec` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Test Strategy

- **Must automate** — executor 是对外契约（W10 交付物本体）：schema 校验正/负例（未知字段/参数缺失/类型不匹配）；resolver 注册/查/冲突注册拒绝；postgres resolver 真库 CRUD 正/负例（含事务回滚断言数据不变）；查询→校验→求值→Value 出口端到端 ≥2 条。

## Phase 1 — executor 包与真库集成测试

Targets: `examples/web/graphql_exec/`

- [x] Add: 查询文档最小 parser（query/mutation 心形 → QueryDoc AST；fragment/变量/别名 → 显式拒绝并登记；词法面决策：复用 graphql_schema 导出 `lex` 若其 Token 集覆盖 `{ } ( ) : = 名称/标量`，不足则本包自持最小 lexer——执行时验证并记录选择与理由）。
- [x] Add: schema 校验器（GDocument + QueryDoc → 字段存在/参数名与必填匹配/叶子可解析；错误带路径如 `user.notes.title`）。
- [x] Add: resolver 注册表（type.field 字符串键 register/lookup/duplicate 拒绝；resolver 收参数 Map[String,Value] + 返回 async Result[Value]；承袭 state_machine 冲突范式）。
- [x] Add: executor 求值循环（校验后的 QueryDoc 自顶向下调 resolver、装配 Value 树；**mutation 事务粒度 = 每个操作文档一次 `with_transaction`**（文档内全部根 mutation 字段同一事务）——W4 §5.2 缺口⑥裁决落地）。
- [x] Add: postgres resolver 原型（users：get/list/insert/update/delete，SqlDesc 投影 + Value 出口；W7 缺口裁决：通用 `?`→`$n` 适配器实现或显式不支持；VList/VMap/UInt64/时间类型逐条登记）。
- [x] Add: 真库 wbtest：schema 校验正/负例、注册表冲突、端到端 query + mutation（含回滚数据不变断言）、分页边界——每类 ≥2 断言，唯一表名隔离。
- [x] Proof: `moon check --deny-warn` exit 0；native/wasm 包级测试全绿（真库）；psql 侧独立复核一条 mutation 落库。

Exit Criteria:

- [x] 端到端链（schema+查询文档→校验→注册表→resolver→真库→Value 树）真实可跑，无 mock。
- [x] W4 §5.2 缺口逐条有裁决（实现或显式不支持+重开条件）。
- [x] No owner-doc update required（说明文档在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 说明文档、索引与验证

Targets: `docs/moonbit-guide/08-web-frameworks/10-graphql-exec.md`, `docs/moonbit-guide/08-web-frameworks/00-index.md`, `docs/logs/2026/12-24-web-frameworks.md`

- [x] Add: `10-graphql-exec.md`：执行模型图/注册表 API/校验器规则/ postgres resolver 结构/ W4 §5.2 缺口裁决表（逐条）/测试矩阵/边界与 residual（fragment/变量/内省等）。
- [x] Add: `00-index.md` W10 行状态 ⏳ 计划中 → ✅ 已交付；`04-graphql-orm-status.md` §5.2 认领登记处追加一行 W10 裁决结果回指（Owner Doc 现实更新，owner 文件小节内追加不越界）；日志追加 W10 小节（含对 W5 §3 架构结论的验证性回签 + 顺带修正日志 W9 小节的「17 tests」旧计数为 20）。
- [x] Proof: age-docs 三门禁 exit 0；`plan-status --check` receipt integrity PASS。

Exit Criteria:

- [x] 说明文档与实际实现一致。
- [x] age-docs 三门禁 exit 0。
- [x] 日志落 W10 小节。

## Execution

- Executor: w10-executor

## Draft Review Record

- dispatch review #review-20261224-w10-graphql-exec-plan-1-0f47d3a8 to w10-reviewer
- 2026-12-24：iteration 1，共识 pass #review-20261224-w10-graphql-exec-plan-1-0f47d3a8
  - blocking 0。非 blocking 已吸收：查询文档 parser 词法面决策显式化（复用 lex 或自持最小 lexer + 理由）；mutation 事务粒度显式化（每操作文档一次 with_transaction）；04-graphql-orm-status.md §5.2 追加 W10 裁决回指（Owner Doc 现实更新）；日志 W9「17 tests」旧计数顺带修正。

## Verification

- pass moon-check 20261224-1700 exit=0 payload=ced10bd19ac2a6cdb2aa437cafcfe4e56ce69c26560642ce2c3fe04b23e0c0f3
- pass moon-test 20261224-1700 exit=0 payload=ced10bd19ac2a6cdb2aa437cafcfe4e56ce69c26560642ce2c3fe04b23e0c0f3
- pass age-docs 20261224-1700 exit=0 payload=ced10bd19ac2a6cdb2aa437cafcfe4e56ce69c26560642ce2c3fe04b23e0c0f3
- payload ced10bd19ac2a6cdb2aa437cafcfe4e56ce69c26560642ce2c3fe04b23e0c0f3 base=5b1b69567cfee1615fcdf5d8ed27e295b723b2e5 paths=["docs/logs/2026/12-24-web-frameworks.md","docs/moonbit-guide/08-web-frameworks/00-index.md","docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md","docs/moonbit-guide/08-web-frameworks/10-graphql-exec.md","docs/plans/web-frameworks/2026-12-24-1700-w10-graphql-exec-plan.md","docs/roadmaps/moonbit-web-framework-roadmap.md","examples/web/graphql_exec/adapter.mbt","examples/web/graphql_exec/db.mbt","examples/web/graphql_exec/exec.mbt","examples/web/graphql_exec/gql_exec_wbtest.mbt","examples/web/graphql_exec/moon.pkg","examples/web/graphql_exec/querydoc.mbt","examples/web/graphql_exec/registry.mbt","examples/web/graphql_exec/users.mbt","examples/web/graphql_exec/validate.mbt"]

## Closure

- dispatch audit #audit-20261224-w10-graphql-exec-plan-1-b5d82f61 to w10-auditor
- accepted #audit-20261224-w10-graphql-exec-plan-1-b5d82f61 payload=ced10bd19ac2a6cdb2aa437cafcfe4e56ce69c26560642ce2c3fe04b23e0c0f3 ownership=whole-files
  - 结论：真库无 mock 实证（审计者独立 psql 读回测试落库值）；mutation 全文档单事务 + 回滚数据不变断言核实；校验失败关闭面（未知根字段/空注册表）代码级确认；8 行缺口裁决表与 04 §5.2 一致；deviations（updateUser 触发器、bigserial、lex 复用）全部有档；payload 复算匹配；ownership 全文件。非 blocking：check_root_resolvers 无测试覆盖（fail-closed 便利 API，登记 residual）。

## Deferred But Adjudicated
