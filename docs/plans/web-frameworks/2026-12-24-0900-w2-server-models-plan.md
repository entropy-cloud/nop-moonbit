---
status: active
mission: web-frameworks
work-item: M1-WI2
verify: [age-docs]
---

# 2026-12-24-0900-w2-server-models-plan 服务端模型深读（async/http handler 形态 · moonback 路由会话 · warren 工作流）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` M1-WI2（deps: W1 已交付 @4c0c044）
> Related: `docs/moonbit-guide/08-web-frameworks/01-ecosystem-matrix.md`、`docs/age-guides/plan-authoring-and-execution.md`

## Current Baseline

- W1 已交付 `08-web-frameworks/00-index.md`（W1–W11 映射）与 `01-ecosystem-matrix.md`（13 行总览矩阵，逐项目 API 形态 + 后端声明 + 开放问题）。
- W1 矩阵遗留的 W2 相关开放问题：http_router 仅声明 `[native]` targets 是否保守、其 handler 绑定 core/async-http 类型导致无法与 standalone `moonbitlang/async` 混用、moonback 未声明 supported_targets（真实后端面继承 core/async）、moonhttp 作为无 I/O 格式层与 async/http 的组合方式。
- 语料子根已实证：`~/ai/moonbit/{official,community,ecosystem}/...`（W1 矩阵证据列有真实路径）。
- `docs/logs/2026/12-24-web-frameworks.md` 已存在（W1 聚合记录），W2 在同文件追加自身小节。

## Goals

- 交付 `docs/moonbit-guide/08-web-frameworks/02-server-models.md`：三条服务端路线的深读——
  1. `core/async`（或 standalone async）http 服务端 handler 形态：请求/响应类型、handler 签名、中间件抽象有无、错误处理、连接生命周期；
  2. moonback 的路由模型（App/listen/middleware chain）与会话/状态模型；
  3. warren CLI 的 dev/build 工作流（SSR + hydration 产物形态，native/wasm 服务分发）。
- 每条路线给出「写一个最小服务需要什么」的代码形摘录（语料引用，非新代码）与适用场景裁决输入（供 W5）。
- 回答 W1 遗留的上述开放问题（逐条给出实证结论或明示不可判定 + 证据）。
- 更新 `00-index.md`：W2 行状态 → ✅ 已交付。

## Non-Goals

- 不写任何示例代码（`examples/web/` 属 W6+）；不动 postgres/sqlite 数据访问细节（W3）。
- 不做选型最终裁决（W5 的职责）；本文只提供裁决输入。
- 不修改 roadmap 勾选（coordinator 验收后执行）。

## Task Route

- Type: `verification or audit work`（生态深读文档，证据驱动）
- Owner Docs: `docs/roadmaps/moonbit-web-framework-roadmap.md`、`docs/moonbit-guide/08-web-frameworks/00-index.md`
- Skill Selection Basis: Skill: none（纯文档调研；WI7 符号实证纪律执行）。

## Infrastructure And Config Prereqs

- 语料只读；证据以 `~/ai/moonbit/...` 相对路径引用；禁引 `_tmp`/`target`/`build`。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 深读文档主体

Targets: `docs/moonbit-guide/08-web-frameworks/02-server-models.md`

- [x] Add: 创建 `02-server-models.md`：元信息头 → §1 async/http 服务端（Server 类型/handler 签名/请求响应抽象/中间件有无/生命周期，逐符号引用 mbti 或源码路径）→ §2 http_router 与 async/http 的组合形态（含 native-only 声明是否保守的实证结论）→ §3 moonback 路由/中间件/会话模型（App::serve、Middleware::chain、with_middlewares 深读，含 Module::initialize/TypedKey 会话模型）→ §4 warren dev/build 工作流（命令面、SSR/hydration 产物、分发目标）→ §5 三路线对比表（抽象层级/中间件/路由/会话/后端面/适用场景）→ §6 W1 开放问题逐条回签（按矩阵原文锚点 §3.3/§3.4/§3.5 逐条回签，结论 + 证据，不可判定则明示）→ §7 对 W5 的裁决输入（每路线一段「何时选它」）。
- [x] Proof: 新增符号全部 grep 实证；语料路径逐一存在；W1 矩阵开放问题每条有回签（以矩阵原文为准，非计划转述）。

Exit Criteria:

- [x] 文档覆盖 roadmap W2 点名的三块（async/http handler 形态、moonback 路由会话、warren 工作流）且每块有代码形摘录与证据路径。
- [x] No owner-doc update required（索引状态更新在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2 统一落日志）。

## Phase 2 — 索引状态、日志与验证

Targets: `docs/moonbit-guide/08-web-frameworks/00-index.md`, `docs/logs/2026/12-24-web-frameworks.md`

- [x] Add: `00-index.md` W2 行状态 ⏳ 计划中 → ✅ 已交付。
- [x] Add: `docs/logs/2026/12-24-web-frameworks.md` 追加 W2 小节（结论摘要 + W5 信号，含 moonhttp HTTP/2/3 存疑项移交 W5 的登记）。
- [x] Proof: `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` 全部 exit 0；`node tools/plan-status.mjs --check <plan>` receipt integrity PASS。

Exit Criteria:

- [x] `00-index.md` W2 行状态与实际交付一致，无悬空链接。
- [x] age-docs 三门禁 exit 0。
- [x] 日志落 W2 小节，无凭记忆书写内容。

## Execution

- Executor: w2-executor

## Draft Review Record

- dispatch review #review-20261224-w2-server-models-plan-1-e51a8d04 to w2-reviewer
- 2026-12-24：iteration 1，共识 rejected #review-20261224-w2-server-models-plan-1-e51a8d04
  - blocking ×1：单 Phase 结构（指南要求 2–6）；已拆分为 Phase 1（文档主体）/ Phase 2（索引状态+日志+验证）并吸收非 blocking（回签锚定矩阵原文 §3.3/§3.4/§3.5；moonhttp HTTP/2/3 存疑项显式移交 W5 登记）。
- dispatch review #review-20261224-w2-server-models-plan-2-f27c9b68 to w2-reviewer2
- 2026-12-24：iteration 2，共识 pass #review-20261224-w2-server-models-plan-2-f27c9b68
  - blocking 0。非 blocking：Verification 记录时 `pass age-docs` 为唯一键行，plan-status PASS 单独记录（非 verify key）。

## Verification

- pass age-docs 20261224-0900 exit=0 payload=740a5d05c3f702751c4acae615e9a8aba4998d342a24eb215d916d600dc1567d
- payload 740a5d05c3f702751c4acae615e9a8aba4998d342a24eb215d916d600dc1567d base=4c0c0447e508214f9f80f38ebcc61f97291a3d8c paths=["docs/logs/2026/12-24-web-frameworks.md","docs/moonbit-guide/08-web-frameworks/00-index.md","docs/moonbit-guide/08-web-frameworks/02-server-models.md","docs/plans/web-frameworks/2026-12-24-0900-w2-server-models-plan.md","docs/roadmaps/moonbit-web-framework-roadmap.md"]

## Closure

- dispatch audit #audit-20261224-w2-server-models-plan-1-a8d31c52 to w2-auditor
- accepted #audit-20261224-w2-server-models-plan-1-a8d31c52 payload=740a5d05c3f702751c4acae615e9a8aba4998d342a24eb215d916d600dc1567d ownership=whole-files
  - 结论：W2 三块深读达标（非矩阵复述）；15+ 符号跨 7 项目逐字节核对零凭记忆；payload 复算精确匹配；roadmap diff 仅 W2 勾选；ownership 全文件无夹带。非 blocking（§3.3 引用行号 ±1 漂移、§6.2 单处未钉行号）留后续触摸修正。

## Deferred But Adjudicated
