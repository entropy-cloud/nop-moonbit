/// nop-dbtool/migration：migrate/plan/validate 三命令语义投影 + 失败码映射——
/// 上游探针钉同包头注：`nop-runner/nop-cli-core/src/main/java/io/nop/cli/commands/`
/// `CliDbMigrationMigrateCommand.java` / `CliDbMigrationPlanCommand.java` /
/// `CliDbMigrationValidateCommand.java` / `AbstractDbMigrationCommand.java`
/// （prepare 门 / runForQuerySpaces 逐 querySpace 循环 + fail-fast 短路 + 失败
/// JSON doc M6 固定键序）+ `DbMigrationOptions.java`（--locations/--query-space
/// 等共享参数面）+ `DbMigrationExitCodes.java`（0/1/USAGE/3 + exitCodeFor/
/// merge）+ `nop-persistence/nop-db-migration/.../DbMigrationErrors.java`（错误码
/// 族字符串）。
///
/// INV-MD1（prepare 门）：命令从不隐式使能迁移路径——`nop.db.migration.enabled`
///   非 exact-"true" → 输出使能提示、不执行任何 querySpace、返回 FAILURE（上游
///   AbstractDbMigrationCommand.prepare 逐位；enabled 缺 contextFactory 面 = 宿主
///   装配，注入闭包承载）。
/// INV-MD2（逐 querySpace 循环）：querySpaces 序 = 配置序；逐个执行注入的
///   engine 闭包；exit code 按 merge 保最烈（REPAIR_REQUIRED 永不被降级）；
///   fail-fast=true 时首个非 SUCCESS 短路余下 querySpace（D9）。
/// INV-MD3（exit code 表）：0 SUCCESS / 1 FAILURE / 2 USAGE（picocli 使用错面）/
///   3 REPAIR_REQUIRED——仅 migration-dirty、compensation-failed 两码触发 3
///   （REPAIR_REQUIRED_ERRORS 集合逐字）；merge：任一 3 → 3，否则首个非 0。
/// INV-MD4（validate exit）：0 = 无 ERROR（WARN 不改码）；3 = 仅 DIRTY_MIGRATION
///   类 ERROR；1 = 其余 ERROR（CliDbMigrationValidateCommand.exitCodeOf）。
/// INV-MD5（失败 JSON doc M6 固定键序）：schemaVersion=1, querySpace, command,
///   mode, success=false, errorCode（空回退 DB_MIGRATION_EXECUTION_FAILED）,
///   errorMessage, exitCode——一行一个 querySpace；--json 未开不打印。
/// INV-MD6（--fake/--dry-run/--sql 使用错面）：fake 无 version / version 无 fake /
///   fake+dry-run 互斥 / sql 无 dry-run → USAGE（migrate call 前置检查逐位）。

///|
/// 退出码表（DbMigrationExitCodes 逐字）。
pub const EXIT_SUCCESS : Int32 = 0

///|
pub const EXIT_FAILURE : Int32 = 1

///|
pub const EXIT_USAGE : Int32 = 2

///|
pub const EXIT_REPAIR_REQUIRED : Int32 = 3

///|
/// 错误码族（DbMigrationErrors.java 字符串逐字；本投影面内引用位）。
pub const ERR_DB_MIGRATION_EXECUTION_FAILED : String = "nop.err.db-migration.execution-failed"

///|
pub const ERR_DB_MIGRATION_MIGRATION_DIRTY : String = "nop.err.db-migration.migration-dirty"

///|
pub const ERR_DB_MIGRATION_COMPENSATION_FAILED : String = "nop.err.db-migration.compensation-failed"

///|
pub const ERR_DB_MIGRATION_CHECKSUM_MISMATCH : String = "nop.err.db-migration.checksum-mismatch"

///|
pub const ERR_DB_MIGRATION_FILE_NOT_FOUND : String = "nop.err.db-migration.file-not-found"

///|
pub const ERR_DB_MIGRATION_DUPLICATE_CHANGE_ID : String = "nop.err.db-migration.duplicate-change-id"

///|
pub const ERR_DB_MIGRATION_ENTRY_CONFIG_INVALID : String = "nop.err.db-migration.entry-config-invalid"

///|
/// 失败 doc 信封（MigrationJson.SCHEMA_VERSION=1）。
pub const MIGRATION_JSON_SCHEMA_VERSION : Int32 = 1

///|
/// 命令词与 mode 词（MigrationJson.MODE_* 逐字）。
pub const MODE_PLAN : String = "plan"

///|
pub const MODE_DRY_RUN : String = "dry-run"

///|
pub const MODE_APPLY : String = "apply"

///|
/// exitCodeFor 投影（INV-MD3）：REPAIR_REQUIRED_ERRORS 集合内 → 3，否则 1。
pub fn exit_code_for(error_code : String?) -> Int32 {
  match error_code {
    Some(code) =>
      if code == ERR_DB_MIGRATION_MIGRATION_DIRTY ||
        code == ERR_DB_MIGRATION_COMPENSATION_FAILED {
        return EXIT_REPAIR_REQUIRED
      }
    None => ()
  }
  EXIT_FAILURE
}

///|
/// merge 投影（INV-MD3）：repair-required 永不降级。
pub fn merge_exit(current : Int32, next : Int32) -> Int32 {
  if current == EXIT_REPAIR_REQUIRED || next == EXIT_REPAIR_REQUIRED {
    return EXIT_REPAIR_REQUIRED
  }
  if current == EXIT_SUCCESS {
    return next
  }
  current
}

///|
/// validate 退出码（exitCodeOf 投影，INV-MD4）。
pub fn validate_exit_code(
  has_errors : Bool,
  only_dirty_migration : Bool,
) -> Int32 {
  if !has_errors {
    return EXIT_SUCCESS
  }
  if only_dirty_migration {
    return EXIT_REPAIR_REQUIRED
  }
  EXIT_FAILURE
}

///|
/// 失败 JSON 文档（failureDoc M6 固定键序，INV-MD5）→ 确定性 JSON 行文本。
pub fn failure_doc_json(
  query_space : String,
  command : String,
  mode : String,
  error_code : String,
  error_message : String,
  exit_code : Int32,
) -> String {
  let code = if error_code == "" {
    "DB_MIGRATION_EXECUTION_FAILED"
  } else {
    error_code
  }
  "{\"schemaVersion\":\{MIGRATION_JSON_SCHEMA_VERSION},\"querySpace\":\"\{json_escape(query_space)}\",\"command\":\"\{json_escape(command)}\",\"mode\":\"\{json_escape(mode)}\",\"success\":false,\"errorCode\":\"\{json_escape(code)}\",\"errorMessage\":\"\{json_escape(error_message)}\",\"exitCode\":\{exit_code}}"
}

///|
fn json_escape(s : String) -> String {
  let buf = StringBuilder()
  for ch in s {
    match ch {
      '"' => buf.write_string("\\\"")
      '\\' => buf.write_string("\\\\")
      '\n' => buf.write_string("\\n")
      '\r' => buf.write_string("\\r")
      '\t' => buf.write_string("\\t")
      _ => buf.write_char(ch)
    }
  }
  buf.to_string()
}

///|
/// 共享命令选项面（DbMigrationOptions 投影：--query-space 可重复归一、
/// --locations 可重复覆盖、--fail-fast、--json；其余上游 option 逐字面登记在
/// README 降级表）。
#derive(Eq, @debug.Debug)
pub(all) struct DbMigrationOptions {
  mut query_spaces : Array[String]
  mut locations : Array[String]
  mut fail_fast : Bool?
  mut json : Bool
}

///|
pub fn DbMigrationOptions::new() -> DbMigrationOptions {
  { query_spaces: [], locations: [], fail_fast: None, json: false, }
}

///|
/// 选项覆写投影（options.applyTo 语义）：CLI 显式值覆盖入口配置；fail-fast
/// None = 不覆写。
pub fn apply_options(
  config : MigrationEntryConfig,
  options : DbMigrationOptions,
) -> Unit {
  for qs in options.query_spaces {
    config.query_spaces.push(qs)
  }
  for loc in options.locations {
    config.locations.push(loc)
  }
  match options.fail_fast {
    Some(v) => config.fail_fast = if v { "true" } else { "false" }
    None => ()
  }
}

///|
/// 单 querySpace 执行结果（引擎结果投影：成功位 + 错误码 + 错误消息；引擎 =
/// 注入闭包，宿主承载真实连接/ledger，本包零执行）。
#derive(Eq, @debug.Debug)
pub(all) struct CommandOutcome {
  success : Bool
  error_code : String
  error_message : String
}

///|
/// 三命令词封闭面。
#derive(Eq, @debug.Debug)
pub(all) enum MigrationCommand {
  Migrate
  Plan
  Validate
}

///|
pub fn MigrationCommand::command_name(self : MigrationCommand) -> String {
  match self {
    Migrate => "migrate"
    Plan => "plan"
    Validate => "validate"
  }
}

///|
/// 命令执行投影（INV-MD1/MD2/MD5）：prepare 门 → 逐 querySpace 引擎闭包 →
/// merge 保最烈 → fail-fast 短路。返回（exitCode, 每-querySpace 事件行序列）。
/// 引擎 = 注入闭包 `(querySpace) -> CommandOutcome?`：None = 命令级失败形（上游
/// 抛 NopException 位，exit 由 exit_code_for 承载）；事件行 = stdout/stderr 行
/// 投影（text 形 `[db-migration] …` 前缀；json=true 时失败 querySpace 追加一行
/// 失败 JSON doc）。
pub fn run_migration_command(
  command : MigrationCommand,
  config : MigrationEntryConfig,
  options : DbMigrationOptions,
  engine : (String) -> CommandOutcome?,
) -> (Int32, Array[String]) {
  let lines : Array[String] = []
  // prepare 门（INV-MD1）
  apply_options(config, options)
  if !config.is_enabled() {
    lines.push(
      "[db-migration] the migration path is disabled: set nop.db.migration.enabled=true to use the db-migration commands (the command never enables it implicitly)",
    )
    return (EXIT_FAILURE, lines)
  }
  let fail_fast = match options.fail_fast {
    Some(v) => v
    None => config.is_fail_fast()
  }
  let mut exit_code = EXIT_SUCCESS
  for query_space in config.effective_query_spaces() {
    match engine(query_space) {
      None => {
        // 命令级失败形：typed 错误码未知 → FAILURE；JSON doc 打印位（INV-MD5）
        let thrown = EXIT_FAILURE
        if options.json {
          lines.push(
            failure_doc_json(
              query_space,
              command.command_name(),
              mode_of(command),
              ERR_DB_MIGRATION_EXECUTION_FAILED,
              "migration engine failed",
              thrown,
            ),
          )
        } else {
          lines.push(
            "[db-migration] querySpace=\{query_space} error=\{ERR_DB_MIGRATION_EXECUTION_FAILED}",
          )
        }
        exit_code = merge_exit(exit_code, thrown)
      }
      Some(outcome) => {
        let per = if outcome.success {
          EXIT_SUCCESS
        } else {
          exit_code_for(some_if_nonempty(outcome.error_code))
        }
        if options.json && !outcome.success {
          lines.push(
            failure_doc_json(
              query_space,
              command.command_name(),
              mode_of(command),
              outcome.error_code,
              outcome.error_message,
              per,
            ),
          )
        } else if !outcome.success {
          lines.push(
            "[db-migration] querySpace=\{query_space} error=\{outcome.error_code}: \{outcome.error_message}",
          )
        } else {
          lines.push(
            "[db-migration] querySpace=\{query_space} \{command.command_name()} executed=1 success=true",
          )
        }
        exit_code = merge_exit(exit_code, per)
      }
    }
    if exit_code != EXIT_SUCCESS && fail_fast {
      break
    }
  }
  (exit_code, lines)
}

///|
fn some_if_nonempty(code : String) -> String? {
  if code == "" {
    None
  } else {
    Some(code)
  }
}

///|
fn mode_of(command : MigrationCommand) -> String {
  match command {
    Migrate => MODE_APPLY
    Plan => MODE_PLAN
    Validate => MODE_PLAN
  }
}
