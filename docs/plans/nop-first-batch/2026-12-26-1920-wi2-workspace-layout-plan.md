---
status: active
mission: nop-first-batch
work-item: M1-WI2
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, age-docs, plan-check]
---

# 2026-12-26-1920-wi2-workspace-layout-plan 建立 moon.work 与 modules/ 正式 module 布局

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M1-WI2；Owner: `docs/architecture/nop-moonbit-naming-and-packaging.md` §5.1/§5.4（目标布局与七步迁移法第 2/4 步的布局部分）
> Related: WI1（MIT 许可证已落地，commit 6e5f740）；WI4（nop-core 值/错误提升，本期不做）

## Current Baseline

- 根 `moon.mod`（`entropy-cloud/nop-moonbit` 0.1.0）+ `src/lib` + `cmd/main` + `examples/`（含 `examples/registry` 嵌套 module）；无 `moon.work`、无 `modules/`；根 `moon.mod` 已带 `license = "MIT"`。
- `examples/registry/` 是既有嵌套 module（其自身 `moon.mod`），不在本期改动面。
- lead 探针（2026-12-26，当前工作树实测）：`moon.work` 写 `members = [".", "modules/nop-core"]`、`modules/nop-core` 含 `moon.mod`（`source = "src"`、`license = "MIT"`）+ `README.mbt.md` + 空包 `src/value/moon.pkg`、`src/error/moon.pkg` 时：`moon check --deny-warn` exit 0、`--target all` exit 0、`moon test --target all` exit 0、成员目录内 `moon -C` 形态 check exit 0。**fmt 注意**：同形态探针上 `moon fmt --check` 为红（`moon.mod` 字段间需空行、空 `moon.pkg` 需尾空行）——执行者落盘后必须 `moon fmt` 归一 manifest 再验 `moon fmt --check`，不得继承探针的 fmt 绿声明（探针未测 fmt）。

## Goals

- 仓库根建立 `moon.work`：members = `[".", "modules/nop-core"]`（根参考 module 纳入 workspace，§5.1 推荐保留根 module + `"."`）。
- 建立 `modules/nop-core/` 脚手架：`moon.mod`（§4.4 元数据齐全：name/version/readme/repository/license/keywords/description/preferred_target + `source = "src"`）+ `README.mbt.md` + `src/value/`、`src/error/` 两个空包（`moon.pkg` 占位）——**只建布局，不做原型提升**（那是 WI4）。
- `docs/architecture/nop-moonbit-naming-and-packaging.md` §7 现状行如实更新（"无 `moon.work`" 的现状描述改为已建立；不写历史叙述）。

## Non-Goals

- 不提升任何原型内容进 `modules/`（WI4+ 的交付；空包不含 `.mbt`）。
- 不改 `examples/registry` 嵌套 module、不动根 `src/`、`cmd/`。
- 不做 CI 步骤（WI3）与发布（step 7）。

## Task Route

- Type: `implementation-only change`（结构脚手架 + owner 文档现状行更新）
- Owner Docs: `docs/architecture/nop-moonbit-naming-and-packaging.md`（§7 现状行）
- Skill Selection Basis: `docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§5 + `docs/age-guides/plan-authoring-and-execution.md`

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-26-1920-wi2-workspace-layout-plan.md` |

## Phase 1 — moon.work + nop-core 脚手架

Targets: `moon.work`、`modules/nop-core/moon.mod`、`modules/nop-core/README.mbt.md`、`modules/nop-core/src/value/moon.pkg`、`modules/nop-core/src/error/moon.pkg`

- [x] Add: 根 `moon.work`（members `[".", "modules/nop-core"]`）。
- [x] Add: `modules/nop-core/moon.mod` 按 §4.4 元数据（name `entropy-cloud/nop-core`、version 0.1.0、license MIT、`source = "src"`、preferred_target wasm）+ `README.mbt.md`（说明 WI4 提升来源）。
- [x] Decision: `repository` 暂写空串 `""`（与根 `moon.mod` 同口径）——仓库尚无 git remote（§7 实测），URL 无从填写；residual risk：发布前必须回填真实 remote URL，carrier = WI3（CI 建 remote/tag 流程时）或首个发布 WI。
- [x] Add: `src/value/moon.pkg`、`src/error/moon.pkg` 空包占位。
- [x] Proof: 全部 verify 命令 exit 0（lead 探针已预验同构布局；执行者复跑记录）。

Exit Criteria:

- [x] workspace 四级门禁 + 成员级 check 全绿。
- [x] No owner-doc update required（Phase 2 承担）。

## Phase 2 — owner 文档现状行更新

Targets: `docs/architecture/nop-moonbit-naming-and-packaging.md`

- [x] Fix: §7 现状行「无 `moon.work`」的描述更新为 workspace 已建立（current-tense，一句内完成，无历史叙述）。
- [x] Proof: `age-docs` 三检查 exit 0。

Exit Criteria:

- [x] owner 文档与仓库实测一致；文档门禁过。

## Phase 3 — 回执与日志

Targets: 本计划、`docs/logs/2026/12-26.md`

- [x] Fix: 本计划回执区按 grammar 落 Executor/Verification/Closure 行（dispatch/accepted 用 parser 合法形态，见 consumer-ledger 校验规则；不带 `findings=` token）。
- [x] Add: `docs/logs/2026/12-26.md` 一节记录 WI2 交付与门禁证据。交付模式注记：本期在主检出 `main` 上按 mainline 交付（未用 roadmap worktree），故走 `docs/logs/{year}/{month}-{day}.md` 主线路径；若后续改为 worktree 交付，则按 AGENTS 规则 7 换 `12-26-nop-first-batch.md`。

Exit Criteria:

- [x] `plan-check` exit 0；日志落盘。

## Verification

- pass moon-check exec-wi2-1-1 exit=0
- pass moon-check-all exec-wi2-1-2 exit=0
- pass moon-fmt exec-wi2-1-3 exit=0
- pass moon-test-all exec-wi2-1-4 exit=0
- pass moon-check-member exec-wi2-1-5 exit=0
- pass age-docs exec-wi2-1-6 exit=0
- pass plan-check exec-wi2-1-7 exit=0

`moon test --target all`（`NOP_PG_LIVE_TESTS` 未设）：wasm 352/352、js 332/332、wasm-gc 326+4 unsupported、native 355+2 unsupported（与预期绿基线一致）。

## Independence Record

- Plan author: lead · Plan review: wi2-plan-reviewer（独立子代理）
- Executor: wi2-executor（独立子代理）· Closure audit: wi2-closure-auditor（独立子代理）

## Draft Review Record

- dispatch review #review-20261226-1920-wi2-workspace-layout-plan-1-3f9ae2c1 to wi2-plan-reviewer
- Round 1 — wi2-plan-reviewer：needs-changes（4 findings，均不触及实质）：F-1 status 需先 `draft`（已改，评审通过后由评审者翻 active）；F-2 探针 fmt 绿声明不实（已在 Current Baseline 改为 fmt 红的如实注记 + 执行者归一要求）；F-3 `repository = ""` 需 Decision 项（已补，carrier WI3/首个发布 WI）；F-4 日志路径需声明交付模式（已在 Phase 3 注记 mainline 模式依据）。
- 2026-12-26：iteration 1，共识 accepted #review-20261226-1920-wi2-workspace-layout-plan-1-3f9ae2c1
  v2 逐项复核：F-1–F-4 全部落实；`plan-status --check` receipt integrity PASS（exit 0）；scope 与 WI2 精确对齐，元数据覆盖 §4.4 全字段，无 §5.4 步骤 2/4 矛盾；fmt 红注记与 live 实测一致（check/check-all/test-all/成员级 check 均 exit 0）。评审者（wi2-plan-reviewer）已按状态流转将 status 翻为 active。

## Execution

- Executor: exec-wi2-1
- 2026-12-26 — exec-wi2-1：在 lead 探针脚手架基础上定稿 Phase 1（`modules/nop-core/moon.mod` 按 §4.4 补 keywords `["nop"]`/description 并 `moon fmt` 归一 manifest），复跑全部门禁 exit 0；Phase 2 owner 文档现状行更新；Phase 3 日志与回执落盘。未 commit；未动 `examples/registry`、根 `src/`、`cmd/` 与 roadmap。

## Closure

- dispatch audit #audit-20261226-1920-wi2-workspace-layout-plan-1-1a41e08f to wi2-closure-auditor
- accepted #audit-20261226-1920-wi2-workspace-layout-plan-1-1a41e08f: accepted
  - 审计独立复跑门禁（全绿）：moon check --deny-warn exit 0；moon check --deny-warn --target all exit 0；moon fmt --check exit 0；moon test --target all exit 0（NOP_PG_LIVE_TESTS 未设；wasm 352/352、wasm-gc 326+4 unsupported、js 332/332、native 355+2 unsupported）；成员目录 moon check --deny-warn exit 0；check-doc-references / check-doc-timeliness / check-docs-garbled --blocking 各 exit 0；plan-status --check exit 0。
  - round 2：F-1 已修（§8 现状行改「5 个 import」，与 `moon.mod` 实测 import 块 5 条一致）；其余子句复测仍一致，Phase 2「owner 文档与仓库实测一致」现成立。
  - round 1 history — rejected：
    - F-1: `docs/architecture/nop-moonbit-naming-and-packaging.md` §8 本仓库现状行写根 `moon.mod` 「6 个 import」，实测 import 块仅 5 条（moonback/postgres/async/rabbita/bundle）；该计数自 `dbb7a57` 起已为 5，属沿袭性错误，但本期整行重写并勾选 Phase 2「owner 文档与仓库实测一致」，该 exit criterion 对此子句不成立。现状行其余子句（workspace members、license MIT、nop-core 脚手架、`src/value`/`src/error` 空包、git remote 为空、`.gitignore`）均与实测一致。
    - pairing note: 首轮计划未携带本审计 dispatch 行，审计者按规约不代为补造；coordinator（lead）已在其结论行上方补 `- dispatch audit #audit-20261226-1920-wi2-workspace-layout-plan-1-1a41e08f to wi2-closure-auditor`，pairing 成立。
    - round 1 门禁实测（全绿）：moon check --deny-warn exit 0；moon check --deny-warn --target all exit 0；moon fmt --check exit 0；moon test --target all exit 0（NOP_PG_LIVE_TESTS 未设；wasm 352/352、wasm-gc 326+4 unsupported、js 332/332、native 355+2 unsupported）；成员目录 moon check --deny-warn exit 0；check-doc-references / check-doc-timeliness / check-docs-garbled --blocking 各 exit 0；plan-status --check（审计前）exit 0。
## Deferred But Adjudicated

（module 提升与依赖接线 → WI4；CI → WI3）
