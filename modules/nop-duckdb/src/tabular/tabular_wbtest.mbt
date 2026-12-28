/// tabular/ 测试：①RFC4180 解析向量（引号/"" 转义/内嵌逗号·换行/CRLF·LF/表头可选/
/// 空文件/尾随换行/错误路径）；②闭合集类型推断边界；③结果集访问/写出往返。

///|
/// 取 parse_csv 结果（测试辅助）。
fn unwrap_rs(r : Result[ResultSet, ParseError]) -> ResultSet raise {
  match r {
    Ok(rs) => rs
    Err(e) => fail("unexpected parse error: " + e.message())
  }
}

///|
/// 取 parse_records 结果（测试辅助）。
fn unwrap_recs(
  r : Result[Array[Array[String]], ParseError],
) -> Array[Array[String]] raise {
  match r {
    Ok(rows) => rows
    Err(e) => fail("unexpected record error: " + e.message())
  }
}

///|
test "records: basic unquoted fields" {
  let rows = unwrap_recs(parse_records("a,b,c\n1,2,3"))
  assert_eq(rows.length(), 2)
  assert_eq(rows[0][0], "a")
  assert_eq(rows[1][2], "3")
}

///|
test "records: quoted fields with embedded comma, quote, newline" {
  let rows = unwrap_recs(parse_records("\"a,1\",\"b\"\"2\",\"c\nd\"\n4,5,6"))
  assert_eq(rows.length(), 2)
  assert_eq(rows[0][0], "a,1")
  assert_eq(rows[0][1], "b\"2")
  assert_eq(rows[0][2], "c\nd")
  assert_eq(rows[1][0], "4")
}

///|
test "records: CRLF and LF record separators" {
  assert_eq(unwrap_recs(parse_records("a,b\r\n1,2")).length(), 2)
  assert_eq(unwrap_recs(parse_records("a,b\n1,2")).length(), 2)
  assert_eq(unwrap_recs(parse_records("a,b\r1,2")).length(), 2)
}

///|
test "records: trailing newline produces no empty record" {
  assert_eq(unwrap_recs(parse_records("a,b\n1,2\n")).length(), 2)
  assert_eq(unwrap_recs(parse_records("a,b\n1,2\r\n")).length(), 2)
}

///|
test "records: empty file -> zero records" {
  assert_eq(unwrap_recs(parse_records("")).length(), 0)
  assert_eq(unwrap_recs(parse_records("\n")).length(), 0)
  assert_eq(unwrap_recs(parse_records("\r\n")).length(), 0)
}

///|
test "records: whitespace kept verbatim (pinned semantics)" {
  let rows = unwrap_recs(parse_records("  a , b "))
  assert_eq(rows[0][0], "  a ")
  assert_eq(rows[0][1], " b ")
}

///|
test "records: empty fields and single-comma record" {
  let rows = unwrap_recs(parse_records(","))
  assert_eq(rows.length(), 1)
  assert_eq(rows[0].length(), 2)
  assert_eq(rows[0][0], "")
  assert_eq(rows[0][1], "")
}

///|
test "records: error paths" {
  // 引号未闭合
  match parse_records("\"abc") {
    Err(EUnterminatedQuote(_)) => assert_true(true)
    _ => assert_true(false)
  }
  // 未加引号内容后出现引号
  match parse_records("ab\"c") {
    Err(EInvalidAfterQuote(_)) => assert_true(true)
    _ => assert_true(false)
  }
  // 列数不一致
  match parse_csv("a,b\n1,2,3", CsvConfig::default()) {
    Err(EColumnCountMismatch(2, 3, _)) => assert_true(true)
    _ => assert_true(false)
  }
  // 错误消息渲染
  assert_eq(
    EUnterminatedQuote(3).message(),
    "unterminated quoted field starting at record 3",
  )
  assert_eq(
    EColumnCountMismatch(2, 3, 2).message(),
    "record 2 has 3 fields, expected 2",
  )
}

///|
test "csv: header and no-header configurations" {
  // 无表头：默认列名 c1/c2
  let rs = unwrap_rs(parse_csv("x,1\ny,2", CsvConfig::default()))
  assert_eq(rs.column_count(), 2)
  assert_eq(rs.row_count(), 2)
  assert_eq(rs.column_name(0), "c1")
  assert_eq(rs.column_name(1), "c2")
  // 有表头：首记录为列名，数据从第二记录开始
  let rh = unwrap_rs(
    parse_csv("name,score\nx,1\ny,2", CsvConfig::with_header()),
  )
  assert_eq(rh.row_count(), 2)
  assert_eq(rh.column_name(0), "name")
  assert_eq(rh.column_name(1), "score")
  assert_eq(rh.cell(0, 0), VText("x"))
  assert_eq(rh.cell(1, 1), VInt(2L))
}

///|
test "csv: empty file yields empty result set" {
  let rs = unwrap_rs(parse_csv("", CsvConfig::default()))
  assert_eq(rs.row_count(), 0)
  assert_eq(rs.column_count(), 0)
}

///|
test "inference: closed set per cell" {
  assert_eq(infer_cell(""), VNull)
  assert_eq(infer_cell("true"), VBool(true))
  assert_eq(infer_cell("false"), VBool(false))
  assert_eq(infer_cell("42"), VInt(42L))
  assert_eq(infer_cell("-7"), VInt(-7L))
  assert_eq(infer_cell("+7"), VInt(7L))
  assert_eq(infer_cell("1.5"), VFloat(1.5))
  assert_eq(infer_cell("-0.25"), VFloat(-0.25))
  assert_eq(infer_cell("1e3"), VFloat(1000.0))
  assert_eq(infer_cell("TRUE"), VText("TRUE")) // bool 仅小写闭合
  assert_eq(infer_cell("007"), VInt(7L))
  assert_eq(infer_cell("1.2.3"), VText("1.2.3"))
  assert_eq(infer_cell("abc"), VText("abc"))
  assert_eq(infer_cell("-"), VText("-"))
  assert_eq(infer_cell("1e"), VText("1e")) // 指数缺数字归 string
  assert_eq(infer_cell(" 1"), VText(" 1")) // 空白前缀即非数字
}

///|
test "inference: int64 overflow falls to float (closed set)" {
  assert_eq(infer_cell("9223372036854775807"), VInt(9223372036854775807L))
  // 超 Int64 位宽：闭合集内仍是合法十进制数 → VFloat（不再回退 text）
  match infer_cell("9223372036854775808") {
    VFloat(_) => assert_true(true)
    _ => assert_true(false)
  }
  // 带尾随字符的大数 → VText
  assert_eq(infer_cell("9223372036854775808x"), VText("9223372036854775808x"))
}

///|
test "inference: column types (ambiguous -> text)" {
  let rs = unwrap_rs(
    parse_csv(
      "a,b,c,d,e\n1,1.5,true,x,\n2,2.5,false,y,\n",
      CsvConfig::with_header(),
    ),
  )
  assert_eq(rs.column_type(0), TInteger)
  assert_eq(rs.column_type(1), TFloat)
  assert_eq(rs.column_type(2), TBool)
  // 混合 int/text -> 歧义归 TText
  let rm = unwrap_rs(parse_csv("a\n1\nx\n", CsvConfig::default()))
  assert_eq(rm.column_type(0), TText)
  // 全空列 -> TText
  assert_eq(rs.column_type(4), TText)
}

///|
test "result set: row-batch and column-batch access" {
  let rs = unwrap_rs(
    parse_csv("a,b\n1,x\n2,y\n3,z\n", CsvConfig::with_header()),
  )
  assert_eq(rs.row_count(), 3)
  assert_eq(rs.column_count(), 2)
  // 行批
  assert_eq(rs.row(1)[0], VInt(2L))
  assert_eq(rs.row(1)[1], VText("y"))
  // 越界行批 -> 空批
  assert_eq(rs.row(9).length(), 0)
  // 列批
  let col0 = rs.column(0)
  assert_eq(col0.length(), 3)
  assert_eq(col0[0], VInt(1L))
  assert_eq(col0[2], VInt(3L))
  // 单元格越界 -> VNull
  assert_eq(rs.cell(0, 5), VNull)
  assert_eq(rs.cell(5, 0), VNull)
  // 空值面谓词
  assert_true(is_null(VNull))
  assert_true(is_present(VInt(1L)))
}

///|
test "result set: csv roundtrip" {
  let src = "name,score\n\"x,1\",2\n\"he said \"\"hi\"\"\",3\nplain,4\n"
  let rs = unwrap_rs(parse_csv(src, CsvConfig::with_header()))
  let out = result_set_to_csv(rs, true)
  assert_eq(out, "name,score\n\"x,1\",2\n\"he said \"\"hi\"\"\",3\nplain,4\n")
  // 往返二次解析结果一致
  let rs2 = unwrap_rs(parse_csv(out, CsvConfig::with_header()))
  assert_eq(rs2.row_count(), rs.row_count())
  assert_eq(rs2.cell(0, 0), rs.cell(0, 0))
  // null 值写出为空字段并回读为 VNull
  let rn = unwrap_rs(parse_csv("a,b\n,\n", CsvConfig::with_header()))
  assert_true(is_null(rn.cell(0, 0)))
  assert_eq(result_set_to_csv(rn, false), ",\n")
}

///|
test "csv_value_to_text and render_field" {
  assert_eq(csv_value_to_text(VNull), "")
  assert_eq(csv_value_to_text(VBool(false)), "false")
  assert_eq(csv_value_to_text(VInt(12L)), "12")
  assert_eq(csv_value_to_text(VText("a,b")), "a,b")
  assert_eq(render_field("plain"), "plain")
  assert_eq(render_field("a,b"), "\"a,b\"")
  assert_eq(render_field("a\"b"), "\"a\"\"b\"")
  assert_eq(render_field("a\nb"), "\"a\nb\"")
}

///|
test "result_set_of: manual assembly access" {
  let schema : FixedArray[ColumnSchema] = FixedArray::make(2, {
    name: "",
    ctype: TText,
  })
  schema[0] = { name: "id", ctype: TInteger, }
  schema[1] = { name: "label", ctype: TText, }
  let row : FixedArray[CsvValue] = FixedArray::make(2, VNull)
  row[0] = VInt(1L)
  row[1] = VText("one")
  let rows : FixedArray[FixedArray[CsvValue]] = FixedArray::make(1, row)
  let rs = result_set_of(schema, rows)
  assert_eq(rs.column_name(0), "id")
  assert_eq(rs.column_type(0), TInteger)
  assert_eq(rs.cell(0, 1), VText("one"))
}
