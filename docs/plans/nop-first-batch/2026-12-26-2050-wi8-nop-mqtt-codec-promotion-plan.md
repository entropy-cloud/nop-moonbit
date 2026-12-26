---
status: active
mission: nop-first-batch
work-item: M2-WI8
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-26-2050-wi8-nop-mqtt-codec-promotion-plan nop-mqtt-codec 正式 module 提升（MQTT v3.1.1 帧编解码）

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M2-WI8；Owner: `docs/architecture/nop-moonbit-module-map.md` §2 表行 7；`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6
> Related: WI4–WI7（同型提升先例）；WI18（示例切换，不在本期）

## Current Baseline

- 来源原型 `examples/prototypes/mqtt_codec/`：5 文件 1067 行（contract 328 / errors 194 / frame 408 / payload 45 / topic 92），10 个 test 块（全在 contract.mbt）；`moon.pkg` import `moonbitlang/core/json` + `moonbitlang/core/encoding/utf8`；零 nop 依赖（模块图 §2 表行 7 + §5 零依赖清单）；四后端。
- workspace members 现为 `[".", "modules/nop-core", "modules/nop-eql", "modules/nop-delta", "modules/nop-state-machine"]`；全树基线 wasm 401/401、js 381/381、wasm-gc 375+4、native 404+2。

## Goals

- 新建 `modules/nop-mqtt-codec/`（§4.4 全量元数据 + `source = "src"` + MIT；`moonbitlang/core/json` 与 `moonbitlang/core/encoding/utf8` 是 MoonBit 标准库（core）包、非 registry/mooncakes 依赖：只写在根包 `src/moon.pkg` 的 import 块（与原型逐字一致），`moon.mod` 不 import、不写版本号，`import` 块按 §6 口径为空（沿零依赖 nop-core 先例）；`repository = ""` 沿 Decision，carrier WI3）+ `README.mbt.md` + 根包 `src/`。
- 5 文件内容搬运（10 test 随迁；INV/WI31 契约注释逐字沿用；无 nop 依赖故无 import 改写）；`moon.work` 增成员；`pkg.generated.mbti` 重生成；四后端绿 + 全树门禁不回退。
- 模块图 §2 表行 7 来源列同步「已提升」口径；日志 + 计划回执落盘。

## Non-Goals

- 不动原型与示例（WI18）；不做 CI（WI3）；不改帧编解码行为/API。

## Task Route

- Type: `implementation-only change`（module 提升 + owner 文档同步）
- Owner Docs: `docs/architecture/nop-moonbit-module-map.md` §2 表行 7
- Skill Selection Basis: 同 WI4–WI7 模式

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `moon test -p entropy-cloud/nop-mqtt-codec --target {wasm,js,wasm-gc,native}` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-26-2050-wi8-nop-mqtt-codec-promotion-plan.md` |

## Phase 1 — module 脚手架 + 内容搬运

Targets: `modules/nop-mqtt-codec/{moon.mod, README.mbt.md, src/*.mbt, src/moon.pkg, src/pkg.generated.mbti}`、`moon.work`

- [x] Add: `moon.mod`（§4.4 全量；json/utf8 为 core 标准库包，仅 `src/moon.pkg` import，`moon.mod` 无 `import` 块、无需 `moon add`；无 `homepage`）+ `README.mbt.md`（current-tense）。
- [x] Add: `src/` 单包 5 文件搬运（10 test 随迁；注释逐字沿用）；`src/moon.pkg` import `moonbitlang/core/json` + `moonbitlang/core/encoding/utf8`（与原型一致）；`moon.work` 增成员。
- [x] Proof: 包级四后端 10/10 绿；`moon fmt` 归一后 `moon fmt --check` 过。

Exit Criteria:

- [x] 与原型 diff 仅 fmt/文件放置；全树门禁不回退。

## Phase 2 — owner 文档同步与回执

Targets: `docs/architecture/nop-moonbit-module-map.md` §2 表行 7、本计划、`docs/logs/2026/12-26.md`

- [x] Fix: 表行 7 来源列同步「已提升」口径（示例切换归 WI18）。
- [x] Add: 日志一节 + 计划回执（`- Executor: <actor>` 单行合法形态；Closure 留独立审计）。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0（delivery-ready）；全树门禁不回退。

## Verification

（runId exec-wi8-1-1…7，实跑；`NOP_PG_LIVE_TESTS` 未设）

- pass moon-check exec-wi8-1-1 exit=0
- pass moon-check-all exec-wi8-1-2 exit=0
- pass moon-fmt exec-wi8-1-3 exit=0
- pass moon-test-all exec-wi8-1-4 exit=0
- pass moon-test-member exec-wi8-1-5 exit=0
- pass age-docs exec-wi8-1-6 exit=0
- pass plan-check exec-wi8-1-7 exit=0

（执行者按 gate key 落 `- pass <key> <runId> exit=<code>` 行）

## Independence Record

- Plan author: lead · Plan review: wi8-plan-reviewer · Executor: wi8-executor · Closure audit: wi8-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261226-2026-12-26-2050-wi8-nop-mqtt-codec-promotion-plan-1-0685fd48 to wi8-plan-reviewer
- 2026-12-26：iteration 1，共识 pass #review-20261226-2026-12-26-2050-wi8-nop-mqtt-codec-promotion-plan-1-0685fd48
  （独立冷启动复核通过：范围恰为 WI8——`modules/nop-mqtt-codec/` 提升 + owner 文档 §2 表行 7 同步，原型/示例不动（WI18）、CI（WI3）、帧编解码行为/API 不变均显式 Non-Goal，与 roadmap WI8 行（Deliverable `modules/nop-mqtt-codec/`，Owner map §2，deps WI2）一致；原型事实逐项实测——`examples/prototypes/mqtt_codec/` 5 个 .mbt 源文件 1067 行（contract 328 / errors 194 / frame 408 / payload 45 / topic 92），10 个 test 块全在 contract.mbt，`moon.pkg` 仅 import `moonbitlang/core/json` + `moonbitlang/core/encoding/utf8`、零 nop 依赖，与计划 Current Baseline 及 map §2 表行 7 / §5 零依赖清单一致；前置属实——WI4–WI7 已交付（`modules/` 现存 nop-core、nop-eql、nop-delta、nop-state-machine，WI7 receipt 在案），`moon.work` members 口径与声明一致；一处 draft 瑕疵已在评审中修正——原文称 json/utf8 为「registry 依赖，`moon.mod` import（`moon add` 形态或手写版本）」，实测根 `moon.mod` import 块不含任何 core 包、`nop-core/moon.mod` 无 `import` 块、core 是随工具链分发的标准库而非 mooncakes module，故 json/utf8 只进 `src/moon.pkg`（与原型一致），`moon.mod` `import` 块为空，计划文本已改为该口径；其余 Goals/Phase/verify keys 与 WI4–WI7 已验收计划同型，命令与 `docs/context/project-context.md` 口径一致；`plan-status --check` active 状态 receipt integrity PASS。）

## Execution

### 2026-12-26 — WI8 Phase 1–2 执行（exec-wi8-1）

- Executor: exec-wi8-1
- Phase 1：新建 `modules/nop-mqtt-codec/`——`moon.mod` 按 naming §4.4 全量（`entropy-cloud/nop-mqtt-codec` 0.1.0、`readme`/`repository = ""`（沿 WI3 Carrier Decision）/`license = "MIT"`/`keywords = ["nop"]`/`description`/`preferred_target = "wasm"`/`source = "src"`、无 `homepage`、无 `import` 块——`moonbitlang/core/json` 与 `moonbitlang/core/encoding/utf8` 是 core 标准库，仅写 `src/moon.pkg` import 块，与原型逐字一致）+ `README.mbt.md` current-tense 正式化。`src/` 单包 5 文件（contract 328 / errors 194 / frame 408 / payload 45 / topic 92 行，10 test 块全随迁）逐字搬运；根 `moon.work` 增成员 `modules/nop-mqtt-codec`；`moon fmt` 归一 + `moon info` 重生成 `src/pkg.generated.mbti`。
- 行为保持性实证：5 个 `.mbt` 文件与原型逐字节 diff 零差异（diff 仅文件放置与重生成的 `pkg.generated.mbti`；fmt 归一无改动）。
- Phase 2：module-map §2 表行 7 来源列同步「已提升」口径（示例切换归 WI18）；本计划勾选 + 回执；`docs/logs/2026/12-26.md` 前插日志一节。未触碰 `## Closure`；无 `#warnings`（各 gate 一次通过，无需 `moon clean` 复证）；无提交；roadmap 未动。

## Closure

- dispatch audit #audit-20261226-2026-12-26-2050-wi8-nop-mqtt-codec-promotion-plan-1-e80588ba to wi8-closure-auditor
- accepted #audit-20261226-2026-12-26-2050-wi8-nop-mqtt-codec-promotion-plan-1-e80588ba: pass（配对缺口备注：本计划尚无发往 wi8-closure-auditor 的 dispatch 行；本回执为审计者自署结论，dispatch 行由 coordinator 补录，未伪造）
- Provenance（wi8-closure-auditor，冷启动，`moon clean` 后实跑；`NOP_PG_LIVE_TESTS` 未设）：
  - pass moon-check audit-wi8-1-1 exit=0；pass moon-check-all audit-wi8-1-2 exit=0；pass moon-fmt audit-wi8-1-3 exit=0。
  - pass moon-test-all audit-wi8-1-4 exit=0：wasm 411/411、js 391/391、wasm-gc 385+4 unsupported、native 414+2 unsupported（与执行者声称一致，相对 WI7 基线各 +10）。
  - pass moon-test-member audit-wi8-1-5 exit=0：`moon test -p entropy-cloud/nop-mqtt-codec --target {wasm,js,wasm-gc,native}` 各 10/10。
  - pass age-docs audit-wi8-1-6 exit=0（check-doc-references / check-doc-timeliness / check-docs-garbled --blocking 均 exit 0）。
  - pass plan-check audit-wi8-1-7 exit=0：receipt integrity PASS；`- Executor: exec-wi8-1` 单行合法解析；delivery-ready 仅因「independent closure acceptance required」未达（本回执即该验收）。
  - 实质复核：5 个 `.mbt`（contract 328 / errors 194 / frame 408 / payload 45 / topic 92）与原型逐字节 `cmp` 零差异；`src/moon.pkg` 与原型逐字节一致（仅 import `moonbitlang/core/json` + `core/encoding/utf8`）；`pkg.generated.mbti` 与原型唯一差异为 package 行（`entropy-cloud/nop-mqtt-codec`）；`moon.mod` §4.4 全量、无 `import` 块、`repository = ""`、`license = "MIT"`、`source = "src"`、无 `homepage`；`moon.work` members 恰为 6 项声明口径；`git status examples/` 干净；README current-tense；module-map §2 表行 7 已同步「已提升」口径；日志 `docs/logs/2026/12-26.md` WI8 一节在案；无 `#warnings`。轻微瑕疵（不阻断）：Independence Record 行写作 `Executor: wi8-executor`，与 Execution 节实际 actor `exec-wi8-1` 命名不一致（`plan-status --check` 仍 PASS，收据以 `- Executor:` 单行为准）。

## Deferred But Adjudicated

（示例切换 → WI18；CI → WI3）
