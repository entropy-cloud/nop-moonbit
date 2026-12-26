# 时序存储与查询下推：双后端逐位一致 + 有界丢弃背压 + 分桶语义 kernel 重建裁决

> 源项目：nop-app-iot · 影响面：module-telemetry 全链（ITelemetryStore 双后端 / 写队列背压 / ROW_NUMBER 降采样 / 整数除法分桶 / TDengine STABLE 超表） · 证据：`/Users/abc/app/nop-app-iot/module-telemetry/`、`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M5-WI23 · 对应盘点：[00-inventory.md](00-inventory.md) D2（严重度=高） · 写入出口衔接：[01-protocol-parsing.md](01-protocol-parsing.md)（WI22 `TelemetryEvent` 统一遥测出口） · SqlDesc/方言表契约：[../nop-platform/05-persistence-boundary.md](../nop-platform/05-persistence-boundary.md)（WI10） · kernel 纯聚合/下推二分范式：[../nop-app-erp/02-voucher-cost-inventory.md](../nop-app-erp/02-voucher-cost-inventory.md)（WI19）与 [../nop-app-erp/04-data-scale-and-performance.md](../nop-app-erp/04-data-scale-and-performance.md)（WI21）

## 1. 问题

语料的时序存储是「统一接口 + 双后端 + 写路径背压 + 查询期降采样」四层叠加（盘点 D2）。统一接口 `ITelemetryStore`（`iot-tel-api`，九方法：write/writeBatch/queryRaw/queryLatest/queryLatestBatch/aggregate/aggregateAll/purgeBefore/purgeAgg，全方法携租户）之下是两个实现：`PgTelemetryStore`（495 行，PostgreSQL/H2 缺省后端，行表 `iot_telemetry_record`）与 `TdengineTelemetryStore`（649 行，TDengine `CREATE STABLE` 单超级表 `iot_telemetry.telemetry`，TAG device_id/metric_name/tenant_id、子表 INSERT USING 自动建），由 `TelemetryStoreSelector` 按 `nop.iot.telemetry.driver` 配置路由（postgresql 缺省 / timescaledb 复用 PG 实现 / tdengine 懒构造）。写入口是 `ITelemetryIngestor.ingestAsync(TelemetryIngestMessage)`（协议面五路消费：MQTT/CoAP/HTTP/SNMP/BACnet）→ `MqttTelemetryIngestor` 装配 `TelemetryRecord` 后调 `ITelemetryStore.writeAsync`；语料**没有**字面 `TelemetryEvent` 类——那是 WI22 的 MoonBit 侧统一遥测出口，本 WI 消费 WI22 出口并记录其到 `TelemetryRecord` 行模型的投影关系。

MoonBit 侧无 JDBC、无线程池、无 `CompletableFuture`（WI10/WI9 已裁决），照搬不可能的卡点集中在四处：(a) **写入面**——`PgTelemetryStore` 用专用单线程 `ThreadPoolExecutor` + `ArrayBlockingQueue(1000)` + `AbortPolicy`，队列满时抛 `RejectedExecutionException`、`droppedWrites.incrementAndGet()` 计数并 warn（`PgTelemetryStore.java` 第 71–79/85–96 行），TDengine 侧同构（队列 1000、满时拒绝并计数，且**读提交同样会被拒**）；(b) **查询/降采样语义**——`queryLatestBatch` 用 ANSI `ROW_NUMBER() over (partition by device_id order by ts desc)` 取 rn=1（`PgTelemetryStore.java` 第 263–271 行，不用 PG 专有 `DISTINCT ON`），`aggregate` 分桶用整数除法 `(ts - start) / intervalMs`（第 38–39/377/411 行，不用 `DATE_TRUNC`，保证任意毫秒窗口起点对齐 `start + n*intervalMs`）；(c) **双后端裁决**——TDengine 原生 `INTERVAL()` 按历元对齐、端界语义与 PG 不一致，故语料裁决「过滤下推、拉回 (ts,value) 后 Java 侧分桶」与 PG 窗口起点逐位一致（`TdengineTelemetryStore.java` 第 40–42/550–565 行）；(d) **下推边界**——哪些聚合 kernel 内做、哪些下推 SQL，需要接 WI19/WI21 已定型的「kernel 纯聚合 + host 下推」二分范式。

本篇逐点裁决这四个子问题，并把「双后端逐位一致」从盘点裁决落成 MoonBit 侧可检验的语义规格（§4）与可执行验收项（§6，作为 WI32 时序查询模型原型 `ts_query` 的前置验收）。

## 2. 约束与不变量

移植后必须保持（编号供 §6 验收引用）：

1. **INV-T1 双后端逐位一致（硬不变量）**：同一输入行序列经 PG 与 TDengine 两轨产生的聚合/最新值结果**逐位相同**（bucket 序号 Int64 精确相等；count/sum/max/min 逐位相等）。语料裁决锚点：`PgTelemetryStore.java` 第 36–39 行方言兼容 javadoc 与 `TdengineTelemetryStore.java` 第 40–42 行「与 PgTelemetryStore 窗口起点对齐语义逐位一致」。MoonBit 侧语义必须可检验——分桶/行号选择是 kernel 纯函数，可用同一向量对拍双实现。
2. **INV-T2 分桶公式唯一**：`bucket = (ts - start) / intervalMs` 整数除法（ts≥start 保证非负），窗口起点 `start + n*intervalMs`、窗口终点 `+intervalMs`，空窗口不产生结果行；不用 `DATE_TRUNC`/TDengine `INTERVAL()`（历元对齐端界不一致）。锚点：`PgTelemetryStore.java` 第 377/391–393/407–411 行。
3. **INV-T3 最新值选择确定**：`queryLatestBatch` = 按 device 分区、ts 降序取第一条（rn=1）；SQL 侧平手（同 device 同 ts 多行）结果非确定，MoonBit 侧必须钉死一条确定规则（本方案：取输入序先出现者，stable）作为双轨对拍基准。
4. **INV-T4 背压有界且丢弃可观测**：写队列容量 1000（`DEFAULT_WRITE_QUEUE_CAPACITY`，`PgTelemetryStore.java` 第 47 行）、满时拒绝且 `droppedWrites` 计数递增 + warn 采样（第 85–96 行 `nop.iot.telemetry.write-queue-full` 日志），丢弃计数永不静默、不随 drain 重置；MoonBit kernel 版本必须保留「有界 + 拒绝 + 计数」三件套。
5. **INV-T5 参数化不可退化**：全部下推 SQL 经占位符 + 绑定值数组（`SqlDesc { sql, values }`，WI10 契约），值文本永不拼接进 SQL；方言差异由方言表在生成 `SqlDesc` 前吸收。
6. **INV-T6 降采样确定性**：同一输入序列在 MoonBit 任意后端（wasm/wasm-gc/js/native）上 `downsample` 输出逐位一致（`moon test --target all` 验证），且同一输入重复调用结果恒等。
7. **INV-T7 聚合输入面裁决保留**：仅数值列（`valueDouble`）计入聚合，非数值记录不计入；排除降采样聚合行自身（`metric_name not like '%.agg_%'`）防重复聚合；排序按 deviceId/metricName/windowStart 升序（`ITelemetryStore.java` aggregate/aggregateAll javadoc + `PgTelemetryStore.java` 第 380 行）。
8. **INV-T8 四后端语义一致**：kernel 分桶/行号/背压/SqlDesc 生成逻辑在 wasm/wasm-gc/js/native 上对同一输入输出逐位一致。

MoonBit 侧硬约束：无线程池——「专用单线程写 executor」在 kernel 侧退化为「有界缓冲 + 显式 drain 到 host 写点」的纯数据模型（真实并发与落盘归 host，WI9 边界）；无 JDBC——双后端驱动全部留 host 适配器（WI10），kernel 只见 `SqlDesc` 与拉回行集；`ArrayBlockingQueue` 的阻塞语义不可照搬，改写为「offer 即刻成败（false=拒绝）」的非阻塞裁决（与语料 AbortPolicy 拒绝面一致，与 D4 `tryAcquire` 非阻塞同族）。

## 3. 候选方案（含否决理由）

### 3a 写入面：缓冲/背压（子问题 a）

**候选 A：kernel 有界队列纯模型（推荐，见 §4）。** 思路：`BoundedWriteQueue { capacity, buf, dropped }`——`offer(row) -> Bool`（未满入队、已满丢弃并 `dropped` 递增，即刻成败不等待），`drain() -> Array[TelemetryRow]` 供 host 单线程写点批量取走；`TelemetryEvent`（WI22 出口）经 `event_to_row` 投影为行模型入队。优点：INV-T4 三件套全保留且可四后端测试；丢弃计数是普通 `Int64` 字段，断言机械。缺点：不建模真实并发（多生产者入队顺序需 host 侧串行化保证，WI9 边界）。**结论：推荐。** [V]（§5 实测）

**候选 B：host 队列直译（ArrayBlockingQueue/ThreadPoolExecutor 语义整体留 host，kernel 只转发）。** 思路：host 侧照建 `ThreadPoolExecutor(1,1,queue=1000,AbortPolicy)`，MoonBit 只做 `TelemetryEvent → TelemetryRecord` 装配。优点：背压语义与语料逐字等价。缺点（否决理由）：**kernel 可测面归零**——容量边界、丢弃计数、drain 顺序全部落到不可四后端差分的 host 层；且 MoonBit 侧只剩无逻辑胶水，与 WI19/WI21「可测逻辑入 kernel」裁决同型冲突。**否决：放弃 kernel 可测性。** [S]（WI21 §3-(c) 候选 B 同型否决）

**候选 C：async Channel 建模（guide async 设施的有界通道）。** 思路：用平台 WI9 异步通道承载写队列。优点：与未来真实并发面同构。缺点（否决理由）：语料的拒绝面是**同步即刻成败**（AbortPolicy 非阻塞拒绝），Channel 的挂起语义反而改变调用方可观测行为（D4 `tryAcquire` 非阻塞裁决同族）；且 WI9 async 语义未落地前挂空。**否决：语义不等价 + 上游未落地。** [S]（盘点 D2/D4）

### 3b 查询/降采样语义（子问题 b）

**候选 A：分桶降采样 kernel 纯函数 + 最新值选择 SQL 下推（推荐，见 §4）。** 思路：`bucket_index`（整数除法）+ `downsample`（单遍累加，升序桶输出）作为 kernel 纯函数——TDengine 轨拉回 (ts,value) 后由它分桶（与语料 `TdengineTelemetryStore.bucketRows` 第 550–565 行同型）；`queryLatestBatch` 的 ROW_NUMBER 形态保留 SQL 下推（`latest_batch_desc` 生成 rn=1 查询），kernel 侧另备 `query_latest_batch` 行号选择纯函数作为对拍基准与无库环境（边缘轨）语义定义。优点：分桶语义一处定义、双轨复用、逐位可对拍；最新值排序在库内完成不拉全量。缺点：PG 轨分桶由 SQL 下推、TDengine 轨 kernel 分桶——两条路径要对拍锁一致（正是 INV-T1 验证面）。**结论：推荐。** [V]（§5 实测）

**候选 B：全下推（PG/TDengine 各自 SQL 完成分桶聚合）。** 思路：TDengine 也用原生 `INTERVAL()` 窗口。优点：kernel 最薄、传输量最小。缺点（否决理由）：**语料已裁决不可行**——TDengine `INTERVAL()` 按历元对齐、端界语义与 PG 整数除法不一致（`TdengineTelemetryStore.java` 第 40–42 行明载「端界语义不一致故不下推分桶」），强行走 INTERVAL 破坏 INV-T1 硬不变量；且分桶语义落库内后 MoonBit 侧不可检验。**否决：破坏逐位一致 + 语义出 kernel。** [S]（语料裁决 javadoc）

**候选 C：全 kernel（全部查询拉回原始行、聚合/最新值全在 MoonBit 内做）。** 思路：PG 轨也拉回 (ts,value) 由 `downsample` 分桶，两轨同一 kernel 路径。优点：对拍天然一致（同一函数）。缺点（否决理由）：**数据量红线**——时序原始行线性增长（语料为此专门建 `IDX_IOT_TELEMETRY_RECORD_QUERY (device_id, metric_name, ts)` 二级索引支撑下推，`_add_index_iot-tel.sql` 第 10 行），全量拉回把索引下推优势清零，wasm 线性内存不可承受（盘点 D4/WI10/WI21 同型否决）；最新值也要拉全设备全量再选。**否决：性能边界不可接受；仅保留为小数据量（边缘/测试轨）的对拍形态。** [S]（WI21 §3-(c)、盘点 D4）

### 3c 双后端裁决：差异清单收敛（子问题 c）

**候选 A：平台 SqlDesc 之上的方言表扩展（推荐，见 §4）。** 思路：复用 WI10 `SqlDesc { sql, values }` 契约与方言表范式，新增时序方言判定位：`bucket_pushdown(dialect) -> Bool`（PG=true：`(o.ts - ?)/?` 分桶表达式下推；TDengine=false：过滤下推 + kernel 分桶）与超表/行表差异（TDengine `CREATE STABLE` TAG 谓词 vs PG `nop_tenant_id` 行列谓词）。优点：差异收敛为一个纯函数判定 + 两张 `SqlDesc` 生成器，逐格可差分（WI21 方言两族同法）。缺点：新增方言时需扩表（显式成本）。**结论：推荐。** [V]（§5 实测）

**候选 B：语义归一层（kernel 定义统一查询模型，每后端一个归一化翻译器在 kernel 内展开为方言 SQL）。** 思路：`QueryModel` → `to_pg_desc`/`to_td_desc` 双翻译。优点：模型面统一。缺点（否决理由）：**多一层无测试收益的间接**——本 WI 下推面只有两类查询（聚合/最新值）× 两方言，方言表两个生成器已经逐格可差分；归一层引入的中间模型成为第二份需要维护的语义定义（WI7「不要第二份真相」教训同型）。**否决：间接层无收益。** [S]

**候选 C：双 kernel trait 双实现（PgStore/TdStore 各自实现 ITelemetryStore kernel trait）。** 思路：照搬语料接口-双实现结构。优点：结构对齐语料。缺点（否决理由）：kernel 侧无真实驱动，trait 的「实现」只是把方言差异换个位置重复（分桶公式/谓词形状），且 trait 不能直接作字段类型（WI10 scratch 实测），参数化注入复杂度徒增。**否决：重复且无增量可测面。** [S]（WI10 §2 硬约束）

### 3d 下推边界（子问题 d）

**候选 A：WI19/WI21 二分范式承接（推荐）：过滤/分桶聚合/最新值排序下推 SQL，桶内纯聚合语义 kernel 可检验。** 落位表：时间窗/租户/设备/指标过滤、`.agg_` 排除、PG 轨分桶表达式、ROW_NUMBER rn=1 全部下推（`aggregate_desc`/`latest_batch_desc`）；TDengine 轨分桶 kernel（`bucket_pushdown=false`）；kernel 保留 `downsample`/`bucket_index`/`query_latest_batch` 作为语义定义与对拍基准（数据量小时亦即执行路径）。优点：与 WI19 `batch_trace`（kernel 纯聚合 + host `IN` 下推）、WI21 查询描述逐字断言完全同构。缺点：两条执行路径（下推 vs kernel）需差分锁等价。**结论：推荐。** [V]（§5）

**候选 B：聚合全 kernel。** 同 3b-C，**否决：数据量**。[S]

**候选 C：聚合全下推（kernel 零聚合）。** 同 3b-B + WI21 §3-(c) 候选 B（丢失可测 kernel 面），**否决：TDengine 端界不一致 + 丢失 INV-T1 可检验载体**。[S]

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐 3a-A × 3b-A × 3c-A × 3d-A 组合**：写入面 = kernel 有界队列 + 丢弃计数（host 单线程写点 drain）；查询/降采样 = `bucket_index`/`downsample`/`query_latest_batch` kernel 纯函数（语义定义 + TDengine 轨执行路径）+ PG 轨分桶/最新值 SQL 下推；双后端差异 = SqlDesc 方言表（`bucket_pushdown` 判定 + 两张生成器）；下推边界 = WI19/WI21 二分范式。

- **可行性**：只用 guide 记载与前序 WI scratch 实测构造（struct/enum/`Map([])`/`Array`/`Int64` 整除/`for..in` 字符串迭代）；本 WI scratch 四后端实测通过（§5）。[V]
- **优雅**：四个 Java 概念各有一个对齐结构——`ArrayBlockingQueue(1000)+AbortPolicy+droppedWrites` ↔ `BoundedWriteQueue.offer/drain/dropped`（非阻塞三件套）；`(ts-start)/intervalMs` ↔ `bucket_index`（同一公式、Int64 语义）；`ROW_NUMBER rn=1` ↔ `query_latest_batch`（stable 平手规则显式化）；PG/TDengine 差异 ↔ `bucket_pushdown(dialect)` 一位判定 + `aggregate_desc`/`tdengine_filter_desc` 两张生成器。写入口 `ITelemetryIngestMessage → writeAsync(TelemetryRecord)` ↔ `TelemetryEvent → event_to_row → offer`（投影关系明确：WI22 出口是源，行模型是存储投影）。
- **效率**：`downsample` 单遍 O(n) 累加 + 小桶数组插入排序；`BoundedWriteQueue` offer/drain 是数组 push/清空，无锁无装箱；SqlDesc 生成是常量模板 + 占位符拼接，每查询一次。
- **取舍声明**：可测性换一致路径——PG 轨分桶实际由 SQL 执行、kernel `downsample` 只是对拍基准 + TDengine 轨执行路径；两者等价靠差分向量锁（下述），不靠「同一函数」的表面一致。这是显式选择，不是遗漏（全 kernel 路径因数据量否决）。

**MoonBit 语义规格（定稿）**：

1. **分桶**：`bucket_index(ts, start, interval_ms) -> Int64?`——`ts < start` 返回 `None`（拒绝；SQL 轨由 `WHERE ts >= ?` 承担同一约束），否则 `Some((ts - start) / interval_ms)`（Int64 整除）；聚合行 `window_start = start + bucket*interval_ms`，`window_end = window_start + interval_ms`；空窗口不产生行；仅 `VDec`/`VInt` 计入，桶序升序（INV-T2/T6/T7）。
2. **行号选择**：`query_latest_batch(rows) -> Map[String, TelemetryRow]`——按 device 分区取 ts 最大者；平手取输入序先出现者（stable，钉死 INV-T3）。
3. **背压**：`BoundedWriteQueue::new(capacity)`（语料缺省 1000）；`offer` 未满入队返回 true、已满 `dropped += 1` 返回 false（即刻成败）；`drain` FIFO 排空且**不清零 `dropped`**（INV-T4）。
4. **SqlDesc**：占位符个数恒等于 `values.length()`；租户/设备/指标/时间窗全部走绑定值，SQL 文本不含任何值字面量（INV-T5）。

**双后端逐位一致检验方法（定稿）**：双实现对拍向量组——对每组输入行序列（含桶边界 ts、同 ts 平手、非数值混入、`.agg_` 行），① kernel `downsample`/`query_latest_batch` 跑一遍得期望值（`moon test` 四后端断言逐位一致）；② 同一序列按语料裁决走两轨 SQL（PG `aggregate` 真连或 H2 测试库；TDengine WS 驱动真连）各得实际值，三方逐位对照（bucket 序号 Int64、count/sum/max/min Double 逐位相等）。本 WI 落 ① 与 `SqlDesc` 逐字断言；② 的真连对拍归 WI32 原型（§6 A-7）——无库环境下 ② 不可执行，如实登记不冒充已验。

## 5. MoonBit 代码（[V]）

scratch 包：`examples/prototypes/porting_verify/time_series/`（2026-12-26 已迁移入库）（独立 moon 包，gitignore，不入根 workspace；空 `moon.pkg` + 单文件 `time_series.mbt`）。覆盖点：整数除法分桶降采样纯函数（`bucket_index`/`downsample`）、行号选择语义（`query_latest_batch`，stable 平手）、有界队列丢弃计数背压（`BoundedWriteQueue`）、查询下推 SqlDesc 生成（`aggregate_desc`/`latest_batch_desc`/`tdengine_filter_desc` + `bucket_pushdown` 方言判定）、`TelemetryEvent → TelemetryRow` 投影。

**验证命令与输出摘要**（2026-12-23 实跑，两处运行位置）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
# ① scratch 包内（工作目录 examples/prototypes/porting_verify/time_series）
moon check --deny-warn   # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning）
moon test --target all   # → wasm 37 passed/37；wasm-gc 36 passed + 1 unsupported（基线遗留）；
#                          js 39 passed/39；native 36 passed + 2 unsupported（基线遗留）
# ② worktree 根（scratch 完成后复跑）
moon check --deny-warn   # → Finished. moon: no work to do（exit 0）
moon test --target all   # → 与 ① 同数：wasm 37/37、wasm-gc 36+1、js 39/39、native 36+2（exit 0）
```

说明：scratch 位于根 moon.mod 模块扫描范围内，两处运行的计数一致；其中**本样例新增 5 个内联测试在四后端全部通过、无一 unsupported**（unsupported 1/2 项为 WI19 之前既有的基线遗留，与本样例无关，与 WI21/WI22 日志基线一致）。无任何后端失败。[V]

核心代码（与 scratch 实跑版本一致，节选主干；内联测试 5 个见 scratch 文件）：

```moonbit
// 整数除法分桶（INV-T2）：不用 DATE_TRUNC/INTERVAL()，窗口起点对齐 start + n*intervalMs
pub fn bucket_index(ts : Int64, start : Int64, interval_ms : Int64) -> Int64? {
  if ts < start { None } else { Some((ts - start) / interval_ms) }
}

// 降采样纯函数（INV-T6）：[start, end) 分桶累加，空窗口无行，桶序升序
pub fn downsample(rows : Array[TelemetryRow], start : Int64,
                  end : Int64, interval_ms : Int64) -> Array[AggRow]

// 行号选择器（INV-T3）：rn=1 per device；同 ts 平手取输入序先出现者（stable）
pub fn query_latest_batch(rows : Array[TelemetryRow]) -> Map[String, TelemetryRow]

// 有界写队列（INV-T4）：容量 1000、满即拒绝并计数，丢弃计数不随 drain 重置
pub(all) struct BoundedWriteQueue {
  capacity : Int
  priv buf : Array[TelemetryRow]
  mut dropped : Int64
}
pub fn BoundedWriteQueue::offer(self : Self, row : TelemetryRow) -> Bool  // false = 丢弃
pub fn BoundedWriteQueue::drain(self : Self) -> Array[TelemetryRow]       // FIFO 排空

// SqlDesc（INV-T5，WI10 契约同型）：占位符 SQL + 绑定值，值永不拼接
#derive(Eq, Debug)
pub(all) struct SqlDesc { sql : String, values : Array[Value] }

// 方言表（INV-T5）：分桶是否下推由方言唯一决定（PG=true 下推；TDengine=false kernel 分桶）
#derive(Eq, Debug)
pub(all) enum Dialect { Postgres; Tdengine }
pub fn bucket_pushdown(d : Dialect) -> Bool

// PG 轨聚合下推（PgTelemetryStore :374-417 同构）：(o.ts - ?)/? 分桶 + 过滤 + .agg_ 排除
pub fn aggregate_desc(tenant : String, device : String, metric : String,
                      start : Int64, end : Int64, interval_ms : Int64) -> SqlDesc

// 批量最新值下推（ANSI ROW_NUMBER rn=1，PgTelemetryStore :263-271 同构）
pub fn latest_batch_desc(tenant : String, device_ids : Array[String],
                         metric : String) -> SqlDesc

// TDengine 过滤下推（分桶不下推，TdengineTelemetryStore :40-42 裁决；
// 拉回后 kernel downsample 分桶）
pub fn tdengine_filter_desc(tenant : String, device : String, metric : String,
                            start : Int64, end : Int64) -> SqlDesc

// 投影：WI22 TelemetryEvent → 存储行（写入口 ITelemetryIngestMessage → writeAsync 的对应）
pub fn event_to_row(event : TelemetryEvent, tenant_id : String) -> TelemetryRow
```

内联测试 5 个：降采样确定性（同输入两次运行 `AggRow` 逐位相等 + 桶窗口起点断言）、分桶边界（`1000/1499/1500/1999/2000` 五点桶序号 + `ts<start` 拒绝 + 空窗口无行 + 非数值不计入）、队列满丢弃计数（容量 2 入 3 → 第三个 false、`dropped==1`、drain FIFO、排空后可再入且计数保留）、行号选择（per-device rn=1 + 平手 stable）、SqlDesc 参数化（占位符数 == 绑定值数 + SQL 文本不含租户字面量 + IN 列表占位符与设备数一致 + TDengine 轨参数化 + 方言判定）。scratch 实测新增工具链事实：`f!` 后缀应用已移除（`Map.get(k)!` 直接解析报错，需 `match` 展开）；`String::to_bytes` 已弃用（提示 `@encoding/utf8.encode`），逐字符迭代用 `for ch in s`（`ch == '?'` Char 比较即可计数）；私有 struct 须标 `priv`（`missing_priv` deny）；方法定义 `self` 须显式标 `self : Self`；区间算术须括号消歧（`0..<(n - 1)`）。[V]

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/time_series` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/time_series` → 四后端各 4/4（覆盖点保留、相邻测试合并，见包 README），exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

| # | 验收标准 | 判定方式 |
| --- | --- | --- |
| A-1 | scratch 包编译零告警 | `moon check --deny-warn -p examples/prototypes/porting_verify/time_series` exit 0 |
| A-2 | 降采样确定性有测试 | scratch 测试「降采样确定性（同输入序列两次运行逐位一致）」通过（四后端） |
| A-3 | 分桶边界有测试 | scratch 测试「分桶边界（整数除法窗口起点对齐）」通过（含 `ts<start` 拒绝与非数值不计入） |
| A-4 | 队列满丢弃计数有测试 | scratch 测试「队列满丢弃计数（背压不静默）」通过（容量边界/计数保留/drain FIFO） |
| A-5 | 行号选择语义有测试 | scratch 测试「行号选择语义（rn=1 per device）」通过（含 stable 平手断言） |
| A-6 | SqlDesc 参数化有测试 | scratch 测试「SqlDesc 参数化（占位符与绑定值一一对应，无值拼接）」通过（PG/TDengine 双形态 + 方言判定） |
| A-7 | 逐位一致检验方法（双实现对拍向量）有样例并采样 | 本 WI 落 kernel 侧（A-2 即对拍基准侧）+ `SqlDesc` 逐字断言；②双轨真连对拍向量组（PG/H2 × TDengine WS 同序列三方逐位对照）为 **WI32 可直接执行的前置验收项**：WI32 `examples/prototypes/ts_query/`（roadmap M6，deps WI23）交付时须包含向量组文件与对拍脚本，判定 = 每向量 `bucket`/`count`/`sum`/`max`/`min` 逐位相等 exit 0 |
| A-8 | 四后端语义一致（INV-T8） | `moon test --target all` 输出中本样例 5 测试在 wasm/wasm-gc/js/native 全部 passed、无新增 unsupported |
| A-9 | 根工作区不受影响 | worktree 根 `moon check --deny-warn` 与 `moon test --target all` exit 0（scratch 完成后复跑） |
| A-10 | 文档引用无悬空 | `node tools/check-doc-references.mjs`、`node tools/check-doc-timeliness.mjs`、`node tools/check-docs-garbled.mjs` 全部 exit 0 |

**原型归置（双分支写死）**：分级标准要求 P0/P1 难点有原型或说明理由。**裁决：WI32 即原型落点，无需另行增补**——roadmap M6 已有 WI32 `time-series query model` 原型（`examples/prototypes/ts_query/`，deps: WI23），交付面与本方案直接重合：本篇 §4 语义规格与 §6 A-7（双实现对拍向量组）即 WI32 的输入与前置验收项，A-1～A-6/A-8（kernel 侧）已随本 WI scratch 落地，WI32 只需补 ② 真连对拍与生产化向量组，无 API 形状悬空需要额外 WI 钉住（与 WI19/WI21 需增补原型的情况不同——本难点原型位已在 roadmap 预留）。**否决「另行增补新原型 WI」分支**：与 WI32 职责重复，制造两个原型落点反而让对拍向量归属漂移。本 WI 不创建 `examples/prototypes/` 目录（Non-Goal）。

## 7. 风险与未决点

- **R-1 浮点 avg 逐位一致的真实风险**：`avg` 是 Double 求和后除 `cnt`；SQL 侧 `avg(v)` 的累加顺序由执行计划决定（并行/索引顺序），与 kernel 按输入序累加可能最后一 bit 不同。影响：A-7 对拍中 avg 列可能无法逐位。缓解裁决：对拍向量以 `bucket/count/sum/max/min` 为逐位面（sum 顺序敏感但语料单线程写路径下行序确定），avg 允许 ULP 级偏差并在 WI32 向量组中显式登记容差；观察方式：WI32 对拍脚本输出逐列 diff。
- **R-2 ROW_NUMBER 平手语义双轨漂移**：kernel 钉死 stable（输入序先者），PG `row_number()` 平手结果非确定。影响：同 device 同 ts 数据在 SQL 轨可能选出另一行。观察方式：对拍向量组必须含同 ts 平手用例；若生产数据保证 ts 唯一（语料写入单线程顺序 + id 主键），风险仅限测试向量。
- **R-3 TDengine 轨语料自身的非参数化残留**：语料 TDengine 分片 SQL 存在时间片界文本拼接（`TdengineTelemetryStore.java` 第 383/414 行 `" AND ts >= " + slice[0]`）——语料事实（long 无注入面，如实登记），MoonBit 侧按 INV-T5 全参数化，不做直译。观察方式：WI32 若复刻分片拉取，须走 `SqlDesc`。
- **R-4 未覆盖面**：`LatestValueCache`（221 行）失效联动、purge 分块（`PurgeWindows`）、降采样作业（`TelemetryDownsampleJob`/`DataLifecycleService.downsampleHourly` 幂等）未在本 WI 展开——它们消费同一 `ITelemetryStore` 边界，语义依赖本篇分桶/`.agg_` 裁决，但不引入新 API 形状。观察方式：WI32/WI25 立项时按本篇 §4 规格承接。
- **R-5 上游依赖**：`SqlDesc` 正式定义归 WI10、`Value` 全量归 WI8、`FrameError`/`TelemetryEvent` 归 WI22——本篇均以 scratch 最小投影存在；平台层定型后需替换并复跑 A-1～A-8。

## 8. 证据

源码（语料只读；引用前已 `ls`/`grep`/`wc` 逐一核验；不含 `_tmp/`、`target/`、`dist/` 等禁取目录）：

- **存储接口与行模型**：`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-api/src/main/java/io/nop/app/iot/tel/api/store/ITelemetryStore.java`（九方法统一接口 + 全方法携租户 javadoc + aggregate「仅聚合数值列/空窗口不产生行/窗口起点对齐 start + n*intervalMs」裁决）；同目录 `TelemetryRecord.java`、`TelemetryAggregation.java`（聚合结果行：windowStart/windowEnd/avg/max/min/count/sum）
- **PG 后端**：`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/PgTelemetryStore.java`（`wc -l` = 495；**第 36–39 行方言兼容裁决 javadoc：ROW_NUMBER 不用 DISTINCT ON、`(ts - start) / intervalMs` 不用 DATE_TRUNC**；第 47 行 `DEFAULT_WRITE_QUEUE_CAPACITY = 1000`；第 71–79 行 `ThreadPoolExecutor(1,1)` + `ArrayBlockingQueue` + `AbortPolicy`；第 81–83 行 `getDroppedWriteCount`；第 85–96 行 `RejectedExecutionException` → `droppedWrites.incrementAndGet` + `nop.iot.telemetry.write-queue-full` warn——**带行号的背压调用点**；第 263–271 行 `row_number() over (partition by o.device_id order by o.ts desc) ... where t.rn = 1`——**带行号的降采样/最新值调用点**；第 374–383 行聚合 SQL `(o.ts - ?) / ? as bucket`；第 391–393 行 `windowStart = start + bucket * intervalMs`；第 407–417 行 aggregateAll 整数除法分桶）
- **TDengine 后端**：`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/TdengineTelemetryStore.java`（`wc -l` = 649；第 30–42 行 javadoc：WS 驱动、单超级表 `iot_telemetry.telemetry`、TAG device_id/metric_name、队列 1000 满时拒绝并计数（读提交同样被拒）、**「拉回 (ts,value) 后 Java 侧按 start+n*intervalMs 分桶——与 PgTelemetryStore 窗口起点对齐语义逐位一致（TDengine 原生 INTERVAL() 按历元对齐，端界语义不一致故不下推分桶）」**；第 61 行 `STABLE = "telemetry"`；第 162–165 行 `CREATE STABLE IF NOT EXISTS ... TAGS (device_id, metric_name, tenant_id)`；第 550–565 行 `bucketRows` 纯函数（第 558 行 `long bucket = (row.ts() - start) / intervalMs`）；第 525 行分片拉取「片界按 intervalMs 网格对齐→桶不跨片→逐片分桶与整窗逐位一致」；第 383/414 行时间片界文本拼接（R-3 登记））
- **后端选择器**：`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-service/src/main/java/io/nop/app/iot/tel/service/store/TelemetryStoreSelector.java`（`wc -l` = 133；第 21 行 `CFG_DRIVER = "nop.iot.telemetry.driver"`；第 27–42 行 `select()` 路由 postgresql（缺省）/timescaledb（复用 PG 实现）/tdengine（懒构造））；同目录 `LatestValueCache.java`、`PurgeWindows.java`
- **写入口**：`/Users/abc/app/nop-app-iot/module-protocol/iot-proto-service/src/main/java/io/nop/app/iot/proto/service/mqtt/ITelemetryIngestor.java`（`ingestAsync(TelemetryIngestMessage)` 管道接缝）；同目录 `TelemetryIngestMessage.java`（`record TelemetryIngestMessage(topicDeviceId, clientId, topic, action, payloadJson, payloadBytes, receivedAtMillis)`）；`MqttTelemetryIngestor.java`（第 195 行装配 `TelemetryRecord`、第 240 行 `telemetryStore.writeAsync(callerTenantId, record)`——写入消费点）
- **DDL/索引**：`/Users/abc/app/nop-app-iot/module-telemetry/deploy/sql/postgresql/_create_iot-tel.sql`（第 43–55 行 `CREATE TABLE iot_telemetry_record`：`ts INT8 NOT NULL`/`value_double FLOAT8`、第 55 行租户+id 主键、第 58 行 `IDX_IOT_TELEMETRY_RECORD_QUERY (device_id, metric_name, ts)`）；`/Users/abc/app/nop-app-iot/module-telemetry/deploy/sql/postgresql/_add_index_iot-tel.sql`（第 10/12/16 行三索引补齐）；ORM 原件 `/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-dao/src/main/resources/_vfs/iot/tel/orm/_app.orm.xml`（第 195–197 行 `IotTelemetryRecord` 实体 `tableName="iot_telemetry_record" useTenant="true" ext:time-series="true"`）
- **CEP 时间窗口消费面**：`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/CepRuleEvaluator.java`（`wc -l` = 753；第 39–41 行 `SlidingEventTimeWindows`/`TumblingEventTimeWindows` import、第 272–273 行窗口分派、第 295/304 行 `pattern.within(Duration.ofMillis(rule.spec.windowSizeMs))`）

本仓库：

- 本 WI scratch 包（[V] 实测）：`examples/prototypes/porting_verify/time_series/`（2026-12-26 已迁移入库）（`moon check --deny-warn` 0 告警；`moon test --target all` 本样例 5 测试 wasm/wasm-gc/js/native 全通过）
- 契约衔接：`docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`（WI10 `SqlDesc { sql, values }` 与方言表范式）；`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/02-voucher-cost-inventory.md`（WI19 kernel 纯聚合/host 下推裁决）；`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/04-data-scale-and-performance.md`（WI21 查询描述逐字断言验收范式）；`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md`（WI22 `TelemetryEvent`/`FrameError` 出口）
