/// real-db 兼容矩阵证据测试族（WI5，Cold-Start Adjudication (e)）：
/// fail-closed 计数冻结（12 方言/7 维/84 格/77 not-run/H2 5+2）、逐格
/// 显式登记枚举、not-run 词面与 WI3 INV-MH3 一致性、越界响亮形、方言行
/// 注记（mysql5.7 双登记/geo-support mixin）、live-schema 证据形投影、
/// 选择链投影 fail-loud、宿主边界行、H2 离线形链延展（纯逻辑零 I/O）。
/// 黑盒测试落 wbtest（WI4 先例族）；受检错误捕获 = attempt 助手。

///|
/// 受检错误捕获助手（DbToolError 谱系，WI4 先例形）
fn attempt_dt5(f : () -> Unit raise @meta.DbToolError) -> @meta.DbToolError? {
  try {
    f()
    None
  } catch {
    e => Some(e)
  }
}

///|
/// 计数冻结形（Adjudication (e)）：12 方言闭合、7 维、84 格、77 个
/// not-run 格、H2 5+2 维划分——任一漂移即 fail。
test "matrix frozen counts 12/7/84/77/5+2" {
  chk(matrix_dialects().length() == 12)
  chk(matrix_dims().length() == 7)
  chk(matrix_cells().length() == 84)
  chk(matrix_not_run_count() == 77)
  chk(h2_verifiable_dims().length() == 5)
  chk(h2_host_boundary_dims().length() == 2)
  chk(h2_verifiable_dims().length() + h2_host_boundary_dims().length() == 7)
}

///|
/// 84 格逐格显式登记形（INV-CM1）：枚举行键位逐格唯一、方言×维全谱覆盖
/// 无静默省略。
test "matrix 84 cells explicit registration" {
  let cells = matrix_cells()
  let seen : Array[String] = []
  for cell in cells {
    chk(!array_contains5(seen, cell))
    seen.push(cell)
    let mut hit = false
    for dialect in matrix_dialects() {
      if string_starts_with5(cell, "\{dialect}/") {
        hit = true
      }
    }
    chk(hit)
    chk(
      string_contains5(cell, "=\{MATRIX_NOT_RUN}") ||
      string_contains5(cell, "=\{MATRIX_RUN_H2}"),
    )
  }
  for dialect in matrix_dialects() {
    for dim in matrix_dims() {
      chk(
        array_contains5(
          cells,
          "\{dialect}/\{dim}=\{matrix_cell_status(dialect, dim)}",
        ),
      )
    }
  }
}

///|
/// not-run 词面一致性形（INV-CM2/CM4）：11 非 H2 方言全 7 维词面与 WI3
/// INV-MH3 `migrate_channel_status` 逐字一致；H2 5 维 = run(h2-channel)、
/// pool/tls = not-run（即使 H2 本地可得亦非 MoonBit 侧可验证维）。
test "not-run wording matches WI3 INV-MH3; h2 5+2 split" {
  for dialect in matrix_dialects() {
    for dim in matrix_dims() {
      let status = matrix_cell_status(dialect, dim)
      if dialect == "h2" {
        if array_contains5(h2_verifiable_dims(), dim) {
          chk(status == MATRIX_RUN_H2)
        } else {
          chk(status == MATRIX_NOT_RUN)
        }
      } else {
        chk(status == MATRIX_NOT_RUN)
        chk(status == @mig.migrate_channel_status(dialect))
      }
    }
  }
  chk(matrix_cell_status("h2", "connection") == MATRIX_RUN_H2)
  chk(matrix_cell_status("h2", "migration") == MATRIX_RUN_H2)
  chk(matrix_cell_status("h2", "pool") == MATRIX_NOT_RUN)
  chk(matrix_cell_status("h2", "tls") == MATRIX_NOT_RUN)
  chk(matrix_cell_status("mysql", "migration") == MATRIX_NOT_RUN)
}

///|
/// fail-closed 形（INV-CM3）：未知方言/未知维度 = 响亮 DbToolError，
/// 不产猜测值、不降级默认。
test "missing dialect or dim fails loud" {
  let bad_dialect = attempt_dt5(() => {
    ignore(matrix_cell_status("mysql5.7", "ddl"))
  })
  chk(bad_dialect is Some(_))
  let bad_dialect2 = attempt_dt5(() => ignore(matrix_cell_status("", "ddl")))
  chk(bad_dialect2 is Some(_))
  let bad_dim = attempt_dt5(() => ignore(matrix_cell_status("h2", "oauth")))
  chk(bad_dim is Some(_))
  let bad_dim2 = attempt_dt5(() => ignore(matrix_cell_status("h2", "")))
  chk(bad_dim2 is Some(_))
  let bad_evidence = attempt_dt5(() => ignore(live_schema_evidence_shape("es")))
  chk(bad_evidence is Some(_))
}

///|
/// 方言行注记形（INV-CM1）：mysql 行标注 mysql5.7 dual-registration
/// （WI1 钉定，13 实名文件→12 矩阵行）；postgis/h2gis 标注 geo-support
/// mixin 组合事实；其余 9 行零注记。
test "dialect row notes: mysql5.7 folded, geo-support mixin" {
  chk(
    string_contains5(
      matrix_dialect_note("mysql"),
      "mysql5.7 folded under mysql per WI1",
    ),
  )
  chk(
    string_contains5(
      matrix_dialect_note("postgis"),
      "extends postgresql.dialect.xml + geo-support",
    ),
  )
  chk(
    string_contains5(
      matrix_dialect_note("h2gis"),
      "extends h2.dialect.xml + geo-support",
    ),
  )
  for dialect in matrix_dialects() {
    if dialect != "mysql" && dialect != "postgis" && dialect != "h2gis" {
      chk(matrix_dialect_note(dialect) == "")
    }
  }
}

///|
/// live-schema 对照证据形（INV-CM4）：12 方言证据向量齐备——DDL face =
/// WI2 封闭词表成员（`@ddl.ddl_dialect_names` 含全部 12 行）、迁移
/// carrier = WI3 `migrate_channel_status` wire、零 I/O 标注在场。
test "live-schema evidence shape for all 12 dialects" {
  for dialect in matrix_dialects() {
    let shape = live_schema_evidence_shape(dialect)
    chk(shape.length() == 5)
    chk(string_contains5(shape[1], "ddl-face=@ddl.ddl_dialect(\{dialect})"))
    chk(array_contains5(@ddl.ddl_dialect_names(), dialect))
    chk(string_contains5(shape[2], @mig.migrate_channel_status(dialect)))
    chk(string_contains5(shape[4], "declaration-projection"))
  }
  let h2 = live_schema_evidence_shape("h2")
  chk(string_contains5(h2[2], "run"))
  let mysql = live_schema_evidence_shape("mysql")
  chk(string_contains5(mysql[3], "mysql5.7"))
}

///|
/// 选择链投影形（INV-CM5）：12 productName 逐位映射矩阵方言；无匹配 =
/// `ERR_DAO_NO_DIALECT_FOR_DATASOURCE` 响亮（DialectManager L90–114
/// fail-loud 逐位）。
test "selector chain projection fail-loud" {
  chk(dialect_selector_product_names().length() == 12)
  let dialects = matrix_dialects()
  let products = dialect_selector_product_names()
  for i in 0..<12 {
    chk(dialect_for_product(products[i]) == dialects[i])
  }
  chk(dialect_for_product("H2") == "h2")
  chk(dialect_for_product("Microsoft SQL Server") == "mssql")
  let miss = attempt_dt5(() => ignore(dialect_for_product("OracleX")))
  guard miss is Some(@meta.DbToolError::EUnsupportedOp(msg)) else {
    abort("expected EUnsupportedOp")
  }
  chk(string_contains5(msg, "ERR_DAO_NO_DIALECT_FOR_DATASOURCE"))
  chk(string_contains5(msg, "productName=OracleX"))
}

///|
/// 宿主边界行形（Adjudication (c)⑤）：pool/tls/OAuth 形三行宿主登记——
/// 非 parity 维、上游无兼容契约声明。
test "host boundary rows pool/tls/oauth" {
  let rows = host_boundary_rows()
  chk(rows.length() == 3)
  chk(string_contains5(rows[0], "pool=host-boundary"))
  chk(string_contains5(rows[1], "tls=host-boundary"))
  chk(string_contains5(rows[2], "oauth=host-boundary"))
  chk(string_contains5(rows[2], "connectionConfig"))
}

///|
/// H2 离线形链延展（INV-CM6）：wire WI3 `migrate_h2_chain_steps` 四段链
/// 逐 step 投影 + base 前缀（wi14-0.6.0→wi14 先例形）+ 纯逻辑/零驱动
/// I/O 标注——不冒充 H2 引擎，真实执行 = parity WI7。
test "h2 offline evidence chain extension" {
  let chain = h2_offline_evidence_chain("wi14-0.6.0")
  chk(chain.length() == 2 + 4)
  chk(string_contains5(chain[0], "zero-driver-io"))
  chk(string_contains5(chain[1], "base=wi14"))
  let steps = @mig.migrate_h2_chain_steps("wi14-0.6.0")
  for i, step in steps {
    chk(string_contains5(chain[i + 2], "step=\{i + 1}"))
    chk(string_contains5(chain[i + 2], step))
  }
  chk(string_contains5(chain[5], "normalized-schema"))
}

///|
fn array_contains5(list : Array[String], value : String) -> Bool {
  for item in list {
    if item == value {
      return true
    }
  }
  false
}

///|
fn string_starts_with5(s : String, prefix : String) -> Bool {
  if s.length() < prefix.length() {
    return false
  }
  let target : Array[Char] = []
  for ch in prefix {
    target.push(ch)
  }
  let mut idx = 0
  for ch in s {
    if idx >= target.length() {
      break
    }
    if ch != target[idx] {
      return false
    }
    idx = idx + 1
  }
  true
}

///|
fn string_contains5(s : String, sub : String) -> Bool {
  if sub == "" {
    return true
  }
  if s.length() < sub.length() {
    return false
  }
  let mut i = 0
  let limit = s.length() - sub.length()
  for _k in 0..<=limit {
    if string_substring5(s, i, sub.length()) == sub {
      return true
    }
    i = i + 1
  }
  false
}

///|
fn string_substring5(s : String, start : Int32, len : Int32) -> String {
  let buf = StringBuilder()
  let mut idx = 0
  for ch in s {
    if idx >= start && idx < start + len {
      buf.write_char(ch)
    }
    idx = idx + 1
    if idx >= start + len {
      break
    }
  }
  buf.to_string()
}
