/// porting_verify/data_scale — 07-porting-difficulties/nop-app-erp/04-data-scale-and-performance.md §5
/// [V] 验证包：分页双语义 + 方言两族 + 批量参数化写入 + kernel 纯聚合（最小实现）。

///|
/// 绑定值：Value 最小投影
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VInt(Int64)
  VStr(String)
}

///|
/// 参数化 SQL 描述（WI10 契约，INV-D3）
#derive(Eq, Debug)
pub struct SqlDesc {
  sql : String
  values : Array[Value]
}

///|
/// 受检错误：suberror（工具链事实：普通 enum raise 不通过）
#derive(Eq, Debug)
pub suberror ScaleError {
  InvalidPageSpec(msg~ : String)
  InvalidBatch(msg~ : String)
}

///|
/// (a) 分页双语义 + 方言两族
#derive(Eq, Debug)
pub(all) enum Dialect {
  LimitOffset
  OffsetFetch
}

///|
#derive(Eq, Debug)
pub(all) enum PageSpec {
  ByPage(Int32, Int32) // (page_no 从 1 起, page_size)
  ByOffset(Int32, Int32) // (offset, limit)
}

///|
/// 双语义归一（INV-D1：非法输入显式报错）
pub fn PageSpec::to_offset_limit(
  self : PageSpec,
) -> (Int32, Int32) raise ScaleError {
  match self {
    ByPage(page_no, page_size) => {
      if page_no < 1 || page_size < 1 {
        raise ScaleError::InvalidPageSpec(
          msg="page_no>=1 and page_size>=1 required",
        )
      }
      let offset = (page_no - 1) * page_size
      (offset, page_size)
    }
    ByOffset(offset, limit) => {
      if offset < 0 || limit < 1 {
        raise ScaleError::InvalidPageSpec(msg="offset>=0 and limit>=1 required")
      }
      (offset, limit)
    }
  }
}

///|
/// 方言分页映射（INV-D2：绑定值次序随方言尾变化）
pub fn paginate(
  base_sql : String,
  spec : PageSpec,
  dialect : Dialect,
) -> SqlDesc raise ScaleError {
  let (offset, limit) = spec.to_offset_limit()
  match dialect {
    LimitOffset =>
      SqlDesc::{
        sql: "\{base_sql} LIMIT ? OFFSET ?",
        values: [VInt(limit.to_int64()), VInt(offset.to_int64())],
      }
    OffsetFetch =>
      SqlDesc::{
        sql: "\{base_sql} OFFSET ? ROWS FETCH NEXT ? ROWS ONLY",
        values: [VInt(offset.to_int64()), VInt(limit.to_int64())],
      }
  }
}

///|
/// (b) 批量写入：行集 → ⌈n/batch_size⌉ 条多值参数化描述
pub fn default_batch_size() -> Int32 {
  500
}

///|
pub fn batch_insert_descs(
  table : String,
  cols : Array[String],
  rows : Array[Array[Value]],
  batch_size : Int32,
) -> Array[SqlDesc] raise ScaleError {
  if batch_size < 1 {
    raise ScaleError::InvalidBatch(msg="batch_size>=1 required")
  }
  let out : Array[SqlDesc] = []
  let mut i = 0
  while i < rows.length() {
    let slice_end = if i + batch_size < rows.length() {
      i + batch_size
    } else {
      rows.length()
    }
    let chunk = rows[i:slice_end]
    let values : Array[Value] = []
    let placeholders : Array[String] = []
    for row in chunk {
      if row.length() != cols.length() {
        raise ScaleError::InvalidBatch(msg="row width mismatch")
      }
      let row_ph : Array[String] = []
      for v in row {
        values.push(v)
        row_ph.push("?")
      }
      placeholders.push("(\{row_ph.join(", ")})")
    }
    out.push(SqlDesc::{
      sql: "INSERT INTO \{table} (\{cols.join(", ")}) VALUES \{placeholders.join(", ")}",
      values,
    })
    i = slice_end
  }
  out
}

///|
/// (c) kernel 纯聚合（INV-D5，WI19 裁决落地）
#derive(Eq, Debug)
pub(all) struct TraceRow {
  batch_no : String
  move_id : String?
}

///|
#derive(Eq, Debug)
pub(all) struct AggStats {
  mut visited : Int32
}

///|
/// 单遍扫描两行集，moveId 并集去重；visited 上界 == 两行集总行数
pub fn batch_trace(
  lines : Array[TraceRow],
  ledgers : Array[TraceRow],
  stats : AggStats,
) -> Array[String] {
  let seen : Map[String, Bool] = Map([])
  let out : Array[String] = []
  for r in lines {
    stats.visited += 1
    match r.move_id {
      Some(m) =>
        match seen.get(m) {
          Some(_) => ()
          None => {
            seen[m] = true
            out.push(m)
          }
        }
      None => () // null 跳过
    }
  }
  for r in ledgers {
    stats.visited += 1
    match r.move_id {
      Some(m) =>
        match seen.get(m) {
          Some(_) => ()
          None => {
            seen[m] = true
            out.push(m)
          }
        }
      None => ()
    }
  }
  out
}

///|
fn pag(sql : String, spec : PageSpec, dialect : Dialect) -> SqlDesc {
  paginate(sql, spec, dialect) catch {
    _ => abort("unexpected paginate failure")
  }
}

///|
fn batch(
  table : String,
  cols : Array[String],
  rows : Array[Array[Value]],
  size : Int32,
) -> Array[SqlDesc] {
  batch_insert_descs(table, cols, rows, size) catch {
    _ => abort("unexpected batch failure")
  }
}

///|
test "双分页语义归一同窗" {
  let a = pag("SELECT * FROM t", ByPage(3, 50), LimitOffset)
  let b = pag("SELECT * FROM t", ByOffset(100, 50), LimitOffset)
  assert_eq(a.sql, b.sql)
  assert_eq(a.values, b.values) // offset=100, limit=50
}

///|
test "方言两族 SQL 文本与绑定值逐字断言" {
  let lo = pag("SELECT * FROM t", ByPage(1, 50), LimitOffset)
  assert_eq(lo.sql, "SELECT * FROM t LIMIT ? OFFSET ?")
  assert_eq(lo.values, [VInt(50L), VInt(0L)])
  let of = pag("SELECT * FROM t", ByPage(1, 50), OffsetFetch)
  assert_eq(of.sql, "SELECT * FROM t OFFSET ? ROWS FETCH NEXT ? ROWS ONLY")
  assert_eq(of.values, [VInt(0L), VInt(50L)]) // 绑定值次序随方言尾变化
}

///|
test "深分页 offset 线性放大" {
  let deep = pag("SELECT * FROM t", ByPage(10001, 50), LimitOffset)
  assert_eq(deep.values, [VInt(50L), VInt(500000L)])
}

///|
test "非法分页输入显式报错" {
  let e1 : Result[SqlDesc, Error] = Ok(
    paginate("SELECT 1", ByPage(0, 50), LimitOffset),
  ) catch {
    e => Err(e)
  }
  assert_true(
    match e1 {
      Err(ScaleError::InvalidPageSpec(_)) => true
      _ => false
    },
  )
  let e2 : Result[SqlDesc, Error] = Ok(
    paginate("SELECT 1", ByOffset(-1, 50), LimitOffset),
  ) catch {
    e => Err(e)
  }
  assert_true(e2 is Err(_))
  let e3 : Result[SqlDesc, Error] = Ok(
    paginate("SELECT 1", ByOffset(0, 0), LimitOffset),
  ) catch {
    e => Err(e)
  }
  assert_true(e3 is Err(_))
}

///|
test "批量空行集产出空序列" {
  let descs = batch("t", ["a", "b"], [], 500)
  assert_eq(descs.length(), 0)
}

///|
test "批大小=1 逐行一条" {
  let rows : Array[Array[Value]] = [
    [VInt(1L), VStr("x")],
    [VInt(2L), VStr("y")],
  ]
  let descs = batch("t", ["a", "b"], rows, 1)
  assert_eq(descs.length(), 2)
  assert_eq(descs[0].sql, "INSERT INTO t (a, b) VALUES (?, ?)")
  assert_eq(descs[0].values, [VInt(1L), VStr("x")])
}

///|
test "非整除切片 7÷4 → 4+3 与默认批大小整除 1000÷500 → 2" {
  let rows : Array[Array[Value]] = []
  for i in 0..<7 {
    rows.push([VInt(i.to_int64())])
  }
  let descs = batch("t", ["a"], rows, 4)
  assert_eq(descs.length(), 2)
  assert_eq(descs[0].values.length(), 4)
  assert_eq(descs[1].values.length(), 3)
  assert_eq(descs[1].sql, "INSERT INTO t (a) VALUES (?), (?), (?)")
  // 默认批大小
  let big : Array[Array[Value]] = []
  for i in 0..<1000 {
    big.push([VInt(i.to_int64())])
  }
  let descs2 = batch("t", ["a"], big, default_batch_size())
  assert_eq(descs2.length(), 2)
}

///|
test "非法批大小/行宽不匹配报错 + 值不进 SQL 文本" {
  let e1 : Result[Array[SqlDesc], Error] = Ok(
    batch_insert_descs("t", ["a"], [], 0),
  ) catch {
    e => Err(e)
  }
  assert_true(
    match e1 {
      Err(ScaleError::InvalidBatch(_)) => true
      _ => false
    },
  )
  let bad_rows : Array[Array[Value]] = [[VInt(1L), VStr("x")]]
  let e2 : Result[Array[SqlDesc], Error] = Ok(
    batch_insert_descs("t", ["a"], bad_rows, 10),
  ) catch {
    e => Err(e)
  }
  assert_true(e2 is Err(_))
  // 值不进 SQL 文本（INV-D3）
  let d = batch("t", ["name"], [[VStr("SECRET")]], 10)
  assert_false(d[0].sql.contains("SECRET"))
  assert_eq(d[0].values, [VStr("SECRET")])
}

///|
test "聚合 moveId 并集去重 + null 跳过" {
  let lines = [
    { batch_no: "b1", move_id: Some("m1"), },
    { batch_no: "b2", move_id: None, },
    { batch_no: "b3", move_id: Some("m2"), },
    { batch_no: "b4", move_id: Some("m1"), }, // 重复去重
  ]
  let ledgers = [
    { batch_no: "l1", move_id: Some("m2"), }, // 重复去重
    { batch_no: "l2", move_id: Some("m3"), },
    { batch_no: "l3", move_id: None, },
  ]
  let stats : AggStats = { visited: 0, }
  let out = batch_trace(lines, ledgers, stats)
  assert_eq(out, ["m1", "m2", "m3"])
  assert_eq(stats.visited, 7)
}

///|
test "聚合复杂度计数器（n=10000 双行集单遍上界）" {
  let lines : Array[TraceRow] = []
  let ledgers : Array[TraceRow] = []
  for i in 0..<10000 {
    lines.push({ batch_no: "b", move_id: Some("m\{i}"), })
    ledgers.push({ batch_no: "l", move_id: Some("n\{i}"), })
  }
  let stats : AggStats = { visited: 0, }
  let out = batch_trace(lines, ledgers, stats)
  assert_eq(out.length(), 20000)
  assert_eq(stats.visited, 20000) // 单遍上界：visited == 两行集总行数
}
