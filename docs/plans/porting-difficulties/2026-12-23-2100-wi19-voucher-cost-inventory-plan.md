---
status: active
mission: porting-difficulties
work-item: M4-WI19
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-2100-wi19-voucher-cost-inventory-plan ERP 凭证、成本与库存核心算法移植方案

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M4-WI19（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md`（D2，高severity，已盘点）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/03-value-and-numeric-model.md`（定点数值方案直接复用）、已交付 M4-WI18（域模型双轨）

## Current Baseline

- WI18 已交付（HEAD `b23df9a`）：域模型双轨 + delta layering + 离线生成器方案确立。
- ERP 盘点 D2「凭证/成本/库存核心算法」严重度=高：已知锚点（`/Users/abc/app/nop-app-erp`）：`module-finance/erp-fin-service/src/main/java/app/erp/fin/service/entity/ErpFinVoucherBizModel.java` 第 217–238 行借贷平衡断言（null→ZERO + compareTo）、`module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/stock/StockMoveBookkeeper.java`（482 行，第 272 行 `tryUpdateWithVersionCheck` 乐观锁过账）、`module-inventory/.../costing/` 7 种成本策略 + `CostMethodResolver`、`TraceChainQuery.batchTrace` 批次全量聚合、`state-machines/fin-voucher.fsm.xml`（DRAFT→POSTED 平衡条件）。
- `07-porting-difficulties/nop-app-erp/02-voucher-cost-inventory.md` 尚不存在（README WI19 行占位）。
- MoonBit 基线全绿；数值表示复用平台 `nop-platform/03-value-and-numeric-model.md` 的 `Dec{unscaled, scale}` 定点方案。
- ERP 源码语料：`/Users/abc/app/nop-app-erp`（只读；证据禁取 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、构建副本）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/02-voucher-cost-inventory.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 凭证平衡语义：借贷平衡断言（null→ZERO 归一、compareTo 金额比较）、`fin-voucher.fsm.xml` DRAFT→POSTED 的 `when` 条件 → MoonBit 纯函数平衡校验 + 状态前置条件表；(b) 成本计算：7 种成本策略（FIFO/LIFO/MovingAverage/WeightedAverage/Standard/Batch/Specific）+ `CostMethodResolver` → trait + 策略注册表（接 WI7 模式）+ 各策略的 MoonBit 算法映射（定点数值）；(c) 库存过账：`StockMoveBookkeeper` 的「算法+事务+ORM 会话」耦合拆解 → 纯算法核心（过账规则/库存余量推导）+ 事务边界（接 WI9 withTx 语义表）+ 并发控制（乐观锁语义 → 版本号校验的 kernel 内重放裁决）；(d) 批次追溯：`TraceChainQuery.batchTrace` 全量聚合 → MoonBit 聚合算法与性能边界（依赖 WI10 查询边界结论）。
- P0/P1 原型要求衔接：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单无 ERP 算法原型 WI——本 WI 以 §5 scratch 样例（[V]，借贷平衡 + 2 种成本策略 + 库存余量推导的最小可运行样例）为最小可运行验证，§6 双分支写死原型归置（建议 roadmap 增补 voucher_cost_inventory 原型 WI，或论证推迟理由）。
- 同步更新：`nop-app-erp/README.md`（WI19 行实链 + 状态）、`07-porting-difficulties/index.md`（WI19 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不迁移全部 7 种成本策略的生产实现（建立规则 + 2 种代表策略端到端样例，其余映射到规则表）。
- 不实现生产级事务管理器（事务语义复用 WI9 方案）。
- 不处理 WI20+ 难点。
- 不创建 `examples/prototypes/` 目录。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md`（D2 行）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/03-value-and-numeric-model.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/voucher-cost-scratch/`（gitignore、独立包、不并入根 workspace）。
- ERP 语料只读取证；MoonBit 侧验证不依赖 ERP 仓库构建。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 算法面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/02-voucher-cost-inventory.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的算法调用点（如 `StockMoveBookkeeper.java:272` 乐观锁过账或 `ErpFinVoucherBizModel.java:217` 平衡断言）。）

- [x] Add: 取证：凭证平衡断言全文（`ErpFinVoucherBizModel.java:217-238`：null 归一、比较方向、错误路径）、fsm 条件（`fin-voucher.fsm.xml` 的 when 表达式与状态集）、7 种成本策略各自的算法体（加权/移动平均的更新公式、FIFO/LIFO 的队列语义、Standard 的差异处理、Batch/Specific 的批次绑定）与 `CostMethodResolver` 的选择规则、`StockMoveBookkeeper` 的过账流程（余量推导、版本校验、回滚路径）、`TraceChainQuery.batchTrace` 的聚合范围。引用前 `ls`/`grep`/`wc` 核验；禁取副本目录；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（金额精度不丢（接 WI8 定点）；平衡不变量：任何过账后借=贷；余量非负不变量；算法与 IO 分离（纯函数核心）；并发下的余量一致性（乐观锁语义））、§3 候选方案 ≥3 个含否决理由（按 (a)–(c) 展开：f64 金额（否决，接 WI8）；策略 trait + 注册表 vs match 分派；算法核心纯函数化 + IO 边界（推荐方向）vs 直译带会话耦合；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含策略映射表：7 种策略各自的 MoonBit 算法要点 + 实现优先级）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的算法调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D2 一致；候选方案有否决理由；策略映射表完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `02-voucher-cost-inventory.md`（§5、§6）, `_tmp/voucher-cost-scratch/`, `nop-app-erp/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（借贷平衡校验纯函数（null→ZERO 归一 + compareTo 等价）+ MovingAverage 与 FIFO 两种成本策略（定点数值）+ 库存余量推导（乐观版本号校验语义）+ 内联测试：平衡/不平衡正反例、策略计算对账、余量非负不变量违反路径）。在 `_tmp/voucher-cost-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「平衡校验对语料断言语义逐条对账」「每种已实现策略有对账向量」「余量非负违反有测试」），并显式处理原型归置（双分支写死：建议 roadmap 增补 voucher_cost_inventory 原型 WI 或论证推迟至 WI30 状态机原型合流）。
- [x] Fix: `nop-app-erp/README.md` WI19 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI19 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI19 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi19-executor

## Draft Review Record

- dispatch review #review-20261223-wi19-voucher-cost-inventory-1-9e07b4c3 to wi19-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi19-voucher-cost-inventory-1-9e07b4c3
  - 无 blocking。Nit ×1 备案：costing 目录完整实路径为 `module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/`（在 `service/` 下非 `stock/` 下）——§8 证据以完整实路径落档。

## Verification

- pass moon-check 20261223-2110 exit=0 payload=e95f782a68a0a84e80708bc03435992306fa6ad013817fcdf60ee1d076728312
- pass moon-test 20261223-2110 exit=0 payload=e95f782a68a0a84e80708bc03435992306fa6ad013817fcdf60ee1d076728312
- pass age-docs 20261223-2110 exit=0 payload=e95f782a68a0a84e80708bc03435992306fa6ad013817fcdf60ee1d076728312
- payload e95f782a68a0a84e80708bc03435992306fa6ad013817fcdf60ee1d076728312 base=b23df9a5d65945292db7b58a32b6fab8a346d4b0 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-app-erp/02-voucher-cost-inventory.md","docs/moonbit-guide/07-porting-difficulties/nop-app-erp/README.md","docs/plans/porting-difficulties/2026-12-23-2100-wi19-voucher-cost-inventory-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi19-voucher-cost-inventory-1-64b1a3e8 to wi19-auditor
- accepted #audit-20261223-wi19-voucher-cost-inventory-1-64b1a3e8 payload=e95f782a68a0a84e80708bc03435992306fa6ad013817fcdf60ee1d076728312 ownership=whole-files
  - 结论：八节结构合规；5 候选含否决理由（直译三合一耦合/硬分派/全量物化均否决）；7 策略映射表含优先级；[V] 独立复跑成立（scratch 四后端 12/12：validate_balance/dec_or_zero/can_post/try_update_with_version_check/replay_update/MovingAverage/Fifo/StrategyRegistry 对应）；证据行级复核（ErpFinVoucherBizModel.java:222-238 语义映射 null→ZERO+dec_compare、fsm:11 when、StockMoveBookkeeper:272、costing/ 完整实路径 7 策略+Resolver、TraceChainQuery:169）；§6 双分支裁决写死（voucher_cost_inventory WI vs WI30 合流，未端到端策略已登记）；R-1 真实 driver 冲突窗口归 WI10；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI19 tick（digest 归一化收敛）；既有 garbled Σ 债务维持登记不动。

## Deferred But Adjudicated
