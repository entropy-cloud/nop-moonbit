---
audit-rounds: 3
---

# MoonBit Guide Roadmap

> 目标：为「把 nop 平台 / nop-chaos-flux 移植到 MoonBit」建立一套分门别类、可被 AI 直接使用的 MoonBit 惯用法文档（`docs/moonbit-guide/`），并先完成解析器生态与 XLang 移植的深度调研。
> 来源：用户 2026-12-22 目标；前置分析 `docs/analysis/2026-12-22-moonbit-porting-candidates.md`；本地语料 `~/ai/moonbit`（800+ 仓库）与官方文档。

## Work Item Status

### M1 — 调研基础

- [x] WI1 Deep-research the MoonBit parser landscape: JSON/XML parsers, tree-sitter bindings and grammars, incremental parsers, parser generators (Owner: `docs/moonbit-guide/01-parsing/parser-landscape.md`; Deliverable: 调研报告 + `00-introduction.md` 的使用介绍材料)
- [x] WI2 Analyse the XLang port: map `nop-xlang` (parse/ast/expr/scope/compile/exec/xdef/delta) and `flux-xlang-*` onto the MoonBit parser landscape (Owner: `docs/moonbit-guide/01-parsing/xlang-porting.md`; deps: WI1)
- [x] WI3 Inventory the idioms actually needed by nop/nop-chaos ports and the Java/TS ecosystem equivalents (Owner: `docs/moonbit-guide/04-porting/`; deps: WI1)

### M2 — moonbit-guide 编写

- [x] WI4 Design the guide directory and the high-efficiency index (`docs/moonbit-guide/index.md`) with topic/task/keyword routing (Deliverable: `index.md` + `README.md`; deps: WI1)
- [x] WI5 Write the language and type-system documents: types/patterns, errors and effects, generics/traits/visibility, mutability/views, collections/strings (Owner: `docs/moonbit-guide/02-language/`; deps: WI4)
- [x] WI6 Write the engineering documents: packages/build, testing, FFI/backends, async, performance, debugging, publishing (Owner: `docs/moonbit-guide/03-engineering/`; deps: WI4)
- [x] WI7 Write the data/algorithm and language-implementation documents: data structures, parsing, CST/incremental parsing, parser generators, VM/interpreter, delta merge (Owner: `docs/moonbit-guide/01-parsing/`, `docs/moonbit-guide/02-language/`; deps: WI5)
- [x] WI8 Write the porting-mapping documents: Java → MoonBit, TypeScript/React → MoonBit, nop-xlang/flux kernel mapping (Owner: `docs/moonbit-guide/04-porting/`; deps: WI3, WI5, WI6)

### M3 — 审计与收口

- [x] WI9 Deep audit of the written guide: factual accuracy, evidence, index completeness, cold-start usability (Owner: `docs/audits/`; Deliverable: 审计记录; deps: WI5, WI6, WI7, WI8)
- [x] WI10 Fix the accepted audit findings and re-verify the index/link integrity (Owner: `docs/moonbit-guide/`; deps: WI9)
- [x] WI11 Record the completion summary and delivery commit (Owner: `docs/logs/`; deps: WI10)

## Framework / Platform Reuse

- **MoonBit toolchain** (`moon check/build/test/fmt/info/doc/ide/explain`, `moonx`): all examples in the guide must be runnable.
- **AGE scaffold**: roadmap/plan-format, doc guards, audit workflow, `plan-status.mjs`.
- **Local corpus** `~/ai/moonbit`: parser implementations and idioms are evidenced by real repository paths, not invented.
- **Existing guide** `docs/guides/moonbit-dev-guide.md` (G1–G30): the AI baseline; this guide goes deeper and is organized by topic instead of by rule id.

## Current Baseline

- `docs/moonbit-guide/` 已建立：索引 `index.md`、`README.md`、介绍 `00-introduction.md`，以及 22 篇内容文档（解析/语言/工程/移植四类）。
- 解析器全景、XLang 移植、CST/增量、生成器、VM、delta，以及 Java/TS 对标文档均已落地。
- 独立深度审计已完成三轮：两轮 reject（findings 已修复）+ 第三轮 pass；记录见 `docs/audits/2026-12-22-moonbit-guide-audit.md`。
- 工具链 `moon 0.1.20261207` / `moonc v1.0.0-rc2`；`docs/moonbit-guide` 已纳入 AGE 文档引用检查（`tools/check-doc-references.mjs` 的 DOC_ROOTS）。
- 参考语料：`~/ai/moonbit`（800+ 仓库）与 `~/app/nop-entropy`、`~/app/nop-chaos-flux-wt/nop-chaos-flux-master`。

## Dependency Graph

```mermaid
graph LR
  WI1 --> WI2
  WI1 --> WI3
  WI1 --> WI4
  WI4 --> WI5
  WI4 --> WI6
  WI5 --> WI7
  WI5 --> WI8
  WI6 --> WI8
  WI3 --> WI8
  WI5 --> WI9
  WI6 --> WI9
  WI7 --> WI9
  WI8 --> WI9
  WI9 --> WI10
  WI10 --> WI11
```

## Cross-Cutting

- **中文书写，英文术语**：documents are Chinese prose with English API/type/command names preserved.
- **Evidence over memory**：every non-obvious claim cites a corpus path, an official doc path, or a runnable example in `docs/moonbit-guide/examples/` (or `examples/` of the workspace).
- **AI-first**：each document starts with "何时读我" and ends with a decision checklist; no syntax tutorial for what an AI already writes correctly.
- **One topic, one document；索引是入口**：no duplicated content across docs; the index links to exactly one owner per topic.
- **Version-aware**：state the toolchain version (`moon 0.1.20261207`, `moonc v1.0.0-rc2`) whenever behavior may change.

## Deep Audit Record

- dispatch audit #audit-2026-12-22-moonbit-guide-1-5d1c7e90 to guide-auditor
- rejected #audit-2026-12-22-moonbit-guide-1-5d1c7e90 findings=items: 4 major + 5 minor（无 blocking），已全部修复
- dispatch audit #audit-2026-12-22-moonbit-guide-2-a83f4b16 to guide-auditor-2
- rejected #audit-2026-12-22-moonbit-guide-2-a83f4b16 findings=items: 仅 roadmap 记账与 3 条 P2，已修复
- dispatch audit #audit-2026-12-22-moonbit-guide-3-e5b0d427 to guide-auditor-3
- accepted #audit-2026-12-22-moonbit-guide-3-e5b0d427 findings=none: 记账与 P2 修复确认，cold start 闭环，机械门全绿
