/// nop-orm-model/ddl：方言能力输入面（WI2；计划 Current Baseline 裁决闭项(c)）。
/// 上游探针钉（path@commit 存在且为 HEAD 祖先形，ISS-0045）：
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
/// 下 `nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/*.dialect.xml`
/// （18 生产 + geo-support/window-expr-support mixin；类型映射 = 逐文件
/// `<sqlDataTypes>` 线性 x:extends 合并，`SqlDataTypeMapping.stdToNativeSqlType`
/// 首个 allowPrecision 命中位）+ `nop-compat/runner/dialect_matrix_data.mbt`
/// （WI1 21 条裁决单 carrier，本文件以**本地能力输入参数**形态派生——零
/// nop-compat/runner 运行期依赖，方言名词汇与 `wi2-ddl-face:<name>` carrier
/// 词表一一对应，一致性由 dialect_wbtest.mbt 守卫测试对账）。
///
/// INV-DD1（词汇冻结）：方言名封闭 21 名集（13 real-db + default-base +
/// es special-store + oracle-reverse + 5 capability-mixin）；未知名响亮
/// EUnsupportedOp，绝不猜测能力。
/// INV-DD2（es/mixin/reverse 非 DDL face）：`kind != real-db|default-base` 的
/// 条目 `require_ddl_face` 响亮——es=out-of-ddl-scope（WI1 carrier 词表）、
/// mixin 仅能力输入、oracle-reverse 为逆向 helper，三者绝不渲染 DDL。
/// INV-DD3（无猜测发射）：能力位外/映射外的类型与 SQL 形态响亮
/// EUnsupportedOp（INV-D2 同构）：sequence 模板未登记方言、identity 子句未
/// 覆盖方言、方言类型映射外 std 类型一律响亮。
/// INV-DD4（纯能力输入）：本 struct 无 I/O、无 runner import；调用方按 WI1
/// 矩阵数据派生或直接点名构造。

///|
/// 方言能力输入参数（WI1 矩阵能力位的本地投影；字段全只读）
pub(all) struct DdlDialect {
  /// wi2-ddl-face 词表名（21 名封闭集）
  name : String
  /// real-db | default-base | capability-mixin | special-store | reverse-helper
  kind : String
  /// keywordQuote 投影（mysql 族反引号；default 基座双引号）
  quote_open : String
  quote_close : String
  /// IDialect.isSupportSequence 位（WI1 capabilityBits 逐字）
  support_sequence : Bool
  /// 序列 DDL 模板登记位（`.dialect.xml <sqls>` createSequence/dropSequence/
  /// sequenceNextVal 三位全登记者 true；未登记=响亮，含 duckdb 位真模板缺）
  sequence_template : Bool
  /// ddl_{dialect}.xlib AutoIncrementClause 覆盖投影（""=方言未覆盖，响亮）
  identity_clause : String
  /// AddColumn oracle 括号形态（`alter table t add (col ...)`）
  add_column_parens : Bool
  /// DROP INDEX 名称独解（h2/pg/oracle/mssql 覆盖；基座=mysql ON TABLE 形态）
  drop_index_name_only : Bool
  /// geo-support 组合位（GEOMETRY std 类型可发射）
  geo_supported : Bool
}

///|
/// 21 名封闭词表（字典序；与 WI1 `dialect_matrix_data.mbt` entries 一一对应）
pub fn ddl_dialect_names() -> Array[String] {
  [
    "db2", "default", "dm", "duckdb", "es", "geo-support", "h2", "h2gis", "mariadb",
    "mssql", "mysql", "mysql5.7", "oracle", "oracle-reverse", "postgis", "postgresql",
    "tdengine", "test-interval-literal", "test-nulls-features", "test-window-features",
    "window-expr-support",
  ]
}

///|
/// 方言注册表（INV-DD1）：21 名 → 能力输入参数。字段值逐字取自 pin 下
/// `.dialect.xml`（keywordQuote/features/supportSequence）与 `ddl_*.xlib`
/// 标签覆盖（AutoIncrementClause/AddColumn/DropIndex）；mixin/es/reverse
/// 条目仅作词汇+种类守卫面，不参与 DDL 发射（INV-DD2）。
pub fn ddl_dialect(name : String) -> DdlDialect raise @mdl.OrmModelError {
  let no_geo = false
  match name {
    "db2" =>
      // db2.dialect.xml：无 keywordQuote（default 基座 `"`）、supportSequence=false、
      // 无 sqlDataTypes/序列模板（default-base 最小投影，响亮扩展位）
      {
        name: "db2",
        kind: "real-db",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: false,
        sequence_template: false,
        identity_clause: "",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: no_geo,
      }
    "default" =>
      // default.dialect.xml：基座（default-base:default carrier；其余方言经
      // x:extends 继承本文件的 dropTable/keywordQuote 缺省）
      {
        name: "default",
        kind: "default-base",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: false,
        sequence_template: false,
        identity_clause: "",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: no_geo,
      }
    "dm" =>
      // dm.dialect.xml：supportSequence=true 但无 <sqls> 序列模板 → 模板缺响亮
      {
        name: "dm",
        kind: "real-db",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: true,
        sequence_template: false,
        identity_clause: "",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: true,
      }
    "duckdb" =>
      // duckdb.dialect.xml：keywordQuote="、supportSequence=true 但无序列模板
      // （ddl_duckdb.xlib 无 AutoIncrementClause 覆盖 → identity 响亮）
      {
        name: "duckdb",
        kind: "real-db",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: true,
        sequence_template: false,
        identity_clause: "",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: true,
      }
    "es" =>
      // es special-store：out-of-ddl-scope:es carrier（WI1 词表；INV-DD2）
      {
        name: "es",
        kind: "special-store",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: false,
        sequence_template: false,
        identity_clause: "",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: no_geo,
      }
    "geo-support" =>
      // capability-mixin（mixin-ref:geo-support；postgis=postgresql+本位、
      // h2gis=h2+本位、mysql 族经 x:extends 组合——组合结果已落 real-db 行）
      {
        name: "geo-support",
        kind: "capability-mixin",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: false,
        sequence_template: false,
        identity_clause: "",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: true,
      }
    "h2" =>
      // h2.dialect.xml + ddl_h2.xlib：AUTO_INCREMENT 子句、DROP INDEX 名称独解、
      // 序列模板、GEOMETRY（geo-support 组合位）
      {
        name: "h2",
        kind: "real-db",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: true,
        sequence_template: true,
        identity_clause: " AUTO_INCREMENT",
        add_column_parens: false,
        drop_index_name_only: true,
        geo_supported: true,
      }
    "h2gis" =>
      // h2gis.dialect.xml extends h2.dialect.xml + geo-support（ddl_h2gis.xlib
      // extends ddl_h2.xlib 空覆盖 → 全位继承 h2）
      {
        name: "h2gis",
        kind: "real-db",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: true,
        sequence_template: true,
        identity_clause: " AUTO_INCREMENT",
        add_column_parens: false,
        drop_index_name_only: true,
        geo_supported: true,
      }
    "mariadb" =>
      // mariadb.dialect.xml extends default,geo-support,window-expr-support +
      // 自有 VARCHAR(65532)/TEXT merge；ddl_mariadb.xlib AUTO_INCREMENT；
      // supportSequence=true + 序列模板
      {
        name: "mariadb",
        kind: "real-db",
        quote_open: "`",
        quote_close: "`",
        support_sequence: true,
        sequence_template: true,
        identity_clause: " AUTO_INCREMENT",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: true,
      }
    "mssql" =>
      // mssql.dialect.xml：keywordQuote="、supportDdlTransaction=true；
      // ddl_mssql.xlib IDENTITY(1,1) + DROP INDEX 名称独解；序列模板
      {
        name: "mssql",
        kind: "real-db",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: true,
        sequence_template: true,
        identity_clause: " IDENTITY(1,1)",
        add_column_parens: false,
        drop_index_name_only: true,
        geo_supported: no_geo,
      }
    "mysql" =>
      // mysql.dialect.xml：keywordQuote=`、supportSequence=false（自增=identity
      // 子句面）；ddl_mysql.xlib AUTO_INCREMENT；DROP INDEX 基座 ON TABLE 形态
      {
        name: "mysql",
        kind: "real-db",
        quote_open: "`",
        quote_close: "`",
        support_sequence: false,
        sequence_template: false,
        identity_clause: " AUTO_INCREMENT",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: true,
      }
    "mysql5.7" =>
      // mysql5.7.dialect.xml extends mysql.dialect.xml（ddl_mysql5.7.xlib 同构
      // extends ddl_mysql.xlib）：DDL 面与 mysql 全同（双登记差异在 lateral/
      // ddlTxn/窗口函数位，非 DDL 发射位）
      {
        name: "mysql5.7",
        kind: "real-db",
        quote_open: "`",
        quote_close: "`",
        support_sequence: false,
        sequence_template: false,
        identity_clause: " AUTO_INCREMENT",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: true,
      }
    "oracle" =>
      // oracle.dialect.xml：keywordQuote="、supportSequence=true + 序列模板
      // （nextval = SELECT n.NEXTVAL FROM DUAL）；ddl_oracle.xlib：12c+
      // IDENTITY 子句、AddColumn 括号形态、DROP INDEX 名称独解
      {
        name: "oracle",
        kind: "real-db",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: true,
        sequence_template: true,
        identity_clause: " GENERATED BY DEFAULT AS IDENTITY",
        add_column_parens: true,
        drop_index_name_only: true,
        geo_supported: no_geo,
      }
    "oracle-reverse" =>
      // reverse-helper:oracle-reverse（WI1 词表；逆向 helper 非 DDL face，INV-DD2）
      {
        name: "oracle-reverse",
        kind: "reverse-helper",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: true,
        sequence_template: false,
        identity_clause: "",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: no_geo,
      }
    "postgis" =>
      // postgis.dialect.xml extends postgresql.dialect.xml + geo-support（显式
      // GEOMETRY 覆盖）；DDL 模板沿用 ddl_postgresql.xlib（canonical 9 文件族）
      {
        name: "postgis",
        kind: "real-db",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: true,
        sequence_template: true,
        identity_clause: " GENERATED BY DEFAULT AS IDENTITY",
        add_column_parens: false,
        drop_index_name_only: true,
        geo_supported: true,
      }
    "postgresql" =>
      // postgresql.dialect.xml：keywordQuote="、序列模板（nextval=nextval('n')）；
      // ddl_postgresql.xlib：标准 identity 子句 + DROP INDEX 名称独解；
      // 类型映射无 GEOMETRY（geo 归 postgis 显式覆盖——postgresql 行响亮）
      {
        name: "postgresql",
        kind: "real-db",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: true,
        sequence_template: true,
        identity_clause: " GENERATED BY DEFAULT AS IDENTITY",
        add_column_parens: false,
        drop_index_name_only: true,
        geo_supported: no_geo,
      }
    "tdengine" =>
      // tdengine.dialect.xml：supportSequence=false、无序列模板；自有类型映射
      // （BOOLEAN→BOOL 等）
      {
        name: "tdengine",
        kind: "real-db",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: false,
        sequence_template: false,
        identity_clause: "",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: no_geo,
      }
    "test-interval-literal" | "test-nulls-features" | "test-window-features" =>
      // 测试 capability-mixin 三件（mixin-ref:<name>；nop-orm-eql test resources，
      // WI1 双路径 pin；INV-DD2）
      {
        name,
        kind: "capability-mixin",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: true,
        sequence_template: false,
        identity_clause: "",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: no_geo,
      }
    "window-expr-support" =>
      // 生产 capability-mixin（mixin-ref:window-expr-support；INV-DD2）
      {
        name: "window-expr-support",
        kind: "capability-mixin",
        quote_open: "\"",
        quote_close: "\"",
        support_sequence: true,
        sequence_template: false,
        identity_clause: "",
        add_column_parens: false,
        drop_index_name_only: false,
        geo_supported: no_geo,
      }
    _ =>
      raise @mdl.OrmModelError::unsupported(
        "unknown dialect name \{name} (wi2-ddl-face closed 21-name vocabulary)",
      )
  }
}

///|
/// DDL face 守卫（INV-DD2）：es/mixin/oracle-reverse 绝不渲染 DDL
pub fn DdlDialect::require_ddl_face(
  self : DdlDialect,
) -> Unit raise @mdl.OrmModelError {
  if self.kind != "real-db" && self.kind != "default-base" {
    raise @mdl.OrmModelError::unsupported(
      "dialect \{self.name} kind=\{self.kind} is not a ddl face",
    )
  }
}

///|
/// 标识符引用（keywordQuote 投影；@eql.Dialect::quote_ident 两方言位同构）
pub fn DdlDialect::quote_ident(self : DdlDialect, name : String) -> String {
  "\{self.quote_open}\{name}\{self.quote_close}"
}

///|
/// 既有两方言桥（MySql→mysql、Postgres→postgresql；carrier 词表对齐）
pub fn DdlDialect::from_eql(
  dialect : @eql.Dialect,
) -> DdlDialect raise @mdl.OrmModelError {
  match dialect {
    MySql => ddl_dialect("mysql")
    Postgres => ddl_dialect("postgresql")
  }
}

///|
/// CREATE SEQUENCE（IDialect.getCreateSequenceSql 投影；模板未登记方言响亮
/// ——INV-DD3；mysql 位假/duckdb 位真模板缺均响亮，绝不猜测）
pub fn DdlDialect::create_sequence_sql(
  self : DdlDialect,
  sequence_name : String,
  initial_value : Int64,
  increment_size : Int64,
) -> String raise @mdl.OrmModelError {
  if !self.sequence_template {
    raise @mdl.OrmModelError::unsupported(
      "no sequence template for dialect \{self.name}",
    )
  }
  "CREATE SEQUENCE \{self.quote_ident(sequence_name)} START WITH \{initial_value} INCREMENT BY \{increment_size}"
}

///|
/// DROP SEQUENCE（IDialect.getDropSequenceSql 投影）
pub fn DdlDialect::drop_sequence_sql(
  self : DdlDialect,
  sequence_name : String,
) -> String raise @mdl.OrmModelError {
  if !self.sequence_template {
    raise @mdl.OrmModelError::unsupported(
      "no sequence template for dialect \{self.name}",
    )
  }
  "DROP SEQUENCE \{self.quote_ident(sequence_name)}"
}

///|
/// 序列取值（IDialect.getSequenceNextValSql 投影；逐方言模板逐字）
pub fn DdlDialect::sequence_nextval_sql(
  self : DdlDialect,
  sequence_name : String,
) -> String raise @mdl.OrmModelError {
  if !self.sequence_template {
    raise @mdl.OrmModelError::unsupported(
      "no sequence template for dialect \{self.name}",
    )
  }
  match self.name {
    "oracle" => "SELECT \{sequence_name}.NEXTVAL FROM DUAL"
    "postgresql" | "postgis" => "SELECT NEXTVAL('\{sequence_name}')"
    _ => "SELECT NEXT VALUE FOR \{sequence_name}"
  }
}

///|
/// 自增列定义（ddl_{dialect}.xlib AutoIncrementClause 投影；仅显式调用：
/// 模型列无 autoIncrement 位（WI2 边界），方言未覆盖=响亮，绝不猜测）
pub fn DdlDialect::identity_column_def(
  self : DdlDialect,
  col : @mdl.OrmColumnModel,
) -> String raise @mdl.OrmModelError {
  if self.identity_clause == "" {
    raise @mdl.OrmModelError::unsupported(
      "no auto-increment clause for dialect \{self.name}",
    )
  }
  if !(col.std_sql_type == "INTEGER" || col.std_sql_type == "BIGINT") {
    raise @mdl.OrmModelError::unsupported(
      "auto-increment requires INTEGER/BIGINT column, got \{col.std_sql_type}",
    )
  }
  "\{self.quote_ident(col.name)} \{self.native_type(col)}\{self.identity_clause}"
}

///|
/// 类型映射（`<sqlDataTypes>` 线性 x:extends 合并投影；INV-DD3：映射外响亮）。
/// 规范化投影约定（README 降级表登记）：同名多条目按 allowPrecision 命中序
/// 投影为单条；DATETIME→TIMESTAMP 规范化（基座 std family 一致）。
pub fn DdlDialect::native_type(
  self : DdlDialect,
  col : @mdl.OrmColumnModel,
) -> String raise @mdl.OrmModelError {
  let sql = col.std_sql_type
  let text : String = match self.name {
    "mysql" | "mysql5.7" | "mariadb" =>
      // mysql.dialect.xml sqlDataTypes（mysql5.7/mariadb 经 x:extends 继承；
      // mariadb 仅 VARCHAR(65532)/TEXT merge 位）
      match sql {
        "BOOLEAN" => "BOOLEAN"
        "TINYINT" => "TINYINT"
        "SMALLINT" => "SMALLINT"
        "INTEGER" => "INT"
        "BIGINT" => "BIGINT"
        "DECIMAL" | "NUMERIC" => decimal_text("DECIMAL", col)
        "FLOAT" => "FLOAT"
        "REAL" => "REAL"
        "DOUBLE" => "DOUBLE"
        "DATE" => "DATE"
        "TIME" => "TIME"
        "DATETIME" => "DATETIME"
        "TIMESTAMP" => "TIMESTAMP"
        "CHAR" => "CHAR\{precision_suffix(col)}"
        "VARCHAR" => "VARCHAR\{precision_suffix(col)}"
        "BINARY" | "VARBINARY" => "VARBINARY\{precision_suffix(col)}"
        "JSON" => "JSON"
        "CLOB" => "LONGTEXT"
        "BLOB" => "LONGBLOB"
        "GEOMETRY" if self.geo_supported => "GEOMETRY"
        "UUID" => "CHAR(36)"
        _ => unsupported_type(sql)
      }
    "postgresql" | "postgis" =>
      // postgresql.dialect.xml sqlDataTypes（postgis 显式 GEOMETRY 覆盖）
      match sql {
        "BOOLEAN" => "BOOLEAN"
        "TINYINT" => "SMALLINT"
        "SMALLINT" => "SMALLINT"
        "INTEGER" => "INTEGER"
        "BIGINT" => "INT8"
        "DECIMAL" | "NUMERIC" => decimal_text("NUMERIC", col)
        "FLOAT" | "DOUBLE" => "FLOAT8"
        "REAL" => "FLOAT4"
        "DATE" => "DATE"
        "TIME" => "TIME"
        "DATETIME" | "TIMESTAMP" => "TIMESTAMP"
        "CHAR" => "CHAR\{precision_suffix(col)}"
        "VARCHAR" => "VARCHAR\{precision_suffix(col)}"
        "VARBINARY" | "BLOB" => "BYTEA"
        "JSON" => "JSON"
        "CLOB" => "TEXT"
        "UUID" => "UUID"
        "GEOMETRY" if self.geo_supported => "GEOMETRY"
        _ => unsupported_type(sql)
      }
    "oracle" =>
      // oracle.dialect.xml sqlDataTypes（VARCHAR2/NUMBER/BINARY_FLOAT 家族；
      // TIMESTAMP WITH LOCAL TIME ZONE 时区位）
      match sql {
        "BOOLEAN" => "BOOLEAN"
        "TINYINT" | "SMALLINT" | "INTEGER" | "BIGINT" => sql
        "DECIMAL" | "NUMERIC" => decimal_text("NUMBER", col)
        "FLOAT" => "BINARY_FLOAT"
        "DOUBLE" => "BINARY_DOUBLE"
        "REAL" => "BINARY_FLOAT"
        "DATE" => "DATE"
        "TIME" => unsupported_type(sql)
        "DATETIME" | "TIMESTAMP" => "TIMESTAMP"
        "TIMESTAMP_WITH_LOCAL_TIME_ZONE" => "TIMESTAMP WITH LOCAL TIME ZONE"
        "CHAR" => "CHAR\{precision_suffix(col)}"
        "VARCHAR" => "VARCHAR2\{precision_suffix(col)}"
        "VARBINARY" => "RAW\{precision_suffix(col)}"
        "JSON" => "JSON"
        "CLOB" => "CLOB"
        "BLOB" => "BLOB"
        _ => unsupported_type(sql)
      }
    "h2" | "h2gis" =>
      // h2.dialect.xml sqlDataTypes（h2gis 经 x:extends 继承；GEOMETRY 经
      // geo-support 组合位）
      match sql {
        "BOOLEAN" => "BOOLEAN"
        "TINYINT" => "TINYINT"
        "SMALLINT" => "SMALLINT"
        "INTEGER" => "INTEGER"
        "BIGINT" => "BIGINT"
        "DECIMAL" | "NUMERIC" => decimal_text("NUMERIC", col)
        "FLOAT" | "REAL" => "REAL"
        "DOUBLE" => "DOUBLE PRECISION"
        "DATE" => "DATE"
        "TIME" => "TIME"
        "DATETIME" | "TIMESTAMP" => "TIMESTAMP"
        "CHAR" => "CHAR\{precision_suffix(col)}"
        "VARCHAR" => "VARCHAR\{precision_suffix(col)}"
        "VARBINARY" => "VARBINARY\{precision_suffix(col)}"
        "JSON" => "JSON"
        "CLOB" => "CLOB"
        "BLOB" => "BLOB"
        "UUID" => "UUID"
        "GEOMETRY" if self.geo_supported => "GEOMETRY"
        _ => unsupported_type(sql)
      }
    "mssql" =>
      // mssql.dialect.xml sqlDataTypes（BIT/DATETIME2/IDENTITY 家族）
      match sql {
        "BOOLEAN" => "BIT"
        "TINYINT" => "TINYINT"
        "SMALLINT" => "SMALLINT"
        "INTEGER" => "INTEGER"
        "BIGINT" => "BIGINT"
        "DECIMAL" | "NUMERIC" => decimal_text("DECIMAL", col)
        "FLOAT" | "DOUBLE" => "FLOAT"
        "REAL" => "REAL"
        "DATE" => "DATE"
        "TIME" => unsupported_type(sql)
        "DATETIME" | "TIMESTAMP" => "DATETIME2"
        "CHAR" => "CHAR\{precision_suffix(col)}"
        "VARCHAR" => "VARCHAR\{precision_suffix(col)}"
        "VARBINARY" => "VARBINARY\{precision_suffix(col)}"
        "JSON" => "JSON"
        "CLOB" => "CLOB"
        "BLOB" => "VARBINARY(MAX)"
        "UUID" => "UUID"
        _ => unsupported_type(sql)
      }
    "duckdb" =>
      // duckdb.dialect.xml sqlDataTypes（TIMESTAMP WITH TIME ZONE 时区位）
      match sql {
        "BOOLEAN" => "BOOLEAN"
        "TINYINT" => "TINYINT"
        "SMALLINT" => "SMALLINT"
        "INTEGER" => "INTEGER"
        "BIGINT" => "BIGINT"
        "DECIMAL" | "NUMERIC" => decimal_text("DECIMAL", col)
        "FLOAT" | "REAL" => "FLOAT"
        "DOUBLE" => "DOUBLE"
        "DATE" => "DATE"
        "TIME" => "TIME"
        "DATETIME" | "TIMESTAMP" => "TIMESTAMP"
        "TIMESTAMP_WITH_LOCAL_TIME_ZONE" => "TIMESTAMP WITH TIME ZONE"
        "CHAR" | "VARCHAR" => "VARCHAR\{precision_suffix(col)}"
        "VARBINARY" | "BLOB" => "BLOB"
        "JSON" => "JSON"
        "UUID" => "UUID"
        "GEOMETRY" if self.geo_supported => "GEOMETRY"
        _ => unsupported_type(sql)
      }
    "dm" =>
      // dm.dialect.xml sqlDataTypes（NUMBER/RAW/BFILE 家族 + GEOMETRY/JSON）
      match sql {
        "BOOLEAN" => "BOOLEAN"
        "TINYINT" => "TINYINT"
        "SMALLINT" => "SMALLINT"
        "INTEGER" => "INTEGER"
        "BIGINT" => "BIGINT"
        "DECIMAL" | "NUMERIC" => decimal_text("NUMBER", col)
        "FLOAT" => "FLOAT"
        "REAL" => "REAL"
        "DOUBLE" => "DOUBLE"
        "DATE" => "DATE"
        "TIME" => "TIME"
        "DATETIME" | "TIMESTAMP" => "TIMESTAMP"
        "CHAR" => "CHAR\{precision_suffix(col)}"
        "VARCHAR" => "VARCHAR\{precision_suffix(col)}"
        "VARBINARY" => "VARBINARY\{precision_suffix(col)}"
        "JSON" => "JSON"
        "CLOB" => "CLOB"
        "BLOB" => "BLOB"
        "GEOMETRY" if self.geo_supported => "GEOMETRY"
        _ => unsupported_type(sql)
      }
    "tdengine" =>
      // tdengine.dialect.xml sqlDataTypes（BOOL/INT/BINARY 家族）
      match sql {
        "BOOLEAN" => "BOOL"
        "TINYINT" => "TINYINT"
        "SMALLINT" => "SMALLINT"
        "INTEGER" => "INT"
        "BIGINT" => "BIGINT"
        "DECIMAL" | "NUMERIC" => decimal_text("DECIMAL", col)
        "FLOAT" => "FLOAT"
        "REAL" => "FLOAT"
        "DOUBLE" => "DOUBLE"
        "DATE" => "DATE"
        "DATETIME" | "TIMESTAMP" => "TIMESTAMP"
        "VARCHAR" => "VARCHAR\{precision_suffix(col)}"
        "VARBINARY" => "BINARY\{precision_suffix(col)}"
        "JSON" => "JSON"
        _ => unsupported_type(sql)
      }
    "db2" | "default" =>
      // default-base 最小投影：db2/default 无自有 sqlDataTypes（运行期 Java 侧
      // 装配面不在本投影域）；基座封闭最小集，映射外响亮（INV-DD3 fail-closed）
      match sql {
        "BOOLEAN" => "BOOLEAN"
        "TINYINT" => "SMALLINT"
        "SMALLINT" => "SMALLINT"
        "INTEGER" => "INTEGER"
        "BIGINT" => "BIGINT"
        "DECIMAL" | "NUMERIC" => decimal_text("DECIMAL", col)
        "FLOAT" | "REAL" | "DOUBLE" => "DOUBLE"
        "DATE" => "DATE"
        "TIME" => "TIME"
        "DATETIME" | "TIMESTAMP" => "TIMESTAMP"
        "CHAR" => "CHAR\{precision_suffix(col)}"
        "VARCHAR" => "VARCHAR\{precision_suffix(col)}"
        "VARBINARY" => "VARBINARY\{precision_suffix(col)}"
        "CLOB" => "CLOB"
        "BLOB" => "BLOB"
        _ => unsupported_type(sql)
      }
    _ =>
      // es/mixin/reverse：native_type 不可达（require_ddl_face 前置），纵深响亮
      unsupported_type(sql)
  }
  text
}
