/// nop-orm-model/ddl：方言感知 DDL 发射（WI2 DELTA 面）。上游对照（ISS-0045
/// pin，见 `dialect.mbt` 头注）：`nop-persistence/nop-orm/src/main/resources/
/// _vfs/nop/orm/xlib/ddl/ddl.xlib` + 逐方言 `ddl_{h2,h2gis,mariadb,mssql,mysql,
/// mysql5.7,oracle,postgresql,duckdb}.xlib` 规范 9 文件（`_dump/`/`_tmp/` 副本
/// 不作锚）+ `nop-persistence/nop-orm/src/main/java/io/nop/orm/ddl/
/// ShardDdlHelper.java`（`shardTableName ?? table.tableName` 物理表名回退语义）
/// + `DdlSqlCreator.java`（473 行，模板绑定同名位）。
///
/// 既有 `ddl.mbt` 交付面不重做：本文件以 `DdlDialect` 能力输入参数面作方言
/// 2→21 对齐扩展（计划裁决闭项(c)）；两 @eql.Dialect 桥经 `from_eql`。
///
/// INV-DE1（约束/索引命名）：PK = `CONSTRAINT PK_<物理表名> PRIMARY KEY (...)`
/// （基座模板 `constraint PK_${shardTableName ?? table.tableName}` 逐字位）；
/// 唯一键 = `CONSTRAINT <constraint 位，空则 name> UNIQUE (...)`（基座
/// TableUniqueConstraints 同形）；索引名/外键约束名取模型显式名，空名响亮。
/// INV-DE2（多租户 PK 展开）：`tenant_prop` 非空且存在 `NOP_TENANT_ID` 列
/// （code 或 name 位）时 PK 前缀该列（基座 `AddTenantIdToPrimaryKey`/
/// `useTenantPk` 语义）；无该列不展开（无猜测）。
/// INV-DE3（分表展开）：`shard_table_names` 物理名空数组回退逻辑表名
/// （ShardDdlHelper `?? tableName` 语义）；显式物理名重复/空串响亮；每物理表
/// 独立 CREATE + 索引语句（PK 名随物理表名）。
/// INV-DE4（默认值）：`DEFAULT <字面量>` 仅 DefaultValue 面投影——字符串单引号
/// 转义、整数/小数/布尔（基座 trueString=1/falseString=0）；VNull=无子句；
/// List/Map 响亮；mysql 族 mandatory TIMESTAMP 无默认 → DEFAULT CURRENT_
/// TIMESTAMP(3)（ddl_mysql.xlib DefaultValue prepend 位逐字）。
/// INV-DE5（顺序/幂等）：`create_tables_dialect` 按模型实体声明序逐表 CREATE
/// + 索引；`not_gen_code` 实体跳过（基座 CreateTables not-gen 位）；
/// `drop_table_if_exists` 幂等删表（基座 dropTable `{ifExists}` 模板位）。
/// INV-DE6（零 I/O，INV-D5 同构）：输入模型+能力参数，输出 SQL 文本数组。

///|
/// 列定义文本（基座 CreateTable 列序：TYPE → identity → DEFAULT → NULL；
/// ColNullDef mysql 族主键/必填 NOT NULL 否则显式 NULL——error 1171 位）
fn column_def_text(
  d : DdlDialect,
  col : @mdl.OrmColumnModel,
  identity : Bool,
) -> String raise @mdl.OrmModelError {
  let mut parts = "\{d.quote_ident(col.name)} \{d.native_type(col)}"
  if identity {
    if d.identity_clause == "" {
      raise @mdl.OrmModelError::unsupported(
        "no auto-increment clause for dialect \{d.name}",
      )
    }
    parts = parts + d.identity_clause
  }
  let default = default_clause(d, col)
  if default != "" {
    parts = parts + default
  }
  let is_mysql_family = d.name == "mysql" ||
    d.name == "mysql5.7" ||
    d.name == "mariadb"
  if col.primary || col.mandatory {
    parts = parts + " NOT NULL"
  } else if is_mysql_family {
    // ddl_mysql.xlib ColNullDef：非必填显式 NULL（MySQL 8 error 1171 同构）
    parts = parts + " NULL"
  }
  parts
}

///|
/// 默认值子句（INV-DE4；@vae.Value 载体，nop-core 真消费）
fn default_clause(
  d : DdlDialect,
  col : @mdl.OrmColumnModel,
) -> String raise @mdl.OrmModelError {
  // mysql 族 mandatory TIMESTAMP 无默认（ddl_mysql.xlib DefaultValue prepend）
  if d.name == "mysql" || d.name == "mysql5.7" || d.name == "mariadb" {
    if col.std_sql_type == "TIMESTAMP" &&
      col.mandatory &&
      col.default_value is None {
      return " DEFAULT CURRENT_TIMESTAMP(3)"
    }
  }
  match col.default_value {
    None => ""
    Some(@vae.VNull) => ""
    Some(@vae.VStr(s)) => " DEFAULT '\{s.replace(old~="'", new~="''")}'"
    Some(@vae.VInt(i)) => " DEFAULT \{i}"
    Some(@vae.VDec(dec)) => " DEFAULT \{@vae.dec_to_string(dec)}"
    Some(@vae.VBool(b)) => " DEFAULT \{if b { "1" } else { "0" }}"
    Some(@vae.VList(_)) | Some(@vae.VMap(_)) =>
      raise @mdl.OrmModelError::unsupported(
        "no ddl literal for list/map default value",
      )
  }
}

///|
/// PK 列名序（tenant 前缀展开位，INV-DE2）
fn pk_column_names(entity : @mdl.OrmEntityModel) -> Array[String] {
  let names : Array[String] = []
  let has_tenant_col = entity.tenant_prop != "" &&
    entity.columns
    .iter()
    .any(fn(col) { col.code == "NOP_TENANT_ID" || col.name == "NOP_TENANT_ID" })
  if has_tenant_col {
    names.push("NOP_TENANT_ID")
  }
  for col in entity.columns {
    if col.primary {
      names.push(col.name)
    }
  }
  names
}

///|
/// 单表 CREATE TABLE 文本（INV-DE1/DE2）：列定义 + 唯一键 + 命名 PK +
/// 内联命名 FK；`physical` 为物理表名（分表展开位，单表=逻辑表名）。
fn create_table_text(
  model : @mdl.OrmModel,
  entity : @mdl.OrmEntityModel,
  d : DdlDialect,
  physical : String,
  identity : Bool,
) -> String raise @mdl.OrmModelError {
  let parts : Array[String] = []
  for col in entity.columns {
    parts.push(column_def_text(d, col, identity))
  }
  for uk in entity.unique_keys {
    let constraint = if uk.constraint != "" {
      uk.constraint
    } else if uk.name != "" {
      uk.name
    } else {
      raise @mdl.OrmModelError::unsupported(
        "unique key requires explicit constraint/name (no guessed naming)",
      )
    }
    let cols : Array[String] = []
    for name in uk.columns {
      cols.push(d.quote_ident(name))
    }
    parts.push("CONSTRAINT \{constraint} UNIQUE (\{cols.join(", ")})")
  }
  let pk = pk_column_names(entity)
  if pk.length() > 0 {
    let cols : Array[String] = []
    for name in pk {
      cols.push(d.quote_ident(name))
    }
    // 基座模板 `constraint PK_${shardTableName ?? table.tableName}` 逐字位
    parts.push("CONSTRAINT PK_\{physical} PRIMARY KEY (\{cols.join(", ")})")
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
            "CONSTRAINT \{to_one.constraint} FOREIGN KEY (\{d.quote_ident(local_col)}) REFERENCES \{d.quote_ident(ref_table)} (\{d.quote_ident(ref_col)})",
          )
        }
      ToMany(_) => ()
    }
  }
  "CREATE TABLE \{d.quote_ident(physical)} (\n  \{parts.join(",\n  ")}\n)"
}

///|
/// 索引创建文本（索引名显式，空名响亮；INV-DE1）
fn create_index_text(
  table : String,
  idx : @mdl.OrmIndexModel,
  d : DdlDialect,
) -> String raise @mdl.OrmModelError {
  if idx.name == "" {
    raise @mdl.OrmModelError::unsupported(
      "index requires explicit name (no guessed naming)",
    )
  }
  let unique = if idx.unique { "CREATE UNIQUE INDEX " } else { "CREATE INDEX " }
  let cols : Array[String] = []
  for col in idx.columns {
    let dir = if col.desc { " DESC" } else { "" }
    cols.push("\{d.quote_ident(col.name)}\{dir}")
  }
  "\{unique}\{d.quote_ident(idx.name)} ON \{d.quote_ident(table)} (\{cols.join(", ")})"
}

///|
/// 分表物理表名展开（ShardDdlHelper `shardTableName ?? tableName` 回退语义；
/// INV-DE3）：物理名数组空 = 回退逻辑表名（单表）；显式名重复/空串响亮。
pub fn shard_table_names(
  entity : @mdl.OrmEntityModel,
  physical : Array[String],
) -> Array[String] raise @mdl.OrmModelError {
  if physical.length() == 0 {
    return [entity.table_name]
  }
  for name in physical {
    if name == "" {
      raise @mdl.OrmModelError::unsupported(
        "shard physical table name must be non-empty",
      )
    }
  }
  let mut i = 0
  while i < physical.length() {
    let mut j = i + 1
    while j < physical.length() {
      if physical[i] == physical[j] {
        raise @mdl.OrmModelError::unsupported(
          "duplicate shard physical table name \{physical[i]}",
        )
      }
      j = j + 1
    }
    i = i + 1
  }
  physical
}

///|
/// 建表 DDL（单表；identity=false 路径）：CREATE TABLE + 每索引一条
/// CREATE [UNIQUE] INDEX，有序语句数组。
pub fn create_table_dialect(
  model : @mdl.OrmModel,
  entity : @mdl.OrmEntityModel,
  d : DdlDialect,
) -> Array[String] raise @mdl.OrmModelError {
  d.require_ddl_face()
  create_table_physical_dialect(model, entity, d, entity.table_name, false)
}

///|
/// 建表 DDL（identity PK 路径）：单整数 PK 列加方言自增子句（显式策略位；
/// 方言未覆盖/非单整数 PK 响亮）。`DdlDialect::identity_column_def` 单列验证。
pub fn create_table_identity_pk(
  model : @mdl.OrmModel,
  entity : @mdl.OrmEntityModel,
  d : DdlDialect,
) -> Array[String] raise @mdl.OrmModelError {
  d.require_ddl_face()
  let mut pk_count = 0
  let mut pk_is_integer = false
  for col in entity.columns {
    if col.primary {
      pk_count = pk_count + 1
      pk_is_integer = col.std_sql_type == "INTEGER" ||
        col.std_sql_type == "BIGINT"
    }
  }
  if pk_count != 1 || !pk_is_integer {
    raise @mdl.OrmModelError::unsupported(
      "identity pk requires exactly one INTEGER/BIGINT primary column",
    )
  }
  if d.identity_clause == "" {
    raise @mdl.OrmModelError::unsupported(
      "no auto-increment clause for dialect \{d.name}",
    )
  }
  create_table_physical_dialect(model, entity, d, entity.table_name, true)
}

///|
/// 建表 DDL（分表展开）：物理名数组逐表 CREATE + 索引（INV-DE3；空数组回退
/// 逻辑表名）。
pub fn create_table_sharded(
  model : @mdl.OrmModel,
  entity : @mdl.OrmEntityModel,
  d : DdlDialect,
  physical : Array[String],
) -> Array[String] raise @mdl.OrmModelError {
  d.require_ddl_face()
  let stmts : Array[String] = []
  for name in shard_table_names(entity, physical) {
    for stmt in create_table_physical_dialect(model, entity, d, name, false) {
      stmts.push(stmt)
    }
  }
  stmts
}

///|
/// 单物理表语句族（create_table_text + 索引；identity 位显式）
fn create_table_physical_dialect(
  model : @mdl.OrmModel,
  entity : @mdl.OrmEntityModel,
  d : DdlDialect,
  physical : String,
  identity : Bool,
) -> Array[String] raise @mdl.OrmModelError {
  let stmts : Array[String] = [
    create_table_text(model, entity, d, physical, identity),
  ]
  for idx in entity.indexes {
    stmts.push(create_index_text(physical, idx, d))
  }
  stmts
}

///|
/// 全模型建表（INV-DE5）：实体声明序逐表 CREATE + 索引；not_gen_code 跳过
/// （基座 CreateTables `!table.containsTag('not-gen')` 位投影）。
pub fn create_tables_dialect(
  model : @mdl.OrmModel,
  d : DdlDialect,
) -> Array[String] raise @mdl.OrmModelError {
  d.require_ddl_face()
  let stmts : Array[String] = []
  for entity in model.entities {
    if entity.not_gen_code {
      continue
    }
    for
      stmt in create_table_physical_dialect(
        model,
        entity,
        d,
        entity.table_name,
        false,
      ) {
      stmts.push(stmt)
    }
  }
  stmts
}

///|
/// 删表文本
pub fn drop_table_dialect(
  table : String,
  d : DdlDialect,
) -> String raise @mdl.OrmModelError {
  d.require_ddl_face()
  "DROP TABLE \{d.quote_ident(table)}"
}

///|
/// 幂等删表（基座 dropTable `{ifExists}` 模板位：`drop table  if exists  t`）
pub fn drop_table_if_exists(
  table : String,
  d : DdlDialect,
) -> String raise @mdl.OrmModelError {
  d.require_ddl_face()
  "DROP TABLE IF EXISTS \{d.quote_ident(table)}"
}

///|
/// 删索引文本：基座=mysql ON TABLE 形态；h2/h2gis/postgresql/postgis/oracle/
/// mssql 经 ddl_*.xlib DropIndex 覆盖 = 名称独解。
pub fn drop_index_dialect(
  name : String,
  table : String,
  d : DdlDialect,
) -> String raise @mdl.OrmModelError {
  d.require_ddl_face()
  if d.drop_index_name_only {
    "DROP INDEX \{d.quote_ident(name)}"
  } else {
    "DROP INDEX \{d.quote_ident(name)} ON \{d.quote_ident(table)}"
  }
}

///|
/// 方言感知 apply（apply_diff 的 21 方言面）：复用既有稳定档序（INV-D4），
/// 文本发射换 `DdlDialect` 位——oracle AddColumn 括号形态、DROP INDEX 逐方言
/// 形态、约束命名与列定义随 dialect.mbt 投影。未支持操作已在 diff 阶段响亮，
/// apply 对直接构造的非法操作同样响亮（纵深防御）。
pub fn apply_diff_dialect(
  ops : Array[DiffOp],
  d : DdlDialect,
) -> Array[String] raise @mdl.OrmModelError {
  d.require_ddl_face()
  let stmts : Array[String] = []
  for op in stable_sort_by_rank(ops) {
    match op {
      DropTable(table) => stmts.push(drop_table_dialect(table, d))
      AddTable(entity) =>
        // 载荷实体自含索引 → 表语句单独发（索引归 AddIndex 档，INV-D3 单点面）
        stmts.push(create_table_text_standalone(entity, d))
      DropColumn(table, name) =>
        stmts.push(
          "ALTER TABLE \{d.quote_ident(table)} DROP COLUMN \{d.quote_ident(name)}",
        )
      AddColumn(table, col) => {
        let col_def = column_def_text(d, col, false)
        if d.add_column_parens {
          // ddl_oracle.xlib AddColumn：`alter table t add ( col TYPE ... )`
          stmts.push("ALTER TABLE \{d.quote_ident(table)} ADD (\{col_def})")
        } else {
          stmts.push(
            "ALTER TABLE \{d.quote_ident(table)} ADD COLUMN \{col_def}",
          )
        }
      }
      AddUniqueKey(table, uk) => {
        let cols : Array[String] = []
        for name in uk.columns {
          cols.push(d.quote_ident(name))
        }
        let constraint = if uk.constraint != "" {
          uk.constraint
        } else {
          uk.name
        }
        stmts.push(
          "ALTER TABLE \{d.quote_ident(table)} ADD CONSTRAINT \{constraint} UNIQUE (\{cols.join(", ")})",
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
          "ALTER TABLE \{d.quote_ident(table)} ADD CONSTRAINT \{to_one.constraint} FOREIGN KEY (\{d.quote_ident(local_col)}) REFERENCES \{d.quote_ident(to_one.ref_entity_name)} (\{d.quote_ident(ref_col)})",
        )
      }
      DropIndex(table, name) => stmts.push(drop_index_dialect(name, table, d))
      AddIndex(table, idx) => stmts.push(create_index_text(table, idx, d))
    }
  }
  stmts
}

///|
/// apply 内建表语句（索引另档发；FK 恒由 AddForeignKey 操作承载，INV-D3）
fn create_table_text_standalone(
  entity : @mdl.OrmEntityModel,
  d : DdlDialect,
) -> String raise @mdl.OrmModelError {
  let parts : Array[String] = []
  for col in entity.columns {
    parts.push(column_def_text(d, col, false))
  }
  for uk in entity.unique_keys {
    let cols : Array[String] = []
    for name in uk.columns {
      cols.push(d.quote_ident(name))
    }
    let constraint = if uk.constraint != "" { uk.constraint } else { uk.name }
    parts.push("CONSTRAINT \{constraint} UNIQUE (\{cols.join(", ")})")
  }
  let pk = pk_column_names(entity)
  if pk.length() > 0 {
    let cols : Array[String] = []
    for name in pk {
      cols.push(d.quote_ident(name))
    }
    parts.push(
      "CONSTRAINT PK_\{entity.table_name} PRIMARY KEY (\{cols.join(", ")})",
    )
  }
  "CREATE TABLE \{d.quote_ident(entity.table_name)} (\n  \{parts.join(",\n  ")}\n)"
}
