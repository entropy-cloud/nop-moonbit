---
audit-rounds: 0
---

# nop-moonbit Foundation Roadmap

> 目标：把 `nop-moonbit` 建成一个「AI 可以稳健开发 MoonBit」的工作台：真实可用的工具链与骨架、一份深调研过的 MoonBit 知识库、一份面向 AI 的 `moonbit-dev-guide`，并把 AGE 模板的上下文/架构基线填成这个项目的真实状态。
> 来源：`docs/age-guides/roadmap-authoring.md`、`docs/age-guides/roadmap-goal-execution.md`、`docs/context/project-context.md`、本地 MoonBit 语料 `~/ai/moonbit`（800 个仓库）与官方文档。
> 说明：本 roadmap 合并了模板自带的 `onboarding-roadmap.md`（首个会话的引导工作项），避免两套重叠的状态面。

## Work Item Status

### M1 — 工具链与骨架

- [x] WI1 Install the MoonBit toolchain, prove it runs, and record the real verification commands (Owner: `docs/context/project-context.md`; Deliverable: `docs/input/project-scan.md`)
- [x] WI2 Create the MoonBit module skeleton with one green smoke test (Deliverable: `moon.mod`, `moon.pkg`, `src/`, `cmd/`; deps: WI1)

### M2 — MoonBit 开发知识库

- [x] WI3 Deep-research MoonBit development knowledge from the local corpus and official docs (Deliverable: `docs/references/moonbit-research.md`; deps: WI1)
- [x] WI4 Write the AI-oriented MoonBit development guide (Owner: `docs/architecture/moonbit-dev-guide.md`; deps: WI3)
- [x] WI5 Verify the guide's claims with compiling and running examples (Deliverable: `docs/references/moonbit-guide-verification.md`; deps: WI2, WI4)

### M3 — 模板适配与收口

- [x] WI6 Fill the context and architecture baselines for this project (Owner: `docs/context/project-context.md`, `docs/context/codebase-map.md`, `docs/context/ai-autonomy-policy.md`, `docs/architecture/`; deps: WI2)
- [x] WI7 Independent audit of the roadmap delivery and fix the accepted findings (Deliverable: `docs/audits/`; deps: WI5, WI6)
- [x] WI8 Record the first green verification baseline and commit the delivery (Owner: `docs/logs/`; deps: WI7)

## Framework / Platform Reuse

- **MoonBit toolchain** (`moon` / `moonc` / `moonfmt` / `mooninfo`): build system, package manager, formatter, test runner, multi-backend compilation (wasm / wasm-gc / js / native) — never re-implement these.
- **AGE scaffold**: guides, skills shelves, doc guards (`check-doc-references`, `check-doc-timeliness`, `check-docs-garbled`), pre-commit hook, `plan-status.mjs` structural checks.
- **Local MoonBit corpus** `~/ai/moonbit`: 800 cloned repositories (official compiler/core/toolchain, community and third-party libraries) usable as primary-source evidence during research.
- **mooncakes.io API** (`https://mooncakes.io/api/v0/...`): package metadata and popularity when a library needs a dependency decision.

## Current Baseline

- AGE template installed at `~/app/nop-moonbit` (83 files), git initialised, pre-commit hook wired (`core.hooksPath=.githooks`).
- MoonBit toolchain installed (`moon 0.1.20261207` / `moonc v1.0.0-rc2`) at `~/.moon`; `moon.mod`, root `moon.pkg`, `src/lib/`, `cmd/main/` and `examples/` exist and pass `moon check --deny-warn` / `moon test --target all`（计数以 `docs/references/moonbit-guide-verification.md` 为准）。
- `docs/references/moonbit-research.md` and `docs/architecture/moonbit-dev-guide.md` exist as first drafts; the verification record is `docs/references/moonbit-guide-verification.md`.
- `docs/context/*`, `docs/architecture/*` and `docs/design/*` were filled on 2026-12-21; three independent audits ran; the first two rejected and the third accepted the fixed delivery (records in `docs/audits/`).

## Dependency Graph

```mermaid
graph LR
  WI1 --> WI2
  WI1 --> WI3
  WI3 --> WI4
  WI2 --> WI5
  WI4 --> WI5
  WI2 --> WI6
  WI5 --> WI7
  WI6 --> WI7
  WI7 --> WI8
```

## Cross-Cutting

- **Language convention**: 模板基础设施文档保持英文；`docs/references/moonbit-research.md`、`docs/architecture/moonbit-dev-guide.md` 与 roadmap/log 用中文书写，代码、API、命令与 MoonBit 关键字保持英文原文。
- **Verification is real** (AGENTS.md rule 8): every command recorded in `project-context.md` must have been executed in this repo; scoped passes are labelled as scoped.
- **The guide is not a syntax tutorial**: it targets an AI that can already write ML-family code. It must cover the traps, toolchain workflow, package layout, testing, FFI/backends, and the "do this, not that" rules that prevent silent failures.
- **Evidence over memory**: research conclusions cite a local corpus path or an official doc path; unverified claims are marked as such.

## Deep Audit Record

(empty)
