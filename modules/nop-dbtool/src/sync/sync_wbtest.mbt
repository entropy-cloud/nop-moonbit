/// sync 包测试矩阵：档序精确断言（INV-SY2 表 add→update→remove；表内 add 列→
/// drop 索引→drop 唯一键→drop 列→add 唯一键→add 索引）、无用差过滤矩阵
/// （INV-SY5）、列类型变更/列 modify 响亮（INV-SY2）、UK/索引 update=drop+add、
/// 索引删除忽略（INV-SY3）、UK 删除（INV-SY4）、defaultValue 函数名归一
/// （INV-SY6）、双方言引用形态（INV-SY7）、compare 复用 WI3 封闭八操作
/// （INV-SY1）。黑盒测试落 wbtest（WI24 先例族）。

///|
/// 测试断言辅助（WI3 先例形）
fn chk(cond : Bool) -> Unit {
  if !cond {
    abort("guard failed")
  }
}

///|
/// 列构造（类型经 INV-M8 绑定）
fn col(
  name : String,
  sql_type : String,
) -> @mdl.OrmColumnModel raise @mdl.OrmModelError {
  @mdl.OrmColumnModel::new(name, sql_type)
}

///|
/// 单列表实体 + 主键位
fn pk_col(
  table : String,
  sql_type : String,
) -> @mdl.OrmEntityModel raise @mdl.OrmModelError {
  let e = @mdl.OrmEntityModel::new(table, table)
  let c = col("id", sql_type)
  c.primary = true
  e.add_column(c)
  e
}

///|
/// 单列（非主键）实体
fn one_col(
  table : String,
  name : String,
  sql_type : String,
) -> @mdl.OrmEntityModel raise @mdl.OrmModelError {
  let e = @mdl.OrmEntityModel::new(table, table)
  e.add_column(col(name, sql_type))
  e
}

///|
test "compare reuses WI3 diff_models closed 8-op set (INV-SY1)" {
  let before = @mdl.OrmModel::new()
  before.add_entity(one_col("t1", "a", "INTEGER"))
  let after = @mdl.OrmModel::new()
  let e = one_col("t1", "a", "INTEGER")
  e.add_column(col("b", "VARCHAR"))
  after.add_entity(e)
  let ops = compare(before, after) catch { _ => abort("compare failed") }
  chk(ops.length() == 1)
  match ops[0] {
    @ddl.AddColumn(table, c) => chk(table == "t1" && c.name == "b")
    _ => abort("expected AddColumn")
  }
  // 列类型变更经 compare 响亮（WI3 ④ 语义原样）
  let after2 = @mdl.OrmModel::new()
  let e2 = one_col("t1", "a", "BIGINT")
  after2.add_entity(e2)
  let r = try {
    let _ = compare(before, after2)
    false
  } catch {
    @mdl.OrmModelError::EUnsupportedOp(_) => true
    _ => abort("unexpected error kind")
  }
  chk(r)
}

///|
test "sync ordering: add-table -> update interior -> remove-table (INV-SY2)" {
  // before: t1(id, name; uk uq1(name); idx ix1(name)) + t3(x)
  let before = @mdl.OrmModel::new()
  let t1 = pk_col("t1", "INTEGER")
  t1.add_column(col("name", "VARCHAR"))
  let uk1 : @mdl.OrmUniqueKeyModel = {
    name: "uq1",
    columns: ["name"],
    constraint: "uq1",
    comment: "",
    display_name: "",
    tag_set: [],
  }
  t1.add_unique_key(uk1)
  let ix1 : @mdl.OrmIndexModel = {
    name: "ix1",
    columns: [{ name: "name", desc: false, }],
    unique: false,
    index_type: "",
    comment: "",
    display_name: "",
  }
  t1.add_index(ix1)
  before.add_entity(t1)
  before.add_entity(one_col("t3", "x", "INTEGER"))
  // after: t1 加列 addr + 新 uk uq2(addr)；t2 新表；t3 移除
  let after = @mdl.OrmModel::new()
  let t1b = pk_col("t1", "INTEGER")
  t1b.add_column(col("name", "VARCHAR"))
  t1b.add_column(col("addr", "VARCHAR"))
  let uk2 : @mdl.OrmUniqueKeyModel = {
    name: "uq2",
    columns: ["addr"],
    constraint: "uq2",
    comment: "",
    display_name: "",
    tag_set: [],
  }
  t1b.add_unique_key(uk2)
  let ix1b : @mdl.OrmIndexModel = {
    name: "ix1",
    columns: [{ name: "name", desc: false, }],
    unique: false,
    index_type: "",
    comment: "",
    display_name: "",
  }
  t1b.add_index(ix1b)
  after.add_entity(t1b)
  let t2 = pk_col("t2", "BIGINT")
  after.add_entity(t2)
  let stmts = sync_ddl(before, after, @eql.MySql) catch {
    _ => abort("sync failed")
  }
  // 精确序列：t2 建表（add 桶）→ t1 addCol → t1 dropUK(uq1) → t1 addUK(uq2)
  //（update 桶，INV-SY2 表内档序）→ t3 删表
  let want : Array[String] = [
    "CREATE TABLE `t2` (\n  `id` BIGINT NOT NULL,\n  PRIMARY KEY (`id`)\n)", "ALTER TABLE `t1` ADD COLUMN `addr` VARCHAR",
    "ALTER TABLE `t1` DROP CONSTRAINT `uq1`", "ALTER TABLE `t1` ADD CONSTRAINT `uq2` UNIQUE (`addr`)",
    "DROP TABLE `t3`",
  ]
  chk(stmts.length() == want.length())
  for i, s in want {
    chk(stmts[i] == s)
  }
}

///|
test "useless-diff filter matrix: no DDL for filtered-only changes (INV-SY5)" {
  fn sync_single(
    old_col : @mdl.OrmColumnModel,
    new_col : @mdl.OrmColumnModel,
  ) -> Bool raise {
    let before = @mdl.OrmModel::new()
    let e1 = pk_col("t1", "INTEGER")
    e1.add_column(old_col)
    before.add_entity(e1)
    let after = @mdl.OrmModel::new()
    let e2 = pk_col("t1", "INTEGER")
    e2.add_column(new_col)
    after.add_entity(e2)
    let stmts = sync_ddl(before, after, @eql.MySql) catch {
      _ => abort("sync failed")
    }
    stmts.length() == 0
  }
  // 未选属性变更（tag_set 非选择面）→ 无 DDL；列键 name 变更在键位投影下
  // = 加/删列（上游 code 键同形：改名 → remove+add DDL，见 module README 登记）
  chk(
    sync_single(col("a", "INTEGER"), { ..col("a", "INTEGER"), tag_set: ["x"], }),
  )
  // 备注/modify 有用差 → 上游 modifyColumn 会发 DDL；本投影降级为响亮
  // EUnsupportedOp（INV-SY5/INV-SY2，module README 登记行）
  fn expect_loud(
    old_col : @mdl.OrmColumnModel,
    new_col : @mdl.OrmColumnModel,
  ) -> Unit raise {
    let before = @mdl.OrmModel::new()
    let e1 = pk_col("t1", "INTEGER")
    e1.add_column(old_col)
    before.add_entity(e1)
    let after = @mdl.OrmModel::new()
    let e2 = pk_col("t1", "INTEGER")
    e2.add_column(new_col)
    after.add_entity(e2)
    let r = try {
      let _ = sync_ddl(before, after, @eql.MySql)
      false
    } catch {
      @meta.DbToolError::EUnsupportedOp(_) => true
      _ => abort("unexpected error kind")
    }
    chk(r)
  }
  // comment-only 变更 = 有用差（displayName 空 → 消解不命中）→ 响亮
  expect_loud({ ..col("a", "INTEGER"), comment: "old", }, {
    ..col("a", "INTEGER"),
    comment: "new",
  })
  // 新 displayName 非空 → comment 变更消解，displayName 变更有效 → 响亮
  expect_loud({ ..col("a", "INTEGER"), comment: "old", }, {
    ..col("a", "INTEGER"),
    display_name: "shown",
    comment: "new",
  })
  // 新 comment 非空且 == old.displayName → comment 变更消解
  let c5 = { ..col("a", "INTEGER"), display_name: "shown", }
  let c6 = { ..col("a", "INTEGER"), comment: "shown", }
  chk(sync_single(c5, c6))
  // UK name/comment-only 变更：无 DDL
  let before = @mdl.OrmModel::new()
  let e1 = pk_col("t1", "INTEGER")
  let uk1 : @mdl.OrmUniqueKeyModel = {
    name: "uq_old",
    columns: ["id"],
    constraint: "uq1",
    comment: "",
    display_name: "",
    tag_set: [],
  }
  e1.add_unique_key(uk1)
  before.add_entity(e1)
  let after = @mdl.OrmModel::new()
  let e2 = pk_col("t1", "INTEGER")
  let uk2 : @mdl.OrmUniqueKeyModel = {
    name: "uq_new",
    columns: ["id"],
    constraint: "uq1",
    comment: "renamed",
    display_name: "",
    tag_set: [],
  }
  e2.add_unique_key(uk2)
  after.add_entity(e2)
  let stmts = sync_ddl(before, after, @eql.MySql) catch {
    _ => abort("sync failed")
  }
  chk(stmts.length() == 0)
  // Index unique-only 变更：无 DDL（无用差）
  let before2 = @mdl.OrmModel::new()
  let e3 = one_col("t1", "a", "INTEGER")
  let ix1 : @mdl.OrmIndexModel = {
    name: "ix1",
    columns: [{ name: "a", desc: false, }],
    unique: false,
    index_type: "",
    comment: "",
    display_name: "",
  }
  e3.add_index(ix1)
  before2.add_entity(e3)
  let after2 = @mdl.OrmModel::new()
  let e4 = one_col("t1", "a", "INTEGER")
  let ix2 : @mdl.OrmIndexModel = {
    name: "ix1",
    columns: [{ name: "a", desc: false, }],
    unique: true,
    index_type: "",
    comment: "note",
    display_name: "",
  }
  e4.add_index(ix2)
  after2.add_entity(e4)
  let stmts2 = sync_ddl(before2, after2, @eql.MySql) catch {
    _ => abort("sync failed")
  }
  chk(stmts2.length() == 0)
}

///|
test "column type change and modify are loud EUnsupportedOp (INV-SY2)" {
  fn expect_loud(before : @mdl.OrmModel, after : @mdl.OrmModel) -> Unit {
    let r = try {
      let _ = sync_ddl(before, after, @eql.MySql)
      false
    } catch {
      @meta.DbToolError::EUnsupportedOp(msg) => {
        chk(msg.contains("t1"))
        true
      }
      _ => abort("unexpected error kind")
    }
    chk(r)
  }
  // 类型变更响亮
  let before = @mdl.OrmModel::new()
  before.add_entity(one_col("t1", "a", "INTEGER"))
  let after = @mdl.OrmModel::new()
  after.add_entity(one_col("t1", "a", "BIGINT"))
  expect_loud(before, after)
  // 有用差 modify（mandatory 翻转）响亮——modifyColumn 超封闭集（README 登记行）
  let before2 = @mdl.OrmModel::new()
  let e1 = one_col("t1", "a", "INTEGER")
  before2.add_entity(e1)
  let after2 = @mdl.OrmModel::new()
  let c = col("a", "INTEGER")
  c.mandatory = true
  let e2 = one_col("t1", "a", "INTEGER")
  e2.columns[0] = c
  after2.add_entity(e2)
  expect_loud(before2, after2)
}

///|
test "UK update drop+add; UK removal emits DROP CONSTRAINT (INV-SY4)" {
  let before = @mdl.OrmModel::new()
  let e1 = one_col("t1", "a", "INTEGER")
  e1.add_column(col("b", "VARCHAR"))
  let uk1 : @mdl.OrmUniqueKeyModel = {
    name: "uq1",
    columns: ["a"],
    constraint: "uq1",
    comment: "",
    display_name: "",
    tag_set: [],
  }
  e1.add_unique_key(uk1)
  before.add_entity(e1)
  let after = @mdl.OrmModel::new()
  let e2 = one_col("t1", "a", "INTEGER")
  e2.add_column(col("b", "VARCHAR"))
  let uk2 : @mdl.OrmUniqueKeyModel = {
    name: "uq1",
    columns: ["a", "b"],
    constraint: "uq1",
    comment: "",
    display_name: "",
    tag_set: [],
  }
  e2.add_unique_key(uk2)
  after.add_entity(e2)
  let stmts = sync_ddl(before, after, @eql.Postgres) catch {
    _ => abort("sync failed")
  }
  let want : Array[String] = [
    "ALTER TABLE \"t1\" DROP CONSTRAINT \"uq1\"", "ALTER TABLE \"t1\" ADD CONSTRAINT \"uq1\" UNIQUE (\"a\", \"b\")",
  ]
  chk(stmts.length() == want.length())
  for i, s in want {
    chk(stmts[i] == s)
  }
  // UK 删除 → DROP CONSTRAINT；空 constraint 跳过
  let after3 = @mdl.OrmModel::new()
  let e3 = one_col("t1", "a", "INTEGER")
  e3.add_column(col("b", "VARCHAR"))
  let uk_empty : @mdl.OrmUniqueKeyModel = {
    name: "uq0",
    columns: ["a"],
    constraint: "",
    comment: "",
    display_name: "",
    tag_set: [],
  }
  e3.add_unique_key(uk_empty)
  after3.add_entity(e3)
  let stmts3 = sync_ddl(before, after3, @eql.MySql) catch {
    _ => abort("sync failed")
  }
  chk(
    stmts3.length() == 1 &&
    stmts3[0] == "ALTER TABLE `t1` DROP CONSTRAINT `uq1`",
  )
}

///|
test "index removal ignored; index update = drop+add (INV-SY3)" {
  let before = @mdl.OrmModel::new()
  let e1 = one_col("t1", "a", "INTEGER")
  let ix1 : @mdl.OrmIndexModel = {
    name: "ix1",
    columns: [{ name: "a", desc: false, }],
    unique: false,
    index_type: "",
    comment: "",
    display_name: "",
  }
  e1.add_index(ix1)
  before.add_entity(e1)
  // after 无索引：删除忽略 → 零语句
  let after = @mdl.OrmModel::new()
  after.add_entity(one_col("t1", "a", "INTEGER"))
  let stmts = sync_ddl(before, after, @eql.MySql) catch {
    _ => abort("sync failed")
  }
  chk(stmts.length() == 0)
  // 列集变更 → drop+add（update 档位：dropIdx 在 addCol 之后、addIdx 在末档）
  let after2 = @mdl.OrmModel::new()
  let e2 = one_col("t1", "a", "INTEGER")
  let ix2 : @mdl.OrmIndexModel = {
    name: "ix1",
    columns: [{ name: "a", desc: true, }],
    unique: false,
    index_type: "",
    comment: "",
    display_name: "",
  }
  e2.add_index(ix2)
  after2.add_entity(e2)
  let stmts2 = sync_ddl(before, after2, @eql.MySql) catch {
    _ => abort("sync failed")
  }
  let want : Array[String] = [
    "DROP INDEX `ix1`", "CREATE INDEX `ix1` ON `t1` (`a` DESC)",
  ]
  chk(stmts2.length() == want.length())
  for i, s in want {
    chk(stmts2[i] == s)
  }
}

///|
test "defaultValue function-name normalization (INV-SY6)" {
  // 函数名大小写差异 = 无用差（按名归一）
  let before = @mdl.OrmModel::new()
  let e1 = one_col("t1", "a", "DATETIME")
  e1.columns[0] = {
    ..e1.columns[0],
    default_value: Some(@vae.VStr("CURRENT_TIMESTAMP")),
  }
  before.add_entity(e1)
  let after = @mdl.OrmModel::new()
  let e2 = one_col("t1", "a", "DATETIME")
  e2.columns[0] = {
    ..e2.columns[0],
    default_value: Some(@vae.VStr("current_timestamp")),
  }
  after.add_entity(e2)
  let stmts = sync_ddl(before, after, @eql.MySql) catch {
    _ => abort("sync failed")
  }
  chk(stmts.length() == 0)
  // 值真变更 = 有用差 → modify 响亮
  let after2 = @mdl.OrmModel::new()
  let e3 = one_col("t1", "a", "DATETIME")
  e3.columns[0] = { ..e3.columns[0], default_value: Some(@vae.VStr("now()")), }
  after2.add_entity(e3)
  let r = try {
    let _ = sync_ddl(before, after2, @eql.MySql)
    false
  } catch {
    @meta.DbToolError::EUnsupportedOp(_) => true
    _ => abort("unexpected error kind")
  }
  chk(r)
}

///|
test "table-name normalization: case-insensitive entity match (INV-B3 投影)" {
  let before = @mdl.OrmModel::new()
  before.add_entity(one_col("T1", "a", "INTEGER"))
  // after 同表小写 → 归一后匹配 = update 桶（无 DDL）
  let after = @mdl.OrmModel::new()
  after.add_entity(one_col("t1", "a", "INTEGER"))
  let stmts = sync_ddl(before, after, @eql.MySql) catch {
    _ => abort("sync failed")
  }
  chk(stmts.length() == 0)
}
