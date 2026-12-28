/// sqlgen/：DuckDB SQL 文本生成（上游锚定 5 形子集 + roadmap 综合构建器面）。
/// 上游锚（path@pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2，ISS-0045）：
///   /Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-duckdb/src/main/java/io/nop/duckdb/
///     DuckDbFiles.java：escapePath(:222-224)、quoteIdentifier(:226-228)、copyTo 信封、
///       countRows 形、readExternal 参照形、tableExists information_schema.tables(:37)
///     DuckDbSqlTaskStep.java：materialize 的 CTAS 信封
/// INV-S1：上游锚定子集逐字对齐上游字符串形状（引号/括号/空格一律按上游拼接，
///   见 `quote_identifier` / `escape_path` / `ctas_envelope` / `copy_envelope` /
///   `select_count` / `read_csv_auto_reference` / `read_parquet_reference`）。
/// INV-S2：SELECT/WHERE/ORDER BY/LIMIT/聚合表达式构建器与占位符绑定 = roadmap WI3 行
///   综合面（上游无对应实现），非上游投影，不得统称上游对齐。
/// INV-S3：纯文本生成零 IO；SQL 执行本体归宿主 DuckDB 引擎（duckdb_jdbc）。

///|
/// COPY 信封 CSV 格式段（上游 copyTo 调用点逐字：writeCsv 传 "FORMAT CSV, HEADER"）。
pub const FORMAT_CSV_HEADER : String = "FORMAT CSV, HEADER"

///|
/// COPY 信封 Parquet 格式段（上游 copyTo 调用点逐字：writeParquet 传 "FORMAT PARQUET"）。
pub const FORMAT_PARQUET : String = "FORMAT PARQUET"

///|
/// 上游表存在性检查基准表（DuckDbFiles.TABLE_EXISTS_TABLE 逐字）。
pub const TABLE_EXISTS_TABLE : String = "information_schema.tables"

///|
/// 字符翻倍（内部辅助）：把 s 中每个出现 c 的位置替换为 c c（StringBuilder 实现——
/// 本工具链 String::replace 对模式相邻的翻倍替换有错位缺陷，已实测复核）。
fn double_char(s : String, c : Char) -> String {
  let sb = StringBuilder()
  for ch in s {
    if ch == c {
      sb.write_char(c)
    }
    sb.write_char(ch)
  }
  sb.to_string()
}

///|
/// 上游锚定：路径/字符串字面量单引号转义（DuckDbFiles.escapePath 逐字：单引号翻倍）。
pub fn escape_path(path : String) -> String {
  double_char(path, '\'')
}

///|
/// 上游锚定：SQL 标识符双引号引用（DuckDbFiles.quoteIdentifier 逐字：内嵌双引号翻倍）。
pub fn quote_identifier(name : String) -> String {
  "\"" + double_char(name, '"') + "\""
}

///|
/// 上游锚定：CTAS 信封（DuckDbSqlTaskStep.materialize 逐字形：
/// `CREATE TABLE <q> AS (<sql>)`）。
pub fn ctas_envelope(table : String, sql : String) -> String {
  "CREATE TABLE " + quote_identifier(table) + " AS (" + sql + ")"
}

///|
/// 上游锚定：COPY 导出信封（DuckDbFiles.copyTo 逐字形：
/// `COPY (<sql>) TO '<escaped>' (<format>)`）。
pub fn copy_envelope(sql : String, path : String, format : String) -> String {
  "COPY (" + sql + ") TO '" + escape_path(path) + "' (" + format + ")"
}

///|
/// 上游锚定：行数查询形（DuckDbFiles.countRows 逐字：`SELECT count(*) FROM <q>`）。
pub fn select_count(table : String) -> String {
  "SELECT count(*) FROM " + quote_identifier(table)
}

///|
/// 上游锚定：CSV 外表参照形（DuckDbFiles.readExternal 逐字，read_csv_auto 分支——
/// header=true 是 read_csv_auto 专有参数；`CREATE TABLE <q> AS SELECT * FROM
/// read_csv_auto('<escaped>', header=true)`）。
pub fn read_csv_auto_reference(table : String, path : String) -> String {
  "CREATE TABLE " +
  quote_identifier(table) +
  " AS SELECT * FROM read_csv_auto('" +
  escape_path(path) +
  "', header=true)"
}

///|
/// 上游锚定：Parquet 外表参照形（DuckDbFiles.readExternal 逐字，read_parquet 分支——
/// read_parquet 拒绝 header 参数；`CREATE TABLE <q> AS SELECT * FROM
/// read_parquet('<escaped>')`）。注意：语句组装面属本包；Parquet 数据读取本体
/// 归宿主引擎（评审 REQUIRED ① 显式降级裁决）。
pub fn read_parquet_reference(table : String, path : String) -> String {
  "CREATE TABLE " +
  quote_identifier(table) +
  " AS SELECT * FROM read_parquet('" +
  escape_path(path) +
  "')"
}

///|
/// sqlgen 有限错误枚举（综合面；CodecError 同族风格）。
pub(all) enum DuckDbError {
  /// 空标识符：构建器面拒绝空表名/列名（上游逐字面无此检查，仅构建器面生效）
  EEmptyIdentifier
  /// 不安全标识符：含控制字符（<0x20 或 0x7F），构建器面拒绝；逐字引用面不检查
  EUnsafeIdentifier(String)
  /// 未归类输入错误（携带说明文本；兜底）
  EUnknown(String)
}

///|
/// 错误消息（英文，NopDuckDbErrors 新模块族惯例）。
pub fn DuckDbError::message(self : DuckDbError) -> String {
  match self {
    EEmptyIdentifier => "identifier must not be empty"
    EUnsafeIdentifier(name) =>
      "identifier contains control characters: \"" + name + "\""
    EUnknown(reason) => reason
  }
}

///|
/// 构建器面校验引用：空名/控制字符拒绝（EEmptyIdentifier/EUnsafeIdentifier），
/// 通过后走上游逐字 quote_identifier。注入安全=双引号翻倍（上游同法）。
pub fn quote_identifier_checked(name : String) -> Result[String, DuckDbError] {
  if name.length() == 0 {
    return Err(EEmptyIdentifier)
  }
  for ch in name {
    let code = ch.to_int()
    if code < 32 || code == 127 {
      return Err(EUnsafeIdentifier(name))
    }
  }
  Ok(quote_identifier(name))
}

///|
/// SQL 字面量值（综合面；类型闭合集：null/bool/int/float/text）。
pub(all) enum SqlValue {
  SNull
  SBool(Bool)
  SInt(Int64)
  SFloat(Double)
  SText(String)
}

///|
/// SQL 字面量渲染（综合面）：null→NULL；bool→TRUE/FALSE；int→十进制；
/// float→十进制表示；text→单引号包裹 + 单引号翻倍（上游 escape_path 同法）。
pub fn sql_literal(value : SqlValue) -> String {
  match value {
    SNull => "NULL"
    SBool(b) => if b { "TRUE" } else { "FALSE" }
    SInt(i) => i.to_string()
    SFloat(d) => d.to_string()
    SText(s) => "'" + double_char(s, '\'') + "'"
  }
}

///|
/// 占位符绑定（综合面）：按出现顺序把 SQL 文本中的每个 `?` 替换为字面量渲染值；
/// 占位符多于参数时剩余 `?` 原样保留（调用方可再传引擎侧参数）。
pub fn bind_placeholders(sql : String, params : FixedArray[SqlValue]) -> String {
  let sb = StringBuilder()
  let mut param_index = 0
  for ch in sql {
    if ch == '?' && param_index < params.length() {
      sb.write_string(sql_literal(params[param_index]))
      param_index = param_index + 1
    } else {
      sb.write_char(ch)
    }
  }
  sb.to_string()
}

///|
/// SELECT 构建器（综合面，INV-S2）：columns/from/where/order_by/limit 最小面。
/// WHERE 条件为调用方提供的 SQL 片段（本包不解析条件表达式）；
/// 标识符（表名/列名）一律经 quote_identifier_checked 校验引用。
pub(all) struct SelectBuilder {
  mut columns : Array[String]
  table : String
  mut wheres : Array[String]
  mut orders : Array[(String, Bool)]
  mut limit_opt : Int32?
}

///|
/// 新建 SELECT 构建器（表名必填，列默认 *）。
pub fn SelectBuilder::new(table : String) -> SelectBuilder {
  { columns: [], table, wheres: [], orders: [], limit_opt: None, }
}

///|
/// 设置投影列（整组替换；空数组 = *）。
pub fn SelectBuilder::columns(
  self : SelectBuilder,
  cols : Array[String],
) -> SelectBuilder {
  self.columns = cols
  self
}

///|
/// 追加 WHERE 条件（多条件按追加顺序 AND 连接）。
pub fn SelectBuilder::where_(
  self : SelectBuilder,
  cond : String,
) -> SelectBuilder {
  self.wheres.push(cond)
  self
}

///|
/// 追加 ORDER BY 键（ascending=false 渲染 DESC；多键按追加顺序）。
pub fn SelectBuilder::order_by(
  self : SelectBuilder,
  col : String,
  ascending : Bool,
) -> SelectBuilder {
  self.orders.push((col, ascending))
  self
}

///|
/// 设置 LIMIT 行数。
pub fn SelectBuilder::set_limit(
  self : SelectBuilder,
  n : Int32,
) -> SelectBuilder {
  self.limit_opt = Some(n)
  self
}

///|
/// 生成 SELECT 文本。形（综合面）：`SELECT <cols> FROM <qtable>` [+ ` WHERE c1 AND c2`]
/// [+ ` ORDER BY col ASC|DESC, ...`] [+ ` LIMIT n`]；列/表名经 checked 引用。
pub fn SelectBuilder::build(
  self : SelectBuilder,
) -> Result[String, DuckDbError] {
  let qtable = match quote_identifier_checked(self.table) {
    Ok(q) => q
    Err(e) => return Err(e)
  }
  let sb = StringBuilder()
  sb.write_string("SELECT ")
  if self.columns.length() == 0 {
    sb.write_string("*")
  } else {
    for i, col in self.columns {
      if i > 0 {
        sb.write_string(", ")
      }
      match quote_identifier_checked(col) {
        Ok(q) => sb.write_string(q)
        Err(e) => return Err(e)
      }
    }
  }
  sb.write_string(" FROM ")
  sb.write_string(qtable)
  if self.wheres.length() > 0 {
    sb.write_string(" WHERE ")
    for i, cond in self.wheres {
      if i > 0 {
        sb.write_string(" AND ")
      }
      sb.write_string(cond)
    }
  }
  if self.orders.length() > 0 {
    sb.write_string(" ORDER BY ")
    for i, (col, ascending) in self.orders {
      if i > 0 {
        sb.write_string(", ")
      }
      match quote_identifier_checked(col) {
        Ok(q) => sb.write_string(q)
        Err(e) => return Err(e)
      }
      sb.write_string(if ascending { " ASC" } else { " DESC" })
    }
  }
  match self.limit_opt {
    Some(n) => {
      sb.write_string(" LIMIT ")
      sb.write_string(n.to_string())
    }
    None => ()
  }
  Ok(sb.to_string())
}

///|
/// 聚合表达式（综合面最小集）：`count(*)`。
pub fn agg_count_all() -> String {
  "count(*)"
}

///|
/// 聚合表达式（综合面）：`count(<q>)`。
pub fn agg_count(col : String) -> Result[String, DuckDbError] {
  match quote_identifier_checked(col) {
    Ok(q) => Ok("count(" + q + ")")
    Err(e) => Err(e)
  }
}

///|
/// 聚合表达式（综合面）：`sum(<q>)`。
pub fn agg_sum(col : String) -> Result[String, DuckDbError] {
  match quote_identifier_checked(col) {
    Ok(q) => Ok("sum(" + q + ")")
    Err(e) => Err(e)
  }
}

///|
/// 聚合表达式（综合面）：`avg(<q>)`。
pub fn agg_avg(col : String) -> Result[String, DuckDbError] {
  match quote_identifier_checked(col) {
    Ok(q) => Ok("avg(" + q + ")")
    Err(e) => Err(e)
  }
}

///|
/// 聚合表达式（综合面）：`min(<q>)`。
pub fn agg_min(col : String) -> Result[String, DuckDbError] {
  match quote_identifier_checked(col) {
    Ok(q) => Ok("min(" + q + ")")
    Err(e) => Err(e)
  }
}

///|
/// 聚合表达式（综合面）：`max(<q>)`。
pub fn agg_max(col : String) -> Result[String, DuckDbError] {
  match quote_identifier_checked(col) {
    Ok(q) => Ok("max(" + q + ")")
    Err(e) => Err(e)
  }
}

///|
/// information_schema 表存在性查询形（上游 DuckDbFiles.tableExists 逐字：
/// `SELECT count(*) FROM information_schema.tables WHERE table_name = '<escaped>'`）。
pub fn table_exists_query(table_name : String) -> String {
  "SELECT count(*) FROM " +
  TABLE_EXISTS_TABLE +
  " WHERE table_name = '" +
  escape_path(table_name) +
  "'"
}
