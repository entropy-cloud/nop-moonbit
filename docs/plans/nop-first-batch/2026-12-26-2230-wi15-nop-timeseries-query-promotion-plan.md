---
status: active
mission: nop-first-batch
work-item: M4-WI15
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-26-2230-wi15-nop-timeseries-query-promotion-plan nop-timeseries-query 正式 module 提升（SqlDesc/Value 统一 + 时序查询模型）

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M4-WI15；Owner: `docs/architecture/nop-moonbit-module-map.md` §2 表行 6 + §2 注（SqlDesc 统一）；`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§5
> Related: WI4（`entropy-cloud/nop-core` 已提升，`Value` 谱系）；WI5（`entropy-cloud/nop-eql` 已提升，`SqlDesc.values : Array[@vae.Value]`）；WI18（示例/原型 import 切换与原型移除，不在本期）

## Current Baseline

- 来源原型 `examples/prototypes/ts_query/`：单包 6 文件 896 行（model 95 / contract 343 / bucket 257 / pushdown 104 / latest 41 / queue 56），9 个 test 块（bucket 1 + contract 8）；`moon.pkg` 为空 import（1 字节，零 nop 依赖）。
- 原型自持第二套值/描述模型：`model.mbt` 定义 `pub(all) enum SqlValue { SVStr(String); SVInt(Int64) }`、`pub(all) struct SqlDesc { sql : String; values : Array[SqlValue] }`、`pub(all) enum Dialect { Postgres; Tdengine }`（module map §2 注点名的 W 风险：与 `nop-eql` 两套同名 SQL 描述模型）。
- `SqlValue` 引用面共 7 处（定义+注释在 model.mbt，定义之外 5 处：pushdown.mbt ×3、pkg.generated.mbti ×2；bucket.mbt/contract.mbt 零引用）；仅两种变体实际使用（SVStr / SVInt），无 SVNum/SVBool/SVNull。
- `modules/nop-eql/src/ast.mbt` 已有正式 `SqlDesc { sql : String; values : Array[@vae.Value] }`（`@vae` = `entropy-cloud/nop-core/value`，别名沿 WI5 Execution 决议）；`nop-core` `Value` 变体为 `VNull / VBool(Bool) / VInt(Int64) / VDec(Dec) / VStr(String) / VList(Array[Value]) / VMap(Map[String, Value])`，与原型 SVStr/SVInt 一一对应（VInt 同为 Int64）。
- workspace `moon.work` members 现为 8 项 `[".", "modules/nop-core", "modules/nop-eql", "modules/nop-delta", "modules/nop-state-machine", "modules/nop-mqtt-codec", "modules/nop-graphql-schema", "modules/nop-xlang"]`；全树门禁基线见 WI14 后 `moon test --target all` 计数（执行者实跑后按实际计数记录，不抄历史数）。
- module map §2 表行 6：`entropy-cloud/nop-timeseries-query` 根包 `src/`（单包），目标依赖 `nop-core` + `nop-eql`，四后端；§2 注：提升时改用 `nop-eql` 的 `SqlDesc` 与 `nop-core` 的 `Value`，去掉 `SqlValue`；Tdengine 下推判定保留为本包内部类型（或扩展 `nop-eql.Dialect`）。

## Goals

- 新建 `modules/nop-timeseries-query/`（`moon.mod` 按 naming §4.4 全量元数据 + `source = "src"` + `license = "MIT"` + `repository = ""` 沿现有 module 现状；`import { "entropy-cloud/nop-core@0.1.0", "entropy-cloud/nop-eql@0.1.0", }` 手写）+ `README.mbt.md`（current-tense）+ 根包 `src/`（单包）。
- 原型 6 文件内容搬运进 `src/`（沿现有文件边界：model/bucket/contract/pushdown/latest/queue），并完成 §2 注裁决的统一：
  - 删除本包 `SqlValue`；`SqlDesc` 直接复用 `entropy-cloud/nop-eql` 的正式 `SqlDesc`（import 别名 `@eql`），绑定值统一为 `entropy-cloud/nop-core/value` 的 `Value`（import 别名 `@value`）；`SVStr(x)` → `VStr(x)`、`SVInt(x)` → `VInt(x)` 机械替换。
  - `Dialect { Postgres; Tdengine }` 保留为**本包内部类型**（§2 注选项一；不扩展 `nop-eql.Dialect`——eql 的方言面服务于 EQL 生成，时序下推判定是本包职责）。此为本 plan 的固定裁决，执行者不改。
  - INV-T5 等契约注释沿用；注释中「本包最小投影，非 WI8 Value 全量」等描述同步改为统一后口径。
- 测试 9 块随迁，断言类型随 Value 统一更新；`pkg.generated.mbti` 重生成（`moon info`）；四后端绿 + workspace 全树门禁不回退。

## Non-Goals

- 不动原型与示例（WI18）；不做 CI（WI3，已交付）；不实现 PG/TDengine 真连接（下推只生成 `SqlDesc`，无 Driver 执行面，沿原型）；不扩展 EQL 语法；不做 module map §6 后续 module。

## Task Route

- Type: `implementation-only change`（module 提升 + 值模型统一 + owner 文档同步）
- Owner Docs: `docs/architecture/nop-moonbit-module-map.md` §2 表行 6、§2 注
- Skill Selection Basis: 同 WI5/WI14 提升模式

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-timeseries-query && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-26-2230-wi15-nop-timeseries-query-promotion-plan.md` |

## Phase 1 — module 脚手架 + 内容搬运与 SqlDesc/Value 统一

Targets: `modules/nop-timeseries-query/{moon.mod, README.mbt.md, src/*.mbt, src/moon.pkg, src/pkg.generated.mbti}`, `moon.work`

- [x] Add: `modules/nop-timeseries-query/moon.mod`（§4.4 全量；不写 `homepage`；手写 import 块 `nop-core@0.1.0` + `nop-eql@0.1.0`）+ `README.mbt.md`（current-tense：职责/包布局/SqlDesc 统一口径/测试入口）。
- [x] Add: `src/` 单包 6 文件搬运；`src/moon.pkg` 声明 import `entropy-cloud/nop-core/value`（别名 `@value`）与 `entropy-cloud/nop-eql`（别名 `@eql`）；删 `SqlValue` 定义，`SqlDesc`/绑定值改用 `@eql.SqlDesc`/`@value.Value`；`Dialect` 保留本包内部类型；契约注释同步统一后口径。
- [x] Proof: 成员级 `moon test --target all` 9 test 四后端绿；`moon fmt` 归一后 `moon fmt --check` 过；`moon work sync` 后 pin 一致（WI12 G-2 教训）。

Exit Criteria:

- [x] 成员级四后端绿；行为 diff 仅类型统一（SqlValue→Value/SqlDesc→@eql）与 fmt；`moon.work` members 增 `modules/nop-timeseries-query`。

## Phase 2 — owner 文档同步与回执

Targets: `docs/architecture/nop-moonbit-module-map.md` §2 表行 6、本计划、`docs/logs/2026/12-26.md`

- [x] Fix: 表行 6 来源列同步「已提升」口径（原型切换仍归 WI18；§2 注统一已落地可注记）。
- [x] Add: 日志一节 + 计划回执（Executor/Verification pass 行；Closure 留独立审计）。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0；全树门禁不回退。

## Verification

- pass moon-check exec-wi15-1-1 exit=0 payload=e7884fc3f59ec94dc1b43559ab8fdffcf2aa2ae06ded173dd69af6769b88575d
- pass moon-check-all exec-wi15-1-2 exit=0 payload=e7884fc3f59ec94dc1b43559ab8fdffcf2aa2ae06ded173dd69af6769b88575d
- pass moon-fmt exec-wi15-1-3 exit=0 payload=e7884fc3f59ec94dc1b43559ab8fdffcf2aa2ae06ded173dd69af6769b88575d
- pass moon-test-all exec-wi15-1-4 exit=0 payload=e7884fc3f59ec94dc1b43559ab8fdffcf2aa2ae06ded173dd69af6769b88575d
- pass moon-test-member exec-wi15-1-5 exit=0 payload=e7884fc3f59ec94dc1b43559ab8fdffcf2aa2ae06ded173dd69af6769b88575d
- pass age-docs exec-wi15-1-6 exit=0 payload=e7884fc3f59ec94dc1b43559ab8fdffcf2aa2ae06ded173dd69af6769b88575d
- pass plan-check exec-wi15-1-7 exit=0 payload=e7884fc3f59ec94dc1b43559ab8fdffcf2aa2ae06ded173dd69af6769b88575d
- payload e7884fc3f59ec94dc1b43559ab8fdffcf2aa2ae06ded173dd69af6769b88575d base=d3cbe12297cbbb0d1fdd49527a8b3969166d173e paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-26.md","docs/plans/nop-first-batch/2026-12-26-2230-wi15-nop-timeseries-query-promotion-plan.md","docs/roadmaps/nop-first-batch-roadmap.md","modules/nop-timeseries-query/README.mbt.md","modules/nop-timeseries-query/moon.mod","modules/nop-timeseries-query/src/bucket.mbt","modules/nop-timeseries-query/src/contract.mbt","modules/nop-timeseries-query/src/latest.mbt","modules/nop-timeseries-query/src/model.mbt","modules/nop-timeseries-query/src/moon.pkg","modules/nop-timeseries-query/src/pushdown.mbt","modules/nop-timeseries-query/src/queue.mbt","moon.work"]

## Independence Record

- Plan author: lead · Plan review: wi15-plan-reviewer · Executor: wi15-executor · Closure audit: wi15-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-26-2230-wi15-nop-timeseries-query-promotion-plan-1-a3f19c02 to wi15-plan-reviewer
- 2026-12-27：iteration 1，共识 fail #review-20261227-2026-12-26-2230-wi15-nop-timeseries-query-promotion-plan-1-a3f19c02
  （3 处 Baseline 事实错误 → 已修正。）
- 2026-12-27：iteration 2，共识 pass #review-20261227-2026-12-26-2230-wi15-nop-timeseries-query-promotion-plan-1-a3f19c02
  （独立冷启动复核：①SqlValue 引用数 21→7（定义外 5：pushdown ×3、pkg.generated.mbti ×2，bucket/contract 零引用）已改；②nop-core Value 变体表补全为 VNull/VBool/VInt/VDec/VStr/VList/VMap（无 VNum）已改；③moon.work members 口径改为 8 项平铺已改。其余验证通过：原型 6 文件 9 test 块、零 nop import、仅 SVStr/SVInt；nop-eql `SqlDesc.values : Array[@vae.Value]`、`@vae`=`entropy-cloud/nop-core/value`；verify keys 与 project-context 实命令一致；范围恰为 WI15、deps WI4/WI5/WI13 均 [x]；Non-Goals 排除 WI18；Dialect 内部保留与 §2 注选项一一致。非阻塞备注：`repository = ""` 沿 7 个既有 module 现状而非 naming §4.4 模板 URL，Phase 1 已有「沿现有 module 现状」注记，Carrier 留 WI3/WI19 复核。）

## Execution

- Executor: wi15-executor
- 2026-12-27：独立冷启动执行。Phase 1 落地：`modules/nop-timeseries-query/`（`moon.mod` §4.4 全量 + README.mbt.md + `src/` 单包 6 文件沿原型文件边界搬运）；`moon.work` members 增成员后 `moon work sync`（已同步，pin 一致）；`moon info` 重生成 `pkg.generated.mbti`、`moon fmt` 归一。值模型统一按 plan 固定裁决落地：`SqlValue` 与本地 `SqlDesc` 删除（grep 零残留），`@eql.SqlDesc` + `@value.Value`，`SVStr/SVInt`→`VStr/VInt`，`Dialect{Postgres,Tdengine}` 保留本包内部类型；INV-T1..T7 契约注释沿用、「最小投影」口径改统一后表述。原型 `examples/prototypes/ts_query/` 未触碰。
- 实跑基线（`NOP_PG_LIVE_TESTS` 未设）：全树 `moon test --target all` wasm 489/489、js 469/469、wasm-gc 463+4 unsupported、native 492+2 unsupported（相对 WI14 后基线各 +9 = 本包新增）；成员级 `cd modules/nop-timeseries-query && moon test --target all` exit 0，本包四后端各 9/9（plan 预期 9 test × 4 targets 成立）。
- 偏差两处（非行为面）：①bucket.mbt 的 `sql_desc_parameterized` 辅助中 `SqlValue` 两分支 match 改为 `@value.Value` 七变体 match（`VStr/VInt` 取文本，其余变体跳过）——工具链不支持 let-else 语法，且本包生成面只产出 VStr/VInt，INV-T5 断言意图不变；②`moon fmt` 归一产出少量空白归一。nop-eql/nop-core 对 `SqlDesc`/`Value` 均已 `#derive(Eq, Debug)`，测试断言 `assert_eq` 直接可用，无需 field-wise 比较改写。

## Closure

- dispatch audit #audit-20261227-2026-12-26-2230-wi15-nop-timeseries-query-promotion-plan-1-b71d4e58 to wi15-closure-auditor
- accepted #audit-20261227-2026-12-26-2230-wi15-nop-timeseries-query-promotion-plan-1-b71d4e58: 2026-12-27：WI15 closure audit accepted（wi15-closure-auditor，独立冷启动，异于 executor/plan reviewer）。逐项复核与全量重跑：`modules/nop-timeseries-query/` 按 §2 注裁决落地（SqlValue 已删、SqlDesc=@eql.SqlDesc、绑定值=@value.Value、Dialect 本包内部保留；src 与原型 diff 仅类型统一+注释同步+bucket.mbt 七变体 match 已声明的偏差；原型未动），moon.mod/README/moon.pkg 合规；7 门禁独立重跑全部 exit=0（moon check ×2、fmt --check、moon test --target all wasm 489/js 469/wasm-gc 463+4/native 492+2 = WI14 基线各 +9；成员包四后端 9/9；age-docs ×3；plan-status receipt integrity PASS）；roadmap WI15 已勾选、module-map §2 行 6+注与 12-26 日志同步、moon.work 增成员；共享文件全为整文件所有权。payload=e7884fc3f59ec94dc1b43559ab8fdffcf2aa2ae06ded173dd69af6769b88575d（base=d3cbe12，14 文件路径）ownership=whole-files。P3 备注：bucket.mbt 参数化辅助对 Value 其余变体跳过文本检查（工具链无 let-else；生成面只产出 VStr/VInt，INV-T5 意图不变）。

（审计 provenance：auditor wi15-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 exec-wi15-1、wi15-plan-reviewer 互异。）

## Deferred But Adjudicated

（示例/原型 import 切换 → WI18；PG/TDengine 真连接与 Driver 执行面不在首批范围；`Dialect` 内部保留为本 plan 裁决，未来如需跨包方言引用再议）
