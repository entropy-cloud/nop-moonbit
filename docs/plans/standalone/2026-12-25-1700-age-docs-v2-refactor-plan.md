---
status: superseded
mission: standalone
work-item: local:age-docs-v2-refactor
verify: [age-docs]
---

# 2026-12-25-1700-age-docs-v2-refactor-plan AGE 文档结构重构（AGE 0.2）

> Source: 2026-12-25 用户确认结论：在 AGE 模板仓库（`/Volumes/data2/app/attractor-guided-engineering-template`）与所有使用 AGE 的项目落实最终版文档结构；AGE 模板引入版本号机制并定为 0.2.0。
> Related: `docs/plans/standalone/2026-12-25-0900-guides-to-age-guides-migration-plan.md`（前序布局迁移）；执行报告：`docs/audits/2026/2026-12-25-1700-age-docs-v2-refactor-report.md`

## Supersede Rationale

- 本计划于 2026-12-25 以 pre-ledger 格式撰写并交付：当时本仓尚未采用 ledger 计划格式法，本文件无 frontmatter、无 receipt 区域。
- 工作本身已落地（AGE 0.2 分类法、`AGE_VERSION` 0.2.0、issues 契约、handbook 命名、迁移工具等；见 `docs/logs/2026/12-25.md` 与执行报告）；执行报告原存于本计划子目录，已按 `docs/age-guides/doc-organization.md` 归位到 `docs/audits/2026/2026-12-25-1700-age-docs-v2-refactor-report.md`。
- 仓库内没有任何记录携带该交付的独立 actor session id（executor/reviewer/auditor），合法 ledger 回执无法重建——只使用真实存在的 provenance，`completed` 永不写入。
- 因此转为终态 `superseded`：记录「以 pre-ledger 格式交付，被 ledger 格式法取代」。四个 receipt 区域（Execution / Draft Review Record / Verification / Closure）保持为空，不补造任何回执。
- Residual risk：该交付永久缺少独立验收证据；此缺口在本文件与承运计划 `docs/plans/standalone/2026-12-26-1610-age-guides-skills-plan.md` Phase 1 中如实记录，不做掩盖。
- 终态永不复活；重启同类工作须新建计划。

## Current Baseline（迁移前，2026-12-25 17:00 前后）

- AGE 模板：main 在 `68656cd`（后续有 docs/skills/README.md、install-age.manifest 等未提交改动——属别的进行中工作，执行前先记录/隔离，不可夹带）。文档树含 `docs/{age-guides,analysis,architecture,archive,articles,audits,bugs,context,design,discussions,examples,index.md,input,lessons,logs,plans,references,requirements,retrospectives,roadmaps,skills,testing}`；已有顶层 `guide/` 规则；`docs/issues/` 尚无参与分类学。
- 模板尚无版本号机制：无 AGE_VERSION 文件；`.age-origin.json` schema 1；`install-age.mjs` / `age-drift.mjs` 无版本字段。
- AGE 指南中仍存在旧 defect ledger 用语（audit-execution、roadmap-authoring、change-handoff-checklist、AGENTS Hard Rule 9、docs/bugs/README、docs/skills/common/* prompts）。
- 范围口径：只改 AGE 主分支（main/master）检出 + 平台内部 `ai-dev/` 文档根；所有 worktree 分支/非主分支检出不修改。`nop-entropy` 的 `docs/` 与 `docs-for-ai/` 保持原样、绝不修改；其 `ai-dev/` 纳入同一重构（专用映射，不套用 AGE 自动迁移器）。

## Goals

- 全部 AGE 主分支检出落实 AGE 0.2 文档结构（`docs/age-guides/`、顶层 `guide/`、issues 契约取代 defect ledger、handbook 命名、`docs/registries/`/`docs/generated/` 规则）。
- AGE 模板引入版本机制：`AGE_VERSION` 0.2.0、`.age-origin.json` schema 2（`ageVersion` 字段）、installer/`age-drift.mjs`/`verify-consumer.mjs` 兼容与断言。
- 每个受影响项目在自己的 `docs/logs/` 记录本仓迁移；nop-entropy 家族 `docs/`、`docs-for-ai/` 零改动。

## Non-Goals

- 不修改 `nop-entropy` 的 `docs/` 与 `docs-for-ai/`；不修改任何非主分支 worktree/feature 检出。
- 不改 roadmap/plan 状态模型；不设 `decisions/`；旧遗留目录 fix-on-touch，不批量搬迁。
- 逐项目 commit sha、已改/未改清单不跨项目汇总，只在各项目自身记录。

## Task Route

- Type: `implementation-only change`（跨多仓文档结构重构 + 版本机制）
- Owner Docs: `docs/age-guides/doc-organization.md`、`docs/age-guides/issue-writing.md`、`docs/index.md`、`AGENTS.md`。
- Skill Selection Basis: 无可复用 method/audit prompt 适用。

## Infrastructure And Config Prereqs

- 无 infra/端口/密钥/数据迁移前置；`age-docs` 验证键绑定本仓文档门禁（`node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking`）。

## Phase 1 — Historical Record：冻结与盘点

- [x] Fix: 快照模板 & nop-moonbit git status（隔离既有未提交改动）；生成 `age-roots.json` 与 `ai-dev-roots.json`（含主分支判定与 immutable 路径清单：nop-entropy 家族 `docs/`、`docs-for-ai/`）。
- [x] Fix: 产出 ai-dev → AGE docs 映射表，交 owner 评审后再实施。

## Phase 2 — Historical Record：AGE 模板 0.2（结构 + 版本机制）

- [x] Fix: 完整目录结构规划写入 `doc-organization.md`（现在时、无变更叙事、删 defect ledger 示例）；修模板与 nop-moonbit 副本漂移。
- [x] Fix: AGE 指南全链替换 defect ledger 措辞；新增 `docs/age-guides/issue-writing.md` 契约权威 + README/AGENTS routing。
- [x] Fix: docs/handbook 命名全模板替换（文档语义/角色表、AGENTS、index、模板 payload、迁移工具 flag、测试、既有目录）。
- [x] Fix: 版本机制 0.2.0：`AGE_VERSION` 文件、`install-age.manifest` 拷贝、`install-age.mjs` 写 origin schema 2（`ageVersion` 字段）、`age-drift.mjs` 兼容 schema 1、`verify-consumer.mjs`/doc-guards 断言、迁移工具版本检测、README/START-HERE/docs/index 版本说明、模板自身 dogfood。
- [x] Proof: 模板自测 `node --test`、`verify-consumer`、`check-template-neutrality`、doc gates 通过。

## Phase 3 — Historical Record：nop-moonbit dogfood

- [x] Fix: 同套 docs 结构修改写入本仓；补齐 `.age-origin.json` ageVersion；更新索引/工具/日志。
- [x] Proof: 本仓 doc gates（references/timeliness/garbled）通过，结果记录于本仓日志。

## Phase 4 — Historical Record：全量 AGE 项目迁移 + nop-entropy ai-dev 专项

- [x] Fix: 按 `age-roots.json` 逐根迁移，仅主分支检出；worktree/feature 分支一律跳过、零修改（合并回主分支后自然继承）。
- [x] Fix: 逐项目落实 handbook 改名、issues 引入、registries/generated 规则、references provenance 校正、旧 guides 遗留补迁、AGE_VERSION 写入、AGENTS/index 对齐；每项目各自 `docs/logs/` 记录。
- [x] Fix: nop-entropy `ai-dev/` 按映射表重构（`ai-dev/issues/`、`ai-dev/handbook/`、`ai-dev/registries/`、`ai-dev/generated/` 等 + README/AGENTS 路由）；其既有 `docs/` 与 `docs-for-ai/` 零 diff。

## Phase 5 — Historical Record：账本/遗留清理与一致性

- [x] Fix: nop-app-erp 机器台账迁 `docs/registries/issues/`；既有 annotations/generated 台账按项目登记，不强制搬迁。
- [x] Proof: 全 fleet gate 与 HEAD 基线比对零新增失败；`migrate --check`；origin/AGE_VERSION 一致性；nop-entropy `docs/`、`docs-for-ai/` 零 diff 检查。

## Phase 6 — Historical Record：收尾审计与交付

- [x] Fix: 模板仓提交 AGE 0.2 迁移（AGE_VERSION 0.2.0、schema 2、issue-writing、handbook 命名、doc-organization、迁移工具与测试）；34 个 AGE 主分支根全部处理（含 1 个初始 unborn main）。
- [x] Fix: 执行报告落盘（现 `docs/audits/2026/2026-12-25-1700-age-docs-v2-refactor-report.md`）；遗留/边界按 fix-on-touch 与既有基线记录；并行 dirty 改动未夹带。

## Execution

## Draft Review Record

## Verification

## Closure

## Deferred But Adjudicated

### 独立验收证据缺失（pre-ledger 交付的永久缺口）

- Classification: `watch-only residual`
- Why Not Blocking Closure: 本计划为终态 `superseded` 的历史记录，不进入 ledger 交付通道；交付事实由 `docs/logs/2026/12-25.md`、执行报告与各项目自身日志承载，AGE 0.2 结构现状可由 `node tools/check-doc-references.mjs` 直接复核。
- Successor Required: `no`
