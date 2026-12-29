---
audit-rounds: 0
---

# Nop 参考实现持续验收 Roadmap

> 目标：以声明的宿主矩阵与 J1–J4 参考旅程持续验收产品级 reference usability；让未归属的外部面、宿主/provider 与端到端 gap 有明确 owner/carrier，而不重复既有能力/兼容范围。
> 来源：用户 2026-12-29 指令（roadmap 持续运行，无第一/第二版本切分；既有 roadmap 名称保留）。
> Owner docs：`docs/architecture/nop-reference-acceptance.md`、`docs/architecture/nop-roadmap-topology.md`；兼容边界与排除仍归 `docs/architecture/nop-compatibility-scope.md`。
> 前置：各能力/兼容 roadmap 交付的范围与 `nop-parity-acceptance` 的 suite 验收设施；本 roadmap 是消费方，不成为其他 roadmap 的前置。下列 `deps:` 只写额外能力依赖，跨 roadmap 依赖使用既有的 `<roadmap-slug> WI<n>` 标识。
> 执行：计划隔离于 `docs/plans/nop-reference-acceptance/`。

## Work Item Status

### M1 — 验收面与宿主裁定

- [ ] WI1 关闭外部面归属（`nop-graphql-schema` SDL、六个 AI/工具链 module `nop-ai`/`nop-jq`/`nop-code`/`nop-codec`/`nop-http`/`nop-duckdb`，以及归属待裁决模型族）：逐个记录 owner/carrier 指针或显式排除；mapper/register-model/xdoc/xpt 的已存在 owner 是 `nop-model-compat` WI16，指向该 carrier 而不新建第二 owner；owner/carrier 指针写入 `docs/architecture/nop-reference-acceptance.md`，任何兼容排除写入 `docs/architecture/nop-compatibility-scope.md`；不得留下「待裁决」而作 goal claim (Owner: `docs/architecture/nop-reference-acceptance.md`; Deliverable: 外部面 owner/carrier 指针表 + scope 排除更新（如有）)
- [ ] WI2 编目并指派所需的 HTTP server、database driver、filesystem/clock/process 与 rendering host provider：每项给出精确 provider 与 work item；初始声明宿主矩阵为 MoonBit native server + live PostgreSQL，HTTP 与 PostgreSQL 可采用既有的进程隔离载体（HTTP 进程 + DB 进程经 IPC/HTTP 桥接，`nop-data-service` WI19 已交付原型、`nop-api-compat` WI9 承载宿主验收）；其他后端与数据库方言只在显式列入矩阵并带 provider/carrier 时进入验收 (Owner: `docs/architecture/nop-reference-acceptance.md`; Deliverable: provider 指派清单 + 更新后的声明宿主矩阵)
- [ ] WI3 定义可重复的参考旅程 harness 与 result record：覆盖全部声明 journey、外部入口、可观察结果、逐 step `pass`/`fail`/`not-run`/`error` 与 not-run 的合法 reason/唯一 carrier；缺失或 not-run 的 required step fail-closed，不得算通过 (Owner: `docs/architecture/nop-reference-acceptance.md`; Deliverable: harness 设计/记录格式 + run record schema)

### M2 — 参考旅程

- [ ] WI4 J1 模型到服务 CRUD：Nop 模型 → 生成/发布服务 → 外部调用 CRUD → PostgreSQL 持久化可观察结果；外部入口、返回结果与持久化结果都必须可观察并进入 run record (Owner: `docs/architecture/nop-reference-acceptance.md`; Deliverable: J1 可重复 run record + 证据; deps: WI2, WI3, nop-model-compat WI5, nop-orm-compat WI8, nop-service-runtime-compat WI7, nop-api-compat WI9)
- [ ] WI5 J2 Delta 定制：对既有模型/资源应用 Delta 定制，并从声明外部入口观察生效后的返回结果或持久化状态；外部入口、可观察结果与重复运行记录齐备 (Owner: `docs/architecture/nop-reference-acceptance.md`; Deliverable: J2 可重复 run record + 证据; deps: WI2, WI3, nop-dsl-compat WI4, nop-dsl-compat WI5, nop-model-compat WI7, nop-service-runtime-compat WI7, nop-api-compat WI9)
- [ ] WI6 J3 规则/工作流/任务行为：外部调用触发 rule/workflow/task 流程，观察返回结果与持久化状态/历史；外部入口、可观察结果与重复运行记录齐备 (Owner: `docs/architecture/nop-reference-acceptance.md`; Deliverable: J3 可重复 run record + 证据; deps: WI2, WI3, nop-engine-compat WI1, nop-engine-compat WI2, nop-engine-compat WI3, nop-service-runtime-compat WI7, nop-api-compat WI9)
- [ ] WI7 J4 报告/交换输出：外部调用产出 report/exchange 工件，返回或落盘的字节/内容可观察；外部入口、可观察结果与重复运行记录齐备 (Owner: `docs/architecture/nop-reference-acceptance.md`; Deliverable: J4 可重复 run record + 证据; deps: WI2, WI3, nop-engine-compat WI6, nop-engine-compat WI7, nop-engine-compat WI8, nop-api-compat WI9, nop-engine-compat WI15, nop-engine-compat WI16)

### M3 — 持续循环

- [ ] WI8 将兼容 gap 与失败 journey step 对账回 owning WI：对 M2 运行记录与兼容缺口逐项归类，创建或指向 owning roadmap 的 work item；能力 gap 不得藏进本 roadmap 的泛化 carrier；每个 not-run step 带合法 reason 与唯一 carrier (Owner: `docs/architecture/nop-reference-acceptance.md`; Deliverable: gap-return 清单 + owning work item 指针 + 更新后的 acceptance run record; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7)
- [ ] WI9 独立验收审核：冷启动独立审计者复核 run evidence 的完整性/可重复性、宿主与 provider 真实性、not-run/carrier 口径、四层 claim 纪律与声明边界不冒充；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 独立验收审核报告与 findings 清单; deps: WI8)
- [ ] WI10 修复已接受 findings 并重跑：AI 逐条消费 findings，修复或更新 owning WI，并重跑受影响 journey、更新 run record 与复审回执；需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/architecture/nop-reference-acceptance.md`; Deliverable: 修复 diff / owner WI 更新 + 重跑 run record + 复审回执; deps: WI9)

## Framework / Platform Reuse

- 产品级验收契约：`docs/architecture/nop-reference-acceptance.md`（四层 claim、声明宿主矩阵、J1–J4 与 run record 要求）；roadmap 身份与依赖规则：`docs/architecture/nop-roadmap-topology.md`。
- 边界兼容与套件：`docs/architecture/nop-compatibility-scope.md` §7、`docs/architecture/nop-compat-suite.md`、`docs/architecture/nop-compatibility-and-parity-testing.md` 与固定版本 `nop-compat` suite/runner。
- 能力提供方：R05–R17 已交付或待交付的能力/兼容 work item（本 roadmap 只消费，不重复其范围）。
- 宿主/provider：module map §6.8 宿主绑定面；MoonBit native HTTP server、PostgreSQL 驱动与 `moonback`/`postgres.mbt` 生态；进程隔离载体见 `nop-data-service` WI19 与 `nop-api-compat` WI9。
- 模型族 carrier：mapper/register-model/xdoc/xpt 归 `nop-model-compat` WI16；兼容排除归 `docs/architecture/nop-compatibility-scope.md`。

## Current Baseline

- 产品级验收面此前不存在：既有验收只有兼容套件与 module 测试，没有可执行端到端参考旅程的 owner；宿主绑定面也没有 work item。
- `docs/architecture/nop-reference-acceptance.md` 已声明初始宿主矩阵（MoonBit native server + live PostgreSQL）与 J1–J4，但尚无任何 run record；R19 WI1–WI10 全部未勾。
- `nop-graphql-schema` SDL 与六个 AI/工具链 module 尚无兼容 carrier；待裁决模型族 mapper/register-model/xdoc/xpt 的既有 owner 是 `nop-model-compat` WI16。
- HTTP+PostgreSQL 的进程隔离形态已由 `nop-data-service` WI19 交付原型、由 `nop-api-compat` WI9 承载宿主验收；该形态是运行时约束，不是兼容失败类别。
- R19 不拥有、不重复能力/兼容实现；其 WI 只做外部面归属、宿主 provider 指派、旅程验收、gap 回传与独立审核。其他 roadmap 不依赖 R19。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 验收面与宿主裁定"] --> M2["M2 参考旅程"]
  M2 --> M3["M3 持续循环"]
```

## Cross-Cutting

- **四层 claim 纪律**：capability delivered、boundary compatible、reference usable、goal achieved 不可混同；module 完成与窄兼容子集不证明 reference usability。声明与证据要求见 `docs/architecture/nop-reference-acceptance.md`。
- **持续、无终态闸门**：没有版本号、固定 release train 或全局最终完成闸门；一次通过的 run 是带证据的 current claim，后续 gap 重新打开 owning work item。不设第一/第二版本切分。
- **单向消费与 gap-return**：R19 不成为其他 roadmap 的前置；失败或 not-run journey 创建或指向 owning roadmap 的 work item，能力 gap 不得藏在泛化 carrier 中；not-run 必须带合法 reason 与唯一 carrier。
- **宿主矩阵显式**：provider 由 WI2 指派到精确 provider 与 work item；HTTP 与 PostgreSQL 可使用已接受的进程隔离载体；其他后端与数据库方言只在显式列入并带 provider/carrier 时验收。
- **范围权威**：兼容边界与排除只归 `docs/architecture/nop-compatibility-scope.md`，本 roadmap 不新建第二 scope authority；不重复既有能力/兼容 roadmap 的 work item 范围。
- **审核与修复**：独立验收审核（WI9）→ 修复并重跑（WI10）；findings 单一 carrier，需人类裁决项转 `docs/issues/` 或显式阻塞。

## Deep Audit Record
