---
status: active
mission: web-frameworks
work-item: M1-WI3
verify: [age-docs]
---

# 2026-12-24-1000-w3-data-access-plan 数据访问深读（postgres.mbt client/pgpool · wasm-gc 切分线实证）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` M1-WI3（deps: W1 已交付 @4c0c044）
> Related: `docs/moonbit-guide/08-web-frameworks/01-ecosystem-matrix.md`、`docs/age-guides/plan-authoring-and-execution.md`

## Current Baseline

- W1 矩阵与 W2 深读已交付（`01-ecosystem-matrix.md`、`02-server-models.md`）；W1 矩阵 postgres.mbt/sqlite3.mbt 小节留有数据访问开放问题（→W3 标注项）。
- 已知约束（W1 实证）：postgres.mbt client/pgpool `supported_targets = "native+wasm"`；README 明示 WasmGC 缺 socket/TLS runtime，live 连接仅 native + classic wasm。
- 本仓库已有 Value/SqlDesc/方言基建（`examples/prototypes/value_and_errors`、`eql_subset`，porting-difficulties 交付）；W10 将做 SqlDesc 投影绑定，本文为其提供 API 事实基础。
- `docs/logs/2026/12-24-web-frameworks.md` 已有 W1/W2 小节，W3 追加自身小节。

## Goals

- 交付 `docs/moonbit-guide/08-web-frameworks/03-data-access.md`：
  1. postgres.mbt client（FIFO 单会话）API 深读：连接建立、查询执行、参数化绑定、结果集消费、事务语义、错误模型；
  2. pgpool（多会话并发）API 深读：获取/归还连接、并发语义、与 client 的接口差异；
  3. 事务与流式结果（cursor/批量）的真实语义与限制；
  4. `wasm-gc 无 socket/TLS runtime` 约束在源码层实证（哪些代码路径导致 classic wasm 可用而 wasm-gc 不可用）；
  5. sqlite3.mbt 简要对照（适用场景差异，为 W5 数据层矩阵补行）；
  6. 与本仓库 SqlDesc/Value 基建的对接面分析（参数占位符形式、Value→wire 类型映射缺口清单，供 W10）。
- 回签 W1 矩阵中标注 →W3 的开放问题。
- 更新 `00-index.md`：W3 行状态 → ✅ 已交付。

## Non-Goals

- 不连真实数据库做 live 验证（W7 的职责，需真实 PostgreSQL 实例）；不做 SqlDesc 绑定实现（W10）。
- 不做 GraphQL/ORM 裁决（W4）；不修改 roadmap 勾选。
- 本 WI 为纯文档交付（无代码 deliverable）→ roadmap 验收标准中 `moon test --target all` 条款对本 WI 不适用，验证以 age-docs 三门禁为准。

## Task Route

- Type: `verification or audit work`（生态深读文档，证据驱动）
- Owner Docs: `docs/roadmaps/moonbit-web-framework-roadmap.md`、`docs/moonbit-guide/08-web-frameworks/00-index.md`
- Skill Selection Basis: Skill: none（纯文档调研；WI7 符号实证纪律执行）。

## Infrastructure And Config Prereqs

- 语料只读；证据以 `~/ai/moonbit/...` 引用；禁引 `_tmp`/`target`/`build`。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 数据访问深读文档主体

Targets: `docs/moonbit-guide/08-web-frameworks/03-data-access.md`

- [x] Add: 创建 `03-data-access.md`：元信息头 → §1 client API（连接/查询/参数绑定/结果集/错误模型，逐符号引用源码或 mbti + 行号）→ §2 pgpool API（池获取归还/并发语义/client 接口差异）→ §3 事务与流式结果真实语义（Begin/Commit/Rollback 形态、cursor 或批量限制、失败路径）→ §4 后端切分线源码实证（native-stub/FFI 或 host import 位置、wasm-gc 缺口的根因代码路径）→ §5 sqlite3.mbt 对照（适用场景/后端面/与 postgres 的取舍输入）→ §6 与 SqlDesc/Value 基建对接面（占位符形式、类型映射缺口清单，逐条列给 W10）→ §7 W1 矩阵 →W3 开放问题回签（按矩阵原文锚点）→ §8 对 W5/W7/W10 的裁决输入。
- [x] Proof: 新增符号全部 grep 实证；语料路径逐一存在；→W3 问题每条有回签。

Exit Criteria:

- [x] 文档覆盖 roadmap W3 点名三块（client FIFO、pgpool 并发、事务/流语义 + wasm-gc 约束实证）。
- [x] No owner-doc update required（索引状态更新在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2 统一落日志）。

## Phase 2 — 索引状态、日志与验证

Targets: `docs/moonbit-guide/08-web-frameworks/00-index.md`, `docs/logs/2026/12-24-web-frameworks.md`

- [x] Add: `00-index.md` W3 行状态 ⏳ 计划中 → ✅ 已交付；顺带一行修正 W1 行状态（🚧 调研中 → ✅ 已交付，W1 已验收交付，属本 Phase 目标文件的既有漂移修正）。
- [x] Add: 日志追加 W3 小节（结论摘要 + W5/W7/W10 移交项登记）。
- [x] Proof: age-docs 三门禁 exit 0；`plan-status --check` receipt integrity PASS。

Exit Criteria:

- [x] `00-index.md` W3 行状态与实际交付一致，无悬空链接。
- [x] age-docs 三门禁 exit 0。
- [x] 日志落 W3 小节，无凭记忆书写内容。

## Execution

- Executor: w3-executor

## Draft Review Record

- dispatch review #review-20261224-w3-data-access-plan-1-c18f4a22 to w3-reviewer
- 2026-12-24：iteration 1，共识 pass #review-20261224-w3-data-access-plan-1-c18f4a22
  - blocking 0。非 blocking 已吸收：Non-Goals 补 moon-test 不适用说明；Phase 2 顺带修正 00-index W1 行状态漂移；Skill 行沿用 Task Route 单点记录先例。

## Verification

- pass age-docs 20261224-1000 exit=0 payload=b1f43975b23a60398610c0524692f8f0b171ab40df17b34b90ba908d8eaadbd2
- payload b1f43975b23a60398610c0524692f8f0b171ab40df17b34b90ba908d8eaadbd2 base=79f1bbaf897d3760d1ae5be63e0d0afed9dfb90c paths=["docs/logs/2026/12-24-web-frameworks.md","docs/moonbit-guide/08-web-frameworks/00-index.md","docs/moonbit-guide/08-web-frameworks/03-data-access.md","docs/plans/web-frameworks/2026-12-24-1000-w3-data-access-plan.md","docs/roadmaps/moonbit-web-framework-roadmap.md"]

## Closure

- dispatch audit #audit-20261224-w3-data-access-plan-1-b62e70d8 to w3-auditor
- accepted #audit-20261224-w3-data-access-plan-1-b62e70d8 payload=b1f43975b23a60398610c0524692f8f0b171ab40df17b34b90ba908d8eaadbd2 ownership=whole-files
  - 结论：W3 四块源码级取证达标；约 20 条符号/断言跨 client/pgpool/protocol/sqlite3/async 全部核实；payload 复算精确匹配；roadmap diff 仅 W3 勾选；ownership 全文件无夹带。非 blocking（Non-Goals 勾选措辞 vs placement(a) 口径、L1-7 引用边界）不阻塞。

## Deferred But Adjudicated
