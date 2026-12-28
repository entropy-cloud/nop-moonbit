/// nop-dbtool/migration：迁移历史表投影——上游探针钉同包头注：
/// `ledger/MigrationLedgerModel.java`（HISTORY_TABLE_NAME=nop_db_migration_history /
/// CHANGE_TABLE_NAME=nop_db_migration_change / MARKER_TABLE_NAME=nop_db_migration_
/// ledger_upgrade + 实体名/必需属性面校验）+ `entity/NopDbMigrationHistory.java`
/// （必需属性族 = HISTORY_REQUIRED_PROPS）+ `core/MigrationHistoryManager.java`
/// （历史行投影管理面）。
///
/// INV-ML1（三表名/实体名封闭面）：表名与实体名常量逐字；ledger upgrade/repair
/// 语义不在投影范围（Closed Adjudication 排除族）——只投影名称/形状/必需属性
/// 校验面。
/// INV-ML2（必需属性校验）：HISTORY 14 必需属性 / CHANGE 15 / MARKER 9 逐字清单；
///   按实体名定位实体、表名比对不符或属性缺失 → 响亮 DbToolError::
///   EUnsupportedOp（requireEntity/requireColumn 语义投影；orm 模型装载 = 宿主）。
/// INV-ML3（历史行封闭载体）：NopDbMigrationHistory 行投影 = 必需属性闭包，
///   记录构造与查询键（version 维度）由本包确定性承载；SQL/事务 = 宿主。

///|
/// 台账表名（INV-ML1 逐字）。
pub const HISTORY_TABLE_NAME : String = "nop_db_migration_history"

///|
pub const CHANGE_TABLE_NAME : String = "nop_db_migration_change"

///|
pub const MARKER_TABLE_NAME : String = "nop_db_migration_ledger_upgrade"

///|
/// 台账实体名（MigrationLedgerModel 逐字）。
pub const HISTORY_ENTITY_NAME : String = "io.nop.db.migration.entity.NopDbMigrationHistory"

///|
pub const CHANGE_ENTITY_NAME : String = "io.nop.db.migration.entity.NopDbMigrationChange"

///|
pub const MARKER_ENTITY_NAME : String = "io.nop.db.migration.entity.NopDbMigrationLedgerUpgrade"

///|
/// HISTORY_REQUIRED_PROPS 逐字（14 项）。
pub fn history_required_props() -> Array[String] {
  [
    "version", "state", "attempt", "attemptKind", "applyAttempt", "type", "description",
    "checksum", "checksumVersion", "installedOn", "installedBy", "executionTime",
    "errorCode", "errorMessage",
  ]
}

///|
/// CHANGE_REQUIRED_PROPS 逐字（15 项）。
pub fn change_required_props() -> Array[String] {
  [
    "version", "attempt", "changeId", "runKind", "applyAttempt", "changeOrder", "changeType",
    "state", "checksum", "checksumVersion", "executionTime", "errorCode", "errorMessage",
    "compensatedByAttempt", "installedOn",
  ]
}

///|
/// MARKER_REQUIRED_PROPS 逐字（9 项）。
pub fn marker_required_props() -> Array[String] {
  [
    "id", "stage", "sourceTableName", "sourceShape", "startedOn", "updatedOn", "sourceRowCount",
    "mappedRowCount", "detail",
  ]
}

///|
/// 台账模型校验投影（MigrationLedgerModel 构造期校验同构，INV-ML2）：按实体
/// 名定位三实体、比对表名、逐一检查必需属性存在（列名 = prop 名投影，meta
/// normalize 先例同形按原样比对）；任一不符 → 响亮。通过 = 静默返回。
pub fn check_ledger_model(
  entities : Array[@mdl.OrmEntityModel],
) -> Unit raise @meta.DbToolError {
  let _ = check_ledger_entity(
    entities,
    HISTORY_ENTITY_NAME,
    HISTORY_TABLE_NAME,
    history_required_props(),
  )
  let _ = check_ledger_entity(
    entities,
    CHANGE_ENTITY_NAME,
    CHANGE_TABLE_NAME,
    change_required_props(),
  )
  let _ = check_ledger_entity(
    entities,
    MARKER_ENTITY_NAME,
    MARKER_TABLE_NAME,
    marker_required_props(),
  )
}

///|
fn check_ledger_entity(
  entities : Array[@mdl.OrmEntityModel],
  entity_name : String,
  table_name : String,
  required_props : Array[String],
) -> @mdl.OrmEntityModel raise @meta.DbToolError {
  for entity in entities {
    if entity.name == entity_name {
      if entity.table_name != table_name {
        raise @meta.DbToolError::EUnsupportedOp(
          "ledger entity \{entity_name} table mismatch: \{entity.table_name} != \{table_name}",
        )
      }
      for prop in required_props {
        if find_prop(entity, prop) is None {
          raise @meta.DbToolError::EUnsupportedOp(
            "ledger entity \{entity_name} missing required prop \{prop}",
          )
        }
      }
      return entity
    }
  }
  raise @meta.DbToolError::EUnsupportedOp(
    "ledger entity not found: \{entity_name}",
  )
}

///|
/// prop 定位投影（requireColumn/IColumnModel code 面；列 code = prop 名同键）。
fn find_prop(
  entity : @mdl.OrmEntityModel,
  prop : String,
) -> @mdl.OrmColumnModel? {
  for col in entity.columns {
    if col.name == prop {
      return Some(col)
    }
  }
  None
}

///|
/// 历史行封闭载体（NopDbMigrationHistory 必需属性投影，INV-ML3）。
#derive(Eq, @debug.Debug)
pub(all) struct NopDbMigrationHistory {
  version : String
  state : String
  attempt : Int32
  attempt_kind : String
  apply_attempt : Int32
  change_type : String
  description : String
  checksum : String
  checksum_version : String
  installed_on : String
  installed_by : String
  execution_time : Int32
  error_code : String
  error_message : String
}

///|
/// 历史记录管理投影（MigrationHistoryManager 纯逻辑面：行构造 + version 键
/// 查询；持久化/查询执行 = 宿主注入闭包）。
#derive(Eq, @debug.Debug)
pub(all) struct MigrationHistoryManager {
  mut records : Array[NopDbMigrationHistory]
}

///|
pub fn MigrationHistoryManager::new() -> MigrationHistoryManager {
  { records: [], }
}

///|
/// 记录一条历史行（声明序追加；重复 version 幂等覆盖位 = 上游 record 按主键
/// update 语义投影）。
pub fn MigrationHistoryManager::record(
  self : MigrationHistoryManager,
  row : NopDbMigrationHistory,
) -> Unit {
  for i, existing in self.records {
    if existing.version == row.version {
      self.records[i] = row
      return
    }
  }
  self.records.push(row)
}

///|
/// 按 version 键查询（getHistory 投影）。
pub fn MigrationHistoryManager::get_history(
  self : MigrationHistoryManager,
  version : String,
) -> NopDbMigrationHistory? {
  for row in self.records {
    if row.version == version {
      return Some(row)
    }
  }
  None
}
