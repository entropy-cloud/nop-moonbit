---
status: active
mission: porting-difficulties
work-item: M5-WI23
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-2240-wi23-time-series-plan IoT 时序存储与查询下推移植方案

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M5-WI23（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md`（D2，高severity，已盘点：双后端逐位一致裁决是硬不变量）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`（SqlDesc/方言表契约复用）、已交付 WI22（TelemetryEvent 统一出口）

## Current Baseline

- WI22 已交付（HEAD `92fab26`）：TelemetryEvent 统一遥测出口 + FrameError 枚举确立；本 WI 消费该出口作为时序写入的输入。
- IoT 盘点 D2「时序双后端与查询/降采样语义」严重度=高：已知锚点（`/Users/abc/app/nop-app-iot`）：`module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/PgTelemetryStore.java`（495 行：ANSI ROW_NUMBER 降采样、整数除法分桶、有界队列 1000 丢弃计数背压）、第二时序后端（盘点记载双后端逐位一致裁决——具体实现类 Phase 1 取证）、`CepRuleEvaluator`（753 行）的时间窗口消费面。
- `07-porting-difficulties/nop-app-iot/02-time-series.md` 尚不存在（README WI23 行占位）。
- MoonBit 基线全绿；持久化契约参考平台 `nop-platform/05-persistence-boundary.md`（SqlDesc/方言表）。
- IoT 源码语料：`/Users/abc/app/nop-app-iot`（只读；证据禁取 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/`、语料根 `_vfs/`——各 module `src/main/resources/_vfs/` 原件除外）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/02-time-series.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 写入面：TelemetryEvent → 时序写入管线（缓冲/背压：有界队列 + 丢弃计数裁决的 MoonBit kernel 版本）与双后端差异面；(b) 查询/降采样语义：ROW_NUMBER 降采样与整数除法分桶 → MoonBit 纯函数语义（分桶函数/行号选择器）与 SQL 下推两种形态的对等验证（逐位一致硬不变量如何检验）；(c) 双后端裁决：两后端（PostgreSQL/其他）语义差异清单 → 方言表扩展（接平台 SqlDesc）或语义归一层；(d) 下推边界：哪些聚合 kernel 内做、哪些下推 SQL（接 WI19/WI21 的 kernel 纯聚合/下推二分范式）。
- P0/P1 原型要求衔接：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单 **WI32（时序查询模型原型）正是本难点原型**——本 WI §6 必须把验收标准写成 WI32 可直接执行的前置验收项；§5 scratch 样例（[V]，分桶降采样纯函数 + 丢弃计数背压 + 查询下推 SqlDesc 生成的最小可运行样例）。
- 同步更新：`nop-app-iot/README.md`（WI23 行实链 + 状态）、`07-porting-difficulties/index.md`（WI23 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不实现完整双后端驱动（PostgreSQL 走 WI10 Driver 契约；第二后端只做语义差异清单）。
- 不处理 WI24+ 难点。
- 不创建 `examples/prototypes/` 目录（WI32）。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md`（D2 行）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/time-series-scratch/`（gitignore、独立包、不并入根 workspace）。
- IoT 语料只读取证；MoonBit 侧验证不依赖 IoT 仓库构建。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 时序面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/02-time-series.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的降采样/背压调用点（如 `PgTelemetryStore.java` 的 ROW_NUMBER 降采样 SQL 或队列丢弃计数处）。）

- [x] Add: 取证：`PgTelemetryStore.java` 全量语义点（降采样 SQL/分桶公式/队列容量与丢弃计数/查询入口参数）、第二时序后端实现定位与语义差异（盘点「逐位一致」裁决的证据在哪）、写入入口（TelemetryEvent 消费点）、CepRuleEvaluator 的时间窗口消费形态、时序表 DDL/索引（如 _app.orm.xml 或建表脚本）。引用前 `ls`/`grep`/`wc` 核验；禁取副本目录；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（**双后端逐位一致为硬不变量**——同一输入序列两后端产生逐位相同结果，MoonBit 侧语义须可检验；降采样确定性；丢弃可观测（计数不静默）；参数化不可退化拼接（WI10 契约））、§3 候选方案 ≥3 个含否决理由（按 (a)–(d) 展开：降采样 kernel 纯函数 + 查询下推 vs 全下推 vs 全 kernel（数据量否决）；背压：kernel 有界队列模型 vs host 队列直译；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含降采样/分桶/背压的 MoonBit 语义规格 + 双后端一致性检验方法定稿）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的降采样/背压调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D2 一致；候选方案有否决理由；一致性检验方法完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `02-time-series.md`（§5、§6）, `_tmp/time-series-scratch/`, `nop-app-iot/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（整数除法分桶降采样纯函数 + 行号选择语义 + 有界队列丢弃计数背压 + 查询下推 SqlDesc 生成 + 内联测试：降采样确定性、分桶边界、队列满丢弃计数、SqlDesc 参数化）。在 `_tmp/time-series-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「降采样确定性有测试」「逐位一致检验方法（双实现对拍向量）有样例」「SqlDesc 参数化有测试」），并写成 **WI32（时序查询模型原型）可直接执行的前置验收项**（P0/P1 规则满足路径）；标注双分支归置（WI32 即原型落点，无需另行增补，或论证替代）。
- [x] Fix: `nop-app-iot/README.md` WI23 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI23 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI23 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi23-executor

## Draft Review Record

- dispatch review #review-20261223-wi23-time-series-1-b3e74c15 to wi23-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi23-time-series-1-b3e74c15
  - 无 blocking。P2 ×2 已采纳：第二时序后端按盘点已有证据锚定——`TdengineTelemetryStore.java`（649 行，TDengine CREATE STABLE 超表模式），经 `TelemetryStoreSelector` 选择（盘点 D2 证据 74–79 行），Phase 1 行锚定复核而非「定位」；写入入口锚点更正为 `ITelemetryIngestor`/`TelemetryIngestMessage` → `ITelemetryStore.writeAsync/writeBatchAsync(TelemetryRecord)`（语料无字面 `TelemetryEvent` 类——那是 WI22 MoonBit 侧统一模型），并记录其到 WI22 TelemetryEvent 的投影关系。已知锚点核实：ROW_NUMBER 在 PgTelemetryStore.java:263、`(ts-start)/intervalMs` 分桶 :38-39/:392、ArrayBlockingQueue(1000)+droppedWrites :47/:55/:96。

## Verification

- pass moon-check 20261223-2240 exit=0 payload=5a12866e459e3d974f39bda0b16b4a049de12998b2a31b6b2f1acbaacf16dbc9
- pass moon-test 20261223-2240 exit=0 payload=5a12866e459e3d974f39bda0b16b4a049de12998b2a31b6b2f1acbaacf16dbc9
- pass age-docs 20261223-2240 exit=0 payload=5a12866e459e3d974f39bda0b16b4a049de12998b2a31b6b2f1acbaacf16dbc9
- payload 5a12866e459e3d974f39bda0b16b4a049de12998b2a31b6b2f1acbaacf16dbc9 base=92fab26ddd272ad9ff4ee51365672e80e8c7b02f paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-app-iot/02-time-series.md","docs/moonbit-guide/07-porting-difficulties/nop-app-iot/README.md","docs/plans/porting-difficulties/2026-12-23-2240-wi23-time-series-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi23-time-series-1-c95d21f7 to wi23-auditor
- accepted #audit-20261223-wi23-time-series-1-c95d21f7 payload=5a12866e459e3d974f39bda0b16b4a049de12998b2a31b6b2f1acbaacf16dbc9 ownership=whole-files
  - 结论：八节结构合规；INV-T1 逐位一致硬不变量 + 双实现对拍向量检验方法定稿；第二后端按盘点锚定（TdengineTelemetryStore 649 行 CREATE STABLE 超表 + 拉回分桶 javadoc，经 TelemetryStoreSelector 路由）；写入入口锚点修正为 ITelemetryIngestor→ITelemetryStore.writeAsync(TelemetryRecord)（语料无字面 TelemetryEvent 已核实）；[V] 独立复跑成立（scratch 四后端通过且与根计数一致——scratch 在根模块扫描内的事实已披露并验证）；证据 9 条路径行级复核（PgTelemetryStore:85-96 丢弃计数/:377/:411 分桶/:391-393、Tdengine:61/:162-166/:550-565、DDL、CepRuleEvaluator:295/:304、MqttTelemetryIngestor:240）；R-3 语料 TDengine SQL 拼接残留（:383/:414）实证登记且 MoonBit 侧按 INV-T5 全参数化不直译；§6 WI32 即原型落点裁定明确；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI23 tick（digest 归一化收敛）；nit ×4（§8 两处邻近行号漂移、TAG 行号差一、§5 措辞与 §99 披露的张力）不处置——锚点语义均真实且邻近。

## Deferred But Adjudicated
