---
status: active
mission: porting-difficulties
work-item: M5-WI25
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-2310-wi25-tenant-edge-throughput-plan IoT 多租户、边缘同步与吞吐移植方案

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M5-WI25（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md`（D4，中severity，已盘点）、已交付 WI22（TelemetryEvent 出口）/WI23（BoundedWriteQueue 背压）/WI24（CEP 编排管线）

## Current Baseline

- WI22–WI24 已交付（HEAD `e3955d1`）：TelemetryEvent 出口、时序管线、CEP/影子管线均已确立。
- IoT 盘点 D4「租户限流/边缘水位/吞吐」严重度=中：已知锚点（`/Users/abc/app/nop-app-iot`）：`module-tenant/iot-tenant-service/src/main/java/io/nop/app/iot/tenant/service/quota/TenantMessageRateLimiter.java`（225 行：fail-open + 1 分钟窗口桶）、`module-edge/`（边缘同步，具体类 Phase 1 取证）、租户隔离数据面（盘点 D2 九方法全携租户 javadoc）。SLA 值（每租户 TPS 目标）语料是否存在待取证——不存在则容量假设表以盘点口径登记。
- `07-porting-difficulties/nop-app-iot/04-tenant-edge-throughput.md` 尚不存在（README WI25 行占位）。
- MoonBit 基线全绿。
- IoT 源码语料：`/Users/abc/app/nop-app-iot`（只读；证据禁取 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/`、语料根 `_vfs/`——各 module `src/main/resources/_vfs/` 原件除外）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/04-tenant-edge-throughput.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 租户限流：`TenantMessageRateLimiter` 的窗口桶限流语义（1 分钟窗口、fail-open 策略、每租户独立桶）→ MoonBit kernel 限流器纯函数（滑动窗口桶 + 超额裁决枚举：allow/reject/fail_open）与 fail-open 语义保真（限流器故障不得阻断业务——显式裁决保留或改为 fail-closed 并登记损失）；(b) 边缘同步：edge 模块的同步机制（水位/断点续传/冲突处理盘点）→ MoonBit 侧同步状态机与水位管理的 kernel 承载部分；(c) 吞吐管线：TelemetryEvent → 限流 → 批量 → 时序的端到端管线拓扑（复用 WI23 BoundedWriteQueue/WI24 编排范式），吞吐预算的结构性断言（批大小/队列深度/丢弃计数联动）；(d) 容量假设与验收：SLA 值登记（存在则引证据，不存在则以盘点口径显式声明假设）、结构性验收清单。
- P0/P1 原型要求衔接：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单无租户/吞吐原型 WI——本 WI 以 §5 scratch 样例（[V]，限流器纯函数 + 吞吐管线预算断言的最小可运行样例）为最小可运行验证，§6 双分支写死原型归置（建议 roadmap 增补 tenant_throughput 原型 WI，或论证推迟理由，双分支写死）。
- 同步更新：`nop-app-iot/README.md`（WI25 行实链 + 状态）、`07-porting-difficulties/index.md`（WI25 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不实现生产级分布式限流/边缘同步协议全栈（仅语义模型 + 最小样例）。
- 不做真实压测（结构性断言验收，承袭 WI21 先例）。
- 不处理 M6+ 难点。
- 不创建 `examples/prototypes/` 目录。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md`（D4 行）、`docs/moonbit-guide/03-engineering/async-and-concurrency.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/tenant-edge-scratch/`（gitignore、独立包、不并入根 workspace）。
- IoT 语料只读取证；MoonBit 侧验证不依赖 IoT 仓库构建。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 租户/边缘/吞吐面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/04-tenant-edge-throughput.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的限流或同步调用点（如 `TenantMessageRateLimiter.java` 的窗口桶判断处或 edge 同步水位推进处）。）

- [x] Add: 取证：`TenantMessageRateLimiter.java` 限流语义全文（窗口桶结构、fail-open 触发条件、每租户桶隔离、配额来源）、`module-edge/` 模块清单与同步机制（水位记录、断点续传、冲突/去重、批量上行）、租户隔离数据面证据（租户键贯穿：WI23 已引九方法全携租户 javadoc）、SLA/配额配置值（是否存在配置文件或常量）、管线各环节容量常量（队列 1000 承接 WI23 INV-T4；批常量实值待取证——语料已知 `BATCH_CHUNK=2900`（PgTelemetryStore.java:149），不得锚定未核实的「500」）。引用前 `ls`/`grep`/`wc` 核验；禁取副本目录；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（fail-open 语义裁决为第一决策；限流判定确定性；水位单调不减；丢弃/拒绝可观测（计数不静默）；管线预算联动（限流→队列→批））、§3 候选方案 ≥3 个含否决理由（按 (a)–(c) 展开：限流 kernel 纯函数 vs host 直译（否决：无线程）；fail-open 保留 vs fail-closed 改造；边缘水位 kernel 状态机 vs 全 host；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含管线预算表：各环节容量/批大小/丢弃策略联动 + 容量假设表（SLA 值登记））。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的限流/同步调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D4 一致；候选方案有否决理由；管线预算表 + 容量假设表完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `04-tenant-edge-throughput.md`（§5、§6）, `_tmp/tenant-edge-scratch/`, `nop-app-iot/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（滑动窗口限流器纯函数（每租户桶 + 超额裁决枚举 + fail-open 路径）+ 边缘水位状态机（单调不减 + 回退拒绝）+ 吞吐管线预算断言（限流→队列→批联动计数器）+ 内联测试：窗口边界、fail-open 触发、水位回退拒绝、预算联动）。在 `_tmp/tenant-edge-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「限流窗口边界有正反例」「fail-open 路径有测试」「水位单调有测试」「预算联动断言存在」），并显式处理原型归置（双分支写死：建议 roadmap 增补 tenant_throughput 原型 WI 或论证推迟至 WI32 ts_query 原型合流；无 as-needed 残留）。
- [x] Fix: `nop-app-iot/README.md` WI25 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI25 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI25 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi25-executor

## Draft Review Record

- dispatch review #review-20261223-wi25-tenant-edge-throughput-1-07b64f3a to wi25-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi25-tenant-edge-throughput-1-07b64f3a
  - 无 blocking。P2 ×1 已采纳：批常量「500」为未核实符号（语料实值 `BATCH_CHUNK=2900`，PgTelemetryStore.java:149）——取证项改为「队列 1000 承接 WI23 INV-T4；批常量实值待取证」，禁止锚定虚构数字。Nit ×2 已采纳：Related 行补 WI24（CEP 编排管线为最近姊妹）；SLA 无常量的兜底分支经评审确认会实际触发。评审实证锚点：WINDOW_MS=60_000L :39、fail-open :27/:80/:173-174、EdgeSyncService.java 91 行（javadoc :20-21「水位只进不退（回退拒绝）」+ gatewayId+dataType UK）。

## Verification

- pass moon-check 20261223-2311 exit=0 payload=6f0e41c3839b57a2f08904b22f8c3cdbb8b1c48691a237cf4173e3c043b23315
- pass moon-test 20261223-2311 exit=0 payload=6f0e41c3839b57a2f08904b22f8c3cdbb8b1c48691a237cf4173e3c043b23315
- pass age-docs 20261223-2311 exit=0 payload=6f0e41c3839b57a2f08904b22f8c3cdbb8b1c48691a237cf4173e3c043b23315
- payload 6f0e41c3839b57a2f08904b22f8c3cdbb8b1c48691a237cf4173e3c043b23315 base=e3955d1c7b0869f4125728a8ad5443e977915d48 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-app-iot/04-tenant-edge-throughput.md","docs/moonbit-guide/07-porting-difficulties/nop-app-iot/README.md","docs/plans/porting-difficulties/2026-12-23-2310-wi25-tenant-edge-throughput-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi25-tenant-edge-throughput-1-88d1f5c2 to wi25-auditor
- accepted #audit-20261223-wi25-tenant-edge-throughput-1-88d1f5c2 payload=6f0e41c3839b57a2f08904b22f8c3cdbb8b1c48691a237cf4173e3c043b23315 ownership=whole-files
  - 结论：八节结构合规；4 子问题候选含否决理由（host 直译/全 host 水位/向量时钟/fail-closed 均否决，fail-open 保留显式化）；限流器纯函数（bucket_index 对齐 WINDOW_MS=60_000L、Allow/Reject/FailOpen 三值、fail-open 不写计数器）+ 边缘水位单调状态机（只拒严格小于=等值幂等，回退回带 gatewayKey/dataType+current/attempted）+ 管线预算联动断言（L1–L5 计数联动）；[V] 独立复跑成立（scratch 四后端 9/9 无 unsupported，双运行位置声明）；批常量纠正为实值 BATCH_CHUNK=2900（全文无「500」作常量）；SLA 证伪登记（grep sla|tps 零命中，容量假设表 inventory 口径）；10 条证据路径行级复核；§6 双分支写死；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI25 tick（digest 归一化收敛）；nit（snapshot WARN 为咨询性、README/index 图例分工有意）不处置；既有 garbled 债务维持登记不动。**M5 nop-app-iot 难点 4/4 全部完成**（WI22–WI25）。

## Deferred But Adjudicated
