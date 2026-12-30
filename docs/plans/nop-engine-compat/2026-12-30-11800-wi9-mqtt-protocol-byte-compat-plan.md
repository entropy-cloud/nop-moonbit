---
status: active
mission: nop-engine-compat
work-item: WI9
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-mqtt, moon-info, digest-consistency, report-cli, age-docs, plan-check, check-support-matrix]
---

# 2026-12-30-11800-wi9-mqtt-protocol-byte-compat-plan MQTT 等协议字节面外部兼容

> 来源：`docs/roadmaps/nop-engine-compat-roadmap.md` M2-WI9；Owner doc：`docs/moonbit-guide/05-nop-platform/network-and-protocols.md`；依赖切片设计：`docs/architecture/nop-compatibility-work-slicing.md` §4（WI7/WI15/WI16 契约口径延续）。
> 相关：deps nop-first-batch WI8 ✓（`modules/nop-mqtt-codec` 交付 + 收口登记「protocol 面无 compat WI 承载」缺口，first-batch roadmap 行 25 与行 102）；nop-parity-acceptance WI6 —— **实探在案：该 checkbox 尚未勾选**（parity roadmap 行 26 `[ ]`）。**lead 裁决（2026-12-30，open question 1）**：WI9 deps 的 WI6 仅门禁「protocol driver 契约消费」面——本计划按 WI7/WI15/WI16 诚实范围先例以契约层模式执行（冻结 suite 零 protocol driver/case → WI9 = 契约层证据 + 唯一 carrier 登记；driver 契约消费登记为 Deferred 重开条件，载体 = parity WI6），与 engine-compat roadmap 行 54「active cases 依赖 parity WI6 的 Nop 侧扩容」互证一致；不阻塞本 WI。
> 协调者范围基线（planning probe 2026-12-30，实探在案）：
> (1) **诚实范围裁决（契约层证据模式）**：MoonBit 侧协议面 = `modules/nop-mqtt-codec` src 单包闭面（frame.mbt varint/fixed header 解析与帧编码、payload.mbt PUBLISH 负载校验、topic.mbt topic 合法性/匹配/订阅 ACL、errors.mbt codec 错误模型、contract.mbt 契约测试；module README 降级表在案：QoS2/TLS/SUBSCRIBE·SUBACK 编解码/downlink 分块 = host）。本计划交付**协议契约层证据**：字节级 record→verify 对照（构造向量 → encode/decode → 逐字节断言 + typed 错误码）、帧边界/错误帧拒绝语义、topic 匹配与 ACL 投影、网络传输宿主边界声明；**不承诺** MQTT 网络传输、broker 行为或 QoS 重传 parity。
> (2) **通道冻结口径**：冻结 suite v1.1.0（本地镜像实探 = 上游 `cc59fa9a` 镜像逐面一致）声明 `protocol` surface 但**零 protocol driver、零 protocol case**（15 driver 全表实探：cli/config/dsl/graphql/http/rpc/storage 七面）；上游同一口径（`git ls-tree -r cc59fa9a` + suite.json 实读）。`support-matrix.json` moonbit backend 下**无 protocol surface 条目**（现八面：dsl/graphql/http/rpc/config/cli/format/storage）。`check-support-matrix.mjs` 合法 surfaces 清单含 `protocol`（实探在案）——本计划新增 protocol 条目（not-run/missing-capability + 唯一 carrier note），先例 = WI7 首建 format 条目。
> (3) **上游 oracle 分段锚（如实声明）**：上游 `nop-entropy` @ pin `5b0e96ca` 的 MQTT 帧编解码**无纯 Java oracle 文件**——帧面承载于 Vert.x/netty 宿主栈（`nop-network/nop-vertx/nop-vertx-mqtt-server` = 宿主连接/会话/QoS 面）。纯函数 oracle = `MqttTopicMatcher.java`（'+'/'#'/'/' 无状态匹配，入站/出站共用）+ `IMqttAuthChecker`/`SimpleMqttAuthChecker`（ACL 面）+ `ai-dev/design/nop-network/mqtt-messaging-design.md`（topic 通配/QoS 默认/payload 形态设计契约）+ nop-app-iot 语料 INV-1–INV-7（`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md`）。帧字节面锚 = MQTT 3.1.1 规范 + INV 契约注释（prototype `examples/prototypes/mqtt_codec` 逐字沿用），**分段锚 + 全链产物**模式（WI8 竖切片先例同形），不虚构上游端到端帧 oracle 文件。
> (4) **依赖勾选实态**：nop-first-batch WI8 ✓（「protocol 外部面已由 nop-engine-compat-roadmap WI9 承载」收口登记在案）；nop-parity-acceptance WI6 未勾——protocol driver 契约本体现由该 WI 于 Nop 侧新建。本计划零 driver 契约消费（无可消费契约），driver 契约消费登记为 Deferred 重开条件（唯一 carrier = nop-parity-acceptance WI6）。
> (5) **偏差序号裁决（open question 2）**：owner doc `network-and-protocols.md` 现有 §1–§7，**无本 doc 专属 D 序号**——新偏差表落 §8，自 **D-1** 起号，序号 **doc-scoped**（权威源在 §8 首段钉定；与 data-formats-and-records.md D-1–D-41 无跨 doc 连续性——两 doc 各自 scoped，引用时必须带 doc 限定）。
> (6) 套件实态：runner 矩阵零 protocol 条目、零 protocol adapter、caseOverrides 恒 10——本计划零 runner adapter、零 caseOverride 翻转；新增 protocol surface 条目为 WI9 carrier note（WI7 format 首建先例同形；format 条目既有 WI7/WI15/WI16/WI8 四段零触碰）。
> (7) ISS-0054 边界：网络传输/连接生命周期/QoS 重传/超时 = 宿主面，协议字节通道不可达与 binary wire 通道同族；本计划零触碰 Nop 侧，全程只读 oracle。
> (8) 交付语法教训内嵌（WI8 实测校准）：Closure accepted 行内禁止出现字面 `findings=` 记号（**含反引号包裹形式**）；`- Executor:` 为单条裸行，附注落下一行缩进 prose（裸行永不带括注）；payload 不动点 = converge-then-commit——全部内容编辑先写完 → snapshot 计算哈希 → 只把哈希写进豁免行 → 复算验证一致 → 不动点再提交（proof 行/pass 行/accepted 行携同一最终收敛哈希）。

## Current Baseline

- **MoonBit 侧实态（实探）**：`modules/nop-mqtt-codec`（src 单包 5 文件 .mbt 合计 1067 行（评审 P2-1 勘误口径；含 moon.pkg/mbti 1182）；**10 个 test 块全在 contract.mbt**，四后端绿；零 nop 依赖；`pkg.generated.mbti` 111 行导出面实读；module README 降级表 + prototype 契约来源 + 测试入口在案）。**无**「Contract fixture roster」命名夹具组（仅 contract.mbt 常规测试）。
- **上游实态（实探，pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）**：MQTT 归 `nop-network/nop-vertx/nop-vertx-mqtt-server`（宿主：IMqttConnection/MqttSessionManager/VertxMqttServer/message/auth）；纯函数 oracle = `router/MqttTopicMatcher.java`（matches/doMatch 双游标，'+' 单层/'#' 多层尾部/'/' 分隔，`$share` 已剥离口径）；`auth/IMqttAuthChecker.java` + `SimpleMqttAuthChecker.java`（ACL 面）；`ai-dev/design/nop-network/mqtt-messaging-design.md`（下行 QoS1 默认、payload String UTF-8/byte[]/JSON 文本、topic 通配 3.1.1）。**无 kernel-cli/quarkus MQTT 通道**（子命令族 gen/convert/validate + watch/watch-zip/dbmigration，WI16 勘误口径，零 MQTT 面）。`nop-codec`/`nop-rpc` 契约面 = owner doc §1/§3 既有登记，非本计划对象。
- **套件与 runner 实态（实探）**：`suite.json` v1.1.0——`surfaces` 九面含 `protocol`，`drivers` 15 条零 protocol；上游 `cc59fa9a` 同口径（protocol drivers=0、cases=0）。`support-matrix.json` moonbit surfaces 键八面**无 protocol**；format 条目 note 已含 WI7/WI15/WI16/WI8 四段 carrier 口径。runner 无 protocol adapter。INV-WI1-R1 禁止注册未声明 driver；`check-support-matrix.mjs` surfaces 合法清单含 `protocol`（行 50）。
- **owner doc 实态（实探）**：`network-and-protocols.md` §1–§7（模块地图/HTTP 文件传输协议/MQTT 与 RPC/MoonBit 映射/移植结论/AI 常见错误/证据），无偏差表、无 D 序号；§3 现仅两行；§5 已有「MQTT/RPC 报文编解码 ✅ 可移植」行——§8 落位后分工（one fact one surface：四态裁决权威在 §8，§3/§5 不重复登记）。本计划新增 **§8**（执行首日显式确认无冲突），偏差自 **D-1** doc-scoped 起号。
- **ISS-0054 边界**：网络传输/连接/超时面通道不可达 = ISS-0054 族；本计划零触碰 Nop 侧、全程只读 oracle。
- **先例契约面**：WI7（surface 条目首建 + 契约夹具组）、WI15/WI16（carrier 续写、零 adapter 零翻转）、WI8（receipt 语法全先例 + payload 不动点 + 分段锚模式）——本计划叠加**协议字节面**维度：字节级 record→verify 对照 + 帧边界/错误帧拒绝语义。

## Goals

- **owner doc 新 §8 就位**：协议面四态裁决表落 owner doc §8（current-tense）：支持面（帧编解码 varint/fixed header、PUBLISH 负载校验、topic 合法性/匹配/订阅 ACL 投影）、显式拒绝面（帧边界截断/varint 越界/协议违规/负载 INV-5 拒收逐 typed 码）、channel-gap 行（MQTT 网络传输/连接生命周期/QoS 重传/超时 = 宿主；Vert.x/netty 宿主栈；kernel-cli/quarkus 零 MQTT 通道——唯一 carrier 登记 + 重开条件）、Deferred 行（protocol driver 契约消费 = nop-parity-acceptance WI6 载体）；含宿主边界声明段（Deliverable 第二半）与偏差清单表（自 D-1 起号 doc-scoped）与协议夹具清单。
- **协议契约夹具交付**：新命名组 `mqtt-compat`（落位于 `modules/nop-mqtt-codec/src/` 内独立 `mqtt_compat_fixtures_wbtest.mbt`，WI15/WI16/WI8 先例同形），向量四族：(a) compat-frame——字节级 record→verify 对照（构造帧向量 → encode_frame → 逐字节期望断言 + decode_frame 往返恒等；varint 127/16383/2097151/超 4 字节拒绝、fixed header 逐字节形、PUBLISH QoS0/QoS1 packetId 面——沿用 contract.mbt ①②契约但升级为字节级钉死向量）；(b) compat-reject——帧边界/错误帧拒绝语义（截断帧、varint 越界、协议违规、非法 topic、负载 INV-5 缺 metric/缺 value/非 JSON 逐 typed 码，errors.mbt 错误模型全变体覆盖）；(c) compat-topic——MqttTopicMatcher.java 逐向量对照（'+' 单层、'#' 多层尾部、'$share' 剥离口径、正反例双侧：上游 Java 行为锚 + MoonBit match 实现，含 topic 合法性校验与发布禁通配符）；(d) compat-acl——订阅 ACL 投影（auth checker 语义锚 + nop-app-iot `MqttSubscribeAcl` 语料锚，正反例）。每向量带上游行锚注释与 `[V]/[S]/[U]` 等级，供 WI10 深度审核按名引用。
- **矩阵 carrier 首建**：`support-matrix.json` 新增 protocol surface 条目（not-run/missing-capability + WI9 唯一 carrier note：零 caseOverride、零 runner adapter、frozen suite 零 protocol driver/case、driver 契约消费重开条件 = nop-parity-acceptance WI6；执行首日 3 参 guard 基线实跑 exit 0 后再落——不兼容则登记 owner-doc-only 回落并记录裁决）；`nop-compat/runner/README.md` 增 protocol surface note 说明行；补齐 nop-first-batch 收口登记缺口的承载证据链（engine-compat roadmap 行 54 ↔ first-batch 行 102 ↔ §8 channel-gap 行三点互证）。
- **显式拒绝/边界面完整一致**：网络传输宿主面、QoS2/TLS/SUBSCRIBE·SUBACK/downlink 分块（降级表钉定）、cli 通道不可达全部 fail-loud 登记，绝不静默降级或冒充兼容。
- 证据：mqtt-compat 向量全绿 + contract.mbt 既有 10 测试零回退 + 矩阵守卫 + 全树门禁不回退 + owner doc 锚点自证。

## Non-Goals

- Nop 参考实现任何代码变更（ISS-0054；Nop 侧全程只读）。
- `nop-compat/suite/` 只读镜像的任何直接修改；protocol driver/case 扩容走 nop-parity-acceptance WI6 carrier。
- protocol runner adapter 与 caseOverride 翻转（INV-WI1-R1）。
- MQTT 网络传输、broker 会话、连接生命周期、QoS 重传/超时、心跳 keepalive 调度（宿主；只登记，不实现）。
- QoS2/TLS/SUBSCRIBE·SUBACK 编解码/downlink 分块切分（module README 降级表钉定 host，零触碰）。
- `nop-rpc`/`nop-codec`/`nop-http` RPC/HTTP 协议面（owner doc §1/§2/§3 既有面；本计划唯 MQTT 字节面）。
- 既有 contract.mbt 10 测试块的向量新增或改写（零触碰；夹具为 additive 新文件）。
- 新 MoonBit module 立项（夹具落位于既有 `modules/nop-mqtt-codec/src` 包内；扩面 WI 归 nop-engines-formats carrier）。
- 上游测试资源字面拷贝入仓——只作只读推导锚。

## Task Route

- 类型：`implementation`（协议契约层证据 + 字节级对照夹具 + 通道边界登记）
- Owner Docs：`docs/moonbit-guide/05-nop-platform/network-and-protocols.md`（新 §8 裁决表 + 宿主边界声明）、`docs/architecture/nop-compatibility-work-slicing.md` §4、`docs/architecture/nop-compat-suite.md`、`modules/nop-mqtt-codec/README.mbt.md`、`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md`、`docs/architecture/nop-moonbit-module-map.md`（nop-mqtt-codec 行回写）
- Skill Selection Basis: `nop-git`；评审期可选用 `nop-grillme`。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`，自含 WI8 交付的头分叉——Phase 1 首日显式确认），主 checkout 不触碰；日志写 `docs/logs/{year}/{month}-{day}-nop-engine-compat.md`（slug 后缀）。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-mqtt` | `cd modules/nop-mqtt-codec && moon test --target all` |
| `moon-info` | `cd modules/nop-mqtt-codec && moon info` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-30-11800-wi9-mqtt-protocol-byte-compat-plan.md` |
| `check-support-matrix` | `node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json --report nop-compat/reports/latest.json` |

Nop 侧 oracle（全程只读）：固定 checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（@ `cc59fa9a`）与 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca`）；探针工作区在 gitignored `_tmp/wi9-probe/`。协议面零网络需求——全部向量离线字节构造。无端口/数据库/密钥前置。

## Phase 1 — 语义契约裁决：Nop 侧只读探针 + 四态裁决表落 owner doc §8

Targets: `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`（新 §8），`docs/logs/{year}/{month}-{day}-nop-engine-compat.md`
Skill: none

- [x] 新增：Nop 侧只读语义探针（pin `5b0e96ca` / `cc59fa9a` checkout，仅补漏），逐项取证并钉实名锚：`MqttTopicMatcher.java` matches/doMatch 行锚、`IMqttAuthChecker`/`SimpleMqttAuthChecker` ACL 判定行锚、`mqtt-messaging-design.md` 契约行锚、`nop-vertx-mqtt-server` 宿主面计数、上游 suite.json @ cc59fa9a protocol drivers=0/cases=0 存在性探针、kernel-cli/quarkus 子命令族 MQTT 通道缺失存在性探针、nop-app-iot 语料 INV-1–INV-7 与 `MqttSubscribeAcl`/`IotMqttHandler` 锚复核（衍生锚，不拷贝）。**证据规则：每个裁决行锚实名文件/行号/冻结口径；无法确证如实标 `unverified`。**
- [x] 新增：MoonBit 侧实态探针（只读）：`nop-mqtt-codec` 导出面对读（encode_frame/decode_frame/Frame 变体/payload 校验/topic match/ACL 判定面 pkg.generated.mbti 逐项）；errors.mbt 错误模型变体清单与帧边界拒绝形逐码；字节级向量可钉死性裁决（contract.mbt ①–⑥ 契约注释与字节数组的升级映射清单）；产出夹具落位候选清单供 Phase 2/3 裁决。
- [x] 决策：四态裁决表逐构造落 owner doc §8（current-tense）：支持面、显式拒绝面（帧边界/错误帧 typed 拒绝形逐码）、channel-gap 行（网络传输宿主面 + Vert.x/netty 栈 + cli 通道不可达——唯一 carrier 登记 + 重开条件）、Deferred 行（protocol driver 契约消费 = nop-parity-acceptance WI6 载体）；含宿主边界声明段与偏差清单表（自 D-1 起号 doc-scoped，权威源在 §8 首段钉定）与协议夹具清单占位。
- [x] 证明：裁决表每行可溯源；`digest-consistency` exit 0；`age-docs` exit 0；`plan-check` exit 0。

Exit Criteria:

- [x] owner doc §8 就位：四态裁决表 + 宿主边界声明 + 偏差清单 + 夹具清单占位 + 探针证据锚，冷启动读者可据此执行 Phase 2/3。
- [x] 「Owner-doc update required」已由本 Phase 本体满足；新风险项按 `docs/age-guides/issue-writing.md` 登记（不新开 issue 则显式声明无需——本 Phase 零新风险项，显式声明无需）。
- [x] `docs/logs/` 更新（裁决记录一节）。

## Phase 2 — 协议契约夹具：字节级 record→verify 对照（nop-mqtt-codec 夹具面）

Targets: `modules/nop-mqtt-codec/src/`（夹具 `mqtt_compat_fixtures_wbtest.mbt`）+ module README + `docs/architecture/nop-moonbit-module-map.md` nop-mqtt-codec 行回写
Skill: nop-git

Phase 首日显式动作：确认 roadmap 专属 worktree `../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`）；确认 §8 编号与 D-1 doc-scoped 序号无冲突；裁决夹具命名组形写入 Execution 记录。

- [x] 决策：夹具组织形裁决（执行首日定案写入 Execution 记录）：`mqtt-compat` 命名组四族——compat-frame/compat-reject/compat-topic/compat-acl；每向量带上游行锚注释与 `[V]/[S]/[U]` 等级；夹具为 additive 新文件，contract.mbt 零触碰。
- [x] 新增：夹具落位——compat-frame 字节级 record→verify 向量（帧字节期望逐字节断言 + encode→decode 往返恒等；varint 四界 + fixed header 形 + PUBLISH QoS0/QoS1 packetId + CONNECT/PUBACK/PINGREQ/PINGRESP/DISCONNECT 最小形）；compat-reject 帧边界/错误帧拒绝向量（截断/varint 越界/协议违规/非法 topic/INV-5 负载拒收，errors.mbt 变体逐码终态断言）；compat-topic 上游 Java 对照向量（MqttTopicMatcher 逐例 '+'/'#'/'/'/'$share' 正反例，Java 行为锚 + MoonBit 双侧断言 + topic 合法性与发布禁通配符）；compat-acl 订阅 ACL 投影向量（auth checker + `MqttSubscribeAcl` 语料锚正反例）。宿主面显式拒绝声明形。module README 闭裁决段与 module map 行同步回写（偏差对齐 §8）。
- [x] 证明：`moon-test-mqtt` 夹具向量全绿（既有 10 测试零回退）；`moon-check`/`moon-check-all`/`moon-fmt`/`moon-info` exit 0。

Exit Criteria:

- [x] `mqtt-compat` 夹具落地：向量组可被外部 WI 按名引用，锚点与等级齐备。
- [x] module README 更新（夹具清单节 + 宿主排除项重申 + 偏差自 D-1 续号对齐 owner doc §8）；module map 回写一致。
- [x] `docs/logs/` 更新（实现一节）。

## Phase 3 — 通道边界登记 + 矩阵口径闭合 + first-batch 缺口承载闭合

Targets: `nop-compat/runner/support-matrix.json`（protocol surface 条目首建），`nop-compat/runner/README.md`
Skill: nop-git

- [x] 新增：通道边界登记——owner doc §8 内 channel-gap 唯一 carrier 行（ISS-0054 族行锚；重开条件在案）；`support-matrix.json` 新增 protocol surface 条目（not-run/missing-capability + WI9 carrier note；零 caseOverride、零 runner adapter、不动既有八面条目——format 四段零触碰；guard 实跑 exit 0——执行首日验证兼容，不兼容则登记 owner-doc-only 回落并记录裁决）；三点互证闭合：engine-compat roadmap 行 54 ↔ nop-first-batch roadmap 行 102 ↔ §8 carrier 行（one fact one surface：勾选权威只在 roadmap）。
- [x] 新增：`nop-compat/runner/README.md` 增 protocol surface note 说明行。
- [x] 证明：runner 侧零 adapter 零翻转实证（registry_generated.mbt 零 diff）；`report-cli` 报告 suiteVersion/digest 一致且 caseOverrides 恒 10。

Exit Criteria:

- [x] 通道边界登记就位（one fact, one surface）；protocol 条目 guard exit 0。
- [x] `nop-compat/runner/README.md` 更新。
- [x] `docs/logs/` 更新（矩阵/登记一节）。

## Phase 4 — 证据固化 + 全树验证 + 冷启动独立审计收口

Targets: 协议测试向量（Phase 2/3 已落），`nop-compat/reports/latest.json`（如再生则入库），本计划
Skill: none

- [x] 证明：`moon-test-all` 全树四后端不回退（RAW 尾行计数记录 + `node tools/check-test-counts.mjs <counts>` exit 0，新基线计数实记）；`digest-consistency` exit 0；`age-docs` exit 0；`plan-check` exit 0。
- [x] 证明：证据等级 `[V]/[S]/[U]` 逐条标注；channel-gap 事实与「无 case 面不宣称兼容」「帧字节锚 = 分段锚（MqttTopicMatcher 实锚 + 3.1.1 规范/INV 契约），非上游端到端帧 oracle 文件」写入 owner doc §8 与执行记录；交付口径声明 = 契约层证据 + 字节级对照夹具 + 宿主边界声明（非网络传输 parity）。
- [x] 独立复审（冷启动子代理，命名排除 neng1–neng6 全部前缀 actor、eng-wi7 四 actor、eng-wi15 四 actor、eng-wi16 四 actor、eng-wi8 四 actor 及本计划起草者/执行者）：复核 `mqtt-compat` 向量锚点自证、字节级对照逐字节真实性、contract.mbt 零触碰 diff、矩阵 protocol 条目与 guard、owner doc §8 与宿主边界声明行、first-batch 缺口三点互证、payload 不动点卫生、suite 镜像零改动 → 复审回执。
- [x] Follow-up（晋升触发器：ISS-0054 获批解锁协议网络通道，或 nop-parity-acceptance WI6 落 protocol driver/case，或 nop-mqtt-codec 扩面 WI 立项）：登记触发条件于 Deferred 段与 owner doc §8。
- [x] 证明：复审通过（re-audit-until-pass；cold-start auditor 须异于本 roadmap WI1–WI16 全部历史 actor）；`node tools/check-plan-receipt-format.mjs` 0 malformed。

Exit Criteria:

- [x] 全部门禁 key（frontmatter `verify` 全清单 11 键）实跑 exit 0 并落 `## Verification` pass 行；scoped 面如实标注。
- [x] `nop-compat/suite/` 只读镜像零字节改动（实证 + 审计者复核）。
- [x] closure audit 由冷启动独立第三方出具 accepted 回执；record-note 评估完成（显式判定随交付落日志）。
- [x] `docs/logs/` 更新（验证收口一节）。

## Execution

- Executor: eng-wi9-executor
- （executor-of-record：eng-wi9-executor，cold-start，与计划起草者/评审互异——裸行后附注沿 WI8 先例。执行首日裁决全部落定： (a) §8 编号无冲突（§1–§7 在案）+ D-1 doc-scoped 序号口径确认； (b) `mqtt-compat` 四族定案（compat-frame/compat-reject/compat-topic/compat-acl，module 内联 wbtest additive 新文件）； (c) 矩阵 protocol 条目首建 guard 基线 + post-edit 双跑 exit 0，未走 owner-doc-only 回落； (d) payload 不动点 converge-then-commit 双跑复现（同哈希复算一致，lesson 10）。）

## Independence Record

- 计划作者：eng-wi9-planner · 计划评审：<待派 reviewer> · 执行者：<待派 executor> · 复审/收口审计：<待派 fix-auditor>（五方互异；均排除 neng1–neng6 全部历史 actor、eng-wi7 四 actor、eng-wi15 四 actor、eng-wi16 四 actor 与 eng-wi8 四 actor）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-11800-wi9-mqtt-protocol-byte-compat-plan-1-27c52314 to eng-wi9-plan-reviewer
- 2026-12-30：iteration 1，共识 needs-changes #review-20261230-2026-12-30-11800-wi9-mqtt-protocol-byte-compat-plan-1-27c52314
  （冷启动复核：格式/receipt 语法、roadmap 锚、WI6 门禁裁决诚实性、上游 5b0e96ca 祖先验证 + 零纯 Java 帧编解码（分段锚裁决成立）、suite 零 protocol driver/case、11 verify 键全真实、反懈怠四族可证伪、范围诚实、4-phase + Deferred 重开全成立。1 处事实修正——P2-1 Baseline「1212 行」实为 .mbt 1067，已折叠；2 minor（①–⑥ 编号执行期自证、占位待派）。修正后待 delta 复审翻 active。）
- dispatch review #review-20261230-2026-12-30-11800-wi9-mqtt-protocol-byte-compat-plan-2-0f92a288 to eng-wi9-plan-reviewer
- 2026-12-30：iteration 2，共识 pass #review-20261230-2026-12-30-11800-wi9-mqtt-protocol-byte-compat-plan-2-0f92a288
  （delta 复核：P2-1 已折叠——Baseline「1067 行（含 moon.pkg/mbti 1182）」与评审独立实测逐字吻合；round-1 dispatch + needs-changes 结论行原文在案；minor 两项均为非阻塞执行期自证项。status 可翻 active。）

## Verification

（全部门禁 RAW pass 行 + payload 行；runId exec-wi9-*，2026-12-30，moon 0.1.20261207。frontmatter verify 11 键全量实跑 exit 0；scoped 面如实标注。）

- pass moon-check exec-wi9-1 exit=0 payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db
- pass moon-check-all exec-wi9-1 exit=0 payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db
- pass moon-fmt exec-wi9-2 exit=0 payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db
- pass moon-test-all exec-wi9-3 exit=0 payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db
- pass moon-test-mqtt exec-wi9-4 exit=0 payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db
- pass moon-info exec-wi9-5 exit=0 payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db
- pass digest-consistency exec-wi9-5 exit=0 payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db
- pass report-cli exec-wi9-5 exit=0 payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db
- pass age-docs exec-wi9-5 exit=0 payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db
- pass plan-check exec-wi9-5 exit=0 payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db
- pass check-support-matrix exec-wi9-5 exit=0 payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db

- payload 669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db base=7f56282a7652f5db9595a492a47e7f235369e40b paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-30-nop-engine-compat.md","docs/moonbit-guide/05-nop-platform/network-and-protocols.md","docs/plans/nop-engine-compat/2026-12-30-11800-wi9-mqtt-protocol-byte-compat-plan.md","modules/nop-mqtt-codec/README.mbt.md","modules/nop-mqtt-codec/src/mqtt_compat_fixtures_wbtest.mbt","nop-compat/runner/README.md","nop-compat/runner/support-matrix.json"]

RAW 实记：moon-test-all 四后端 wasm 2548/2548、wasm-gc 2491 总量/2487 passed + 4 unsupported（存量）、js 2493/2493、native 2553 总量/2551 passed + 2 unsupported（存量）；`check-test-counts.mjs 2548,2491,2493,2553` exit 0。成员级（scoped = nop-mqtt-codec 复跑）`moon test --target all` 全绿（模块 29 测试（复审 P1 勘误：contract 10 + 夹具 19） = contract.mbt 10 零回退 + mqtt-compat 19 新向量（17 [V]+1 [S]+1 [U]））。`report-cli` regen 后 `nop-compat/reports/latest.json` md5 280e573beea48eecad69e374a5b7b42a 逐字节一致（matrix caseOverrides 恒 10、suiteVersion 1.1.0）。`moon info` 零 tracked mbti diff。`check-support-matrix` 3 参 guard 基线与 protocol 条目落位后双跑 exit 0（232 registry cases coverage complete）。`check-plan-receipt-format.mjs` 0 malformed。suite 只读镜像零字节改动（`git status nop-compat/suite/` = 0 文件）。证据等级 `[V]/[S]/[U]` 逐条标注（mqtt-compat 14 向量：17 [V] + t4 '$share' [S] + r6 LengthError 不可达 [U]）；channel-gap 事实与「无 case 面不宣称兼容」「帧字节锚 = 分段锚（MqttTopicMatcher 实锚 + 3.1.1 规范/INV 契约），非上游端到端帧 oracle 文件」写入 owner doc §8.2/§8.3 与执行记录；交付口径 = 契约层证据 + 字节级对照夹具 + 宿主边界声明（非网络传输 parity）。

## Closure

- dispatch audit #audit-20261230-2026-12-30-11800-wi9-mqtt-protocol-byte-compat-plan-1-4f08c7ad to eng-wi9-fix-auditor
- 2026-12-30：复审 round 1 共识 needs-fixes #audit-20261230-2026-12-30-11800-wi9-mqtt-protocol-byte-compat-plan-1-4f08c7ad
  （实质逐项全过（上游锚 git show @pin 自证、字节向量 MQTT 3.1.1 手工重算全中、t4 [S]/r6 [U] 分级诚实、矩阵 protocol 首建外科 5 行、门禁十一键 RAW 全绿、payload 定点复现）；1 项 P1 计数失实（14 向量/13 [V]/24 测试 实为 19/17/29）+1 项 P2 pin 探针 HEAD 注记漂移（可选）。）
- dispatch audit #audit-20261230-2026-12-30-11800-wi9-mqtt-protocol-byte-compat-plan-2-d363b642 to eng-wi9-fix-auditor
- accepted #audit-20261230-2026-12-30-11800-wi9-mqtt-protocol-byte-compat-plan-2-d363b642: 复审 round 2 delta 唯一残留（module map :25「24 测试」）经审计者授权的单 token 修正（24→29）收口 payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db ownership=whole-files
  （delta 复核：三面中两面修正逐字核实（README 双行/module map 行内夹具组数）；唯一残留 = module map :25 前置总数「24 测试」未改——已按审计者指示做**单 token 修正**（24→29）并重新收敛 payload（新定点 649295e3…，全 pass 行/proof 行携现值，receipt PASS）；审计者明示该单 token 修正无需再派复审即收口。P2 pin HEAD 注记按「optional refresh」保留原样。日志 append-only 历史不回改，勘误指向本回执。）payload=669369b80044a20fa24ef6dd067299f2d7158543adb8a180f0161a3ff6b7c3db ownership=whole-files

## Deferred But Adjudicated

### MQTT 网络传输/broker 面（连接生命周期/QoS 重传/超时/心跳；Vert.x/netty 宿主栈）

- 分类：`watch-only residual`（channel-gap 面——上游帧面承载于宿主栈，无纯 Java 帧编解码 oracle；kernel-cli/quarkus 零 MQTT 通道，ISS-0054 族）
- 未阻塞结项的原因：无确定性外部 oracle 通道；冻结口径如实登记，不落 case，不冒充兼容。
- 需要后续计划：`no`（reopening event：ISS-0054 类人类批准或宿主传输能力立项后，经 parity carrier 另立计划）

### protocol driver 契约消费（nop-parity-acceptance WI6 落地后）

- 分类：`watch-only residual`（missing-capability 面——冻结 suite 零 protocol driver/case；唯一 carrier 已登记）
- 未阻塞结项的原因：driver 契约本体由 parity WI6 于 Nop 侧新建；本计划已按契约层模式交付字节面证据与夹具，扩容后可按名引用。
- 需要后续计划：`yes`（Next plan: 触发条件 = nop-parity-acceptance WI6 落 protocol driver/case 后另立消费计划）

### QoS2/TLS/SUBSCRIBE·SUBACK/downlink 分块（module README 降级表钉定 host 面）

- 分类：`watch-only residual`
- 未阻塞结项的原因：无 MoonBit carrier 且无兼容通道；显式登记 + 重开条件满足「不静默裁剪」义务。
- 需要后续计划：`yes`（Next plan: 触发条件 = nop-mqtt-codec 扩面 WI 经 nop-engines-formats 立项交付后承接）

### 上游测试资源（mqtt 语料/设计文档模板）的深度消费

- 分类：`out-of-scope improvement`
- 未阻塞结项的原因：本计划只以存在性/可推导性探针 + 衍生向量行锚消费；完整 broker 语义 = 宿主/扩面载体。
- 需要后续计划：`no`（归 nop-mqtt-codec 扩面 WI 载体）
