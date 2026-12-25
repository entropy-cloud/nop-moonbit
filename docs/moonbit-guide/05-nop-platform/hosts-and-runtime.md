# 宿主、集群、集成与可观测性

> 何时读我：要理解 Nop 如何同时跑在 Spring Boot 与 Quarkus 上、集群/网络/集成/指标如何组织，或判断一个 MoonBit kernel 应该嵌在哪种宿主里时。
> 证据：`~/app/nop-entropy/{nop-spring,nop-quarkus,nop-cluster,nop-integration,nop-network,nop-observability}/`、`~/app/nop-entropy/docs-for-ai/02-core-guides/observability-defaults.md`。`[S]` 源码/官方文档。

## 1. 双宿主

| 宿主 | 模块 | 作用 |
| --- | --- | --- |
| Spring Boot | `nop-spring-core-starter`、`nop-spring-web-starter`、`nop-spring-web-orm-starter`、`nop-spring-delta`、`nop-spring-proxy`、`nop-spring-file`、`nop-all-for-spring`、`nop-report-for-spring` | 把 Nop 装配进 Spring Boot |
| Quarkus | `nop-quarkus-core-starter`、`nop-quarkus-web-starter`、`nop-quarkus-web-orm-starter`、`nop-quarkus-grpc`、`nop-quarkus-mcp`、`nop-quarkus-file`、`nop-quarkus-web` | 把 Nop 装配进 Quarkus（IoT 项目用 Quarkus） |

要点：平台核心不依赖具体宿主，宿主 starter 负责把容器、配置、HTTP、ORM 接起来。**这是 MoonBit kernel 可以借鉴的边界**：kernel 保持宿主无关，宿主适配层用 FFI。

## 2. 集群、网络与集成

| 模块 | 子模块 | 职责 |
| --- | --- | --- |
| `nop-cluster` | `nop-cluster-core`、`nop-cluster-admin`、`nop-cluster-nacos`、`nop-cluster-sentinel`、`nop-hazelcast`、`nop-rpc-cluster` | 选主、服务发现、限流、集群 RPC |
| `nop-network` | `nop-codec`、`nop-http`、`nop-netty`、`nop-rpc`、`nop-rpc-api`、`nop-socket`、`nop-vertx` | 网络与编解码 |
| `nop-integration` | email（java/tencent）、feishu、file-local、oss、sftp、sms（tencent/yunpian）、zxing | 外部系统集成适配器 |

MoonBit 相关性：

- 集群/网络/HTTP/Netty/Vert.x 都是宿主能力 → **不可移植**。
- `nop-codec`（编解码、帧格式）是字节级纯计算 → **可以移植**，而且适合 MoonBit 的 `Bytes`/`FixedArray[Byte]`。
- `nop-integration` 的适配器本质是 HTTP 客户端 → 宿主。
- `zxing`（二维码）算法可移植但工作量大。

## 3. 可观测性默认（平台已裁决的事实）

`observability-defaults.md` 记录 `[S]`：

- **Micrometer Prometheus v1**：全部 Prometheus 暴露面都用 Micrometer v1（`io.micrometer.prometheusmetrics`，Prometheus client 1.x），版本由 BOM 管理。旧的 simpleclient 线全仓零引用，不得重新引入。
- **OpenTelemetry**：Q4 默认 OTLP `http/protobuf`、端口 **4318**、**10%** trace sampling；这是“不回钉”政策（不得为了还原旧行为而改回 grpc/4317 或调 sampling）。
- **ORM/DAO 指标**：`IOrmMetrics`（`nop.orm.sessions.*`、`nop.orm.entities.*`）、`IDaoMetrics`、`ITransactionMetrics`、`GlobalStatManager` 的 per-SQL 统计。
- **已知缺口**：N+1 检测、慢查询捕获、SQL 审计、OTel tracing 均未实现；补全时不得新建第二套统计。

MoonBit 移植含义：

| 部分 | 结论 |
| --- | --- |
| 指标命名规则、wire 名规范 | ✅ 纯规则，可移植 |
| OTel 语义约定（span 名/属性） | ✅ 模型可移植，导出器是宿主 |
| 健康检查模型、告警定义 | ✅ 数据模型 |
| MeterRegistry、exporter、HTTP scrape | ❌ 宿主 |
| HTTP/gRPC/Netty 服务器 | ❌ 宿主 |

## 4. MoonBit kernel 的部署形态

如果要把 MoonBit kernel 放进 Nop/Quarkus 应用，合理的选择是：

1. **嵌入式 wasm kernel**：Quarkus/Spring 宿主通过 wasm 运行时或进程调用 MoonBit 编译出的 wasm 模块；kernel 只做纯计算（解析、合并、规则、指标命名）。
2. **同进程 JS/wasm 双后端**：前端 Flux/AMIS 侧用 `js` 后端。
3. **独立 CLI/服务**：MoonBit 自己的 `cmd/main` 做离线工具（codegen、lint、迁移）。

不建议：用 MoonBit 重写 HTTP 宿主、集群组件或消息中间件。

## 5. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 在 MoonBit 里实现 HTTP 服务器/集群 | 交给宿主，kernel 保持纯计算 |
| 把 Micrometer/OTel SDK 直接移植 | 只移植命名/语义模型 |
| 假设某种宿主的配置默认 | 以 `observability-defaults.md` 为准 |
| 为指标新造一套统计 | 扩展现有指标面 |
| 把集成适配器当算法 | 它们是宿主 HTTP 客户端 |

## 6. 证据

- `~/app/nop-entropy/nop-spring/`、`nop-quarkus/`、`nop-cluster/`、`nop-network/`、`nop-integration/`、`nop-observability/`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/observability-defaults.md`
- `~/app/nop-entropy/docs-for-ai/01-repo-map/module-groups.md`（宿主与集群分组）
