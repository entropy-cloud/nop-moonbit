---
status: active
mission: porting-difficulties
work-item: M5-WI22
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-2230-wi22-protocol-parsing-plan IoT 协议解析：MQTT/Modbus/OPC-UA/CoAP 移植方案

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M5-WI22（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md`（D1，高severity，已盘点：8 种接入面 + 「codec 核心 / host I/O 适配切分线须最先裁决」关键发现）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/03-value-and-numeric-model.md`（Value 解码统一出口）

## Current Baseline

- M2–M4 已收口（WI6–WI21，HEAD `f66cacd`）：方案文档流水线稳定。
- IoT 盘点 D1「多协议接入面」严重度=高：已知锚点（`/Users/abc/app/nop-app-iot`）：`module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/plc/PlcCollectorService.java`（PLC4X MODBUS/MODBUS_RTU/OPC_UA，第 57–59 行 scheme）、`coap/TestCoapTelemetryResource.java`、`snmp/SnmpPollingCollectorService.java`（858 行）、`bacnet/BacnetCovListenerService.java`（577 行）、`http/TestHttpTelemetryEndpoint.java`；盘点关键发现：WI22 需先定「MoonBit codec 核心 / host I/O 适配」切分线。MQTT 侧接入面（盘点 D1 术语）在语料中是否为独立实现待取证（盘点表列 MQTT 但抽查未见专门实现类）。
- `07-porting-difficulties/nop-app-iot/01-protocol-parsing.md` 尚不存在（README WI22 行占位）。
- MoonBit 基线全绿；FFI/host 参考 worktree 实存 `docs/moonbit-guide/03-engineering/ffi-and-backends.md`。
- IoT 源码语料：`/Users/abc/app/nop-app-iot`（只读；证据禁取 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/`、语料根 `_vfs/`——各 module `src/main/resources/_vfs/` 原件除外）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 切分线裁决（第一决策）：「MoonBit codec 核心（报文编解码纯函数）/ host I/O 适配（连接、字节流、超时）」的边界表——每协议标注 codec 可入 kernel 的部分与必须留 host 的部分；(b) MQTT 面：语料 MQTT 接入实现盘点（接入方式：EMQX/客户端库？）→ codec 映射（报文模型/主题约定/QoS 语义归 host）；(c) 二进制协议 codec：Modbus（帧结构/CRC）、OPC-UA（二进制编码头/节点 ID 的复杂度裁决——全量 vs 子集 vs host 桥接）→ codec 样例映射；(d) 统一遥测出口：各协议解码产物 → 统一遥测事件模型（接平台 WI8 Value 表示）与错误分类（帧错误/超时/协议违规）。
- P0/P1 原型要求衔接：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单无协议解析原型 WI——本 WI 以 §5 scratch 样例（[V]，Modbus RTU 帧编解码纯函数 + CRC 校验端到端最小可运行样例）为最小可运行验证，§6 双分支写死原型归置（建议 roadmap 增补 protocol_codec 原型 WI，或论证推迟理由，双分支写死）。
- 同步更新：`nop-app-iot/README.md`（WI22 行实链 + 状态）、`07-porting-difficulties/index.md`（WI22 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不实现全部 8 种协议的完整 codec（切分线 + Modbus RTU 样例 + 其余协议映射表；OPC-UA 全量编解码显式裁决为 host 桥接或推迟）。
- 不处理 WI23+ 难点。
- 不创建 `examples/prototypes/` 目录。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md`（D1 行）、`docs/moonbit-guide/03-engineering/ffi-and-backends.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/protocol-parsing-scratch/`（gitignore、独立包、不并入根 workspace）。
- IoT 语料只读取证；MoonBit 侧验证不依赖 IoT 仓库构建。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 协议面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的 codec/解析调用点（如 PlcCollectorService 的 scheme 分派行或某帧解析函数）。）

- [x] Add: 取证：8 种接入面逐一归类（MQTT 实现形态核实——是否存在专门实现或经 EMQX/外部 broker 约定；CoAP/HTTP/SNMP/BACnet/PLC4X-Modbus/OPC-UA 的入口类与解码产物）、报文/帧格式证据（Modbus RTU 帧、OPC-UA 消息头）、解码产物到遥测事件的映射点、错误处理形态（帧错误/超时分类是否存在）。引用前 `ls`/`grep`/`wc` 核验；禁取副本目录；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（切分线裁决为第一决策；codec 纯函数无 IO；字节序/CRC 等位级语义精确；解码产物统一 Value 出口；错误分类可判定）、§3 候选方案 ≥3 个含否决理由（按 (a)–(c) 展开：全协议 codec 入 MoonBit（否决：OPC-UA 全量二进制编码复杂度）/ 全 host 桥接（否决：放弃 kernel 纯函数可测性）/ 分层 codec：简单帧协议（Modbus RTU/CoAP 子集）入 MoonBit + 复杂协议（OPC-UA/BACnet）host 桥接；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含 8 协议切分线表：每协议「MoonBit 承载部分 / host 承载部分 / 语义损失」+ 统一遥测事件模型）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的 codec/解析调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D1 一致；候选方案有否决理由；8 协议切分线表完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `01-protocol-parsing.md`（§5、§6）, `_tmp/protocol-parsing-scratch/`, `nop-app-iot/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（Modbus RTU 帧：请求/响应构造与解析纯函数 + CRC16 校验 + 解码产物 → Value 遥测事件 + 错误分类（CRC 错/长度错/功能码错）+ 内联测试：往返恒等、CRC 破坏检出、异常功能码）。在 `_tmp/protocol-parsing-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「Modbus RTU 帧往返恒等有测试」「CRC 破坏被检出并有测试」「8 协议切分线表逐行有证据锚点」），并显式处理原型归置（双分支写死：建议 roadmap 增补 protocol_codec 原型 WI 或论证推迟理由；无 as-needed 残留）。
- [x] Fix: `nop-app-iot/README.md` WI22 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI22 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI22 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi22-executor

## Draft Review Record

- dispatch review #review-20261223-wi22-protocol-parsing-1-e8a15b60 to wi22-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi22-protocol-parsing-1-e8a15b60
  - 无 blocking。P2 ×2 已采纳：MQTT 形态按盘点 D1 已有证据锚定（自建 Vert.x MQTT 服务器：IotMqttServerManager/IotMqttHandler 372 行/IotMqttTopicRouter/MqttTelemetryIngestor 等，service/mqtt/ 18 文件，无外部 broker 依赖）——Goals (b) 不再以「待取证」提问已settled事实，Phase 1 转为核对盘点证据；CoAP/HTTP 锚点改为主树生产类（`coap/CoapTelemetryResource.java` + `IotCoapServerManager.java`、`http/HttpTelemetryEndpoint.java`），`Test*` 类仅是测试树脚手架。Nit ×1 已采纳：PlcCollectorService SCHEMES 实际跨第 55–59 行（MODBUS tcp 56/MODBUS_RTU 57/OPC_UA 58/SIMULATED 59）。

## Verification

- pass moon-check 20261223-2226 exit=0 payload=55f2a2dd0bf3aa0bd61de5fa528e159f3ba083b12e157bd2f7b9efbbca759227
- pass moon-test 20261223-2226 exit=0 payload=55f2a2dd0bf3aa0bd61de5fa528e159f3ba083b12e157bd2f7b9efbbca759227
- pass age-docs 20261223-2226 exit=0 payload=55f2a2dd0bf3aa0bd61de5fa528e159f3ba083b12e157bd2f7b9efbbca759227
- payload 55f2a2dd0bf3aa0bd61de5fa528e159f3ba083b12e157bd2f7b9efbbca759227 base=f66cacdf7632e008da2a44df7775a75b239deb0b paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md","docs/moonbit-guide/07-porting-difficulties/nop-app-iot/README.md","docs/plans/porting-difficulties/2026-12-23-2230-wi22-protocol-parsing-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi22-protocol-parsing-1-71ce60b8 to wi22-auditor
- accepted #audit-20261223-wi22-protocol-parsing-1-71ce60b8 payload=55f2a2dd0bf3aa0bd61de5fa528e159f3ba083b12e157bd2f7b9efbbca759227 ownership=whole-files
  - 结论：八节结构合规；分层 codec 切分线第一裁决落位（帧自包含无时钟依赖协议入 kernel：Modbus RTU 全量/CoAP 子集/MQTT 负载校验与 topic 路由/SIP 子集；复杂协议 host 桥接：OPC-UA/SNMP/BACnet 归 PLC4X/SNMP4J/BACnet4j；全入 kernel 与全桥接双否决）；统一 TelemetryEvent（WI8 Value 投影）+ FrameError 枚举单一出口；[V] 独立复跑成立（scratch 四后端 4/4：CRC16 0xA001/0xFFFF、帧往返、CRC 破坏检出、异常功能码）；证据行级复核（mqtt/ 18 文件、IotMqttHandler:250/:357、PlcCollectorService:56-60、CoapTelemetryResource/IotCoapServerManager 主树类、HttpTelemetryEndpoint:93-95、Snmp:436、Bacnet:325、SipMessageParser）；§6 双分支写死（推荐 protocol_codec 原型 WI，as-needed 分支显式拒绝）；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI22 tick（digest 归一化收敛）；nit（plan 评审记录中 SCHEMES 行号历史措辞差一行，交付文档已按实测正确）不处置。

## Deferred But Adjudicated
