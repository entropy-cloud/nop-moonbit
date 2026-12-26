# 协议解析切分线：MQTT/Modbus/OPC-UA/CoAP 等八面「MoonBit codec 核心 / host I/O 适配」裁决

> 源项目：nop-app-iot · 影响面：module-protocol 全部八种接入面（MQTT/CoAP/HTTP/PLC4X-Modbus/OPC-UA/SNMP/BACnet/SIP） · 证据：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M5-WI22 · 对应盘点：[00-inventory.md](00-inventory.md) D1（严重度=高） · Value 出口衔接：[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8 `Value` enum） · 错误分类衔接：[../nop-platform/01-error-model.md](../nop-platform/01-error-model.md)（WI6 checked errors） · host 边界依据：[../../03-engineering/ffi-and-backends.md](../../03-engineering/ffi-and-backends.md)

## 1. 问题

语料在同一 `module-protocol/iot-proto-service` 内并存**八种**接入面（盘点 D1）：自建 Vert.x MQTT 服务器（编程式装配）、Californium CoAP 服务器、JAX-RS HTTP 端点、PLC4X 驱动的 Modbus TCP/RTU 与 OPC-UA 采集、SNMP4J 轮询（858 行语料最大单类）、BACnet4j COV 监听（577 行）、SIP 报文解析。这些面的共同结构是「字节/报文 → 解码产物 → 遥测事件 → 规则评估」，但底层依赖全部是 Java 生态：Vert.x 事件循环、PLC4X/SNMP4J/BACnet4j 三个外部协议栈在 MoonBit 侧均无对应物，照搬不可能。

移植的第一决策（盘点 D1 关键发现）是**切分线**：MoonBit codec 核心（报文编解码纯函数）与 host I/O 适配（连接、字节流、超时）的边界划在哪。这条线决定后续所有接入类 WI 的 API 形状：切得太宽（OPC-UA 全量二进制编解码入 kernel）会拖入不可验证的复杂度；切得太窄（全部 host 桥接）会放弃 kernel 纯函数的可测性与四后端可移植性。本篇逐协议裁决这条线，并回答三个子问题：(a) 每协议哪些部分入 kernel、哪些留 host；(b) MQTT 面的 codec 映射（自建 Vert.x 服务器形态已由盘点 D1 settled：`service/mqtt/` 18 文件，无外部 broker 依赖，本篇只核对并承接）；(c) 二进制协议 codec（Modbus RTU 帧结构/CRC、OPC-UA 二进制编码头/节点 ID 的全量 vs 子集 vs host 桥接裁决）；(d) 统一遥测出口（各协议解码产物 → 统一遥测事件模型，接 WI8 `Value`）与错误分类（帧错误/超时/协议违规）。

## 2. 约束与不变量

移植后必须保持（编号供 §6 验收引用）：

1. **INV-1 切分线为第一决策**：任何协议接入实现先写「MoonBit 部分 / host 部分」边界表再写代码；codec 纯函数**无 IO**（不建连接、不读时钟、不做超时等待），输入 `Bytes`/`FixedArray[Byte]`，输出解码产物或错误。
2. **INV-2 位级语义精确**：帧内字段字节序、CRC 初值/多项式/反射位序必须与 Java 侧逐位一致（Modbus RTU：地址/寄存器字段大端、CRC16 小端、多项式 0xA001、初值 0xFFFF；对应 Java/PLC4X 侧同样的 wire format）。
3. **INV-3 统一遥测出口**：全部八面的解码产物收敛到同一遥测事件模型（deviceKey + metric + value + ts + quality），value 用 WI8 `Value` enum 表示；语料负载契约 `{"metric","value","ts"(可选),"quality"(可选),"tags"(可选)}`（topic `devices/{deviceKey}/telemetry`，MQTT/CoAP/HTTP 三面一致，`CoapTelemetryResource`/`HttpTelemetryEndpoint` javadoc 明载）不得改变。
4. **INV-4 错误分类可判定**：解码失败分类为有限枚举——帧错误（CRC/长度）、协议违规（异常功能码/未知选项）、超时（host 上报）——每类可被一个测试钉住，禁止字符串错误消息分类。
5. **INV-5 拒收面语义保留**：非 JSON 负载或缺 `metric`/`value` 拒收并计数（`MqttTelemetryIngestor` 的 `rejectedPayloads`，HTTP 侧 400 Bad Request，CoAP 侧 4.00 Bad Request），解析失败不进重试。
6. **INV-6 I/O 线程非阻塞**：host 侧事件循环（Vert.x/Californium 回调）内不得阻塞；codec 为同步纯函数，重活（评估/存储）交专用线程 + 有界队列（语料 `MqttTelemetryIngestor` evalExecutor 模式）。
7. **INV-7 四后端语义一致**：kernel codec 在 wasm/wasm-gc/js/native 上对同一字节向量输出逐位一致（`moon test --target all` 验证）。

MoonBit 侧硬约束：无 IO 标准库语义下的连接/超时设施（IO 全留 host，见 [../../03-engineering/ffi-and-backends.md](../../03-engineering/ffi-and-backends.md)）；字节容器为 `Bytes`（不可变，`b"..."` 字面量）与 `FixedArray[Byte]`（可变定长，strings-bytes-json-xml §2 记载）；数值字面量缺省 Double，Byte 需 `b'\xNN'` 字面量或显式 `to_byte`（scratch 实测确认）。

## 3. 候选方案（含否决理由）

### 3a 切分线（子问题 a，第一决策）

**候选 A：全协议 codec 入 MoonBit。** 思路：八面全部报文编解码（含 OPC-UA 二进制全量编解码、SNMP BER、BACnet COV 报文）移植为 kernel 纯函数。优点：可测性最大化。缺点（否决理由）：**OPC-UA 全量二进制编码复杂度不可承受**——MessageHeader/SequenceHeader/SymmetricSecurityHeader 三层头 + 算法套件协商 + 加密 + 上千个节点 ID 编码规则，且语料侧这些工作本来就委托给 PLC4X `PlcConnection`，移植等于重写一个 OPC-UA 栈（盘点 D1 明记「三个外部协议栈在 MoonBit 侧均无对应物」）；SNMP BER 编解码与 BACnet 对象模型同理。**否决：复杂度/收益比不成立，超出本移植目标。** [S]

**候选 B：全 host 桥接。** 思路：全部八面留 host（继续跑 Java 协议栈），MoonBit 只做事件消费。优点：零移植成本。缺点（否决理由）：**放弃 kernel 纯函数可测性**——Modbus RTU 帧/CRC、遥测负载校验、SIP 报文解析这类字节级逻辑全部落在 host 后，`moon test --target all` 四后端验证面消失，差分测试无从挂起，且 MoonBit 侧只剩无逻辑的胶水层，违背移植目标（盘点 D1 候选方向已预判「MoonBit 做字节级 codec」）。**否决：放弃 kernel 可测性不可接受。** [S]

**候选 C：分层 codec——简单帧协议入 MoonBit + 复杂协议 host 桥接（推荐，见 §4）。** 思路：按「帧结构是否自包含、是否有外部协议栈承载」分两层：简单帧协议（Modbus RTU 帧、CoAP 报文子集、MQTT 负载/主题、SIP 文本报文、遥测 JSON 校验）入 kernel 纯函数；复杂协议（OPC-UA/SNMP/BACnet/Modbus TCP 连接面）留 host 桥接，host 只把已解码的字段交给 kernel。优点：kernel 面最小且全部可四后端测试；host 桥接点清晰（PLC4X/SNMP4J/BACnet4j 依赖不进 kernel）。缺点：两层的差分测试向量需分别维护。**结论：推荐。** [V]（§5 样例）

### 3b MQTT 面（子问题 b，形态已 settled）

**候选 A：自建服务器形态（settled，承接盘点 D1）。** 语料证据：`service/mqtt/` 共 **18 文件**（本次已逐一 `ls` 核验）：`IotMqttServerManager`（编程式装配 `VertxMqttServer`，`nop.iot.mqtt.enabled` 缺省关闭 + `nop.iot.mqtt.port` 缺省 1883 开关）、`IotMqttHandler`（372 行，onPublish/onSubscribe/onPing 事件处理）、`IotMqttTopicRouter`/`MqttTopicRoute`、`MqttSubscribeAcl`/`IotMqttAuthChecker`、`IotMqttConnectionRegistry`、`MqttTelemetryIngestor`、`CommandDownlinkSender`/`ShadowDownlinkSender`/`OtaChunkSender` 下行三通道、`IotVertxLifecycle`/`MqttWorkerContext`/`TelemetryIngestMessage`/`ITelemetryIngestor`/`IDeviceStatusReporter`/`DeviceConnectionCloser`。**无 EMQX/外部 broker 依赖**（盘点 D1 settled，复核通过）。移植映射：报文模型与主题约定（`devices/{deviceKey}/telemetry` 上行 + 命令/影子/OTA 下行主题）与负载校验、topic 路由键匹配、订阅 ACL 判定（字符串/结构匹配纯函数）入 kernel；连接生命周期、事件循环、QoS 重传与超时语义归 host。**结论：采纳（settled 承接）。** [V]

**候选 B：换外部 broker（EMQX/Mosquitto）+ 客户端库。** 优点：MoonBit 侧只剩客户端逻辑。缺点（否决理由）：**改变接入形态**——语料是自建服务器（设备直连，ACL/租户隔离在服务器进程内做，`MqttSubscribeAcl` fail-closed 判负=断连），引入 broker 把 ACL/鉴权外移到 broker 插件体系，语义不等价且新增部署依赖。**否决：破坏语义等价。** [S]

**候选 C：QoS/会话状态机入 kernel。** 思路：MQTT QoS 1/2 重传、会话保持也做成纯状态机。优点：可测。缺点（否决理由）：重传与超时依赖时钟与定时器（IO 语义），kernel 纯函数无时钟；语料侧这些能力由 Vert.x MQTT 服务器实现承载。**否决：归 host（时钟依赖不满足 INV-1 无 IO 约束）。** [S]

### 3c 二进制协议 codec（子问题 c）

**候选 A：全量实现。** OPC-UA 全量二进制编码 + SNMP BER 全量 + BACnet 全量对象模型均入 kernel。**否决：同 3a-A（OPC-UA 三层头/加密/节点 ID 复杂度），不重复。** [S]

**候选 B：全 host 桥接。** Modbus RTU 帧与 CRC 也留 host。**否决：同 3a-B（放弃可测性）——Modbus RTU 帧格式自包含（8 字节请求 / byte_count 前缀响应 + CRC16），是 kernel codec 的最佳样本，没有理由推给 host。** [V]（§5）

**候选 C：分级实现（推荐）：Modbus RTU 帧编解码 + CRC16 入 kernel（全量样例）；OPC-UA host 桥接（PLC4X 承载，kernel 只收 PlcValue 对应的字段级解码产物）；CoAP 做 RFC 7252 报文头子集映射（固定 header 4 字节 + Uri-Path 选项 + payload，加密/块传输/block-wise 留 host）；SNMP/BACnet host 桥接（SNMP4J/BACnet4j），kernel 只承载 OID→metric 映射与 COV 值归一化。** 优点：kernel 样例覆盖字节序/CRC/长度域三类位级语义点，host 桥接点与语料外部协议栈一一对应。缺点：CoAP 是子集（不支持块传输），子集外场景退 host。**结论：推荐。** [V]（Modbus RTU 部分，§5 实测）

### 3d 统一遥测出口（子问题 d）

**候选 A：各协议各自定义事件类型。** **否决：下游（规则评估/存储/影子）要为每个协议写适配分支，N×M 复杂度；语料已经收敛（CoAP/HTTP 复用 `ITelemetryIngestor` + `TelemetryIngestMessage`，三面同一负载契约），逆收敛无据。** [S]

**候选 B：文本 JSON 直传（跳过 codec 产物类型）。** **否决：丢类型面——质量位/错误分类无法表达，且 JSON 解析在热路径重复发生。** [S]

**候选 C：统一 `TelemetryEvent`（deviceKey + metric + value: WI8 `Value` + ts + quality）+ 有限错误枚举（§2 INV-4）作为唯一出口（推荐）。** 每协议 codec 解码产物经一个 `to_telemetry` 纯函数落到该模型；帧错误映射为负 quality 或显式 `FrameError`，不混入值面。**结论：推荐。** [V]（§5 实测）

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐 3a-C/3c-C/3d-C 组合**：分层 codec（简单帧协议入 MoonBit kernel + 复杂协议 host 桥接），统一遥测事件出口接 WI8 `Value`。

- **可行性**：kernel codec 只用 guide 记载构造（`FixedArray[Byte]`/`Bytes`、enum/match、`Result`、字符串插值）；本 WI scratch 包四后端实测通过（§5）。[V]
- **优雅**：每协议一条「字节流进、遥测事件/错误枚举出」纯函数签名，切分线在类型签名上自解释（`FixedArray[Byte] -> Result[TelemetryEvent, FrameError]`）；host 桥接点收敛为「host 解码到字段级 → 调 kernel 归一化」一个模式。
- **效率**：codec 是一次线性扫描 + O(1) CRC 表驱动（或位循环），无堆分配放大；与 Java 侧（JSON.parse + Map 装箱）相比更省。
- **取舍声明**：可测性换覆盖面——OPC-UA/SNMP/BACnet 的字节级语义留在 host（PLC4X/SNMP4J/BACnet4j 承担正确性），MoonBit 侧对这三面只做字段归一化与映射测试，不做报文级差分；这是显式收窄，不是遗漏。

**八协议切分线表**（每协议：MoonBit 承载 / host 承载 / 语义损失）：

| 接入面 | MoonBit codec kernel 承载 | host I/O 适配承载 | 语义损失 |
| --- | --- | --- | --- |
| MQTT | 负载 JSON 校验（metric/value 必填）、topic 路由键匹配、订阅 ACL 判定、下行分块切分 | Vert.x MQTT 服务器生命周期、TCP 连接、QoS 1/2 重传、keepalive 超时、事件循环 | 无（QoS/重传语义整体归 host，接口不变） |
| CoAP | RFC 7252 报文头子集解析（ver/type/tkl/code/messageId）、Uri-Path 选项、payload → 遥测事件 | Californium 服务器、UDP 传输、块传输（block-wise）、DTLS、重传计时器 | 块传输/DTLS 细节不进 kernel（子集裁决，越界场景退 host） |
| HTTP | 负载 JSON 校验、遥测事件映射 | JAX-RS/Vert.x HTTP 栈、路由、认证、400/401/404 状态码映射 | 无（HTTP 面本身就是文本协议，codec 面很小） |
| PLC4X-Modbus（TCP+RTU） | **RTU 帧全量编解码**：地址/功能码/寄存器字段大端、CRC16（0xA001/0xFFFF/小端）、长度校验、异常功能码分类、寄存器→`Value` 事件 | TCP 连接/串口、T3.5 帧间隔超时、PLC4X 连接池、TCP 帧封装（MBAP 头归 host） | TCP 模式 MBAP 事务标识符归 host；RTU 语义无损 |
| OPC-UA | 字段级解码产物归一化（PlcValue → `Value` 事件）、点位表映射 | PLC4X 全栈：二进制三层头、安全策略/加密、节点 ID、订阅监视项 | 报文级语义不在 MoonBit 侧可见（显式收窄） |
| SNMP | OID→metric 映射、VarBind 值类型 → `Value`、轮询间隔策略纯函数 | SNMP4J：BER 编解码、GET/GETNEXT/GETBULK PDU、超时重试（`snmp-request-timeout`） | BER 细节不进 kernel |
| BACnet | COV 值归一化、对象→点位映射 | BACnet4j：COV 订阅、NPDU/APDU 报文、WhoIs/I-Am | 报文级语义不在 MoonBit 侧可见 |
| SIP | 文本报文解析子集机械移植（首行请求/响应判定、大小写不敏感头域 Map、同名头追加；语料 `SipMessageParser` 55 行） | 信令会话状态机、digest nonce 时效、ZLMediaKit REST 流媒体控制 | 会话/鉴权时效归 host |

**统一遥测事件模型**（接 WI8 `Value`）：

```
TelemetryEvent { device_key : String, metric : String,
                 value : Value(VNull|VBool|VInt|VDec|VStr),   // WI8 Value 最小投影
                 ts : Int64, quality : Int }                   // quality<0 = 错误分类出口
FrameError     = CrcError(Int,Int) | LengthError(Int,Int)
               | FuncCodeError(Int) | Timeout                  // INV-4 有限枚举
```

对应语料收敛点：MQTT/CoAP/HTTP 三面已共用 `ITelemetryIngestor` + `TelemetryIngestMessage`（topic + clientId + payloadJson + payloadBytes + receivedAtMillis）与同一负载契约；PLC/SNMP/BACnet 经 `ITelemetryStore` 写入同一 `TelemetryRecord`。MoonBit 侧把 `TelemetryIngestMessage` 的值面收窄为上表 `TelemetryEvent`，`Value` 全量定义复用 WI8（本样例只含遥测出口所需变体）。

**子问题结论**：(a) 切分线 = 「帧结构自包含、无时钟依赖」入 kernel，其余归 host（表见上）；(b) MQTT 形态 = 自建 Vert.x 服务器 settled 承接，报文模型/主题约定/ACL 判定入 kernel，QoS 语义归 host；(c) 二进制 codec = Modbus RTU 全量样例入 kernel + OPC-UA host 桥接裁决（全量与全桥接双否决）+ CoAP 子集；(d) 统一出口 = `TelemetryEvent` + 有限 `FrameError`，错误分类可判定。

## 5. MoonBit 代码（[V]）

scratch 包：`examples/prototypes/porting_verify/protocol_parsing/`（2026-12-26 已迁移入库）（独立 moon 包，gitignore，不入根 workspace；空 `moon.pkg` + 单文件 `protocol_parsing.mbt`）。覆盖点：Modbus RTU 请求/响应构造与解析纯函数、CRC16（0xA001/0xFFFF/小端）、长度校验、异常功能码（0x03|0x80）分类、寄存器 → `TelemetryEvent`（`Value` 出口）、错误质量位映射。

**验证命令与输出摘要**（2026-12-23 实跑，两处运行位置）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
# ① 入库包逐包复跑（repo root）
moon check --deny-warn   # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning）
moon test --target all   # → Total tests: 4, passed: 4, failed: 0. [wasm] [wasm-gc] [js] [native]
# ② worktree 根（scratch 完成后复跑）
moon check --deny-warn   # → Finished.（exit 0）
moon test --target all   # → 各基线包全绿（exit 0）
```

四后端（wasm/wasm-gc/js/native）全部 4/4 通过，无任何后端失败。[V]

核心代码（与 scratch 实跑版本一致，节选主干；内联测试 4 个见 scratch 文件）：

```moonbit
// 错误分类（INV-4 有限枚举）：CRC 错 / 长度错 / 功能码错 / 超时（host 上报）
#derive(Eq, Debug)
pub(all) enum FrameError {
  CrcError(Int, Int)
  LengthError(Int, Int)
  FuncCodeError(Int)
  Timeout
}

// CRC16/Modbus：多项式 0xA001（0x8005 反射），初值 0xFFFF，低位在前（INV-2）
pub fn crc16_modbus(data : FixedArray[Byte], start : Int, len : Int) -> Int

// 请求帧：slave + func(0x03) + start(2B 大端) + quantity(2B 大端) + CRC16(2B 小端)
pub fn build_read_request(slave : Int, start_addr : Int, quantity : Int) -> FixedArray[Byte]

// 响应帧：slave + func(0x03) + byte_count + registers(2B 大端 each) + CRC16(2B 小端)
pub fn build_read_response(slave : Int, registers : FixedArray[Int]) -> FixedArray[Byte]

// 解析纯函数：长度 → CRC → 功能码三级校验，输出寄存器数组或分类错误
pub fn parse_request(buf : FixedArray[Byte]) -> Result[(Int, Int, Int, Int), FrameError]
pub fn parse_response(buf : FixedArray[Byte]) -> Result[FixedArray[Int], FrameError]

// 统一遥测事件（value 用 WI8 Value 最小投影）
#derive(Eq, Debug)
pub(all) struct TelemetryEvent {
  device_key : String
  metric : String
  value : Value
  ts : Int64
  quality : Int
}

// 帧错误 → 质量位负值（错误分类可判定 → 统一出口）
pub fn error_quality(e : FrameError) -> Int

// 解码产物 → 遥测事件（metric 命名约定 metric_{addr}，raw u16 → VInt）
pub fn registers_to_telemetry(slave : Int, start_addr : Int,
                              regs : FixedArray[Int], ts : Int64) -> Array[TelemetryEvent]
```

内联测试 4 个：请求/响应往返恒等（重编码逐字节相等）、CRC 破坏检出（数据区翻转一字节 → `CrcError`）、长度错（截断帧 → `LengthError`）与异常功能码（func=0x83 → `FuncCodeError(0x83)`）、解码产物 → 遥测事件 + 错误质量位出口。scratch 实测获得的工具链事实：整数字面量缺省 Double，Byte 需 `b'\xNN'` 字面量或显式 `to_byte`（`0.to_byte()` 不编译）；enum 构造器参数为位置参数（不支持标签）；`assert_false` 只收一个参数；`moon.pkg` 空包允许空文件。[V]

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/protocol_parsing` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/protocol_parsing` → 四后端各 4/4，exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

| # | 验收标准 | 判定方式 |
| --- | --- | --- |
| A-1 | scratch 包编译零告警 | `moon check --deny-warn -p examples/prototypes/porting_verify/protocol_parsing` exit 0 |
| A-2 | Modbus RTU 帧往返恒等有测试 | scratch 测试 `"Modbus RTU 请求/响应帧往返恒等"` 通过（四后端） |
| A-3 | CRC 破坏被检出并有测试 | scratch 测试 `"CRC 破坏被检出并归 CrcError"` 通过 |
| A-4 | 长度错/异常功能码分类有测试 | scratch 测试 `"长度错误与异常功能码分类"` 通过 |
| A-5 | 统一遥测出口有测试 | scratch 测试 `"解码产物 → 统一遥测事件 + 错误质量位出口"` 通过 |
| A-6 | 四后端语义一致（INV-7） | `moon test --target all` 输出 wasm/wasm-gc/js/native 各 `4, passed: 4` |
| A-7 | 8 协议切分线表逐行有证据锚点 | §4 表每行 MoonBit/host 列均可在 §8 证据路径定位到对应入口类 |
| A-8 | 根工作区不受影响 | worktree 根 `moon check --deny-warn` 与 `moon test --target all` exit 0（scratch 完成后复跑） |
| A-9 | 文档引用无悬空 | `node tools/check-doc-references.mjs` 等 age-docs 三命令 exit 0 |
| A-10 | 差分测试向量（增量，WI31/后继原型） | Modbus RTU 向量取 Java/PLC4X 侧帧样本做 golden 对照；MQTT 负载向量取 `IotMqttHandler.parseJsonPayload` 既有测试样本；本 WI 未覆盖，登记 §7 R-1 |

**原型归置（双分支写死）**：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单现有 WI31 `mqtt_codec` 原型但无协议 codec 通用原型 WI。**裁决：采纳「建议 roadmap 增补 `protocol_codec` 原型 WI」分支**——本 WI §5 scratch 验证的是切分线可行性（Modbus RTU 样例），不是产品化 codec 内核；WI31 只覆盖 MQTT 报文，Modbus RTU 帧编解码 + `TelemetryEvent` 出口 + `FrameError` 分类需要一个聚合落盘点（建议挂 M6 `examples/prototypes/protocol_codec/`，与 WI31 并列，验收时复跑 A-1～A-6 并扩展 A-10 差分向量）。**否决「推迟/按需补」分支**：按需（as-needed）残留在本仓库治理下不被接受——切分线是 D1 第一决策，若不落原型 WI，后续接入面 WI 各自发明 codec 形状，API 漂移风险与 WI7 未核验符号教训同型；故推迟分支写死拒绝。本 WI 不创建 `examples/prototypes/` 目录（Non-Goal），roadmap 增补由 coordinator 在验收后执行（不改 roadmap，Non-Goal）。

## 7. 风险与未决点

- **R-1 差分测试向量未做**：本 WI 只用自构造向量验证 codec 自洽（往返恒等），未与 Java/PLC4X 侧真实帧做逐字节差分（盘点 D1 未决风险「测试向量来源需最先锁定」）。影响：CRC/字节序若与 PLC4X 实际 wire format 有出入无法靠自洽测试发现。观察方式：`protocol_codec` 原型 WI 用 Java golden 向量差分（A-10）。
- **R-2 CoAP 子集边界**：块传输（block-wise）/DTLS 不进 kernel，越界场景全部退 host。影响：若语料后续用到大报文分块，kernel 子集需扩展。观察方式：语料 `CoapTelemetryResource` 当前只有单 payload POST（79 行，无 block-wise 代码），边界未触发；扩展时先补子集映射表。
- **R-3 OPC-UA 字段级对齐**：host 桥接意味着 MoonBit 侧只测归一化，PlcValue 类型映射（标量/数组/结构）的完整枚举需在 `protocol_codec` WI 定型。影响：类型映射遗漏会在接入面表现为静默降级。观察方式：WI8 `Value` 变体清单核对（已有 VNull/VBool/VInt/VDec/VStr/VList/VMap）。
- **R-4 SIP 移植时序**：SIP 解析器机械移植结论沿用盘点 N1（55 行），但 N1 未立项，本表仅列切分线归属，不展开。观察方式：N1 立项后复用本表行。
- **R-5 上游依赖**：`Value` 全量定义（WI8）与 checked errors（WI6）落地前，本篇 `TelemetryEvent`/`FrameError` 以 scratch 最小投影存在；平台层定型后需替换为正式定义并复跑 A-1～A-6。

## 8. 证据

源码（语料只读；引用前已 `ls`/`grep`/`wc` 逐一核验；不含 `_tmp/`、`target/`、`dist/` 等禁取目录）：

- **MQTT 面（18 文件，逐一核验）**：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/IotMqttServerManager.java`（编程式装配 `VertxMqttServer`，`CFG_ENABLED`/`CFG_PORT` 常量与缺省关闭开关）；`.../mqtt/IotMqttHandler.java`（`wc -l` = 372；第 250 行 `parseJsonPayload(bytes)` 负载解析调用点、第 357 行 `public static Map<String, Object> parseJsonPayload(byte[] bytes)`、第 361 行 `JSON.parse` —— **带行号 codec/解析调用点**）；`.../mqtt/MqttTelemetryIngestor.java`（负载契约 javadoc 第 24–25 行 `metric/value/ts(可选)/quality(可选)/tags(可选)`；第 46–47 行 `rejectedPayloads`/`droppedEvals` 计数；第 186–191 行缺 metric/value 拒收+计数+warn 采样）；`.../mqtt/TelemetryIngestMessage.java`（`record TelemetryIngestMessage(topicDeviceId, clientId, topic, action, payloadJson, payloadBytes, receivedAtMillis)` 统一上行消息值对象）；`.../mqtt/IotMqttTopicRouter.java`、`.../mqtt/MqttSubscribeAcl.java`、`.../mqtt/IotMqttAuthChecker.java`、`.../mqtt/IotMqttConnectionRegistry.java`、`.../mqtt/CommandDownlinkSender.java`、`.../mqtt/OtaChunkSender.java`、`.../mqtt/ShadowDownlinkSender.java`、`.../mqtt/DeviceShadowStatusReporter.java`、`.../mqtt/IotVertxLifecycle.java`、`.../mqtt/MqttWorkerContext.java`、`.../mqtt/ITelemetryIngestor.java`、`.../mqtt/IDeviceStatusReporter.java`、`.../mqtt/DeviceConnectionCloser.java`（合计 18 文件，`ls | wc -l` = 18）
- **CoAP 面（主树生产类）**：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/coap/CoapTelemetryResource.java`（`wc -l` = 79；javadoc：`devices/{deviceKey}/telemetry` POST、负载契约与 MQTT 一致、经 `MqttTelemetryIngestor` 同一 ingest 通路、畸负拒绝 4.00 Bad Request；类 `Test*` 仅测试树脚手架，不作生产证据）；`.../coap/IotCoapServerManager.java`（`wc -l` = 68，Californium 服务器装配）
- **HTTP 面（主树生产类）**：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/http/HttpTelemetryEndpoint.java`（`wc -l` = 144；第 44 行 `@Path("/iot/http")`、第 93–95 行 `@POST @Path("/{deviceKey}/telemetry") uploadTelemetry`、第 100/111/120 行 404/401/400 状态码映射、第 114–119 行复用 `IotMqttHandler.parseJsonPayload` + 缺 metric/value 400 拒收）
- **PLC 面（PLC4X Modbus/OPC-UA）**：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/plc/PlcCollectorService.java`（`wc -l` = 441；**SCHEMES 分派声明第 56 行，`Map.of` 跨第 57–60 行：MODBUS→`modbus-tcp://` 57 / MODBUS_RTU→`modbus-rtu://` 58 / OPC_UA→`opcua:tcp://` 59 / SIMULATED→`simulated:` 60**；第 392 行 `SCHEMES.get(adapter.getProtocolType())` scheme 分派调用点）
- **SNMP 面**：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/snmp/SnmpPollingCollectorService.java`（`wc -l` = 858；第 331 行 GET 单 PDU 多 OID 批量读注释与实现、第 364/394 行 GETNEXT/GETBULK、第 436 行 `snmp-request-timeout:agent-unreachable` 超时分类、第 580/601 行 `timeoutMs` 配置进 `target.setTimeout`）
- **BACnet 面**：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/bacnet/BacnetCovListenerService.java`（`wc -l` = 577；第 76 行 `ListenerHandle` 注册表、第 325 行 `parseNotification(root)` COV 通知解析、第 380 行 `static CovNotification parseNotification(PlcValue struct)`）
- **SIP 面**：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/sip/SipMessageParser.java`（`wc -l` = 55；第 18 行 `\r\n` 分行、第 24 行 `LinkedHashMap` 头域、第 47–48 行同名头追加——文本解析子集机械移植的对照面）

本仓库：

- 本 WI scratch 包（[V] 实测）：`examples/prototypes/porting_verify/protocol_parsing/`（2026-12-26 已迁移入库）（`moon check --deny-warn` 0 告警；`moon test --target all` wasm/wasm-gc/js/native 各 4/4 通过）
- 语言构造依据：`docs/moonbit-guide/02-language/strings-bytes-json-xml.md` §2（`Bytes`/`FixedArray[Byte]`/`b"..."` 字面量）、`docs/moonbit-guide/02-language/types-and-patterns.md`（enum/struct/match/derive）、`docs/moonbit-guide/02-language/errors-and-effects.md`（`Result`/checked errors）、`docs/moonbit-guide/03-engineering/testing.md`（内联 `test "name"`）
- 上游衔接：`docs/moonbit-guide/07-porting-difficulties/nop-platform/03-value-and-numeric-model.md`（WI8 `Value` enum，§4/§5 出口复用）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md`（WI6 checked errors，`FrameError` 落位）、`docs/moonbit-guide/03-engineering/ffi-and-backends.md`（host 桥接边界）
- 盘点依据：`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md` D1（八面清单 + 切分线关键发现 + MQTT 形态 settled 证据）

## 附：证据抽查记录（本文撰写过程核验）

| # | 抽查路径 | 核验方式 | 结果 |
| --- | --- | --- | --- |
| 1 | `.../service/mqtt/` 目录 | `ls \| wc -l` = 18 | 存在 [V] |
| 2 | `.../mqtt/IotMqttHandler.java` | `wc -l` = 372；`grep -n parseJsonPayload` 命中第 250/357 行 | 存在 [V] |
| 3 | `.../plc/PlcCollectorService.java` | `grep -n SCHEMES` 命中第 56–60 行；`wc -l` = 441 | 存在 [V] |
| 4 | `.../coap/CoapTelemetryResource.java` + `.../coap/IotCoapServerManager.java` | `wc -l` = 79 / 68；javadoc 负载契约 | 存在 [V] |
| 5 | `.../http/HttpTelemetryEndpoint.java` | `wc -l` = 144；`grep -n '@Path\|@POST\|Response'` 命中第 44/93–95/100/111/120 行 | 存在 [V] |
| 6 | `.../snmp/SnmpPollingCollectorService.java` | `wc -l` = 858；`grep -n 'snmp-request-timeout'` 命中第 436 行 | 存在 [V] |
| 7 | `examples/prototypes/porting_verify/protocol_parsing/`（2026-12-26 已迁移入库） | `moon check --deny-warn` + `moon test --target all` 实跑 | 四后端 4/4 [V] |
