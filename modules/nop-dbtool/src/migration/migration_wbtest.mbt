/// WI3 证据测试族：迁移契约 + `cli.migrate.h2` 通道契约（宿主注入闭包承载
/// 规范化对照；全内联 fixture，零宿主读取、零真实 DB）。

///|
fn chk(b : Bool) -> Unit {
  if !b {
    abort("assertion failed")
  }
}

///|
fn mk_col(
  name : String,
  sql_type : String,
) -> @mdl.OrmColumnModel raise @mdl.OrmModelError {
  @mdl.OrmColumnModel::new(name, sql_type)
}

///|
fn model_with(entities : Array[@mdl.OrmEntityModel]) -> @mdl.OrmModel {
  let m = @mdl.OrmModel::new()
  for e in entities {
    m.add_entity(e) catch {
      _ => abort("add_entity failed")
    }
  }
  m
}

///|
fn one_col_entity(
  table : String,
  name : String,
  sql_type : String,
) -> @mdl.OrmEntityModel raise @mdl.OrmModelError {
  let e = @mdl.OrmEntityModel::new(table, table)
  e.add_column(mk_col(name, sql_type))
  e
}

///|
test "INV-MV1/MV2 版本序：versioned 语义升序在前，repeatable 按 description 在后，null 最小" {
  chk(is_repeatable("R__create_view") && !is_repeatable("V1.0.0__init"))
  chk(extract_semantic_version(Some("V1.2.3__create_table")) == "1.2.3")
  chk(extract_semantic_version(Some("v2.0__x")) == "2.0")
  chk(extract_semantic_version(Some("R__x")) == "0")
  chk(extract_semantic_version(None) == "0")
  chk(extract_description(Some("V1.0.0__create_table")) == "create_table")
  chk(extract_description(Some("R__create_view")) == "create_view")
  chk(extract_description(None) == "")
  // null 最小
  chk(compare_versions(None, Some("V1.0.0__a")) < 0)
  chk(compare_versions(Some("V1.0.0__a"), None) > 0)
  chk(compare_versions(None, None) == 0)
  // versioned < repeatable
  chk(compare_versions(Some("V9.0.0__a"), Some("R__a")) < 0)
  // 语义版本数值升序（非字典序：2 > 10）
  chk(compare_versions(Some("V1.10.0__a"), Some("V1.2.0__a")) > 0)
  // repeatable 按 description
  chk(compare_versions(Some("R__b_view"), Some("R__a_view")) > 0)
}

///|
test "INV-MV2/MV3 sort_migrations：§b.2 前缀版本 < 扩展版本 + 插入排序确定性序" {
  let sorted = sort_migration_versions([
    "R__create_view", "wi14-0.6.0__baseline", "V1.0.0__init", "wi14-0.6.1__extend",
  ])
  chk(sorted[0] == "V1.0.0__init")
  chk(sorted[1] == "wi14-0.6.0__baseline")
  chk(sorted[2] == "wi14-0.6.1__extend")
  chk(sorted[3] == "R__create_view")
}

///|
test "INV-MG1 gen：表 create/drop 由 diff_models AddTable/DropTable 驱动" {
  let old_m = model_with([])
  let new_m = model_with([one_col_entity("t1", "a", "INTEGER")])
  let r = generate_migration(old_m, new_m)
  chk(r.changes.length() == 1)
  chk(r.changes[0] is DbChange::CreateTable(_, _))
  chk(r.changes[0].change_id() == "gen-create-table-t1")
  chk(r.changes[0].change_type() == "createTable")
  let r2 = generate_migration(
    model_with([one_col_entity("t1", "a", "INTEGER")]),
    model_with([]),
  )
  chk(r2.changes.length() == 1)
  chk(r2.changes[0] is DbChange::DropTable(_))
  chk(r2.changes[0].change_id() == "gen-drop-table-t1")
}

///|
test "INV-MG1/MG2 gen：addColumn + 确定性 propId renameColumn 配对（rename 从 add/drop 移除）" {
  let e_old = one_col_entity("t1", "a", "INTEGER")
  let old_a = { ..mk_col("old_name", "VARCHAR"), prop_id: Some(7), }
  e_old.add_column(old_a)
  let e_new = one_col_entity("t1", "a", "INTEGER")
  let renamed = { ..mk_col("new_name", "VARCHAR"), prop_id: Some(7), }
  e_new.add_column(renamed)
  // 两侧 propId 集相等（{7}）：配对使能
  let r = generate_migration(model_with([e_old]), model_with([e_new]))
  chk(r.changes.length() == 1)
  match r.changes[0] {
    DbChange::RenameColumn(table, old_col, new_col) =>
      chk(table == "t1" && old_col == "old_name" && new_col == "new_name")
    _ => abort("expected RenameColumn")
  }
  chk(r.changes[0].change_id() == "gen-rename-column-t1-old_name-to-new_name")
  // min=2 → threshold=1，候选 1 >= 1 → 上游同形旗标行
  chk(r.report.length() == 1)
  chk(
    r.report[0] ==
    "t1: suspiciousMassRename - mass rename candidates, human review required",
  )
}

///|
test "INV-MG2 gen：propId 集不等 → 旗标行 + 配对禁用全部落 add/drop" {
  let e_old = one_col_entity("t1", "a", "INTEGER")
  let c_old = { ..mk_col("old_name", "VARCHAR"), prop_id: Some(7), }
  e_old.add_column(c_old)
  let e_new = one_col_entity("t1", "a", "INTEGER")
  let c_new = { ..mk_col("new_name", "VARCHAR"), prop_id: Some(8), }
  e_new.add_column(c_new)
  let r = generate_migration(model_with([e_old]), model_with([e_new]))
  chk(r.changes.length() == 2)
  // 上游序：rename → add → drop → alter（generateTableChanges 档序）
  chk(r.changes[0] is DbChange::AddColumn(_, _))
  chk(r.changes[1] is DbChange::DropColumn(_, _))
  chk(r.report.length() == 1)
  chk(
    r.report[0] ==
    "t1: propIdSetChanged - propId sets differ (suspected renumbering); pairing disabled, all candidates fall back to add/drop",
  )
}

///|
test "INV-MG3/MG4 gen：mass-rename 阈值旗标行（候选 >= ceil(min/2)）" {
  let e_old = @mdl.OrmEntityModel::new("t1", "t1")
  let e_new = @mdl.OrmEntityModel::new("t1", "t1")
  e_old.add_column(mk_col("id", "INTEGER"))
  e_new.add_column(mk_col("id", "INTEGER"))
  for i in 0..<3 {
    let oc = { ..mk_col("c\{i}", "VARCHAR"), prop_id: Some(i + 10), }
    e_old.add_column(oc)
    let nc = { ..mk_col("n\{i}", "VARCHAR"), prop_id: Some(i + 10), }
    e_new.add_column(nc)
  }
  // min=4，threshold=ceil(4/2)=2，候选 3 >= 2 → 旗标
  let r = generate_migration(model_with([e_old]), model_with([e_new]))
  chk(r.changes.length() == 3)
  chk(r.report.length() == 1)
  chk(
    r.report[0] ==
    "t1: suspiciousMassRename - mass rename candidates, human review required",
  )
}

///|
test "INV-MG5 gen：alterColumn 差位逐位置位（precision/mandatory/default）" {
  let e_old = one_col_entity("t1", "a", "INTEGER")
  let oc = mk_col("b", "VARCHAR")
  oc.precision = Some(20)
  oc.mandatory = false
  e_old.add_column(oc)
  let e_new = one_col_entity("t1", "a", "INTEGER")
  let nc = mk_col("b", "VARCHAR")
  nc.precision = Some(50)
  nc.mandatory = true
  e_new.add_column(nc)
  let r = generate_migration(model_with([e_old]), model_with([e_new]))
  chk(r.changes.length() == 1)
  match r.changes[0] {
    DbChange::AlterColumn(table, col, new_type, new_size, _, new_nullable, _) => {
      chk(table == "t1" && col == "b")
      chk(new_type == "")
      chk(new_size == Some(50))
      chk(new_nullable == Some(false))
    }
    _ => abort("expected AlterColumn")
  }
  chk(r.changes[0].change_type() == "alterColumn")
  chk(r.changes[0].change_id() == "gen-alter-column-t1-b")
}

///|
test "INV-MM3 serializer：migration.xml 固定属性序 + x:schema + description 逐字" {
  let model = DbMigrationModel::new("wi14")
  model.changeset.push(
    DbChange::AddColumn("t1", [
      {
        name: "email",
        col_type: "VARCHAR",
        size: Some(100),
        decimal_digits: None,
        nullable: true,
        primary_key: false,
        default_value: None,
      },
    ]),
  )
  let xml = to_migration_xml(model)
  chk(xml.contains("x:schema=\"/nop/schema/db-migration/migration.xdef\""))
  chk(xml.contains("version=\"wi14\" author=\"gen-migration\""))
  chk(
    xml.contains(
      "description=\"generated from ORM model diff; human review required\"",
    ),
  )
  chk(
    xml.contains("<addColumn id=\"gen-add-column-t1-email\" tableName=\"t1\">"),
  )
  chk(
    xml.contains(
      "<column name=\"email\" type=\"VARCHAR\" size=\"100\" nullable=\"true\"/>",
    ),
  )
  chk(xml.has_suffix("</migration>\n"))
}

///|
test "INV-MC1 15 公开键逐字 + 默认值面" {
  chk(CFG_MIGRATION_ENABLED == "nop.db.migration.enabled")
  chk(CFG_MIGRATION_STARTUP_ENABLED == "nop.db.migration.startup.enabled")
  chk(CFG_MIGRATION_LOCATIONS == "nop.db.migration.locations")
  chk(CFG_MIGRATION_QUERY_SPACES == "nop.db.migration.query-spaces")
  chk(CFG_MIGRATION_FAIL_FAST == "nop.db.migration.fail-fast")
  chk(
    CFG_MIGRATION_STARTUP_FAIL_POLICY == "nop.db.migration.startup-fail-policy",
  )
  chk(
    CFG_MIGRATION_ALLOW_DESTRUCTIVE_ROLLBACK ==
    "nop.db.migration.allow-destructive-rollback",
  )
  chk(CFG_MIGRATION_SQL_ESCAPE_HATCH == "nop.db.migration.sql-escape-hatch")
  chk(CFG_MIGRATION_PARSE_MODE == "nop.db.migration.parse-mode")
  chk(CFG_MIGRATION_LOCATION_MODES == "nop.db.migration.location-modes")
  chk(
    CFG_MIGRATION_CAPTURE_BEFORE_IMAGE ==
    "nop.db.migration.capture-before-image",
  )
  chk(
    CFG_MIGRATION_BEFORE_IMAGE_MAX_ROWS ==
    "nop.db.migration.before-image.max-rows",
  )
  chk(
    CFG_MIGRATION_BEFORE_IMAGE_MAX_BYTES ==
    "nop.db.migration.before-image.max-bytes",
  )
  chk(CFG_MIGRATION_OUT_OF_ORDER == "nop.db.migration.out-of-order")
  chk(CFG_MIGRATION_BASELINE_VERSION == "nop.db.migration.baseline-version")
  let cfg = MigrationEntryConfig::new()
  chk(!cfg.is_enabled())
  chk(!cfg.is_startup_enabled())
  chk(cfg.is_fail_fast())
  chk(cfg.startup_fail_policy == "fail")
  chk(cfg.sql_escape_hatch == "forbid")
  chk(cfg.parse_mode == "strict")
  chk(cfg.capture_before_image == "destructive")
  chk(cfg.before_image_max_rows == "10000")
  chk(cfg.before_image_max_bytes == "1048576")
  chk(cfg.out_of_order == "fail")
  chk(cfg.baseline_version == "")
}

///|
test "INV-MC2 配置接线复用 nop-config 拒绝面（boot/runtime/allow-list/type 零重实现）" {
  // boot 装配期：enabled=abc → var-convert-to-type-fail（TypedConfigVar::check 核）
  let rejs = entry_config_boot_rejections(fn(k) {
    if k == CFG_MIGRATION_ENABLED {
      Some("abc")
    } else {
      None
    }
  })
  chk(rejs.length() == 1)
  chk(rejs[0].code() == "nop.err.api.config.var-convert-to-type-fail")
  chk(rejs[0].key() == CFG_MIGRATION_ENABLED)
  // boot 期 enabled=true 合法 → 零拒绝
  let ok = entry_config_boot_rejections(fn(k) {
    if k == CFG_MIGRATION_ENABLED {
      Some("true")
    } else {
      None
    }
  })
  chk(ok.length() == 0)
  // RuntimeLazy：fail-fast 运行时惰性拒绝
  let lazy_rej = entry_config_runtime_rejection(CFG_MIGRATION_FAIL_FAST, "yes")
  chk(lazy_rej is Some(_))
  chk(lazy_rej.unwrap().code() == "nop.err.api.config.var-convert-to-type-fail")
  // BootEager 键不经运行时面拒绝（惰性契约）
  chk(entry_config_runtime_rejection(CFG_MIGRATION_ENABLED, "abc") is None)
  // 白名单：parse-mode 非法值 → not-allow-list 码复用
  let allow_rej = entry_config_allow_list_rejection(
    CFG_MIGRATION_PARSE_MODE,
    "loose",
  )
  chk(allow_rej is Some(_))
  chk(allow_rej.unwrap().code() == @source.ERR_CONFIG_VALUE_NOT_ALLOW_LIST)
  chk(
    entry_config_allow_list_rejection(CFG_MIGRATION_PARSE_MODE, "strict")
    is None,
  )
  chk(
    entry_config_allow_list_rejection(CFG_MIGRATION_OUT_OF_ORDER, "ignore")
    is None,
  )
  chk(entry_config_allow_list_rejection(CFG_MIGRATION_ENABLED, "x") is None)
  // 列表键结构类别不符 → type-not-same 码复用
  let type_rej = entry_config_type_rejection(
    CFG_MIGRATION_QUERY_SPACES,
    "string",
    "List",
  )
  chk(type_rej is Some(_))
  chk(
    type_rej.unwrap().code() ==
    @source.ERR_CONFIG_VALUE_TYPE_NOT_SAME_AS_DEFINED,
  )
  chk(
    entry_config_type_rejection(CFG_MIGRATION_QUERY_SPACES, "list", "List")
    is None,
  )
}

///|
test "INV-MC3/MC1 exact-string 使能门 + querySpaces 归一（trim/去空白/去重/声明序）" {
  let cfg = MigrationEntryConfig::new()
  cfg.enabled = "TRUE"
  chk(!cfg.is_enabled())
  cfg.enabled = "1"
  chk(!cfg.is_enabled())
  cfg.enabled = "true"
  chk(cfg.is_enabled())
  cfg.query_spaces = ["default", "  default  ", "", "audit"]
  chk(cfg.effective_query_spaces() == ["default", "audit"])
  cfg.locations = ["/migrations", "/migrations"]
  chk(cfg.effective_locations() == ["/migrations"])
}

///|
test "INV-MD3 exit code 表：0/1/2/3 + repair 集合 + merge 保最烈" {
  chk(
    exit_code_for(Some(ERR_DB_MIGRATION_MIGRATION_DIRTY)) ==
    EXIT_REPAIR_REQUIRED,
  )
  chk(
    exit_code_for(Some(ERR_DB_MIGRATION_COMPENSATION_FAILED)) ==
    EXIT_REPAIR_REQUIRED,
  )
  chk(exit_code_for(Some(ERR_DB_MIGRATION_CHECKSUM_MISMATCH)) == EXIT_FAILURE)
  chk(exit_code_for(None) == EXIT_FAILURE)
  chk(merge_exit(EXIT_SUCCESS, EXIT_SUCCESS) == EXIT_SUCCESS)
  chk(merge_exit(EXIT_SUCCESS, EXIT_FAILURE) == EXIT_FAILURE)
  chk(merge_exit(EXIT_FAILURE, EXIT_REPAIR_REQUIRED) == EXIT_REPAIR_REQUIRED)
  chk(merge_exit(EXIT_REPAIR_REQUIRED, EXIT_SUCCESS) == EXIT_REPAIR_REQUIRED)
  chk(merge_exit(EXIT_FAILURE, EXIT_SUCCESS) == EXIT_FAILURE)
  chk(EXIT_USAGE == 2 && EXIT_REPAIR_REQUIRED == 3)
}

///|
test "INV-MD4 validate exit：0 无 ERROR / WARN 不改码 / 3 仅 dirty / 1 其余" {
  chk(validate_exit_code(false, false) == EXIT_SUCCESS)
  chk(validate_exit_code(true, true) == EXIT_REPAIR_REQUIRED)
  chk(validate_exit_code(true, false) == EXIT_FAILURE)
}

///|
test "INV-MD5 失败 JSON doc：M6 固定键序 + 空错误码回退 DB_MIGRATION_EXECUTION_FAILED" {
  let doc = failure_doc_json(
    "default",
    "migrate",
    MODE_APPLY,
    ERR_DB_MIGRATION_MIGRATION_DIRTY,
    "dirty",
    3,
  )
  chk(
    doc ==
    "{\"schemaVersion\":1,\"querySpace\":\"default\",\"command\":\"migrate\",\"mode\":\"apply\",\"success\":false,\"errorCode\":\"nop.err.db-migration.migration-dirty\",\"errorMessage\":\"dirty\",\"exitCode\":3}",
  )
  let fallback = failure_doc_json("q", "plan", MODE_PLAN, "", "boom", 1)
  chk(fallback.contains("\"errorCode\":\"DB_MIGRATION_EXECUTION_FAILED\""))
  chk(fallback.contains("\"command\":\"plan\""))
}

///|
test "INV-MD1 prepare 门：enabled 未使能 → 不执行任何 querySpace、FAILURE、提示行" {
  let cfg = MigrationEntryConfig::new()
  cfg.query_spaces = ["default"]
  let mut calls = 0
  let (code, lines) = run_migration_command(
    Migrate,
    cfg,
    DbMigrationOptions::new(),
    fn(_) {
      calls += 1
      Some({ success: true, error_code: "", error_message: "", })
    },
  )
  chk(code == EXIT_FAILURE)
  chk(calls == 0)
  chk(lines.length() == 1)
  chk(lines[0].contains("the migration path is disabled"))
  chk(lines[0].contains("nop.db.migration.enabled=true"))
}

///|
test "INV-MD2 逐 querySpace 循环 + fail-fast 短路 + merge 保最烈 + options 覆写" {
  let mk = fn() -> MigrationEntryConfig {
    let cfg = MigrationEntryConfig::new()
    cfg.enabled = "true"
    cfg.query_spaces = ["qs1", "qs2", "qs3"]
    cfg
  }
  // 全成功 → 0，三 space 全执行
  let seq : Array[String] = []
  let (c1, _) = run_migration_command(
    Validate,
    mk(),
    DbMigrationOptions::new(),
    fn(qs) {
      seq.push(qs)
      Some({ success: true, error_code: "", error_message: "", })
    },
  )
  chk(c1 == EXIT_SUCCESS)
  chk(seq == ["qs1", "qs2", "qs3"])
  // qs1 失败（非 dirty）+ fail-fast 默认 true → 短路，后续零执行
  let seq2 : Array[String] = []
  let (c2, lines2) = run_migration_command(
    Migrate,
    mk(),
    DbMigrationOptions::new(),
    fn(qs) {
      seq2.push(qs)
      Some({
        success: false,
        error_code: ERR_DB_MIGRATION_CHECKSUM_MISMATCH,
        error_message: "boom",
      })
    },
  )
  chk(c2 == EXIT_FAILURE)
  chk(seq2 == ["qs1"])
  chk(
    lines2[0] ==
    "[db-migration] querySpace=qs1 error=nop.err.db-migration.checksum-mismatch: boom",
  )
  // fail-fast=false → 继续执行；qs1=1 之后 qs2 dirty=3 → merge=3，qs3 仍执行
  let seq3 : Array[String] = []
  let opts = DbMigrationOptions::new()
  opts.fail_fast = Some(false)
  let (c3, _) = run_migration_command(Migrate, mk(), opts, fn(qs) {
    seq3.push(qs)
    if qs == "qs1" {
      Some({
        success: false,
        error_code: ERR_DB_MIGRATION_CHECKSUM_MISMATCH,
        error_message: "x",
      })
    } else if qs == "qs2" {
      Some({
        success: false,
        error_code: ERR_DB_MIGRATION_MIGRATION_DIRTY,
        error_message: "y",
      })
    } else {
      Some({ success: true, error_code: "", error_message: "", })
    }
  })
  chk(c3 == EXIT_REPAIR_REQUIRED)
  chk(seq3 == ["qs1", "qs2", "qs3"])
}

///|
test "INV-MD2/MD5 --json：失败 querySpace 一行失败 JSON doc；三命令词/mode 面" {
  let cfg = MigrationEntryConfig::new()
  cfg.enabled = "true"
  cfg.query_spaces = ["default"]
  let opts = DbMigrationOptions::new()
  opts.json = true
  let (_, lines) = run_migration_command(Plan, cfg, opts, fn(_) {
    Some({ success: false, error_code: "", error_message: "nope", })
  })
  chk(lines.length() == 1)
  chk(lines[0].contains("\"command\":\"plan\""))
  chk(lines[0].contains("\"mode\":\"plan\""))
  chk(lines[0].contains("\"success\":false"))
  chk(lines[0].contains("\"errorCode\":\"DB_MIGRATION_EXECUTION_FAILED\""))
  chk(
    Migrate.command_name() == "migrate" &&
    Plan.command_name() == "plan" &&
    Validate.command_name() == "validate",
  )
  chk(mode_of(Migrate) == "apply")
}

///|
test "INV-ML1/ML2 台账三表名/实体名/必需属性面 + 校验响亮位" {
  chk(HISTORY_TABLE_NAME == "nop_db_migration_history")
  chk(CHANGE_TABLE_NAME == "nop_db_migration_change")
  chk(MARKER_TABLE_NAME == "nop_db_migration_ledger_upgrade")
  chk(HISTORY_ENTITY_NAME == "io.nop.db.migration.entity.NopDbMigrationHistory")
  chk(history_required_props().length() == 14)
  chk(change_required_props().length() == 15)
  chk(marker_required_props().length() == 9)
  // 合法台账模型：三实体齐全 → 静默通过
  let entities = [
    ledger_entity(
      "io.nop.db.migration.entity.NopDbMigrationHistory",
      HISTORY_TABLE_NAME,
      history_required_props(),
    ),
    ledger_entity(
      "io.nop.db.migration.entity.NopDbMigrationChange",
      CHANGE_TABLE_NAME,
      change_required_props(),
    ),
    ledger_entity(
      "io.nop.db.migration.entity.NopDbMigrationLedgerUpgrade",
      MARKER_TABLE_NAME,
      marker_required_props(),
    ),
  ]
  check_ledger_model(entities)
  // 表名不符 → 响亮
  let bad = [
    ledger_entity(
      "io.nop.db.migration.entity.NopDbMigrationHistory",
      "wrong_table",
      history_required_props(),
    ),
  ]
  chk(ledger_check_fails(bad))
  // 缺必需属性 → 响亮
  let short = [
    ledger_entity(
      "io.nop.db.migration.entity.NopDbMigrationHistory",
      HISTORY_TABLE_NAME,
      ["version"],
    ),
  ]
  chk(ledger_check_fails(short))
  // 实体缺失 → 响亮
  chk(ledger_check_fails([]))
}

///|
fn ledger_entity(
  name : String,
  table : String,
  props : Array[String],
) -> @mdl.OrmEntityModel {
  let e = @mdl.OrmEntityModel::new(name, table)
  for p in props {
    let c = @mdl.OrmColumnModel::new(p, "VARCHAR") catch {
      _ => abort("col failed")
    }
    e.add_column(c) catch {
      _ => abort("add failed")
    }
  }
  e
}

///|
fn ledger_check_fails(entities : Array[@mdl.OrmEntityModel]) -> Bool {
  try {
    check_ledger_model(entities)
    false
  } catch {
    _ => true
  }
}

///|
test "INV-ML3 历史行投影 + version 键查询 + 幂等覆盖位" {
  let mgr = MigrationHistoryManager::new()
  let row : NopDbMigrationHistory = {
    version: "V1.0.0__init",
    state: "Completed",
    attempt: 1,
    attempt_kind: "apply",
    apply_attempt: 1,
    change_type: "versioned",
    description: "init",
    checksum: "abc",
    checksum_version: "2",
    installed_on: "2026-12-29T00:00:00",
    installed_by: "nop",
    execution_time: 12,
    error_code: "",
    error_message: "",
  }
  mgr.record(row)
  mgr.record(row)
  chk(mgr.records.length() == 1)
  chk(mgr.get_history("V1.0.0__init") is Some(_))
  chk(mgr.get_history("V9.9.9__none") is None)
  let updated = { ..row, state: "Dirty", }
  mgr.record(updated)
  chk(mgr.records.length() == 1)
  chk(mgr.get_history("V1.0.0__init").unwrap().state == "Dirty")
}

///|
test "INV-MH1 确定性链条：base 前缀 + 四段 step 计划 + oracle 文件集词面" {
  chk(base_version_prefix("wi14-0.6.0") == "wi14")
  chk(base_version_prefix("1.0.0") == "1")
  chk(base_version_prefix("plain") == "plain")
  let steps = migrate_h2_chain_steps("wi14-0.6.0")
  chk(steps.length() == 4)
  chk(steps[0] == "gen-migration empty->baseline migrations/wi14.migration.xml")
  chk(
    steps[1] ==
    "gen-migration baseline->model migrations/wi14-0.6.0.migration.xml",
  )
  chk(
    steps[2] ==
    "db-migration migrate --locations /migrations --query-space default",
  )
  chk(steps[3].contains("INFORMATION_SCHEMA"))
  chk(steps[3].contains("NOP_DB_MIGRATION%"))
}

///|
test "INV-MH2 归一化 schema 闭包投影：台账表行剔除 + 段拼接确定性" {
  chk(is_ledger_table("NOP_DB_MIGRATION_HISTORY"))
  chk(is_ledger_table("nop_db_migration_change"))
  chk(!is_ledger_table("sys_user"))
  let schema = project_normalized_schema(
    [
      ["SYS_USER", "ID", "1", "NO", "BIGINT"],
      ["NOP_DB_MIGRATION_HISTORY", "VERSION", "1", "NO", "VARCHAR"],
    ],
    [["SYS_USER", "PRIMARY_KEY", "PK_SYS_USER", "ID"]],
  )
  chk(schema.contains("[columns]\nSYS_USER\tID\t1\tNO\tBIGINT\n"))
  chk(!schema.contains("NOP_DB_MIGRATION"))
  chk(
    schema.has_suffix(
      "[table_constraints]\nSYS_USER\tPRIMARY_KEY\tPK_SYS_USER\tID\n",
    ),
  )
}

///|
test "INV-MH3 方言 carrier 判定：h2=run、其余 not-run(host-unavailable)" {
  chk(migrate_channel_status("h2") == "run")
  chk(migrate_channel_status("mysql") == "not-run(host-unavailable)")
  chk(migrate_channel_status("Oracle") == "not-run(host-unavailable)")
}

///|
