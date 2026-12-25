# 2026-12-25-0900-age-guides 拆分迁移计划（AGE 指南 vs 技术规范 + 跨项目迁移工具）

> 状态：已完成（2026-12-25）。本文件是本次迁移的执行计划与记录（非 roadmap ledger 计划，不含独立审阅/验收回执；验证结果见 Acceptance / Verification 与两仓日志）。
>
> 用户目标：把原 `guides/`（docs 下）中的 AGE 工作流/记录格式规范独立为 `docs/age-guides/`，技术性规范归入 `docs/architecture/`，删除旧 `guides/` 目录；同步修改 AGE 模板仓库 `~/app/attractor-guided-engineering-template`，并编写可复用于其他项目的迁移工具。
> 语义依据：`docs/age-guides/doc-organization.md` 的 Source-Of-Truth「Current technical structure → docs/architecture」；`docs/architecture/README.md`（technical structure / cross-cutting implementation rules）；`docs/context/README.md`（context 保持最小必读，不放长指南）；`docs/design/README.md`（app-layer only，不放技术规范）。

## Current Baseline（迁移前）

- nop-moonbit：原 `guides/`（docs 下）20 个文件 = 17 个 AGE 流程/记录格式规范 + 3 个本项目技术规范（`coding-conventions.md`、`moonbit-dev-guide.md`、`nop-moonbit-naming-and-packaging.md`）。
- AGE 模板：原 `guides/`（docs 下）18 个文件 = 17 个 AGE 文档 + `coding-conventions.md`；`install-age.manifest`、`template/**`、AGENTS/README/DEVELOPMENT、`tools/**`、测试与 eval 组有大量旧目录引用。模板仓库已有与本任务无关的未提交 plugin 改动，不得触碰。
- 现有 doc gates：`node tools/check-doc-references.mjs`、`node tools/check-doc-timeliness.mjs`、`node tools/check-docs-garbled.mjs`；doc-reference checker 的 `DOC_ROOTS` 原含旧 `guides` 目录。

## Goals

1. nop-moonbit：17 个 AGE 文档 → `docs/age-guides/`；3 个技术规范 → `docs/architecture/`；旧 `guides` 目录删除；README、`doc-organization.md`、`AGENTS.md`、`docs/index.md`、`docs/context/README.md`、`docs/architecture/README.md` 与全部当前引用同步；`tools/check-doc-references.mjs` 的 `DOC_ROOTS` 更新为 `docs/age-guides`。
2. AGE 模板：同语义拆分；`install-age.manifest`、`template/**`、README/DEVELOPMENT/AGENTS/index、`tools/**`（含 eval groups/variants/测试）同步；模板仍可安装且相关测试通过。
3. 迁移工具（放在 AGE 模板 `tools/`）：`migrate-guides-layout.mjs`（Node ESM，零依赖，dry-run 默认）：
   - `--root <dir>` 指定项目；`--to-architecture <csv>` 指定从旧 guides 移入 `docs/architecture` 的文件（默认 `coding-conventions.md`）；其余旧 guides 文件 → `docs/age-guides/`；删除空的旧 guides 目录。
   - 重写仓库内文本引用：旧 guides 目录下文件路径 → 新路径、目录级旧 guides 引用 → `docs/age-guides`、Markdown 相对链接按文件新旧位置重新计算；无扩展名文本文件（`install-age.manifest`、git hooks）也纳入；工具及测试自身豁免。
   - 冲突（目标路径已存在）拒绝执行；`--check` 报告遗留旧路径；`--apply` 落盘并报告残留。
   - 配套 `tools/migrate-guides-layout.test.mjs` 覆盖移动、相对/绝对引用重写、无扩展名文件、conflict 拒绝、空列表、check、self-exempt。
4. 日志与验收：`docs/logs/2026/12-25.md` 追加记录；两仓验证结果记录在本文。

## Non-Goals

- 不修改任何 MoonBit 源码/示例/包依赖；不发布、不提交 git（用户未要求）。
- 不重写历史日志/审计/计划的事实叙述（仅做旧路径的机械更新；模板的 eval fixture 同步以适应新路径）。
- 不改变 AGE 工作流规则内容语义，只改文档归属、路径与目录说明。

## Task Route

- Type: `docs-structure-migration`（跨两个仓库的文档重排 + 通用工具）
- Owner Docs: `docs/age-guides/doc-organization.md`、`docs/architecture/README.md`、`docs/index.md`、`AGENTS.md`。

## Phase 1 — 通用迁移工具（AGE 模板）

- [x] 新增 `~/app/attractor-guided-engineering-template/tools/migrate-guides-layout.mjs`（dry-run 默认、`--apply`、`--root`、`--to-architecture`、`--check`）。
- [x] 新增 `tools/migrate-guides-layout.test.mjs`（5 tests 全绿：`node --test tools/migrate-guides-layout.test.mjs`）。
- [x] 工具在 nop-moonbit dry-run + apply：移动 20 文件（17 age + 3 architecture），更新 88 文件引用，残留旧路径 0。
- [x] 工具在 AGE 模板 dry-run + apply：移动 18 文件（17 age + 1 architecture），更新 117 文件引用，残留 0。

## Phase 2 — nop-moonbit 迁移

- [x] 迁移 `docs/age-guides/`（17 文件）、`docs/architecture/{coding-conventions,moonbit-dev-guide,nop-moonbit-naming-and-packaging}.md`，删除旧 `guides` 目录。
- [x] 重写 `docs/age-guides/README.md`（只索引 AGE 指南，引向 architecture 技术规范）、`docs/age-guides/doc-organization.md`（新增「AGE Guides vs Architecture Standards」段、新骨架、新「Upgrading From The All-In-Guides Layout」段及迁移工具说明）、`docs/architecture/README.md`（登记技术规范）、`docs/context/README.md`、`docs/index.md`、`AGENTS.md`。
- [x] `tools/check-doc-references.mjs` 等 tools 旧路径由工具自动更新；`node tools/migrate-guides-layout.mjs --root ... --check` 输出 OK。
- [x] 复核：`check-doc-references` exit 0（154 active docs）、`check-doc-timeliness` exit 0（58 docs）、`check-docs-garbled` exit 0（需用临时 git index 反映未 stage 的删除，否则其 `git ls-files` 仍列旧文件；诊断模式 exit 0）。

## Phase 3 — AGE 模板迁移

- [x] 迁移模板 `docs/age-guides/`（17 文件）+ `docs/architecture/coding-conventions.md`；更新 `install-age.manifest`、`template/install/githooks/pre-commit`、`template/AGENTS.md`、`template/docs/index.md`、`template/docs/architecture/README.md`、`docs/index.md`、`docs/architecture/README.md`、`AGENTS.md`、`README.md`、`README.zh.md`、`tools/**`、`tools/eval/groups.mjs`、eval variants（`a8` 与 shipped AGENTS 同步）。
- [x] 模板 doc gates：`check-doc-references` exit 0（98 active docs）、`check-doc-timeliness` exit 0（88 docs）、`check-docs-garbled`（临时 index）exit 0、`check-template-neutrality` exit 0。
- [x] 模板测试：`node --test` 的 install-age / install-age.integration / consumer-contract / doc-guards / workflow-contract / plan-status / dev-port（88 tests，后续扩到 98 tests 全绿）；`tools/eval/eval.test.mjs` 23/23 全绿；`plugin/nop-age/test/law-truth-table.test.mjs` 119/119 全绿；`node tools/verify-consumer.mjs` aggregate PASS。

## Phase 4 — 验收与记录

- [x] 两仓 `git status`/diff 复核：nop-moonbit 仅 docs/plan/log 相关改动 + 既有未提交内容；模板未触碰既有未提交 plugin 改动（除本任务命中的 `plugin/nop-age/assets/prompts/mission-draft.md`、`test/law-truth-table.test.mjs` 路径引用同步）。
- [x] 追加 `docs/logs/2026/12-25.md` 记录（含模板与工具）。
- [x] 报告：路径清单、迁移工具用法、验收输出、未决/限制。
- [x] 本轮不提交 git。

## Acceptance / Verification

- nop-moonbit：旧 guides 目录不存在且 `docs/age-guides` 存在；`node tools/check-doc-references.mjs` exit 0；`node tools/check-doc-timeliness.mjs` exit 0；`node tools/check-docs-garbled.mjs`（临时 index）exit 0；旧路径扫描 0（工具测试文件除外）。
- AGE 模板：`node tools/migrate-guides-layout.mjs --root . --check` OK；模板相关测试（见 Phase 3）全绿；`verify-consumer` aggregate PASS；旧路径扫描 0（迁移工具/测试自身除外）。
- 新写文件 UTF-8 无 BOM；不改无关改动。

## Risks / Rollback

- 大范围路径重写可能造成相对链接错位：工具 dry-run 先给清单，迁移后以 check-doc-references + 残留扫描兜底；已验证全绿。
- 模板仓库有未提交 plugin 改动：只操作本任务 docs/tools/template/README/AGENTS 等文件，不 `git add -A`/不提交；其余无关 plugin 改动保持原状。
- 历史记录中旧路径做机械路径更新（不改事实叙述）；eval fixture 中旧目录名同步更新以保证测试通过。
