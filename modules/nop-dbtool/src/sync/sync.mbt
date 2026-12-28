/// nop-dbtool/sync：表结构比较 + 同步 SQL 文本生成——上游探针钉（path@commit
/// 存在且为 HEAD 祖先形，ISS-0045）：`/Volumes/data2/app/nop-entropy-wt/
/// nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下
/// `nop-persistence/nop-dbtool/nop-dbtool-core/src/main/java/io/nop/dbtool/core/
/// diff/OrmModelDiffer.java`（151 行）+ `diff/OrmDbDiffer.java`（665 行）。
///
/// INV-SY1（比较核，Closed Adjudication ③）：`compare` 复用 WI3 nop-orm-model
///   `diff_models`（封闭八操作）——表 rename/列类型变更/PK 变更/删唯一键/删外键
///   响亮 OrmModelError::EUnsupportedOp（WI3 ④ 语义原样）。
/// INV-SY2（同步档序覆写）：`sync_ddl` 以表名为实体键（上游 OrmModelDiffer
///   entity key=tableName），档序镜像上游 OrmDbDiffer.genDiffDdl：表 add →
///   update → remove；update 表内 = add 列 → drop 索引（仅 update 删相）→
///   drop 唯一键 → drop 列 → （列 modify 响亮）→ add 唯一键 → add 索引。
///   列 modify（上游 modifyColumn/DdlSqlCreator 面）超 WI3 八操作封闭集 → 响亮
///   DbToolError::EUnsupportedOp，不扩 nop-orm-model pub face（Closed
///   Adjudication ③；module README 差异登记行）。
/// INV-SY3（索引删除忽略）：上游 createIndexesDiffDdl 显式忽略索引删除（keyed
///   只取 add/update）→ 本包同形；索引 update = drop+add 双语句。
/// INV-SY4（UK 语义）：唯一键以 constraint 为键（上游 ukSelection keyProp=
///   constraint）；空 constraint 跳过（上游 StringHelper.isEmpty break）；删除
///   产 DROP CONSTRAINT；update = 先删后增双语句。
/// INV-SY5（无用差过滤，Closed Adjudication ②）：column 的 name/stdDataType
///   变更不产 DDL；displayName/comment 空优先级互斥消解；UK/Index 的 name/
///   comment/unique 变更不产 DDL。column 有用差（precision/scale/mandatory/
///   defaultValue/有效备注）命中 modify 响亮位（INV-SY2）。
/// INV-SY6（defaultValue 键）：结构化 @vae.Value 载荷经 value_eq 比较；VStr
///   命中封闭函数名清单（大小写不敏感）按名归一——上游自认无法区分字符串与
///   函数名（OrmModelDiffer.convertPropValue 注记），引号字面量转义在结构化
///   载荷下由宿主发现侧承担（module README 登记行）。
/// INV-SY7（方言）：标识符引用复用 nop-eql `Dialect::quote_ident`；名字大小写
///   归一复用 meta 包 normalize_*（固定小写投影，INV-B3）；语句发射复用 WI3
///   `apply_diff` 单操作面（列定义/CREATE TABLE/ADD CONSTRAINT UNIQUE/CREATE
///   INDEX/DROP 文本单点源），DROP CONSTRAINT 为本包唯一私有发射。
/// INV-SY8（零 I/O）：sync_ddl 只产 SQL 文本数组，执行归宿主。

///|
/// 比较（INV-SY1）：复用 WI3 diff_models 封闭八操作面。
pub fn compare(
  before : @mdl.OrmModel,
  after : @mdl.OrmModel,
) -> Array[@ddl.DiffOp] raise @mdl.OrmModelError {
  @ddl.diff_models(before, after)
}

///|
/// 同步序列生成（INV-SY2~SY8）：before → after 的有序 SQL 文本数组；方言决定
/// 标识符引用。不支持操作响亮 DbToolError::EUnsupportedOp，绝不静默猜测。
pub fn sync_ddl(
  before : @mdl.OrmModel,
  after : @mdl.OrmModel,
  dialect : @eql.Dialect,
) -> Array[String] raise @meta.DbToolError {
  let stmts : Array[String] = []
  // 表 add 桶（after 序；INV-SY2 第一档）
  for entity in after.entities {
    if find_entity_by_table(before, entity.table_name, dialect) is None {
      for text in emit_op(@ddl.AddTable(entity), dialect) {
        stmts.push(text)
      }
    }
  }
  // 表 update 桶（表内档序见 append_table_update）
  for entity in after.entities {
    match find_entity_by_table(before, entity.table_name, dialect) {
      Some(old) => append_table_update(old, entity, dialect, stmts)
      None => ()
    }
  }
  // 表 remove 桶（INV-SY2 第三档）
  for entity in before.entities {
    if find_entity_by_table(after, entity.table_name, dialect) is None {
      stmts.push(@ddl.drop_table(entity.table_name, dialect))
    }
  }
  stmts
}

///|
/// 按归一表名查实体（上游 entity key=tableName + 方言大小写归一投影）
fn find_entity_by_table(
  model : @mdl.OrmModel,
  table_name : String,
  dialect : @eql.Dialect,
) -> @mdl.OrmEntityModel? {
  let key = @meta.normalize_table_name(dialect, table_name)
  for entity in model.entities {
    if @meta.normalize_table_name(dialect, entity.table_name) == key {
      return Some(entity)
    }
  }
  None
}

///|
/// 单操作 → 文本（INV-SY7）：发射单点源 = WI3 apply_diff；其受检错误并入
/// DbToolError 单谱系。
fn emit_op(
  op : @ddl.DiffOp,
  dialect : @eql.Dialect,
) -> Array[String] raise @meta.DbToolError {
  @ddl.apply_diff([op], dialect) catch {
    err => raise @meta.DbToolError::EModelFailed(cause=err)
  }
}

///|
/// 表内 update 档序（INV-SY2）：add 列 → drop 索引 → drop 唯一键 → drop 列 →
/// 列 modify（响亮）→ add 唯一键 → add 索引。
fn append_table_update(
  before_entity : @mdl.OrmEntityModel,
  after_entity : @mdl.OrmEntityModel,
  dialect : @eql.Dialect,
  stmts : Array[String],
) -> Unit raise @meta.DbToolError {
  let add_col : Array[String] = []
  let drop_idx : Array[String] = []
  let drop_uk : Array[String] = []
  let drop_col : Array[String] = []
  let add_uk : Array[String] = []
  let add_idx : Array[String] = []
  let table = after_entity.table_name
  // 列：新增 / 删除 / 公共列无用差过滤 + 有用差响亮（INV-SY2/SY5）
  for col in after_entity.columns {
    match find_column(before_entity, col.name, dialect) {
      Some(old_col) => {
        if old_col.std_sql_type != col.std_sql_type {
          raise @meta.DbToolError::EUnsupportedOp(
            "column type change \{table}.\{col.name} \{old_col.std_sql_type} => \{col.std_sql_type}",
          )
        }
        if column_diff_useful(old_col, col, dialect) {
          raise @meta.DbToolError::EUnsupportedOp(
            "column modify \{table}.\{col.name} (modifyColumn not in closed op set)",
          )
        }
      }
      None =>
        for text in emit_op(@ddl.AddColumn(table, col), dialect) {
          add_col.push(text)
        }
    }
  }
  for col in before_entity.columns {
    if find_column(after_entity, col.name, dialect) is None {
      for text in emit_op(@ddl.DropColumn(table, col.name), dialect) {
        drop_col.push(text)
      }
    }
  }
  // 唯一键：constraint 键 + 空 constraint 跳过（INV-SY4）
  for uk in after_entity.unique_keys {
    if uk.constraint == "" {
      continue
    }
    match find_unique_key(before_entity, uk.constraint) {
      Some(old_uk) =>
        if unique_key_columns_changed(old_uk, uk, dialect) {
          drop_uk.push(drop_constraint_sql(table, old_uk.constraint, dialect))
          for text in emit_op(@ddl.AddUniqueKey(table, uk), dialect) {
            add_uk.push(text)
          }
        }
      None =>
        for text in emit_op(@ddl.AddUniqueKey(table, uk), dialect) {
          add_uk.push(text)
        }
    }
  }
  for uk in before_entity.unique_keys {
    if uk.constraint == "" {
      continue
    }
    if find_unique_key(after_entity, uk.constraint) is None {
      drop_uk.push(drop_constraint_sql(table, uk.constraint, dialect))
    }
  }
  // 索引：name 键；删除忽略（INV-SY3）；update = drop+add；unique/comment-only
  // 变更过滤（INV-SY5）
  for idx in after_entity.indexes {
    match find_index(before_entity, idx.name) {
      Some(old_idx) =>
        if index_columns_changed(old_idx, idx) &&
          index_diff_useful(old_idx, idx) {
          drop_idx.push(@ddl.drop_index(idx.name, dialect))
          for text in emit_op(@ddl.AddIndex(table, idx), dialect) {
            add_idx.push(text)
          }
        }
      None =>
        for text in emit_op(@ddl.AddIndex(table, idx), dialect) {
          add_idx.push(text)
        }
    }
  }
  // 档序组装（INV-SY2）
  for text in add_col {
    stmts.push(text)
  }
  for text in drop_idx {
    stmts.push(text)
  }
  for text in drop_uk {
    stmts.push(text)
  }
  for text in drop_col {
    stmts.push(text)
  }
  for text in add_uk {
    stmts.push(text)
  }
  for text in add_idx {
    stmts.push(text)
  }
}

///|
/// 私有发射面唯一项：DROP CONSTRAINT（上游 DdlSqlCreator.dropUniqueKey 形态）
fn drop_constraint_sql(
  table : String,
  constraint : String,
  dialect : @eql.Dialect,
) -> String {
  "ALTER TABLE \{dialect.quote_ident(table)} DROP CONSTRAINT \{dialect.quote_ident(constraint)}"
}

///|
/// 按归一列名查列
fn find_column(
  entity : @mdl.OrmEntityModel,
  name : String,
  dialect : @eql.Dialect,
) -> @mdl.OrmColumnModel? {
  let key = @meta.normalize_col_name(dialect, name)
  for col in entity.columns {
    if @meta.normalize_col_name(dialect, col.name) == key {
      return Some(col)
    }
  }
  None
}

///|
/// 按 constraint 查唯一键
fn find_unique_key(
  entity : @mdl.OrmEntityModel,
  constraint : String,
) -> @mdl.OrmUniqueKeyModel? {
  for uk in entity.unique_keys {
    if uk.constraint == constraint {
      return Some(uk)
    }
  }
  None
}

///|
/// 按名查索引
fn find_index(
  entity : @mdl.OrmEntityModel,
  name : String,
) -> @mdl.OrmIndexModel? {
  for idx in entity.indexes {
    if idx.name == name {
      return Some(idx)
    }
  }
  None
}

///|
/// 唯一键列集变更检测（归一列名投影；上游 ukSelection columns 属性名→列名
/// （code）转换，本投影列键 = name）
fn unique_key_columns_changed(
  old_uk : @mdl.OrmUniqueKeyModel,
  new_uk : @mdl.OrmUniqueKeyModel,
  dialect : @eql.Dialect,
) -> Bool {
  if old_uk.columns.length() != new_uk.columns.length() {
    return true
  }
  for i, name in new_uk.columns {
    if @meta.normalize_col_name(dialect, old_uk.columns[i]) !=
      @meta.normalize_col_name(dialect, name) {
      return true
    }
  }
  false
}

///|
/// 索引列集变更检测（(name, desc) 序列投影；上游 indexColSelection name/desc）
fn index_columns_changed(
  old_idx : @mdl.OrmIndexModel,
  new_idx : @mdl.OrmIndexModel,
) -> Bool {
  if old_idx.columns.length() != new_idx.columns.length() {
    return true
  }
  for i, col in new_idx.columns {
    let old_col = old_idx.columns[i]
    if @meta.normalize_col_name(@eql.MySql, old_col.name) !=
      @meta.normalize_col_name(@eql.MySql, col.name) ||
      old_col.desc != col.desc {
      return true
    }
  }
  false
}

///|
/// 索引有用差（INV-SY5）：name/comment/unique-only 变更 = 无用；列集变更 = 有用
fn index_diff_useful(
  old_idx : @mdl.OrmIndexModel,
  new_idx : @mdl.OrmIndexModel,
) -> Bool {
  index_columns_changed(old_idx, new_idx)
}

///|
/// 封闭函数名清单（INV-SY6，大小写不敏感按名归一；上游自认无法区分字符串与
/// 函数名的注记投影）
fn is_function_default(name : String) -> Bool {
  let lowered = name.to_lower()
  lowered == "current_timestamp" ||
  lowered == "current_date" ||
  lowered == "current_time" ||
  lowered == "localtimestamp" ||
  lowered == "localtime" ||
  lowered == "now()" ||
  lowered == "current_user"
}

///|
/// defaultValue 键（INV-SY6）：结构化 Value 载荷投影；VStr 命中函数名清单按名
/// 归一，其余按值本身
fn default_value_key(v : @vae.Value?) -> String {
  match v {
    None => ""
    Some(@vae.VStr(s)) => if is_function_default(s) { s.to_lower() } else { s }
    Some(other) => {
      let buf = StringBuilder()
      fn write_key(buf : StringBuilder, v : @vae.Value) -> Unit {
        match v {
          @vae.VNull => buf.write_string("null")
          @vae.VBool(b) => buf.write_string(if b { "true" } else { "false" })
          @vae.VInt(i) => buf.write_string(i.to_string())
          @vae.VDec(d) => buf.write_string(@vae.dec_to_string(d))
          @vae.VStr(s) => buf.write_string(s)
          @vae.VList(xs) =>
            for x in xs {
              write_key(buf, x)
            }
          @vae.VMap(m) =>
            for _k, x in m {
              write_key(buf, x)
            }
        }
      }

      write_key(buf, other)
      buf.to_string()
    }
  }
}

///|
/// 列有用差检测（INV-SY5）：name/stdDataType 无条件忽略；stdSqlType 已在上游
/// 位响亮（INV-SY2）；余 precision/scale/mandatory/defaultValue/备注互斥消解。
fn column_diff_useful(
  old_col : @mdl.OrmColumnModel,
  new_col : @mdl.OrmColumnModel,
  _dialect : @eql.Dialect,
) -> Bool {
  if old_col.precision != new_col.precision ||
    old_col.scale != new_col.scale ||
    old_col.mandatory != new_col.mandatory ||
    default_value_key(old_col.default_value) !=
    default_value_key(new_col.default_value) {
    return true
  }
  // displayName/comment 空优先级互斥消解（上游 isUselessDiff 列分支逐句投影）
  let dn_changed = old_col.display_name != new_col.display_name
  let cm_changed = old_col.comment != new_col.comment
  if new_col.display_name != "" {
    // displayName 变更有效；comment 变更被消解；displayName==old.comment 时
    // displayName 变更亦被消解
    return dn_changed && new_col.display_name != old_col.comment
  } else if new_col.comment != "" {
    // comment 变更有效；displayName 变更被消解；comment==old.displayName 时
    // comment 变更亦被消解
    return cm_changed && new_col.comment != old_col.display_name
  }
  dn_changed || cm_changed
}
