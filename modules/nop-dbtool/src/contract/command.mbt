/// nop-dbtool/contract：CLI 命令面投影（Closed Adjudication ①）——镜像
/// nop-cli-core 实名命令名（pin 树全树 grep `CliDbTool` 零命中——无该命令族，
/// 真面逐文件实名）：`CliReverseDbCommand.java`（picocli name="reverse-db"）、
/// `CliGenMigrationCommand.java`（name="gen-migration"）、迁移族
/// `CliDbMigration{Migrate,Plan,Validate,Generate,...}Command.java`
/// （父命令 db-migration，子命令 migrate/plan/validate/generate——
/// AbstractDbMigrationCommand.java:40 「db-migration subcommands」+ 各
/// @Command name 逐字）+ `DbMigrationExitCodes.java`。
///
/// INV-CC1（命令词逐字）：命令名常量 = 上游 picocli name 位逐字投影，零发明。
/// INV-CC2（迁移命令零重做 wire，Closed Adjudication ③）：退出码/失败 doc
///   面 = WI3 已交付 migration 包（exit_code_for/merge_exit/
///   validate_exit_code/EXIT_*）直接消费，本面只挂命令名键位。
/// INV-CC3（排除面）：CliDiffCommand = 通用 JsonDiffer 面不入本表；
///   CliExportDbCommand/CliImportDbCommand（batch 面）与宿主 CLI 封装排除
///   （Closed Adjudication ⑦）。
/// INV-CC4（reverse-db 命令参数面锚）：--ignoreUnknownType/--ignoreKey/
///   catalog/schema/table 参数词（CliReverseDbCommand.java L28-L84）逐字
///   声明位；JDBC 连接执行 = 宿主。

///|
/// CLI 命令词（INV-CC1，上游 picocli name 位逐字）。
pub const CLI_CMD_REVERSE_DB : String = "reverse-db"

///|
pub const CLI_CMD_GEN_MIGRATION : String = "gen-migration"

///|
pub const CLI_CMD_DB_MIGRATION : String = "db-migration"

///|
/// db-migration 子命令词（CliDbMigration*Command @Command name 逐字）。
pub const CLI_SUB_MIGRATE : String = "migrate"

///|
pub const CLI_SUB_PLAN : String = "plan"

///|
pub const CLI_SUB_VALIDATE : String = "validate"

///|
pub const CLI_SUB_GENERATE : String = "generate"

///|
/// reverse-db 命令参数词（INV-CC4，CliReverseDbCommand.java 逐字）。
pub const CLI_OPT_IGNORE_UNKNOWN_TYPE : String = "--ignoreUnknownType"

///|
pub const CLI_OPT_IGNORE_KEY : String = "--ignoreKey"

///|
/// dbtool CLI 命令注册面（INV-CC1/CC2/CC3）：实名命令词表（排除面不入表）；
/// 迁移族以父命令 + 子命令序承载。
pub fn cli_dbtool_commands() -> Array[String] {
  [CLI_CMD_REVERSE_DB, CLI_CMD_GEN_MIGRATION, CLI_CMD_DB_MIGRATION]
}

///|
/// db-migration 子命令词表（INV-CC1）。
pub fn cli_db_migration_subcommands() -> Array[String] {
  [CLI_SUB_MIGRATE, CLI_SUB_PLAN, CLI_SUB_VALIDATE, CLI_SUB_GENERATE]
}

///|
/// 退出码投影（INV-CC2，wire WI3 exit_code_for 零重做）。
pub fn cli_exit_code_for(error_code : String?) -> Int32 {
  @mig.exit_code_for(error_code)
}

///|
/// 退出码 merge 投影（INV-CC2，wire WI3 merge_exit 零重做）。
pub fn cli_merge_exit(current : Int32, next : Int32) -> Int32 {
  @mig.merge_exit(current, next)
}

///|
/// validate 退出码投影（INV-CC2，wire WI3 validate_exit_code 零重做）。
pub fn cli_validate_exit_code(
  has_errors : Bool,
  only_dirty_migration : Bool,
) -> Int32 {
  @mig.validate_exit_code(has_errors, only_dirty_migration)
}
