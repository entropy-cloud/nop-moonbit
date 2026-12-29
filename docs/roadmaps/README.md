# Roadmaps

## Purpose

A roadmap is a milestone index and a work-item status surface — the planning layer between owner docs and plans. Format and rules: `docs/age-guides/roadmap-authoring.md`.

- a work item is done iff its checkbox is `[x]` (closure audit passed)
- current work-in-progress is read from active plans under `docs/plans/<roadmap-slug>/`, never from a field here
- candidate work that is not yet roadmap-worthy lives as an unchecked work item or a discussion note — this directory is not a parking lot

## Current Roadmaps

| ID | Roadmap | Scope |
| --- | --- | --- |
| R01 | `moonbit-foundation-roadmap.md` | MoonBit 工具链/骨架、开发知识库与 AI 开发指南、模板基线适配、首次绿色基线 |
| R02 | `porting-difficulties-roadmap.md` | 四个源项目（nop 平台 / nop-chaos-flux / ERP / IoT）的移植技术难点文档与原型验证 |
| R03 | `moonbit-guide-roadmap.md` | 解析器生态与 XLang 移植调研、分门别类的 MoonBit 惯用法文档（`docs/moonbit-guide/`）与深度审计 |
| R04 | `moonbit-web-framework-roadmap.md` | MoonBit HTTP/Web/数据库/服务框架生态调研、推荐方案与示例 |
| R05 | `nop-first-batch-roadmap.md` | Nop 发布基线 + 首批 10 个已验 module 的正式化与发布就绪 |
| R06 | `nop-kernel-runtime-roadmap.md` | Nop 内核/语言/模型层与核心运行时（module map §6.1–§6.2，16 个 module） |
| R07 | `nop-data-service-roadmap.md` | Nop 持久化/ORM 与服务/查询/权限/RPC（module map §6.3–§6.4，7 个 module） |
| R08 | `nop-engines-formats-roadmap.md` | Nop 业务/复用引擎与文档格式（module map §6.5–§6.6，22 个 module） |
| R09 | `nop-ai-toolchain-roadmap.md` | Nop AI/工具链/协议（module map §6.7，6 个 module） |
| R10 | `nop-compat-suite-roadmap.md` | 跨实现 Nop 兼容性测试套件 `nop-compat`：schema/runner/语料/record 流程，先在 `nop-moonbit` 孵化，成熟后迁移至 `nop-entropy` 的 `nop-compat` 模块组 |
| R11 | `nop-dsl-compat-roadmap.md` | Nop 外部 DSL/配置/VFS/元模型/语言/模板与 CLI 通道兼容 |
| R12 | `nop-model-compat-roadmap.md` | 固定 pin 全量内置模型/资源（49 families、11008 items、162 ORM）加载/校验/生成外部契约兼容 |
| R13 | `nop-engine-compat-roadmap.md` | Nop 业务引擎 DSL 运行语义与交换格式/文档/报表兼容 |
| R14 | `nop-orm-compat-roadmap.md` | Nop ORM 运行时/session/事务/租户/逻辑删除/分片与 EQL/DQL 兼容 |
| R15 | `nop-db-schema-compat-roadmap.md` | Nop 数据库方言/DDL/迁移/真实驱动与 162 ORM 全量数据库层验收 |
| R16 | `nop-service-runtime-compat-roadmap.md` | Nop 运行时装配/BizModel/三层权限/租户/错误/事务副作用兼容 |
| R17 | `nop-api-compat-roadmap.md` | Nop GraphQL/REST/JSON-RPC/`/px/`/typed RPC 与 HTTP 宿主/进程隔离端到端兼容 |
| R18 | `nop-parity-acceptance-roadmap.md` | MoonBit 兼容 adapter/报告/覆盖矩阵、Nop 侧套件扩容换钉、live carrier 与最终全边界兼容验收 |
| R19 | `nop-reference-acceptance-roadmap.md` | 连续参考实现验收：声明宿主矩阵、J1–J4 参考旅程、未归属边界面的 owner/carrier 与 gap 回传循环 |

> Slug 映射（已登记不一致，per `docs/issues/ISS-0038-web-frameworks-plans-slug.md` 与 `docs/plans/standalone/2026-12-26-1520-status-truth-receipts-plan.md` Phase 4）：`moonbit-web-framework-roadmap.md` 的 plans 目录是 `docs/plans/web-frameworks/`（frontmatter `mission: web-frameworks`），而非 slug 推导的 `docs/plans/moonbit-web-framework/`——roadmap 已完结，不改名；该 roadmap 的历史工作项行标签为 `W1–W11`（偏离 `WI<n>` 惯例，属同一次登记残留）。

## Nop Migration Roadmap Family

The `nop-*` roadmaps split the implementation of `docs/architecture/nop-moonbit-module-map.md` by independent "done" definition; they are not phases of one roadmap, and each has its own checkboxes and `docs/plans/<slug>/` directory.

Family identity and dependency directions are owned by `docs/architecture/nop-roadmap-topology.md`; product-level reference usability, the declared host matrix and continuous acceptance are owned by `docs/architecture/nop-reference-acceptance.md`.

- prerequisites: `nop-first-batch` is the base. Each later roadmap starts when the modules named in its own work-item `deps:` are delivered: `nop-kernel-runtime` needs the first-batch `nop-core`/`nop-xlang`/`nop-state-machine`; `nop-data-service` needs `nop-core`/`nop-eql` and the kernel `nop-serialization`/`nop-ioc` (plus first-batch `nop-postgres` for its integration slice); `nop-engines-formats` needs the first-batch/kernel modules in its header (and `nop-dao` for `nop-tcc`); `nop-ai-toolchain` needs `nop-core`/`nop-xlang` plus kernel `nop-serialization`/`nop-graph`. This is not a global serialization order. Cross-roadmap dependencies are written as `deps: <roadmap-slug> WI<n>` on the work-item line.
- module map §2 (10 first-batch modules) and §6.1–§6.7 (51 planning modules) are each carried by exactly one work item; module names/dependencies stay owned by `docs/architecture/nop-moonbit-module-map.md`.
- every roadmap closes with the same review loop: independent deep audit → AI auto-fix from that report → independent open-ended audit (`docs/skills/common/open-ended-audit-prompt.md`) → AI auto-fix. Findings follow the carrier rules in `docs/age-guides/audit-execution.md`; unfixable or human-decision items become issue/blocked records, never silent downgrades.
- review checkpoints are workload-based, not one pair per roadmap: a checkpoint runs the same deep → fix → open-ended → fix loop before a large earlier block is consumed by later milestones or when roughly six module work items have accumulated since the last checkpoint. Current placements: `nop-first-batch` after the 6-module offline core; `nop-kernel-runtime` after the 8-module data/serialization block and after the 4-module meta-model/language block; `nop-data-service` after the 4-module data-access/query foundation; `nop-engines-formats` after each of the first two 7-module blocks (rules/workflow/task and platform/data engines). The checkpoints gate the following milestone via `deps:`. `nop-ai-toolchain` keeps its single final loop: its 6 modules span independent layers, no foundation block is consumed inside the roadmap, and pre-final volume is moderate.
- the last work item of every roadmap distills reusable MoonBit design patterns and development experience into `docs/lessons/` and `docs/moonbit-guide/` (or updates `docs/architecture/moonbit-dev-guide.md` when evidence warrants), and only after that summary is reviewed does one behavior-preserving code cleanup run under the `docs/skills/common/code-refactor-discovery-prompt.md` / `docs/skills/common/code-refactor-prompt.md` guardrails, with full verification.
- compatibility claims follow `docs/architecture/nop-compatibility-scope.md` (external REST/GraphQL/RPC calls, loaded DSL/model/template/config files, persistence/exchange formats; internal class/method APIs such as XNode methods and internal unit tests are not compatibility targets) and are accepted only by passing the applicable active cases of a pinned `nop-compat` suite version (`docs/architecture/nop-compat-suite.md`; contribution/verification rules in `docs/architecture/nop-compatibility-and-parity-testing.md`). The suite is incubated in `nop-moonbit` (its own `nop-compat-suite-roadmap.md`), then migrated to `nop-entropy`'s `nop-compat` Maven module group once mature; Nop reference records inputs/expected, ports only verify with reused files.
- out of scope: `nop-chaos-flux`, `nop-app-erp`, `nop-app-iot` (module map §6.9) — separate roadmaps when chartered; host binding surfaces (module map §6.8) are not `nop-*` modules and are outside this module-delivery family, but the required product/host carrier and provider accountability are owned by R19 (`nop-reference-acceptance-roadmap.md`).
- publication is an ask-first protected action (`docs/context/ai-autonomy-policy.md`); the `nop-*` roadmaps stop at release readiness.

## Nop Compatibility Roadmap Family

`nop-*-compat-roadmap.md` 与 `nop-parity-acceptance-roadmap.md` 组成外部兼容家族：它们不重复 `nop-kernel-runtime`/`nop-data-service`/`nop-engines-formats`/`nop-ai-toolchain` 的 module 交付 WI，而是以 `docs/architecture/nop-compatibility-scope.md` 的外部边界为验收面，补齐模块之上的兼容语义、驱动/模型契约与固定版本 `nop-compat` 套件证据；每个 roadmap 有独立完成定义与 `docs/plans/<slug>/` 目录，跨 roadmap 依赖写 `deps: <slug> WI<n>`。

- 验收权威：`docs/architecture/nop-compat-suite.md` 与 `docs/architecture/nop-compatibility-and-parity-testing.md`；兼容声明只由固定 suiteVersion 的全部适用 active cases 为 `pass` 成立，`not-run` 必须带合法 reason 与唯一 carrier。
- 套件归属：`nop-compat/suite/` 是 Nop 侧 canonical 套件的只读镜像，本仓禁止修改；扩容/换钉由 `nop-parity-acceptance` 按 Nop 侧流程执行。
- 数据库层硬门槛：固定 pin 的全部 162 个内置 `*.orm.xml` 及引用资源全量加载/校验，并在每个声明方言生成等价 schema/DDL/迁移可观察结果（`nop-model-compat` WI2 + `nop-db-schema-compat` WI6/WI13）。
- 执行前置：`nop-parity-acceptance` WI1–WI3 的 adapter/report/覆盖矩阵框架；各能力 WI 的模块前置见其 Header 与行内 `deps:`。每个 roadmap 同样以独立深度审核 → 修复 → 独立开放式审核 → 修复 → 经验沉淀/清理收口。

## Cross-Roadmap Priority

`R01`–`R19` are the stable identities registered in the table above; an identifier is not a priority, a version or a global serial order. Default selection follows the existing Next-Work Selection Rule in `docs/context/ai-autonomy-policy.md`: the user-named roadmap — or, when none is named, the roadmap whose scope best matches the request — supplies the candidate; among candidates, the row order of the Current Roadmaps table above is the priority order; completed roadmaps are skipped. No roadmap has a special historical priority outside that row order, and numeric identifiers impose no serialization.

The inline work-item `deps:` annotation is always a hard eligibility constraint; the row order only decides the default choice when no task is named. `R19` (`nop-reference-acceptance`) is a continuous acceptance lane whose own work items are eligible; it is not a prerequisite for any other roadmap, and its failures return to the owning roadmap per the gap-return rule in `docs/architecture/nop-roadmap-topology.md` and `docs/architecture/nop-reference-acceptance.md`.

When adding a roadmap, create `docs/plans/<slug>/` in the same change, append the next unused `R` identifier with its row above (never renumber or reorder existing rows), and register its owner docs in the top-level and architecture routers.
