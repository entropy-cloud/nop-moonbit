# 多租户限流、边缘同步水位与吞吐管线：滑动窗口裁决枚举 + 水位单调状态机 + 预算联动断言

> 源项目：nop-app-iot · 影响面：module-tenant（配额限流）+ module-edge（同步水位）+ module-protocol/module-telemetry（吞吐管道） · 证据：`/Users/abc/app/nop-app-iot/module-tenant/iot-tenant-service/src/main/java/io/nop/app/iot/tenant/service/quota/`、`/Users/abc/app/nop-app-iot/module-edge/iot-edge-service/src/main/java/io/nop/app/iot/edge/service/edge/`、`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M5-WI25 · 对应盘点：[00-inventory.md](00-inventory.md) D4（严重度=中，≈P1） · 事件出口衔接：[01-protocol-parsing.md](01-protocol-parsing.md)（WI22 `TelemetryEvent`） · 背压范式衔接：[02-time-series.md](02-time-series.md)（WI23 `BoundedWriteQueue` INV-T4 + 分桶纪元） · 编排范式衔接：[03-cep-rule-shadow.md](03-cep-rule-shadow.md)（WI24 有界队列批评估管线） · 租户上下文显式传递：[../nop-platform/04-concurrency-and-transactions.md](../nop-platform/04-concurrency-and-transactions.md)（WI9 边界） · 错误显式化：[../nop-platform/01-error-model.md](../nop-platform/01-error-model.md)（WI6 checked errors） · 版本冲突语义先例：[03-cep-rule-shadow.md](03-cep-rule-shadow.md) §3c（WI24 影子 expectedVersion）

## 1. 问题

语料的租户/边缘/吞吐面是「每租户窗口桶限流 + 每网关数据类型同步水位 + 有界队列吞吐管道」三件有界资源的叠加（盘点 D4）。限流面：`TenantMessageRateLimiter`（225 行）对 `MESSAGE_RATE` 配额做固定 1 分钟窗口桶限流——`WINDOW_MS = 60_000L`（`TenantMessageRateLimiter.java` 第 39 行），桶键 `tenant + "|" + bucket`（第 85 行，每租户独立桶），`tryAcquire` 纯内存严格非阻塞（调用方含 MQTT Vert.x 事件循环，javadoc 第 25-26 行纪律）；**fail-open 是第一语义**：首桶配额未加载完成放行 + warn（第 80 行）、加载失败沿用旧配置下桶重试（第 173-174 行）、无配额行/disabled/无值 `limit=-1` 不限（第 82-83 行），配额行由专用单线程 loader 异步加载（第 139-147 行）、显式 `ContextProvider` 补租户上下文（第 151-152 行，F15 先例）；超限拒绝时计数回退防永久偏移（第 92-93 行）且 `rejectedCount` 可观测（第 51/94-96 行）。配额值来源是运行期 DB 行 `iot_tenant_quota`（`quotaValue` 每分钟消息数上限、`warnThresholdPercent` 预警阈值、`enabled` 开关，javadoc 第 22-23 行 + `_create_iot-tenant.sql` 第 2-17 行）——**语料不存在任何 SLA/每租户 TPS 常量**（`module-tenant` 源码 grep `sla|tps` 零命中；配额值全部运行期配置）。边缘面：`EdgeSyncService`（91 行）按 `gatewayId+dataType` UK 先查后写（javadoc 第 20-21 行「水位只进不退（回退拒绝）」，DB UK 兜底），`lastSyncTime < existing` 时抛 `ERR_EDGE_SYNC_REGRESS` 回带 gatewayKey/dataType 双参数（第 49-52 行，错误定义 `IotEdgeErrors.java` 第 42-43 行），**等值水位合法幂等**（只拒严格小于，第 49 行）；增量传输体归数据导出（javadoc 第 21-22 行 Decision 登记），边缘本地告警暂存以幂等键 or-ignore 去重（`EdgeAlarmStash.java` 第 17-18 行）。吞吐面：`MqttTelemetryIngestor`（335 行）在负载校验后、写前做 `MESSAGE_RATE` 准入（第 220-231 行——**带行号的限流调用点**：拒绝=丢弃+`rateLimitedMessages` 计数，不落库/不评估/不分发），评估走容量 1000 有界队列 + `droppedEvals` 丢弃计数（`EVAL_QUEUE_CAPACITY=1000` 第 42 行、拒绝采样第 63-71 行）；`PgTelemetryStore`（495 行）写队列批量切片常量 `BATCH_CHUNK = 2900`（第 149 行——评审纠正：**不是 500**；切片循环第 118-119 行）。

MoonBit 侧无 JVM、无线程，照搬的卡点集中在四处：(a) **fail-open 的并发承载**——loader 线程 + `ConcurrentHashMap` + `LongAdder` 无锁计数（第 31 行 javadoc「边界竞态容忍 off-by-few」）在无线程侧不可直译，「配额未就绪不得阻断业务」的 fail-open 语义必须显式化为可枚举裁决面而非线程时序的隐式结果；(b) **水位单调性**——DB UK 先查后写 + 抛错回退在 kernel 无 JDBC（WI10 边界），水位状态机必须纯函数化且回退拒绝可观测；(c) **吞吐预算**——限流→队列→批三环节各有丢弃/拒绝点，结构性预算（批大小/队列深度/丢弃计数联动）必须成为可断言的联动不变量；(d) **配额值横切**——配额行读取归 host（WI10），kernel 只收「某租户某桶的限额快照」，租户上下文走显式传递（盘点 D2 九方法全携租户 javadoc，WI23 已引）。

本篇逐点裁决这四个子问题，并把裁决落成 MoonBit 侧可检验的语义规格（§4）、四后端实测样例（§5）与可执行验收项（§6）。计量计费（`TenantMeteringService`/`TenantBillService`，盘点 D4②）、DEVICE_COUNT 配额（`TenantQuotaService` 103 行，超限抛错语义与 MESSAGE_RATE 同构）为同范式延伸面，不在本 WI 展开（§7 R-4 登记）。

## 2. 约束与不变量

移植后必须保持（编号供 §6 验收引用）：

1. **INV-R1 窗口边界确定性**：固定 1 分钟桶，桶索引 = `now_ms / 60_000` 整数除法（`WINDOW_MS=60_000L`，`TenantMessageRateLimiter.java` 第 39/75 行）；同一时刻 → 同一桶，跨桶计数互不累计（打满的上一桶不影响新桶判定）。
2. **INV-R2 fail-open 显式裁决且不阻断业务**：配额未就绪（首桶未加载/加载失败沿用旧配置）→ 放行且**显式可辨**（枚举裁决面 `FailOpen`，非静默 Allow），对齐语料第 80/173-174 行 fail-open 路径；fail-open 不写限流计数器（语料 pu-wi13 注释第 121-123 行：fail-open 路径不经计数器写入）。
3. **INV-R3 无配额行/disabled = 不限**：`limit < 0` 放行（第 82-83 行）；`quotaValue=0` = 全拒（javadoc 第 22-23 行）——两个方向都不得混淆。
4. **INV-R4 每租户桶隔离**：桶键含租户（`tenant + "|" + bucket`，第 85 行），租户 A 打满不影响租户 B 判定；配额来源为每租户 DB 行（`iot_tenant_quota` PK 含 `NOP_TENANT_ID`，`_create_iot-tenant.sql` 第 17 行）。
5. **INV-R5 超限拒绝可观测且计数不偏移**：超限拒绝时桶计数回退（第 92-93 行）+ `rejected_total` 递增（第 94-96 行）；拒绝计数不随窗口轮转静默清零（语料是累计 AtomicLong）。
6. **INV-W1 水位单调不减（只进不退）**：`lastSyncTime <` 现值 → 回退拒绝，携带 gatewayKey/dataType（+kernel 侧回带 current/attempted）显式错误（`EdgeSyncService.java` 第 49-52 行、`IotEdgeErrors.java` 第 42-43 行）；回退路径不改动水位状态。**等值水位合法**（只拒严格小于，第 49 行）。
7. **INV-W2 水位键 UK 隔离**：`gatewayId+dataType` 一键一位（javadoc 第 20-21 行 UK 先查后写），不同网关/数据类型水位互不串扰。
8. **INV-B1 限流拒绝不入队不落库**：`Reject` = 丢弃 + 计数（`MqttTelemetryIngestor.java` 第 225-231 行「拒绝=丢弃+计数——不落库/不评估/不分发」）；`Allow`/`FailOpen` 才进入下游队列。
9. **INV-B2 管线预算联动（结构性吞吐预算）**：限流→队列→批三环节计数满足 L1 `ingested = limited + admitted`、L2 `admitted = enqueued + queue_dropped`、L3 `drained = enqueued`、L4 `batched = drained`（切片只分组不丢事件）、L5 `chunks = ceil(drained / BATCH_CHUNK)`；队列容量 1000 承接 WI23 INV-T4（`EVAL_QUEUE_CAPACITY=1000`，`MqttTelemetryIngestor.java` 第 42 行；WI23 `BoundedWriteQueue` 同构），批切片常量取语料实值 `BATCH_CHUNK=2900`（`PgTelemetryStore.java` 第 149 行）。
10. **INV-B3 丢弃/拒绝全不静默**：队列满丢弃、限流拒绝、水位回退拒绝三处全部显式计数（语料 `droppedEvals` 第 63-71 行 / `rejectedCount` 第 94-96 行 / `ERR_EDGE_SYNC_REGRESS` 抛错）。
11. **INV-C1 四后端语义一致**：窗口归属/裁决枚举/水位单调/预算联动在 wasm/wasm-gc/js/native 上对同一输入逐位一致（`moon test --target all` 验证）。

MoonBit 侧硬约束：无线程——loader 单线程 + CHM/LongAdder 无锁面不可直译，配额快照由 host 在桶边界供给（WI9 边界），kernel 只见纯裁决；无 JDBC（WI10）——配额行读取与水位行持久化归 host，kernel 只承载判定与状态机；时间不可等待——窗口推进由调用方注入 `now_ms`（语料时钟可注入第 32 行 javadoc「确定性单测」同构），kernel 不建模真实时钟。

## 3. 候选方案（含否决理由）

### 3a 租户限流：窗口桶语义承载（子问题 a）

**候选 A：滑动窗口桶 + 超额裁决枚举 kernel 纯函数（推荐，见 §4）。** 思路：`bucket_index(now_ms) = now_ms / WINDOW_MS` 整数除法分桶（INV-R1）；`RateLimiter.try_acquire(tenant, now_ms, limit, config_ready) -> Adjudication`（`Allow | Reject | FailOpen` 三值枚举）——未就绪 → `FailOpen` 不写计数器（INV-R2）、`limit<0` → `Allow`（INV-R3）、超限 → `Reject` + `rejected_total` 递增且桶计数不偏移（INV-R5）、否则桶计数 +1；桶键 `tenant|bucket` 天然隔离（INV-R4）；过期桶 `sweep` 保留 `BUCKET_KEEP=3` 代（第 41/180-208 行同构）。优点：fail-open 从线程时序的隐式结果升格为显式裁决值，调用方可分支、可计数、可四后端测试；语义一处定义。缺点：`off-by-few` 竞态容忍（javadoc 第 31 行）在单线程 host 串行化下自然消失，行为严格化——比语料更确定，属显式收窄非偏差。**结论：推荐。** [V]（§5 实测）

**候选 B：host 直译 CHM+LongAdder+loader 线程。** 思路：照搬 ConcurrentHashMap 计数 + 单线程 loader 异步加载。优点：结构逐字对齐。缺点（否决理由）：**无线程**——loader 单线程（第 139-147 行）、`synchronized startLoader`、`LongAdder` 无锁累计全部依赖 JVM 并发设施，MoonBit kernel 无对应物（WI7/WI9 已裁决）；且 fail-open 会退化为「加载时序」的隐式行为，不可枚举不可测。**否决：技术不可行（无线程）。** [S]

**候选 C：fail-closed 改造（配额未就绪一律拒绝）。** 思路：`config_ready=false` → `Reject`，消除 fail-open「短暂未生效」残余。优点：无未计量放行。缺点（否决理由）：**语义反转，阻断业务红线**——语料 javadoc 第 26-27 行明载 fail-open 是纪律裁决（调用方含 MQTT Vert.x 事件循环，限流器故障不得阻断遥测主链路；「配额行创建后短暂未生效 ≤2 窗口收敛」是登记的残余而非缺陷）；fail-closed 把配额加载抖动放大为全租户遥测中断。**否决：fail-open 语义保真优先；fail-closed 仅在宿主显式要求严格计费场景作为登记例外**（§6 原型归置随附）。 [S]

### 3b 边缘同步：水位管理承载（子问题 b）

**候选 A：水位单调状态机 kernel 纯模型（推荐，见 §4）。** 思路：`SyncWatermark { gateway_key, data_type, last_sync_time, exists, advances, regress_rejections }`，`update(ts) -> Advanced(新水位) | RegressRejected(SyncRegress)`——新建（第 40-47 行）、严格小于拒绝（第 49-52 行，错误携带 gatewayKey/dataType + kernel 侧回带 current/attempted，WI24 `ErrVersionConflict` 双版本回带同型）、等值幂等推进（第 53-56 行）。优点：单调不减（INV-W1）与 UK 隔离（INV-W2）成为类型可断言性质；回退拒绝可观测计数。缺点：DB UK 兜底消失——由 host 写点在 `Advanced` 后落库承担（kernel 判定先行于 host 写点，WI10 边界同构）。**结论：推荐。** [V]（§5 实测）

**候选 B：全 host 承载（水位判定留在宿主 SQL 侧）。** 思路：`lastSyncTime` 比较与 UK 约束全部交给 host DAO/DB。优点：零 kernel 面。缺点（否决理由）：**「只进不退」的回退拒绝语义出 kernel 后不可测**——语料抛错回带双参数的显式错误契约（`ERR_EDGE_SYNC_REGRESS` + ARG_GATEWAY_KEY/ARG_DATA_TYPE）退化为「影响行数/约束冲突」宿主细节；断点续传决策（从哪续传）需要 kernel 侧读取水位，全 host 意味着同步状态机在 MoonBit 侧零承载。**否决：kernel 可测性断链（WI24 §3c-C 同型裁决）。** [S]

**候选 C：水位向量时钟化（引入逻辑时钟/版本向量替代 wall-clock）。** 思路：水位升级为 (lastSyncTime, seq) 版本向量，解决同毫秒乱序。优点：严格全序。缺点（否决理由）：**语料无此语义**——`IotEdgeSyncState` 实体只有 `lastSyncTime` 单字段（`_gen/_IotEdgeSyncState.java` 656 行生成面无 seq/version 列）；引入向量时钟是超语料发明，且等值幂等语义（第 49 行只拒严格小于）已经吸收同毫秒重放场景。**否决：无消费面的超语料设计。** [S]

### 3c 吞吐管线：拓扑与预算断言（子问题 c）

**候选 A：限流→有界队列→批切片三段管线 + 预算联动断言（推荐，见 §4）。** 思路：复用 WI23 `BoundedWriteQueue` 范式（容量 1000、满即丢弃计数、drain 不清零）+ WI24 有界队列批评估编排形态，事件流（WI22 `TelemetryEvent`）先过 3a 限流裁决（拒绝不入队，INV-B1），再入队、drain、按 `BATCH_CHUNK=2900` 切片；`PipelineCounters` 每环节一计数器，`check_linkage` 断言 L1–L5 联动（INV-B2）。优点：三环节各自的丢弃/拒绝点全部显式计数（INV-B3），预算联动是结构性断言而非计时基准（WI21 结构性断言验收先例）；四后端可测。缺点：不建模真实并发吞吐（多生产者顺序由 host 串行化保证）。**结论：推荐。** [V]（§5 实测）

**候选 B：吞吐计时微基准（真实压测 TPS 曲线）。** 思路：跑四后端基准测 TPS。优点：直观。缺点（否决理由）：**无真实负载下计时不可外推**（WI21 R-4 同型裁决 + 本 WI Non-Goal 明确「不做真实压测」）；wasm/js/native 三种运行时的计时语义不可比。**否决：结构性断言验收承袭 WI21 先例，计时指标不进验收。** [S]

**候选 C：无限流直通管线（限流仅作为可观测计数器旁路）。** 思路：限流只计数不拦截，吞吐最大化。优点：管道零损耗。缺点（否决理由）：**准入控制语义消失**——语料第 225-231 行拒绝=丢弃+计数不落库，旁路化后超限租户事件全部落库，租户隔离数据面（盘点 D2）的配额契约失效；且丢失 L1 联动中 `limited` 分支，预算断言退化。**否决：INV-B1 红线。** [S]

### 3d 容量假设登记口径（子问题 d）

**候选 A：inventory 口径显式假设表（推荐，见 §4）。** 思路：SLA 值（每租户 TPS 目标）经 grep 证实**语料不存在**（`module-tenant` 源码 `sla|tps` 零命中；配额值全部是运行期 DB 行非代码常量），按盘点口径登记「结构常量实名（WINDOW_MS/BUCKET_KEEP/BATCH_CHUNK/队列 1000）+ SLA 值显式声明为部署期假设」；每条假设标注观察方式（DB 行读取点/常量锚点）。优点：不虚构数字（评审 P2：禁止锚定未核实的「500」——`BATCH_CHUNK` 实值 2900 已核实）；假设可追溯。缺点：假设表不是 SLA 承诺，需部署期回填。**结论：推荐。** [S]

**候选 B：以语料测试值充当 SLA。** 思路：取测试代码里的配额样例值登记为容量基线。优点：数字有出处。缺点（否决理由）：测试值是脚手架虚构（且测试目录证据取值有禁取面风险），充当 SLA 会把脚手架固化为容量承诺。**否决：证据等级不足。** [S]

**候选 C：留空待补（as-needed）。** 思路：SLA 值留 TODO。缺点（否决理由）：plan 明确「不存在则以盘点口径显式声明假设」，留空即 as-needed 残留。**否决：双分支写死纪律。** [S]

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐 3a-A × 3b-A × 3c-A × 3d-A 组合**：限流 = 滑动窗口桶 + 超额裁决枚举（`Allow/Reject/FailOpen`，fail-open 语义保真显式化）；水位 = 单调状态机 + 回退拒绝显式错误；管线 = 限流→有界队列→批切片三段 + L1–L5 预算联动断言；容量 = 结构常量实名 + SLA 假设表。

- **可行性**：只用 guide 记载与前序 WI scratch 实测构造——struct/enum/`Map([])`/`Array`/`Int64` 整除/字符串拼接/`#derive(Eq, Debug)`/`test` 内联块；本 WI scratch 独立模块四后端实测通过（§5）。[V]
- **优雅**：三个 Java 概念各有一个对齐结构——`WINDOW_MS=60_000L` + `clock/WINDOW_MS` ↔ `bucket_index`（同一整数除法，INV-R1）；`tryAcquire` 的三路放行/拒绝返回 boolean + 日志 ↔ `Adjudication` 三值枚举（fail-open 从隐式时序升格为显式裁决值）；`ERR_EDGE_SYNC_REGRESS` 抛错回带双参数 ↔ `RegressRejected(SyncRegress{gateway_key, data_type, current, attempted})` checked 错误（WI6/WI24 同型）；`ArrayBlockingQueue(1000)+droppedEvals` 与 `BATCH_CHUNK` 切片 ↔ `BoundedQueue{capacity,dropped}` + `run_pipeline` L1–L5 计数器联动。
- **效率**：限流判定 O(1)（一次 Map 读 + 一次写）；`sweep` 惰性触发与语料同构（写入时清扫）；水位更新 O(1)；管线单遍 O(n) + 切片 O(n)；无装箱、无锁。
- **取舍声明**：确定性换并发保真——`off-by-few` 竞态容忍与 loader 异步时序在单线程 host 串行化下消失，fail-open 保留为显式裁决（配额未就绪的放行面不丢）；这是显式选择（候选 3a-C fail-closed 因业务阻断红线否决），不是遗漏。

**MoonBit 语义规格（定稿）**：

1. **限流**：`bucket_index(now_ms) = now_ms / 60_000`（INV-R1）；`try_acquire(tenant, now_ms, limit, config_ready)`：`!config_ready → FailOpen`（不写计数器）、`limit < 0 → Allow`、桶计数 +1 > limit → `Reject`（`rejected_total += 1`，桶计数不变）、否则桶计数 +1 → `Allow`；`sweep` 清扫桶代数 < 当前 − 3 的桶键（INV-R5/R4）。
2. **水位**：`update(ts)`：无行 → 新建 `Advanced(ts)`；`ts < last` → `RegressRejected{gateway_key, data_type, current, attempted}` 状态不变；`ts >= last`（含等值）→ 推进 `Advanced`（INV-W1/W2）。
3. **管线**：`Reject` 不入队（INV-B1）；`BoundedQueue{capacity=1000}` 满即丢弃计数不静默；drain 后按 `BATCH_CHUNK=2900` 切片；`check_linkage` 断言 L1–L5（INV-B2/B3）。
4. **配额/持久化边界**：配额行读取与水位行落库归 host（WI9/WI10），kernel 收限额快照、产裁决与水位判定；租户键显式传递（盘点 D2 九方法全携租户口径）。

**管线预算表**（各环节容量/批大小/丢弃策略联动；结构常量全部语料实名）：

| 环节 | 语料锚点 | 容量/常量 | 满载策略 | 联动计数（L1–L5） |
| --- | --- | --- | --- | --- |
| 限流准入 | `MqttTelemetryIngestor.java`（第 220-231 行） | `WINDOW_MS=60_000L`/桶 + `limit` 每租户 DB 行 | `Reject`=丢弃+`limited` 计数，不入队 | `ingested = limited + admitted`（L1） |
| fail-open 旁路 | `TenantMessageRateLimiter.java`（第 80/173-174 行） | 配额未就绪（首桶/加载失败） | 放行 + `fail_opened` 显式计数 | 计入 `admitted`（L1 右侧） |
| 有界队列 | `MqttTelemetryIngestor.java`（第 42 行）（`EVAL_QUEUE_CAPACITY=1000`）+ WI23 INV-T4 | 1000 | 满即丢弃 + `queue_dropped` 计数，drain 不清零 | `admitted = enqueued + queue_dropped`（L2）；`drained = enqueued`（L3） |
| 批量切片 | `PgTelemetryStore.java`（第 118-119/149 行） | `BATCH_CHUNK=2900` | 只分组不丢事件 | `batched = drained`（L4）；`chunks = ceil(drained/2900)`（L5） |
| 水位推进 | `EdgeSyncService.java`（第 37-63 行） | `gatewayId+dataType` UK 一键一位 | 回退拒绝 + `regress_rejections` 计数，状态不变 | 批写点成功后 host 落库（kernel 判定先行） |

**容量假设表**（inventory 口径：SLA 值语料不存在，显式登记为部署期假设；结构常量实名引用）：

| 项 | 值 | 性质 | 证据/观察方式 |
| --- | --- | --- | --- |
| 窗口长度 | `WINDOW_MS = 60_000L`（1 分钟固定桶） | 代码常量（实名） | `TenantMessageRateLimiter.java`（第 39 行）[S] |
| 桶保留代数 | `BUCKET_KEEP = 3`（当前 + 历史 2 桶惰性清扫） | 代码常量（实名） | 同文件第 41 行 [S] |
| 批切片大小 | `BATCH_CHUNK = 2900`（**非 500**，评审纠正后核实） | 代码常量（实名） | `PgTelemetryStore.java`（第 149 行）[S] |
| 评估/写队列深度 | 1000（评估 `EVAL_QUEUE_CAPACITY=1000`；写队列承接 WI23 INV-T4） | 代码常量（实名） | `MqttTelemetryIngestor.java`（第 42 行）；[02-time-series.md](02-time-series.md) INV-T4 [S] |
| 每租户限额 `quotaValue`（条/分钟） | **语料无代码常量**——运行期 `iot_tenant_quota` DB 行；SLA 值语料不存在（`module-tenant` 源码 grep `sla|tps` 零命中） | 部署期假设（inventory 口径） | `_create_iot-tenant.sql`（第 2-17 行）（表结构）+ `TenantMessageRateLimiter.java`（第 150-171 行，读取点）；假设值=「每租户 ≤N 条/分钟，N 部署期配置」，kernel 不依赖具体 N [S] |
| 预警阈值 `warnThresholdPercent` | 同上，运行期 DB 行 | 部署期假设（inventory 口径） | 同文件第 103-112 行（warnLine 计算点）；kernel 侧不承载 warn 日志面（宿主可观测面） [S] |
| 每租户 TPS SLA 目标 | 语料不存在（无压测报告、无配置文件声明） | 显式假设（inventory 口径） | grep 证伪记录见 §8；结构性验收不依赖该值（§6） [S] |

## 5. MoonBit 代码（[V]）

scratch 包：`examples/prototypes/porting_verify/tenant_edge/`（2026-12-26 已迁移入库）（**独立 moon 模块**：自带 `moon.mod`（`nop/tenant-edge-scratch`）+ 空 `moon.pkg`，gitignore，不入根模块扫描——根目录复跑计数与 WI24 基线完全一致可证隔离）。单文件 `tenant_edge.mbt`。覆盖点：固定 1 分钟窗口桶整数除法边界（INV-R1）、超额裁决枚举三路（fail-open 显式化 INV-R2 + `limit<0` 不限 INV-R3）、每租户桶隔离 + 过期桶清扫（INV-R4）、水位单调不减/回退拒绝/等值幂等 + UK 隔离（INV-W1/W2）、管线限流→队列→批预算联动断言 L1–L5（INV-B2/B3）。

**验证命令与输出摘要**（2026-12-23 实跑，两处运行位置）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
# ① scratch 包内（工作目录 examples/prototypes/porting_verify/tenant_edge，独立模块）
moon check --deny-warn   # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning，exit 0）
moon test --target all   # → wasm 9 passed/9；wasm-gc 9 passed/9；js 9 passed/9；native 9 passed/9（exit 0）
# ② worktree 根（scratch 完成后复跑）
moon check --deny-warn   # → Finished. moon: no work to do（exit 0）
moon test --target all   # → wasm 37/37、wasm-gc 36 passed + 1 unsupported（基线遗留）、
#                          js 39/39、native 36 passed + 2 unsupported（基线遗留）——与 WI24 既有
#                          基线计数完全一致（scratch 未入根模块扫描），exit 0
```

说明：scratch 因自带 `moon.mod` 与根模块完全隔离，两处计数独立；**本样例 9 个内联测试在四后端全部通过、无一 unsupported、无任何后端失败**；根目录 unsupported 1/2 项为 WI19 之前既有基线遗留，与本样例无关。[V]

核心代码（与 scratch 实跑版本一致，节选主干；9 个内联测试见 `examples/prototypes/porting_verify/tenant_edge/tenant_edge.mbt`）：

```moonbit
// 常量（语料实值）：WINDOW_MS=60_000L（TenantMessageRateLimiter.java 第 39 行）、
// BUCKET_KEEP=3（第 41 行）、BATCH_CHUNK=2900（PgTelemetryStore.java 第 149 行，非 500）
pub const WINDOW_MS : Int64 = 60000L
pub const BUCKET_KEEP : Int64 = 3L
pub const BATCH_CHUNK : Int = 2900

// 超额裁决枚举：fail-open 是显式裁决面（INV-R2），非静默 Allow 或异常
#derive(Eq, Debug)
pub(all) enum Adjudication { Allow; Reject; FailOpen }

// 窗口桶索引：整数除法（:75 clock/WINDOW_MS 同构，INV-R1）
pub fn bucket_index(now_ms : Int64) -> Int64

// 限流裁决（tryAcquire :73-101 核心路径）：未就绪→FailOpen 不写计数器；
// limit<0→Allow；超限→Reject + rejected_total 递增（桶计数不偏移）；否则桶计数 +1。
// 桶键 tenant|bucket 每租户隔离（INV-R4）
pub fn RateLimiter::try_acquire(self : Self, tenant : String, now_ms : Int64,
                                limit : Int64, config_ready : Bool) -> Adjudication

// 过期桶惰性清扫：桶代数 < 当前 - BUCKET_KEEP 即过期（:180-208 同构）
pub fn RateLimiter::sweep(self : Self, now_ms : Int64) -> Unit

// 水位回退拒绝错误（ERR_EDGE_SYNC_REGRESS :42-43 同构，双参数回带）
#derive(Eq, Debug)
pub(all) struct SyncRegress {
  gateway_key : String
  data_type : String
  current : Int64
  attempted : Int64
}

// 水位推进裁决（updateSyncState :37-63 状态机化）：无行→Advanced(新建)；
// ts < last→RegressRejected（状态不变，计数递增）；ts >= last（含等值幂等）→Advanced
#derive(Eq, Debug)
pub(all) enum SyncVerdict { Advanced(Int64); RegressRejected(SyncRegress) }
pub fn SyncWatermark::update(self : Self, ts : Int64) -> SyncVerdict

// 管线预算：队列容量 1000（WI23 INV-T4）+ 批切片 2900；联动计数器 L1–L5
pub(all) struct PipelineBudget { queue_capacity : Int, batch_chunk : Int }
pub fn run_pipeline(events : Array[Int64], tenant : String, now_ms : Int64,
                    limit : Int64, config_ready : Bool,
                    budget : PipelineBudget) -> (RateLimiter, PipelineCounters)
// L1 ingested=limited+admitted；L2 admitted=enqueued+queue_dropped；L3 drained=enqueued；
// L4 batched=drained；L5 chunks=ceil(drained/BATCH_CHUNK)。Reject 不入队（INV-B1）
pub fn check_linkage(pc : PipelineCounters) -> Bool
```

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/tenant_edge` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/tenant_edge` → 四后端各 9/9，exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

测试向量来源：语料行为语义逐条投影（窗口边界 = `WINDOW_MS` 除法；fail-open = 第 80/173-174 行；回退拒绝 = 第 49-52 行；预算常量 = 第 42/149 行），无 Java 侧既有单测可直接迁移（语料测试目录不作证据），以 §2 不变量逐条对应 `moon test` 覆盖点。`moon test --target all` 覆盖点与可执行验收清单：

| # | 验收标准 | 对应不变量 | 覆盖测试（`tenant_edge.mbt`） | 判定 |
| --- | --- | --- | --- | --- |
| A-1 | 限流窗口边界有正反例（59_999/60_000/119_999/120_000 分桶 + 跨桶不累计） | INV-R1 | `rate limit window boundaries` | `moon test --target all` 含此测试且通过 |
| A-2 | fail-open 路径有测试（`FailOpen` 显式裁决 + 不写计数器 + `limit<0` 不限 + 恢复严格判定） | INV-R2/R3 | `fail-open trigger` | 同上 |
| A-3 | 每租户桶隔离有正反例（t1 打满不影响 t2） | INV-R4 | `per-tenant bucket isolation` | 同上 |
| A-4 | 过期桶清扫保留 BUCKET_KEEP=3 代 | INV-R5 | `stale bucket sweep` | 同上 |
| A-5 | 水位单调有测试（推进/等值幂等/回退拒绝状态不变且可观测） | INV-W1/W2 | `watermark: monotonic`、`watermark per gateway+dataType` | 同上 |
| A-6 | 预算联动断言存在（L1–L5 全查 + 正反例：篡改 `batched` 检出断裂） | INV-B2/B3 | `pipeline budget linkage` 三测试 | 同上 |
| A-7 | 四后端语义一致 | INV-C1 | `moon test --target all` 9/9 × 4 | exit 0 |
| A-8 | 全部 verify 命令 exit 0（scratch + 根两处） | — | `moon check --deny-warn`、`moon test --target all`（§5 输出） | exit 0 |

**原型归置（双分支写死，无 as-needed 残留）**：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单无租户/吞吐原型 WI。**分支一（推荐）**：建议 roadmap M6 增补 `tenant_throughput` 原型 WI（`examples/prototypes/tenant_throughput/`，deps WI25/WI22/WI23：限流裁决 + 水位状态机 + 预算联动断言 scratch 生产化，配额行 host 适配端到端 + Java 向量差分对拍），与本篇 §4 语义规格衔接。**分支二（若 coordinator 否决增补）**：推迟至 WI32 `ts_query` 原型合流（共享 WI23 `BoundedWriteQueue` 队列/预算向量组格式与 `TelemetryEvent` 出口投影；本篇 §5 scratch 保持 [V] 登记为最小可运行验证，合流前不散件开工）。两分支均落死：否决分支一时分支二失效；接受分支二时分支一不再提出。

## 7. 风险与未决点

- **R-1 配额快照供给时序（host 适配风险）**：语料 fail-open 的「≤2 窗口收敛」残余（javadoc 第 27-28 行）在 kernel 侧表现为 `config_ready=false` 的判定完全依赖 host 在桶边界供给快照——host 适配若延迟供给，fail-open 面扩大（放行未被计量）。影响：计费精度；观察方式：宿主记录 `FailOpen` 计数占比告警。[U]
- **R-2 `off-by-few` 严格化偏差**：单线程串行化后语料的竞态容忍消失，行为比 Java 侧更严格（边界计数精确）。影响：与 Java 侧对拍在极端并发场景可能有 ≤个位数计数差；观察方式：WI32/原型 WI 差分对拍时以单线程向量为准。[S]
- **R-3 DB UK 兜底消失**：水位 UK 先查后写的 DB 兜底（javadoc 第 20-21 行「DB UK 兜底在位」）归 host 写点；host 若绕过 kernel 判定直写，回退拒绝语义旁路。影响：数据面；观察方式：host 写点必须以 `Advanced` 裁决为前置（验收 A-5 的宿主镜像项）。[U]
- **R-4 同范式延伸面未覆盖**：`TenantQuotaService`（DEVICE_COUNT，超限抛错 `ERR_TENANT_QUOTA_EXCEEDED`）与计量计费（`TenantMeteringService`/`TenantBillService`）为同构有界资源面，本 WI 只裁决 MESSAGE_RATE 限流；若后续立项按本篇范式平移。影响：无（范围显式声明）；观察方式：盘点 D4 后续 WI。 [S]
- **R-5 SLA 假设回填义务**：容量假设表三条「部署期假设」需在真实部署时回填；kernel 语义不依赖具体值（`limit` 参数化），回填不触发返工。影响：低；观察方式：部署配置评审。[U]

## 8. 证据

源码（语料只读；引用前已 `ls`/`grep`/`wc` 逐一核验；不含 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/`、语料根 `_vfs/` 等禁取目录）：

- **租户限流器**：`/Users/abc/app/nop-app-iot/module-tenant/iot-tenant-service/src/main/java/io/nop/app/iot/tenant/service/quota/TenantMessageRateLimiter.java`（`wc -l` = 225；第 22-23 行 javadoc「quotaValue=每分钟消息数上限，0=全拒」；第 25-29 行线程模型 fail-open 纪律 javadoc；第 39 行 `WINDOW_MS = 60_000L`；第 41 行 `BUCKET_KEEP = 3`；第 50-51 行 `counters` CHM + `rejectedCount` AtomicLong；第 73-101 行 `tryAcquire` 核心路径——**带行号的限流判定调用点**：第 75 行桶索引、第 80 行 fail-open 放行、第 82-83 行 `limit<0` 不限、第 85 行桶键 `tenant|bucket`、第 92-93 行超限回退、第 94-96 行拒绝计数 + warn）；同目录 `TenantQuotaService.java`（`wc -l` = 103；第 27-29 行 javadoc「无配额行或 enabled=false 放行」；第 44-66 行 `checkDeviceQuota` 超限抛错 + warnLine——DEVICE_COUNT 同构范式）
- **限流调用点（吞吐管线入口）**：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/MqttTelemetryIngestor.java`（`wc -l` = 335；第 42 行 `EVAL_QUEUE_CAPACITY = 1000`；第 63-71 行 `droppedEvals` 丢弃采样；第 116 行 `rateLimitedMessages`；第 220-231 行 `limiter.tryAcquire(rateTenant)` 准入——**带行号的限流接入调用点**：拒绝=丢弃+计数不落库/不评估/不分发；第 233-236 行写腿携租户）；同目录 `../plc/PlcCollectorService.java`（`wc -l` = 441；第 255-266 行 PLC 侧同构准入，限流键三级退化：设备属主租户→上下文租户→"0"）
- **限流注入面**：`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-api/src/main/java/io/nop/app/iot/tel/api/ratelimit/ITelemetryRateLimiter.java`（第 18 行 `boolean tryAcquire(String tenantId)` 契约）
- **配额表结构（配额值来源）**：`/Users/abc/app/nop-app-iot/module-tenant/deploy/sql/postgresql/_create_iot-tenant.sql`（第 2-17 行 `iot_tenant_quota` 表 + PK 含 `NOP_TENANT_ID`；第 100/102/104 行 `quota_value`/`warn_threshold_percent`/`enabled` 列注释）——SLA/TPS 值无代码常量的证伪记录：`module-tenant` 主源码 `grep -rni "sla|tps" --include=*.java` 零命中（2026-12-23 实测）
- **边缘同步水位**：`/Users/abc/app/nop-app-iot/module-edge/iot-edge-service/src/main/java/io/nop/app/iot/edge/service/edge/EdgeSyncService.java`（`wc -l` = 91；第 20-21 行 javadoc「gatewayId+dataType UK 先查后写 + 水位只进不退（回退拒绝）」；第 37-63 行 `updateSyncState`——**带行号的水位推进调用点**：第 40-47 行新建、第 49-52 行 `ERR_EDGE_SYNC_REGRESS` 回退拒绝（只拒严格小于）、第 53-56 行推进落库；第 65-79 行 `getSyncState` gatewayId 点查）；同目录 `../IotEdgeErrors.java`（`wc -l` = 44；第 42-43 行 `ERR_EDGE_SYNC_REGRESS` + `ARG_GATEWAY_KEY`/`ARG_DATA_TYPE`）；水位实体 `/Users/abc/app/nop-app-iot/module-edge/iot-edge-dao/src/main/java/io/nop/app/iot/edge/dao/entity/_gen/_IotEdgeSyncState.java`（生成面仅 `lastSyncTime` 单字段——§3b-C 否决向量时钟的依据）
- **边缘告警去重暂存**：`/Users/abc/app/nop-app-iot/module-edge/iot-edge-runtime/src/main/java/io/nop/app/iot/edge/runtime/EdgeAlarmStash.java`（`wc -l` = 161；第 17-18 行幂等键 gatewayKey+deviceKey+ruleChecksum+action 序号+eventTs，主键 or-ignore 去重）
- **批量切片常量**：`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/PgTelemetryStore.java`（`wc -l` = 495；第 118-119 行 `BATCH_CHUNK` 切片循环；第 149 行 `BATCH_CHUNK = 2900`——**评审纠正后的核实锚点，非 500**）

本仓库：

- 本 WI scratch 包（[V] 实测）：`examples/prototypes/porting_verify/tenant_edge/`（2026-12-26 已迁移入库）（独立 moon 模块 `nop/tenant-edge-scratch`；`moon check --deny-warn` 0 告警；`moon test --target all` 9 测试 wasm/wasm-gc/js/native 各 9/9 通过；根模块复跑计数与 WI24 基线一致可证隔离）
- 契约衔接：`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md`（D4 行）；`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md`（WI22 `TelemetryEvent` 出口）；`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/02-time-series.md`（WI23 `BoundedWriteQueue` INV-T4 队列容量 1000 范式）；`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/03-cep-rule-shadow.md`（WI24 编排范式 + 版本冲突双版本回带先例）；`docs/moonbit-guide/07-porting-difficulties/nop-platform/04-concurrency-and-transactions.md`（WI9 host 串行化边界）；`docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md`（WI6 checked errors）；`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/04-data-scale-and-performance.md`（WI21 结构性断言验收先例）
- 语料只读取证根：`/Users/abc/app/nop-app-iot`（不修改；证据不含禁取副本目录）
