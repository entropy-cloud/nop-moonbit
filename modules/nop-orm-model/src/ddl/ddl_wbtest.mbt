/// ddl 包测试矩阵：DDL 形状断言（MySql/Postgres 双方言：列定义/类型/PK/唯一/
/// 索引/FK/引用）+ diff 封闭八操作矩阵 + 各响亮不支持路径 + apply 档序 +
/// INV-D2 无猜测发射错误路径。黑盒测试落 wbtest（WI24 先例族）。

///|
/// 测试断言辅助：表达式形态（match 分支 action 位可用；guard 语句不可直落）
fn chk(cond : Bool) -> Unit {
  if !cond {
    abort("guard failed")
  }
}

///|
/// 测试夹具：单表主键 + 唯一键 + 索引 + ToOne 外键的两实体容器
fn fixture_model() -> @mdl.OrmModel raise @mdl.OrmModelError {
  let model = @mdl.OrmModel::new()
  let user = @mdl.OrmEntityModel::new("User", "sys_user")
  let id = @mdl.OrmColumnModel::new("id", "BIGINT")
  id.primary = true
  id.mandatory = true
  user.add_column(id)
  let name_col = @mdl.OrmColumnModel::new("name", "VARCHAR")
  name_col.precision = Some(50)
  user.add_column(name_col)
  let amount = @mdl.OrmColumnModel::new("amount", "DECIMAL")
  amount.precision = Some(12)
  amount.scale = Some(2)
  user.add_column(amount)
  user.add_unique_key({
    name: "uk_user_id",
    columns: ["id"],
    constraint: "uk_user_id",
    comment: "",
    display_name: "",
    tag_set: [],
  })
  user.add_index({
    name: "idx_user_name",
    columns: [{ name: "name", desc: true, }],
    unique: false,
    index_type: "",
    comment: "",
    display_name: "",
  })
  user.add_relation(
    ToOne({
      name: "dept",
      ref_entity_name: "Dept",
      ref_prop_name: "dept_id",
      join: Some({
        left_prop: "dept_id",
        left_value: "",
        right_prop: "id",
        right_value: "",
      }),
      embedded: false,
      cascade_delete: false,
      auto_cascade_delete: false,
      queryable: true,
      max_batch_load_size: None,
      comment: "",
      display_name: "",
      tag_set: [],
      not_gen_code: false,
      one_to_one: false,
      constraint: "fk_user_dept",
    }),
  )
  model.add_entity(user)
  let dept = @mdl.OrmEntityModel::new("Dept", "sys_dept")
  let dept_id = @mdl.OrmColumnModel::new("id", "BIGINT")
  dept_id.primary = true
  dept_id.mandatory = true
  dept.add_column(dept_id)
  model.add_entity(dept)
  model
}

///|
/// CREATE TABLE 形状（MySql）：列类型映射 + PK/UNIQUE/FK 表级约束 + 引用
test "ddl: create table mysql shape" {
  let model = fixture_model()
  let user = model.find_entity("User").unwrap()
  let stmts = create_table(model, user, @eql.Dialect::MySql)
  chk(stmts.length() == 2)
  let create = stmts[0]
  chk(create.contains("CREATE TABLE `sys_user` ("))
  chk(create.contains("`id` BIGINT NOT NULL"))
  chk(create.contains("`name` VARCHAR(50)"))
  chk(create.contains("`amount` DECIMAL(12,2)"))
  chk(create.contains("PRIMARY KEY (`id`)"))
  chk(create.contains("UNIQUE (`id`)"))
  chk(create.contains("FOREIGN KEY (`dept_id`) REFERENCES `sys_dept` (`id`)"))
  chk(stmts[1] == "CREATE INDEX `idx_user_name` ON `sys_user` (`name` DESC)")
}

///|
/// CREATE TABLE 形状（Postgres）：类型方言差异 + 双引号引用
test "ddl: create table postgres shape" {
  let model = fixture_model()
  let user = model.find_entity("User").unwrap()
  let stmts = create_table(model, user, Postgres)
  let create = stmts[0]
  chk(create.contains("CREATE TABLE \"sys_user\" ("))
  chk(create.contains("\"id\" BIGINT NOT NULL"))
  chk(create.contains("\"name\" VARCHAR(50)"))
  chk(create.contains("\"amount\" NUMERIC(12,2)"))
  chk(create.contains("PRIMARY KEY (\"id\")"))
  chk(create.contains("UNIQUE (\"id\")"))
  chk(
    create.contains(
      "FOREIGN KEY (\"dept_id\") REFERENCES \"sys_dept\" (\"id\")",
    ),
  )
}

///|
/// 方言类型点位差异钉定：TINYINT/UUID/CLOB/DOUBLE/DATETIME/BLOB（INV-D1）
test "ddl: dialect type matrix" {
  let names = [
    "BOOLEAN", "TINYINT", "SMALLINT", "INTEGER", "BIGINT", "DOUBLE", "DATE", "TIME",
    "DATETIME", "TIMESTAMP", "CHAR", "VARCHAR", "CLOB", "BLOB", "JSON", "GEOMETRY",
    "UUID", "REAL", "NUMERIC",
  ]
  for name in names {
    let col = @mdl.OrmColumnModel::new("c", name)
    let mysql = emit_type_for_test(col, MySql)
    let pg = emit_type_for_test(col, Postgres)
    chk(mysql != "" && pg != "")
  }
  let uuid = @mdl.OrmColumnModel::new("c", "UUID")
  chk(emit_type_for_test(uuid, MySql) == "CHAR(36)")
  chk(emit_type_for_test(uuid, Postgres) == "UUID")
  let dbl = @mdl.OrmColumnModel::new("c", "DOUBLE")
  chk(emit_type_for_test(dbl, Postgres) == "DOUBLE PRECISION")
  chk(emit_type_for_test(dbl, MySql) == "DOUBLE")
  let dt = @mdl.OrmColumnModel::new("c", "DATETIME")
  chk(emit_type_for_test(dt, MySql) == "DATETIME")
  chk(emit_type_for_test(dt, Postgres) == "TIMESTAMP")
  let blob = @mdl.OrmColumnModel::new("c", "BLOB")
  chk(emit_type_for_test(blob, MySql) == "BLOB")
  chk(emit_type_for_test(blob, Postgres) == "BYTEA")
}

///|
/// INV-D2 无猜测发射：两 LOCAL_TIME_ZONE 成员 + ARRAY/OTHER/ANY 响亮
/// EUnsupportedOp，两方言均不产出文本
test "ddl: unsupported types raise loudly" {
  for
    name in [
      "TIME_WITH_LOCAL_TIME_ZONE", "TIMESTAMP_WITH_LOCAL_TIME_ZONE", "ARRAY", "OTHER",
      "ANY",
    ] {
    let col = @mdl.OrmColumnModel::new("c", name)
    for dialect in [@eql.MySql, @eql.Postgres] {
      let caught = try {
        emit_type_for_test(col, dialect) |> ignore
        false
      } catch {
        e =>
          match e {
            @mdl.OrmModelError::EUnsupportedOp(_) => true
            _ => fail("wrong error for \{name}")
          }
      } noraise {
        _ => false
      }
      chk(caught)
    }
  }
}

///|
/// diff 封闭操作矩阵：加表/删表/加列/加索引/加唯一键/加外键六操作（加/删表
/// 经 Fresh/Newborn-Doomed 对；新表 AddTable 载荷自含全量结构，不再重复派生
/// 列/键/索引操作——INV-D3 单点面）
test "diff: closed op matrix" {
  let before = @mdl.OrmModel::new()
  let after = @mdl.OrmModel::new()
  let kept = @mdl.OrmEntityModel::new("Kept", "t_kept")
  let k_id = @mdl.OrmColumnModel::new("id", "BIGINT")
  k_id.primary = true
  kept.add_column(k_id)
  before.add_entity(kept)
  after.add_entity(kept)
  let doomed = @mdl.OrmEntityModel::new("Doomed", "t_doomed")
  let d_id = @mdl.OrmColumnModel::new("id", "BIGINT")
  d_id.primary = true
  doomed.add_column(d_id)
  before.add_entity(doomed)
  let newborn = @mdl.OrmEntityModel::new("Newborn", "t_newborn")
  let n_id = @mdl.OrmColumnModel::new("id", "BIGINT")
  n_id.primary = true
  newborn.add_column(n_id)
  after.add_entity(newborn)
  let fresh_before = @mdl.OrmEntityModel::new("Fresh", "t_fresh")
  let f_id = @mdl.OrmColumnModel::new("id", "BIGINT")
  f_id.primary = true
  fresh_before.add_column(f_id)
  before.add_entity(fresh_before)
  let fresh = @mdl.OrmEntityModel::new("Fresh", "t_fresh")
  fresh.add_column(f_id)
  let f_name = @mdl.OrmColumnModel::new("name", "VARCHAR")
  fresh.add_column(f_name)
  fresh.add_index({
    name: "idx_fresh_name",
    columns: [{ name: "name", desc: false, }],
    unique: false,
    index_type: "",
    comment: "",
    display_name: "",
  })
  fresh.add_unique_key({
    name: "uk_fresh",
    columns: ["name"],
    constraint: "uk_fresh",
    comment: "",
    display_name: "",
    tag_set: [],
  })
  fresh.add_relation(
    ToOne({
      name: "kept",
      ref_entity_name: "Kept",
      ref_prop_name: "kept_id",
      join: Some({
        left_prop: "kept_id",
        left_value: "",
        right_prop: "id",
        right_value: "",
      }),
      embedded: false,
      cascade_delete: false,
      auto_cascade_delete: false,
      queryable: true,
      max_batch_load_size: None,
      comment: "",
      display_name: "",
      tag_set: [],
      not_gen_code: false,
      one_to_one: false,
      constraint: "fk_fresh_kept",
    }),
  )
  after.add_entity(fresh)
  let ops = diff_models(before, after)
  chk(ops.length() == 6)
  match ops[0] {
    AddTable(entity) => chk(entity.name == "Newborn")
    _ => fail("expected AddTable")
  }
  match ops[1] {
    DropTable(table) => chk(table == "t_doomed")
    _ => fail("expected DropTable")
  }
  match ops[2] {
    AddColumn(table, col) => chk(table == "t_fresh" && col.name == "name")
    _ => fail("expected AddColumn name")
  }
  match ops[3] {
    AddUniqueKey(table, uk) => chk(table == "t_fresh" && uk.name == "uk_fresh")
    _ => fail("expected AddUniqueKey")
  }
  match ops[4] {
    AddIndex(table, idx) =>
      chk(table == "t_fresh" && idx.name == "idx_fresh_name")
    _ => fail("expected AddIndex")
  }
  match ops[5] {
    AddForeignKey(table, fk) => chk(table == "t_fresh" && fk.name == "kept")
    _ => fail("expected AddForeignKey")
  }
}

///|
/// diff：索引删除 = DropIndex（新增侧反向）
test "diff: drop index op" {
  let before = @mdl.OrmModel::new()
  let after = @mdl.OrmModel::new()
  let old_e = @mdl.OrmEntityModel::new("E", "t_e")
  let id = @mdl.OrmColumnModel::new("id", "BIGINT")
  id.primary = true
  old_e.add_column(id)
  old_e.add_index({
    name: "idx_old",
    columns: [{ name: "id", desc: false, }],
    unique: false,
    index_type: "",
    comment: "",
    display_name: "",
  })
  before.add_entity(old_e)
  let new_e = @mdl.OrmEntityModel::new("E", "t_e")
  let id2 = @mdl.OrmColumnModel::new("id", "BIGINT")
  id2.primary = true
  new_e.add_column(id2)
  after.add_entity(new_e)
  let ops = diff_models(before, after)
  chk(ops.length() == 1)
  match ops[0] {
    DropIndex(table, name) => chk(table == "t_e" && name == "idx_old")
    _ => fail("expected DropIndex")
  }
}

///|
/// INV-D3 响亮位：表 rename / 列类型变更 / PK 变更 / 删唯一键 / 删外键
test "diff: unsupported ops raise loudly" {
  // 表 rename（同实体名换表名）
  let b1 = @mdl.OrmModel::new()
  let a1 = @mdl.OrmModel::new()
  let e1 = @mdl.OrmEntityModel::new("E", "t_old")
  let e1b = @mdl.OrmEntityModel::new("E", "t_new")
  b1.add_entity(e1)
  a1.add_entity(e1b)
  let caught = try {
    diff_models(b1, a1) |> ignore
    false
  } catch {
    e =>
      match e {
        @mdl.OrmModelError::EUnsupportedOp(msg) => {
          chk(msg.contains("table rename"))
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
  // 表 rename（换实体名占同表）
  let b2 = @mdl.OrmModel::new()
  let a2 = @mdl.OrmModel::new()
  b2.add_entity(@mdl.OrmEntityModel::new("Old", "t_x"))
  a2.add_entity(@mdl.OrmEntityModel::new("New", "t_x"))
  let caught = try {
    diff_models(b2, a2) |> ignore
    false
  } catch {
    e =>
      match e {
        @mdl.OrmModelError::EUnsupportedOp(msg) => {
          chk(msg.contains("table rename"))
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
  // 列类型变更
  let b3 = @mdl.OrmModel::new()
  let a3 = @mdl.OrmModel::new()
  let e3 = @mdl.OrmEntityModel::new("E", "t_e")
  let c3 = @mdl.OrmColumnModel::new("c", "INT")
  e3.add_column(c3)
  b3.add_entity(e3)
  let e3b = @mdl.OrmEntityModel::new("E", "t_e")
  let c3b = @mdl.OrmColumnModel::new("c", "BIGINT")
  e3b.add_column(c3b)
  a3.add_entity(e3b)
  let caught = try {
    diff_models(b3, a3) |> ignore
    false
  } catch {
    e =>
      match e {
        @mdl.OrmModelError::EUnsupportedOp(msg) => {
          chk(msg.contains("column type change"))
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
  // PK 变更
  let b4 = @mdl.OrmModel::new()
  let a4 = @mdl.OrmModel::new()
  let e4 = @mdl.OrmEntityModel::new("E", "t_e")
  let c4 = @mdl.OrmColumnModel::new("id", "BIGINT")
  c4.primary = true
  e4.add_column(c4)
  b4.add_entity(e4)
  let e4b = @mdl.OrmEntityModel::new("E", "t_e")
  let c4b = @mdl.OrmColumnModel::new("id", "BIGINT")
  e4b.add_column(c4b)
  a4.add_entity(e4b)
  let caught = try {
    diff_models(b4, a4) |> ignore
    false
  } catch {
    e =>
      match e {
        @mdl.OrmModelError::EUnsupportedOp(msg) => {
          chk(msg.contains("primary key change"))
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
  // 删唯一键
  let b5 = @mdl.OrmModel::new()
  let a5 = @mdl.OrmModel::new()
  let e5 = @mdl.OrmEntityModel::new("E", "t_e")
  let c5 = @mdl.OrmColumnModel::new("id", "BIGINT")
  c5.primary = true
  e5.add_column(c5)
  e5.add_unique_key({
    name: "uk_x",
    columns: ["id"],
    constraint: "",
    comment: "",
    display_name: "",
    tag_set: [],
  })
  b5.add_entity(e5)
  let e5b = @mdl.OrmEntityModel::new("E", "t_e")
  let c5b = @mdl.OrmColumnModel::new("id", "BIGINT")
  c5b.primary = true
  e5b.add_column(c5b)
  a5.add_entity(e5b)
  let caught = try {
    diff_models(b5, a5) |> ignore
    false
  } catch {
    e =>
      match e {
        @mdl.OrmModelError::EUnsupportedOp(msg) => {
          chk(msg.contains("drop unique key"))
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
  // 删外键
  let b6 = @mdl.OrmModel::new()
  let a6 = @mdl.OrmModel::new()
  let e6 = @mdl.OrmEntityModel::new("E", "t_e")
  let c6 = @mdl.OrmColumnModel::new("id", "BIGINT")
  c6.primary = true
  e6.add_column(c6)
  e6.add_relation(
    ToOne({
      name: "r",
      ref_entity_name: "R",
      ref_prop_name: "",
      join: None,
      embedded: false,
      cascade_delete: false,
      auto_cascade_delete: false,
      queryable: true,
      max_batch_load_size: None,
      comment: "",
      display_name: "",
      tag_set: [],
      not_gen_code: false,
      one_to_one: false,
      constraint: "fk_r",
    }),
  )
  b6.add_entity(e6)
  let e6b = @mdl.OrmEntityModel::new("E", "t_e")
  let c6b = @mdl.OrmColumnModel::new("id", "BIGINT")
  c6b.primary = true
  e6b.add_column(c6b)
  a6.add_entity(e6b)
  let caught = try {
    diff_models(b6, a6) |> ignore
    false
  } catch {
    e =>
      match e {
        @mdl.OrmModelError::EUnsupportedOp(msg) => {
          chk(msg.contains("drop foreign key"))
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
}

///|
/// INV-D4 apply 档序：drop table < create table < 列 < 约束 < 索引（drop→add）
test "apply: stable rank ordering" {
  let fresh = @mdl.OrmEntityModel::new("Fresh", "t_fresh")
  let f_id = @mdl.OrmColumnModel::new("id", "BIGINT")
  f_id.primary = true
  fresh.add_column(f_id)
  let f_name = @mdl.OrmColumnModel::new("name", "VARCHAR")
  fresh.add_column(f_name)
  let ops : Array[DiffOp] = [
    // 故意乱序输入：索引加、删列、加列、删表、加表、加唯一键、加外键、删索引
    AddIndex("t_fresh", {
      name: "idx_a",
      columns: [{ name: "name", desc: false, }],
      unique: false,
      index_type: "",
      comment: "",
      display_name: "",
    }),
    DropColumn("t_fresh", "old_col"),
    AddColumn("t_fresh", f_name),
    DropTable("t_old"),
    AddTable(fresh),
    AddUniqueKey("t_fresh", {
      name: "uk_a",
      columns: ["name"],
      constraint: "",
      comment: "",
      display_name: "",
      tag_set: [],
    }),
    AddForeignKey("t_fresh", {
      name: "r",
      ref_entity_name: "R",
      ref_prop_name: "",
      join: Some({
        left_prop: "r_id",
        left_value: "",
        right_prop: "id",
        right_value: "",
      }),
      embedded: false,
      cascade_delete: false,
      auto_cascade_delete: false,
      queryable: true,
      max_batch_load_size: None,
      comment: "",
      display_name: "",
      tag_set: [],
      not_gen_code: false,
      one_to_one: false,
      constraint: "fk_a",
    }),
    DropIndex("t_fresh", "idx_drop"),
  ]
  let stmts = apply_diff(ops, MySql)
  chk(stmts.length() == 8)
  chk(stmts[0] == "DROP TABLE `t_old`")
  chk(stmts[1].has_prefix("CREATE TABLE `t_fresh` ("))
  chk(stmts[2] == "ALTER TABLE `t_fresh` DROP COLUMN `old_col`")
  chk(stmts[3] == "ALTER TABLE `t_fresh` ADD COLUMN `name` VARCHAR")
  chk(stmts[4] == "ALTER TABLE `t_fresh` ADD CONSTRAINT `uk_a` UNIQUE (`name`)")
  chk(
    stmts[5] ==
    "ALTER TABLE `t_fresh` ADD CONSTRAINT `fk_a` FOREIGN KEY (`r_id`) REFERENCES `R` (`id`)",
  )
  chk(stmts[6] == "DROP INDEX `idx_drop`")
  chk(stmts[7] == "CREATE INDEX `idx_a` ON `t_fresh` (`name`)")
}

///|
/// apply 加表载荷：PK + UNIQUE 进表语句；索引语句由 AddIndex 档承载（单点面）
test "apply: add table payload carries pk and unique" {
  let entity = @mdl.OrmEntityModel::new("P", "t_p")
  let id = @mdl.OrmColumnModel::new("id", "BIGINT")
  id.primary = true
  id.mandatory = true
  entity.add_column(id)
  entity.add_unique_key({
    name: "uk_p",
    columns: ["id"],
    constraint: "uk_p",
    comment: "",
    display_name: "",
    tag_set: [],
  })
  let stmts = apply_diff([AddTable(entity)], Postgres)
  chk(stmts.length() == 1)
  chk(stmts[0].contains("PRIMARY KEY (\"id\")"))
  chk(stmts[0].contains("UNIQUE (\"id\")"))
}

///|
/// EUnknownEntity 响亮路径（INV-D2 家族）：外键引用未知实体
test "ddl: fk to unknown entity raises" {
  let model = @mdl.OrmModel::new()
  let user = @mdl.OrmEntityModel::new("User", "sys_user")
  let id = @mdl.OrmColumnModel::new("id", "BIGINT")
  id.primary = true
  user.add_column(id)
  user.add_relation(
    ToOne({
      name: "ghost",
      ref_entity_name: "Ghost",
      ref_prop_name: "ghost_id",
      join: Some({
        left_prop: "ghost_id",
        left_value: "",
        right_prop: "id",
        right_value: "",
      }),
      embedded: false,
      cascade_delete: false,
      auto_cascade_delete: false,
      queryable: true,
      max_batch_load_size: None,
      comment: "",
      display_name: "",
      tag_set: [],
      not_gen_code: false,
      one_to_one: false,
      constraint: "fk_ghost",
    }),
  )
  model.add_entity(user)
  let caught = try {
    create_table(model, user, @eql.Dialect::MySql) |> ignore
    false
  } catch {
    e =>
      match e {
        @mdl.OrmModelError::EUnknownEntity(name) => {
          chk(name == "Ghost")
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
}

///|
/// wbtest 辅助：emit_type 黑盒包装（同包私有面在 wbtest 可直呼，包装只为测试名稳定）
fn emit_type_for_test(
  col : @mdl.OrmColumnModel,
  dialect : @eql.Dialect,
) -> String raise @mdl.OrmModelError {
  emit_type(col, dialect)
}
