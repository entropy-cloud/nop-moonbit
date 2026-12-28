///|
/// nop-orm-model/ddl：diff 扩展——useless-diff 过滤 + type-change 响亮扩展
/// （WI2 DELTA 闭项(7)；上游语义源（ISS-0045 pin，见 dialect.mbt 头注）
/// `nop-persistence/nop-dbtool/nop-dbtool-core/src/main/java/io/nop/dbtool/
/// core/diff/OrmDbDiffer.java`：`isUselessDiff` 仅剔除不影响 DDL 构造的变更
/// 属性（name/stdDataType/comment/displayName 备注优先级位）；外部输出/CLI
/// 归 WI4，本文件只做投影过滤与响亮语义）。
///
/// INV-DF1（useless 过滤）：Add 类操作载荷与 before 对应物仅在非 DDL 属性
/// （comment/display_name/tag_set）上有差异时剔除——备注级差异不产 DDL
/// （isUselessDiff 投影）；before 无对应物 = 真新增，保留。操作定位按
/// DiffOp 首参 = 物理表名，实体查找以 table_name 对齐（diff_models 同位）。
fn find_entity_by_table(
  model : @mdl.OrmModel,
  table : String,
) -> @mdl.OrmEntityModel? {
  let mut found : @mdl.OrmEntityModel? = None
  for entity in model.entities {
    if entity.table_name == table {
      found = Some(entity)
    }
  }
  found
}
/// INV-DF2（type-change 响亮扩展）：同名列 precision/scale/mandatory/
/// default_value 变更 = type-change 家族（封闭八操作无 alter 档）一律响亮
/// EUnsupportedOp——std_sql_type 位由 diff_models 既有响亮覆盖，本文件补
/// 精度/标度/空必/默认值四扩展位，绝不渲染猜测 ALTER。
/// INV-DF3（组合入口）：`diff_models_checked` = 扩展响亮检查 + 既有
/// diff_models；既有 pub face 行为零变化。

///|
/// 结构等价检测（INV-DF1）：DDL 构造位（类型/精度/标度/空必/主键、索引列//// 唯一性、外键引用面）逐位相等；备注/显示名/标签差异不参与（isUselessDiff
/// 投影）。结构等价 = Add 操作为备注级噪音，剔除。
fn column_structurally_equal(
  old : @mdl.OrmColumnModel,
  new : @mdl.OrmColumnModel,
) -> Bool {
  old.std_sql_type == new.std_sql_type &&
  old.precision == new.precision &&
  old.scale == new.scale &&
  old.mandatory == new.mandatory &&
  old.primary == new.primary &&
  old.default_value == new.default_value
}

///|
fn index_structurally_equal(
  old : @mdl.OrmIndexModel,
  new : @mdl.OrmIndexModel,
) -> Bool {
  if old.columns.length() != new.columns.length() ||
    old.unique != new.unique ||
    old.index_type != new.index_type {
    return false
  }
  let mut i = 0
  while i < old.columns.length() {
    if old.columns[i].name != new.columns[i].name ||
      old.columns[i].desc != new.columns[i].desc {
      return false
    }
    i = i + 1
  }
  true
}

///|
fn unique_key_structurally_equal(
  old : @mdl.OrmUniqueKeyModel,
  new : @mdl.OrmUniqueKeyModel,
) -> Bool {
  if old.columns.length() != new.columns.length() {
    return false
  }
  let mut i = 0
  while i < old.columns.length() {
    if old.columns[i] != new.columns[i] {
      return false
    }
    i = i + 1
  }
  true
}

///|
fn to_one_structurally_equal(
  old : @mdl.OrmToOneRelationModel,
  new : @mdl.OrmToOneRelationModel,
) -> Bool {
  old.ref_entity_name == new.ref_entity_name &&
  old.ref_prop_name == new.ref_prop_name &&
  old.join == new.join
}

///|
/// useless-diff 过滤（INV-DF1）：对 diff_models 产出的 Add 类操作，若
/// before 模型中已存在同名列/索引/唯一键/外键且载荷 DDL 构造位逐位相等
/// （仅备注级属性不同），剔除该操作（备注差异不产 DDL，isUselessDiff
/// 投影）。DropTable/DropColumn/DropIndex 与 before 缺失的真新增原样保留。
pub fn filter_useless_ops(
  before : @mdl.OrmModel,
  ops : Array[DiffOp],
) -> Array[DiffOp] {
  let out : Array[DiffOp] = []
  for op in ops {
    let keep : Bool = match op {
      AddTable(_) | DropTable(_) | DropColumn(_, _) | DropIndex(_, _) => true
      AddColumn(table, col) =>
        match find_entity_by_table(before, table) {
          None => true
          Some(entity) =>
            match entity.find_column(col.name) {
              None => true
              Some(old) => !column_structurally_equal(old, col)
            }
        }
      AddIndex(table, idx) =>
        match find_entity_by_table(before, table) {
          None => true
          Some(entity) =>
            match entity.find_index(idx.name) {
              None => true
              Some(old) => !index_structurally_equal(old, idx)
            }
        }
      AddUniqueKey(table, uk) =>
        match find_entity_by_table(before, table) {
          None => true
          Some(entity) => {
            let mut old : @mdl.OrmUniqueKeyModel? = None
            for existing in entity.unique_keys {
              if existing.name == uk.name {
                old = Some(existing)
              }
            }
            match old {
              None => true
              Some(old) => !unique_key_structurally_equal(old, uk)
            }
          }
        }
      AddForeignKey(table, to_one) =>
        match find_entity_by_table(before, table) {
          None => true
          Some(entity) => {
            let mut old : @mdl.OrmToOneRelationModel? = None
            for rel in entity.relations {
              match rel {
                ToOne(existing) =>
                  if existing.name == to_one.name {
                    old = Some(existing)
                  }
                ToMany(_) => ()
              }
            }
            match old {
              None => true
              Some(old) => !to_one_structurally_equal(old, to_one)
            }
          }
        }
    }
    if keep {
      out.push(op)
    }
  }
  out
}

///|
/// type-change 响亮扩展（INV-DF2）：同名列 precision/scale/mandatory/
/// default_value 变更响亮 EUnsupportedOp（精度后缀/空必/默认值变更在封闭
/// 八操作中不可表达，绝不渲染猜测 ALTER）。
pub fn check_column_changes_loud(
  before : @mdl.OrmModel,
  after : @mdl.OrmModel,
) -> Unit raise @mdl.OrmModelError {
  for after_entity in after.entities {
    let before_entity = match before.find_entity(after_entity.name) {
      Some(e) => e
      None => continue
    }
    for col in after_entity.columns {
      match before_entity.find_column(col.name) {
        Some(old) => {
          let precision_changed = old.precision != col.precision
          let scale_changed = old.scale != col.scale
          if precision_changed || scale_changed {
            raise @mdl.OrmModelError::unsupported(
              "column precision/scale change \{after_entity.table_name}.\{col.name}",
            )
          }
          if old.mandatory != col.mandatory {
            raise @mdl.OrmModelError::unsupported(
              "column nullability change \{after_entity.table_name}.\{col.name}",
            )
          }
          if old.default_value != col.default_value {
            raise @mdl.OrmModelError::unsupported(
              "column default change \{after_entity.table_name}.\{col.name}",
            )
          }
        }
        None => ()
      }
    }
  }
}

///|
/// 组合入口（INV-DF3）：扩展响亮检查 + 既有 diff_models（封闭八操作 +
/// 五响亮位不变），再 useless 过滤。等价于
/// `filter_useless_ops(before, diff_models(before, after))` 且前置扩展检查。
pub fn diff_models_checked(
  before : @mdl.OrmModel,
  after : @mdl.OrmModel,
) -> Array[DiffOp] raise @mdl.OrmModelError {
  check_column_changes_loud(before, after)
  filter_useless_ops(before, diff_models(before, after))
}
