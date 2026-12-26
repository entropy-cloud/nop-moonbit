# nop-app-iot 移植难点盘点（证据 + 严重度）

> 源项目：nop-app-iot · 影响面：IoT 业务域（协议接入 / 时序存储 / 规则引擎 / 设备影子 / 多租户 / 边缘同步） · 证据：`/Users/abc/app/nop-app-iot`（只读取证） · 状态：调研
> 对应 WI：M1-WI5 · 日期：2026-12-23

## 1. 问题

本文盘点把 nop-app-iot（Java IoT 业务应用层，覆盖设备接入 / 协议解析 / 时序数据 / 规则引擎 / 设备影子 / 多租户配额 / 边缘同步等业务域）移植到 MoonBit 时遇到的业务级难点。每个难点给出：难点描述 · 源码证据（绝对路径 + 关键类/文件）· 严重度（高=阻塞语义等价 ≈P0 / 中=需要适配层 ≈P1 / 低=机械替换 ≈P2）· 对应 WI · 候选方向一句话。所有证据路径在引用前已用 `ls`/`grep` 核验存在（见 §6 抽查记录）。

**证据排除清单**：证据只取自 IoT 语料实际源码树；不引用任何 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/`、语料根 `_vfs/`（运行期展开副本，无模型 XML）——模型 XML 只引各 module `src/main/resources/_vfs/` 内的原件。

**范围说明**：本文是盘点（inventory），不是方案文档——只回答「难在哪、证据是什么、有多严重、归哪个 WI」，不给出候选方案对比与推荐方案。因此按 [`../template.md`](../template.md) 八节结构填写时**省略「5. MoonBit 代码」节**（盘点阶段无任何原型代码；方案选型留给 WI22–WI25 各自的难点文档），其余各节的职能并入下文的统一表格 + 分难点小节。

**交叉引用**：IoT 层的难点大量坐落在平台层难点的地基上——错误码/异常模型（见 [nop-platform/00-inventory.md](../nop-platform/00-inventory.md) 对应项）、XLang 表达式前端（同文语言前端项）、并发/异步/事务（同文并发项）、ORM/持久化（同文持久化项）。IoT 语料的规则评估（`ThresholdRuleEvaluator`/`EdgeRuleRuntime`）与 CEP 谓词直接内嵌 XLang 编译面，ORM 全部经 `IDaoProvider`/`IEntityDao`。本文不重复平台层证据，只列出 IoT 语料中**业务侧特有**的卡点与规模。语料规模：12 个 `module-*`（alarm/asset/common-service/common-test/dashboard/device/edge/integration/protocol/rule-engine/telemetry/tenant）+ `sdk/iot-sdk-device-java` + `db/`（H2 数据文件，不取证）+ 顶层 `src/`；`src/main/resources/_vfs/` 原件 xmeta/xbiz 各 **122 组**。

### 难点总表

| # | 难点 | 严重度 | 理由 | 对应 WI |
| --- | --- | --- | --- | --- |
| D1 | 多协议接入与解析面（MQTT/CoAP/HTTP 服务器 + PLC4X 工业协议 + SNMP/BACnet 轮询监听） | 高 | 八种协议并存：字节级 codec、Vert.x 事件循环线程模型、外部协议栈依赖均无法照搬 | WI22 |
| D2 | 时序存储双后端与查询/降采样语义（PG/TDengine 对齐、写队列背压、分桶聚合） | 高 | 双后端「语义逐位一致」裁决 + 有界丢弃背压是数据正确性与吞吐红线 | WI23 |
| D3 | CEP / 规则链 / Groovy 脚本动作 / 设备影子（nop-stream 进程内 CEP + XLang 缓存 + 条纹锁合并） | 高 | CEP 引擎、Groovy 动态编译、影子并发合并三套动态语义均无 MoonBit 直接对应物 | WI24 |
| D4 | 多租户配额限流 / 边缘同步水位 / 吞吐管道（内存限流 fail-open、水位只进不退、有界评估队列） | 中 | 无语义级阻塞，但并发与背压语义需显式重建，租户上下文横切面广 | WI25 |
| N1 | 视频/GB28181 SIP 信令与流媒体集成（新发现） | 中 | SIP 报文解析 + digest 鉴权 + ZLMediaKit REST 客户端是 roadmap 未覆盖的完整协议族 | 待立项 |
| N2 | OTA 固件分发与灰度升级（新发现） | 中 | 871 行 rollout 编排（分块下发/进度/回滚）依赖异步事件与状态机组合 | 待立项 |
| N3 | 数据导出与第三方云桥（Kafka/AWS IoT/Azure IoT Hub/Webhook/MQTT 多区域桥）（新发现） | 中 | 外部云 SDK 通道族 + 区域身份去重逻辑依赖宿主网络与凭证设施 | 待立项 |
| N4 | 告警通知渠道横切与告警状态机（新发现） | 低 | 7 种通知渠道为 HTTP 调用薄封装，机械替换即可，量在横切而非语义 | 待立项 |
| N5 | 数字孪生投影与资产拓扑（新发现） | 低 | copy 型投影 + desired 键级 patch 复用影子语义，无独立引擎 | 待立项 |

## 2. 约束与不变量

1. 协议接入的线程模型不变量：MQTT/CoAP 服务器回调运行在 Vert.x 事件循环上，事件循环内不得阻塞（`MqttTelemetryIngestor` 因此设专用评估线程 + 显式租户上下文捕获恢复）；MoonBit 侧 async 语义必须等价保证「I/O 线程不阻塞」。
2. 遥测负载契约：topic `devices/{deviceKey}/telemetry`，JSON `{"metric","value","ts"(可选),"quality"(可选),"tags"(可选)}`；metric/value 缺失或非 JSON 负载拒绝并计数，解析失败不进重试。
3. 时序双后端语义逐位一致：`queryLatestBatch` 用 ANSI `ROW_NUMBER()`（H2/PG 一致，不用 PG `DISTINCT ON`）；`aggregate` 分桶用整数除法 `(ts - start) / intervalMs`（不用 `DATE_TRUNC`，保证任意毫秒窗口起点对齐）——TDengine 侧分桶必须与 PG 窗口起点逐位对齐。
4. 写路径背压不变量：存储写队列深度 1000、单线程顺序落盘、满时丢弃并计数（`droppedWrites`）；CEP 评估队列容量 1000、满时丢弃并计数（`droppedEvals`）——丢弃计数面必须保留。
5. 规则编译缓存失效键 = `rule.version`（乐观锁行版本）+ 灰度槽键 `ruleId#triggerId|grayN`；配置变更可见性容忍 ≤ snapshotRefreshMillis（缺省 1s）。
6. 设备影子合并：per-deviceKey 条纹锁（池 64，hash 取模）串行化同设备写；`updateDesired` 支持 `expectedVersion` 乐观校验（冲突抛 `ERR_DEV_SHADOW_VERSION_CONFLICT`）；desired/reported 各自单调递增版本号。
7. 边缘同步水位只进不退：`lastSyncTime < existing` 拒绝（`ERR_EDGE_SYNC_REGRESS`）；gatewayId+dataType UK 先查后写。
8. 租户限流 fail-open：配额行缺失/disabled 放行；`quotaValue=0` 全拒；固定 1 分钟窗口桶，加载完成前沿用上一桶配置；调用方（MQTT 事件循环）严格非阻塞。
9. MQTT topic ACL：`MqttSubscribeAcl`/`IotMqttAuthChecker` 的订阅鉴权与租户隔离语义必须保留。

## 3. 候选方向（一句话级，详案留给 WI22–WI25）

- D1：协议接入收窄为「帧解码 + 事件分发」纯函数层（MoonBit 做字节级 codec），服务器/I/O 与外部协议栈（PLC4X/SNMP4J/BACnet4j）留 host 侧适配（见 WI22）。
- D2：`ITelemetryStore` 六方法建模为 kernel trait，PG/TDengine 双实现以差分测试锁定分桶一致性；背压改为有界 Channel + 显式丢弃计数（见 WI23）。
- D3：CEP 模式（consecutive/trend/aggregate 三模式）编译为显式状态机 + 时间窗口聚合纯函数；规则条件统一走平台层 XLang 前端（WI11）产出；影子合并用不可变 Map + CAS 版本（见 WI24）。
- D4：限流/水位/队列三类「有界资源」统一为纯 MoonBit 有界结构 + 显式计数器；租户上下文沿平台层 WI9 的显式传递方案（见 WI25）。
- N1：SIP 解析器（55 行、大小写不敏感头域 Map）可机械移植；信令会话与流媒体 REST 交 host（待立项后细化）。
- N2：OTA rollout 状态机编译为 enum 转移表 + 分块传输协议显式化（待立项后细化）。
- N3：导出通道收敛为单 trait + 各云 SDK 留 host 适配层（待立项后细化）。
- N4：通知渠道编译为静态通道注册表，HTTP 发送交 host fetch（待立项后细化）。
- N5：孪生投影复用 D3 影子合并内核，拓扑图用不可变邻接表（待立项后细化）。

## 4. 难点详情（证据 + 严重度 + WI 映射）

### D1 多协议接入与解析面（WI22，高）

- **描述**：语料在同一 `module-protocol` 内并存**八种**接入面，远超 roadmap 列举的四协议。① MQTT：自建 Vert.x 服务器编程式装配（`IotMqttServerManager`，`nop.iot.mqtt.enabled/port` 开关，缺省关闭保护测试基线），topic 路由（`IotMqttTopicRouter`/`MqttTopicRoute`）、订阅 ACL（`MqttSubscribeAcl`）、鉴权（`IotMqttAuthChecker`）、连接注册表（`IotMqttConnectionRegistry`）、下行三通道（命令/影子/OTA 分块）各自成类。② CoAP：`IotCoapServerManager` + `CoapTelemetryResource`。③ HTTP：`HttpTelemetryEndpoint`（144 行）。④ PLC（PLC4X，覆盖 Modbus TCP/RTU 与 OPC-UA）：`PlcCollectorService`（441 行）按 adapter `configJson.endpointUrl`（`modbus-tcp://` / `modbus-rtu://` / `opcua:tcp://`）驱动分类，`DefaultPlcDriverManager` 建连、`PlcReadRequest/PlcReadResponse` 读写、`PlcValue` 取值。⑤ SNMP：`SnmpPollingCollectorService`（**858 行**，语料最大单类）轮询采集，`Target<? extends Address>` 多版本 target 构建。⑥ BACnet：`BacnetCovListenerService`（577 行）COV 变化监听（`ListenerHandle`/`CovNotification`）。⑦ SIP：`SipMessageParser`/`SipMessageBuilder`/`SipDigestAuth` 报文解析与摘要鉴权。⑧ 采集通用支撑：`CollectorSupports`/`IotProtocolAdapterStateMachine`（协议适配器状态机）。难点：字节级 codec 可以纯函数化，但服务器生命周期（`LifeCycleSupport`）、Vert.x 事件循环、三个外部协议栈（PLC4X/SNMP4J/BACnet4j）在 MoonBit 侧均无对应物，必须切分为「MoonBit codec 核心 + host I/O 适配」两层。
- **源码证据**：
  - `/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/IotMqttServerManager.java`（Vert.x MQTT 服务器装配）
  - `/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/MqttTelemetryIngestor.java`（上行摄取：负载契约 + 专用评估线程 + 有界队列）
  - `/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/IotMqttHandler.java`（372 行 MQTT 事件处理）与同目录 `IotMqttTopicRouter.java`、`MqttSubscribeAcl.java`、`IotMqttAuthChecker.java`
  - `/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/plc/PlcCollectorService.java`（PLC4X：MODBUS/MODBUS_RTU/OPC_UA endpointUrl 分类）
  - `/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/snmp/SnmpPollingCollectorService.java`（858 行 SNMP 轮询）与 `bacnet/BacnetCovListenerService.java`（577 行 COV 监听）
  - `/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/coap/IotCoapServerManager.java` 与 `coap/CoapTelemetryResource.java`；`http/HttpTelemetryEndpoint.java`
- **严重度**：高（≈P0）——协议面是 IoT 设备接入的地基，且面宽（8 种）超预期；服务器线程模型与外部协议栈依赖决定 WI22 必须先定「codec 核心 / host 适配」切分线，否则后续全部接入类 WI 无法开工。
- **对应 WI**：WI22（`01-protocol-parsing.md`）。
- **候选方向**：MoonBit 承载帧解码/编址/负载校验纯函数核心，服务器与外部协议栈留 host 适配层（见 §3-D1）。

### D2 时序存储双后端与查询/降采样语义（WI23，高）

- **描述**：遥测存储抽象为 `ITelemetryStore`（api 层六方法：写/最新/批量最新/聚合/窗口起点对齐/purge），双后端实现：`PgTelemetryStore`（495 行，PostgreSQL/H2 缺省后端）与 `TdengineTelemetryStore`（649 行，TDengine `CREATE STABLE` 超级表模式），经 `TelemetryStoreSelector` 选择。关键裁决已成硬不变量：① 方言兼容——`queryLatestBatch` 用 ANSI `ROW_NUMBER()` 窗口函数、`aggregate` 分桶用整数除法 `(ts - start) / intervalMs`，PG 与 TDengine「窗口起点对齐语义逐位一致」；② 写路径背压——专用单线程 executor + `ArrayBlockingQueue(1000)` + AbortPolicy，满时丢弃并 `droppedWrites` 计数（bug 2026-09-17 修复：有界化前承诺无实现载体）；③ purge 分块——`PurgeWindows.windows(minTs, cutoff, windowMillis)` 时间窗分块删除，原始数据（`metric_name not like '%.agg_%'`）与聚合数据分窗清理；④ 降采样——`TelemetryDownsampleJob`（`IJobInvoker`）每小时闭窗调 `DataLifecycleService.downsampleHourly`，防重先查后写幂等；⑤ 最新值缓存——`LatestValueCache`（221 行）+ `ITelemetryLatestCacheInvalidator` 失效联动。难点：六方法语义、双后端逐位一致性、丢弃/幂等计数面在 MoonBit 侧需以纯函数 + 有界结构显式重建；「聚合数据物化（`.agg_` 前缀）+ 查询时命中聚合」的下推模型是 WI32 原型（`ts_query`）的前置问题。
- **源码证据**：
  - `/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-api/src/main/java/io/nop/app/iot/tel/api/store/ITelemetryStore.java`（六方法抽象）与同目录 `TelemetryRecord.java`、`TelemetryAggregation.java`
  - `/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/PgTelemetryStore.java`（方言裁决 javadoc + 写队列 + purge 分块）
  - `/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/TdengineTelemetryStore.java`（649 行，STABLE 超级表 + 分桶对齐）
  - `/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/TelemetryStoreSelector.java`、`store/LatestValueCache.java`、`store/PurgeWindows.java`
  - `/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/lifecycle/TelemetryDownsampleJob.java` 与同目录 `DataLifecycleService.java`、`TelemetryPurgeJob.java`、`BackupService.java`/`BackupRestoreService.java`（快照导出/物理删除重灌/计数校验）
- **严重度**：高（≈P0）——时序数据量线性增长后查询/降采样/清除的语义等价与性能等价都是红线；双后端逐位一致裁决一旦破坏即数据口径事故，且 MoonBit 侧无 JDBC，存储边界必须走平台层 WI10 kernel trait。
- **对应 WI**：WI23（`02-time-series.md`）。
- **候选方向**：`ITelemetryStore` 收窄为 kernel trait + 双后端差分测试锁定分桶一致性，背压用有界 Channel 显式化（见 §3-D2）。

### D3 CEP / 规则链 / Groovy 脚本动作 / 设备影子（WI24，高）

- **描述**：规则引擎三套动态语义叠加。① **CEP**：`CepRuleEvaluator`（**753 行**）把 `conditionExpr` 头部 `CEP:{"times":N,"direction","aggregate"}` 编译为 nop-stream 进程内 CEP 任务——consecutive（`times` 连续命中）、trend（连续升/降）、aggregate（滑/ tumbling 窗口 `SlidingEventTimeWindows`/`TumblingEventTimeWindows` + `avg/count/sum/min/max`）三模式，`Pattern.begin().where().within(Duration)` 构建，`env.execute("iot-cep-generation")` 部署代执行；摄入队列容量 1000、满时丢弃计数，部署代 Error 韧性计数进程级存活。② **阈值/复合规则**：`ThresholdRuleEvaluator`（591 行）走 XLang `compileSimpleExpr` + `passConditions`（nop-rule 表达式引擎），编译缓存键含 `rule.version` + 灰度槽 `|grayN`，per-metric 快照表（上限 2048、TTL 1s、稳态每遥测点零 DB）+ 设备解析缓存；`RuleChainExecutor`（571 行）消费规则命中事件，按 `IotRuleChainNode`/`IotRuleChainConnection` 拓扑（`ChainTopology`/`ChainEdge`，`ConcurrentHashMap` 拓扑缓存）路由 CONDITION_BRANCH 成功/失败边。③ **脚本动作**：`GroovyChainScriptAction`（378 行）`GroovyClassLoader` 动态编译 + `join(timeout)` 超时中断 + 循环头 AST 注入 `Thread.interrupted` 检查（`LoopVisitor extends ClassCodeVisitorSupport`）——MoonBit 无动态类加载，脚本动作必须换成平台层 XLang 前端（WI11）产物或 DSL 解释器。④ **设备影子**：`DeviceShadowService`（237 行）per-deviceKey 条纹锁（池 64，`hashCode & 0x7fffffff % 64`）串行化读-改-写合并（无乐观锁列），`updateDesired` 带 `expectedVersion` 乐观校验，JSON 合并后版本单调递增；上行侧 `DeviceShadowStatusReporter`/`ShadowDownlinkSender` 经 MQTT 下行回写。⑤ **边缘规则**：`EdgeRuleRuntime`（202 行）普通 Java 进程库加载 RULE 快照（`ExprEvalAction` XLang 评估，与云侧同语义），THRESHOLD only、CEP/链 Deferred。难点：CEP 引擎（nop-stream）、Groovy 动态编译、条纹锁并发合并三套能力在 MoonBit 侧均无直接对应物，且全部依赖平台层表达式前端。
- **源码证据**：
  - `/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/CepRuleEvaluator.java`（753 行，`CEP_HEADER_PREFIX`/`EVAL_QUEUE_CAPACITY`/`CepSpec` 三模式）
  - `/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/ThresholdRuleEvaluator.java`（XLang 编译缓存 + 灰度槽 + per-metric 快照）
  - `/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/RuleChainExecutor.java`（571 行，拓扑缓存 + 分支路由）
  - `/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/GroovyChainScriptAction.java`（Groovy 动态编译 + AST 超时注入）
  - `/Users/abc/app/nop-app-iot/module-device/iot-dev-service/src/main/java/io/nop/app/iot/dev/service/shadow/DeviceShadowService.java`（条纹锁 + expectedVersion 乐观合并）与 `module-protocol/.../mqtt/DeviceShadowStatusReporter.java`、`mqtt/ShadowDownlinkSender.java`
  - `/Users/abc/app/nop-app-iot/module-edge/iot-edge-runtime/src/main/java/io/nop/app/iot/edge/runtime/EdgeRuleRuntime.java`（边缘 XLang 规则快照评估）
- **严重度**：高（≈P0）——CEP/Groovy/影子并发三套动态语义是 IoT 业务智能的核心，均无法照搬；CEP 引擎替代方案的 API 形状（模式编译产物、窗口聚合语义）不定型则 WI24 与 WI31 原型（mqtt_codec 之外的 CEP 面）无法开工。
- **对应 WI**：WI24（`03-cep-rule-shadow.md`）。
- **候选方向**：CEP 三模式编译为显式状态机 + 窗口聚合纯函数，脚本动作统一收敛到 XLang 前端产物，影子合并用不可变 Map + CAS 版本（见 §3-D3）。

### D4 多租户配额限流 / 边缘同步水位 / 吞吐管道（WI25，中）

- **描述**：① **租户限流**：`TenantMessageRateLimiter`（225 行，`MESSAGE_RATE` 配额）`tryAcquire` 纯内存严格非阻塞（调用方含 MQTT Vert.x 事件循环），固定 1 分钟窗口桶（CHM+LongAdder 无锁，off-by-few 容忍），专用单线程 loader 异步加载配额行、fail-open 沿用上一桶、显式 `ContextProvider` 补租户上下文；`TenantQuotaService`（103 行）承载 DEVICE_COUNT 等同构配额。② **计量计费**：`TenantMeteringService`（185 行）/`TenantBillService`（162 行）+ `MeteringCollectJob`/`BillGenerateJob` 定时任务。③ **边缘同步**：`EdgeSyncService`（91 行）水位只进不退（`ERR_EDGE_SYNC_REGRESS` 回退拒绝）、gatewayId+dataType UK 先查后写；增量传输体归数据导出（`EdgeConfigDownlinkSender` 下行配置）；`EdgeRuleRuntime`/`EdgeAlarmStash` 构成边缘侧规则/告警暂存。④ **吞吐管道**：`MqttTelemetryIngestor` 评估队列容量 1000（专用线程 + 丢弃计数，评估滞后背压不阻断遥测管道）、`PgTelemetryStore` 写队列同构；`ITelemetryRateLimiter` 注入面在 api 层。难点：无语义级阻塞，但「非阻塞 + 有界 + 丢弃计数 + fail-open」四件套在 MoonBit 侧需统一为显式有界结构；租户上下文（`normalizeTenant`、`DeviceCredentialVerifier.inTenant`）横切全部读写路径。
- **源码证据**：
  - `/Users/abc/app/nop-app-iot/module-tenant/iot-tenant-service/src/main/java/io/nop/app/iot/tenant/service/quota/TenantMessageRateLimiter.java`（窗口桶限流 + fail-open 裁决 javadoc）
  - `/Users/abc/app/nop-app-iot/module-tenant/iot-tenant-service/src/main/java/io/nop/app/iot/tenant/service/quota/TenantQuotaService.java` 与 `metering/TenantMeteringService.java`、`metering/TenantBillService.java`
  - `/Users/abc/app/nop-app-iot/module-edge/iot-edge-service/src/main/java/io/nop/app/iot/edge/service/edge/EdgeSyncService.java`（水位单调 + UK 先查后写）
  - `/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/MqttTelemetryIngestor.java`（评估队列背压，与 D3 共用证据但此处取吞吐语义）
  - `/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-api/src/main/java/io/nop/app/iot/tel/api/ratelimit/ITelemetryRateLimiter.java`（限流注入面）
- **严重度**：中（≈P1）——无引擎级缺失（限流/水位/队列模式清晰、可纯函数化），但并发背压语义必须显式重建，且租户上下文横切面广；依赖平台层 WI9 并发语义落地。
- **对应 WI**：WI25（`04-tenant-edge-throughput.md`）。
- **候选方向**：有界资源（限流桶/水位/队列）统一为纯 MoonBit 有界结构 + 显式计数器，租户上下文走显式传递（见 §3-D4）。

### N1 视频/GB28181 SIP 信令与流媒体集成（新发现，待立项，中）

- **描述**：`module-protocol` 的 `sip/` 包是完整 SIP 协议族：`SipMessageParser`（55 行，首行判定请求/响应 + 大小写不敏感头域 Map、同名头追加）、`SipMessageBuilder`、`SipDigestAuth`（摘要鉴权）、`SipSignalingService`（信令会话）；流媒体面经 `ZLMediaKitRestClient`（REST 控制流媒体服务器）与 `InMemoryStreamMediaClient`（测试替身，`IStreamMediaClient` 注入面）。`module-integration` 的 `video/` 包承接设备域（`IotVideoDevice`/`IotVideoChannel`/`IotVideoStreamSession`/`IotVideoRecordPlan` + `VideoRecordPlanJob`）。MoonBit 侧无 SIP/GB28181 生态，报文解析可机械移植，信令状态机与流媒体控制依赖 host HTTP 客户端；roadmap 未单列，标「待立项」。
- **源码证据**：
  - `/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/sip/SipMessageParser.java`
  - `/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/sip/SipDigestAuth.java`、同目录 `SipSignalingService.java`、`ZLMediaKitRestClient.java`
  - `/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/video/IVideoSignalingService.java`
- **严重度**：中（≈P1）——协议族完整且含鉴权/会话状态，但解析器本身小（55 行），工作量在信令会话与外部流媒体设施。
- **对应 WI**：待立项。
- **候选方向**：SIP 解析机械移植，信令/流媒体交 host 适配（见 §3-N1）。

### N2 OTA 固件分发与灰度升级（新发现，待立项，中）

- **描述**：`module-device` 的 `ota/` 包：`OtaRolloutService`（**871 行**，语料第二大单类）编排固件灰度升级（分批 rollout、升级状态推进），`OtaProgressService`（117 行）进度回收（`IOtaProgressReceiver`），`OtaChunkSender`/`IOtaChunkSender` 分块下发（MQTT 侧 `OtaChunkSender` 桥接），`LocalFirmwareFileStore`/`IFirmwareFileStore` 固件存储。难点是长周期异步编排（进度事件 + 分块传输 + 状态机推进）与 MQTT 通道复用，MoonBit 侧需把编排显式化为事件驱动状态机；roadmap 未单列，标「待立项」。
- **源码证据**：
  - `/Users/abc/app/nop-app-iot/module-device/iot-dev-service/src/main/java/io/nop/app/iot/dev/service/ota/OtaRolloutService.java`
  - `/Users/abc/app/nop-app-iot/module-device/iot-dev-service/src/main/java/io/nop/app/iot/dev/service/ota/OtaProgressService.java`
  - `/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/OtaChunkSender.java`
- **严重度**：中（≈P1）——纯业务编排无引擎缺失，但 871 行异步编排语义等价需逐段核对。
- **对应 WI**：待立项。
- **候选方向**：rollout 编译为显式事件状态机 + 分块传输协议化（见 §3-N2）。

### N3 数据导出与第三方云桥（新发现，待立项，中）

- **描述**：`module-integration` 双线。① `export/`：`DataExportService`（269 行）把 `data_forward` 规则动作接 `IExportChannel` 通道注册表（通道按 `channelId` 配置 + 通道租户侧表），通道族含 `KafkaExportChannel`、`AwsIotChannel`（69 行）、`AzureIotHubChannel`（129 行）、`ThirdPartyMqttExportChannel`（207 行）、`WebhookExportChannel`、`MqttEndpoints` 配置加载。② `bridge/`：`MqttBridgeService`（275 行）以 `MqttClient` 连远端 broker 订阅 `topicTemplate+「+」`（单层通配），`RegionIdentity` 区域身份去重（对端 nop 桥载荷丢弃），`BridgeVertxHolder`/`BridgeVertxLifecycle` 共享 Vert.x 实例。难点：各云 SDK 通道与多区域桥依赖宿主网络/凭证/重连设施，MoonBit 侧只能承载路由与去重纯逻辑；roadmap 未单列，标「待立项」。
- **源码证据**：
  - `/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/export/DataExportService.java`
  - `/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/export/KafkaExportChannel.java`（同目录 `AwsIotChannel.java`、`AzureIotHubChannel.java`、`ThirdPartyMqttExportChannel.java`、`WebhookExportChannel.java`）
  - `/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/bridge/MqttBridgeService.java`、同目录 `RegionIdentity.java`
- **严重度**：中（≈P1）——通道族广（6 种）且含区域去重逻辑，外部 SDK 全留 host 后剩余面仍是路由/配置/租户归属三层。
- **对应 WI**：待立项。
- **候选方向**：单 `IExportChannel` trait + 各云 SDK 留 host，路由/去重/租户归属纯函数化（见 §3-N3）。

### N4 告警通知渠道横切与告警状态机（新发现，待立项，低）

- **描述**：`module-alarm` 通知面：`AlarmNotifyDispatcher` 分派到 7 种渠道实现（`FeishuChannelSender`/`EmailChannelSender`/`WecomChannelSender`/`DingtalkChannelSender`/`WebhookChannelSender`/`AliyunSmsSender`/`TencentSmsSender`，统一 `IAlarmChannelSender` + `HttpChannelSupport` HTTP 封装 + `ChannelSendException`），`AlarmActionHandler` 承接规则动作；状态机两枚（`IotAlarmStateMachine`/`IotAlarmSeverityStateMachine`）；另有 `GeoFenceAlarmListener` 地理围栏联动。渠道均为薄 HTTP 封装，机械替换即可；状态机可复用平台层 FSM 方案；roadmap 未单列，标「待立项」。
- **源码证据**：
  - `/Users/abc/app/nop-app-iot/module-alarm/iot-alarm-service/src/main/java/io/nop/app/iot/alarm/service/alarm/AlarmNotifyDispatcher.java`（同目录 `IAlarmChannelSender.java`、`FeishuChannelSender.java` 等 7 渠道）
  - `/Users/abc/app/nop-app-iot/module-alarm/iot-alarm-service/src/main/java/io/nop/app/iot/alarm/service/statemachine/IotAlarmStateMachine.java`
- **严重度**：低（≈P2）——无语义风险，量在横切渠道数而非逻辑深度。
- **对应 WI**：待立项。
- **候选方向**：静态通道注册表 + host fetch 发送（见 §3-N4）。

### N5 数字孪生投影与资产拓扑（新发现，待立项，低）

- **描述**：`module-asset`：`DigitalTwinService`（196 行）按 `IotTwinPropertyMappingBizModel` 把设备/遥测源做 **copy 型投影**（`twinProp→{value,sourceType,ts,unit}`，缺失源降级 null），写回把 `READ_WRITE` 映射翻译为 desired 键级 patch（复用 D3 影子合并语义）；`AssetTopologyService`（261 行）资产拓扑 + `DeviceConnectionStatusBridge` 连接状态桥接。均复用既有内核（影子/连接注册表），无独立引擎；roadmap 未单列，标「待立项」。
- **源码证据**：
  - `/Users/abc/app/nop-app-iot/module-asset/iot-asset-service/src/main/java/io/nop/app/iot/asset/service/twin/DigitalTwinService.java`
  - `/Users/abc/app/nop-app-iot/module-asset/iot-asset-service/src/main/java/io/nop/app/iot/asset/service/topology/AssetTopologyService.java`
- **严重度**：低（≈P2）——复用既有语义，机械替换。
- **对应 WI**：待立项。
- **候选方向**：孪生投影复用影子合并内核，拓扑用不可变邻接表（见 §3-N5）。

## 5. 验证计划与验收标准

- 每条证据路径均已 `ls`/`grep` 核验存在（本文件撰写过程中逐条核验；抽查记录见 §6）。
- 证据路径不落在 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/`、语料根 `_vfs/` 下——本文全部证据路径已满足（模型/资源类证据若需引用，只取各 module `src/main/resources/_vfs/` 原件；本文当前未引用模型 XML）。本仓可复现验证包位于 `examples/prototypes/porting_verify/`（根 moon.mod 内的包，不在上述排除目录）；原 gitignore 内的 cep-shadow / tenant-edge 验证 scratch 已于 2026-12-26 迁移入库为 `porting_verify/cep_shadow/`、`porting_verify/tenant_edge/`。
- `node tools/check-doc-references.mjs`、`node tools/check-doc-timeliness.mjs`、`node tools/check-docs-garbled.mjs` 全部 exit 0（机械门）。
- 后续 WI22–WI25 立项时，本文各难点的证据路径应可被其对应难点文档第 8 节直接复用。

## 6. 抽查记录（5 条证据路径核验）

| # | 抽查路径 | 核验方式 | 结果 |
| --- | --- | --- | --- |
| 1 | `/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/CepRuleEvaluator.java` | `grep -n 'CEP_HEADER_PREFIX\|SlidingEventTimeWindows\|CepSpec'` 命中第 88/39-41/610 行；`wc -l` = 753 | 存在 [V] |
| 2 | `/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/PgTelemetryStore.java` | 读头部 javadoc 见「ROW_NUMBER / (ts - start) / intervalMs / 队列深度=1000」裁决；`wc -l` = 495 | 存在 [V] |
| 3 | `/Users/abc/app/nop-app-iot/module-device/iot-dev-service/src/main/java/io/nop/app/iot/dev/service/shadow/DeviceShadowService.java` | `grep -n 'shadowLock\|SHADOW_LOCK_STRIPES\|ERR_DEV_SHADOW_VERSION_CONFLICT'` 命中第 59-70/64-65/73 行；`wc -l` = 237 | 存在 [V] |
| 4 | `/Users/abc/app/nop-app-iot/module-tenant/iot-tenant-service/src/main/java/io/nop/app/iot/tenant/service/quota/TenantMessageRateLimiter.java` | 读头部 javadoc 见「tryAcquire 纯内存严格非阻塞 / fail-open / 固定 1 分钟桶」；`wc -l` = 225 | 存在 [V] |
| 5 | `/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/plc/PlcCollectorService.java` | `grep -n 'PLC4X\|MODBUS\|OPC_UA\|DefaultPlcDriverManager'` 命中第 34-59/22 行；`wc -l` = 441 | 存在 [V] |

## 7. 风险与未决点

- D1 的「codec 核心 / host 适配」切分线未定：外部协议栈（PLC4X/SNMP4J/BACnet4j）留 host 后，MoonBit 侧 codec 的验收只能靠差分测试（与 Java 侧报文向量对照），测试向量来源需在 WI22 最先锁定。
- D2 双后端逐位一致裁决依赖「PG/H2 与 TDengine 分桶对齐」——MoonBit 侧若只保留单一后端 trait，TDengine 方言细节（STABLE/超级表）归 host 还是 kernel 未决，影响 WI23 API 形状。
- D3 CEP 替代方案未定：nop-stream 进程内 CEP（部署代、队列、Error 韧性计数）语义面广，MoonBit 侧「显式状态机 + 窗口聚合」能否覆盖三模式全部行为需 WI24 原型验证；Groovy 脚本动作的替代（XLang 前端产物 vs 受限 DSL）依赖平台层 WI11 结论。
- D4/D3 共用的「有界队列 + 丢弃计数」模式在 MoonBit async 语义下的背压等价性未验证；平台层 WI9 未决前不应开工。
- roadmap 未覆盖面（N1–N5，尤其视频/OTA/导出）工作量大，若不立项，移植范围声明需显式裁剪。
- 平台层依赖（错误模型、XLang 前端、并发事务、持久化边界）全部未落地，IoT 各 WI 存在系统性返工点。

## 8. 证据

- 协议接入（D1）：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/IotMqttServerManager.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/MqttTelemetryIngestor.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/IotMqttHandler.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/IotMqttTopicRouter.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/MqttSubscribeAcl.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/IotMqttAuthChecker.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/IotMqttConnectionRegistry.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/CommandDownlinkSender.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/OtaChunkSender.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/coap/IotCoapServerManager.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/coap/CoapTelemetryResource.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/http/HttpTelemetryEndpoint.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/plc/PlcCollectorService.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/snmp/SnmpPollingCollectorService.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/bacnet/BacnetCovListenerService.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/CollectorSupports.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/statemachine/IotProtocolAdapterStateMachine.java`（协议适配器 xmeta 原件：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-meta/src/main/resources/_vfs/` 下模型目录）
- 时序存储（D2）：`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-api/src/main/java/io/nop/app/iot/tel/api/store/ITelemetryStore.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-api/src/main/java/io/nop/app/iot/tel/api/store/TelemetryRecord.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-api/src/main/java/io/nop/app/iot/tel/api/store/TelemetryAggregation.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/PgTelemetryStore.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/TdengineTelemetryStore.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/TelemetryStoreSelector.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/LatestValueCache.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/PurgeWindows.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/lifecycle/TelemetryDownsampleJob.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/lifecycle/DataLifecycleService.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/lifecycle/TelemetryPurgeJob.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/lifecycle/BackupRestoreService.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-api/src/main/java/io/nop/app/iot/tel/api/subscribe/ITelemetrySubscriptionDispatcher.java`
- CEP/规则链/影子（D3）：`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/CepRuleEvaluator.java`；`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/ThresholdRuleEvaluator.java`；`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/RuleChainExecutor.java`；`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/GroovyChainScriptAction.java`；`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/DefaultActionDispatcher.java`；`/Users/abc/app/nop-app-iot/module-device/iot-dev-service/src/main/java/io/nop/app/iot/dev/service/shadow/DeviceShadowService.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/DeviceShadowStatusReporter.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/ShadowDownlinkSender.java`；`/Users/abc/app/nop-app-iot/module-edge/iot-edge-runtime/src/main/java/io/nop/app/iot/edge/runtime/EdgeRuleRuntime.java`；`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-api/src/main/java/io/nop/app/iot/rule/api/rule/IRuleEvaluator.java`
- 多租户/边缘/吞吐（D4）：`/Users/abc/app/nop-app-iot/module-tenant/iot-tenant-service/src/main/java/io/nop/app/iot/tenant/service/quota/TenantMessageRateLimiter.java`；`/Users/abc/app/nop-app-iot/module-tenant/iot-tenant-service/src/main/java/io/nop/app/iot/tenant/service/quota/TenantQuotaService.java`；`/Users/abc/app/nop-app-iot/module-tenant/iot-tenant-service/src/main/java/io/nop/app/iot/tenant/service/metering/TenantMeteringService.java`；`/Users/abc/app/nop-app-iot/module-tenant/iot-tenant-service/src/main/java/io/nop/app/iot/tenant/service/metering/TenantBillService.java`；`/Users/abc/app/nop-app-iot/module-edge/iot-edge-service/src/main/java/io/nop/app/iot/edge/service/edge/EdgeSyncService.java`；`/Users/abc/app/nop-app-iot/module-edge/iot-edge-service/src/main/java/io/nop/app/iot/edge/service/edge/EdgeGatewayService.java`；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-api/src/main/java/io/nop/app/iot/tel/api/ratelimit/ITelemetryRateLimiter.java`
- 新发现 N1：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/sip/SipMessageParser.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/sip/SipDigestAuth.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/sip/SipSignalingService.java`；`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/sip/ZLMediaKitRestClient.java`；`/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/video/IVideoSignalingService.java`
- 新发现 N2：`/Users/abc/app/nop-app-iot/module-device/iot-dev-service/src/main/java/io/nop/app/iot/dev/service/ota/OtaRolloutService.java`；`/Users/abc/app/nop-app-iot/module-device/iot-dev-service/src/main/java/io/nop/app/iot/dev/service/ota/OtaProgressService.java`；`/Users/abc/app/nop-app-iot/module-device/iot-dev-service/src/main/java/io/nop/app/iot/dev/service/ota/LocalFirmwareFileStore.java`
- 新发现 N3：`/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/export/DataExportService.java`；`/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/export/KafkaExportChannel.java`；`/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/export/AwsIotChannel.java`；`/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/export/AzureIotHubChannel.java`；`/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/export/ThirdPartyMqttExportChannel.java`；`/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/bridge/MqttBridgeService.java`；`/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/bridge/RegionIdentity.java`
- 新发现 N4：`/Users/abc/app/nop-app-iot/module-alarm/iot-alarm-service/src/main/java/io/nop/app/iot/alarm/service/alarm/AlarmNotifyDispatcher.java`；`/Users/abc/app/nop-app-iot/module-alarm/iot-alarm-service/src/main/java/io/nop/app/iot/alarm/service/alarm/IAlarmChannelSender.java`；`/Users/abc/app/nop-app-iot/module-alarm/iot-alarm-service/src/main/java/io/nop/app/iot/alarm/service/statemachine/IotAlarmStateMachine.java`
- 新发现 N5：`/Users/abc/app/nop-app-iot/module-asset/iot-asset-service/src/main/java/io/nop/app/iot/asset/service/twin/DigitalTwinService.java`；`/Users/abc/app/nop-app-iot/module-asset/iot-asset-service/src/main/java/io/nop/app/iot/asset/service/topology/AssetTopologyService.java`
