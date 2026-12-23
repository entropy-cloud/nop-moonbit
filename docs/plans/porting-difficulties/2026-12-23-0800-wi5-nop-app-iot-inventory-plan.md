---
status: active
mission: porting-difficulties
work-item: M1-WI5
verify: [moon-check, age-docs]
---

# 2026-12-23-0800-wi5-nop-app-iot-inventory-plan nop-app-iot 移植难点盘点（证据 + 严重度）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M1-WI5（用户 2026-12-23 目标）
> Related: `docs/plans/porting-difficulties/2026-12-23-0740-wi4-nop-app-erp-inventory-plan.md`（已交付）、`docs/moonbit-guide/07-porting-difficulties/index.md`

## Current Baseline

- WI1（`cd2c940`）、WI2（`b2525ed`）、WI3（`b8f7095`）、WI4（`0ac6d5e`）已交付：骨架 + platform/flux/ERP 三份盘点。WI5 依赖 WI2，依赖已满足。
- `07-porting-difficulties/nop-app-iot/README.md` 为占位：WI5 行 `00-inventory.md` 标注 ⏳，WI22–WI25 文档名与 roadmap Owner 列对齐。
- WI5 无未满足依赖，完成后 M1 全部收口（WI33 除外，属 M7）。
- 语料结构备注：12 个 `module-*`（alarm/asset/common-service/common-test/dashboard/device/edge/integration/protocol/rule-engine/telemetry/tenant）；语料根 `_vfs/` 为运行期展开副本（无模型 XML），不得取证——模型原件在各 module 的 `src/main/resources/_vfs/`。另有 roadmap 未覆盖 WI 的模块（alarm/asset/dashboard/integration、`sdk/`、`db/`、顶层 `src/`），可作为“待立项”难点的取证来源。
- IoT 源码语料：`/Users/abc/app/nop-app-iot`（设备接入 / 协议解析 / 时序数据 / 规则引擎 / 设备影子等）。若目录结构与预期不符，先 `ls` 勘察再取证；可交叉参考 `/Users/abc/app/nop-entropy` 平台层（如 netty/mqtt codec）但 IoT 证据必须取自 IoT 语料。只读取证，不修改外部仓库。
- 本 worktree 及 git 历史均无 `docs/moonbit-guide/05-nop-platform/`、`06-applications/` 目录——盘点文档不得引用不存在的文件；仅可引用 worktree 内实际存在的 guide 文档与外部源码绝对路径。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md`：IoT 移植难点盘点，每个难点含「难点描述 · 源码证据（绝对路径 + 关键文件/类）· 严重度（高/中/低 + 理由，注明 高≈P0 / 中≈P1 / 低≈P2 映射）· 对应 WI（WI22–WI25 或“待立项”）· 候选方向一句话」。
- 盘点至少覆盖 roadmap 已知的 4 个 IoT 难点（协议解析 MQTT/Modbus/OPC-UA/CoAP / 时序存储与查询下推 / CEP·规则引擎·设备影子 / 多租户·边缘同步·吞吐），并允许补充新难点（标“待立项”，不改 roadmap）。
- 同步更新：`nop-app-iot/README.md`（WI5 行实链 + 🚧「验收中」措辞）、`07-porting-difficulties/index.md`（WI5 状态 🚧 + 实链，不声称 roadmap tick 状态）、`docs/logs/2026/12-23-porting-difficulties.md` 追加一条。

## Non-Goals

- 不撰写 WI22–WI25 的具体难点文档（M5 内容）。
- 不写任何 MoonBit 代码或原型（M6）。
- 不修改 roadmap 的勾选与结构（WI5 勾选由 coordinator 在验收后执行）。

## Task Route

- Type: `verification or audit work`（研究 + 证据盘点）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/README.md`
- Skill Selection Basis: Skill: none（纯调研文档；证据收集直接读源码）。

## Infrastructure And Config Prereqs

- IoT 源码语料在本地 `/Users/abc/app/nop-app-iot`（只读；证据路径不得取自任何 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/`、语料根 `_vfs/`（运行期副本）——各 module `src/main/resources/_vfs/` 内的模型原件除外；若语料内有其他构建/快照目录，一并排除并在盘点中注明）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 源码取证与盘点撰写

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md`
Skill: none

- [x] Add: 对 IoT 语料做证据收集：协议解析（MQTT/Modbus/OPC-UA/CoAP 的 codec、handler、报文模型；语料内另有 SNMP/BACnet/HTTP/PLC 协议实现，盘点时一并归类）、时序存储与查询（时序表模型、降采样、查询下推）、CEP/规则引擎/设备影子（规则定义、影子状态合并）、多租户/边缘同步/吞吐（租户隔离、边缘缓存、批量写入）。每项记录真实文件路径与关键类名，引用前必须 `ls`/`grep` 确认存在；证据路径不得取自副本目录（含语料根 `_vfs/`）。
- [x] Add: 按模板 `../template.md` 的骨架写 `00-inventory.md`（盘点文档允许省略“MoonBit 代码”节并注明理由：盘点非方案）；每个难点给严重度与一行候选方向；可交叉引用 WI2 平台盘点（网络/协议层、事务），但 IoT 证据必须独立取自 IoT 语料。
- [x] Proof: 盘点表中 4 个 roadmap 已知难点全部有非空证据路径；抽查 5 条证据路径真实存在（列出处）。

Exit Criteria:

- [x] `00-inventory.md` 落盘：结构完整、证据路径真实、严重度有理由、WI 映射明确；“待立项”新难点（如有）单独列出。
- [x] No owner-doc update required（README/索引状态同步属于 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2 落日志）。

## Phase 2 — 状态同步与登记

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/README.md`, `docs/moonbit-guide/07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Fix: `nop-app-iot/README.md`：WI5 行改为实链 `00-inventory.md` + 状态 🚧 调研（措辞用「验收中」，与 07 index 行一致）；如盘点产生“待立项”新难点，在 README 表下追加“待立项候选”小节（不改 roadmap）。
- [x] Fix: `07-porting-difficulties/index.md`：WI5 行状态 ⏳→🚧、补实链；状态措辞不声称 roadmap tick 状态，用「验收中」表述。
- [x] Proof: 状态一致且无悬空链接；`check-doc-references` / `check-doc-timeliness` / `check-docs-garbled` exit 0；`moon check --deny-warn` exit 0。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI5 盘点完成记录（难点数量、严重度分布、1–2 个关键发现，不复制盘点内容）。

Exit Criteria:

- [x] 三处文档状态同步且一致；日志落盘。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi5-executor

## Draft Review Record

- dispatch review #review-20261223-wi5-nop-app-iot-inventory-1-d6a91b34 to wi5-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi5-nop-app-iot-inventory-1-d6a91b34
  - 无 blocking。P2 ×3 已采纳：语料根 `_vfs/` 明确为运行期副本禁取证（module 内 `src/main/resources/_vfs/` 原件除外）；协议面宽于 roadmap 四协议，补 SNMP/BACnet/HTTP/PLC 归类要求；基线补无 WI 模块（alarm/asset/dashboard/integration、sdk、db、顶层 src）备注。

## Verification

- pass moon-check 20261223-0803 exit=0 payload=7aeedc2efa872fc377cce9fa23b748aad54ffa2a1995488cc8ded7331133a7b3
- pass age-docs 20261223-0803 exit=0 payload=7aeedc2efa872fc377cce9fa23b748aad54ffa2a1995488cc8ded7331133a7b3
- payload 7aeedc2efa872fc377cce9fa23b748aad54ffa2a1995488cc8ded7331133a7b3 base=0ac6d5e12a45b3fa967be8e14c7513a831a8dfc1 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md","docs/moonbit-guide/07-porting-difficulties/nop-app-iot/README.md","docs/plans/porting-difficulties/2026-12-23-0800-wi5-nop-app-iot-inventory-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi5-nop-app-iot-inventory-1-4e7b20dc to wi5-auditor
- accepted #audit-20261223-wi5-nop-app-iot-inventory-1-4e7b20dc payload=7aeedc2efa872fc377cce9fa23b748aad54ffa2a1995488cc8ded7331133a7b3 ownership=whole-files
  - 结论：9 难点（4 已知 + 5 待立项）20 条证据独立复核（排除副本目录含语料根 `_vfs/`）；关键源码断言逐条 grep 复核（PLC4X schemes、ROW_NUMBER、影子版本冲突、CEP 窗口、fail-open 限流）且行数吻合；WI22–WI25 映射与 roadmap Owner 列一致；状态措辞中性；门禁 exit 0；ownership 全文件。
  - coordinator 侧处置：nit（WI4 文件 Σ 字符为既有内容、非本次范围、非阻塞启发式，不处置）；record-note 评估落 `docs/logs/2026/12-23-porting-difficulties.md` 闭环条目（不立 bugs/lessons，含 reopen trigger）；M1 盘点阶段收口。

## Deferred But Adjudicated
