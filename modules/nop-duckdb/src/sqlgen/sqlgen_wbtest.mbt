/// sqlgen/ 测试：①上游 5 形逐字断言（按 DuckDbFiles.java/DuckDbSqlTaskStep.java
/// 源拼接形精确比较）；②综合构建器矩阵；③转义/注入面。

///|
/// 取 build() 结果字符串（测试辅助）。
fn unwrap_sql(r : Result[String, DuckDbError]) -> String raise {
  match r {
    Ok(s) => s
    Err(e) => fail("unexpected sqlgen error: " + e.message())
  }
}

///|
/// 数组转定长数组（测试辅助）。
fn fa(items : Array[SqlValue]) -> FixedArray[SqlValue] {
  let out : FixedArray[SqlValue] = FixedArray::make(items.length(), SNull)
  for i, v in items {
    out[i] = v
  }
  out
}

///|
test "upstream verbatim: quote_identifier / escape_path" {
  // DuckDbFiles.quoteIdentifier: '"' + tableName.replace("\"", "\"\"") + '"'
  assert_eq(quote_identifier("t"), "\"t\"")
  assert_eq(quote_identifier("a\"b"), "\"a\"\"b\"")
  assert_eq(quote_identifier("\"weird\""), "\"\"\"weird\"\"\"")
  // DuckDbFiles.escapePath: path.replace("'", "''")
  assert_eq(escape_path("p.csv"), "p.csv")
  assert_eq(escape_path("it's"), "it''s")
  assert_eq(escape_path("a'b'c"), "a''b''c")
}

///|
test "upstream verbatim: CTAS envelope (materialize shape)" {
  // "CREATE TABLE " + quoteIdentifier(resultTable) + " AS (" + sql + ")"
  assert_eq(ctas_envelope("t", "SELECT 1"), "CREATE TABLE \"t\" AS (SELECT 1)")
  assert_eq(
    ctas_envelope("ta\"ble", "SELECT * FROM x"),
    "CREATE TABLE \"ta\"\"ble\" AS (SELECT * FROM x)",
  )
}

///|
test "upstream verbatim: COPY envelope (copyTo shape)" {
  // "COPY (" + sql + ") TO '" + escapePath(filePath) + "' (" + format + ")"
  assert_eq(
    copy_envelope("SELECT 1", "/tmp/a.csv", FORMAT_CSV_HEADER),
    "COPY (SELECT 1) TO '/tmp/a.csv' (FORMAT CSV, HEADER)",
  )
  assert_eq(
    copy_envelope("SELECT 1", "/tmp/a.parquet", FORMAT_PARQUET),
    "COPY (SELECT 1) TO '/tmp/a.parquet' (FORMAT PARQUET)",
  )
  // 路径内单引号经 escapePath 翻倍
  assert_eq(
    copy_envelope("SELECT 1", "/tmp/it's.csv", FORMAT_CSV_HEADER),
    "COPY (SELECT 1) TO '/tmp/it''s.csv' (FORMAT CSV, HEADER)",
  )
}

///|
test "upstream verbatim: SELECT count(*) shape (countRows)" {
  // "SELECT count(*) FROM " + quoteIdentifier(tableName)
  assert_eq(select_count("t"), "SELECT count(*) FROM \"t\"")
}

///|
test "upstream verbatim: readExternal reference shapes" {
  // read_csv_auto 分支：readerFn + "('" + escapePath + "', header=true)"
  assert_eq(
    read_csv_auto_reference("t", "p.csv"),
    "CREATE TABLE \"t\" AS SELECT * FROM read_csv_auto('p.csv', header=true)",
  )
  // read_parquet 分支：read_parquet 拒绝 header 参数
  assert_eq(
    read_parquet_reference("t", "p.parquet"),
    "CREATE TABLE \"t\" AS SELECT * FROM read_parquet('p.parquet')",
  )
  // 路径单引号转义同样生效
  assert_eq(
    read_csv_auto_reference("t", "a'b.csv"),
    "CREATE TABLE \"t\" AS SELECT * FROM read_csv_auto('a''b.csv', header=true)",
  )
}

///|
test "upstream verbatim: tableExists shape" {
  // "SELECT count(*) FROM information_schema.tables WHERE table_name = '<escaped>'"
  assert_eq(
    table_exists_query("t"),
    "SELECT count(*) FROM information_schema.tables WHERE table_name = 't'",
  )
  assert_eq(
    table_exists_query("it's"),
    "SELECT count(*) FROM information_schema.tables WHERE table_name = 'it''s'",
  )
}

///|
test "builder matrix: select column/where/order/limit combinations" {
  // 仅 FROM（默认 *）
  assert_eq(unwrap_sql(SelectBuilder::new("t").build()), "SELECT * FROM \"t\"")
  // 列投影
  assert_eq(
    unwrap_sql(SelectBuilder::new("t").columns(["a", "b"]).build()),
    "SELECT \"a\", \"b\" FROM \"t\"",
  )
  // 单 WHERE
  assert_eq(
    unwrap_sql(SelectBuilder::new("t").where_("\"a\" > 1").build()),
    "SELECT * FROM \"t\" WHERE \"a\" > 1",
  )
  // 多 WHERE（AND 连接）+ 多 ORDER BY + LIMIT
  let sql = unwrap_sql(
    SelectBuilder::new("t")
    .columns(["a"])
    .where_("\"a\" > 1")
    .where_("\"b\" < 9")
    .order_by("a", true)
    .order_by("b", false)
    .set_limit(10)
    .build(),
  )
  assert_eq(
    sql, "SELECT \"a\" FROM \"t\" WHERE \"a\" > 1 AND \"b\" < 9 ORDER BY \"a\" ASC, \"b\" DESC LIMIT 10",
  )
}

///|
test "builder errors: empty / control-char identifiers" {
  match SelectBuilder::new("").build() {
    Err(EEmptyIdentifier) => assert_true(true)
    _ => assert_true(false)
  }
  let sb = StringBuilder()
  sb.write_char(Int32::unsafe_to_char(31))
  let ctrl = sb.to_string()
  match quote_identifier_checked("a" + ctrl + "b") {
    Err(EUnsafeIdentifier(_)) => assert_true(true)
    _ => assert_true(false)
  }
  match quote_identifier_checked("") {
    Err(EEmptyIdentifier) => assert_true(true)
    _ => assert_true(false)
  }
  // 合法标识符经 checked 面与逐字面一致
  match quote_identifier_checked("a\"b") {
    Ok(q) => assert_eq(q, quote_identifier("a\"b"))
    Err(_) => assert_true(false)
  }
}

///|
test "literal binding: placeholder params" {
  assert_eq(
    bind_placeholders(
      "SELECT * FROM t WHERE a = ? AND b = ? AND c = ? AND d = ? AND e = ?",
      fa([SText("it's"), SInt(42L), SFloat(1.5), SBool(true), SNull]),
    ),
    "SELECT * FROM t WHERE a = 'it''s' AND b = 42 AND c = 1.5 AND d = TRUE AND e = NULL",
  )
  // 占位符多于参数：剩余 ? 原样保留
  assert_eq(
    bind_placeholders("a = ? AND b = ?", fa([SInt(1L)])),
    "a = 1 AND b = ?",
  )
  // 无占位符原样透传
  assert_eq(bind_placeholders("SELECT 1", fa([])), "SELECT 1")
}

///|
test "escaping: injection-safe quoting" {
  // 标识符注入：双引号翻倍使其保持在引用标识符内部
  let hostile_ident = "x\"; DROP TABLE t; --"
  let q = quote_identifier(hostile_ident)
  assert_eq(q, "\"x\"\"; DROP TABLE t; --\"")
  // 字符串字面量注入：单引号翻倍
  let hostile_text = "a'; DROP TABLE t; --"
  assert_eq(sql_literal(SText(hostile_text)), "'a''; DROP TABLE t; --'")
  // COPY 路径注入同样翻倍
  assert_eq(
    copy_envelope("SELECT 1", "a'.csv); --", FORMAT_CSV_HEADER),
    "COPY (SELECT 1) TO 'a''.csv); --' (FORMAT CSV, HEADER)",
  )
}

///|
test "aggregate expressions: minimal face" {
  assert_eq(agg_count_all(), "count(*)")
  match agg_count("a") {
    Ok(s) => assert_eq(s, "count(\"a\")")
    Err(_) => assert_true(false)
  }
  match agg_sum("a") {
    Ok(s) => assert_eq(s, "sum(\"a\")")
    Err(_) => assert_true(false)
  }
  match agg_avg("a") {
    Ok(s) => assert_eq(s, "avg(\"a\")")
    Err(_) => assert_true(false)
  }
  match agg_min("a") {
    Ok(s) => assert_eq(s, "min(\"a\")")
    Err(_) => assert_true(false)
  }
  match agg_max("a") {
    Ok(s) => assert_eq(s, "max(\"a\")")
    Err(_) => assert_true(false)
  }
  match agg_sum("") {
    Err(EEmptyIdentifier) => assert_true(true)
    _ => assert_true(false)
  }
}

///|
test "error messages render" {
  assert_eq(EEmptyIdentifier.message(), "identifier must not be empty")
  assert_eq(EUnknown("boom").message(), "boom")
}
