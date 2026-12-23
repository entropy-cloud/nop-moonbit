---
status: active
mission: porting-difficulties
work-item: M2-WI9
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-1150-wi9-concurrency-tx-plan 并发、异步与事务：线程池/锁 → 结构化并发 + host 事务

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M2-WI9（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D4）、`docs/plans/porting-difficulties/2026-12-23-0810-wi6-error-model-plan.md` 等已交付先例、`docs/moonbit-guide/03-engineering/async-and-concurrency.md`

## Current Baseline

- WI6–WI8 已交付（HEAD `4df6822`）：方案文档八节结构、scratch 四后端验证、accept-then-tick 流程均已确立并稳定运行。
- 平台盘点 D4「concurrency + transactions」严重度=高（P0 级）：Java 线程池/锁/`CompletionStage`/事务边界（`ITransactionManager`/`ITransaction`，`TransactionTemplateImpl` 的 rollback 语义）是服务层与 ORM 的公共地基。
- `07-porting-difficulties/nop-platform/04-concurrency-and-transactions.md` 尚不存在。
- MoonBit 基线全绿；语言能力参考 `docs/moonbit-guide/03-engineering/async-and-concurrency.md`（async/await 语义、结构化并发、宿主差异）与 `05-` 前置说明：**本 worktree 无 05/06 目录，禁止引用**。
- 语料：`/Users/abc/app/nop-entropy`（只读；证据禁取 `_tmp/`、`target/`、构建副本）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-platform/04-concurrency-and-transactions.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 线程池/executor 模型 → MoonBit 无原生线程下的策略（host async runtime / 结构化并发 / 协作式调度；按后端 wasm/js/native 分别说明）；(b) `CompletionStage`/回调链 → async/await 或显式续体；(c) 锁与共享状态（synchronized/ConcurrentHashMap/ThreadLocal 上下文）→ 单线程事件循环下的不变量重构 + 需要真并发的 host 原语边界；(d) 事务边界：**编程式**事务（`TransactionTemplateImpl.runInTransaction/runInTransactionAsync` 的 `TransactionPropagation` 传播行为与 rollback 判定 `NopException.shouldRollback`，action 层入口包装如 `BizActionInvoker`；语料未发现 `@Tx` 注解，若取证发现则一并覆盖）→ host 事务适配接口 + 抽象语义表（含 `suspendTransaction` 挂起/恢复）。
- P0 原型要求衔接：roadmap 分级标准要求 P0 难点必须有可运行原型或说明理由；M6 清单无并发/事务原型 WI——本 WI 以 §5 scratch 样例（[V]）为最小可运行验证，§6 显式给出完整原型的归置（建议 roadmap 增补，或论证推迟理由）。
- 同步更新：`nop-platform/README.md`、`07-porting-difficulties/index.md`（WI9 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不实现生产级事务管理器/线程池（仅推荐方案 + 最小样例）。
- 不创建任何 `examples/prototypes/` 目录。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。
- 不处理 WI10+ 难点（持久化边界属 WI10，仅划界不展开）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D4 行）、`docs/moonbit-guide/03-engineering/async-and-concurrency.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/concurrency-tx-scratch/`（gitignore、独立包、不并入根 workspace）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 并发/事务面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-platform/04-concurrency-and-transactions.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的并发或事务调用点，如 `TransactionTemplateImpl` 的 execute/rollback 分支或线程池提交点。）

- [x] Add: 取证：线程池/executor 的创建与使用点（`Executors.`/`ThreadPoolExecutor`）、`CompletionStage`/`CompletableFuture` 编排点（含 `FutureHelper` 类工具）、synchronized/并发容器/ThreadLocal（盘点已引 `ResourceTenantManager` ThreadLocal）、事务面（`ITransaction`/`ITransactionManager`/`TransactionTemplateImpl` 的传播与 rollback 判定：`runInTransaction`/`runInTransactionAsync` + `TransactionPropagation` + `NopException.shouldRollback`）、事务入口包装层（如 `BizActionInvoker`；事务注解：语料未发现 `@Tx`，若取证发现则覆盖）。引用前 `ls`/`grep` 核验；禁取副本目录；未核实符号不得写入文档（WI7 符号教训）。
- [x] Add: 写 §1 问题、§2 约束与不变量（事务原子性/传播语义等价、上下文（tenant/trace）传播不丢、死锁/free 等价、各后端并发能力差异表）、§3 候选方案 ≥3 个含否决理由（如：全同步单线程化（否决：吞吐）/ host async 直译 / 结构化并发 + 显式 cancellation / 每后端分支实现；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含事务语义表：传播行为 × host 能力矩阵）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的并发/事务调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D4 一致；候选方案有否决理由；事务语义表完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2；Phase 1 未改动 owner 文档）。
- [x] No log entry required（聚合记录在 Phase 2；Phase 1 未写日志）。

## Phase 2 — 可编译样例与状态同步

Targets: `04-concurrency-and-transactions.md`（§5、§6）, `_tmp/concurrency-tx-scratch/`, `nop-platform/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（结构化并发组合子 + 显式 cancellation + 事务边界抽象 `withTx` 的语义骨架 + 内联测试；不依赖真实 host 事务，用可注入的事务资源 mock 验证 commit/rollback 分支）。在 `_tmp/concurrency-tx-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「withTx 正常路径 commit、抛错路径 rollback 均有测试」「cancellation 传播不泄漏资源」「传播行为表逐格对照 Java 语义」），并显式处理 P0 原型归置（建议 roadmap 增补并发/事务原型 WI 或论证推迟理由）。
- [x] Fix: `nop-platform/README.md` WI9 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI9 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI9 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi9-executor

## Draft Review Record

- dispatch review #review-20261223-wi9-concurrency-tx-1-3e7c84a5 to wi9-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi9-concurrency-tx-1-3e7c84a5
  - blocking ×1 已修复：`@Tx` 注解在语料中不存在（已 grep 验证）——Goals (d) 与 Phase 1 取证项改为编程式事务表述（`TransactionTemplateImpl` 传播/rollback 分支 + `BizActionInvoker` 入口包装；「若取证发现注解则覆盖」）。
  - Nit ×2 已采纳：Goals (d) 显式命名 `suspendTransaction` 挂起/恢复；§6 的「roadmap 增补 或 论证推迟」两分支均须落成文字裁决（不得留 as-needed）。

## Verification

- pass moon-check 20261223-1211 exit=0 payload=0466deb1973e7c95187aca10e7e5806f9f3c5f438827750935076959c3bd7fe5
- pass moon-test 20261223-1211 exit=0 payload=0466deb1973e7c95187aca10e7e5806f9f3c5f438827750935076959c3bd7fe5
- pass age-docs 20261223-1211 exit=0 payload=0466deb1973e7c95187aca10e7e5806f9f3c5f438827750935076959c3bd7fe5
- payload 0466deb1973e7c95187aca10e7e5806f9f3c5f438827750935076959c3bd7fe5 base=4df682257974d8a9b210f5684871900257487683 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/04-concurrency-and-transactions.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md","docs/plans/porting-difficulties/2026-12-23-1150-wi9-concurrency-tx-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi9-concurrency-tx-1-b6a03d17 to wi9-auditor
- accepted #audit-20261223-wi9-concurrency-tx-1-b6a03d17 payload=0466deb1973e7c95187aca10e7e5806f9f3c5f438827750935076959c3bd7fe5 ownership=whole-files
  - 结论：八节结构合规，4 候选含否决理由；[V] 独立复跑成立（wasm/js/native 10/10，wasm-gc unsupported=10 为 guide §6 明文的后端差异并已在文档如实登记）；15+ 证据路径与行级引用复核（TransactionTemplateImpl 242–324、NopException:110、BizActionInvoker 48/70、TransactionalMethodInterceptor 29–43 等）；`@Transactional`=编程式模板的声明式外壳定性经语料核实；符号卫生达标（guide 外原语经 mbti 核验并按 §2 政策登记）；§6 P0 裁决双分支写死；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI9 tick（digest 归一化收敛）；nit（spawn_loop guide 未载但 mbti 已核验）按文档 §2 政策可接受；既有 garbled Σ 债务维持登记不动。

## Deferred But Adjudicated
