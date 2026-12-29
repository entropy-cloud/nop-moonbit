/// nop-dbtool/contract：reverse-db 边界（Closed Adjudication ④）——
/// `oracle-reverse` reverse-helper 方言语义面 + 不支持项显式拒绝（fail-closed）。
///
/// 上游锚：`nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/
/// oracle-reverse.dialect.xml`（`x:extends="oracle.dialect.xml"`；features
/// alterColumnRequiresFullDefinition="true"、supportDdlTransaction="false"；
/// sqlDataTypes DATE→stdSqlType DATETIME 显式覆盖）+ `CliReverseDbCommand.java`
/// （L28-L84：--ignoreUnknownType/--ignoreKey/catalog/schema/table 参数面）。
/// **上游无 oracle-reverse reverse-helper 显式拒绝命令面**（pin 树 dbtool/cli
/// java grep 零）——拒绝面 = 本 WI fail-closed DELTA 投影，词表 = WI1 21 项
/// 登记中 `oracle-reverse` 单项（special-store es 与 capability-mixin 不入本
/// 面；oracle proper = 接受面，非本拒绝对象）——lesson-15 逐分支登记形。
///
/// INV-RV1（词表单项）：`reverse_db_dialect` 只接受 `oracle-reverse`；词表外
///   方言名（含 oracle/es/mixin）→ DbToolError::EUnsupportedOp fail-closed
///   显式拒绝，绝不静默回退。
/// INV-RV2（语义锚逐位）：oracle-reverse 形 = alter_column_requires_full_
///   definition=true、support_ddl_transaction=false、DATE→DATETIME remap
///   （oracle-reverse.dialect.xml 三位逐字）；kind 钉 reverse-helper（wire
///   nop-orm-model ddl/dialect.mbt L264-L268 reverse-helper kind）。
/// INV-RV3（DDL 拒绝面）：reverse-helper 非 DDL face（INV-DD2）——DDL 发射
///   尝试经 `reverse_ddl_reject` 显式拒绝（wire DdlDialect::require_ddl_face
///   守卫位，fail-closed）；逆向内省（remap 面）不受影响。
/// INV-RV4（remap 单项）：`remap_reverse_native` 仅对 remap 在场方言做 DATE→
///   DATETIME 逐字重映射，其余名原样（xml sqlDataTypes 单条目投影）。

///|
/// reverse-db 方言语义面（INV-RV1/RV2）。ddl 位 = wire 已交付 DdlDialect
/// （kind/quote_ident 消费），本包不重建方言表。
pub(all) struct ReverseDialect {
  name : String
  kind : String
  alter_column_requires_full_definition : Bool
  support_ddl_transaction : Bool
  date_to_datetime_remap : Bool
  ddl : @ddl.DdlDialect
}

///|
/// reverse-db 词表（INV-RV1，WI1 单项：special-store es 与 capability-mixin
/// 不入本面）。
pub fn reverse_db_vocabulary() -> Array[String] {
  ["oracle-reverse"]
}

///|
/// oracle-reverse 语义锚（INV-RV2 三位逐字：oracle-reverse.dialect.xml
/// features + sqlDataTypes）。
pub const REVERSE_ALTER_COLUMN_REQUIRES_FULL_DEFINITION : Bool = true

///|
pub const REVERSE_SUPPORT_DDL_TRANSACTION : Bool = false

///|
/// DATE→DATETIME 重映射对（INV-RV4）。
pub const REVERSE_REMAP_FROM : String = "DATE"

///|
pub const REVERSE_REMAP_TO : String = "DATETIME"

///|
/// reverse-db 方言解析（INV-RV1）：词表单项门 + wire ddl_dialect kind 钉
/// reverse-helper；词表外任何方言名 fail-closed EUnsupportedOp。
pub fn reverse_db_dialect(
  name : String,
) -> ReverseDialect raise @meta.DbToolError {
  for item in reverse_db_vocabulary() {
    if item == name {
      return resolve_reverse(name)
    }
  }
  raise @meta.DbToolError::EUnsupportedOp(
    "dialect \{name} not in reverse-db vocabulary (oracle-reverse only)",
  )
}

///|
/// 词表内解析（INV-RV2）：kind 钉 reverse-helper 位（nop-orm-model
/// ddl/dialect.mbt L264-L268），语义三位逐字锚。
fn resolve_reverse(name : String) -> ReverseDialect raise @meta.DbToolError {
  let d = @ddl.ddl_dialect(name) catch {
    err => raise @meta.DbToolError::EModelFailed(cause=err)
  }
  if d.kind != "reverse-helper" {
    raise @meta.DbToolError::EUnsupportedOp(
      "dialect \{name} kind=\{d.kind} is not a reverse-helper face",
    )
  }
  {
    name: d.name,
    kind: d.kind,
    alter_column_requires_full_definition: REVERSE_ALTER_COLUMN_REQUIRES_FULL_DEFINITION,
    support_ddl_transaction: REVERSE_SUPPORT_DDL_TRANSACTION,
    date_to_datetime_remap: true,
    ddl: d,
  }
}

///|
/// 逆向原生类型重映射（INV-RV4）：remap 在场方言 DATE→DATETIME 逐字，其余
/// 原样返回（xml sqlDataTypes 单条目投影；大小写敏感逐字位）。
pub fn remap_reverse_native(d : ReverseDialect, native_type : String) -> String {
  if d.date_to_datetime_remap && native_type == REVERSE_REMAP_FROM {
    return REVERSE_REMAP_TO
  }
  native_type
}

///|
/// DDL 发射显式拒绝（INV-RV3）：reverse-helper 非 DDL face——wire
/// DdlDialect::require_ddl_face 守卫位并折入 DbToolError::EUnsupportedOp
/// （fail-closed 显式拒绝形，上游无对应命令面 = DELTA 投影）；oracle proper
/// （real-db kind）不受本面拒绝。
pub fn reverse_ddl_reject(d : ReverseDialect) -> Unit raise @meta.DbToolError {
  d.ddl.require_ddl_face() catch {
    _ =>
      raise @meta.DbToolError::EUnsupportedOp(
        "reverse-db dialect \{d.name} kind=\{d.kind} does not support DDL emission (reverse-helper is introspection-only)",
      )
  }
}
