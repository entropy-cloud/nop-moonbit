/// WI6 三层 ORM 全量 schema/DDL 证据链测试族：计数冻结（162/2106/13/8/
/// 24/22/11）、闭包口径对账（162/82/80/278/64/98 冻结常量 + 偏差响亮）、
/// 不抽样全枚举恒等式、not-run 词面同源一致性（WI3 INV-MH3/WI5 matrix
/// byte-identity）、越界方言 fail-closed、逐方言 11 维全维投影 + 实名逐位
/// 锚、H2 离线形纯逻辑链。黑盒测试落 wbtest（WI4/WI5 先例族）；受检错误
/// 捕获 = attempt 助手。

///|
/// 受检错误捕获助手（DbToolError 谱系，WI4 先例形）
fn attempt_od(f : () -> Unit raise @meta.DbToolError) -> @meta.DbToolError? {
  try {
    f()
    None
  } catch {
    e => Some(e)
  }
}

///|
fn chk_od(cond : Bool) -> Unit {
  if !cond {
    abort("guard failed")
  }
}

///|
/// sha256 词形助手（64 位十六进制小写）
fn is_sha256_od(s : String) -> Bool {
  if s.length() != 64 {
    return false
  }
  for i in 0..<64 {
    let c = s[i].to_int()
    let ok = (c >= 48 && c <= 57) || (c >= 97 && c <= 102)
    if !ok {
      return false
    }
  }
  true
}

///|
/// 计数冻结形（INV-OD1/OD4）：162 项、2106 格、13 real-db、8 非 DDL 行、
/// 24 链格、22 not-run、11 投影维、2 链维——任一漂移即 fail。
test "orm-ddl frozen counts 162/2106/13/8/24/22/11/2" {
  chk_od(ORM_CLOSURE_EXPECTED_ITEM_COUNT == 162)
  chk_od(ORM_CLOSURE_EXPECTED_SRC_COUNT == 82)
  chk_od(ORM_CLOSURE_EXPECTED_BUILD_COUNT == 80)
  chk_od(ORM_CLOSURE_EXPECTED_EDGE_DICT == 278)
  chk_od(ORM_CLOSURE_EXPECTED_EDGE_EXTENDS == 64)
  chk_od(ORM_CLOSURE_EXPECTED_EDGE_ITEMS == 98)
  chk_od(orm_closure_item_count() == 162)
  chk_od(orm_closure_cell_count() == 2106)
  chk_od(orm_real_db_dialects().length() == 13)
  chk_od(orm_non_ddl_registry_rows().length() == 8)
  chk_od(dialect_realname_anchors().length() == 13)
  chk_od(orm_projection_dims().length() == 11)
  chk_od(ddl_chain_dims().length() == 2)
  chk_od(ddl_chain_cells().length() == 24)
  chk_od(ddl_chain_not_run_count() == 22)
}

///|
/// 闭包口径对账形（INV-OD2）：check-orm-closure 冻结常量同值一致；偏差
/// 响亮（零静默降级）。
test "orm-ddl closure reconciliation identical / loud deviation" {
  orm_closure_reconciliation(162, 82, 80, 278, 64, 98)
  let loud = attempt_od(fn() raise @meta.DbToolError {
    orm_closure_reconciliation(161, 82, 80, 278, 64, 98)
  })
  chk_od(loud is Some(@meta.DbToolError::EUnsupportedOp(_)))
  let loud2 = attempt_od(fn() raise @meta.DbToolError {
    orm_closure_reconciliation(162, 82, 80, 277, 64, 98)
  })
  chk_od(loud2 is Some(@meta.DbToolError::EUnsupportedOp(_)))
}

///|
/// 不抽样全枚举恒等式（INV-OD1/OD5）：162 项逐项 sha256 词形；162×13
/// 格完全笛卡尔覆盖（每项 × 每方言恰一格，无缺失无重复）；方言列集 =
/// real-db 名单 = WI2 21 词表 real-db 子集。
test "orm-ddl full enumeration identity 162x13 no sampling" {
  let items = orm_closure_items()
  chk_od(items.length() == 162)
  // WI2 ① 配对口径：relPath 非唯一（76 relPaths / 81 (relPath|sha) 对 /
  // 162 项——build 副本同 sha 配对）；行集恒等按配对面断言，禁 relPath
  // 聚合。
  let mut distinct_pairs = 0
  let mut distinct_paths = 0
  let seen_pairs : Array[String] = []
  let seen_paths : Array[String] = []
  for item in items {
    let p = item.split("|").next().unwrap_or("").to_owned()
    if !seen_pairs.contains(item) {
      seen_pairs.push(item)
      distinct_pairs = distinct_pairs + 1
    }
    if !seen_paths.contains(p) {
      seen_paths.push(p)
      distinct_paths = distinct_paths + 1
    }
    let idx = item.split("|")
    let mut parts = 0
    for _p in idx {
      parts = parts + 1
    }
    if parts != 2 {
      abort("parts:" + item)
    }
    if !is_sha256_od(item.split("|").last().unwrap_or("").to_owned()) {
      abort("itemsha:" + item)
    }
  }
  if distinct_pairs != 81 {
    abort("pairs:\{distinct_pairs}")
  }
  if distinct_paths != 76 {
    abort("paths:\{distinct_paths}")
  }
  let cells = orm_closure_cells()
  let dialects = orm_real_db_dialects()
  for d in dialects {
    if !@ddl.ddl_dialect_names().contains(d) {
      abort("vocab:" + d)
    }
  }
  for i in 0..<162 {
    for d in dialects {
      let key = "\{i}|\{d}=closed"
      if !cells.contains(key) {
        abort("miss:" + key)
      }
    }
  }
  let non_ddl = orm_non_ddl_registry_rows()
  for
    name in [
      "default", "es", "oracle-reverse", "geo-support", "test-interval-literal",
      "test-nulls-features", "test-window-features", "window-expr-support",
    ] {
    let mut hit = false
    for row in non_ddl {
      if row.split("|").next().unwrap_or("").to_owned() == name {
        hit = true
      }
    }
    if !hit {
      abort("nonddl:" + name)
    }
    if !orm_non_ddl_registry_row(name).contains("annotation=non-ddl") {
      abort("annot:" + name)
    }
  }
}

///|
/// not-run 词面同源一致性（INV-OD4 byte-identity 断言面）：链格词面 =
/// `MATRIX_NOT_RUN`/`MATRIX_RUN_H2` 常量本体（零转写副本）；与 WI3
/// migration 词面逐字一致；越界方言/维响亮。
test "orm-ddl chain cells literal consistency + out-of-scope loud" {
  chk_od(MATRIX_NOT_RUN == "not-run(host-unavailable)")
  chk_od(@mig.migrate_channel_status("mysql") == MATRIX_NOT_RUN)
  let cells = ddl_chain_cells()
  for cell in cells {
    chk_od(
      cell.contains("=\{MATRIX_NOT_RUN}") || cell.contains("=\{MATRIX_RUN_H2}"),
    )
  }
  for dialect in matrix_dialects() {
    for dim in ddl_chain_dims() {
      chk_od(
        ddl_chain_cell_status(dialect, dim) ==
        ddl_chain_cell_status(dialect, dim),
      )
      if dialect == "h2" {
        chk_od(ddl_chain_cell_status(dialect, dim) == MATRIX_RUN_H2)
      } else {
        chk_od(ddl_chain_cell_status(dialect, dim) == MATRIX_NOT_RUN)
      }
    }
  }
  chk_od(
    attempt_od(fn() raise @meta.DbToolError {
      ddl_chain_cell_status("es", "ddl-order") |> ignore
    })
    is Some(@meta.DbToolError::EUnsupportedOp(_)),
  )
  chk_od(
    attempt_od(fn() raise @meta.DbToolError {
      ddl_chain_cell_status("h2", "pool") |> ignore
    })
    is Some(@meta.DbToolError::EUnsupportedOp(_)),
  )
}

///|
/// 逐方言实名逐位锚 + 11 维全维投影族（INV-OD3，OQ3 闭裁面）：13 real-db
/// 方言逐方言——锚行在 GENERATED 向量且 sha256 词形；≥1 实体 11 维投影
/// 逐维证据行；词表外/非 real-db 方言 fail-closed。
test "orm-ddl per-dialect anchors + 11-dim projection over 13 real-db" {
  for dialect in orm_real_db_dialects() {
    let anchor = dialect_realname_anchor(dialect)
    chk_od(anchor.contains("\{dialect}|"))
    chk_od(is_sha256_od(anchor.split("|").last().unwrap_or("").to_owned()))
    let dims = orm_projection_dims()
    let lines = orm_schema_projection(dialect)
    chk_od(lines.length() == dims.length())
    for i, dim in dims {
      chk_od(lines[i].has_prefix("\{dim}="))
      chk_od(lines[i].contains("evidence=declaration-projection"))
    }
  }
  for dialect in ["es", "oracle-reverse", "geo-support", "mysql8"] {
    chk_od(
      attempt_od(fn() raise @meta.DbToolError {
        orm_schema_projection(dialect) |> ignore
      })
      is Some(@meta.DbToolError::EUnsupportedOp(_)),
    )
    chk_od(
      attempt_od(fn() raise @meta.DbToolError {
        dialect_realname_anchor(dialect) |> ignore
      })
      is Some(@meta.DbToolError::EUnsupportedOp(_)),
    )
  }
}

///|
/// 投影语义点位抽查（INV-OD3）：mysql 反引号命名、postgresql 双引号命名、
/// delta 差异展开、h2 幂等位非空——声明面投影非空泛行。
test "orm-ddl projection semantic spot checks" {
  let mysql = orm_schema_projection("mysql")
  let mut mysql_line = ""
  for line in mysql {
    if line.has_prefix("naming=") {
      mysql_line = line
    }
  }
  chk_od(mysql_line.contains("`name`"))
  let pg = orm_schema_projection("postgresql")
  let mut pg_line = ""
  let mut pg_delta = ""
  for line in pg {
    if line.has_prefix("naming=") {
      pg_line = line
    }
    if line.has_prefix("delta=") {
      pg_delta = line
    }
  }
  chk_od(pg_line.contains("\"name\""))
  chk_od(pg_delta.contains("1 ops -> "))
  let h2 = orm_schema_projection("h2")
  let mut h2_auto = ""
  for line in h2 {
    if line.has_prefix("autoincrement=") {
      h2_auto = line
    }
  }
  chk_od(h2_auto != "" && !h2_auto.contains("identity-unsupported(loud)"))
}

///|
/// H2 离线形纯逻辑链投影（INV-OD4 闭裁 (d) 边界）：零驱动 I/O 标注、
/// 幂等删表位、声明序建表族、WI5 离线链延展行。
test "orm-ddl h2 offline chain pure logic zero driver io" {
  let lines = h2_ddl_chain_projection()
  chk_od(lines.length() == 4)
  chk_od(lines[0].contains("zero-driver-io"))
  chk_od(lines[0].contains("live=parity-WI7"))
  // 幂等删表位（引号位随 WI2 方言 keywordQuote 投影——只锚 IF EXISTS 位）
  chk_od(lines[1].contains("DROP TABLE IF EXISTS"))
  chk_od(lines[1].contains("sys_dept") && lines[1].contains("sys_user"))
  chk_od(
    lines[2].contains("declaration-topo") && lines[2].contains("2 entities"),
  )
  chk_od(lines[3].contains("chain=h2-offline"))
}
