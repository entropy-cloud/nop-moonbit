---
status: active
mission: web-frameworks
work-item: M1-WI1
verify: [age-docs]
---

# 2026-12-24-0800-w1-ecosystem-matrix-plan MoonBit Web 生态能力矩阵

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` M1-WI1（用户 2026-12-24 目标）
> Related: `docs/moonbit-guide/index.md`、`docs/moonbit-guide/07-porting-difficulties/index.md`、`docs/age-guides/plan-authoring-and-execution.md`

## Current Baseline

- 本 roadmap 11 个 WI（M1–M4）0/11 完成；W1 无前置依赖，是首个可执行项。
- `docs/moonbit-guide/` 已有 00–04 + 07-porting-difficulties（35 WI 全部交付）；`08-web-frameworks/` 尚不存在。
- 语料 `~/ai/moonbit/`（800 仓库本地克隆，`_research/CATALOG.md` 总目录，只读）含目标项目本地克隆：`moonbitlang/core`（async/http/websocket/tls/socket）、`http-server-mbt`、`moonhttp`、`http_router`、`moonback`、`rabbita`、`warren`、`proton`、`otelmoonback`、`postgres.mbt`、`sqlite3.mbt`（执行时以 `ls ~/ai/moonbit` 实际路径为准，逐一确认目录名后引用，不得凭记忆写路径）。
- 工具链 `moon 0.1.20261207`（`export PATH="$HOME/.moon/bin:$PATH"`）；07-porting-difficulties 七个原型包四后端全绿为复用基线。
- `docs/moonbit-guide` 已纳入 `tools/check-doc-references.mjs` 的 DOC_ROOTS，新增文档必须通过引用检查。

## Goals

- 建立 `docs/moonbit-guide/08-web-frameworks/` 目录：`00-index.md`（唯一入口，路由 W1–W11 交付物 + 状态图例）+ `01-ecosystem-matrix.md`（W1 交付物）。
- 能力矩阵覆盖 roadmap W1 点名的全部目标：`moonbitlang/core/async`（http/websocket/tls/socket/fs）、`http-server-mbt`、`moonhttp`、`http_router`、`moonback`+`rabbita`+`warren`、`proton`、`otelmoonback`、`postgres.mbt`（client/pgpool）、`sqlite3.mbt`。
- 每行给出：API 形态（关键类型/函数签名摘录，逐符号 grep 验证）、可用后端（native/js/wasm-gc/classic-wasm，标注证据来源）、维护活跃度、证据路径（语料内相对路径，禁引 `_tmp`/`target`/`build` 目录）。
- 在 `docs/moonbit-guide/index.md` 主索引登记 `08-web-frameworks/` 入口。

## Non-Goals

- 不做服务端模型/数据访问深读（W2/W3）与 GraphQL 裁决文档（W4）——矩阵只做能力存在性与 API 形态级验证。
- 不写任何示例代码（`examples/web/` 属 W6+）；矩阵中的 API 摘录是语料引用，不是新代码。
- 不修改 roadmap 勾选（勾选由 coordinator 在验收后执行）。

## Task Route

- Type: `verification or audit work`（生态调研文档，证据驱动）
- Owner Docs: `docs/roadmaps/moonbit-web-framework-roadmap.md`、`docs/moonbit-guide/index.md`
- Skill Selection Basis: Skill: none（纯文档调研；WI7 教训——引用符号必须 grep 实证——作为纪律执行）。

## Infrastructure And Config Prereqs

- 语料只读约束：`~/ai/moonbit/` 禁改；一切证据以相对路径引用源码文件。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 目录骨架与主索引登记

Targets: `docs/moonbit-guide/08-web-frameworks/00-index.md`, `docs/moonbit-guide/index.md`

- [x] Add: 创建 `08-web-frameworks/00-index.md`：60 秒用法 + 状态图例（⏳ 计划中 / 🚧 调研中 / ✅ 已交付）+ W1–W11 全量 WI→交付物映射表（Owner 路径 + 依赖 + 当前状态；标注标签约定：roadmap 行标签 `W<n>` ↔ 台账 `work-item` 规范形 `M<section>-WI<n>`，如 W11 → M4-WI11）+ 复用资产指针（07-porting-difficulties 原型与关键约束切分线）。
- [x] Add: 在 `docs/moonbit-guide/index.md` §1 任务路由、§2 目录树、§3 文档登记表三处登记 `08-web-frameworks/`（沿用 WI1-porting 先例：三处缺一不完整）。
- [x] Proof: `node tools/check-doc-references.mjs` 通过；索引映射表与 roadmap 11 个 WI 一一对应。

Exit Criteria:

- [x] `08-web-frameworks/00-index.md` 可作冷启动入口：新会话只读它 + roadmap 即知道每个 WI 的交付物路径与状态。
- [x] `docs/moonbit-guide/index.md` 三处登记完成，无悬空链接。
- [x] No log entry required（骨架创建不含决策；聚合记录在 Phase 2 后统一落日志）。

## Phase 2 — 能力矩阵主体

Targets: `docs/moonbit-guide/08-web-frameworks/01-ecosystem-matrix.md`, `docs/logs/2026/12-24-web-frameworks.md`

- [x] Add: 矩阵文档，结构 = 元信息头（源/证据/状态）→ 总览矩阵表（项目 × 角色 × 后端可用性 × 活跃度 × 证据路径）→ 逐项目小节（`core/async` 五模块、http-server-mbt、moonhttp、http_router、moonback/rabbita/warren、proton、otelmoonback、postgres.mbt、sqlite3.mbt），每小节含 API 形态摘录（真实签名，grep 验证）与后端矩阵（`moon.mod`/`moon.pkg` target 声明为证）。
- [x] Proof: 每个被引用符号在语料中有唯一可查出处；文档内的语料相对路径全部真实存在（用脚本或逐一 `ls` 验证）；对每个项目给出 W2/W3/W5 需要进一步深读的开放问题清单（≥1 条/项目，作为后续 WI 输入）。
- [x] Add: 落 `docs/logs/2026/12-24-web-frameworks.md` 聚合记录：矩阵结论摘要（可用/不可用/存疑三栏）、关键后端约束确认（wasm-gc 无 socket/TLS）、对 W5 推荐方案的初步信号。

Exit Criteria:

- [x] 矩阵覆盖 roadmap W1 点名的全部目标项目，无缺行；每个结论有语料证据路径。
- [x] 文档通过 age-docs 三门禁；无凭记忆书写的符号或路径（WI7 教训执行）。
- [x] `docs/logs/2026/12-24-web-frameworks.md` 落盘且登记于日志索引（如该索引存在）。

## Execution

- Executor: w1-executor

## Draft Review Record

- dispatch review #review-20261224-w1-ecosystem-matrix-plan-1-b3c72e91 to w1-reviewer
- 2026-12-24：iteration 1，共识 pass #review-20261224-w1-ecosystem-matrix-plan-1-b3c72e91
  - blocking 0。非 blocking 已吸收：Phase 1 映射表补标签约定（roadmap `W<n>` ↔ 台账 `M<sec>-WI<n>`）；执行时矩阵证据列记录语料实际子根（official/community/ecosystem）路径。

## Verification

- pass age-docs 20261224-0800 exit=0 payload=b019c8ffdb952efd91c2f39d325682a3b0ee0d66edd15bccfdab4fd8e578a72e
- payload b019c8ffdb952efd91c2f39d325682a3b0ee0d66edd15bccfdab4fd8e578a72e base=92795ee0fa8a3f9cbbf5c4ca601b0c9482a9ab47 paths=["docs/logs/2026/12-24-web-frameworks.md","docs/moonbit-guide/08-web-frameworks/00-index.md","docs/moonbit-guide/08-web-frameworks/01-ecosystem-matrix.md","docs/moonbit-guide/index.md","docs/plans/web-frameworks/2026-12-24-0800-w1-ecosystem-matrix-plan.md","docs/roadmaps/moonbit-web-framework-roadmap.md"]

## Closure

- dispatch audit #audit-20261224-w1-ecosystem-matrix-plan-1-d94a05f7 to w1-auditor
- accepted #audit-20261224-w1-ecosystem-matrix-plan-1-d94a05f7 payload=b019c8ffdb952efd91c2f39d325682a3b0ee0d66edd15bccfdab4fd8e578a72e ownership=whole-files
  - 结论：W1 全目标覆盖无缺行；抽查约 40 条语料路径 + 约 25 个符号逐字节核对无凭记忆引用；后端声明 3 项实证吻合；payload 复算精确匹配；ownership 全文件无夹带。非 blocking a/b/c（moonhttp examples 子包 supported_targets 措辞、index §2 树内文件名、日志文件名后缀先例）留后续触摸时修正，不阻塞。

## Deferred But Adjudicated
