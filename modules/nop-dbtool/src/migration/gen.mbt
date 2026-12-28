/// nop-dbtool/migration：gen-migration old→new 差分投影——上游探针钉同包头注：
/// `gen/MigrationChangeGenerator.java`（generate/toMigrationXml：表 create/drop +
/// 列 add/alter/drop + 确定性 propId-identity renameColumn + report 行；永不连库、
/// 输出待人工 review）+ `nop-dbtool-core/.../diff/ColumnRenamePairing.java`（fork
/// 增强配对核：propId 集相等门 + 唯一 propId 索引 + 类型兼容候选 + mass-rename
/// 阈值 ceil(min(old,new)/2)）。
///
/// INV-MG1（消费 WI2 diff 面）：表级 create/drop 档由 `@ddl.diff_models` 封闭
///   DiffOp（AddTable/DropTable）驱动；列级 add/drop/alter = ColumnRenamePairing
///   code 索引 + propId 配对面（列族操作在上游走 pairing 而非 DDL diff，本投影
///   同构：rename 从 add/drop 集移除后才发布终集）。
/// INV-MG2（propId 配对门）：候选 = 两侧唯一（非 0）propId 相等、code 不同、
///   类型兼容（stdSqlType 相等 + precision/scale 不收缩）；propId 集不等（0 值
///   不进门）→ report 旗标 `propIdSetChanged`，配对禁用，全部候选落 add/drop。
/// INV-MG3（mass-rename 旗标）：候选数 ≥ ceil(min(old,new)/2) 且 >0 →
///   report 旗标 `suspiciousMassRename`。
/// INV-MG4（report 行）：旗标行格式逐字投影（英文前缀 + 确定性说明）；仅旗标
///   时产 report 行，否则 report 为空。
/// INV-MG5（零 I/O）：只产 change 条目与 report 行，不连库不执行（上游 javadoc
///   逐字面）；AlterColumn 仅在 newType/newSize/newDecimalDigits/newNullable/
///   newDefaultValue 有差时置位（generateTableChanges 逐位）。

///|
/// 生成结果（MigrationGenerationResult 投影：changes + report + diagnostics）。
#derive(Eq, @debug.Debug)
pub(all) struct MigrationGenerationResult {
  changes : Array[DbChange]
  report : Array[String]
  diagnostics : Array[String]
}

///|
/// 旗标词逐字（ColumnRenamePairing.FLAG_*）。
pub const FLAG_PROP_ID_SET_CHANGED : String = "propIdSetChanged"

///|
pub const FLAG_SUSPICIOUS_MASS_RENAME : String = "suspiciousMassRename"

///|
/// gen-migration 差分投影（INV-MG1~MG5）：old → new 的确定性 change 条目 +
/// report 行。受检模型错误并入 DbToolError 单谱系（EModelFailed，sync 先例）。
pub fn generate_migration(
  old_model : @mdl.OrmModel,
  new_model : @mdl.OrmModel,
) -> MigrationGenerationResult raise @meta.DbToolError {
  let result : MigrationGenerationResult = {
    changes: [],
    report: [],
    diagnostics: [],
  }
  let ops = @ddl.diff_models(old_model, new_model) catch {
    err => raise @meta.DbToolError::EModelFailed(cause=err)
  }
  for op in ops {
    match op {
      @ddl.AddTable(entity) =>
        result.changes.push(
          DbChange::CreateTable(entity.table_name, column_defs(entity)),
        )
      @ddl.DropTable(table) => result.changes.push(DbChange::DropTable(table))
      _ => ()
    }
  }
  // 共享表：列级 pairing（INV-MG1 列族 = pairing 面）
  for new_entity in new_model.entities {
    match find_entity(old_model, new_entity.table_name) {
      Some(old_entity) => generate_table_changes(old_entity, new_entity, result)
      None => ()
    }
  }
  result
}

///|
fn find_entity(
  model : @mdl.OrmModel,
  table_name : String,
) -> @mdl.OrmEntityModel? {
  for entity in model.entities {
    if entity.table_name == table_name {
      return Some(entity)
    }
  }
  None
}

///|
/// 列级 change 投影（generateTableChanges + ColumnRenamePairing.pair 逐句）。
fn generate_table_changes(
  old_entity : @mdl.OrmEntityModel,
  new_entity : @mdl.OrmEntityModel,
  result : MigrationGenerationResult,
) -> Unit {
  let table = new_entity.table_name
  let old_cols = old_entity.columns
  let new_cols = new_entity.columns
  // code 索引（LinkedHashMap 保序投影：按声明序）
  let dropped : Array[@mdl.OrmColumnModel] = []
  let altered : Array[@mdl.OrmColumnModel] = []
  let added : Array[@mdl.OrmColumnModel] = []
  for old_col in old_cols {
    match find_by_code(new_cols, old_col.name) {
      None => dropped.push(old_col)
      Some(new_col) => if is_altered(old_col, new_col) { altered.push(old_col) }
    }
  }
  for new_col in new_cols {
    if find_by_code(old_cols, new_col.name) is None {
      added.push(new_col)
    }
  }
  // propId 唯一索引（uniqueIndexByPropId：0 值不进门、重复 propId 歧义不配对）
  let old_by_id = unique_index_by_prop_id(old_cols)
  let candidates : Array[(String, String)] = []
  for new_col in added {
    match new_col.prop_id {
      Some(pid) =>
        if pid != 0 {
          match old_by_id.get(pid) {
            Some(old_col) =>
              if !(old_col.name == new_col.name) &&
                is_type_compatible(old_col, new_col) {
                candidates.push((old_col.name, new_col.name))
              }
            None => ()
          }
        }
      None => ()
    }
  }
  // propId 集相等门（propIdSetsEqual：0 值不进门）
  let set_changed = !prop_id_sets_equal(old_cols, new_cols)
  if set_changed {
    result.report.push(
      "\{table}: \{FLAG_PROP_ID_SET_CHANGED} - propId sets differ (suspected renumbering); pairing disabled, all candidates fall back to add/drop",
    )
    result.diagnostics.push(
      "\{FLAG_PROP_ID_SET_CHANGED}: propId sets differ between old and new model;疑似重编号，配对禁用，全部候选落 add/drop",
    )
  } else {
    for pair in candidates {
      result.changes.push(DbChange::RenameColumn(table, pair.0, pair.1))
    }
    remove_paired(dropped, old_cols, candidates, true)
    remove_paired(added, new_cols, candidates, false)
  }
  // mass-rename 阈值：候选数 >= ceil(min(old,new)/2) 且 > 0（INV-MG3）
  let min_cols = if old_cols.length() < new_cols.length() {
    old_cols.length()
  } else {
    new_cols.length()
  }
  let threshold = (min_cols + 1) / 2
  if candidates.length() >= threshold && threshold > 0 {
    result.report.push(
      "\{table}: \{FLAG_SUSPICIOUS_MASS_RENAME} - mass rename candidates, human review required",
    )
    result.diagnostics.push(
      "\{FLAG_SUSPICIOUS_MASS_RENAME}: \{candidates.length()} rename candidates >= ceil(min(\{old_cols.length()},\{new_cols.length()})/2), 人工复核该实体的全部候选",
    )
  }
  // add 列（声明序）
  for col in added {
    result.changes.push(DbChange::AddColumn(table, [build_column_def(col)]))
  }
  // drop 列
  for col in dropped {
    result.changes.push(DbChange::DropColumn(table, col.name))
  }
  // alter 列：仅差位逐位置位（generateTableChanges 逐位投影）
  for old_col in altered {
    match find_by_code(new_cols, old_col.name) {
      Some(new_col) => {
        let new_type = if old_col.std_sql_type != new_col.std_sql_type {
          new_col.std_sql_type
        } else {
          ""
        }
        let new_size = if old_col.precision != new_col.precision {
          new_col.precision
        } else {
          None
        }
        let new_digits = if old_col.scale != new_col.scale {
          new_col.scale
        } else {
          None
        }
        let new_nullable : Bool? = if old_col.mandatory != new_col.mandatory {
          Some(!new_col.mandatory)
        } else {
          None
        }
        let new_default : @vae.Value? = match
          default_value_eq(old_col.default_value, new_col.default_value) {
          false => new_col.default_value
          true => None
        }
        result.changes.push(
          DbChange::AlterColumn(
            table,
            old_col.name,
            new_type,
            new_size,
            new_digits,
            new_nullable,
            new_default,
          ),
        )
      }
      None => ()
    }
  }
}

///|
fn remove_paired(
  arr : Array[@mdl.OrmColumnModel],
  all_cols : Array[@mdl.OrmColumnModel],
  candidates : Array[(String, String)],
  old_side : Bool,
) -> Unit {
  let paired_codes : Map[String, Bool] = Map([])
  for pair in candidates {
    let code = if old_side { pair.0 } else { pair.1 }
    paired_codes.set(code, true)
  }
  let kept : Array[@mdl.OrmColumnModel] = []
  for col in arr {
    if !paired_codes.contains(col.name) {
      kept.push(col)
    }
  }
  arr.clear()
  for col in kept {
    arr.push(col)
  }
  ignore(all_cols)
}

///|
fn find_by_code(
  cols : Array[@mdl.OrmColumnModel],
  code : String,
) -> @mdl.OrmColumnModel? {
  for col in cols {
    if col.name == code {
      return Some(col)
    }
  }
  None
}

///|
fn unique_index_by_prop_id(
  cols : Array[@mdl.OrmColumnModel],
) -> Map[Int32, @mdl.OrmColumnModel] {
  let counts : Map[Int32, Int32] = Map([])
  for col in cols {
    match col.prop_id {
      Some(pid) => counts.set(pid, counts.get(pid).unwrap_or(0) + 1)
      None => ()
    }
  }
  let map : Map[Int32, @mdl.OrmColumnModel] = Map([])
  for col in cols {
    match col.prop_id {
      Some(pid) =>
        if pid != 0 && counts.get(pid).unwrap_or(0) == 1 {
          map.set(pid, col)
        }
      None => ()
    }
  }
  map
}

///|
fn prop_id_sets_equal(
  old_cols : Array[@mdl.OrmColumnModel],
  new_cols : Array[@mdl.OrmColumnModel],
) -> Bool {
  let old_ids : Map[Int32, Bool] = Map([])
  for col in old_cols {
    match col.prop_id {
      Some(pid) => if pid != 0 { old_ids.set(pid, true) }
      None => ()
    }
  }
  let new_ids : Map[Int32, Bool] = Map([])
  for col in new_cols {
    match col.prop_id {
      Some(pid) => if pid != 0 { new_ids.set(pid, true) }
      None => ()
    }
  }
  if old_ids.length() != new_ids.length() {
    return false
  }
  for pid, _ in old_ids {
    if !new_ids.contains(pid) {
      return false
    }
  }
  true
}

///|
/// 类型兼容（isTypeCompatible 逐句：stdSqlType 相等 + precision/scale 不收缩，
/// None = 不设门）。
fn is_type_compatible(
  old_col : @mdl.OrmColumnModel,
  new_col : @mdl.OrmColumnModel,
) -> Bool {
  if old_col.std_sql_type == "" || new_col.std_sql_type == "" {
    return false
  }
  if old_col.std_sql_type != new_col.std_sql_type {
    return false
  }
  precision_compatible(old_col.precision, new_col.precision) &&
  precision_compatible(old_col.scale, new_col.scale)
}

///|
fn precision_compatible(old_v : Int32?, new_v : Int32?) -> Bool {
  match old_v {
    None => true
    Some(o) =>
      match new_v {
        Some(n) => n >= o
        None => false
      }
  }
}

///|
/// isAltered 逐句：type/precision/scale/defaultValue/mandatory 任一差 = altered。
fn is_altered(
  old_col : @mdl.OrmColumnModel,
  new_col : @mdl.OrmColumnModel,
) -> Bool {
  old_col.std_sql_type != new_col.std_sql_type ||
  old_col.precision != new_col.precision ||
  old_col.scale != new_col.scale ||
  !default_value_eq(old_col.default_value, new_col.default_value) ||
  old_col.mandatory != new_col.mandatory
}

///|
/// defaultValue 比较（value_eq 结构化键面；sync INV-SY6 先例同形）。
fn default_value_eq(a : @vae.Value?, b : @vae.Value?) -> Bool {
  match (a, b) {
    (None, None) => true
    (Some(x), Some(y)) => @vae.value_eq(x, y)
    _ => false
  }
}

///|
/// ColumnDefinition 构建（buildColumnDefinition 逐位）。
fn build_column_def(col : @mdl.OrmColumnModel) -> MigrationColumnDef {
  {
    name: col.name,
    col_type: col.std_sql_type,
    size: col.precision,
    decimal_digits: col.scale,
    nullable: !col.mandatory,
    primary_key: col.primary,
    default_value: col.default_value,
  }
}

///|
fn column_defs(entity : @mdl.OrmEntityModel) -> Array[MigrationColumnDef] {
  let defs : Array[MigrationColumnDef] = []
  for col in entity.columns {
    defs.push(build_column_def(col))
  }
  defs
}
