# sqlgen/

DuckDB SQL 文本生成（`entropy-cloud/nop-duckdb/sqlgen`）。

- **上游锚定子集**（逐字对齐上游 5 形，path@pin 5b0e96ca…，`DuckDbFiles.java`/
  `DuckDbSqlTaskStep.java`）：`quote_identifier`（双引号包裹 + 内嵌双引号翻倍）、
  `escape_path`（单引号翻倍）、CTAS 信封 `CREATE TABLE <q> AS (<sql>)`、COPY 信封
  `COPY (<sql>) TO '<escaped>' (<format>)`（`FORMAT_CSV_HEADER`/`FORMAT_PARQUET`
  常量逐字）、`select_count`（`SELECT count(*) FROM <q>`）、
  `read_csv_auto_reference`/`read_parquet_reference` 外表参照形
  （read_csv_auto 带 `header=true`，read_parquet 拒绝该参数）、
  `table_exists_query`（information_schema 基准表常量逐字）。
- **roadmap WI3 综合面**（上游无对应实现）：`SelectBuilder`
  （columns/from/where_/order_by/set_limit → build）、`SqlValue`/`sql_literal`/
  `bind_placeholders`（`?` 占位符按序绑定）、聚合表达式
  `agg_count_all/agg_count/agg_sum/agg_avg/agg_min/agg_max`（最小集）、
  `quote_identifier_checked` 构建器校验面（空标识符/控制字符拒绝）。
- `DuckDbError` 有限错误枚举：`EEmptyIdentifier` / `EUnsafeIdentifier(String)` /
  `EUnknown(String)`。
- 注入安全 = 引号翻倍（上游同法）；转义经 `double_char` 逐字符 StringBuilder
  实现（工具链 `String::replace` 对模式相邻翻倍有错位缺陷，实测复核）。

INV：见 `sqlgen.mbt` 头注（INV-S1 上游形状逐字 / INV-S2 综合面申报 /
INV-S3 纯文本零 IO）。测试：上游 5 形逐字断言 + 构建器矩阵 + 转义/注入向量。
