---
status: active
mission: web-frameworks
work-item: M2-WI5
verify: [age-docs]
---

# 2026-12-24-1200-w5-recommended-architecture-plan 推荐方案总纲（分层架构裁决 + 否决理由 + 后端矩阵）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` M2-WI5（deps: W2/W3/W4 已交付 @ab6a7c8）
> Related: `docs/moonbit-guide/08-web-frameworks/02-server-models.md`、`03-data-access.md`、`04-graphql-orm-status.md`、`docs/age-guides/plan-authoring-and-execution.md`

## Current Baseline

- W1–W4 全部交付：生态矩阵、服务端模型深读、数据访问深读、GraphQL/ORM 裁决（`08-web-frameworks/01–04`）。
- W4 裁决级事实：生态实存 `moonbitstack/moongql 0.12.8`（code-first GraphQL：SDL print+parse、subscription、federation、dataloader、全后端）与 `moonorm 0.13.0`——**W5 必答题：复用 moongql vs 自研子集 vs 混合，对比裁决，不得默认自研**（W4 §2.4 总重开触发，本文即触发点）。
- W2 交付的路线信号：moonback（Middleware 纯函数链、TypedKey DI、无内置持久会话、http_router 不可层叠）vs 裸 async/http（传输层、无中间件）vs http_router（native-only、纯 API 路由）。
- W3 交付的数据层信号：client FIFO / pgpool 并发、事务三态 commit 语义、wasm-gc 无 live 连接（native + classic wasm 切分线）、SqlDesc 对接缺口清单（?→$n 适配器、Driver async 化、numeric codec 缺口等）。
- W2 移交：moonhttp HTTP/3 因无 QUIC 基座保持出推荐矩阵；moonback 500 路径无日志（logging-middleware 缺口）。
- W1 提出开放问题、W2 §6.3 落为工作项：http_router wasm 可构建性未测（W6 一行 targets 放开验证）。
- roadmap「Recommended Implementation（结论摘要，W5 后定稿）」节标注 W5 后定稿——本文 §1 裁决总览表即定稿文本基础，交付后由 coordinator 采纳更新该节；本文本身不修改 roadmap。

## Goals

- 交付 `docs/moonbit-guide/08-web-frameworks/05-recommended-architecture.md`：推荐分层架构裁决，每层含候选对比、否决理由、后端矩阵：
  1. HTTP 服务骨架层 + 路由层：moonback vs 裸 async/http、以及 http_router 的选位（独立路由层 vs 并入骨架层；W2 实证其与 moonback 不可层叠）对比裁决——覆盖 roadmap W5 点名的「路由」层；
  2. **GraphQL 层（必答）**：复用 moongql vs 自研子集 vs 混合（moongql schema/executor + 自研 resolver 绑定）对比裁决，逐维度（依赖重量/后端面/与 Value 出口契合/IoC 注册表范式契合/维护风险）打分；
  3. 数据访问层：postgres.mbt client vs pgpool 选型指引 + SqlDesc 投影层复用结论；
  4. IoC 层：显式注册表编译期装配范式定稿（TypedKey DI vs state_machine 谓词注册表的适用分界）；
  5. 后端总矩阵：整栈 native / classic wasm / wasm-gc（无 live 连接，仅离线层）各自可用组合；
  6. W6/W7/W8 示例的实现要点输入（每示例一段「按本裁决怎么做」）。
- 更新 `00-index.md`：W5 行状态 → ✅ 已交付。

## Non-Goals

- 不实现任何示例代码（W6–W8）；不再做语料深读（引用 W1–W4 结论，新断言才需取证）。
- 不修改 roadmap 勾选与「Recommended Implementation」节（coordinator 验收后采纳定稿）。纯文档交付 → `moon test --target all` 不适用，验证以 age-docs 三门禁为准。

## Task Route

- Type: `app-layer design change`（架构裁决文档）
- Owner Docs: `docs/roadmaps/moonbit-web-framework-roadmap.md`、`docs/moonbit-guide/08-web-frameworks/00-index.md`
- Skill Selection Basis: Skill: none（文档裁决；新增候选/符号断言须 grep 实证）。

## Infrastructure And Config Prereqs

- 语料只读；`~/ai/moonbit/...` 引用；禁引 `_tmp`/`target`/`build`。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Test Strategy

- Not applicable — pure docs（架构裁决；裁决所依赖的事实断言以 W1–W4 交付文档为引用基线，新断言 grep 实证）。

## Phase 1 — 裁决文档主体

Targets: `docs/moonbit-guide/08-web-frameworks/05-recommended-architecture.md`

- [x] Add: 创建 `05-recommended-architecture.md`：元信息头 → §1 裁决总览表（层 × 推荐 × 一句话理由 × 后端面）→ §2 HTTP 骨架层对比裁决（moonback vs 裸 async/http+http_router；含 moonback 日志中间件缺口与 HTTP/3 出矩阵登记）→ §3 GraphQL 层必答对比裁决（复用 moongql / 自研子集 / 混合三案，逐维度对比 + 结论 + W9/W10 工作项随之调整的说明）→ §4 数据访问层选型（client vs pgpool 指引 + SqlDesc 复用 + W3 缺口清单认领分配）→ §5 IoC 层定稿（TypedKey vs 谓词注册表适用分界 + 配置变更=重编译口径）→ §6 后端总矩阵（native/classic wasm/wasm-gc × 各层组合）→ §7 W6/W7/W8 实现要点（每示例按裁决给实现路径）→ §8 新断言取证清单（凡 W1–W4 未覆盖的新事实，逐条带语料路径）。
- [x] Proof: §3 三案对比有引用依据（W4 §1/§2 + moongql 语料路径）；新断言逐条取证；否则明示「承袭 W<n> 结论」。

Exit Criteria:

- [x] 裁决覆盖 roadmap W5 点名五层（HTTP 骨架/路由/数据访问/GraphQL/IoC）且每层有否决理由。
- [x] No owner-doc update required（索引状态更新在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2 统一落日志）。

## Phase 2 — 索引状态、日志与验证

Targets: `docs/moonbit-guide/08-web-frameworks/00-index.md`, `docs/logs/2026/12-24-web-frameworks.md`

- [x] Add: `00-index.md` W5 行状态 ⏳ 计划中 → ✅ 已交付；§2 路由表 W9/W10 交付物描述按 §3 裁决结论同步措辞（若裁决改变自研前提）。
- [x] Add: 日志追加 W5 小节（裁决摘要 + W6–W10 影响登记）。
- [x] Proof: age-docs 三门禁 exit 0；`plan-status --check` receipt integrity PASS。

Exit Criteria:

- [x] `00-index.md` W5 行状态与实际交付一致，无悬空链接。
- [x] age-docs 三门禁 exit 0。
- [x] 日志落 W5 小节，无凭记忆书写内容。

## Execution

- Executor: w5-executor

## Draft Review Record

- dispatch review #review-20261224-w5-recommended-architecture-plan-1-1a9f4c6b to w5-reviewer
- 2026-12-24：iteration 1，共识 pass #review-20261224-w5-recommended-architecture-plan-1-1a9f4c6b
  - blocking 0。非 blocking 已吸收：Goal 1 显式点名「路由」层裁决；基线措辞「定稿文本供采纳」改为明确 §1 即定稿基础；http_router wasm 项归属改为 W2 §6.3。

## Verification

- pass age-docs 20261224-1200 exit=0 payload=a349397733be69946148b92fb01c14ecea04070ec499210deed775b9aae71419
- payload a349397733be69946148b92fb01c14ecea04070ec499210deed775b9aae71419 base=ab6a7c83a1234ed80968b5d5d510859df7dea445 paths=["docs/logs/2026/12-24-web-frameworks.md","docs/moonbit-guide/08-web-frameworks/00-index.md","docs/moonbit-guide/08-web-frameworks/05-recommended-architecture.md","docs/plans/web-frameworks/2026-12-24-1200-w5-recommended-architecture-plan.md","docs/roadmaps/moonbit-web-framework-roadmap.md"]

## Closure

- dispatch audit #audit-20261224-w5-recommended-architecture-plan-1-5e2b8d40 to w5-auditor
- accepted #audit-20261224-w5-recommended-architecture-plan-1-5e2b8d40 payload=a349397733be69946148b92fb01c14ecea04070ec499210deed775b9aae71419 ownership=whole-files
  - 结论：五层裁决全覆盖且否决理由完备；§3 自研子集裁决的 N1–N5 关键证据逐条实证（15 依赖/moonasgi 绑定/无 socket/TestClient-only/wasm-gc 调度器 bug），N6 计数 ±1 与 §3.3 措辞为非 blocking（方向性偏保守）；W9/W10 无重开推导正确；payload 复算匹配；ownership 全文件。

## Deferred But Adjudicated
