/// dialect 包测试矩阵（WI2）：方言词表守卫 + 类型点位 + 期望 DDL 文本向量
/// （7 方言有界集）+ sequence/identity + 命名/展开/过滤/档序。黑盒测试落
/// wbtest（既有 ddl_wbtest.mbt 先例族）；期望向量 = 规范化投影对照上游
/// `ddl_*.xlib`（ISS-0045 pin，README 登记规范化位）。

///|
/// 响亮路径断言辅助（捕获 EUnsupportedOp 形；成功 = abort）
fn chk_unsupported(body : () -> Unit raise @mdl.OrmModelError) -> Unit {
  let mut caught = false
  body() catch {
    EUnsupportedOp(_) => caught = true
    _ => caught = false
  }
  if !caught {
    abort("expected EUnsupportedOp")
  }
}

///|
/// 向量夹具列族：全类型行（geo/uuid 列按方言能力加入；oracle 无 UUID 映射）
fn vector_entity(
  with_geo : Bool,
  with_uuid : Bool,
) -> @mdl.OrmEntityModel raise @mdl.OrmModelError {
  let user = @mdl.OrmEntityModel::new("User", "sys_user")
  let id = @mdl.OrmColumnModel::new("id", "BIGINT")
  id.primary = true
  id.mandatory = true
  user.add_column(id)
  let name_col = @mdl.OrmColumnModel::new("name", "VARCHAR")
  name_col.precision = Some(50)
  name_col.mandatory = true
  user.add_column(name_col)
  let amount = @mdl.OrmColumnModel::new("amount", "DECIMAL")
  amount.precision = Some(12)
  amount.scale = Some(2)
  user.add_column(amount)
  let flag = @mdl.OrmColumnModel::new("flag", "BOOLEAN")
  user.add_column({ ..flag, default_value: Some(@vae.VBool(true)), })
  if with_uuid {
    let uid = @mdl.OrmColumnModel::new("uid", "UUID")
    user.add_column(uid)
    user.add_unique_key({
      name: "uk_user_uid",
      columns: ["uid"],
      constraint: "uk_user_uid",
      comment: "",
      display_name: "",
      tag_set: [],
    })
  }
  let info = @mdl.OrmColumnModel::new("info", "JSON")
  user.add_column(info)
  let bio = @mdl.OrmColumnModel::new("bio", "CLOB")
  user.add_column(bio)
  let created = @mdl.OrmColumnModel::new("created", "DATETIME")
  user.add_column(created)
  if with_geo {
    user.add_column(@mdl.OrmColumnModel::new("geom", "GEOMETRY"))
  }
  user.add_index({
    name: "idx_user_name",
    columns: [{ name: "name", desc: true, }],
    unique: false,
    index_type: "",
    comment: "",
    display_name: "",
  })
  user
}

///|
/// 向量容器（单实体）
fn vector_model(
  entity : @mdl.OrmEntityModel,
) -> @mdl.OrmModel raise @mdl.OrmModelError {
  let model = @mdl.OrmModel::new()
  model.add_entity(entity)
  model
}

///|
/// 期望 DDL 向量（规范化投影；README 登记规范化位：关键字大写、DATETIME→
/// 方言时间点、约束名不引号、默认值字面量布尔=1/0 基座）
test "wi2 ddl vector mysql/mysql5.7 (canonical ddl_mysql.xlib projection)" {
  let d = ddl_dialect("mysql")
  let stmts = create_table_dialect(
    vector_model(vector_entity(true, true)),
    vector_entity(true, true),
    d,
  )
  chk(
    stmts[0] ==
    "CREATE TABLE `sys_user` (\n  `id` BIGINT NOT NULL,\n  `name` VARCHAR(50) NOT NULL,\n  `amount` DECIMAL(12,2) NULL,\n  `flag` BOOLEAN DEFAULT 1 NULL,\n  `uid` CHAR(36) NULL,\n  `info` JSON NULL,\n  `bio` LONGTEXT NULL,\n  `created` DATETIME NULL,\n  `geom` GEOMETRY NULL,\n  CONSTRAINT uk_user_uid UNIQUE (`uid`),\n  CONSTRAINT PK_sys_user PRIMARY KEY (`id`)\n)",
  )
  chk(stmts[1] == "CREATE INDEX `idx_user_name` ON `sys_user` (`name` DESC)")
  // mysql5.7 经 x:extends 继承 mysql（DDL 发射位全同；双登记差异在 lateral/
  // ddlTxn/窗口函数 capabilityBits，非 DDL 文本）
  let d57 = ddl_dialect("mysql5.7")
  let stmts57 = create_table_dialect(
    vector_model(vector_entity(true, true)),
    vector_entity(true, true),
    d57,
  )
  chk(stmts57[0] == stmts[0] && stmts57[1] == stmts[1])
  // drop 形态：幂等删表（基座 {ifExists} 模板）+ DROP INDEX ON TABLE（基座形态）
  chk(drop_table_if_exists("sys_user", d) == "DROP TABLE IF EXISTS `sys_user`")
  chk(
    drop_index_dialect("idx_user_name", "sys_user", d) ==
    "DROP INDEX `idx_user_name` ON `sys_user`",
  )
}

///|
test "wi2 ddl vector postgresql/postgis (canonical ddl_postgresql.xlib projection)" {
  let d = ddl_dialect("postgresql")
  let stmts = create_table_dialect(
    vector_model(vector_entity(false, true)),
    vector_entity(false, true),
    d,
  )
  chk(
    stmts[0] ==
    "CREATE TABLE \"sys_user\" (\n  \"id\" INT8 NOT NULL,\n  \"name\" VARCHAR(50) NOT NULL,\n  \"amount\" NUMERIC(12,2),\n  \"flag\" BOOLEAN DEFAULT 1,\n  \"uid\" UUID,\n  \"info\" JSON,\n  \"bio\" TEXT,\n  \"created\" TIMESTAMP,\n  CONSTRAINT uk_user_uid UNIQUE (\"uid\"),\n  CONSTRAINT PK_sys_user PRIMARY KEY (\"id\")\n)",
  )
  chk(
    stmts[1] == "CREATE INDEX \"idx_user_name\" ON \"sys_user\" (\"name\" DESC)",
  )
  // postgresql 无 GEOMETRY 映射（geo 归 postgis 显式覆盖）→ 响亮
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = create_table_dialect(
      vector_model(vector_entity(true, true)),
      vector_entity(true, true),
      d,
    )
  })
  // postgis = postgresql + geo-support 组合位：GEOMETRY 列可发射
  let dp = ddl_dialect("postgis")
  let stmts_geo = create_table_dialect(
    vector_model(vector_entity(true, true)),
    vector_entity(true, true),
    dp,
  )
  chk(stmts_geo[0].contains("\"geom\" GEOMETRY"))
  // DROP INDEX 名称独解（ddl_postgresql.xlib DropIndex 覆盖）
  chk(
    drop_index_dialect("idx_user_name", "sys_user", dp) ==
    "DROP INDEX \"idx_user_name\"",
  )
}

///|
test "wi2 ddl vector oracle (canonical ddl_oracle.xlib projection)" {
  let d = ddl_dialect("oracle")
  let stmts = create_table_dialect(
    vector_model(vector_entity(false, false)),
    vector_entity(false, false),
    d,
  )
  chk(
    stmts[0] ==
    "CREATE TABLE \"sys_user\" (\n  \"id\" BIGINT NOT NULL,\n  \"name\" VARCHAR2(50) NOT NULL,\n  \"amount\" NUMBER(12,2),\n  \"flag\" BOOLEAN DEFAULT 1,\n  \"info\" JSON,\n  \"bio\" CLOB,\n  \"created\" TIMESTAMP,\n  CONSTRAINT PK_sys_user PRIMARY KEY (\"id\")\n)",
  )
  // oracle 无 UUID 映射 → 响亮（fail-closed，对齐上游
  // ERR_DIALECT_STD_DATA_TYPE_NOT_SUPPORTED）
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = d.native_type(@mdl.OrmColumnModel::new("uid", "UUID"))
  })
  // AddColumn 括号形态（ddl_oracle.xlib AddColumn）
  let col = @mdl.OrmColumnModel::new("extra", "VARCHAR")
  col.precision = Some(20)
  let stmts2 = apply_diff_dialect([AddColumn("sys_user", col)], d)
  chk(stmts2[0] == "ALTER TABLE \"sys_user\" ADD (\"extra\" VARCHAR2(20))")
  chk(
    drop_index_dialect("idx_user_name", "sys_user", d) ==
    "DROP INDEX \"idx_user_name\"",
  )
}

///|
test "wi2 ddl vector h2/h2gis (canonical ddl_h2.xlib projection)" {
  let d = ddl_dialect("h2")
  let stmts = create_table_dialect(
    vector_model(vector_entity(true, true)),
    vector_entity(true, true),
    d,
  )
  chk(
    stmts[0] ==
    "CREATE TABLE \"sys_user\" (\n  \"id\" BIGINT NOT NULL,\n  \"name\" VARCHAR(50) NOT NULL,\n  \"amount\" NUMERIC(12,2),\n  \"flag\" BOOLEAN DEFAULT 1,\n  \"uid\" UUID,\n  \"info\" JSON,\n  \"bio\" CLOB,\n  \"created\" TIMESTAMP,\n  \"geom\" GEOMETRY,\n  CONSTRAINT uk_user_uid UNIQUE (\"uid\"),\n  CONSTRAINT PK_sys_user PRIMARY KEY (\"id\")\n)",
  )
  // h2gis = h2 + geo-support（ddl_h2gis.xlib extends ddl_h2.xlib 空覆盖）
  let dg = ddl_dialect("h2gis")
  let stmts_g = create_table_dialect(
    vector_model(vector_entity(true, true)),
    vector_entity(true, true),
    dg,
  )
  chk(stmts_g[0] == stmts[0] && stmts_g[1] == stmts[1])
  // DROP INDEX 名称独解（ddl_h2.xlib DropIndex 覆盖）
  chk(
    drop_index_dialect("idx_user_name", "sys_user", d) ==
    "DROP INDEX \"idx_user_name\"",
  )
}

///|
/// not-run(host-unavailable) 边界（WI1 carrier 词表对齐）：mariadb/mssql/
/// duckdb/db2/dm/tdengine/default 七条不设期望 DDL 向量（宿主后续 live WI）；
/// 本测试仅钉词表+kind+点位抽样，不锁全 DDL 文本。
test "wi2 not-run dialects registry + point checks (no ddl vectors)" {
  for name in ["mariadb", "mssql", "duckdb", "db2", "dm", "tdengine"] {
    let d = ddl_dialect(name)
    chk(d.kind == "real-db")
  }
  chk(ddl_dialect("default").kind == "default-base")
  // 点位抽样（类型映射面活，向量面 not-run）
  chk(
    ddl_dialect("mssql").native_type(@mdl.OrmColumnModel::new("f", "BOOLEAN")) ==
    "BIT",
  )
  chk(
    ddl_dialect("tdengine").native_type(
      @mdl.OrmColumnModel::new("f", "BOOLEAN"),
    ) ==
    "BOOL",
  )
  chk(
    ddl_dialect("duckdb").native_type(
      @mdl.OrmColumnModel::new("f", "TIMESTAMP_WITH_LOCAL_TIME_ZONE"),
    ) ==
    "TIMESTAMP WITH TIME ZONE",
  )
  chk(
    ddl_dialect("dm").native_type(@mdl.OrmColumnModel::new("f", "GEOMETRY")) ==
    "GEOMETRY",
  )
  // db2/default 基座最小投影：映射外响亮（JSON/GEO fail-closed）
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = ddl_dialect("db2").native_type(
      @mdl.OrmColumnModel::new("f", "JSON"),
    )
  })
}

///|
/// 方言词表守卫（WI1 21 条 ↔ wi2-ddl-face/词表；runner 侧矩阵一致性由守卫
/// 对账——零 nop-compat import）
test "wi1 dialect vocabulary guard (21 names, kinds, carriers)" {
  let names = ddl_dialect_names()
  chk(names.length() == 21)
  // 字典序守卫 = 期望序列逐位相等（WI1 生成序 codepoint-lex）
  let expected = [
    "db2", "default", "dm", "duckdb", "es", "geo-support", "h2", "h2gis", "mariadb",
    "mssql", "mysql", "mysql5.7", "oracle", "oracle-reverse", "postgis", "postgresql",
    "tdengine", "test-interval-literal", "test-nulls-features", "test-window-features",
    "window-expr-support",
  ]
  chk(names == expected)
  // kind 封闭词汇
  let kinds = Map::from_array([
    ("db2", "real-db"),
    ("default", "default-base"),
    ("dm", "real-db"),
    ("duckdb", "real-db"),
    ("es", "special-store"),
    ("geo-support", "capability-mixin"),
    ("h2", "real-db"),
    ("h2gis", "real-db"),
    ("mariadb", "real-db"),
    ("mssql", "real-db"),
    ("mysql", "real-db"),
    ("mysql5.7", "real-db"),
    ("oracle", "real-db"),
    ("oracle-reverse", "reverse-helper"),
    ("postgis", "real-db"),
    ("postgresql", "real-db"),
    ("tdengine", "real-db"),
    ("test-interval-literal", "capability-mixin"),
    ("test-nulls-features", "capability-mixin"),
    ("test-window-features", "capability-mixin"),
    ("window-expr-support", "capability-mixin"),
  ])
  for name in names {
    let d = ddl_dialect(name)
    chk(d.name == name)
    chk(kinds.get(name) == Some(d.kind))
  }
  // 13 real-db ↔ wi2-ddl-face:<name> carrier 词表（逐字派生面）
  let carriers : Array[String] = []
  for name in names {
    let d = ddl_dialect(name)
    if d.kind == "real-db" {
      carriers.push("wi2-ddl-face:\{name}")
    }
  }
  chk(carriers.length() == 13)
  chk(
    carriers.contains("wi2-ddl-face:mysql") &&
    carriers.contains("wi2-ddl-face:postgresql") &&
    carriers.contains("wi2-ddl-face:postgis") &&
    carriers.contains("wi2-ddl-face:h2gis"),
  )
  // es/mixin/reverse 非 DDL face（INV-DD2）
  for
    name in [
      "es", "geo-support", "window-expr-support", "oracle-reverse", "test-nulls-features",
      "test-interval-literal", "test-window-features",
    ] {
    chk_unsupported(fn() raise @mdl.OrmModelError {
      ddl_dialect(name).require_ddl_face()
    })
  }
  // 未知名响亮（INV-DD1）
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = ddl_dialect("nosuchdb")
  })
  // 既有两方言桥
  chk(DdlDialect::from_eql(MySql).name == "mysql")
  chk(DdlDialect::from_eql(Postgres).name == "postgresql")
}

///|
/// sequence/identity 策略（IDialect sequence API + AutoIncrementClause 位）
test "wi2 sequence and identity strategies per dialect" {
  let h2 = ddl_dialect("h2")
  chk(
    h2.create_sequence_sql("seq_user", 1L, 50L) ==
    "CREATE SEQUENCE \"seq_user\" START WITH 1 INCREMENT BY 50",
  )
  chk(h2.sequence_nextval_sql("seq_user") == "SELECT NEXT VALUE FOR seq_user")
  chk(h2.drop_sequence_sql("seq_user") == "DROP SEQUENCE \"seq_user\"")
  let pg = ddl_dialect("postgresql")
  chk(pg.sequence_nextval_sql("seq_user") == "SELECT NEXTVAL('seq_user')")
  let ora = ddl_dialect("oracle")
  chk(
    ora.sequence_nextval_sql("seq_user") == "SELECT seq_user.NEXTVAL FROM DUAL",
  )
  // mysql 位假 → 响亮；duckdb 位真但模板缺 → 响亮（INV-DD3）
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = ddl_dialect("mysql").create_sequence_sql("s", 1L, 1L)
  })
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = ddl_dialect("duckdb").create_sequence_sql("s", 1L, 1L)
  })
  // identity 子句逐方言
  let col = @mdl.OrmColumnModel::new("id", "BIGINT")
  chk(
    ddl_dialect("mysql").identity_column_def(col) ==
    "`id` BIGINT AUTO_INCREMENT",
  )
  chk(
    ddl_dialect("postgresql").identity_column_def(col) ==
    "\"id\" INT8 GENERATED BY DEFAULT AS IDENTITY",
  )
  chk(
    ddl_dialect("oracle").identity_column_def(col) ==
    "\"id\" BIGINT GENERATED BY DEFAULT AS IDENTITY",
  )
  chk(
    ddl_dialect("mssql").identity_column_def(col) ==
    "\"id\" BIGINT IDENTITY(1,1)",
  )
  // 未覆盖/非整数列响亮
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = ddl_dialect("duckdb").identity_column_def(col)
  })
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = ddl_dialect("mysql").identity_column_def(
      @mdl.OrmColumnModel::new("id", "VARCHAR"),
    )
  })
  // identity PK 建表路径（单整数 PK 才可）
  let model = vector_model(vector_entity(false, true))
  let entity = model.find_entity("User").unwrap()
  let stmts = create_table_identity_pk(model, entity, ddl_dialect("postgresql"))
  chk(stmts[0].contains("\"id\" INT8 GENERATED BY DEFAULT AS IDENTITY"))
  // 非单整数 PK 响亮（vector 夹具 uid 非主键——把两列标 primary 构造复合 PK）
  let e2 = @mdl.OrmEntityModel::new("T", "t_x")
  let c1 = @mdl.OrmColumnModel::new("a", "BIGINT")
  c1.primary = true
  let c2 = @mdl.OrmColumnModel::new("b", "BIGINT")
  c2.primary = true
  e2.add_column(c1)
  e2.add_column(c2)
  let m2 = vector_model(e2)
  let e2b = m2.find_entity("T").unwrap()
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = create_table_identity_pk(m2, e2b, ddl_dialect("mysql"))
  })
}

///|
/// 约束/索引命名 + 多租户 PK 展开（INV-DE1/DE2）
test "wi2 constraint naming and tenant pk expansion" {
  let d = ddl_dialect("postgresql")
  let model = vector_model(vector_entity(false, true))
  let entity = model.find_entity("User").unwrap()
  let stmts = create_table_dialect(model, entity, d)
  chk(stmts[0].contains("CONSTRAINT uk_user_uid UNIQUE (\"uid\")"))
  chk(stmts[0].contains("CONSTRAINT PK_sys_user PRIMARY KEY (\"id\")"))
  // 唯一键无 constraint 且无 name → 响亮（无猜测命名）
  let e2 = @mdl.OrmEntityModel::new("T", "t_x")
  e2.add_column(@mdl.OrmColumnModel::new("a", "BIGINT"))
  e2.add_unique_key({
    name: "",
    columns: ["a"],
    constraint: "",
    comment: "",
    display_name: "",
    tag_set: [],
  })
  let m2 = vector_model(e2)
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = create_table_dialect(m2, m2.find_entity("T").unwrap(), d)
  })
  // 多租户：tenant_prop 非空 + NOP_TENANT_ID 列 → PK 前缀（基座 useTenantPk 位）
  let et0 = @mdl.OrmEntityModel::new("T", "t_tenant")
  let et = { ..et0, tenant_prop: "tenantId", }
  let tc = @mdl.OrmColumnModel::new("NOP_TENANT_ID", "VARCHAR")
  tc.mandatory = true
  et.add_column(tc)
  let idc = @mdl.OrmColumnModel::new("id", "BIGINT")
  idc.primary = true
  et.add_column(idc)
  let mt = vector_model(et)
  let stmts_t = create_table_dialect(mt, mt.find_entity("T").unwrap(), d)
  chk(
    stmts_t[0].contains(
      "CONSTRAINT PK_t_tenant PRIMARY KEY (\"NOP_TENANT_ID\", \"id\")",
    ),
  )
  // 无 NOP_TENANT_ID 列不展开（无猜测）
  let et20 = @mdl.OrmEntityModel::new("T", "t_tenant2")
  let et2 = { ..et20, tenant_prop: "tenantId", }
  let idc2 = @mdl.OrmColumnModel::new("id", "BIGINT")
  idc2.primary = true
  et2.add_column(idc2)
  let mt2 = vector_model(et2)
  let stmts_t2 = create_table_dialect(mt2, mt2.find_entity("T").unwrap(), d)
  chk(stmts_t2[0].contains("CONSTRAINT PK_t_tenant2 PRIMARY KEY (\"id\")"))
}

///|
/// 分表展开（ShardDdlHelper shardTableName ?? tableName 回退；INV-DE3）
test "wi2 shard table expansion fallback and fail-closed" {
  let d = ddl_dialect("mysql")
  let model = vector_model(vector_entity(false, true))
  let entity = model.find_entity("User").unwrap()
  // 空物理名数组 = 回退逻辑表名（ShardDdlHelper ?? 语义）
  let single = create_table_sharded(model, entity, d, [])
  chk(single[0] == create_table_dialect(model, entity, d)[0])
  // N 物理表逐表展开：PK 名随物理表名
  let multi = create_table_sharded(model, entity, d, [
    "sys_user_0", "sys_user_1",
  ])
  chk(multi.length() == 4)
  chk(multi[0].contains("CREATE TABLE `sys_user_0`"))
  chk(multi[0].contains("CONSTRAINT PK_sys_user_0 PRIMARY KEY"))
  chk(multi[2].contains("CREATE TABLE `sys_user_1`"))
  chk(multi[2].contains("CONSTRAINT PK_sys_user_1 PRIMARY KEY"))
  // 重复/空串物理名响亮
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = shard_table_names(entity, ["t", "t"])
  })
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = shard_table_names(entity, ["t", ""])
  })
}

///|
/// 顺序/幂等（INV-DE5）+ es out-of-ddl-scope 响亮
test "wi2 ddl ordering idempotency and es guard" {
  let d = ddl_dialect("h2")
  let model = @mdl.OrmModel::new()
  let a = @mdl.OrmEntityModel::new("A", "t_a")
  a.add_column(@mdl.OrmColumnModel::new("id", "BIGINT"))
  let skip0 = @mdl.OrmEntityModel::new("Skip", "t_skip")
  let skip = { ..skip0, not_gen_code: true, }
  skip.add_column(@mdl.OrmColumnModel::new("id", "BIGINT"))
  let b = @mdl.OrmEntityModel::new("B", "t_b")
  b.add_column(@mdl.OrmColumnModel::new("id", "BIGINT"))
  let idx : @mdl.OrmIndexModel = {
    name: "idx_b_id",
    columns: [@mdl.OrmIndexColumnModel::{ name: "id", desc: false, }],
    unique: false,
    index_type: "",
    comment: "",
    display_name: "",
  }
  b.add_index(idx)
  model.add_entity(a)
  model.add_entity(skip)
  model.add_entity(b)
  let stmts = create_tables_dialect(model, d)
  // 声明序：A 表 → B 表 → B 索引；not-gen 跳过（幂等重建面）
  chk(stmts.length() == 3)
  chk(stmts[0].contains("CREATE TABLE \"t_a\""))
  chk(stmts[1].contains("CREATE TABLE \"t_b\""))
  chk(stmts[2] == "CREATE INDEX \"idx_b_id\" ON \"t_b\" (\"id\")")
  // 幂等删表
  chk(drop_table_if_exists("t_a", d) == "DROP TABLE IF EXISTS \"t_a\"")
  // es = out-of-ddl-scope：任何发射位响亮（INV-DD2）
  let es = ddl_dialect("es")
  chk_unsupported(fn() raise @mdl.OrmModelError { es.require_ddl_face() })
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = drop_table_dialect("t", es)
  })
}

///|
/// 默认值字面量（INV-DE4）
test "wi2 default value literals per dialect" {
  let d = ddl_dialect("postgresql")
  let e = @mdl.OrmEntityModel::new("T", "t_def")
  let s = @mdl.OrmColumnModel::new("s", "VARCHAR")
  e.add_column({ ..s, default_value: Some(@vae.VStr("it's")), })
  let n = @mdl.OrmColumnModel::new("n", "BIGINT")
  e.add_column({ ..n, default_value: Some(@vae.VInt(42L)), })
  let dec = @mdl.OrmColumnModel::new("dec", "DECIMAL")
  e.add_column({
    ..dec,
    default_value: Some(@vae.VDec(@vae.dec_parse("1.5").unwrap())),
  })
  let b = @mdl.OrmColumnModel::new("b", "BOOLEAN")
  e.add_column({ ..b, default_value: Some(@vae.VBool(false)), })
  let ts = @mdl.OrmColumnModel::new("ts", "TIMESTAMP")
  ts.mandatory = true
  e.add_column(ts)
  let model = vector_model(e)
  let entity = model.find_entity("T").unwrap()
  let stmts = create_table_dialect(model, entity, d)
  chk(stmts[0].contains("\"s\" VARCHAR DEFAULT 'it''s'"))
  chk(stmts[0].contains("\"n\" INT8 DEFAULT 42"))
  chk(stmts[0].contains("\"dec\" NUMERIC DEFAULT 1.5"))
  chk(stmts[0].contains("\"b\" BOOLEAN DEFAULT 0"))
  // VNull/List/Map 边界：VNull=无子句；List 响亮
  let nul = @mdl.OrmColumnModel::new("nul", "VARCHAR")
  let nul = { ..nul, default_value: Some(@vae.VNull), }
  chk(!column_def_text(d, nul, false).contains("DEFAULT"))
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let bad0 = @mdl.OrmColumnModel::new("bad", "VARCHAR")
    let bad = { ..bad0, default_value: Some(@vae.VList([])), }
    let _ = column_def_text(d, bad, false)
  })
  // mysql 族 mandatory TIMESTAMP 无默认 → DEFAULT CURRENT_TIMESTAMP(3)
  let dm = ddl_dialect("mysql")
  let ts2 = @mdl.OrmColumnModel::new("ts2", "TIMESTAMP")
  ts2.mandatory = true
  chk(
    column_def_text(dm, ts2, false) ==
    "`ts2` TIMESTAMP DEFAULT CURRENT_TIMESTAMP(3) NOT NULL",
  )
}

///|
/// useless-diff 过滤 + type-change 响亮扩展（OrmDbDiffer 投影；INV-DF1~DF3）
fn diff_fixture_pair() -> (@mdl.OrmModel, @mdl.OrmModel) raise @mdl.OrmModelError {
  let mk = fn(comment : String) -> @mdl.OrmModel raise @mdl.OrmModelError {
    let model = @mdl.OrmModel::new()
    let e = @mdl.OrmEntityModel::new("T", "t_x")
    let id = @mdl.OrmColumnModel::new("id", "BIGINT")
    id.primary = true
    e.add_column(id)
    let name_col = @mdl.OrmColumnModel::new("name", "VARCHAR")
    e.add_column({ ..name_col, comment, })
    model.add_entity(e)
    model
  }
  (mk(""), mk("备注更新"))
}

///|
test "wi2 useless-diff filter drops comment-only noise" {
  let (before, _after) = diff_fixture_pair()
  // 手工构造 AddColumn 备注-噪音操作（同名列已存在，仅 comment 不同）
  let col = @mdl.OrmColumnModel::new("name", "VARCHAR")
  let col = { ..col, comment: "备注更新", }
  let ops = [AddColumn("t_x", col)]
  chk(filter_useless_ops(before, ops).length() == 0)
  // before 无对应物 = 真新增，保留
  let fresh = @mdl.OrmColumnModel::new("extra", "VARCHAR")
  chk(filter_useless_ops(before, [AddColumn("t_x", fresh)]).length() == 1)
  // DropTable 不被过滤
  chk(filter_useless_ops(before, [DropTable("t_x")]).length() == 1)
}

///|
test "wi2 type-change loud extension (precision/scale/mandatory/default)" {
  let (before, _) = diff_fixture_pair()
  // precision 变更响亮
  let after1 = @mdl.OrmModel::new()
  let e1 = @mdl.OrmEntityModel::new("T", "t_x")
  let id1 = @mdl.OrmColumnModel::new("id", "BIGINT")
  id1.primary = true
  e1.add_column(id1)
  let name1 = @mdl.OrmColumnModel::new("name", "VARCHAR")
  name1.precision = Some(100)
  e1.add_column(name1)
  after1.add_entity(e1)
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = diff_models_checked(before, after1)
  })
  // mandatory 变更响亮
  let after2 = @mdl.OrmModel::new()
  let e2 = @mdl.OrmEntityModel::new("T", "t_x")
  let id2 = @mdl.OrmColumnModel::new("id", "BIGINT")
  id2.primary = true
  e2.add_column(id2)
  let name2 = @mdl.OrmColumnModel::new("name", "VARCHAR")
  name2.mandatory = true
  e2.add_column(name2)
  after2.add_entity(e2)
  chk_unsupported(fn() raise @mdl.OrmModelError {
    let _ = diff_models_checked(before, after2)
  })
  // 备注变更不响亮、不过滤出操作（组合入口 INV-DF3 全链）
  let (_, after_comment) = diff_fixture_pair()
  chk(diff_models_checked(before, after_comment).length() == 0)
}
