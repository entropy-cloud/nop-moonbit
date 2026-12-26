---
status: active
mission: nop-compat-suite
work-item: M1-WI1
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, age-docs, plan-check]
---

# 2026-12-27-0530-wi1-skeleton-plan nop-compat 孵化目录骨架与仓库路由落位

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M1-WI1；Owner: `docs/architecture/nop-compat-suite.md` §2–§3；`docs/roadmaps/nop-compatibility-scope.md` 无关（兼容范围 owner 为 nop-compatibility-scope.md）
> Related: WI2（schema/validator，下一项）；本 WI 仅落目录/manifest 骨架与路由，不实现 schema/runner/cases

## Current Baseline

- `nop-compat/` 已有 4 个 README 骨架：根、`suite/`（内含 `inventories/README.md`）、`runner/`、`recorder/nop/`；无实际子目录落位（schema/drivers/cases/templates 目录不存在）、无任何 manifest 文件、无 `templates/case/` 空白模板。
- 仓库路由现状：`docs/context/codebase-map.md` 已有 `nop-compat/` 行（Entry Points L20 + Common Change Routes L40），但 Last Verified 2026-12-26 早于目录落位——本 WI 刷新该行（日期改执行日，核对孵化 canonical/非发布 module 表述是否已含，缺则补），不新增行。
- roadmap `Current Baseline` 第 74 行「nop-moonbit 尚无 `moon.work`/`modules/` 正式发布布局」已滞后（nop-first-batch WI2 已建立 moon.work + modules/ 布局，10 个发布 module 在位）——ISS-0005 系现状句滞后，本 WI 同变更内修复（新红项不得只登记）。

## Goals

- 按 owner §3.1 落位实际目录骨架：`nop-compat/suite/{schema,drivers,cases,templates/case}/` 目录 + 各级 `.gitkeep`/README 占位（schema/drivers/cases/templates 四目录 README 一行职责说明，指向 owner doc 对应节；`templates/case/` 落空白 case 模板一份 `case.json` + `input/`+`expected/`+`checks/` 目录占位——模板不计入 active cases）；`suite.json` **不落**（其 schema/版本面归 WI2 冻结，避免两次定义）；`inventories/` 已有 README 不动。
- 根 README「孵化期目录」树与当前状态节刷新为落位后实况（schema/runner/cases 仍空、由 roadmap 追踪的表述保留）。
- 仓库路由：`docs/context/codebase-map.md` 目录表增 `nop-compat/` 行（测试资产、孵化 canonical、非发布 module）。
- roadmap `Current Baseline` 滞后现状句修复（第 74 行改实况：moon.work/10 module 布局在位；nop-compat 不依赖该布局的表述保留）。
- 验证面：纯文档/目录变更，四门禁跑通即为回归确认（无 MoonBit 代码变更）。

## Non-Goals

- 不实现 schema/validator（WI2）、runner（WI3）、任何 active case 或 record 工具（WI4）；不写 `suite.json` 与 case.json 模板内容（均归 WI2）；不动 `nop-entropy` 仓（WI20）。

## Task Route

- Type: `skeleton-and-routing`（目录落位 + 路由 + 现状句修复）
- Owner Docs: `docs/architecture/nop-compat-suite.md` §2–§3

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-0530-wi1-skeleton-plan.md` |

## Phase 1 — 目录落位与根 README 刷新

Targets: `nop-compat/**`, 本计划, `docs/logs/2026/12-27.md`

- [x] Add: `suite/{schema,drivers,cases,templates/case}/` 目录 + README 占位（各一行职责 + owner doc 指针）；`templates/case/` 仅目录 + 一行 README（指向 §4/WI2），**不写 case.json 模板内容**（与 suite.json 一起归 WI2 冻结）。
- [x] Fix: 根 README 目录树/状态节刷新为落位后实况。
- [x] Proof: 目录树与 owner §3.1 对齐；`find nop-compat -type d` 核对。

Exit Criteria:

- [x] `find nop-compat -type d` 与 §3.1 布局一致（suite.json/case.json 模板除外，WI2）。

## Phase 2 — 仓库路由与现状句修复、回执

Targets: `docs/context/codebase-map.md`, `docs/roadmaps/nop-compat-suite-roadmap.md`, 本计划, `docs/logs/2026/12-27.md`

- [x] Fix: codebase-map 既有 nop-compat 行刷新（Last Verified + 表述核对）；roadmap Baseline 滞后句修复。
- [x] Proof: 四门禁 + age-docs exit 0；计划回执；日志一节。

Exit Criteria:

- [x] codebase-map 行已刷新；现状句与实况一致；`plan-check` exit 0。

## Verification

- pass moon-check exec-wi1cs-1-1 exit=0 payload=2ace7be0cdf82ce16f2185a9415938cad0555389d90af7b46494501df61a16b4
- pass moon-check-all exec-wi1cs-1-2 exit=0 payload=2ace7be0cdf82ce16f2185a9415938cad0555389d90af7b46494501df61a16b4
- pass moon-fmt exec-wi1cs-1-3 exit=0 payload=2ace7be0cdf82ce16f2185a9415938cad0555389d90af7b46494501df61a16b4
- pass moon-test-all exec-wi1cs-1-4 exit=0 payload=2ace7be0cdf82ce16f2185a9415938cad0555389d90af7b46494501df61a16b4
- pass age-docs exec-wi1cs-1-5 exit=0 payload=2ace7be0cdf82ce16f2185a9415938cad0555389d90af7b46494501df61a16b4
- pass plan-check exec-wi1cs-1-6 exit=0 payload=2ace7be0cdf82ce16f2185a9415938cad0555389d90af7b46494501df61a16b4
- payload 2ace7be0cdf82ce16f2185a9415938cad0555389d90af7b46494501df61a16b4 base=6af2570f3dc99e69324966fa75db69088430902a paths=["docs/context/codebase-map.md","docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-0530-wi1-skeleton-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","nop-compat/suite/cases/README.md","nop-compat/suite/drivers/README.md","nop-compat/suite/schema/README.md","nop-compat/suite/templates/case/README.md"]

## Independence Record

- Plan author: lead · Plan review: wi1cs-plan-reviewer · Executor: wi1cs-executor · Closure audit: wi1cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-0530-wi1-skeleton-plan-1-2f5a86c1 to wi1cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-0530-wi1-skeleton-plan-1-2f5a86c1
  （2 项必需修正后通过：①路由前提纠正——codebase-map 已有 nop-compat 行（Entry Points L20 + Routes L40），改为刷新既有行（Last Verified + 表述核对）而非新增，避免重复行；②case.json 模板内容改为不写（owner §4 字段级 schema 归 WI2 冻结，WI1 提前定义会迫使返工/漂移），templates/case 仅目录+README 指针。其余证实：suite.json 归 WI2 裁决正确、4 README 基线属实、roadmap L74 滞后句修复合法（AGENTS 规则 9）、keys/阶段/Non-Goals/独立性合规。）

## Execution

- Executor: wi1cs-executor
- 2026-12-27：Phase 1 冷启动执行。新建 `nop-compat/suite/{schema,drivers,cases,templates/case}/README.md` 四个一行职责占位（指向 owner §3.1；templates/case 指向 §3.1+§4/WI2，未写任何 case.json/suite.json）；根 `nop-compat/README.md` 目录树刷新为落位实况（四目录槽位 + inventories 注记 + WI2 冻结口径），当前状态节保留「尚无 active cases、schema 实现或可运行 runner」并新增隔离边界一行（suite 为测试资产、不加入 `nop-*` 发布 module 清单）；`find nop-compat -type d` 与 owner §3.1 布局一致（suite.json/case.json 模板除外）。Phase 2：`docs/context/codebase-map.md` 既有 nop-compat 两行刷新（Last Verified 2026-12-27；Entry Points 行补「孵化 canonical/非发布 module」措辞；Common Change Routes 行补骨架落位 + WI2 冻结指针，未新增行）；`docs/roadmaps/nop-compat-suite-roadmap.md` L74 滞后现状句改实况（moon.work + modules/ 布局、10 发布 module 在位；nop-compat 不依赖该布局表述保留），首条 Baseline bullet 骨架措辞同步刷新；`docs/logs/2026/12-27.md` 顶部追加本节。全部验证门禁实跑通过（计数 wasm 486 / js 449 / wasm-gc 443+4 / native 489+2，与 G-4 基线逐位一致），runId 见 Verification 各行。偏差：无。

## Closure

- dispatch audit #audit-20261227-2026-12-27-0530-wi1-skeleton-plan-1-4b1109bf to wi1cs-closure-auditor
- accepted #audit-20261227-2026-12-27-0530-wi1-skeleton-plan-1-4b1109bf: verdict PASS（wi1cs-closure-auditor 冷启动独立，异于 wi1cs-executor/wi1cs-plan-reviewer；HEAD 6af2570，9 路径）。目录树与 §3.1 一致（suite.json/case.json 正确归 WI2）；4 slot README 一行职责+owner 指针；根 README 树/状态/隔离边界（测试资产不进发布清单）刷新；codebase-map 既有两行原位刷新（无重复行，Last Verified 2026-12-27）；roadmap Baseline 滞后句修复（moon.work+10 module 实况核证）；日志节在案。回执 6 行 payload=60d5c844…；快照独立复算精确一致；门禁独立重跑全 exit 0（wasm 486 / js 449 / wasm-gc 443+4 / native 489+2 = G-4；age-docs 三检查；receipt-guard；plan-status --check）。P1 1 项（Verification 缺 payload 快照行）adjudicated 为 coordinator 交付步，已随本 Closure 落入。payload=2ace7be0cdf82ce16f2185a9415938cad0555389d90af7b46494501df61a16b4 base=6af2570f3dc99e69324966fa75db69088430902a ownership=whole-files

（审计 provenance：auditor wi1cs-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi1cs-executor、wi1cs-plan-reviewer 互异。）

## Deferred But Adjudicated

（`suite.json` 与 case.json 模板内容归 WI2；schema/validator 归 WI2；runner/cases/recorder 归 WI3/WI4；AGENTS 路由不做——测试资产非文档）
