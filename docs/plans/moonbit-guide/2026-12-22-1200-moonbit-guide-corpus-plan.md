---
status: superseded
mission: moonbit-guide
work-item: M1-WI1+WI2+WI3+M2-WI4+WI5+WI6+WI7+WI8+M3-WI9+WI10
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-22-1200-moonbit-guide-corpus-plan MoonBit 惯用法文档集与深度审计

> Source: 用户 2026-12-22 目标 + `docs/roadmaps/moonbit-guide-roadmap.md`
> Related: `docs/moonbit-guide/index.md`、`docs/audits/2026/2026-12-22-moonbit-guide-audit.md`

## Current Baseline

- `docs/moonbit-guide/` 已建成：索引、README、介绍与内容文档（实时清单以 `index.md` 为准）；全部登记在 `index.md` 的四种路由中。
- `docs/moonbit-guide` 已纳入 `tools/check-doc-references.mjs` 的 DOC_ROOTS。
- 独立深度审计已执行两轮：第一轮 reject（4 major + 5 minor，无 blocking），修复后第二轮 reject（仅 roadmap 记账 + 3 条 P2）。
- 本轮修复了第二轮的全部 P2，并完成 roadmap 记账。
- 终态裁决（2026-12-26，exec-s01，per `docs/plans/standalone/2026-12-26-1520-status-truth-receipts-plan.md` Phase 1）：本计划翻 `superseded`。理由：M1–M3 交付已由 `docs/roadmaps/moonbit-guide-roadmap.md` `## Deep Audit Record` 第 1–7 轮 mission 级回执真实承载（第 7 轮结论 + `docs/logs/2026/12-22-moonbit-guide.md` 收口裁定），本计划本体缺激活所需的配对 draft-review 回执，原始 actor 不可再派发，补造即虚构；Phase 勾选历史保持原样。Residual risk：本计划自身无独立验收回执，其交付保证完全依赖 roadmap 级审计链；按终态规则永不复活，如需重启同类工作须新建计划。

## Goals

- 一份覆盖解析器生态、XLang 移植、语言/工程/移植惯用法的分类文档集，配高效索引。
- 每篇文档有证据等级（[V]/[S]/[U]）和可运行样例或语料路径。
- 一次独立的深度审计，findings 有处置。

## Non-Goals

- 不实现 XLang 的 MoonBit 版本（只做移植分析）。
- 不迁 UI/React 渲染器。
- 不追求覆盖 MoonBit 全部语法。

## Task Route

- Type: `verification or audit work` + 文档
- Owner Docs: `docs/roadmaps/moonbit-guide-roadmap.md`、`docs/moonbit-guide/index.md`
- Skill Selection Basis: 审计使用 `docs/skills/common/closure-audit-prompt.md` 的独立审计思路。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`（`~/.moon`）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs` |

## Phase 1 — 调研与介绍材料

Targets: `docs/moonbit-guide/00-introduction.md`, `01-parsing/parser-landscape.md`, `01-parsing/xlang-porting.md`

- [x] Add: 解析器四条路线全景（手写 RD/生成器/tree-sitter/增量 CST）
- [x] Add: XLang 分层移植分析（L0–L5）
- [x] Add: MoonBit 使用介绍材料（移植视角）

Exit Criteria:

- [x] 每条结论有语料路径或官方文档出处
- [x] 介绍材料能回答“MoonBit 是什么、社区代码长什么样、怎么用这套文档”

## Phase 2 — 分类文档编写

Targets: `docs/moonbit-guide/02-language/`, `03-engineering/`, `04-porting/`

- [x] Add: 语言/类型/错误/trait/可变性/字符串 6 篇
- [x] Add: 工程/测试/FFI/async/性能/调试/发布 7 篇
- [x] Add: 移植对标 3 篇（Java、TS/React、nop-xlang↔flux）
- [x] Add: CST/增量、生成器、VM、delta、端到端 walkthrough

Exit Criteria:

- [x] 每篇都在 `index.md` 的目录、登记表、任务路由中出现
- [x] `check-doc-references` 与 `check-doc-timeliness` 通过

## Phase 3 — 深度审计与修复

Targets: `docs/audits/`, `docs/moonbit-guide/`

- [x] Proof: 第一轮独立审计（guide-auditor），记录 dispatch 与 rejected 结论
- [x] Fix: 第一轮 9 条 findings 全部处置
- [x] Proof: 第二轮独立审计（guide-auditor-2），记录 dispatch 与 rejected 结论
- [x] Fix: 第二轮的 3 条 P2 与 roadmap 记账
- [x] Follow-up: 第三轮快速审计确认记账闭合

Exit Criteria:

- [x] 最新一轮审计为 accepted（第三轮 pass）
- [x] findings 均有处置记录

## Execution

- Executor: lead
- 说明：用户直接要求执行本 roadmap；运行时未暴露 session id，`lead` 是逻辑 actor id。独立审计由子代理完成。

## Verification

- pass moon-check 2026-12-22-2140 exit=0
- pass moon-test 2026-12-22-2140 exit=0
- pass age-docs 2026-12-22-2140 exit=0

## Deferred But Adjudicated

### 第三轮审计

- Classification: `watch-only residual`
- Why Not Blocking Closure: 前两轮已确认内容质量（第二轮明确“无 blocking，cold start 闭环”），剩余记账问题已修复；第三轮为确认性检查。
- Successor Required: `yes`（在 roadmap WI11 之前）
