# nop-mqtt-codec

`entropy-cloud/nop-mqtt-codec` 是 nop 平台 MoonBit 移植的 MQTT v3.1.1 帧编解码 module：varint/fixed header 与帧编解码、PUBLISH 负载校验、topic 合法性/匹配/订阅 ACL 检查。

## 包布局（`source = "src"`）

根包即 `src/`（包 id `entropy-cloud/nop-mqtt-codec`），单包 5 文件：

- `contract.mbt`：帧编解码契约面与测试。
- `errors.mbt`：codec 错误模型。
- `frame.mbt`：varint/fixed header 解析与帧编码。
- `payload.mbt`：PUBLISH 负载校验。
- `topic.mbt`：topic 合法性/匹配与订阅 ACL。

依赖：零 nop 依赖；仅 MoonBit 标准库 `moonbitlang/core/json` 与 `moonbitlang/core/encoding/utf8`（写在 `src/moon.pkg` import 块，`moon.mod` 无 `import` 块），四后端可用。

## Contract fixture roster（WI9 `mqtt-compat` 命名组）

夹具落位 `src/mqtt_compat_fixtures_wbtest.mbt`（additive 新文件；contract.mbt 10 测试零触碰），19 向量（compat-frame 6/compat-reject 6/compat-topic 6/compat-acl 1；17 [V] + t4 [S] + r6 [U]）带上游行锚注释与 `[V]/[S]/[U]` 等级（[V]=上游源码行锚直证，[S]=分段锚 3.1.1 规范/INV 契约，[U]=未确证显式声明），供外部 WI 按名引用：

| 族 | 向量 | 等级 | 锚 |
| --- | --- | --- | --- |
| compat-frame | f1 PUBLISH QoS0 字节级钉死（`30 07 00 03 61 2F 62 68 69`） | [V] | 3.1.1 §2.2.1/§2.2.3 + frame.mbt 固定头 |
| compat-frame | f2 PUBLISH QoS1 packetId 字节级（`32 09 … 00 05 …`） | [V] | 3.1.1 §3.3.2.1 + INV-3 上行 topic 形态 |
| compat-frame | f3 CONNECT 最小形（`10 0E 00 04 "MQTT" 04 02 00 3C 00 02 "d1"`） | [V] | 3.1.1 §3.1 + frame.mbt 常量 |
| compat-frame | f4 PUBACK/PINGREQ/PINGRESP/DISCONNECT 最小形 + 原始字节 verify 方向解码 | [V] | packet_type_code + 3.1.1 §3.4/§3.12–14 |
| compat-frame | f5 varint 四界字节形（127/16383/2097151/268435455）+ 编解码双侧越界拒绝 | [V] | 3.1.1 §2.2.3 + VARINT_MAX |
| compat-frame | f6 帧全集 encode→decode 往返恒等（8 帧型） | [V] | frame.mbt 对称性 |
| compat-reject | r1 帧截断三形（头不足/remaining 超可用/varint 中途截断）逐码 `TruncatedFrame` | [V] | decode_frame/decode_varint |
| compat-reject | r2 帧级 varint 越界 `VarintOverflow`（≠ 截断） | [V] | decode_varint 4 级展开 |
| compat-reject | r3 协议违规逐码（未知类型码/SUBSCRIBE·SUBACK 子集外/QoS2 双侧/QoS3/CONNECT level/packetId=0 双侧） | [V] | frame.mbt 各分支 + 宿主面 fail-loud 声明 |
| compat-reject | r4 解码路径非法 PUBLISH topic `InvalidTopic` | [V] | 3.1.1 §3.3.2.1 + validate_publish_topic |
| compat-reject | r5 INV-5 负载拒收逐码（缺 metric/缺 value/非 JSON/空） | [V] | IotMqttHandler :356-368 + MqttTelemetryIngestor :186-191 |
| compat-reject | r6 错误模型变体收口（公开通道可达八变体互异；LengthError 防御性不可达 [U] 显式声明） | [V]/[U] | errors.mbt MqttError 九变体 INV-4 |
| compat-topic | t1–t3 MqttTopicMatcher 逐向量正反例（'+' 单层/'#' 尾部含父层/'/' 层级数） | [V] | MqttTopicMatcher.java :15-17/:40-55 |
| compat-topic | t4 '$share' 剥离口径（调用方剥离，匹配器 opaque 级） | [S] | MqttTopicMatcher.java :20 javadoc |
| compat-topic | t5/t6 订阅 filter 合法性 + 发布禁通配符 | [V] | topic.mbt + 3.1.1 §4.7.1 |
| compat-acl | a1 订阅 ACL 投影正反例（fail-closed/空白名单全拒/非法 pattern 拒） | [V] | SimpleMqttAuthChecker.java :30-37 + MqttSubscribeAcl.java :23-34 |

## 契约来源

- 原型 `examples/prototypes/mqtt_codec/`（INV/WI31 契约注释随文件逐字沿用）。
- module 定位与依赖边：`docs/architecture/nop-moonbit-module-map.md` §2 行 7；发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                # workspace 全树四后端
cd modules/nop-mqtt-codec && moon test --target all   # 成员级四后端
```

包级 29 个 test 块（contract.mbt 10 + `mqtt_compat_fixtures_wbtest.mbt` 19，四后端绿；复审 P1 勘误口径）。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。

## 闭裁决（WI9）

- 契约层证据模式：字节级 record→verify 对照 + typed 拒绝逐码 + topic/ACL 投影夹具；零 runner adapter、零 caseOverride（frozen suite v1.1.0 零 protocol driver/case，driver 契约消费 = Deferred，唯一 carrier `nop-parity-acceptance` WI6）。
- 帧字节锚为分段锚（MqttTopicMatcher 实锚 + 3.1.1 规范/INV 契约注释），非上游端到端帧 oracle 文件——上游帧面承载于 Vert.x/netty 宿主栈（owner doc `docs/moonbit-guide/05-nop-platform/network-and-protocols.md` §8，偏差 D-1–D-3，doc-scoped）。
- 降级重申（host，零触碰）：QoS2/TLS/SUBSCRIBE·SUBACK 编解码/downlink 分块切分；网络传输/连接生命周期/QoS 重传/超时/keepalive（ISS-0054 族，channel-gap 唯一 carrier 登记 = owner doc §8.2 + `support-matrix.json` moonbit `protocol` 条目）。
