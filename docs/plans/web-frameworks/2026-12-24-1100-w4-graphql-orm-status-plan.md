---
status: active
mission: web-frameworks
work-item: M1-WI4
verify: [age-docs]
---

# 2026-12-24-1100-w4-graphql-orm-status-plan GraphQL/ORM 现状裁决（自研范围 + ORM 复用面）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` M1-WI4（deps: W1 已交付 @4c0c044）
> Related: `docs/moonbit-guide/08-web-frameworks/01-ecosystem-matrix.md`、`docs/age-guides/plan-authoring-and-execution.md`

## Current Baseline

- W1 矩阵语料 grep：MoonBit 生态无现成 GraphQL 框架（0 命中）→ roadmap 预裁决为自研（schema parser → executor → postgres resolver 三件套，不做 federation/subscription）。
- 本仓库复用资产已实证：`examples/prototypes/eql_subset`（参数化 SqlDesc/方言）、`ts_query`、`value_and_errors`（Value/错误模型）、`enum_vm`（parser/AST/求值基建）、`state_machine`（显式注册表 IoC 范式）——porting-difficulties 全部交付、四后端全绿。
- W3 已交付数据访问 API 事实（03-data-access.md §6 对接面缺口清单）与 protocol 包后端无关结论（可支撑 GraphQL 层离线单测）。
- `docs/logs/2026/12-24-web-frameworks.md` 已有 W1–W3 小节，W4 追加自身小节。

## Goals

- 交付 `docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md`：
  1. GraphQL 现状实证：语料 grep 方法与 0 命中结论复现（含 mooncakes.pm 线索核对）、若语料外存在候选需联网核查并记录证据；
  2. 自研范围裁决：schema 子集语法面（type/field/argument/非空/列表；明确排除 union/interface/subscription/federation 的理由与重开触发条件）；
  3. executor 形态：query/mutation 执行模型、resolver 显式注册表（承袭 state_machine IoC 范式）、与 Value 出口对接；
  4. ORM 层裁决：复用 eql_subset SqlDesc 为投影层的结论与边界（不做全功能 ORM 的理由）；
  5. W9/W10 工作项拆解输入（测试策略与验收草案；derived——裁决的自然产出，非 roadmap W4 原文点名词）。
- 矩阵事实性更正：`01-ecosystem-matrix.md` 无专属 →W4 标注项；W4 相关开放问题仅矩阵 §3.8 L129（挂在 →W3 块下），已由 `03-data-access.md` §7 回签「能」——§6 仅做引证核对，不设独立回签清单。
- 更新 `00-index.md`：W4 行状态 → ✅ 已交付。

## Non-Goals

- 不实现任何 GraphQL parser/executor 代码（W9/W10 的职责）；不连数据库（W7）。
- 不修改 roadmap 勾选。纯文档交付 → `moon test --target all` 不适用，验证以 age-docs 三门禁为准。

## Test Strategy

- Not applicable — pure docs（无行为代码变更；证据性内容以 grep 复现命令 + 引证核对为 proof）。

## Task Route

- Type: `verification or audit work`（现状实证 + 范围裁决文档）
- Owner Docs: `docs/roadmaps/moonbit-web-framework-roadmap.md`、`docs/moonbit-guide/08-web-frameworks/00-index.md`
- Skill Selection Basis: Skill: none（纯文档调研；WI7 符号实证纪律执行）。

## Infrastructure And Config Prereqs

- 语料只读；证据以 `~/ai/moonbit/...` 引用；禁引 `_tmp`/`target`/`build`。联网核查（如需）须记录 URL 与抓取日期。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 裁决文档主体

Targets: `docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md`

- [x] Add: 创建 `04-graphql-orm-status.md`：元信息头 → §1 GraphQL 现状实证（grep 方法复现 + 命中数 + mooncakes 线索；语料外候选如需联网核查记录 URL/日期）→ §2 自研范围裁决（schema 子集语法面白名单/排除清单，逐项理由 + 重开触发条件）→ §3 executor 形态（执行模型、resolver 注册表、Value 出口、错误模型承接）→ §4 ORM 层裁决（SqlDesc 投影复用结论、边界、不做全功能 ORM 理由）→ §5 与 W3 交付的衔接（protocol 后端无关 → GraphQL 层离线单测策略；03-data-access.md §6 缺口清单认领）→ §6 W1 矩阵引证核对（矩阵无专属 →W4 标注项；对 §3.8 L129 已由 W3 回签的「protocol 支撑离线单测」结论做引证核对，不设独立回签清单）→ §7 W9/W10 拆解输入（测试策略 + 验收草案）。
  - 执行注记（2026-12-24）：§1 实证推翻「0 命中」前提——语料内实存候选 `~/ai/moonbit/ecosystem/moonbitstack/moongql`（0.12.8，Code-first GraphQL，活跃至 2026-12-21）与 moonorm；§2/§4 裁决按新事实改写并增设「W5 必答」对比裁决总重开条件（§2.4）；复现命令/计数与联网核对 URL+日期均录入 §1。矩阵缺 moongql 行的事实登记于 §6.3（矩阵不在 Targets 内，未改）。
- [x] Proof: grep 复现命令与计数可重放；所有引用符号 grep 实证；§6 引证核对与 03-data-access.md §7 结论一致。

Exit Criteria:

- [x] 文档覆盖 roadmap W4 点名两块（自研范围裁决、ORM 复用面）且裁决有理由与重开条件。
- [x] No owner-doc update required（索引状态更新在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2 统一落日志）。

## Phase 2 — 索引状态、日志与验证

Targets: `docs/moonbit-guide/08-web-frameworks/00-index.md`, `docs/logs/2026/12-24-web-frameworks.md`

- [x] Add: `00-index.md` W4 行状态 ⏳ 计划中 → ✅ 已交付。
- [x] Add: 日志追加 W4 小节（裁决结论摘要 + W9/W10 移交项登记）。
- [x] Proof: age-docs 三门禁 exit 0；`plan-status --check` receipt integrity PASS。

Exit Criteria:

- [x] `00-index.md` W4 行状态与实际交付一致，无悬空链接（check-doc-references exit 0）。
- [x] age-docs 三门禁 exit 0。
- [x] 日志落 W4 小节，无凭记忆书写内容（全部结论带 § 引用回链 04 文档）。

## Execution

- Executor: w4-executor

## Draft Review Record

- dispatch review #review-20261224-w4-graphql-orm-status-plan-1-d03a9b47 to w4-reviewer
- 2026-12-24：iteration 1，共识 rejected #review-20261224-w4-graphql-orm-status-plan-1-d03a9b47
  - blocking ×1：计划假设矩阵存在 →W4 标注项，实际 0 条（唯一 W4 相关项为 §3.8 L129，属 →W3 块且已由 W3 回签）；已改为事实性表述（§6 仅引证核对，不设独立回签清单），并吸收非 blocking（Goal 5 标注 derived；补 Test Strategy N/A 行）。
- dispatch review #review-20261224-w4-graphql-orm-status-plan-2-e7742f81 to w4-reviewer2
- 2026-12-24：iteration 2，共识 passes draft review #review-20261224-w4-graphql-orm-status-plan-2-e7742f81
  - blocking 0。非 blocking：§7 需把 §6 缺口清单框定为 W10-scoped 认领（现措辞已隐含）；mooncakes 联网核对须记录 URL+日期（计划已含）。

## Verification

- pass age-docs 20261224-1100-r2 exit=0 payload=73f642fdeb63c90261a5912552bc62dcacd4cae920f80fe6f86d2473285268f5
- payload 73f642fdeb63c90261a5912552bc62dcacd4cae920f80fe6f86d2473285268f5 base=e6756f88871af06a31d72500842f74cc2784efca paths=["docs/logs/2026/12-24-web-frameworks.md","docs/moonbit-guide/08-web-frameworks/00-index.md","docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md","docs/plans/web-frameworks/2026-12-24-1100-w4-graphql-orm-status-plan.md","docs/roadmaps/moonbit-web-framework-roadmap.md"]

## Closure

- dispatch audit #audit-20261224-w4-graphql-orm-status-plan-1-f9126ae3 to w4-auditor
  - round 1 rejected：blocking B1（§1.1 G2 mbti 计数 12 不可重放，实测 7）+ 非 blocking 行号漂移；已修复（采用管道版命令、计数 12→7 并补命中分解；行号以活文件实证为准修正 L66/L56-64/L56-70，L143-149 与 L329 经活文件复核维持原引）。
- dispatch audit #audit-20261224-w4-graphql-orm-status-plan-2-04c8d17a to w4-auditor2
- accepted #audit-20261224-w4-graphql-orm-status-plan-2-04c8d17a payload=73f642fdeb63c90261a5912552bc62dcacd4cae920f80fe6f86d2473285268f5 ownership=whole-files
  - 结论：B1 修复实证（G1–G4 全部冷重放吻合，7 命中分解精确）；行号裁决逐条对活文件核实；moongql/moonorm 关键断言全数确认；payload 复算精确匹配；ownership 全文件无夹带。非 blocking N1（README L7→L11 行漂移）留后续触摸修正。

## Deferred But Adjudicated
