# nop-timeseries-query

时序查询 kernel（nop 平台 MoonBit 移植）：分桶/降采样、批量最新值选择、有界写队列背压与查询下推 SQL 生成。

## 职责

- 分桶与降采样纯函数（`bucket_index` / `window_start` / `downsample`）：整数除法分桶、`[start, end)` 半开窗口、`.agg_` 指标排除。
- 批量最新值选择（`query_latest_batch`）：per-device `rn=1`，同 device 同 ts 平手取输入序先出现者（stable）。
- 有界写队列（`BoundedWriteQueue`）：capacity 缺省 1000，队列满即刻拒绝并累加丢弃计数，drain 不清零。
- 查询下推 SQL 生成（`aggregate_desc` / `latest_pushdown_pg` / `bucket_pushdown_tdengine` / `tdengine_filter_desc`）：只生成 `@eql.SqlDesc`（占位符 SQL + 绑定值），值永不拼接进 SQL 文本（INV-T5）；不做真实数据库连接，Driver 执行面归 host。

## 包布局

单根包 `src/`（package `entropy-cloud/nop-timeseries-query`）：

- `model.mbt`：`TelemetryRow` / `TelemetryEvent` / `AggRow` / `Dialect`（本包内部方言判定位：PG 分桶下推 / TDengine 过滤下推）。
- `bucket.mbt`：分桶与降采样纯函数。
- `latest.mbt`：最新值行号选择器。
- `queue.mbt`：有界写队列背压。
- `pushdown.mbt`：下推 `SqlDesc` 生成。
- `contract.mbt`：契约测试。

## 值模型统一

`SqlDesc` 复用 `entropy-cloud/nop-eql` 的正式 `SqlDesc`（import 别名 `@eql`），绑定值统一为 `entropy-cloud/nop-core/value` 的 `Value`（import 别名 `@value`）；本包不再私定第二套值/描述模型。`Dialect { Postgres; Tdengine }` 保留为本包内部类型——时序下推判定是本包职责，不扩展 `nop-eql.Dialect`。

## 测试

```bash
cd modules/nop-timeseries-query && moon test --target all
```

9 个契约测试随四后端验证（分桶辅助 1 + 契约验收 8）。
