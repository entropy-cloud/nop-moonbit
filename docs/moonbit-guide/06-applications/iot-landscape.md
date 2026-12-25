# nop-app-iot 技术全景

> 何时读我：要理解一个 Nop + Quarkus 的 IoT 平台如何分层（设备接入、流处理、时序存储、多租户），或评估 IoT 领域哪些部分适合移植到 MoonBit 时。
> 证据：`~/app/nop-app-iot/{README.md,package.json}`、`docs/{architecture/system-overview.md,requirements/product-scope.md}`、模块目录实测（2026-12-22）。`[S]` 官方文档/源码。

## 1. 身份与定位

- 企业级、产品化 IoT 平台，基于 Nop Platform + Quarkus。
- 核心原则：**最大化复用 nop-entropy 能力**（多租户、RBAC、凭证、审计、序列号、字典、i18n、分布式锁、事件队列、ORM 拦截器），自研代码聚焦 IoT 业务。
- 前端：AMIS + Flux；工具链含 Flux 页面校验、Playwright E2E、页面不变量检查、计划门禁检查。

## 2. 分层架构

```
应用层 (nop-app-iot + nop-entropy)
  ├─ 设备管理 / 遥测 / 规则引擎 / 告警 / 看板 / 集成 / 租户
服务层 (BizModel + I*Biz + nop-rule / nop-wf)
数据处理层 (nop-stream CEP + nop-message)
设备接入层 (nop-vertx-mqtt-server / client)
  ├─ MQTT / CoAP / OPC-UA / Modbus / Plugin
数据层 (TDengine/IoTDB + PostgreSQL + Redis)
基础设施 (nop-auth / nop-job / nop-cluster / nop-sys)
```

## 3. 十个业务域

| 域 | 职责 | 核心实体 |
| --- | --- | --- |
| device | 设备全生命周期 | Device、DeviceGroup、DeviceShadow、DeviceCredential |
| telemetry | 时序采集与存储 | TelemetryMetric、TelemetryRecord、MetricDefinition |
| rule-engine | 事件驱动规则编排 | Rule、RuleTrigger、RuleAction、RuleVersion |
| protocol | 多协议统一接入 | ProtocolAdapter、ProtocolConfig、ProtocolMapping |
| alarm | 告警全生命周期 | Alarm、AlarmRule、AlarmHistory、AlarmAck |
| asset | 资产拓扑与数字孪生 | Asset、AssetRelation、AssetModel |
| edge | 边缘-云协同 | EdgeGateway、EdgeRule、EdgeSyncLog |
| dashboard | 展示与分析 | Dashboard、DashboardWidget、DashboardShare |
| integration | 第三方集成 | IntegrationConfig、Webhook、DataExport |
| tenant | 多租户隔离 | Tenant、TenantQuota、TenantUser |

每个域都是标准 Nop 子模块结构（api/app/codegen/dao/meta/service/web/model/deploy），例如 `module-device/iot-dev-api` 等。

## 4. 技术选型

| 组件 | 选型 |
| --- | --- |
| 应用框架 | Nop Platform + Quarkus |
| 设备接入 | `nop-vertx-mqtt-server`（平台自带 MQTT Server，不自建） |
| 流式处理 | `nop-stream`（CEP 引擎） |
| 时序存储 | TDengine（推荐）/ Apache IoTDB，经 `ITelemetryStore` 抽象 |
| 关系型数据库 | PostgreSQL（设备元数据、规则、租户） |
| 消息中间件 | `nop-message`（Kafka/Pulsar） |
| 缓存 | Redis（在线状态、热点配置） |
| 多租户 | `nop-auth` |
| 定时任务 | `nop-job` |
| 规则引擎 | `nop-rule` |
| 前端 | AMIS + Flux |

**存储分层**（表在 `~/app/nop-app-iot/docs/architecture/system-overview.md`，设计细节见 `telemetry-storage-design.md`）：小规模（<1K 设备）PostgreSQL；中规模（1K–50K）TimescaleDB；大规模（>50K）TDengine；对外接口 `ITelemetryStore` 不变。

## 5. 数据流

上报：

```
设备 → MQTT Broker → Protocol Adapter → Kafka → Telemetry Service → 时序库
                                                   ↓
                                             Rule Engine → Alarm/Notification
```

下发：

```
应用 → API Gateway → Device Service → MQTT Broker → 设备
                                  → Device Shadow → 状态同步
```

## 6. 前端与工具链

`package.json` 的脚本揭示了真实的前端质量门禁：

- `validate:flux`：Flux 页面校验
- `check:page-invariants`（含 `--self-test`）：页面不变量检查
- `check:plan-gates --strict`：计划门禁
- `check:unbounded-queries`：无界查询枚举
- `e2e`：Playwright
- Java 部分由 Maven 构建

## 7. MoonBit 移植相关性

| 部分 | 相关性 | 理由 |
| --- | --- | --- |
| 协议适配（MQTT/CoAP/OPC-UA/Modbus 报文解析） | **高** | 字节级解析器，MoonBit 强项 |
| 规则引擎（Rule/RuleTrigger/RuleAction） | **高** | 纯模型 + 求值 |
| CEP 模式匹配（nop-stream-cep） | **高** | 状态机 + 匹配算法 |
| 设备影子（期望/报告双写、版本） | **高** | 状态机 + 数据结构 |
| 时序查询模型（ITelemetryStore 接口） | **高** | 接口/查询 AST 可移植，驱动不可 |
| 告警规则/去重/升级 | **高** | 规则 + 状态机 |
| 资产拓扑/数字孪生模型 | **高** | 图模型 |
| 边缘同步规则 | 中 | 模型可移植，同步协议靠宿主 |
| 看板 widget 模型 | 中 | 配置模型可移植，渲染在 AMIS/Flux |
| MQTT Broker、Kafka、TDengine 驱动、Quarkus、Redis | 否 | 宿主/基础设施 |

## 8. 对 AI 开发的启示

- 平台已经提供的能力（多租户、RBAC、凭证、审计、序列号、字典、i18n、锁、事件队列、ORM 拦截器）在应用层**零建模**，这体现了“先问平台有没有”的原则。
- 每个域独立模块、标准分层、模型驱动。
- 前端页面有专门的校验/E2E/不变量门禁，而不是靠人工检查。
- 存储抽象 `ITelemetryStore` 让后端可切换，测试与移植都更容易。

## 9. 证据

- `~/app/nop-app-iot/README.md`、`package.json`
- `~/app/nop-app-iot/docs/architecture/system-overview.md`
- `~/app/nop-app-iot/docs/requirements/product-scope.md`
- `~/app/nop-app-iot/module-device/`（标准子模块结构）
- 平台背景：`../05-nop-platform/platform-landscape.md`、`../05-nop-platform/reusable-modules.md`
