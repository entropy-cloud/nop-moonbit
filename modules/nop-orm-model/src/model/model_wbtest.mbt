///|
/// 测试断言辅助：表达式形态（match 分支 action 位可用；guard 语句不可直落）
fn chk(cond : Bool) -> Unit {
  if !cond {
    abort("guard failed")
  }
}
/// model 包测试矩阵：28 对双向映射 + WI9a 别名折叠 + 未知类型响亮路径（INV-M1~M5）
/// + struct 封闭清单构造面（INV-M6/M8）+ 重复检测响亮面（INV-M7）。黑盒测试落
/// wbtest（WI24 先例族）。

///|
/// 28 对 verbatim 正向矩阵（源 StdSqlType.java 构造参数序；INV-M1）
test "sqltype: forward 28 pairs" {
  let pairs : Array[(String, String)] = [
    ("BOOLEAN", "BOOLEAN"),
    ("TINYINT", "BYTE"),
    ("SMALLINT", "SHORT"),
    ("INTEGER", "INT"),
    ("BIGINT", "LONG"),
    ("DECIMAL", "DECIMAL"),
    ("FLOAT", "DOUBLE"),
    ("REAL", "FLOAT"),
    ("DOUBLE", "DOUBLE"),
    ("NUMERIC", "DECIMAL"),
    ("DATE", "DATE"),
    ("TIME", "TIME"),
    ("DATETIME", "DATETIME"),
    ("TIME_WITH_LOCAL_TIME_ZONE", "TIME"),
    ("TIMESTAMP", "TIMESTAMP"),
    ("TIMESTAMP_WITH_LOCAL_TIME_ZONE", "TIMESTAMP"),
    ("CHAR", "STRING"),
    ("VARCHAR", "STRING"),
    ("BINARY", "BYTES"),
    ("VARBINARY", "BYTES"),
    ("ARRAY", "LIST"),
    ("OTHER", "ANY"),
    ("JSON", "STRING"),
    ("CLOB", "STRING"),
    ("BLOB", "BYTES"),
    ("ANY", "ANY"),
    ("GEOMETRY", "GEOMETRY"),
    ("UUID", "STRING"),
  ]
  chk(pairs.length() == 28)
  for pair in pairs {
    chk(default_data_type_name(pair.0) == pair.1)
  }
}

///|
/// 反向矩阵 = 回退首对（INV-M2；FLOAT/REAL 非对称位钉定）
test "sqltype: reverse first-pair matrix" {
  let pairs : Array[(String, String)] = [
    ("BOOLEAN", "BOOLEAN"),
    ("BYTE", "TINYINT"),
    ("SHORT", "SMALLINT"),
    ("INT", "INTEGER"),
    ("LONG", "BIGINT"),
    ("DECIMAL", "DECIMAL"),
    ("DOUBLE", "FLOAT"),
    ("FLOAT", "REAL"),
    ("DATE", "DATE"),
    ("TIME", "TIME"),
    ("DATETIME", "DATETIME"),
    ("TIMESTAMP", "TIMESTAMP"),
    ("STRING", "CHAR"),
    ("BYTES", "BINARY"),
    ("LIST", "ARRAY"),
    ("ANY", "ANY"),
    ("GEOMETRY", "GEOMETRY"),
  ]
  for pair in pairs {
    chk(default_sql_type_name(pair.0) == pair.1)
  }
  // 两方向复合往返：data→sql→data 稳定（首对回退的钉定性质）
  for pair in pairs {
    chk(default_data_type_name(default_sql_type_name(pair.0)) == pair.0)
  }
}

///|
/// WI9a 别名折叠（INV-M3）：INT→INTEGER、TEXT→CLOB、BOOL→BOOLEAN、
/// NUMBER→DECIMAL——别名不改映射条目，仅扩解析接受集
test "sqltype: wi9a aliases" {
  chk(resolve_sql_type("INT") == "INTEGER")
  chk(resolve_sql_type("TEXT") == "CLOB")
  chk(resolve_sql_type("BOOL") == "BOOLEAN")
  chk(resolve_sql_type("NUMBER") == "DECIMAL")
  chk(default_data_type_name("INT") == default_data_type_name("INTEGER"))
  chk(default_data_type_name("TEXT") == default_data_type_name("CLOB"))
  chk(default_data_type_name("BOOL") == default_data_type_name("BOOLEAN"))
  chk(default_data_type_name("NUMBER") == default_data_type_name("DECIMAL"))
}

///|
/// 未知类型响亮路径（INV-M5）：双向解析均不静默回退
test "sqltype: unknown type raises" {
  let caught = try {
    default_data_type_name("NOT_A_TYPE") |> ignore
    false
  } catch {
    e =>
      match e {
        OrmModelError::EUnknownType(name) => {
          chk(name == "NOT_A_TYPE")
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
  let caught = try {
    default_sql_type_name("NOT_A_DATA_TYPE") |> ignore
    false
  } catch {
    e =>
      match e {
        OrmModelError::EUnknownType(name) => {
          chk(name == "NOT_A_DATA_TYPE")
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
/// 精度/标度位（INV-M4）：CHAR/VARCHAR/DECIMAL/BINARY/VARBINARY=true 精度，
/// DECIMAL 独占标度
test "sqltype: precision/scale bits" {
  for name in ["CHAR", "VARCHAR", "DECIMAL", "BINARY", "VARBINARY"] {
    chk(allow_precision(name))
  }
  chk(!allow_precision("INTEGER") && !allow_precision("UUID"))
  for name in ["BOOLEAN", "INTEGER", "VARCHAR", "BINARY", "NUMERIC", "UUID"] {
    chk(!allow_scale(name))
  }
  chk(allow_scale("DECIMAL"))
}

///|
/// struct 封闭清单构造（INV-M6/M8）：列 23 字段位 + 类型双位同步 + 别名入口
test "model: column construction binds both type fields" {
  let col = OrmColumnModel::new("user_id", "INT")
  chk(col.std_sql_type == "INTEGER")
  chk(col.std_data_type == "INT")
  chk(col.insertable && col.updatable && !col.mandatory)
  let text = OrmColumnModel::new("name", "VARCHAR")
  chk(text.std_sql_type == "VARCHAR" && text.std_data_type == "STRING")
}

///|
/// 实体/容器构造（INV-M6）：30 core 字段位面 + 容器 entities/relations
test "model: entity and container construction" {
  let entity = OrmEntityModel::new("User", "sys_user")
  chk(entity.table_name == "sys_user")
  chk(!entity.no_primary_key && !entity.use_logical_delete)
  let model = OrmModel::new()
  chk(model.entities.length() == 0 && model.relations.length() == 0)
}

///|
/// 重复检测响亮面（INV-M7）：实体/列/索引/唯一键/关系各自 EDuplicate*
test "model: duplicate detection" {
  let model = OrmModel::new()
  model.add_entity(OrmEntityModel::new("User", "sys_user"))
  let caught = try {
    model.add_entity(OrmEntityModel::new("User", "sys_user2")) |> ignore
    false
  } catch {
    e =>
      match e {
        OrmModelError::EDuplicateEntity(name) => {
          chk(name == "User")
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
  let entity = model.find_entity("User").unwrap()
  entity.add_column(OrmColumnModel::new("id", "BIGINT"))
  let caught = try {
    entity.add_column(OrmColumnModel::new("id", "BIGINT")) |> ignore
    false
  } catch {
    e =>
      match e {
        OrmModelError::EDuplicateColumn(name) => {
          chk(name == "id")
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
  let idx : OrmIndexModel = {
    name: "idx_user_name",
    columns: [{ name: "name", desc: false, }],
    unique: false,
    index_type: "",
    comment: "",
    display_name: "",
  }
  entity.add_index(idx)
  let caught = try {
    entity.add_index(idx) |> ignore
    false
  } catch {
    e =>
      match e {
        OrmModelError::EDuplicateIndex(name) => {
          chk(name == "idx_user_name")
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
  let uk : OrmUniqueKeyModel = {
    name: "uk_user_id",
    columns: ["id"],
    constraint: "",
    comment: "",
    display_name: "",
    tag_set: [],
  }
  entity.add_unique_key(uk)
  let caught = try {
    entity.add_unique_key(uk) |> ignore
    false
  } catch {
    e =>
      match e {
        OrmModelError::EDuplicateIndex(name) => {
          chk(name == "uk_user_id")
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
  let rel : OrmRelation = ToOne({
    name: "dept",
    ref_entity_name: "Dept",
    ref_prop_name: "deptId",
    join: Some({
      left_prop: "deptId",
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
  })
  entity.add_relation(rel)
  let caught = try {
    entity.add_relation(rel) |> ignore
    false
  } catch {
    e =>
      match e {
        OrmModelError::EDuplicateColumn(name) => {
          chk(name == "dept")
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
  chk(entity.find_column("id") is Some(_))
  chk(entity.find_index("idx_user_name") is Some(_))
  chk(model.find_entity("Nope") is None)
}

///|
/// 关系族两变体 + name 投影（INV-M6）
test "model: relation family variants" {
  let one : OrmRelation = ToOne({
    name: "dept",
    ref_entity_name: "Dept",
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
    constraint: "",
  })
  let many : OrmRelation = ToMany({
    name: "orders",
    ref_entity_name: "Order",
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
    key_prop: "userId",
    max_size: Some(100),
    sort: "",
  })
  chk(one.name() == "dept")
  chk(many.name() == "orders")
  match one {
    ToOne(rel) => chk(!rel.one_to_one && rel.constraint == "")
    _ => fail("expected ToOne")
  }
  match many {
    ToMany(rel) => chk(rel.key_prop == "userId" && rel.max_size == Some(100))
    _ => fail("expected ToMany")
  }
}

///|
/// 错误面构造完备性：EUnknownEntity/EUnsupportedOp 在 model 包内的响亮构造位
/// （跨包消费见 ddl 包 diff/DDL）
fn raise_unknown_entity(name : String) -> Unit raise OrmModelError {
  raise OrmModelError::EUnknownEntity(name)
}

///|
fn raise_unsupported_op(msg : String) -> Unit raise OrmModelError {
  raise OrmModelError::EUnsupportedOp(msg)
}

///|
test "model: error face constructions" {
  let caught = try {
    raise_unknown_entity("Ghost")
    false
  } catch {
    e =>
      match e {
        OrmModelError::EUnknownEntity(name) => {
          chk(name == "Ghost")
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught)
  let caught2 = try {
    raise_unsupported_op("table rename")
    false
  } catch {
    e =>
      match e {
        OrmModelError::EUnsupportedOp(msg) => {
          chk(msg == "table rename")
          true
        }
        _ => fail("wrong error")
      }
  } noraise {
    _ => false
  }
  chk(caught2)
}
