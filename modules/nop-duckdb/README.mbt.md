# nop-duckdb

`entropy-cloud/nop-duckdb` 是 nop 平台 MoonBit 移植的 DuckDB 分析层可移植面 module：
SQL 文本生成（上游锚定语句信封 + roadmap 综合构建器）、RFC4180 CSV 解析与闭合集类型
推断、表格结果集模型。引擎执行本体归宿主。

## 包布局（`source = "src"`）

无根包；两个子包（包 id `entropy-cloud/nop-duckdb/<pkg>`）：

- `src/sqlgen/`：SQL 文本生成——上游锚定子集（`quote_identifier`/`escape_path` +
  CTAS/COPY/`SELECT count(*)`/`read_csv_auto`/`read_parquet` 参照形）+ 综合面
  （SelectBuilder、占位符绑定、聚合表达式、`DuckDbError` 错误枚举）。
- `src/tabular/`：表格数据面——RFC4180 CSV 解析（完整面）+ 闭合集类型推断
  （string/int/float/bool/null）+ `ResultSet` 结果集模型（列 schema + 行批/列批访问 +
  空值面 + CSV 写出）+ `ParseError` 错误枚举。

依赖：`moon.mod` 声明 `entropy-cloud/nop-core@0.1.0`（§4.4 元数据形态）；两包当前零
nop 包 import（纯文本/内存计算面，prims 同族先例），另 import
`moonbitlang/core/debug`（tabular 的 `#derive(@debug.Debug)`）。

## prims/derivation 拆分申报（评审 REQUIRED ②）

两出处分列，不统称上游对齐：

**上游锚定子集**（逐字对齐 `DuckDbFiles.java` / `DuckDbSqlTaskStep.java` @pin）：

| 面 | 上游锚 |
| --- | --- |
| `quote_identifier`（内嵌双引号翻倍 + 双引号包裹） | `DuckDbFiles.quoteIdentifier` |
| `escape_path`（单引号翻倍） | `DuckDbFiles.escapePath` |
| CTAS 信封 `CREATE TABLE <q> AS (<sql>)` | `DuckDbSqlTaskStep.materialize` |
| COPY 信封 `COPY (<sql>) TO '<escaped>' (<format>)`（`FORMAT CSV, HEADER` / `FORMAT PARQUET`） | `DuckDbFiles.copyTo`（writeCsv/writeParquet 调用形） |
| `SELECT count(*) FROM <q>` | `DuckDbFiles.countRows` |
| `CREATE TABLE <q> AS SELECT * FROM read_csv_auto('<escaped>', header=true)` | `DuckDbFiles.readExternal`（readCsv） |
| `CREATE TABLE <q> AS SELECT * FROM read_parquet('<escaped>')` | `DuckDbFiles.readExternal`（readParquet） |
| `SELECT count(*) FROM information_schema.tables WHERE table_name = '<escaped>'` | `DuckDbFiles.tableExists`（`TABLE_EXISTS_TABLE` 常量逐字） |

**roadmap WI3 行综合面**（上游无对应实现，如实申报）：
`SelectBuilder`（columns/from/where/order_by/limit）、`SqlValue`/`sql_literal`/
`bind_placeholders` 占位符绑定、`agg_count/sum/avg/min/max` 聚合表达式、
`quote_identifier_checked` 构建器校验面与 `DuckDbError`；tabular 全包（CSV 解析 +
类型推断 + 结果集模型 + ParseError）——上游 `readCsv`/`readParquet` 走宿主引擎函数，
Java 侧零 CSV/Parquet 解析实现。

## 契约来源与保真/降级表

上游探针钉（path@commit 存在且为 HEAD 祖先形，ISS-0045；pin
`5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为 worktree HEAD `ba7f7075abc4…`
祖先，`git merge-base --is-ancestor` 实测）：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-duckdb/src/main/java/io/nop/duckdb/`
（6 main 文件：`IDuckDbEngine.java` / `DuckDbEngine.java` / `DuckDbFiles.java` /
`DuckDbSqlTaskStep.java` / `NopDuckDbErrors.java` / `NopDuckDbException.java`）：

| 上游锚（path@pin） | 本 module 面 | 保真/降级 |
| --- | --- | --- |
| `DuckDbFiles.java` SQL 组装面（上表 8 行） | `sqlgen/` 上游锚定子集（逐字形状 + 测试钉定） | 保真（字符串形状逐字） |
| `DuckDbSqlTaskStep.java` 任务步输入/编排（ingest/export/resultTable/dbPath 编排） | 未落地 | **宿主降级**：任务步运行时归宿主任务引擎域（nop-task DSL 编排非纯逻辑面） |
| `DuckDbEngine.java` / `IDuckDbEngine.java` 引擎执行、连接/JDBC、config、账本 | 未落地 | **宿主降级**：DuckDB 引擎执行 = 宿主 duckdb_jdbc 1.5.6.0 域；连接管理/JDBC 桥 = 宿主 |
| `.duckdb` 文件管理/任务级缓存（openFile 单写者账本） | 未落地 | **宿主降级**：持久文件生命周期归宿主 |
| `readCsv`/`readParquet`/`readXlsx` 数据面读取 | `sqlgen/` 语句参照形 + `tabular/` CSV 解析综合面 | CSV=综合面（宿主引擎函数的 MoonBit 侧纯投影）；**Parquet=显式降级**（见下） |
| Parquet 解析面 | 未落地 | **显式降级（评审 REQUIRED ① 裁决钉定）**：上游 `readParquet` 即引擎 `read_parquet()` 宿主调用，无 Java 侧解析可移植锚；自研最小 reader 为纯综合面，工作量与剩余 ~65 WI 预算不成比例 → 本期不实现；处置 = 「引擎读取 Parquet 走宿主 DuckDB；MoonBit 侧 Parquet 解析降级登记（候选后续 WI，需先立可行域）」 |
| `NopDuckDbErrors.java` / `NopDuckDbException.java` 错误码族 | `DuckDbError` / `ParseError` 有限枚举 | 投影（错误码机制 → MoonBit Result 错误枚举；错误分类面保留空标识符/不安全标识符/解析错误族） |

**deps 偏差登记（评审 REQUIRED ⑤）**：owner doc module map §6.7 行 deps =
`nop-core` + `nop-serialization`；本 module 实际仅 import `nop-core`（CSV/结果集/
SQL 文本纯逻辑面无序列化需求），偏差登记不补 import（WI2 裁决⑤先例同形）。

**空白语义钉定**：CSV 未加引号字段逐字保留（不裁剪空白）；bool 闭合集仅小写
`true`/`false`；歧义（列内混合类型/空列）→ string（TText）。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                # workspace 全树四后端
cd modules/nop-duckdb && moon test --target all       # 成员级四后端
```

INV 注释见两包主文件头（`sqlgen.mbt` INV-S1~S3、`tabular.mbt` INV-T1~T3）；
`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
