/// meta 包测试矩阵：DataBaseMeta 封闭容器构造面（INV-B1/B4）+ to_orm_model
/// 聚合投影 + 名字归一双方言（INV-B3）+ 私有 DbProbe trait 的 stub 探测
/// （INV-B2，固定 catalog 装配）。黑盒测试落 wbtest（WI24 先例族）。

///|
/// 测试断言辅助（WI3 先例形）
fn chk(cond : Bool) -> Unit {
  if !cond {
    abort("guard failed")
  }
}

///|
/// 构造单列实体（表名/列名/类型）
fn entity_with(
  table : String,
  col : String,
  sql_type : String,
) -> @mdl.OrmEntityModel raise @mdl.OrmModelError {
  let e = @mdl.OrmEntityModel::new(table, table)
  e.add_column(@mdl.OrmColumnModel::new(col, sql_type))
  e
}

///|
test "wrapper construction: defaults + fields + add/get/overwrite (INV-B1/B4)" {
  let meta = DataBaseMeta::new()
  chk(meta.product_name == "")
  chk(!meta.supports_transactions)
  chk(meta.schemas.length() == 0)
  meta.product_name = "PostgreSQL"
  meta.product_version = "16.2"
  meta.driver_name = "org.postgresql.Driver"
  meta.driver_version = "42.7.3"
  meta.supports_full_outer_joins = true
  meta.supports_store_procedures = false
  meta.supports_transactions = true
  meta.supports_batch_updates = true
  meta.schemas.push(TableSchemaMeta::new("public", "public"))
  meta.schemas.push(TableSchemaMeta::new("dev", "dev"))
  chk(meta.product_name == "PostgreSQL")
  chk(meta.supports_transactions && !meta.supports_store_procedures)
  chk(meta.schemas.length() == 2)
  // add_table / get_table：tableName 键控
  let e1 = entity_with("t1", "id", "INTEGER")
  meta.add_table(e1)
  chk(meta.get_table("t1") is Some(_))
  chk(meta.get_table("nosuch") is None)
  // 上游 put 语义：同名表覆盖（INV-B4）
  let e1b = entity_with("t1", "code", "VARCHAR")
  meta.add_table(e1b)
  match meta.get_table("t1") {
    Some(e) => chk(e.columns.length() == 1 && e.columns[0].name == "code")
    None => abort("missing t1")
  }
}

///|
test "to_orm_model aggregation: entities keyed by insertion (INV-B1)" {
  let meta = DataBaseMeta::new()
  meta.add_table(entity_with("t1", "id", "INTEGER"))
  meta.add_table(entity_with("t2", "name", "VARCHAR"))
  meta.add_table(entity_with("t3", "flag", "BOOLEAN"))
  let model = meta.to_orm_model()
  chk(model.entities.length() == 3)
  chk(model.find_entity("t1") is Some(_))
  chk(model.find_entity("t2") is Some(_))
  chk(model.find_entity("t3") is Some(_))
  // 表内列聚合原样保留
  match model.find_entity("t2") {
    Some(e) => chk(e.table_name == "t2" && e.columns[0].name == "name")
    None => abort("missing t2")
  }
}

///|
test "normalize_table_name / normalize_col_name both dialects (INV-B3)" {
  for dialect in [@eql.MySql, @eql.Postgres] {
    chk(normalize_table_name(dialect, "T1") == "t1")
    chk(normalize_table_name(dialect, "Dev_Table") == "dev_table")
    chk(normalize_table_name(dialect, "already") == "already")
    chk(normalize_col_name(dialect, "COL_A") == "col_a")
    chk(normalize_col_name(dialect, "Name") == "name")
    chk(normalize_col_name(dialect, "id") == "id")
  }
}

///|
test "probe stub: fixed catalog round-trip (INV-B2)" {
  let meta = DataBaseMeta::new()
  meta.schemas.push(TableSchemaMeta::new("catalog_a", "schema_a"))
  meta.add_table(entity_with("t1", "id", "BIGINT"))
  let out = probe_fixed(meta) catch { _ => abort("probe failed") }
  chk(out.schemas.length() == 1)
  chk(out.schemas[0].catalog == "catalog_a")
  chk(out.get_table("t1") is Some(_))
  // 空目录响亮 EProbe
  let r = try {
    let _ = probe_fixed(DataBaseMeta::new())
    true
  } catch {
    DbToolError::EProbe(_) => false
    _ => abort("unexpected error kind")
  }
  chk(!r)
}
