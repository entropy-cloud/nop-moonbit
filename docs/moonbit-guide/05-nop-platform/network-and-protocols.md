# 网络与协议（Netty / Vert.x / HTTP / MQTT / RPC / Codec）

> 何时读我：要理解 Nop 的网络层、实现文件上传下载与断点续传、接入 MQTT 设备、或判断哪些协议逻辑能移植到 MoonBit 时。
> 证据：`~/app/nop-entropy/nop-network/` 源码结构、`~/app/nop-entropy/docs-for-ai/03-modules/nop-network.md`。`[S]` 源码/官方文档。
> 已交付实现：本文上游研究面中 HTTP 协议模型/断点续传语义与字节级 codec 已落 `modules/nop-{http,codec}`（状态权威：`docs/architecture/nop-moonbit-module-map.md` §6.7）。

## 1. 模块地图

| 子模块 | 职责 | MoonBit 相关性 |
| --- | --- | --- |
| `nop-http` | HTTP 客户端/服务端抽象、请求响应模型 | 中（协议模型可移植） |
| `nop-vertx` | Vert.x 集成（HTTP、MQTT server 等） | 否（宿主） |
| `nop-netty` | Netty 传输层 | 否（宿主） |
| `nop-socket` | Socket 封装 | 否（宿主） |
| `nop-rpc` / `nop-rpc-api` | RPC 框架与契约 | 中（编解码/协议可移植） |
| `nop-codec` | 编解码工具 | **高**（字节级纯计算） |

Netty/Vert.x 是传输层，MoonBit 不应重写；HTTP 协议语义、编解码、文件传输算法才是可移植部分。

## 2. HTTP 文件传输协议（owner doc 的真实契约）

`nop-network.md` 记录的是**线上协议契约**，这部分与语言无关，完全可以移植 `[S]`。

### 上传（`uploadAsync`）

两种模式：

| 模式 | 线上协议 | 元数据 |
| --- | --- | --- |
| `BINARY`（默认） | `PUT`（可配 POST）+ `application/octet-stream` 原始字节流 | `x-file-name`（URL 编码）、`x-file-length`、`x-file-mode: binary`、`x-file-sha256`（默认本地预计算） |
| `BASE64_FORM` | `multipart/form-data`，文件整体 base64 作为普通文本字段 | 字段名默认 `file`/`filename`，可配置 |

其他要点：

- BINARY 要求 `IHttpInputFile.toFile() != null`（文件背书流式发送）；进度经 listener 回调。
- BASE64_FORM 的内存约为文件的 1.33 倍，只适合中小文件；读文件流必须 try-with-resources（`readBytes` 不关闭输入流）。
- 服务端按 header 还原文件名/长度并校验 sha256。

### 下载（`downloadAsync`）

- **断点续传**（默认开）：写入 `{name}.part`；中断后带 `Range: bytes=N-` 续传（206 追加）；服务端不支持 Range（200）则整体重传；`416` 删除 `.part` 重下。
- **原子 rename 无条件强制**：校验失败才删除 `.part`，否则必须改名到目标文件。
- **future 终结契约**：`onResponse` 回调里的同步异常必须 `completeExceptionally`，不能依赖上层超时。
- **完整性校验优先级**：显式 `expectedSha256` > 响应头 `x-content-sha256`（兼容 `x-amz-checksum-sha256` base64）> sidecar。

这三条（续传、原子落盘、future 终结）是“错误以成功交付族”的典型，移植时必须保留。

## 3. MQTT 与 RPC

- MQTT server：`nop-vertx-mqtt-server`（宿主），IoT 项目直接复用。
- RPC：`nop-rpc`/`nop-rpc-api` 定义契约与编解码，传输靠宿主。

## 4. MoonBit 映射

| Nop/Java | MoonBit |
| --- | --- |
| `IHttpClient`（Apache/JDK/OkHttp 三实现） | 宿主 FFI 的外部类型 + 统一 trait |
| HTTP 请求/响应模型 | `struct HttpRequest { method; url; headers : Map[String,String]; body : Bytes }` |
| 上传 header 生成 | 纯函数 `fn upload_headers(meta : FileMeta) -> Map[String, String]` |
| Range 解析/续传决策 | 纯函数 `fn resume_plan(part_size : Int64, total : Int64?) -> ResumePlan` |
| sha256 校验 | `moonbitlang/core/crypto`（先 `moon ide doc "@crypto"` 确认 API） |
| `.part` 原子改名 | 宿主文件系统 API |
| MQTT 报文编解码 | 纯字节解析（`Bytes`/`FixedArray[Byte]`） |
| Netty/Vert.x/Socket | 不可移植，宿主 |

设计草图：

```moonbit
///|
pub(all) enum ResumePlan {
  Fresh
  Resume(offset~ : Int64)
  Restart
}

///|
pub fn resume_plan(part_size : Int64, total : Int64?) -> ResumePlan {
  match total {
    Some(total) if part_size == total => Fresh
    Some(total) if part_size > total => Restart
    _ if part_size > 0 => Resume(offset=part_size)
    _ => Fresh
  }
}
```

这段逻辑（续传/重传/删除）可以在 MoonBit 里完整单测，不需要真实网络。

## 5. 移植结论

| 部分 | 结论 |
| --- | --- |
| HTTP 文件传输协议（header、Range、校验、原子落盘） | ✅ 移植（纯逻辑） |
| `nop-codec` 编解码 | ✅ 移植 |
| MQTT/RPC 报文编解码 | ✅ 可移植 |
| HTTP/TCP/TLS 栈、Netty、Vert.x、Socket | ❌ 宿主 FFI |
| MQTT Broker、服务发现、集群 RPC | ❌ 宿主 |

## 6. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 在 MoonBit 里实现 TCP/HTTP 栈 | 宿主 FFI |
| 忽略断点续传的 206/416/200 三种响应 | 明确状态机 |
| 校验失败后仍保留 `.part` 以外的半成品 | 原子 rename |
| 用超时兜底 future | 回调内异常必须终结 |
| 用字符串拼 header | 结构化 header 模型 |
| 假设 `readBytes` 会关闭流 | 显式关闭 |

## 7. 证据

- `~/app/nop-entropy/nop-network/`（codec/http/netty/rpc/rpc-api/socket/vertx）
- `~/app/nop-entropy/docs-for-ai/03-modules/nop-network.md`
- 宿主与运行时：`hosts-and-runtime.md`
- FFI 规则：`../03-engineering/ffi-and-backends.md`

## 8. MQTT 协议面四态裁决与兼容通道边界

偏差清单权威源声明：本节偏差清单是 `network-and-protocols.md` 的专属偏差序号空间，自 **D-1** 起号且 **doc-scoped**（序号仅在本 doc 内有意义；与 `data-formats-and-records.md` 的 D-1–D-41 无跨 doc 连续性，两 doc 各自 scoped，任何引用必须带本 doc 限定）。四态裁决的权威源在本节；§3/§5 的既有登记不复述裁决。

### 8.1 探针证据锚

| 锚 | 文件与行 | 冻结口径 |
| --- | --- | --- |
| topic 匹配纯函数 oracle | `~/app/nop-entropy/nop-network/nop-vertx/nop-vertx-mqtt-server/src/main/java/io/nop/vertx/mqtt/server/router/MqttTopicMatcher.java` :15-17（`SEPARATOR='/'`/`SINGLE_WILDCARD='+'`/`MULTI_WILDCARD='#'`）、:23-27（`matches` null→false 后委托 `doMatch`）、:40-43（`#` 非末 token 按"匹配一切"处理且要求末位）、:45-47（`+` 或逐 token 相等）、:52-53（topic 已尽而 filter 余层恰为 `#` 含父层匹配） | 上游 pin `5b0e96ca`（HEAD `c1a06526` 实证该文件与 pin 逐字节一致） |
| ACL 面 oracle | 同模块 `~/app/nop-entropy/nop-network/nop-vertx/nop-vertx-mqtt-server/src/main/java/io/nop/vertx/mqtt/server/auth/IMqttAuthChecker.java` :15（三参 `checkAuthAsync`）、:22-25（clientId 缺省实现委托三参）；`auth/SimpleMqttAuthChecker.java` :30-31（空/匿名用户名拒绝）、:33-34（未知用户拒绝）、:35-36（口令不符拒绝）、:37（匹配放行） | 同 pin，实读一致 |
| 设计契约 | `~/app/nop-entropy/ai-dev/design/nop-network/mqtt-messaging-design.md` :13（topic 匹配 3.1.1 通配 + 无状态纯函数入站/出站共用）、:15（下行默认 QoS1、payload String UTF-8/byte[]/其余 JSON 序列化为文本）、:52（sendAsync 过滤器匹配命中即 publish、空广播非错误）、:66（retained/QoS2 重投/会话持久化 = 完整 broker 能力，模块边界外） | 同 pin |
| 宿主面清单 | `nop-vertx-mqtt-server` main java 共 13 文件：IMqttConnection/IMqttHandler/MqttErrors/auth×2/bus/impl×3/message×3/router（`MqttConnection`/`MqttSessionManager`/`VertxMqttServer` 承载连接/会话/QoS 面） | 帧字节面无纯 Java oracle 文件（分段锚模式） |
| 套件冻结口径 | 本地镜像 `nop-compat/suite/suite.json` v1.1.0 与上游 `cc59fa9a`（`~/app/nop-entropy/nop-compat/nop-compat-suite/src/main/resources/nop/compat/suite/suite.json`）逐面同口径：surfaces 九面含 `protocol`，15 driver 中 protocol=0，232 case 中 protocol=0 | 零 protocol driver、零 protocol case |
| cli 通道缺失 | 上游 pin `nop-kernel/nop-kernel-cli` 子命令族 gen/convert/validate 与 `nop-quarkus` 全树 `git grep -il mqtt` 零命中 | kernel-cli/quarkus 零 MQTT 通道 |
| 语料 INV 锚 | `/Volumes/data2/app/nop-app-iot`（只读语料仓）`module-protocol/iot-proto-service/.../mqtt/IotMqttHandler.java` :356-368（`parseJsonPayload`：空→null、非 Map→null、异常→null 即拒收）、`MqttTelemetryIngestor.java` :46/:186-191（`rejectedPayloads` 计数 + 缺 `metric`/`value` 拒收）、`MqttSubscribeAcl.java` :23-25（通配符 fail-closed 预检）、:31-34（`allows` = 自身设备主题才允许）；INV-1–INV-7 全文见 `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md` §2 | 衍生锚，零拷贝 |

### 8.2 四态裁决表

| 状态 | 面 | 裁决 |
| --- | --- | --- |
| 支持 | 帧编解码（CONNECT/CONNACK/PUBLISH QoS0/QoS1/PUBACK/PINGREQ/PINGRESP/DISCONNECT）、Remaining Length varint（1–4 字节，上限 268435455）、PUBLISH 负载校验（metric/value 必填 + JSON 对象形态）、topic 合法性（订阅通配独占一级/`#` 末位、发布禁通配符）、层级匹配（`+` 单层/`#` 多层尾部含父层）、订阅 ACL 投影（fail-closed） | `modules/nop-mqtt-codec` 纯函数面承载；字节向量钉死在 contract.mbt 与 `mqtt-compat` 夹具组；帧字节锚为分段锚（MqttTopicMatcher 实锚 + MQTT 3.1.1 规范 + INV 契约注释），上游无纯 Java 帧编解码 oracle 文件 |
| 显式拒绝 | 帧截断（`TruncatedFrame`）、varint 越界（`VarintOverflow`，编码/解码双侧）、未知类型码/子集外（SUBSCRIBE·SUBACK、QoS2）`ProtocolViolation`、QoS1 packetId=0 `InvalidPacketId`、非法 topic `InvalidTopic`、负载非 JSON `PayloadNotJson`、缺 metric `MissingMetric`、缺 value `MissingValue` | typed 错误枚举逐码（INV-4 有限枚举，禁字符串分类）；拒绝形逐码钉在 `mqtt-compat` compat-reject 族 |
| channel-gap | MQTT 网络传输、TCP 连接生命周期、broker 会话、QoS 重传/超时、keepalive 调度；Vert.x/netty 宿主栈（上游帧面承载于 `nop-vertx-mqtt-server` 宿主栈，无纯 Java 帧编解码 oracle）；kernel-cli/quarkus 零 MQTT 通道 | 宿主面，ISS-0054 族；唯一 carrier 登记 = 本行 + `support-matrix.json` moonbit surfaces `protocol` 条目（与 `docs/roadmaps/nop-engine-compat-roadmap.md`「协议面缺口已登记」行和 `docs/roadmaps/nop-first-batch-roadmap.md` 兼容验收边界行三点互证；勾选权威只在 roadmap）；重开条件 = ISS-0054 类人类批准或宿主传输能力立项 |
| Deferred | protocol driver 契约消费（suite driver/case 扩容） | 唯一 carrier = `nop-parity-acceptance-roadmap.md` WI6（Nop 侧新建 driver 契约本体）；扩容落地后另立消费计划，`mqtt-compat` 夹具组按名可引用 |

### 8.3 宿主边界声明（fail-loud）

以下面在本通道**不实现、不降级、不冒充兼容**，消费到即 typed fail-loud：网络传输/连接生命周期/QoS 重传/超时/心跳（宿主；ISS-0054 族）；QoS2、TLS、SUBSCRIBE·SUBACK 编解码、下行分块切分（module README 降级表钉定 host，编解码侧 QoS2 与 SUBSCRIBE 类型码显式 `ProtocolViolation`）；kernel-cli/quarkus MQTT 通道不存在（协议面零 case 可跑）。无 case 面不宣称兼容；帧字节锚为分段锚（MqttTopicMatcher 实锚 + 3.1.1 规范/INV 契约），非上游端到端帧 oracle 文件。

### 8.4 偏差清单（doc-scoped，自 D-1 起号）

| 编号 | 偏差 | 对齐锚 |
| --- | --- | --- |
| D-1 | 上游 MQTT 帧编解码承载于 Vert.x/netty 宿主栈，无纯 Java 帧编解码 oracle 文件；MoonBit 侧帧字节面按 MQTT 3.1.1 规范 + `MqttTopicMatcher` 实锚 + INV 契约注释（prototype `examples/prototypes/mqtt_codec` 逐字沿用）做分段锚，非端到端帧 oracle | §8.1 宿主面清单行；§8.2 支持行 |
| D-2 | 负载 `value` 以 `@json.Json` 承载，不做 WI22 `Value` enum 投影（该投影仅存于 WI22 scratch，不可导入） | `payload.mbt` 头注释；porting-difficulties nop-app-iot §3d |
| D-3 | 订阅 ACL 投影为 pattern 列表 + fail-closed 匹配纯函数，不复刻语料 `MqttSubscribeAcl` 的 devices 前缀三段解析（route/act 解析面归 topic 路由载体） | §8.1 语料 INV 锚行；`topic.mbt` `acl_subscribe` |

### 8.5 协议夹具清单

`mqtt-compat` 夹具组（`modules/nop-mqtt-codec/src/mqtt_compat_fixtures_wbtest.mbt`）四族：compat-frame（字节级 record→verify）、compat-reject（帧边界/错误帧逐码拒绝）、compat-topic（`MqttTopicMatcher` 逐向量正反例对照）、compat-acl（ACL 投影正反例）；每向量带上游行锚注释与 `[V]/[S]/[U]` 等级；宿主面显式拒绝声明形随组落位。降级重申（QoS2/TLS/SUBSCRIBE·SUBACK/downlink 分块 = host）与偏差对齐本节 D-1–D-3；夹具清单明细以 module README 夹具节为准。
