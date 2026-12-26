---
status: active
mission: nop-first-batch
work-item: M2-WI9
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-26-2100-wi9-nop-graphql-schema-promotion-plan nop-graphql-schema 正式 module 提升（GraphQL SDL 子集）

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M2-WI9；Owner: `docs/architecture/nop-moonbit-module-map.md` §2 表行 8（§5 零 nop 依赖清单）；`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6
> Related: WI4–WI8（同型提升先例）；WI18（示例切换，不在本期）；nop-graphql-exec（表行 9）依赖本 module，其提升为 roadmap M5-WI16（deps 含本 WI9），不在本期（见 Deferred）

## Current Baseline

- 来源原型 `examples/web/graphql_schema/`：7 文件 1083 行（ast 74 / contract 132 / errors 112 / lexer 240 / parser 349 / printer 93 / roundtrip 83），20 个 test 块（contract 6 + errors 8 + roundtrip 6）；`moon.pkg` 无 import（纯 stdlib，包注释「仅 moonbitlang/core，无 I/O、无 mooncakes 依赖」）；零 nop 依赖；四后端 20/20（模块图 §2 表行 8）。
- workspace members 现为 `[".", nop-core, nop-eql, nop-delta, nop-state-machine, nop-mqtt-codec]`；全树基线 wasm 411/411、js 391/391、wasm-gc 385+4、native 414+2。

## Goals

- 新建 `modules/nop-graphql-schema/`（§4.4 全量元数据 + `source = "src"` + MIT；import 块省略——零依赖；`repository = ""` 沿 Decision，carrier WI3）+ `README.mbt.md` + 根包 `src/`。
- 7 文件内容搬运（20 test 随迁；W9 文法白名单注释逐字沿用；无 import 改写）；`moon.work` 增成员；`pkg.generated.mbti` 重生成；四后端绿 + 全树门禁不回退。
- 模块图 §2 表行 8 来源列同步「已提升」口径；日志 + 计划回执落盘。

## Non-Goals

- 不动原型与示例（WI18）；不做 CI（WI3）；不扩展 SDL 文法或 printer 行为。

## Task Route

- Type: `implementation-only change`（module 提升 + owner 文档同步）
- Owner Docs: `docs/architecture/nop-moonbit-module-map.md` §2 表行 8
- Skill Selection Basis: 同 WI4–WI8 模式

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `moon test -p entropy-cloud/nop-graphql-schema --target {wasm,js,wasm-gc,native}` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-26-2100-wi9-nop-graphql-schema-promotion-plan.md` |

## Phase 1 — module 脚手架 + 内容搬运

Targets: `modules/nop-graphql-schema/{moon.mod, README.mbt.md, src/*.mbt, src/moon.pkg, src/pkg.generated.mbti}`、`moon.work`

- [x] Add: `moon.mod`（§4.4 全量；import 块省略——零依赖；无 `homepage`）+ `README.mbt.md`（current-tense）。
- [x] Add: `src/` 单包 7 文件搬运（20 test 随迁；注释逐字沿用；`src/moon.pkg` 与原型一致——无 import）；`moon.work` 增成员。
- [x] Proof: 包级四后端 20/20 绿；`moon fmt` 归一后 `moon fmt --check` 过。

Exit Criteria:

- [x] 与原型 diff 仅 fmt/文件放置；全树门禁不回退。

## Phase 2 — owner 文档同步与回执

Targets: `docs/architecture/nop-moonbit-module-map.md` §2 表行 8、本计划、`docs/logs/2026/12-26.md`

- [x] Fix: 表行 8 来源列同步「已提升」口径（示例切换归 WI18）。
- [x] Add: 日志一节 + 计划回执（`- Executor: <actor>` 单行合法形态；Closure 留独立审计）。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0（delivery-ready）；全树门禁不回退。

## Verification

（执行者实跑回执，runId exec-wi9-1-*；`NOP_PG_LIVE_TESTS` 未设）

- pass moon-check exec-wi9-1-1 exit=0
- pass moon-check-all exec-wi9-1-2 exit=0
- pass moon-fmt exec-wi9-1-3 exit=0
- pass moon-test-all exec-wi9-1-4 exit=0
- pass moon-test-member exec-wi9-1-5 exit=0
- pass age-docs exec-wi9-1-6 exit=0
- pass plan-check exec-wi9-1-7 exit=0

（实跑明细：moon-test-all — wasm 431/431、js 411/411、wasm-gc 405 passed + 4 unsupported、native 434 passed + 2 unsupported；moon-test-member — `moon test -p entropy-cloud/nop-graphql-schema --target {wasm,js,wasm-gc,native}` 各 20/20；age-docs — doc-references + doc-timeliness + docs-garbled --blocking 三检查全 exit 0；`NOP_PG_LIVE_TESTS` 未设）

## Independence Record

- Plan author: lead · Plan review: wi9-plan-reviewer · Executor: wi9-executor · Closure audit: wi9-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261226-2026-12-26-2100-wi9-nop-graphql-schema-promotion-plan-1-3a7c19bd to wi9-plan-reviewer
- 2026-12-26：iteration 1，共识 pass #review-20261226-2026-12-26-2100-wi9-nop-graphql-schema-promotion-plan-1-3a7c19bd
  （独立冷启动复核通过：范围恰为 WI9——`modules/nop-graphql-schema/` 提升 + module map §2 表行 8 同步，原型/示例不动（WI18）、CI（WI3）、文法白名单/printer 行为不变均显式 Non-Goal，与 roadmap WI9 行（Deliverable `modules/nop-graphql-schema/`，Owner map §2，deps WI2）一致；原型事实逐项实测——`examples/web/graphql_schema/` 7 个 .mbt 源文件 1083 行（ast 74 / contract 132 / errors 112 / lexer 240 / parser 349 / printer 93 / roundtrip 83，另有 `moon.pkg` 2 行与重生成物 `pkg.generated.mbti`），20 个 `test` 块全数实测（contract 6 + errors 8 + roundtrip 6，ast/lexer/parser/printer 0），`moon.pkg` 仅含注释、无 import 块、零 nop 依赖，与计划 Current Baseline、map §2 表行 8 及 §5 零 nop 依赖清单（nop-graphql-schema 在列）一致；前置属实——WI4–WI8 已交付，`moon.work` members 实测恰为 6 项声明口径；一处 draft 瑕疵已在评审中修正——原文 Deferred 与 Related 称 nop-graphql-exec「roadmap 无对应 WI」，实测 roadmap M5-WI16 即其提升（deps 含 WI9），两处文本已改为「M5-WI16，不在本期」口径；Goals/Phase/verify keys 与 WI4–WI8 已验收计划同型，命令与 `docs/context/project-context.md` 口径一致（含 `NOP_PG_LIVE_TESTS` 未设时无需数据库）。）

## Execution

### 2026-12-26 — WI9 Phase 1–2 执行（exec-wi9-1）

- Executor: exec-wi9-1
- Phase 1：新建 `modules/nop-graphql-schema/`——`moon.mod` 按 naming §4.4 全量（`entropy-cloud/nop-graphql-schema` 0.1.0、`readme`/`repository = ""`（沿 WI3 Carrier Decision）/`license = "MIT"`/`keywords = ["nop"]`/`description`/`preferred_target = "wasm"`/`source = "src"`、无 `homepage`、无 `import` 块——零 nop/外部依赖）+ `README.mbt.md` current-tense 正式化。`src/` 单包 7 文件（ast 74 / contract 132 / errors 112 / lexer 240 / parser 349 / printer 93 / roundtrip 83 行，20 test 块随迁：contract 6 + errors 8 + roundtrip 6）逐字搬运，`src/moon.pkg` 与原型逐字一致（注释-only 空 import）；根 `moon.work` 增成员 `modules/nop-graphql-schema`；`moon fmt` 归一（零改动）+ `moon info` 重生成 `src/pkg.generated.mbti`。
- 行为保持性实证：7 个 `.mbt` 文件与 `src/moon.pkg` 均与原型 `examples/web/graphql_schema/` 逐字节 diff 零差异（diff 仅文件放置与重生成的 `pkg.generated.mbti`）。
- Phase 2：module-map §2 表行 8 来源列同步「已提升」口径（示例切换归 WI18）；本计划勾选 + 回执；`docs/logs/2026/12-26.md` 前插日志一节。未触碰 `## Closure`；无 `#warnings`（各 gate 一次通过，无需 `moon clean` 复证）；无提交；roadmap 未动。
- 偏差：无。

## Closure

- dispatch audit #audit-20261226-2026-12-26-2100-wi9-nop-graphql-schema-promotion-plan-1-b00838c6 to wi9-closure-auditor
- accepted #audit-20261226-2026-12-26-2100-wi9-nop-graphql-schema-promotion-plan-1-b00838c6: pass（配对缺口备注：本计划落盘时尚无发往 wi9-closure-auditor 的 dispatch 行；本回执为审计者 wi9-closure-auditor 自署冷启动结论，dispatch 行由 coordinator 补录，未伪造）
  - 冷启动复验（`moon clean` 后，`NOP_PG_LIVE_TESTS` 未设，runId 前缀 audit-wi9-1）：pass moon-check audit-wi9-1-1 exit=0；pass moon-check-all audit-wi9-1-2 exit=0；pass moon-fmt audit-wi9-1-3 exit=0。
  - pass moon-test-all audit-wi9-1-4 exit=0：wasm 431/431、js 411/411、wasm-gc 405 passed + 4 unsupported、native 434 passed + 2 unsupported（与执行者声称一致，相对 WI8 基线各 +20）。
  - pass moon-test-member audit-wi9-1-5 exit=0：`moon test -p entropy-cloud/nop-graphql-schema --target {wasm,js,wasm-gc,native}` 各 20/20。
  - pass age-docs audit-wi9-1-6 exit=0（check-doc-references / check-doc-timeliness / check-docs-garbled --blocking 均 exit 0）。
  - pass plan-check audit-wi9-1-7 exit=0（复验于本回执落盘后）：`- Executor: exec-wi9-1` 单行合法解析；delivery-ready 仅因「independent closure acceptance required」未达（本回执即该验收）。
  - Substance 实测：`src/` 7 个 `.mbt` + `moon.pkg` 与 `examples/web/graphql_schema/` 逐字节 diff 零差异（仅 `pkg.generated.mbti` 包名行随重生成不同，符合预期）；`moon.mod` §4.4 全量（无 import 块、`repository = ""`、MIT、`source = "src"`、无 `homepage`）；`moon.work` members 7 项含 `modules/nop-graphql-schema`；`git status examples/` 干净；README current-tense；module-map §2 表行 8「已提升」口径同步（graphql-exec 归 M5-WI16 的 caveat 在计划 Related/Deferred 与 roadmap M5 节）；日志一节在 `docs/logs/2026/12-26.md`；执行回执与实测明细一致；无 `#warnings`。未提交任何 commit；本审计仅修改本计划 Closure 节。

## Deferred But Adjudicated

（示例切换 → WI18；CI → WI3；nop-graphql-exec 提升 → roadmap M5-WI16，其 adapter/db.mbt 面归 WI17 的 `nop-postgres` 抽取清单，均不在本期）
