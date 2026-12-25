---
status: active
mission: porting-difficulties
work-item: M1-WI1
verify: [moon-check, age-docs]
---

# 2026-12-23-0700-wi1-index-and-template-plan 移植难点文档集骨架（索引 + 难点模板）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M1-WI1（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/index.md`、`docs/age-guides/plan-authoring-and-execution.md`

## Current Baseline

- 仓库 `nop-moonbit`：MoonBit workspace + AI 知识库；`docs/moonbit-guide/` 已有 25 个文件（00–04 目录 + `index.md`/`README.md`），全部登记于 `docs/moonbit-guide/index.md` 四种路由。主检出另有未提交的 05/06 目录（属 moonbit-guide roadmap，不在本 worktree / 本 roadmap 范围内）。
- `docs/moonbit-guide/07-porting-difficulties/` 尚不存在；`examples/prototypes/` 尚不存在。
- roadmap `docs/roadmaps/porting-difficulties-roadmap.md` 已建（35 个 WI，M1–M7），WI1 无前置依赖，是首个可执行项。
- 工具链 `moon 0.1.20261207`；`moon check --deny-warn`、`moon test --target all` 基线全绿。
- `docs/moonbit-guide` 已纳入 `tools/check-doc-references.mjs` 的 DOC_ROOTS，新增文档必须通过引用检查。

## Goals

- 建立 `docs/moonbit-guide/07-porting-difficulties/` 目录骨架：`index.md`（唯一入口，路由到 35 个 WI 的交付物）+ `template.md`（每个难点文档的固定结构，与 roadmap 中模板一致并可直接复制）。
- index.md 提供四种路由（按项目 / 按难点主题 / 按状态 / 按原型），并明确「调研 / 方案 / 原型已验证」状态图例与 [V]/[S]/[U] 证据等级。
- 在 `docs/moonbit-guide/index.md` 主索引登记新目录入口，保持文档树可导航。

## Non-Goals

- 不编写任何具体难点文档（WI2–WI25 的内容）。
- 不创建任何原型代码（`examples/prototypes/` 属 M6/WI26+）。
- 不修改 roadmap 本身的勾选与结构（勾选由 coordinator 在验收后执行）。

## Task Route

- Type: `implementation-only change`（文档骨架）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/index.md`
- Skill Selection Basis: Skill: none（纯文档骨架，无既存技能匹配）。

## Infrastructure And Config Prereqs

- No infra prereqs beyond existing baseline。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 难点模板与目录骨架

Targets: `docs/moonbit-guide/07-porting-difficulties/template.md`, `docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md`, `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/README.md`, `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/README.md`, `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/README.md`

- [x] Add: 创建 `07-porting-difficulties/template.md`：固定结构 = roadmap 「Difficulty Doc Template」八节（问题 / 约束与不变量 / 候选方案（含否决理由）/ 推荐方案（可行性·优雅·效率）/ MoonBit 代码（可编译则标 [V]）/ 验证计划与验收标准 / 风险与未决点 / 证据），头部含源项目·影响面·证据·状态四行元信息；补充每节 1–2 句填写指引（写什么、什么算完成）。
- [x] Add: 创建四个项目子目录（`nop-platform/`、`nop-chaos-flux/`、`nop-app-erp/`、`nop-app-iot/`），各含一个 `<project>/README.md`：一段说明 + 该项目 WI 清单占位表（WI id → 文档名 → 状态），状态全部为 `⏳ 计划中`。
- [x] Proof: 目录树与文件存在于预期路径；`node tools/check-doc-references.mjs` 通过。

Exit Criteria:

- [x] 模板与四个 README 落盘且格式与 roadmap 模板一致；无空目录依赖 git 特殊文件。
- [x] No owner-doc update required（本 Phase 只建骨架，owner 索引在 Phase 2 更新）。
- [x] No log entry required（骨架创建不含决策；聚合记录在 Phase 2 后统一落日志）。

## Phase 2 — 索引与主索引登记

Targets: `docs/moonbit-guide/07-porting-difficulties/index.md`, `docs/moonbit-guide/index.md`

- [x] Add: 创建 `07-porting-difficulties/index.md`：唯一入口，包含 (a) 60 秒用法；(b) 状态图例（⏳ 计划中 / 🚧 调研 / 📐 方案 / ✅ 原型已验证）与 [V]/[S]/[U] 证据等级说明；(c) 按项目路由表（四个子目录 README）；(d) 全量 WI→交付物映射表（M1–M7，35 个 WI，含 Owner 路径与当前状态列）；(e) 原型索引占位（`examples/prototypes/`，M6）。
- [x] Fix: 在 `docs/moonbit-guide/index.md` §1 按任务路由与 §2 目录中登记 `07-porting-difficulties/`（入口行 + 目录树行），保持 ✅/⏳ 图例一致。
- [x] Proof: 全量 WI 映射表与 roadmap 的 35 个 WI 一一对应（人工核对 + 计数说明）；`node tools/check-doc-timeliness.mjs` 与 `node tools/check-docs-garbled.mjs` 通过。

Exit Criteria:

- [x] index.md 可作为冷启动入口：新会话只读它 + roadmap 即知道每个 WI 的交付物路径与状态。
- [x] `docs/moonbit-guide/index.md` 登记完成，无悬空链接。
- [x] `docs/logs/2026/12-23-porting-difficulties.md` 落一条骨架建立记录（含目录结构与索引路由决策）。

## Execution

- Executor: wi1-executor

## Draft Review Record

- dispatch review #review-20261223-wi1-index-and-template-plan-1-a3f81c2d to wi1-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证，沿用 foundation plan 先例； receipt 语法要求 session 段为 `[A-Za-z0-9_-]+`）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi1-index-and-template-plan-1-a3f81c2d
  - blocking ×2 已修复：Phase 1 Targets 去除 `.keep` 并统一全路径；Current Baseline 修正为 25 文件（00–04 + index/README）。
  - 非 blocking：scope/verify 绑定/格式/冷启动均确认合格。

## Closure Findings

- [x] Fix: B1（audit round 1）— `docs/moonbit-guide/index.md` §3 文档登记表补 7 行（07 index/template + 4 个项目 README），满足该 owner 文件「§1/§2/§3 三者缺一不完整」的维护规则。
- [x] Fix: P2（audit round 1）— 07 index §3 状态说明改为「仅 WI1 已勾选并验收中，其余全部未勾选」，消除与 roadmap 勾选状态的矛盾。

## Verification

- pass moon-check 20261223-0650 exit=0 payload=54d4bcade731b5e2102229b99a0288e24107fad4585a3aa48a96a1a927b4e65b
- pass age-docs 20261223-0650 exit=0 payload=54d4bcade731b5e2102229b99a0288e24107fad4585a3aa48a96a1a927b4e65b
- payload 54d4bcade731b5e2102229b99a0288e24107fad4585a3aa48a96a1a927b4e65b base=8569e7e48dfd2ccdf913355e0ab8edb088da07e7 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-app-erp/README.md","docs/moonbit-guide/07-porting-difficulties/nop-app-iot/README.md","docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/README.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md","docs/moonbit-guide/07-porting-difficulties/template.md","docs/moonbit-guide/index.md","docs/plans/porting-difficulties/2026-12-23-0700-wi1-index-and-template-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi1-index-and-template-plan-1-b47e09f3 to wi1-auditor
  - round 1 rejected：blocking B1（主索引 §3 登记表缺行，违反 owner 文件 §6 完整性规则）+ P2（07 index 状态说明与 roadmap 勾选矛盾）；已修复并记入 `## Closure Findings`。
- dispatch audit #audit-20261223-wi1-index-and-template-plan-2-c91d4a7e to wi1-auditor
- accepted #audit-20261223-wi1-index-and-template-plan-2-c91d4a7e payload=54d4bcade731b5e2102229b99a0288e24107fad4585a3aa48a96a1a927b4e65b ownership=whole-files
  - 结论：模板八节结构与 roadmap 一致；35 行 WI 映射逐一核对；主索引 §1/§2/§3 登记完整；moon check + age-docs 三门禁 exit 0；payload 复算精确匹配；ownership 全文件、无夹带。

## Deferred But Adjudicated
