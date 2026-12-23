---
status: active
mission: porting-difficulties
work-item: M4-WI21
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-2210-wi21-data-scale-perf-plan ERP 数据规模与性能移植方案

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M4-WI21（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md`（D4，中severity，已盘点）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`（Driver/Session 契约，已交付）、已交付 WI19（batchTrace 聚合边界结论）

## Current Baseline

- WI18–WI20 已交付（HEAD `ad4c196`）：域模型双轨、算法核心、状态机方案确立；WI19 已裁决 `TraceChainQuery.batchTrace`「kernel 纯聚合 / host 全量下推」方向。
- ERP 盘点 D4「数据规模与性能」严重度=中：已知锚点（`/Users/abc/app/nop-app-erp`）：`module-inventory/erp-inv-service/.../stock/StockMoveBookkeeper.java`（乐观锁）、`TraceChainQuery.batchTrace`（批次全量聚合）、分页 handler（平台 `IDialect.getPaginationHandler`）、`erp-fin-service` 的批量写入点。
- `07-porting-difficulties/nop-app-erp/04-data-scale-and-performance.md` 尚不存在（README WI21 行占位）。
- MoonBit 基线全绿；持久化契约参考平台 `nop-platform/05-persistence-boundary.md`（SqlDesc 参数化 + 方言表 + WI27 前置契约 W-1～W-4）。
- ERP 源码语料：`/Users/abc/app/nop-app-erp`（只读；证据禁取 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、构建副本）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/04-data-scale-and-performance.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 查询面：分页/过滤/排序语义（语料分页 handler 与排序键）→ MoonBit 查询描述（SqlDesc 扩展）+ 方言分页映射（接平台方言表）；(b) 批量面：批量写入/批量更新点盘点 → 批量 API 设计（参数化批量 SqlDesc、批大小策略）与事务内批处理（接 WI9 语义表）；(c) 聚合与追溯：`batchTrace` 批次全量聚合的性能边界 → WI19 已裁决方向的落地细化（kernel 聚合的输入契约 + host 下推的查询描述）；(d) 性能预算与验收：容量假设（单据量/行量）、索引依赖声明、性能验收的可测形式（无真实负载下的结构性验收：查询描述正确性 + 聚合复杂度断言）。
- P0/P1 原型要求衔接：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单无 ERP 性能原型 WI——本 WI 以 §5 scratch 样例（[V]，分页 SqlDesc 映射 + 批量 SqlDesc 组装 + 聚合复杂度断言的最小可运行样例）为最小可运行验证，§6 双分支写死原型归置（建议 roadmap 增补，或论证推迟至 WI27 EQL 原型合流——查询面验收天然依赖 EQL 子集落地）。
- 同步更新：`nop-app-erp/README.md`（WI21 行实链 + 状态）、`07-porting-difficulties/index.md`（WI21 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不做真实负载压测（无运行环境；验收为结构性断言）。
- 不实现生产级连接池/缓存（复用 WI10 契约）。
- 不处理 M5+ 难点。
- 不创建 `examples/prototypes/` 目录。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md`（D4 行）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/data-scale-scratch/`（gitignore、独立包、不并入根 workspace）。
- ERP 语料只读取证；MoonBit 侧验证不依赖 ERP 仓库构建。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 性能面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/04-data-scale-and-performance.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的分页/批量/聚合调用点（如分页 handler 设置处或批量提交循环）。）

- [x] Add: 取证：分页语义（分页参数与 handler 的使用点、默认页大小、深分页处理）、批量写入/更新点（`saveBatch`/循环提交类模式统计）、排序键与索引依赖（模型中 unique/index 声明取样）、`batchTrace` 聚合范围（承接 WI19 结论，记录输入契约所需字段）、大结果集流式处理是否存在。引用前 `ls`/`grep`/`wc` 核验；禁取副本目录；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（分页语义等价（页码/offset 两种语义都要映射）；参数化不可退化为拼接（WI10 契约）；聚合复杂度有上界断言；容量假设显式声明）、§3 候选方案 ≥3 个含否决理由（按 (a)–(d) 展开：keyset 分页 vs offset 分页 vs 双模；批量 API 参数化数组 vs 逐条循环；聚合 kernel 纯函数 vs 全下推 vs 分段混合（承袭 WI19 裁决细化）；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含容量假设表 + 每查询模式 → SqlDesc 形态映射）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的分页/批量/聚合调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D4 一致；候选方案有否决理由；容量假设表 + SqlDesc 映射完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `04-data-scale-and-performance.md`（§5、§6）, `_tmp/data-scale-scratch/`, `nop-app-erp/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（分页→SqlDesc 映射（offset/limit 双语义）+ 批量写入 SqlDesc 组装（参数化数组、批大小切片）+ 批次聚合的复杂度断言样例（O(n) 上界以计数器断言）+ 内联测试：双分页语义、批量切片边界、聚合复杂度）。在 `_tmp/data-scale-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「双分页语义各有测试」「批量切片边界（0/1/N/非整除）有测试」「聚合复杂度断言存在」），并显式处理原型归置（双分支写死：查询面验收依赖 EQL 子集落地——建议与 WI27 EQL 原型合流验收，或论证独立原型；无 as-needed 残留）。
- [x] Fix: `nop-app-erp/README.md` WI21 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI21 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI21 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi21-executor

## Draft Review Record

- dispatch review #review-20261223-wi21-data-scale-perf-1-d43e91a7 to wi21-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi21-data-scale-perf-1-d43e91a7
  - 无 blocking。P2 ×1 已采纳：原型归置双分支钉死——默认分支一（roadmap 增补提案随本 WI 验收提交 coordinator 裁决）；分支二仅在 coordinator 明确否决分支一时激活（论证推迟至 WI27 EQL 原型合流）。Nit ×1 已采纳：Phase 1 若发现影响 (a)–(d) 的缓存/异步批量模式，记入 §8 而非静默丢弃（语料约 49 个 cache 引用文件、部分 CompletableFuture 用法）。

## Verification

- pass moon-check 20261223-2210 exit=0 payload=8ed99ce4f23fc1fa5898aacc507cc557aab705d231610dfb5dcc882d1e1192c5
- pass moon-test 20261223-2210 exit=0 payload=8ed99ce4f23fc1fa5898aacc507cc557aab705d231610dfb5dcc882d1e1192c5
- pass age-docs 20261223-2210 exit=0 payload=8ed99ce4f23fc1fa5898aacc507cc557aab705d231610dfb5dcc882d1e1192c5
- payload 8ed99ce4f23fc1fa5898aacc507cc557aab705d231610dfb5dcc882d1e1192c5 base=ad4c1967fcf2d6547cfa9da043563d45387dcf2c paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-app-erp/04-data-scale-and-performance.md","docs/moonbit-guide/07-porting-difficulties/nop-app-erp/README.md","docs/plans/porting-difficulties/2026-12-23-2210-wi21-data-scale-perf-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi21-data-scale-perf-1-b55a6e30 to wi21-auditor
- accepted #audit-20261223-wi21-data-scale-perf-1-b55a6e30 payload=8ed99ce4f23fc1fa5898aacc507cc557aab705d231610dfb5dcc882d1e1192c5 ownership=whole-files
  - 结论：八节结构合规；4 子问题候选含否决理由 + 容量假设表 + 查询模式→SqlDesc 映射表；[V] 独立复跑成立（scratch 四后端 9/9，双运行位置声明）；证据行级复核（TraceChainQuery:169-188/:229-241、ErpFinApDocRuleClassifier:131-132、ErpFinAccountingPeriodProcessor:339-341、StockMoveBookkeeper:265-283、_app.orm.xml 索引核实——ErpInvStockMoveLine/Ledger 无 batchNo 索引新发现 R-1）；诚实性达标（CompletableFuture 0 命中如实登记为未证实而非静默丢弃；setLimit=273/setOffset=0 分页实态）；钉死双分支裁决写死；R-6 缓存失效横切登记；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI21 tick（digest 归一化收敛）；nit（cache 引用文件计数 46 vs 44 为 grep 口径差，承重的 7 处 ConcurrentHashMap 精确）不处置；既有 garbled Σ 债务维持登记不动。**M4 nop-app-erp 难点 4/4 全部完成**（原型归置分支一的 erp_data_scale 增补提案已随验收登记，待 coordinator 在 roadmap 层面裁决）。

## Deferred But Adjudicated
