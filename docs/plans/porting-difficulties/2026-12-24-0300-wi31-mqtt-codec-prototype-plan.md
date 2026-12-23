---
status: active
mission: porting-difficulties
work-item: M6-WI31
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-24-0300-wi31-mqtt-codec-prototype-plan 原型：MQTT 报文编解码（examples/prototypes/mqtt_codec/）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M6-WI31（用户 2026-12-23 目标；deps WI22 已满足）
> Related: 已交付方案 `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md`（§6 A-1…A-10 验收清单；§4 MQTT 切分线：负载校验/topic 路由/ACL 入 kernel）、已交付 WI22 的 TelemetryEvent/FrameError 模型、`value_and_errors/`（Value 复用）

## Current Baseline

- WI30 已交付（HEAD `386dd19`）：五个原型包落盘；WI22 方案 §4 切分线已定——MQTT 负载校验/topic 路由/ACL 判定入 MoonBit kernel 纯函数，连接/QoS 会话归 host；语料锚点 `IotMqttHandler.java:250 parseJsonPayload`、mqtt/ 18 文件（IotMqttTopicRouter/MqttSubscribeAcl 等）。
- `examples/prototypes/mqtt_codec/` 尚不存在。
- MoonBit 基线全绿（根 wasm 96/96、wasm-gc 95+1、js 98/98、native 95+2 = WI30 基线）。
- 语料证据禁取 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/`、语料根 `_vfs/`。

## Goals

- 交付 `examples/prototypes/mqtt_codec/` 原型库包：MQTT v3.1.1 报文编解码纯函数子集——(1) 固定头编解码（packet type/flags 字节）+ Remaining Length 变长编码（varint 1–4 字节）；(2) 帧编解码：CONNECT/CONNACK/PUBLISH（QoS 0/1，含 packetId 非零校验）/PUBACK/PINGREQ/PINGRESP/DISCONNECT（SUBSCRIBE/SUBACK 编解码超出子集登记）；(3) PUBLISH 负载校验（JSON 合法性 + INV-5 必填 metric/value 拒收；解码产物经 Value 出口投影到 WI22 TelemetryEvent 形态）；(4) topic 校验与路由/ACL（通配符规则：订阅端 `+`/`#` 合法性、发布端禁通配符；topic 层级匹配）；(5) 错误分类枚举（**本包内新定义——WI22 的 FrameError/TelemetryEvent 仅存在于其 _tmp scratch 不可导入**；变体：长度错/协议违规/负载校验失败（含缺 metric·value））。包不 import @vae（无跨包 Value 依赖需求，负载校验用本地 JSON 检查）。
- 包内测试满足 WI22 §6 中标注 protocol_codec/WI31 落地的可执行子集（Phase 2 逐条列出，以 owner 方案 §6 实际清单为准）。
- 四后端全通过，新包零 unsupported（纯同步逻辑；根级 unsupported 与既有基线一致）。
- 同步更新：`07-porting-difficulties/index.md`（原型索引节登记 + WI31 行「验收中」措辞）、`docs/logs/2026/12-23-porting-difficulties.md` 追加一条。

## Non-Goals

- 不实现 QoS 2 精确一次会话状态机（exactly-once 归 host 会话层，登记差异）。
- 不实现 TLS/网络层（host I/O，WI22 切分线）。
- 不处理 WI32+ 难点。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `implementation-only change`（原型代码）
- Owner Docs: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md`（§6）、`docs/roadmaps/porting-difficulties-roadmap.md`
- Skill Selection Basis: Skill: none（原型实现）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`。
- 包布局随 `examples/prototypes/` 先例；字节处理注意语料工具链事实（整数缺省 Double、b'\xNN' 字节字面量）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 原型包实现（固定头/varint/帧编解码/topic-ACL）

Targets: `examples/prototypes/mqtt_codec/`
Skill: none

- [x] Add: 创建包 `examples/prototypes/mqtt_codec/`（moon.pkg + 固定头/varint + 帧编解码 + PUBLISH 负载校验 + topic 校验/路由/ACL + 错误分类 + 内联测试）：固定头 type/flags 编解码；Remaining Length varint 编解码（1–4 字节、边界 127/16383/2097151/超界拒绝）；PUBLISH（topic 名 + packetId（QoS1）+ payload 字节）与 PUBACK/PINGREQ/PINGRESP/DISCONNECT/CONNECT/CONNACK 编解码；PUBLISH 负载 JSON 校验（经 Value）；topic 校验（订阅通配符 +/# 规则、发布禁通配符、层级匹配 `sport/+/score1` 类语义）。
- [x] Proof: 根 `moon check --deny-warn` exit 0；包编译通过。

Exit Criteria:

- [x] 原型包落盘且通过根级 moon check。
- [x] No owner-doc update required（索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 契约验收测试与状态同步

Targets: `examples/prototypes/mqtt_codec/`（测试补全）, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: 补全契约验收测试（WI22 §6 中 protocol_codec/WI31 落地子集，逐条对应；以 owner 方案 §6 实际清单为准）：① 帧往返恒等——PUBLISH（QoS0/QoS1，packetId 非零）/CONNECT/PINGREQ/DISCONNECT 编码→解码恒等；② varint 边界——1/2/3/4 字节边界值（127/16383/2097151）与超 4 字节拒绝；③ 负载校验——合法 JSON 经 Value 出口、非法 JSON 报负载校验失败（对齐 `IotMqttHandler` parseJsonPayload 语义取证）+ **INV-5 必填拒收**（缺 metric / 缺 value 各有拒收测试）；④ topic 校验——订阅通配合法/非法（`#` 非末位拒绝）、发布含通配符拒绝、层级匹配正反例（`sport/+/score1` 匹配 `sport/tennis/score1` 不匹配 `sport/tennis/score2`）；⑤ ACL——订阅 ACL 判定正反例；⑥ 错误分类——截断帧/长度越界/协议违规可区分。内联测试覆盖全部条款。超出子集差异清单：QoS2/TLS/SUBSCRIBE·SUBACK 编解码/downlink 分块切分（归 host）。
- [x] Proof: `moon test --target all` 新包零 unsupported、四后端全通过；根级 unsupported 与既有基线一致；测试计数与清单条目数对照记录。
- [x] Fix: `07-porting-difficulties/index.md`：原型索引节登记 `examples/prototypes/mqtt_codec/`（路径/WI31 映射到 `01-protocol-parsing.md`/「验收中」措辞）；WI31 行状态同步（「验收中」，不声称 roadmap tick）。
- [x] Proof: 全部 verify 命令 exit 0；引用无悬空。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI31 记录（帧类型覆盖、测试数、四后端结果、超出子集差异清单：QoS2/TLS/SUBSCRIBE 编解码登记）。

Exit Criteria:

- [x] 契约验收清单全部条目有对应测试且通过；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi31-executor

## Draft Review Record

- dispatch review #review-20261223-wi31-mqtt-codec-prototype-1-d82f46c9 to wi31-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi31-mqtt-codec-prototype-1-d82f46c9
  - 无 blocking。P2 ×2 已采纳：FrameError/TelemetryEvent 出处明确为本包新定义（WI22 仅有 _tmp scratch 不可导入；变体含 INV-5 缺 metric·value 拒收）；包不 import @vae（无跨包 Value 依赖，本地 JSON 检查）。P2 备案：INV-5 必填拒收补为测试 ③ 显式条款。Nit ×3 已采纳：SUBSCRIBE/SUBACK 超出子集移入差异清单（QoS2/TLS/downlink 分块同列）；QoS1 packetId 非零校验写入。

## Verification

- pass moon-check 20261224-0310 exit=0 payload=54feeb9addb76593e91efd512c54819364ee8f787eec6f01fb40d086d83dee95
- pass moon-test 20261224-0310 exit=0 payload=54feeb9addb76593e91efd512c54819364ee8f787eec6f01fb40d086d83dee95
- pass age-docs 20261224-0310 exit=0 payload=54feeb9addb76593e91efd512c54819364ee8f787eec6f01fb40d086d83dee95
- payload 54feeb9addb76593e91efd512c54819364ee8f787eec6f01fb40d086d83dee95 base=386dd19c676349c26a3cc9c228a61a4908e5cf21 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/plans/porting-difficulties/2026-12-24-0300-wi31-mqtt-codec-prototype-plan.md","docs/roadmaps/porting-difficulties-roadmap.md","examples/prototypes/mqtt_codec/contract.mbt","examples/prototypes/mqtt_codec/errors.mbt","examples/prototypes/mqtt_codec/frame.mbt","examples/prototypes/mqtt_codec/moon.pkg","examples/prototypes/mqtt_codec/payload.mbt","examples/prototypes/mqtt_codec/topic.mbt"]

## Closure

- dispatch audit #audit-20261223-wi31-mqtt-codec-prototype-1-a16b93d4 to wi31-auditor
- accepted #audit-20261223-wi31-mqtt-codec-prototype-1-a16b93d4 payload=54feeb9addb76593e91efd512c54819364ee8f787eec6f01fb40d086d83dee95 ownership=whole-files
  - 结论：八节计划全项落地；原型包 examples/prototypes/mqtt_codec/ 落盘（6 文件：MqttError 9 变体 + varint 1–4 字节边界/溢出双侧拒绝 + 7 帧型编解码（QoS2/3 拒绝、packetId 非零强制、发布通配符禁令）+ INV-5 负载校验（缺 metric/value/非字符串 metric/null value 各拒收）+ topic 通配符校验/层级匹配/fail-closed ACL）；10 测试四后端独立复跑全通过零 unsupported（根计数 106/105+1/108/105+2 = WI30 基线 +10）；清单 ①–⑥ 逐项覆盖（MQTT 规范保真：varint 编码 127/128/16383/16384 逐字节核对）；出处裁定落地（MqttError 本包新定义、零跨包依赖无 @vae）；超出子集差异清单登记（QoS2/TLS/SUBSCRIBE·SUBACK/downlink 分块）；索引原型节登记 + WI31 行「验收中」；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI31 tick（digest 归一化收敛）；nit ×2（UTF-8 解码失败映射 PayloadNotJson 语义欠精确、decode 侧溢出哨兵 -1）不处置；既有 garbled 债务维持登记不动。

## Deferred But Adjudicated
