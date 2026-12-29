/// contract 包测试矩阵（Closed Adjudication ⑥ 证据形态）：diff 外部输出形
/// 快照断言（INV-CO1）、useless-diff 过滤形（INV-CO2 备注级差异零输出）、
/// type-change 响亮形（INV-CO3，上游零字面 = 响亮投影）、unknown-type 降级
/// 形（INV-CO4 降级非拒绝）、sync-DDL 外部形 wire（INV-CO5）、reverse-db
/// 词表单项拒绝形 + oracle-reverse 语义锚三位 + DATE→DATETIME remap +
/// DDL 显式拒绝形（INV-RV1~RV4）、CLI 命令面词表/退出码 wire（INV-CC1~CC2）。
/// 黑盒测试落 wbtest（WI24 先例族）；受检错误捕获 = attempt 助手（工具链
/// `try?` 已移除，nop-record 先例形）。

///|
/// 受检错误捕获助手（OrmModelError 谱系）
fn attempt_mdl(f : () -> Unit raise @mdl.OrmModelError) -> @mdl.OrmModelError? {
  try {
    f()
    None
  } catch {
    e => Some(e)
  }
}

///|
/// 受检错误捕获助手（DbToolError 谱系）
fn attempt_dt(f : () -> Unit raise @meta.DbToolError) -> @meta.DbToolError? {
  try {
    f()
    None
  } catch {
    e => Some(e)
  }
}

///|
/// 测试断言辅助（WI3 先例形）
fn chk(cond : Bool) -> Unit {
  if !cond {
    abort("guard failed")
  }
}

///|
/// 列构造（类型经 INV-M8 绑定）
fn col(
  name : String,
  sql_type : String,
) -> @mdl.OrmColumnModel raise @mdl.OrmModelError {
  @mdl.OrmColumnModel::new(name, sql_type)
}

///|
/// 单列实体
fn one_col(
  table : String,
  name : String,
  sql_type : String,
) -> @mdl.OrmEntityModel raise @mdl.OrmModelError {
  let e = @mdl.OrmEntityModel::new(table, table)
  e.add_column(col(name, sql_type))
  e
}

///|
test "diff output shape: add column flows through filtered op face (INV-CO1)" {
  let before = @mdl.OrmModel::new()
  before.add_entity(one_col("t1", "a", "INTEGER"))
  let after = @mdl.OrmModel::new()
  let e = one_col("t1", "a", "INTEGER")
  e.add_column(col("b", "VARCHAR"))
  after.add_entity(e)
  let ops = diff_ops_external(before, after) catch {
    _ => abort("diff_ops_external failed")
  }
  chk(ops.length() == 1)
  match ops[0] {
    @ddl.AddColumn(table, c) => {
      chk(table == "t1")
      chk(c.name == "b")
    }
    _ => abort("expected AddColumn op")
  }
  // SQL 文本外部输出形：过滤后操作数 == 语句数（INV-CO1）
  let ddl = diff_ddl_external(before, after, @eql.MySql) catch {
    _ => abort("diff_ddl_external failed")
  }
  chk(ddl.length() == 1)
  chk(ddl[0].contains("ALTER TABLE"))
  chk(ddl[0].contains("`b`"))
}

///|
test "useless-diff filtered: comment-only change emits zero ops (INV-CO2)" {
  let before = @mdl.OrmModel::new()
  let e0 = one_col("t1", "a", "INTEGER")
  e0.add_column(col("b", "VARCHAR"))
  before.add_entity(e0)
  let after = @mdl.OrmModel::new()
  let e1 = one_col("t1", "a", "INTEGER")
  let b = col("b", "VARCHAR")
  let bc = { ..b, comment: "备注级差异", }
  e1.add_column(bc)
  after.add_entity(e1)
  let ops = diff_ops_external(before, after) catch {
    _ => abort("diff_ops_external failed")
  }
  chk(ops.length() == 0)
}

///|
test "type-change loud: precision change raises, not silent output (INV-CO3)" {
  let before = @mdl.OrmModel::new()
  let e0 = one_col("t1", "amount", "DECIMAL")
  e0.find_column("amount").unwrap().precision = Some(10)
  before.add_entity(e0)
  let after = @mdl.OrmModel::new()
  let e1 = one_col("t1", "amount", "DECIMAL")
  e1.find_column("amount").unwrap().precision = Some(12)
  after.add_entity(e1)
  let loud = attempt_mdl(() => {
    let _ = diff_ops_external(before, after)
  })
  chk(loud is Some(@mdl.OrmModelError::EUnsupportedOp(_)))
  // nullability 变更同响亮族（WI2 check_column_changes_loud wire）
  let before2 = @mdl.OrmModel::new()
  before2.add_entity(one_col("t1", "a", "INTEGER"))
  let after2 = @mdl.OrmModel::new()
  let e2 = one_col("t1", "a", "INTEGER")
  e2.find_column("a").unwrap().mandatory = true
  after2.add_entity(e2)
  let loud2 = attempt_mdl(() => {
    let _ = diff_ops_external(before2, after2)
  })
  chk(loud2 is Some(@mdl.OrmModelError::EUnsupportedOp(_)))
}

///|
test "unknown-type is degradation, never rejection (INV-CO4)" {
  // ignoreUnknownType=true：OTHER/ARRAY/空 → VARCHAR 降级
  chk(unknown_type_std("OTHER", true) == "VARCHAR")
  chk(unknown_type_std("ARRAY", true) == "VARCHAR")
  chk(unknown_type_std("", true) == "VARCHAR")
  // ignore=false：OTHER 告警继续（降级投影，原样返回非拒绝）
  chk(unknown_type_std("OTHER", false) == "OTHER")
  chk(unknown_type_std("", false) == "")
  // 已知名原样
  chk(unknown_type_std("INTEGER", true) == "INTEGER")
  chk(unknown_type_std("VARCHAR", false) == "VARCHAR")
}

///|
test "sync-DDL external shape wires sync.sync_ddl (INV-CO5)" {
  let before = @mdl.OrmModel::new()
  let after = @mdl.OrmModel::new()
  after.add_entity(one_col("t2", "id", "BIGINT"))
  let ddl = sync_ddl_external(before, after, @eql.MySql) catch {
    _ => abort("sync_ddl_external failed")
  }
  chk(ddl.length() == 1)
  chk(ddl[0].contains("CREATE TABLE"))
  // 列 modify 响亮位原样（sync INV-SY2 承接）
  let b1 = @mdl.OrmModel::new()
  b1.add_entity(one_col("t3", "a", "INTEGER"))
  let a1 = @mdl.OrmModel::new()
  let e1 = one_col("t3", "a", "INTEGER")
  e1.find_column("a").unwrap().mandatory = true
  a1.add_entity(e1)
  let loud = attempt_dt(() => {
    let _ = sync_ddl_external(b1, a1, @eql.MySql)
  })
  chk(loud is Some(@meta.DbToolError::EUnsupportedOp(_)))
}

///|
test "probe external shape is deterministic four-line summary (INV-CO1 族)" {
  let meta = @meta.DataBaseMeta::new()
  meta.product_name = "MySQL"
  meta.product_version = "8.0.36"
  meta.driver_name = "mysql"
  meta.tables["t1"] = one_col("t1", "id", "BIGINT")
  let out = meta_summary(meta)
  chk(out == "product=MySQL 8.0.36\ndriver=mysql \nschemas=0\ntables=1")
}

///|
test "reverse-db vocabulary single item: oracle-reverse accepted, others fail-closed (INV-RV1)" {
  chk(reverse_db_vocabulary() == ["oracle-reverse"])
  let d = reverse_db_dialect("oracle-reverse") catch {
    _ => abort("oracle-reverse must be accepted")
  }
  chk(d.name == "oracle-reverse")
  chk(d.kind == "reverse-helper")
  // 语义锚三位逐字（INV-RV2：oracle-reverse.dialect.xml）
  chk(d.alter_column_requires_full_definition == true)
  chk(d.support_ddl_transaction == false)
  chk(d.date_to_datetime_remap == true)
  // 词表外 fail-closed：oracle proper（接受面走 real-db 路径，非本面）、
  // es（special-store 不入面）、mixin、未知名（lesson-15 逐分支登记）
  for
    name in [
      "oracle", "elasticsearch", "postgis", "pg-sql-90", "unknown-dialect",
    ] {
    let err = attempt_dt(() => {
      let _ = reverse_db_dialect(name)
    })
    match err {
      Some(@meta.DbToolError::EUnsupportedOp(msg)) => chk(msg.contains(name))
      _ => abort("expected fail-closed rejection for \{name}")
    }
  }
}

///|
test "DATE to DATETIME remap: exact-word single entry (INV-RV4)" {
  let d = reverse_db_dialect("oracle-reverse") catch {
    _ => abort("resolve failed")
  }
  chk(remap_reverse_native(d, "DATE") == "DATETIME")
  chk(remap_reverse_native(d, "TIMESTAMP") == "TIMESTAMP")
  chk(remap_reverse_native(d, "NUMBER") == "NUMBER")
  chk(remap_reverse_native(d, "date") == "date")
}

///|
test "reverse-helper DDL emission explicitly rejected; oracle proper accepted (INV-RV3)" {
  let d = reverse_db_dialect("oracle-reverse") catch {
    _ => abort("resolve failed")
  }
  let err = attempt_dt(() => reverse_ddl_reject(d))
  match err {
    Some(@meta.DbToolError::EUnsupportedOp(msg)) => {
      chk(msg.contains("reverse-helper"))
      chk(msg.contains("oracle-reverse"))
    }
    _ => abort("expected explicit DDL rejection")
  }
  // oracle proper = 接受面（real-db kind 通过 require_ddl_face，非拒绝对象）
  let oracle_err = attempt_mdl(() => {
    let oracle = @ddl.ddl_dialect("oracle")
    oracle.require_ddl_face()
  })
  chk(oracle_err is None)
}

///|
test "CLI command faces mirror upstream picocli names (INV-CC1)" {
  let cmds = cli_dbtool_commands()
  chk(cmds.contains("reverse-db"))
  chk(cmds.contains("gen-migration"))
  chk(cmds.contains("db-migration"))
  chk(
    cli_db_migration_subcommands() ==
    ["migrate", "plan", "validate", "generate"],
  )
  chk(CLI_OPT_IGNORE_UNKNOWN_TYPE == "--ignoreUnknownType")
  chk(CLI_OPT_IGNORE_KEY == "--ignoreKey")
  // 排除面不入表（INV-CC3：CliDiffCommand/export/import batch 面）
  chk(!cmds.contains("diff"))
  chk(!cmds.contains("export-db"))
}

///|
test "exit code face wires WI3 migration package, zero redo (INV-CC2)" {
  chk(cli_exit_code_for(Some(@mig.ERR_DB_MIGRATION_MIGRATION_DIRTY)) == 3)
  chk(cli_exit_code_for(Some(@mig.ERR_DB_MIGRATION_EXECUTION_FAILED)) == 1)
  chk(cli_exit_code_for(None) == 1)
  chk(cli_merge_exit(0, 3) == 3)
  chk(cli_merge_exit(3, 0) == 3)
  chk(cli_merge_exit(0, 1) == 1)
  chk(cli_validate_exit_code(false, false) == 0)
  chk(cli_validate_exit_code(true, true) == 3)
  chk(cli_validate_exit_code(true, false) == 1)
}
