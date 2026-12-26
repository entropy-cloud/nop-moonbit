---
status: active
mission: nop-first-batch
work-item: M2-WI7
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-26-2040-wi7-nop-state-machine-promotion-plan nop-state-machine 正式 module 提升

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M2-WI7；Owner: `docs/architecture/nop-moonbit-module-map.md` §2 表行 5（§3 依赖图 `nop-core ◄── nop-state-machine`）；`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6
> Related: WI4（nop-core value 包）/WI5/WI6（同型提升先例）；WI18（示例切换，不在本期）

## Current Baseline

- 来源原型 `examples/prototypes/state_machine/`：2 文件 643 行（state_table 263 / contract 380），11 个 test 块（全在 contract.mbt）；`moon.pkg` import `…/value_and_errors` 别名 `@vae`，仅用 `value` 面（`@vae.Dec` 13 处、`@vae.dec_compare` 1 处，不依赖 error 子包——模块图 §2 表行 5 实测口径）；四后端。
- workspace members 现为 `[".", "modules/nop-core", "modules/nop-eql", "modules/nop-delta"]`；全树基线 wasm 390/390、js 370/370、wasm-gc 364+4、native 393+2。

## Goals

- 新建 `modules/nop-state-machine/`（§4.4 全量元数据 + `source = "src"` + MIT + 手写 workspace import `entropy-cloud/nop-core@0.1.0`，沿 §5.4 step 5 与 WI5 先例；`repository = ""` 沿 Decision，carrier WI3）+ `README.mbt.md` + 根包 `src/`。
- 2 文件内容搬运（11 test 随迁）：`@vae` import 改 `entropy-cloud/nop-core/value`（别名保留 `@vae`，机械改写）；INV/WI30 契约注释逐字沿用。
- `moon.work` 增成员；`pkg.generated.mbti` 重生成；四后端绿 + 全树门禁不回退；模块图 §2 表行 5 与 §3 依赖图核对（应有 `nop-core ◄── nop-state-machine`，无需改图，仅来源列同步）。

## Non-Goals

- 不动原型与示例（WI18）；不做 CI（WI3）；不改状态机行为/API。

## Task Route

- Type: `implementation-only change`（module 提升 + owner 文档同步）
- Owner Docs: `docs/architecture/nop-moonbit-module-map.md` §2 表行 5
- Skill Selection Basis: 同 WI4–WI6 模式

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `moon test -p entropy-cloud/nop-state-machine --target {wasm,js,wasm-gc,native}` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-26-2040-wi7-nop-state-machine-promotion-plan.md` |

## Phase 1 — module 脚手架 + 内容搬运

Targets: `modules/nop-state-machine/{moon.mod, README.mbt.md, src/*.mbt, src/moon.pkg, src/pkg.generated.mbti}`、`moon.work`

- [x] Add: `moon.mod`（§4.4 全量；手写 `import { "entropy-cloud/nop-core@0.1.0", }`；无 `homepage`）+ `README.mbt.md`（current-tense）。
- [x] Add: `src/` 单包 2 文件搬运（11 test 随迁；`@vae` → `entropy-cloud/nop-core/value` 改写）；`moon.work` 增成员。
- [x] Proof: 包级四后端 11/11 绿；`moon fmt` 归一后 `moon fmt --check` 过。

Exit Criteria:

- [x] 与原型 diff 仅 import 改写/fmt；全树门禁不回退。

## Phase 2 — owner 文档同步与回执

Targets: `docs/architecture/nop-moonbit-module-map.md` §2 表行 5、本计划、`docs/logs/2026/12-26.md`

- [x] Fix: 表行 5 来源列同步「已提升」口径（示例切换归 WI18）。
- [x] Add: 日志一节 + 计划回执（Executor 行必须是 `- Executor: <actor>` 单行合法形态；Closure 留独立审计）。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0（delivery-ready）；全树门禁不回退。

## Verification

（runId exec-wi7-1-1…7，实跑；`NOP_PG_LIVE_TESTS` 未设）

- pass moon-check exec-wi7-1-1 exit=0
- pass moon-check-all exec-wi7-1-2 exit=0
- pass moon-fmt exec-wi7-1-3 exit=0
- pass moon-test-all exec-wi7-1-4 exit=0
- pass moon-test-member exec-wi7-1-5 exit=0
- pass age-docs exec-wi7-1-6 exit=0
- pass plan-check exec-wi7-1-7 exit=0

（执行者按 gate key 落 `- pass <key> <runId> exit=<code>` 行）

## Independence Record

- Plan author: lead · Plan review: wi7-plan-reviewer · Executor: wi7-executor · Closure audit: wi7-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261226-2026-12-26-2040-wi7-nop-state-machine-promotion-plan-1-8d32c1e4 to wi7-plan-reviewer
- 2026-12-26：iteration 1，共识 pass #review-20261226-2026-12-26-2040-wi7-nop-state-machine-promotion-plan-1-8d32c1e4
  （独立冷启动复核通过：范围恰为 WI7——`modules/nop-state-machine/` 提升 + owner 文档 §2 表行 5 同步，原型/示例不动（WI18）、CI（WI3）、行为与 API 不变均显式 Non-Goal，与 roadmap WI7 行（Deliverable `modules/nop-state-machine/`，Owner map §2，deps WI4）一致；原型事实逐项实测——`examples/prototypes/state_machine/` 2 文件 643 行（state_table 263 / contract 380）、11 个 test 块全在 contract.mbt（state_table 0）、`moon.pkg` 仅 import `…/value_and_errors` 别名 `@vae`、`@vae.Dec` 13 处 + `@vae.dec_compare` 1 处且无 error 子包使用，与计划 Current Baseline 及 map §2 行 5 / §3 边表「仅 value 子包」一致；前置属实——WI4/WI5/WI6 已交付（git log WI4/WI5/WI6 提交在案），`moon.work` members 现为 `[".", "modules/nop-core", "modules/nop-eql", "modules/nop-delta"]`，WI5 `modules/nop-eql/moon.mod` 即 §4.4 全量元数据 + `source = "src"` + MIT + `repository = ""` + 手写 `entropy-cloud/nop-core@0.1.0` import 先例；verify keys 7 项与 WI4/WI5/WI6 已验收计划同型，命令与 `docs/context/project-context.md` 口径一致；`plan-status --check` draft 状态 receipt integrity PASS。）
## Execution

### 2026-12-26 — WI7 Phase 1–2 执行（exec-wi7-1）

- Executor: exec-wi7-1
- Phase 1：新建 `modules/nop-state-machine/`：`moon.mod` 按 naming §4.4 全量（`entropy-cloud/nop-state-machine` 0.1.0、`readme`/`repository = ""`（沿 WI3 Carrier Decision）/`license = "MIT"`/`keywords = ["nop"]`/`description`/`preferred_target = "wasm"`/`source = "src"`、无 `homepage`）+ 手写 `import { "entropy-cloud/nop-core@0.1.0", }`；`README.mbt.md` current-tense 正式化。`src/` 单包 2 文件（state_table 263 行 + contract 380 行，11 test 块全随迁）：`moon.pkg` import 机械改写为 `entropy-cloud/nop-core/value` 别名 `@vae`，源文件与 `.mbt` 注释逐字搬运零改动；根 `moon.work` 增成员 `modules/nop-state-machine`；`moon fmt` 归一 + `moon info` 重生成 `src/pkg.generated.mbti`。
- 行为保持性实证：与原型 `.mbt` diff 为空（import 改写仅在 `moon.pkg`，`.mbt` 文件逐字节一致；fmt 归一无改动）。
- Phase 2：module-map §2 表行 5 来源列同步「已提升」口径（示例切换归 WI18，§3 依赖图 `nop-core ◄── nop-state-machine` 无需改图）；本计划勾选 + 回执；`docs/logs/2026/12-26.md` 前插日志一节。未触碰 `## Closure`；无 `#warnings`（各 gate 一次通过，无需 `moon clean` 复证）；无提交；roadmap 未动。
- 验证实测（`NOP_PG_LIVE_TESTS` 未设）：`moon test --target all` 全树 wasm 401/401、js 381/381、wasm-gc 375+4 unsupported、native 404+2 unsupported（= WI6 基线各 +11）；成员 `moon test -p entropy-cloud/nop-state-machine` wasm/js/wasm-gc/native 各 11/11；其余 gate 见 Verification 各行。

## Closure

- dispatch audit #audit-20261226-2026-12-26-2040-wi7-nop-state-machine-promotion-plan-1-b744abbc to wi7-closure-auditor
### 2026-12-26 — Closure audit（wi7-closure-auditor，冷启动，与 exec-wi7-1 / wi7-plan-reviewer 互异）

- accepted #audit-20261226-2026-12-26-2040-wi7-nop-state-machine-promotion-plan-1-b744abbc: 独立冷启动复核通过——7 项 verify 全部实测 exit 0（`moon clean` 后）：`moon check --deny-warn`、`moon check --deny-warn --target all`、`moon fmt --check`、`moon test --target all`（wasm 401/401、js 381/381、wasm-gc 375+4 unsupported、native 404+2 unsupported，与声明一致）、成员级 `moon test -p entropy-cloud/nop-state-machine` 四后端各 11/11、age-docs 三检查、`plan-status --check`（receipt integrity PASS；`## Execution` 的 `- Executor: exec-wi7-1` 单行形态解析通过）；substance 实测：`src/state_table.mbt`/`src/contract.mbt` 与原型逐字节 diff=0（差异仅在 `moon.pkg` import 机械改写 `entropy-cloud/nop-core/value @vae` 与重生成的 `pkg.generated.mbti`），`moon.mod` §4.4 全量（`repository = ""`、MIT、`source = "src"`、手写 `entropy-cloud/nop-core@0.1.0` import、无 `homepage`），`moon.work` members `[".", nop-core, nop-eql, nop-delta, nop-state-machine]`，`git status examples/` 干净，README current-tense，module-map §2 表行 5 已同步（§3 依赖图 `nop-core ◄── nop-state-machine` 未变，符合预期），日志条目在案（`docs/logs/2026/12-26.md`），`@vae.Dec` 13 处 / `@vae.dec_compare` 1 处与 map 口径一致，无 `#warnings`，未提交。
- 结论与配对缺口说明（pairing-gap note）：本计划不含指向 `wi7-closure-auditor` 的 dispatch 行（`## Draft Review Record` 仅含 review dispatch 行；Independence Record 为声明性名单），故以上 receipt 为本 auditor 依实跑证据书写的合法结论，dispatch 行由 coordinator 补录；不另行虚构 dispatch 记录。未发现 findings，无需 `rejected`。

## Deferred But Adjudicated

（示例切换 → WI18；CI → WI3）
