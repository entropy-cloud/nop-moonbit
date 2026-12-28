/// nop-orm-model/ddl：DDL 生成 + 迁移 diff——**本包私有发射**（裁决③：上游真源
/// `DdlSqlCreator.java`（nop-orm module，ISS-0009 范围外）+ 每方言 `ddl.xlib`
/// 模板不可移植复用也不属本计划；nop-eql `gen_sql` 仅 SELECT 形态，不扩其 pub
/// face）。复用上限 = `@eql.Dialect::quote_ident`（MySql/Postgres 两方言）作
/// 标识符引用；`SqlDesc{sql, values}` 零参载体为可选面（DDL 无绑定参数）本版
/// 不落（登记于 module README）。
///
/// 上游探针钉（path@commit 存在且为 HEAD 祖先形，ISS-0045）：
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
/// 下 `nop-persistence/nop-orm/src/main/java/io/nop/orm/ddl/DdlSqlCreator.java` +
/// `_vfs/nop/orm/xlib/ddl/ddl_{mysql,postgresql,...}.xlib` + `nop-persistence/
/// nop-db-migration/src/main/java/io/nop/db/migration/diff/
/// DefaultSchemaDiffProvider.java`（table rename = 响亮
/// ERR_DB_MIGRATION_SCHEMA_DIFF_TABLE_RENAME，绝不 drop+create）。
///
/// INV-D1（封闭 SQL 形态）：CREATE TABLE（列 + 类型 + NOT NULL 列内约束 + 表级
///   PRIMARY KEY/UNIQUE/FOREIGN KEY ... REFERENCES）、CREATE [UNIQUE] INDEX、
///   DROP TABLE、ALTER TABLE ADD/DROP COLUMN、ADD CONSTRAINT UNIQUE/FOREIGN
///   KEY、DROP INDEX。方言矩阵 = MySql/Postgres 先行（nop-eql Dialect 现有
///   两方言），其余按需扩展（Deferred 表）。
/// INV-D2（无猜测发射）：无方言 DDL 形态的类型（WI9b 两 LOCAL_TIME_ZONE 成员、
///   ARRAY/OTHER/ANY 家族等）一律响亮 OrmModelError::EUnsupportedOp，绝不渲染
///   猜测 SQL（上游 D2「无静默跳过」语义同构）。
/// INV-D3（迁移 diff 封闭操作集，裁决④）：AddTable/DropTable/AddColumn/
///   DropColumn/AddIndex/DropIndex/AddUniqueKey/AddForeignKey 八操作；
///   表 rename/列类型变更/PK 变更/删唯一键/删外键 = 响亮 EUnsupportedOp
///   （单谱系 .OrmModelError，model 包错误面；上游 MigrationDiffError 命名位
///   投影登记见 module README）。
/// INV-D4（apply 顺序）：drop table → create table → 列（drop→add）→ 约束
///   （unique/FK）→ 索引（drop→add）；同档保持输入序（稳定序，不重排不合并）。
/// INV-D5（纯计算边界，裁决⑦）：零 I/O/连接/CLI——输入模型 struct，输出 SQL
///   文本数组；执行归宿主/WI4 迁移 CLI 域。

///|
/// 迁移 diff 操作（裁决④封闭八操作；载荷为模型 struct 位，文本发射统一在
/// apply_diff 单点）
#derive(Eq, Debug)
pub(all) enum DiffOp {
  AddTable(@mdl.OrmEntityModel)
  DropTable(String)
  AddColumn(String, @mdl.OrmColumnModel)
  DropColumn(String, String)
  AddIndex(String, @mdl.OrmIndexModel)
  DropIndex(String, String)
  AddUniqueKey(String, @mdl.OrmUniqueKeyModel)
  AddForeignKey(String, @mdl.OrmToOneRelationModel)
}

///|
/// 精度后缀渲染（INV-M4 位授检查；未授位/未设精度 = 空后缀）
fn precision_suffix(
  col : @mdl.OrmColumnModel,
) -> String raise @mdl.OrmModelError {
  if !@mdl.allow_precision(col.std_sql_type) {
    return ""
  }
  match col.precision {
    Some(n) if n > 0 => "(\{n})"
    _ => ""
  }
}

///|
/// 精度/标度文本（仅 DECIMAL/NUMERIC 家族，INV-M4：DECIMAL 独占标度）
fn decimal_text(base : String, col : @mdl.OrmColumnModel) -> String {
  match (col.precision, col.scale) {
    (Some(p), Some(s)) if p > 0 && s >= 0 => "\{base}(\{p},\{s})"
    (Some(p), _) if p > 0 => "\{base}(\{p})"
    _ => base
  }
}

///|
/// INV-D2 响亮路径：无方言形态 → EUnsupportedOp（绝不渲染猜测 SQL）
fn unsupported_type(sql : String) -> String raise @mdl.OrmModelError {
  raise @mdl.OrmModelError::unsupported(
    "no ddl type for \{sql} in current dialect",
  )
}

///|
/// 类型文本发射（INV-D2）：方言私有点位表
fn emit_type(
  col : @mdl.OrmColumnModel,
  dialect : @eql.Dialect,
) -> String raise @mdl.OrmModelError {
  let sql = col.std_sql_type
  let text : String = match dialect {
    MySql =>
      match sql {
        "BOOLEAN" => "BOOLEAN"
        "TINYINT" => "TINYINT"
        "SMALLINT" => "SMALLINT"
        "INTEGER" => "INT"
        "BIGINT" => "BIGINT"
        "DECIMAL" | "NUMERIC" => decimal_text("DECIMAL", col)
        "FLOAT" => "FLOAT"
        "REAL" => "FLOAT"
        "DOUBLE" => "DOUBLE"
        "DATE" => "DATE"
        "TIME" => "TIME"
        "DATETIME" => "DATETIME"
        "TIMESTAMP" => "TIMESTAMP"
        "CHAR" => "CHAR\{precision_suffix(col)}"
        "VARCHAR" => "VARCHAR\{precision_suffix(col)}"
        "BINARY" | "VARBINARY" => "VARBINARY\{precision_suffix(col)}"
        "JSON" => "JSON"
        "CLOB" => "LONGTEXT"
        "BLOB" => "BLOB"
        "GEOMETRY" => "GEOMETRY"
        "UUID" => "CHAR(36)"
        _ => unsupported_type(sql)
      }
    Postgres =>
      match sql {
        "BOOLEAN" => "BOOLEAN"
        "TINYINT" => "SMALLINT"
        "SMALLINT" => "SMALLINT"
        "INTEGER" => "INTEGER"
        "BIGINT" => "BIGINT"
        "DECIMAL" | "NUMERIC" => decimal_text("NUMERIC", col)
        "FLOAT" => "DOUBLE PRECISION"
        "REAL" => "REAL"
        "DOUBLE" => "DOUBLE PRECISION"
        "DATE" => "DATE"
        "TIME" => "TIME"
        "DATETIME" => "TIMESTAMP"
        "TIMESTAMP" => "TIMESTAMP"
        "CHAR" => "CHAR\{precision_suffix(col)}"
        "VARCHAR" => "VARCHAR\{precision_suffix(col)}"
        "BINARY" | "VARBINARY" => "BYTEA"
        "JSON" => "JSONB"
        "CLOB" => "TEXT"
        "BLOB" => "BYTEA"
        "GEOMETRY" => "GEOMETRY"
        "UUID" => "UUID"
        _ => unsupported_type(sql)
      }
  }
  text
}

///|
/// 列定义文本（INV-D1）：`name TYPE [NOT NULL]`——mandatory/primary 落 NOT NULL
fn emit_column_def(
  col : @mdl.OrmColumnModel,
  dialect : @eql.Dialect,
) -> String raise @mdl.OrmModelError {
  let not_null = if col.mandatory || col.primary { " NOT NULL" } else { "" }
  "\{dialect.quote_ident(col.name)} \{emit_type(col, dialect)}\{not_null}"
}

///|
/// 单表 CREATE TABLE 文本（INV-D1）：列定义 + PRIMARY KEY/UNIQUE/FOREIGN KEY
/// 表级约束。外键取 ToOne 关系（有 constraint 名 + join 面），被引用表名经
/// model 实体表查找，未知引用实体响亮 EUnknownEntity。
fn create_table_sql(
  model : @mdl.OrmModel,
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
  for rel in entity.relations {
    match rel {
      ToOne(to_one) =>
        if to_one.constraint != "" && to_one.join is Some(join) {
          let ref_table = model.require_entity(to_one.ref_entity_name).table_name
          let local_col = if join.left_prop != "" {
            join.left_prop
          } else {
            to_one.ref_prop_name
          }
          let ref_col = if join.right_prop != "" {
            join.right_prop
          } else {
            "id"
          }
          parts.push(
            "FOREIGN KEY (\{dialect.quote_ident(local_col)}) REFERENCES \{dialect.quote_ident(ref_table)} (\{dialect.quote_ident(ref_col)})",
          )
        }
      ToMany(_) => ()
    }
  }
  "CREATE TABLE \{dialect.quote_ident(entity.table_name)} (\n  \{parts.join(",\n  ")}\n)"
}

///|
/// 索引创建文本（INV-D1）：`CREATE [UNIQUE] INDEX idx ON table (col [DESC], ...)`
fn create_index_sql(
  table : String,
  idx : @mdl.OrmIndexModel,
  dialect : @eql.Dialect,
) -> String {
  let unique = if idx.unique { "CREATE UNIQUE INDEX " } else { "CREATE INDEX " }
  let cols : Array[String] = []
  for col in idx.columns {
    let dir = if col.desc { " DESC" } else { "" }
    cols.push("\{dialect.quote_ident(col.name)}\{dir}")
  }
  "\{unique}\{dialect.quote_ident(idx.name)} ON \{dialect.quote_ident(table)} (\{cols.join(", ")})"
}

///|
/// 建表 DDL（INV-D1）：CREATE TABLE + 每索引一条 CREATE [UNIQUE] INDEX，
/// 有序语句数组（执行序）。
pub fn create_table(
  model : @mdl.OrmModel,
  entity : @mdl.OrmEntityModel,
  dialect : @eql.Dialect,
) -> Array[String] raise @mdl.OrmModelError {
  let stmts : Array[String] = [create_table_sql(model, entity, dialect)]
  for idx in entity.indexes {
    stmts.push(create_index_sql(entity.table_name, idx, dialect))
  }
  stmts
}

///|
/// 删表文本
pub fn drop_table(table : String, dialect : @eql.Dialect) -> String {
  "DROP TABLE \{dialect.quote_ident(table)}"
}

///|
/// 删索引文本
pub fn drop_index(name : String, dialect : @eql.Dialect) -> String {
  "DROP INDEX \{dialect.quote_ident(name)}"
}
