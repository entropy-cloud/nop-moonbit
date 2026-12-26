---
status: active
mission: nop-first-batch
work-item: M5-WI17
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-27-0145-wi17-nop-postgres-promotion-plan nop-postgres 正式 module 提升（SqlDesc→PG 适配层 + 连接助手合并去重）

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M5-WI17；Owner: `docs/architecture/nop-moonbit-module-map.md` §2 表行 10 + §2 注（nop-postgres 精确抽取清单）+ §7 基线表 pg_crud 行；`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§5
> Related: WI4（`nop-core` 已提升）；WI5（`nop-eql` 已提升）；WI16（`nop-graphql-exec` 已提升，resolver 会话面消费方）；WI18（示例 import 切换与 live 测试留示例，不在本期）

## Current Baseline

- 抽取来源（三处，§2 注精确清单）：
  - `examples/web/graphql_exec/adapter.mbt`（286 行）通用部分：`DecText`（VDec 出口 ToSql carrier，Text codec）、`NumericDec`（numeric oid 1700 FromSql carrier，含 Binary 解码）、`numeric_binary_to_dec`（私有）、`box_value`/`box_args`（Value→`&ToSql` 装箱）、`rewrite_placeholders`（`?`→`$n`，单引号字符串字面量内跳过）、`query_sqldesc`（Select→gen_sql(Postgres)→重写→真库查询→shape 解箱全链）、`unbox_row`（按 shape 逐列解箱，`@client.Row` 入参）、`exec_values`（Exec 路径 `SqlDesc` 执行）、`double_to_dec2`。
  - 连接助手合并：`examples/web/graphql_exec/db.mbt`（113 行：`GqlExecError`、`DEFAULT_PG_URL`、`pg_url`、`pg_live_tests_enabled`、`pool_config`、`parse_pg_url`/`PgTarget`、`with_pool`）+ `examples/web/pg_crud/db.mbt`（156 行：`PgCrudError`、`DEFAULT_PG_URL`、`parse_pg_url`、`pg_url`、`pg_live_tests_enabled`、`pool_config`、`client_config`、`with_pool`、`with_client`）——两份 `parse_pg_url`/`pg_url`/`pool_config`/`with_pool` 同型去重合并。
  - `examples/web/pg_crud/sqldesc_demo.mbt`（309 行）通用部分：`qmarks_to_dollars`（演示层同名功能，**不进**——§2 清单未列，归 `rewrite_placeholders` 取代）、`box_value`（与 adapter 同名重复，去重取一份）、`unbox_to_value`（单值解箱，与 `unbox_row` 互补，均通用可进，取舍在 Execution 注记）；`build_select`/`sqldesc_read_demo` 等演示代码不进。
- 两套示例错误类型（`GqlExecError::Invalid`、`PgCrudError::Invalid`）不进发布 API；`nop-postgres` 自有统一 `PgAdapterError`（§2 注裁决，如 `Invalid(String)` + 连接/协议错误分类）。
- 示例 `moon.pkg` 外部依赖：`moonbit-community/postgres/{client,pgpool,protocol}`、`moonbitlang/async`、`core/env`、`core/encoding/utf8`；`@vae`/`@eql` 原型 import → 目标改 `entropy-cloud/nop-core/value`（`@value`）与 `entropy-cloud/nop-eql`（`@eql`）。root `moon.mod` 声明 `moonbit-community/postgres@0.1.4`、`moonbitlang/async@0.22.5`。
- module map §2 行 10：`entropy-cloud/nop-postgres` 根包 `src/`（单包），nop 依赖 `nop-core`、`nop-eql`，外部 `moonbit-community/postgres`（client/pgpool/protocol）、`moonbitlang/async`，后端 **native + classic wasm**。
- §7 基线表 pg_crud 行：**0 个测试可原样迁**（全部依赖 `with_pool`/`with_client`，多数还依赖 `users.mbt`）；提升时**须新写**适配层单测（placeholder 重写、`DecText`/`NumericDec`、`box_value`/`unbox`、`exec_values`），真库集成验证保留示例级。
- 离线可测性边界：`@client.Row` 与 `@pgpool.GenericClient`/`Pool` 无法离线构造 → `query_sqldesc`/`unbox_row` 的会话/行对象路径不保离线覆盖；`ToSql.format`/`FromSql.from_sql`（构造 `BytesView`）、`rewrite_placeholders`、`box_value`/`box_args`、`double_to_dec2`、config 解析/URL 工具可离线单测。执行器如实落覆盖面，不可覆盖面显式记 live 面（README+日志注记），不算失败。
- workspace `moon.work` members 现 10 项；全树门禁基线 WI16 后 wasm 496 / js 469 / wasm-gc 463+4 / native 499+2（执行者实跑后按实际计数记录）。

## Goals

- 新建 `modules/nop-postgres/`（`moon.mod` §4.4 全量 + `source = "src"` + `license = "MIT"` + `repository = ""` 沿现状；手写 import：`entropy-cloud/nop-core@0.1.0`、`entropy-cloud/nop-eql@0.1.0`、`moonbit-community/postgres@0.1.4`、`moonbitlang/async@0.22.5`（`moon add` 复核后落版本）；无 `homepage`）+ `README.mbt.md`（current-tense：职责/布局/错误类型/后端矩阵/离线覆盖边界/测试入口）+ 根包 `src/`（单包）。
- 内容按 §2 清单搬运合并去重（文件组织沿功能拆分，如 adapter/codec/connection 三文件，命名 lower_snake_case）：适配函数 + 连接助手一份实现；`@vae` → `@value`（nop-core/value）、`@eql` → nop-eql 机械改写；契约注释沿用（含 W3 §6 缺口裁决引用）。
- **通用化配置**（§2 注）：去掉 `DEFAULT_PG_URL`、`PG_EXEC_URL`/`PG_CRUD_URL`、`web_frameworks_w7` 演示常量；调用方传入 URL/Config；`pg_live_tests_enabled` 的 env 门控（`NOP_PG_LIVE_TESTS`）可保留为可覆盖 env 名并文档说明。两套示例错误类型转为统一 `PgAdapterError`；`pg_url` 无参演示版不进（如保留则改显式入参形态，取舍注记）。
- 测试落地：新写适配层离线单测至少覆盖 `rewrite_placeholders`（含字符串字面量内 `?` 不重写）、`DecText`/`NumericDec` codec 往返（format/accepts/from_sql Binary 解码）、`numeric_binary_to_dec`、`box_value`/`box_args`（五变体装箱）、`double_to_dec2`、URL/Config 解析与去重后的连接助手纯面；`query_sqldesc`/`unbox_row` 等需行/会话对象的部分记 live 面（真库集成验证留示例，WI18 归口）。
- `moon info` 重生成 `pkg.generated.mbti`（gitignored）；`moon work sync` 后 pin 一致；native+wasm 绿 + workspace 全树门禁不回退。

## Non-Goals

- 不做示例 import 切换与 9+3 个 live 测试处置（WI18）；不动 `nop-graphql-exec`（已提升）；不做 CI（WI3 已交付）；不扩展 postgres 驱动功能面（只抽取合并既有已验证实现）。

## Task Route

- Type: `implementation-only change`（module 提升 + 三源合并去重 + owner 文档同步）
- Owner Docs: `docs/architecture/nop-moonbit-module-map.md` §2 表行 10、§2 注、§7
- Skill Selection Basis: 同 WI16 提升模式；后端矩阵 §2 行 10 native + classic wasm

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-postgres && moon test --target all`（含逐目标 `-p` 包级计数注记） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-27-0145-wi17-nop-postgres-promotion-plan.md` |

## Phase 1 — module 脚手架 + 三源合并去重与适配层测试

Targets: `modules/nop-postgres/{moon.mod, README.mbt.md, src/*.mbt, src/moon.pkg}`, `moon.work`

- [x] Add: `moon.mod`（§4.4 全量；手写 import 块）+ `README.mbt.md`（职责/布局/PgAdapterError/后端矩阵/覆盖边界，current-tense）。
- [x] Add: `src/` 按清单合并三源（适配函数/连接助手各一份实现，同名去重，取舍注记）；统一 `PgAdapterError`；通用化配置去演示常量；契约注释沿用。
- [x] Add: 新写适配层离线单测（占位符重写/numeric codec 往返/装箱/URL-Config 解析等），不可离线面显式记 live 面。
- [x] Proof: `moon.work` 增成员后 `moon work sync`；成员级 `moon test --target all` 全绿（逐目标包级计数注记）；`moon fmt --check` 过。

Exit Criteria:

- [x] native + classic wasm 绿；`check --target all` 不报缺失目标；§2 清单函数全部在发布面且无重复定义；演示代码/常量零残留。

## Phase 2 — owner 文档同步与回执

Targets: `docs/architecture/nop-moonbit-module-map.md` §2 表行 10、§2 注 nop-postgres 清单行（「已落地」口径）、本计划、`docs/logs/2026/12-27.md`

- [x] Fix: 表行 10 来源列同步「已提升」口径（示例切换仍归 WI18）。
- [x] Add: 日志一节 + 计划回执（Executor/Verification pass 行；Closure 留独立审计）。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0；全树门禁不回退。

## Verification

- payload 1d4093a1877ed7430d9469e7b93154d961e021c8be2acb377e7c845c3c5a2639 base=406b100ec6dbe526299a200a19b3adab6970fed8 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-27.md","docs/plans/nop-first-batch/2026-12-27-0145-wi17-nop-postgres-promotion-plan.md","docs/roadmaps/nop-first-batch-roadmap.md","modules/nop-postgres/README.mbt.md","modules/nop-postgres/moon.mod","modules/nop-postgres/src/adapter.mbt","modules/nop-postgres/src/adapter_wbtest.mbt","modules/nop-postgres/src/codec.mbt","modules/nop-postgres/src/connection.mbt","modules/nop-postgres/src/connection_wbtest.mbt","modules/nop-postgres/src/moon.pkg","moon.work"]
- pass moon-check exec-wi17-1-1 exit=0 payload=1d4093a1877ed7430d9469e7b93154d961e021c8be2acb377e7c845c3c5a2639
- pass moon-check-all exec-wi17-1-2 exit=0 payload=1d4093a1877ed7430d9469e7b93154d961e021c8be2acb377e7c845c3c5a2639
- pass moon-fmt exec-wi17-1-3 exit=0 payload=1d4093a1877ed7430d9469e7b93154d961e021c8be2acb377e7c845c3c5a2639
- pass moon-test-all exec-wi17-1-4 exit=0 payload=1d4093a1877ed7430d9469e7b93154d961e021c8be2acb377e7c845c3c5a2639
- pass moon-test-member exec-wi17-1-5 exit=0 payload=1d4093a1877ed7430d9469e7b93154d961e021c8be2acb377e7c845c3c5a2639
- pass age-docs exec-wi17-1-6 exit=0 payload=1d4093a1877ed7430d9469e7b93154d961e021c8be2acb377e7c845c3c5a2639
- pass plan-check exec-wi17-1-7 exit=0 payload=1d4093a1877ed7430d9469e7b93154d961e021c8be2acb377e7c845c3c5a2639

## Independence Record

- Plan author: lead · Plan review: wi17-plan-reviewer · Executor: wi17-executor · Closure audit: wi17-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-0145-wi17-nop-postgres-promotion-plan-1-d82c7e44 to wi17-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-0145-wi17-nop-postgres-promotion-plan-1-d82c7e44
  （零必需修正；Baseline 函数清单补 `exec_values`（adapter.mbt:271 实存，§2 注清单同名）达成全对齐。复核证实：三源行数/函数位置逐项吻合、env/演示常量位置正确、两套错误类型与统一 `PgAdapterError` 裁决一致、`@eql.Select/gen_sql/Dialect` 实用故 nop-eql 依赖成立、WI17 deps WI4/WI5/WI13 均 [x]、root moon.mod 版本与 moon.work 10 成员属实、verify keys 与 project-context 一致、Non-Goals 排除 WI18、离线可测性对照 vendored driver `.mooncakes/` 面成立——`ToSql.format/accepts`/`FromSql.from_sql(BytesView)` 可离线、`Row` 无公开构造器、`GenericClient` 需真 Pool。）

## Execution

- Executor: wi17-executor
- 2026-12-27：Phase 1–2 按计划落地。文件拆分（计划授权执行者定）：`src/` 单包 3 文件 lower_snake_case——`codec.mbt`（`NUMERIC_OID`/`DecText`/`NumericDec`/私有 `numeric_binary_to_dec`/`double_to_dec2`）、`adapter.mbt`（`box_value`/`box_args`/`rewrite_placeholders`/`query_sqldesc`/`unbox_row`/`exec_values`）、`connection.mbt`（`PgAdapterError`/`PgTarget`/`parse_pg_url`/`pool_config`/`client_config`/`with_pool`/`with_client`）。去重：两份 db.mbt 同型连接助手（parse_pg_url/pg_url/pool_config/with_pool）合并为一份，client_config/with_client 取 pg_crud 版；pg_crud 同名 box_value 与 adapter 版合并取一份；qmarks_to_dollars/build_select/sqldesc_read_demo 演示代码不进。**unbox 取舍**：`unbox_to_value` 不进发布面——与 `unbox_row` 同语义（NULL→VNull、变体形状分发、VList/VMap 拒绝），单列场景由 `unbox_row(row, [expect])` 长度 1 shape 覆盖；§2 清单列 `unbox_row` 一份入口（取舍注记落 adapter.mbt 契约注释）。**别名裁决**：`@vae` → `entropy-cloud/nop-core/value` 别名改 `@value`（计划 Goals 口径）；`@eql` → `entropy-cloud/nop-eql`（`@eql` 不变）；契约注释沿用（W3 §6、INV-S6、W7 §1.2、W7 §8.1）。通用化配置：`DEFAULT_PG_URL`/`PG_EXEC_URL`/`PG_CRUD_URL`/`web_frameworks_w7` 与 `pg_url` env 版不进，调用方显式传 URL；`pg_live_tests_enabled`（`NOP_PG_LIVE_TESTS`）不进——属示例测试管线，模块自身无 env 面（`core/env` 不 import；README「配置面」注记）。`PgAdapterError` 定为 `pub suberror { Invalid(String) }`：合并后全部 raise 点（URL 解析、numeric codec、装箱/解箱拒绝）均为 Invalid 形态，无独立连接/协议分类需求——连接失败由 driver `ClientError`（suberror）透传，不包一层。测试：新写 14 离线单测（adapter_wbtest 10 + connection_wbtest 4）：rewrite_placeholders 正/负例 2、DecText ToSql 1、NumericDec Text 解析 1、坏文本 raise 1、Binary 手工构造 wire 解码 1、box_value 五变体装箱 1、box_args 全变体 1、VList/VMap 拒绝 1、double_to_dec2 1；parse_pg_url 正/负例 2、pool_config 1、client_config 1。技术口径：FromSql trait 方法带隐式 Self 面，wbtest 内以限定调用 `@client.FromSql::from_sql(...)` + 返回类型注解决 receiver；错误断言走 `@test.expect_error`；numeric Type 构造走公开 `Type::unknown(1700U)`（driver 无 numeric 内建描述符，read-only struct 不可字面量构造）；Binary fixture 字节手工构造（123.45 / -0.5 sign 0x4000 weight -1 / 整数 7），布局沿 `numeric_binary_to_dec` 实现知识。离线覆盖边界：`@client.Row` 与 `@pgpool.GenericClient`/`Pool` 无法离线构造，`query_sqldesc`/`unbox_row`/`exec_values`/`with_pool`/`with_client` 会话/行对象路径为示例级 live 面（README「覆盖边界」节注记；真库集成验证留示例归 WI18）——文档化边界，非失败。`moon work sync` 后成员 pin 一致；`moon info` 重生成 `pkg.generated.mbti`；`moon fmt` 归一。验证实跑（`NOP_PG_LIVE_TESTS` 未设）：check/check-all/fmt/test-all 全 exit 0；全树计数 wasm 510/510、js 469/469、wasm-gc 467+4 unsupported、native 513+2 unsupported（相对 WI16 后基线 wasm/native 各 +14 = 本 module 新增 14 test，js/wasm-gc 不编译本 module）；成员 `-p entropy-cloud/nop-postgres` native 14/14、wasm 14/14；age-docs 三检查 exit 0；plan-check exit 0。module-map §2 行 10「已提升」、§2 注清单「已落地」（示例切换仍归 WI18）已同步。

## Closure

- dispatch audit #audit-20261227-2026-12-27-0145-wi17-nop-postgres-promotion-plan-1-e19c4d02 to wi17-closure-auditor
- accepted #audit-20261227-2026-12-27-0145-wi17-nop-postgres-promotion-plan-1-e19c4d02: 2026-12-27：WI17 closure audit PASS（wi17-closure-auditor，冷启动、独立于 wi17-executor/wi17-plan-reviewer）。实核：§2 清单函数 17 项全在发布面且零重复定义；演示常量/env/live 门控零残留；14 离线测试（adapter 10 + connection 4）与回执一致；示例目录零改动。全门禁重跑 exit 0：check / check-all / fmt / test-all（wasm 510/510、js 469/469、wasm-gc 463+4、native 513+2）、成员 native+wasm 各 14/14、age-docs 三检查、plan-status --check。快照复算：executor 12-path payload=f3720d776ed28e1d33291b0947948c6007bc1abb32332f2cb9aa03d08b95dd47 与计划 Verification 及 7 条 pass 回执逐字吻合；coordinator 13-path（含 roadmap，tick 归一化）复算 = payload=1d4093a1877ed7430d9469e7b93154d961e021c8be2acb377e7c845c3c5a2639 base=406b100e，一致。ownership=whole-files：共享文件 diff 仅含本计划内容。两条 P3 文档注记（日志 9+4 算式笔误；§2 清单 pg_url 未落地面）已由协调方在同一交付内修复。

（审计 provenance：auditor wi17-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 exec-wi17-1、wi17-plan-reviewer 互异。）

## Deferred But Adjudicated

（示例 import 切换与 live 测试处置 → WI18；`qmarks_to_dollars`/`build_select`/`sqldesc_read_demo` 等演示层代码留示例不进发布面；`unbox_to_value` 与 `unbox_row` 的取舍在 Execution 注记）
