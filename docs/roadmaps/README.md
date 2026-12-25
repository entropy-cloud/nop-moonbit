# Roadmaps

## Purpose

A roadmap is a milestone index and a work-item status surface — the planning layer between owner docs and plans. Format and rules: `docs/age-guides/roadmap-authoring.md`.

- a work item is done iff its checkbox is `[x]` (closure audit passed)
- current work-in-progress is read from active plans under `docs/plans/<roadmap-slug>/`, never from a field here
- candidate work that is not yet roadmap-worthy lives as an unchecked work item or a discussion note — this directory is not a parking lot

## Current Roadmaps

| Roadmap | Scope |
| --- | --- |
| `moonbit-foundation-roadmap.md` | MoonBit 工具链/骨架、开发知识库与 AI 开发指南、模板基线适配、首次绿色基线 |
| `porting-difficulties-roadmap.md` | 四个源项目（nop 平台 / nop-chaos-flux / ERP / IoT）的移植技术难点文档与原型验证 |
| `moonbit-guide-roadmap.md` | 解析器生态与 XLang 移植调研、分门别类的 MoonBit 惯用法文档（`docs/moonbit-guide/`）与深度审计 |
| `moonbit-web-framework-roadmap.md` | MoonBit HTTP/Web/数据库/服务框架生态调研、推荐方案与示例 |
| `nop-first-batch-roadmap.md` | Nop 发布基线 + 首批 10 个已验 module 的正式化与发布就绪 |
| `nop-kernel-runtime-roadmap.md` | Nop 内核/语言/模型层与核心运行时（module map §6.1–§6.2，16 个 module） |
| `nop-data-service-roadmap.md` | Nop 持久化/ORM 与服务/查询/权限/RPC（module map §6.3–§6.4，7 个 module） |
| `nop-engines-formats-roadmap.md` | Nop 业务/复用引擎与文档格式（module map §6.5–§6.6，22 个 module） |
| `nop-ai-toolchain-roadmap.md` | Nop AI/工具链/协议（module map §6.7，6 个 module） |

## Nop Migration Roadmap Family

The `nop-*` roadmaps split the implementation of `docs/architecture/nop-moonbit-module-map.md` by independent "done" definition; they are not phases of one roadmap, and each has its own checkboxes and `docs/plans/<slug>/` directory.

- prerequisites: `nop-first-batch` is the base. Each later roadmap starts when the modules named in its own work-item `deps:` are delivered: `nop-kernel-runtime` needs the first-batch `nop-core`/`nop-xlang`/`nop-state-machine`; `nop-data-service` needs `nop-core`/`nop-eql` and the kernel `nop-serialization`/`nop-ioc` (plus first-batch `nop-postgres` for its integration slice); `nop-engines-formats` needs the first-batch/kernel modules in its header (and `nop-dao` for `nop-tcc`); `nop-ai-toolchain` needs `nop-core`/`nop-xlang` plus kernel `nop-serialization`/`nop-graph`. This is not a global serialization order. Cross-roadmap dependencies are written as `deps: <roadmap-slug> WI<n>` on the work-item line.
- module map §2 (10 first-batch modules) and §6.1–§6.7 (51 planning modules) are each carried by exactly one work item; module names/dependencies stay owned by `docs/architecture/nop-moonbit-module-map.md`.
- every roadmap closes with the same review loop: independent deep audit → AI auto-fix from that report → independent open-ended audit (`docs/skills/common/open-ended-audit-prompt.md`) → AI auto-fix. Findings follow the carrier rules in `docs/age-guides/audit-execution.md`; unfixable or human-decision items become issue/blocked records, never silent downgrades.
- review checkpoints are workload-based, not one pair per roadmap: a checkpoint runs the same deep → fix → open-ended → fix loop before a large earlier block is consumed by later milestones or when roughly six module work items have accumulated since the last checkpoint. Current placements: `nop-first-batch` after the 6-module offline core; `nop-kernel-runtime` after the 8-module data/serialization block and after the 4-module meta-model/language block; `nop-data-service` after the 4-module data-access/query foundation; `nop-engines-formats` after each of the first two 7-module blocks (rules/workflow/task and platform/data engines). The checkpoints gate the following milestone via `deps:`. `nop-ai-toolchain` keeps its single final loop: its 6 modules span independent layers, no foundation block is consumed inside the roadmap, and pre-final volume is moderate.
- the last work item of every roadmap distills reusable MoonBit design patterns and development experience into `docs/lessons/` and `docs/moonbit-guide/` (or updates `docs/architecture/moonbit-dev-guide.md` when evidence warrants), and only after that summary is reviewed does one behavior-preserving code cleanup run under the `docs/skills/common/code-refactor-discovery-prompt.md` / `docs/skills/common/code-refactor-prompt.md` guardrails, with full verification.
- every module work item must also follow `docs/architecture/nop-compatibility-and-parity-testing.md`: Nop tests/vectors are the oracle, the same semantic test/vector is kept or added on both the Nop repository and this repository under one parity ID, and parity manifests, normalized comparators, host-only/deviation carriers and both-side results are required plan/audit evidence.
- out of scope: `nop-chaos-flux`, `nop-app-erp`, `nop-app-iot` (module map §6.9) — separate roadmaps when chartered; host binding surfaces (module map §6.8) are not `nop-*` modules and get no work item here.
- publication is an ask-first protected action (`docs/context/ai-autonomy-policy.md`); the `nop-*` roadmaps stop at release readiness.

When adding a roadmap, create `docs/plans/<slug>/` in the same change and add the row here.
