/// nop-orm-model/ddl：迁移 diff + apply——裁决④封闭操作集的纯计算实现。
/// 上游对照：`DefaultSchemaDiffProvider.java`（table rename = 响亮
/// ERR_DB_MIGRATION_SCHEMA_DIFF_TABLE_RENAME，绝不 drop+create 静默化）。
///
/// INV-D3：diff_models 只产八操作（AddTable/DropTable/AddColumn/DropColumn/
///   AddIndex/DropIndex/AddUniqueKey/AddForeignKey）；表 rename（同名实体换表 /
///   换名实体占同表）、列类型变更、PK 集变更、唯一键/外键删除 → 响亮
///   OrmModelError::EUnsupportedOp。
/// INV-D4：apply_diff 稳定档序——drop table(0) < create table(1) < drop
///   column(2) < add column(3) < unique/FK(4) < drop index(5) < add index(6)；
///   同档保持输入序。
/// INV-D5：零 I/O；apply 输出 ALTER/DDL 文本数组，执行归宿主（WI4 域）。

///|
/// 两模型迁移 diff（INV-D3）：输入 before/after 两容器，输出有序操作数组。
/// 实体按 name 对齐；列按 name 对齐；索引/唯一键按 name 对齐；外键取 ToOne
/// 关系（有 constraint 位）按关系名对齐。
pub fn diff_models(
  before : @mdl.OrmModel,
  after : @mdl.OrmModel,
) -> Array[DiffOp] raise @mdl.OrmModelError {
  let ops : Array[DiffOp] = []
  // 表集：rename 检测（同表名换实体名 / 同实体名换表名均不可表达为封闭操作）
  for entity in after.entities {
    match before.find_entity(entity.name) {
      Some(old) =>
        if old.table_name != entity.table_name {
          raise @mdl.OrmModelError::unsupported(
            "table rename \{old.table_name} => \{entity.table_name}",
          )
        }
      None => ops.push(AddTable(entity))
    }
  }
  for entity in before.entities {
    if after.find_entity(entity.name) is None {
      ops.push(DropTable(entity.table_name))
    }
  }
  // 同表名跨实体名检测：表名被另一实体占用 = rename 的另一形态
  for old in before.entities {
    for new in after.entities {
      if old.name != new.name && old.table_name == new.table_name {
        raise @mdl.OrmModelError::unsupported(
          "table rename \{old.table_name} entity \{old.name} => \{new.name}",
        )
      }
    }
  }
  for after_entity in after.entities {
    let before_entity = match before.find_entity(after_entity.name) {
      Some(e) => e
      None => continue
    }
    let table = after_entity.table_name
    // 列集：新增/删除/类型变更/PK 变更（INV-D3 响亮位）
    for col in after_entity.columns {
      match before_entity.find_column(col.name) {
        Some(old) => {
          if old.std_sql_type != col.std_sql_type {
            raise @mdl.OrmModelError::unsupported(
              "column type change \{table}.\{col.name} \{old.std_sql_type} => \{col.std_sql_type}",
            )
          }
          if old.primary != col.primary {
            raise @mdl.OrmModelError::unsupported(
              "primary key change \{table}.\{col.name}",
            )
          }
        }
        None => ops.push(AddColumn(table, col))
      }
    }
    for col in before_entity.columns {
      if after_entity.find_column(col.name) is None {
        ops.push(DropColumn(table, col.name))
      }
    }
    // PK 集整体变更（含 noPrimaryKey 位翻转）响亮检测
    let pk_changed = primary_key_set(before_entity) !=
      primary_key_set(after_entity) ||
      before_entity.no_primary_key != after_entity.no_primary_key
    if pk_changed {
      raise @mdl.OrmModelError::unsupported("primary key change \{table}")
    }
    // 唯一键：新增 = ADD_UNIQUE_KEY；删除不在封闭集 → 响亮
    for uk in after_entity.unique_keys {
      let exists = before_entity.unique_keys
        .iter()
        .any(fn(existing) { existing.name == uk.name })
      if !exists {
        ops.push(AddUniqueKey(table, uk))
      }
    }
    for uk in before_entity.unique_keys {
      let exists = after_entity.unique_keys
        .iter()
        .any(fn(existing) { existing.name == uk.name })
      if !exists {
        raise @mdl.OrmModelError::unsupported(
          "drop unique key \{table}.\{uk.name}",
        )
      }
    }
    // 索引：新增/删除
    for idx in after_entity.indexes {
      if before_entity.find_index(idx.name) is None {
        ops.push(AddIndex(table, idx))
      }
    }
    for idx in before_entity.indexes {
      if after_entity.find_index(idx.name) is None {
        ops.push(DropIndex(table, idx.name))
      }
    }
    // 外键：ToOne 带 constraint 按关系名对齐；新增 = ADD_FOREIGN_KEY，删除/改名
    // 不在封闭集 → 响亮
    for rel in after_entity.relations {
      match rel {
        ToOne(to_one) =>
          if to_one.constraint != "" {
            let exists = before_entity.relations
              .iter()
              .any(fn(existing) {
                match existing {
                  ToOne(old) => old.name == to_one.name && old.constraint != ""
                  ToMany(_) => false
                }
              })
            if !exists {
              ops.push(AddForeignKey(table, to_one))
            }
          }
        ToMany(_) => ()
      }
    }
    for rel in before_entity.relations {
      match rel {
        ToOne(to_one) =>
          if to_one.constraint != "" {
            let exists = after_entity.relations
              .iter()
              .any(fn(existing) {
                match existing {
                  ToOne(new) => new.name == to_one.name && new.constraint != ""
                  ToMany(_) => false
                }
              })
            if !exists {
              raise @mdl.OrmModelError::unsupported(
                "drop foreign key \{table}.\{to_one.name}",
              )
            }
          }
        ToMany(_) => ()
      }
    }
  }
  ops
}

///|
/// 主键列名集（PK 变更检测位；保持列声明序作列表比较）
fn primary_key_set(entity : @mdl.OrmEntityModel) -> Array[String] {
  let names : Array[String] = []
  for col in entity.columns {
    if col.primary {
      names.push(col.name)
    }
  }
  names
}

///|
/// apply 档序（INV-D4）：drop table(0) < create table(1) < drop column(2) <
/// add column(3) < unique/FK(4) < drop index(5) < add index(6)
fn apply_rank(op : DiffOp) -> Int32 {
  match op {
    DropTable(_) => 0
    AddTable(_) => 1
    DropColumn(_, _) => 2
    AddColumn(_, _) => 3
    AddUniqueKey(_, _) | AddForeignKey(_, _) => 4
    DropIndex(_, _) => 5
    AddIndex(_, _) => 6
  }
}

///|
/// 稳定插入排序（INV-D4：同档保持输入序；MoonBit Array::sort 非稳定面故显式落）
fn stable_sort_by_rank(ops : Array[DiffOp]) -> Array[DiffOp] {
  let out : Array[DiffOp] = []
  for op in ops {
    let rank = apply_rank(op)
    let mut pos = out.length()
    while pos > 0 && apply_rank(out[pos - 1]) > rank {
      pos = pos - 1
    }
    out.insert(pos, op)
  }
  out
}

///|
/// apply（INV-D4/D5）：操作数组 → 有序 DDL/ALTER 文本数组；CREATE TABLE 载荷
/// 只发表语句（索引语句由 AddIndex 档统一发）。未支持操作已在 diff 阶段响亮，
/// apply 对直接构造的非法操作同样响亮（纵深防御）。
pub fn apply_diff(
  ops : Array[DiffOp],
  dialect : @eql.Dialect,
) -> Array[String] raise @mdl.OrmModelError {
  let stmts : Array[String] = []
  for op in stable_sort_by_rank(ops) {
    match op {
      DropTable(table) => stmts.push(drop_table(table, dialect))
      AddTable(entity) =>
        // 载荷实体自含索引 → 表语句单独发（索引归 AddIndex 档）
        stmts.push(create_table_sql_standalone(entity, dialect))
      DropColumn(table, name) =>
        stmts.push(
          "ALTER TABLE \{dialect.quote_ident(table)} DROP COLUMN \{dialect.quote_ident(name)}",
        )
      AddColumn(table, col) =>
        stmts.push(
          "ALTER TABLE \{dialect.quote_ident(table)} ADD COLUMN \{emit_column_def(col, dialect)}",
        )
      AddUniqueKey(table, uk) => {
        let cols : Array[String] = []
        for name in uk.columns {
          cols.push(dialect.quote_ident(name))
        }
        let constraint = if uk.constraint != "" {
          uk.constraint
        } else {
          uk.name
        }
        stmts.push(
          "ALTER TABLE \{dialect.quote_ident(table)} ADD CONSTRAINT \{dialect.quote_ident(constraint)} UNIQUE (\{cols.join(", ")})",
        )
      }
      AddForeignKey(table, to_one) => {
        let local_col = if to_one.join is Some(join) && join.left_prop != "" {
          join.left_prop
        } else {
          to_one.ref_prop_name
        }
        let ref_col = if to_one.join is Some(join) && join.right_prop != "" {
          join.right_prop
        } else {
          "id"
        }
        stmts.push(
          "ALTER TABLE \{dialect.quote_ident(table)} ADD CONSTRAINT \{dialect.quote_ident(to_one.constraint)} FOREIGN KEY (\{dialect.quote_ident(local_col)}) REFERENCES \{dialect.quote_ident(to_one.ref_entity_name)} (\{dialect.quote_ident(ref_col)})",
        )
      }
      DropIndex(_, name) => stmts.push(drop_index(name, dialect))
      AddIndex(table, idx) => stmts.push(create_index_sql(table, idx, dialect))
    }
  }
  stmts
}

///|
/// apply 内建表语句（索引另档发；无外键查找上下文——apply 对 AddTable 载荷
/// 不发 FK 约束，FK 恒由 AddForeignKey 操作承载，INV-D3 单点面）
fn create_table_sql_standalone(
  entity : @mdl.OrmEntityModel,
  dialect : @eql.Dialect,
) -> String raise @mdl.OrmModelError {
  let parts : Array[String] = []
  for col in entity.columns {
    parts.push(emit_column_def(col, dialect))
  }
  let pk : Array[String] = []
  for col in entity.columns {
    if col.primary {
      pk.push(dialect.quote_ident(col.name))
    }
  }
  if pk.length() > 0 {
    parts.push("PRIMARY KEY (\{pk.join(", ")})")
  }
  for uk in entity.unique_keys {
    let cols : Array[String] = []
    for name in uk.columns {
      cols.push(dialect.quote_ident(name))
    }
    parts.push("UNIQUE (\{cols.join(", ")})")
  }
  "CREATE TABLE \{dialect.quote_ident(entity.table_name)} (\n  \{parts.join(",\n  ")}\n)"
}
