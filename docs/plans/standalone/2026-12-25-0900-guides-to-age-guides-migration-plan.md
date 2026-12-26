---
status: superseded
mission: standalone
work-item: local:age-guides-layout-migration
verify: [age-docs]
---

# 2026-12-25-0900-guides-to-age-guides-migration-plan AGE Guides Layout Migration（guides/ 拆分为 age-guides + architecture + 跨项目迁移工具）

> Source: 用户 2026-12-25 目标：把原 `guides/`（docs 下）中的 AGE 工作流/记录格式规范独立为 `docs/age-guides/`，技术性规范归入 `docs/architecture/`，删除旧 `guides/` 目录；同步修改 AGE 模板仓库 `~/app/attractor-guided-engineering-template`，并编写可复用于其他项目的迁移工具。
> Related: `docs/plans/standalone/2026-12-25-1700-age-docs-v2-refactor-plan.md`（后续 0.2 重构）
>
> 语义依据：`docs/age-guides/doc-organization.md` 的 Source-Of-Truth「Current technical structure → docs/architecture」；`docs/architecture/README.md`（technical structure / cross-cutting implementation rules）；`docs/context/README.md`（context 保持最小必读，不放长指南）；`docs/design/README.md`（app-layer only，不放技术规范）。

## Supersede Rationale

- 本计划于 2026-12-25 以 pre-ledger 格式撰写并交付：当时本仓尚未采用 ledger 计划格式法，本文件无 frontmatter、无 receipt 区域。
- 工作本身已落地（`docs/age-guides/` 布局存在、迁移工具与模板同步交付），结果记录在 `docs/logs/2026/12-25.md` 与（后续 0.2 计划的）执行报告。
- 仓库内没有任何记录携带该交付的独立 actor session id（executor/reviewer/auditor），合法 ledger 回执无法重建——只使用真实存在的 provenance，`completed` 永不写入。
- 因此转为终态 `superseded`：记录「以 pre-ledger 格式交付，被 ledger 格式法取代」。四个 receipt 区域（Execution / Draft Review Record / Verification / Closure）保持为空，不补造任何回执。
- Residual risk：该交付永久缺少独立验收证据；此缺口在本文件与承运计划 `docs/plans/standalone/2026-12-26-1610-age-guides-skills-plan.md` Phase 1 中如实记录，不做掩盖。
- 终态永不复活；重启同类工作须新建计划。

## Current Baseline（迁移前）

- nop-moonbit：原 `guides/`（docs 下）20 个文件 = 17 个 AGE 流程/记录格式规范 + 3 个本项目技术规范（`coding-conventions.md`、`moonbit-dev-guide.md`、`nop-moonbit-naming-and-packaging.md`）。
- AGE 模板：原 `guides/`（docs 下）18 个文件 = 17 个 AGE 文档 + `coding-conventions.md`；`install-age.manifest`、`template/**`、AGENTS/README/DEVELOPMENT、`tools/**`、测试与 eval 组有大量旧目录引用。模板仓库已有与本任务无关的未提交 plugin 改动，不得触碰。
- 现有 doc gates：`node tools/check-doc-references.mjs`、`node tools/check-doc-timeliness.mjs`、`node tools/check-docs-garbled.mjs`；doc-reference checker 的 `DOC_ROOTS` 原含旧 `guides` 目录。

## Goals

1. nop-moonbit：17 个 AGE 文档 → `docs/age-guides/`；3 个技术规范 → `docs/architecture/`；旧 `guides` 目录删除；README、`doc-organization.md`、`AGENTS.md`、`docs/index.md`、`docs/context/README.md`、`docs/architecture/README.md` 与全部当前引用同步；`tools/check-doc-references.mjs` 的 `DOC_ROOTS` 更新为 `docs/age-guides`。
2. AGE 模板：同语义拆分；`install-age.manifest`、`template/**`、README/DEVELOPMENT/AGENTS/index、`tools/**`（含 eval groups/variants/测试）同步；模板仍可安装且相关测试通过。
3. 迁移工具（放在 AGE 模板 `tools/`）：`migrate-guides-layout.mjs`（Node ESM，零依赖，dry-run 默认）：`--root <dir>` 指定项目；`--to-architecture <csv>` 指定从旧 guides 移入 `docs/architecture` 的文件；其余旧 guides 文件 → `docs/age-guides/`；删除空的旧 guides 目录；重写仓库内文本引用；冲突拒绝执行；`--check` 报告遗留旧路径；`--apply` 落盘。配套测试覆盖移动、引用重写、conflict 拒绝等。
4. 日志与验收：`docs/logs/2026/12-25.md` 追加记录；两仓验证结果记录在原计划正文（现并入下方 Historical Record）。

## Non-Goals

- 不修改任何 MoonBit 源码/示例/包依赖；不发布、不提交 git（用户未要求）。
- 不重写历史日志/审计/计划的事实叙述（仅做旧路径的机械更新）。
- 不改变 AGE 工作流规则内容语义，只改文档归属、路径与目录说明。

## Task Route

- Type: `implementation-only change`（跨两个仓库的文档重排 + 通用工具）
- Owner Docs: `docs/age-guides/doc-organization.md`、`docs/architecture/README.md`、`docs/index.md`、`AGENTS.md`。
- Skill Selection Basis: 无可复用 method/audit prompt 适用。

## Infrastructure And Config Prereqs

- 无 infra/端口/密钥/数据迁移前置；`age-docs` 验证键绑定本仓文档门禁（`node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking`）。

## Phase 1 — Historical Record：通用迁移工具（AGE 模板）

- [x] Fix: 新增 `~/app/attractor-guided-engineering-template/tools/migrate-guides-layout.mjs`（dry-run 默认、`--apply`、`--root`、`--to-architecture`、`--check`）。
- [x] Fix: 新增 `tools/migrate-guides-layout.test.mjs`（5 tests，`node --test tools/migrate-guides-layout.test.mjs`）。
- [x] Fix: 工具在 nop-moonbit dry-run + apply：移动 20 文件（17 age + 3 architecture），更新 88 文件引用，残留旧路径 0。
- [x] Fix: 工具在 AGE 模板 dry-run + apply：移动 18 文件（17 age + 1 architecture），更新 117 文件引用，残留 0。

## Phase 2 — Historical Record：nop-moonbit 迁移

- [x] Fix: 迁移 `docs/age-guides/`（17 文件）、`docs/architecture/{coding-conventions,moonbit-dev-guide,nop-moonbit-naming-and-packaging}.md`，删除旧 `guides` 目录。
- [x] Fix: 重写 `docs/age-guides/README.md`、`docs/age-guides/doc-organization.md`、`docs/architecture/README.md`、`docs/context/README.md`、`docs/index.md`、`AGENTS.md`。
- [x] Fix: `tools/check-doc-references.mjs` 等 tools 旧路径由工具自动更新；`node tools/migrate-guides-layout.mjs --root ... --check` 输出 OK。
- [x] Proof: 当时复核 `check-doc-references` exit 0（154 active docs）、`check-doc-timeliness` exit 0（58 docs）、`check-docs-garbled`（临时 index）exit 0。

## Phase 3 — Historical Record：AGE 模板迁移

- [x] Fix: 迁移模板 `docs/age-guides/`（17 文件）+ `docs/architecture/coding-conventions.md`；更新 `install-age.manifest`、`template/install/githooks/pre-commit`、`template/AGENTS.md`、`template/docs/index.md`、`template/docs/architecture/README.md`、`docs/index.md`、`docs/architecture/README.md`、`AGENTS.md`、`README.md`、`README.zh.md`、`tools/**`、`tools/eval/groups.mjs`、eval variants（`a8` 与 shipped AGENTS 同步）。
- [x] Proof: 模板 doc gates：`check-doc-references` exit 0（98 active docs）、`check-doc-timeliness` exit 0（88 docs）、`check-docs-garbled`（临时 index）exit 0、`check-template-neutrality` exit 0。
- [x] Proof: 模板测试：`node --test` 的 install-age / install-age.integration / consumer-contract / doc-guards / workflow-contract / plan-status / dev-port（后续扩到 98 tests 全绿）；`tools/eval/eval.test.mjs` 23/23；`plugin/nop-age/test/law-truth-table.test.mjs` 119/119；`node tools/verify-consumer.mjs` aggregate PASS。

## Phase 4 — Historical Record：验收与记录

- [x] Proof: 两仓 `git status`/diff 复核：nop-moonbit 仅 docs/plan/log 相关改动 + 既有未提交内容；模板未触碰既有未提交 plugin 改动。
- [x] Fix: 追加 `docs/logs/2026/12-25.md` 记录（含模板与工具）；本轮不提交 git。

## Execution

## Draft Review Record

## Verification

## Closure

## Deferred But Adjudicated

### 独立验收证据缺失（pre-ledger 交付的永久缺口）

- Classification: `watch-only residual`
- Why Not Blocking Closure: 本计划为终态 `superseded` 的历史记录，不进入 ledger 交付通道；交付事实由 `docs/logs/2026/12-25.md` 与 AGE 模板仓自身记录承载，layout 现状可由 `node tools/check-doc-references.mjs` 直接复核。
- Successor Required: `no`
