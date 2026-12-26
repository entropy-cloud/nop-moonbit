---
status: active
mission: moonbit-foundation
work-item: M3-WI6+WI7+WI8
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-21-2350-template-baseline-closeout-plan 模板基线与审计收口

> Source: `docs/roadmaps/moonbit-foundation-roadmap.md`
> Related: `docs/plans/moonbit-foundation/2026-12-21-2310-moonbit-foundation-bootstrap-plan.md`（Plan A：骨架、研究、指南、样例）

## Current Baseline

- context 三件套已填（project-context 有真实验证命令；codebase-map 有真实入口；ai-autonomy-policy 有 Reviewer Availability=`subagent` 与 Protected Areas）。
- `docs/architecture/*`、`docs/design/*`、`docs/requirements/*` 已填，无 `## Fill In` 残留；不适用的两个通用骨架文件已删除。
- `docs/audits/2026/2026-12-21-closure-audit.md` 与 `docs/logs/2026/12-21-moonbit-foundation.md` 已落地；`docs/roadmaps/README.md` 指向本 roadmap。
- 独立审计已跑两轮，均为 reject；计划仍未激活，roadmap 仍未勾选。

## Goals

- context 三件套与 architecture/design 基线描述本项目的真实状态。
- 独立审计有 dispatch/rejected 或 dispatch/accepted 配对记录，findings 有处置。
- `docs/logs/2026/12-21-moonbit-foundation.md` 记录首个绿色基线。
- roadmap 的 WI 勾选与真实证据一致。

## Non-Goals

- 不重写 MoonBit 工具链或 AGE 模板本身。
- 不新增业务功能；本计划只做基线文档与收口。

## Task Route

- Type: `architecture change` + `verification or audit work`
- Owner Docs: `docs/context/`、`docs/architecture/`、`docs/design/`、`docs/logs/`
- Skill Selection Basis: 审计使用 `docs/skills/common/closure-audit-prompt.md` 与 `docs/skills/common/age-practice-gap-audit-prompt.md`。

## Decisions

- **审计层级**：moonbit-foundation roadmap 尚未触发 mission-level deep audit（`audit-rounds: 0`），本次是 plan-level closure audit。
- **actor id**：运行时未暴露 session id，receipt 使用逻辑 actor id `lead` / `subagent:<name>`；这是可移植证据，不是身份认证。
- **roadmap 勾选**：只有闭包审计接受后才由 coordinator 写入；executor 不自行勾选。

## Infrastructure And Config Prereqs

- 工具链：`export PATH="$HOME/.moon/bin:$PATH"`（`~/.moon`）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs` |

## Phase 1 — Context Baseline

Targets: `docs/context/project-context.md`, `docs/context/codebase-map.md`, `docs/context/ai-autonomy-policy.md`

- [x] Add: `codebase-map.md` 填入口、常见变更路由、脆弱文件
- [x] Add: `ai-autonomy-policy.md` 填 Reviewer Availability（`subagent`）与 Protected Areas
- [x] Proof: `project-context.md` 的验证命令与 `docs/input/project-scan.md` 一致

Exit Criteria:

- [x] context 三件套无 `<...>` 占位符（模板示例除外）
- [x] `codebase-map.md` 中每个路径在仓库里真实存在

## Phase 2 — Architecture And Design Baseline

Targets: `docs/architecture/`, `docs/design/`, `docs/index.md`, `docs/roadmaps/README.md`

- [x] Add: architecture 的 README / project-vision / system-baseline / module-boundaries 填成真实描述
- [x] Add: design 的 README / app-overview / domain-design-guidelines / feature-inventory / flow-overview / roles-and-permissions 填成真实工作流
- [x] Proof: `node tools/check-doc-references.mjs` 与 `node tools/check-doc-timeliness.mjs` 通过

Exit Criteria:

- [x] 架构/设计文档描述当前真实状态
- [x] 两个 doc guard 通过

## Phase 3 — Independent Audit And Findings

Targets: `docs/audits/`

- [x] Proof: 记录 dispatch 行，再派发独立子代理按 `docs/skills/common/closure-audit-prompt.md` 审计 Plan A + Plan B 的交付
- [x] Fix: findings 逐条落地（有则修，无则写 `findings=none`）
- [x] Add: 审计记录存 `docs/audits/`

Exit Criteria:

- [x] 审计有 dispatch/accepted 或 dispatch/rejected 配对，审计者 ≠ executor
- [x] findings 全部落地或被裁定（处置记录见 `docs/audits/` 与顶层 `## Deferred But Adjudicated`）
- [x] 冷启动问题（新会话能否只读指南闭环）有明确结论

## Phase 4 — Baseline Log And Delivery Prep

Targets: `docs/logs/`, `docs/roadmaps/moonbit-foundation-roadmap.md`

- [x] Add: `docs/logs/2026/12-21-moonbit-foundation.md` 聚合日志：交付内容、验证命令与结果、遗留风险、bug/lesson 评估结论
- [x] Add: （coordinator 动作，非 executor）按审计结论勾选 roadmap WI 复选框（只勾已通过审计的项）
- [x] Proof: 最终重跑完整验证并记录
- [x] Add: 交付准备：`git status --porcelain` 清单 + 提交说明写入日志；提交由 coordinator 在用户确认后执行

Exit Criteria:

- [x] 所有验证命令真实通过，日志中记录计数
- [x] roadmap 勾选状态与证据一致（若审计未接受则保持未勾选）
- [x] `git status` 中每个改动文件都归入本次交付说明

## Execution

- Executor: executor-1
- 说明：用户直接要求在本次会话执行 roadmap；运行时未暴露 session id，`lead` 是逻辑 actor id（可移植证据，不是身份认证）。独立审计由子代理完成。

## Draft Review Record

- dispatch review #review-2026-12-21-template-baseline-closeout-1-9c4e2a71 to plan-reviewer-2
- 2026-12-21：iteration 1，共识 reject #review-2026-12-21-template-baseline-closeout-1-9c4e2a71
- 补记说明：review 由会话直接触发，dispatch 行与 id 在收到结论后补记。
- dispatch review #review-2026-12-21-template-baseline-closeout-2-6d0f3b92 to plan-reviewer-3
- 2026-12-22：iteration 2，共识 reject #review-2026-12-21-template-baseline-closeout-2-6d0f3b92
- dispatch review #review-2026-12-21-template-baseline-closeout-3-40e9b6d8 to plan-reviewer-4
- 2026-12-22：iteration 3，共识 pass #review-2026-12-21-template-baseline-closeout-3-40e9b6d8

## Verification

- payload 5d39fa85c238784a59e215d89e56843c194bc0ea608f13ba3b3e03f6676d846d base=565b74161850997dcf18ca3250ff834b9a7101be paths=[".github/workflows/check.yml",".gitignore","README.mbt.md","cmd/main/main.mbt","cmd/main/moon.pkg","docs/architecture/api-response-conventions.md","docs/architecture/integration-and-transaction-patterns.md","docs/architecture/module-boundaries.md","docs/architecture/project-vision.md","docs/architecture/system-baseline.md","docs/audits/2026-12-21-closure-audit.md","docs/context/ai-autonomy-policy.md","docs/context/codebase-map.md","docs/context/project-context.md","docs/design/app-overview.md","docs/design/domain-design-guidelines.md","docs/design/feature-inventory.md","docs/design/flow-overview.md","docs/design/roles-and-permissions.md","docs/architecture/moonbit-dev-guide.md","docs/index.md","docs/input/project-scan.md","docs/lessons/01-verify-normative-claims-with-the-compiler.md","docs/lessons/README.md","docs/logs/2026/12-21-moonbit-foundation.md","docs/plans/moonbit-foundation/2026-12-21-2310-moonbit-foundation-bootstrap-plan.md","docs/plans/moonbit-foundation/2026-12-21-2350-template-baseline-closeout-plan.md","docs/references/moonbit-guide-verification.md","docs/references/moonbit-research.md","docs/requirements/mvp.md","docs/requirements/product-baseline.md","docs/requirements/product-scope.md","docs/roadmaps/README.md","docs/roadmaps/moonbit-foundation-roadmap.md","docs/roadmaps/onboarding-roadmap.md","examples/basics/basics.mbt","examples/basics/moon.pkg","examples/c_ffi/c_ffi.mbt","examples/c_ffi/moon.pkg","examples/c_ffi/stub.c","examples/concurrency/concurrency_test.mbt","examples/concurrency/moon.pkg","examples/errors/errors.mbt","examples/errors/moon.pkg","examples/js_interop/js_interop.mbt","examples/js_interop/moon.pkg","examples/packages/app/main.mbt","examples/packages/app/moon.pkg","examples/packages/lib/math.mbt","examples/packages/lib/math_test.mbt","examples/packages/lib/math_wbtest.mbt","examples/packages/lib/moon.pkg","examples/registry/README.md","examples/registry/moon.mod","examples/registry/moon.pkg","examples/registry/registry.mbt","examples/testing/moon.pkg","examples/testing/testing.mbt","examples/testing/testing_test.mbt","examples/traits/moon.pkg","examples/traits/traits.mbt","moon.mod","moon.pkg","src/lib/backoff.mbt","src/lib/backoff_test.mbt","src/lib/backoff_wbtest.mbt","src/lib/moon.pkg"]

- pass moon-check 2026-12-22-0035 exit=0 payload=5d39fa85c238784a59e215d89e56843c194bc0ea608f13ba3b3e03f6676d846d
- pass moon-test 2026-12-22-0035 exit=0 payload=5d39fa85c238784a59e215d89e56843c194bc0ea608f13ba3b3e03f6676d846d
- pass age-docs 2026-12-22-0035 exit=0 payload=5d39fa85c238784a59e215d89e56843c194bc0ea608f13ba3b3e03f6676d846d
- pass moon-check 2026-12-22-0710 exit=0 payload=5d39fa85c238784a59e215d89e56843c194bc0ea608f13ba3b3e03f6676d846d
- pass moon-test 2026-12-22-0710 exit=0 payload=5d39fa85c238784a59e215d89e56843c194bc0ea608f13ba3b3e03f6676d846d
- pass age-docs 2026-12-22-0710 exit=0 payload=5d39fa85c238784a59e215d89e56843c194bc0ea608f13ba3b3e03f6676d846d

## Closure

- dispatch audit #audit-2026-12-21-moonbit-foundation-1-3f9c2a7e to closure-auditor
- rejected #audit-2026-12-21-moonbit-foundation-1-3f9c2a7e: 见 `docs/audits/2026/2026-12-21-closure-audit.md`（F1–F17；blocking F1–F4）。
- dispatch audit #audit-2026-12-21-2026-12-21-2350-template-baseline-closeout-plan-2-a91d3f07 to closure-auditor-2
- rejected #audit-2026-12-21-2026-12-21-2350-template-baseline-closeout-plan-2-a91d3f07: 第二轮审计 reject（唯一 blocking 为 §5 配方；计划状态面仍未接受）。
- dispatch audit #audit-2026-12-21-2026-12-21-2350-template-baseline-closeout-plan-3-62d4f8a0 to closure-auditor-3
- accepted #audit-2026-12-21-2026-12-21-2350-template-baseline-closeout-plan-3-62d4f8a0: pass - context/architecture/design 基线与日志、审计、roadmap 状态诚实且无伪造接受；残余 P2 同 Plan A，Phase 3/4 的整改与交付项由协调者接受后收尾。
- dispatch audit #audit-2026-12-21-2026-12-21-2350-template-baseline-closeout-plan-4-b83e5a19 to closure-auditor-4
- accepted #audit-2026-12-21-2026-12-21-2350-template-baseline-closeout-plan-4-b83e5a19: pass - payload verified against staged tree payload=5d39fa85c238784a59e215d89e56843c194bc0ea608f13ba3b3e03f6676d846d ownership=whole-files

## Deferred But Adjudicated

### Executor 曾与 coordinator 同一 actor（已解决）

- Classification: `watch-only residual`
- Why Not Blocking Closure: 用户澄清 subagent 可执行，计划已改为 `Executor: executor-1`；roadmap 勾选仍由 coordinator 在审计接受后写入。
- Successor Required: `no`

### Delivery commit 未在本计划内执行

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: 提交是 coordinator 在用户确认后的动作；本计划交付工作树、日志和审计记录。
- Successor Required: `no`

### 日志路径与早期计划原文不同

- Classification: `watch-only residual`
- Why Not Blocking Closure: 实际日志按 roadmap-scoped 命名规则写在 `docs/logs/2026/12-21-moonbit-foundation.md`。
- Successor Required: `no`
