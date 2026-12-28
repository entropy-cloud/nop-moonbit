// INV-DV1~DV4 测试（黑盒）：StdSqlType 闭集与别名解析 / 精度缺省 /
// 命名白名单矩阵 / 默认值五禁符 / 列投影与 domain 覆盖 / 真/虚表实体投影
// / m2m 回填排序。

///|
fn catch_dyn(f : () -> Unit raise @model.DynError) -> @model.DynError? {
  try {
    f()
    None
  } catch {
    e => Some(e)
  }
}

///|
test "StdSqlType closed set: allow precision/scale matrix (INV-DV1)" {
  let all : Array[StdSqlType] = [
    Boolean,
    Tinyint,
    Smallint,
    Integer,
    Bigint,
    Decimal,
    Float,
    Real,
    Double,
    Numeric,
    Date,
    Time,
    Datetime,
    TimeWithLocalTimeZone,
    Timestamp,
    TimestampWithLocalTimeZone,
    Char,
    Varchar,
    Binary,
    Varbinary,
    Array,
    Other,
    Json,
    Clob,
    Blob,
    Any,
    Geometry,
    Uuid,
  ]
  assert_eq(all.length(), 28)
  for t in all {
    let both = t.allow_precision() && t.allow_scale()
    if both {
      assert_eq(t, Decimal)
    }
    if t.allow_scale() {
      assert_true(t.allow_precision())
    }
  }
  for t in [Decimal, Char, Varchar, Binary, Varbinary] {
    assert_true(t.allow_precision())
  }
  assert_false(Varchar.allow_scale())
}

///|
test "from_std_name: exact names + four aliases, case-sensitive (INV-DV1)" {
  assert_eq(from_std_name("INT"), Some(Integer))
  assert_eq(from_std_name("TEXT"), Some(Clob))
  assert_eq(from_std_name("NUMBER"), Some(Decimal))
  assert_eq(from_std_name("BOOL"), Some(Boolean))
  assert_eq(from_std_name("VARCHAR"), Some(Varchar))
  assert_eq(from_std_name("UUID"), Some(Uuid))
  assert_eq(
    from_std_name("TIME_WITH_LOCAL_TIME_ZONE"),
    Some(TimeWithLocalTimeZone),
  )
  // 大小写敏感 + 未知名 None
  assert_eq(from_std_name("varchar"), None)
  assert_eq(from_std_name("NOPE"), None)
  // stdDataType 投影
  assert_eq(Decimal.std_data_type(), "DECIMAL")
  assert_eq(Varchar.std_data_type(), "STRING")
  assert_eq(Blob.std_data_type(), "BYTES")
  assert_eq(Datetime.std_data_type(), "DATETIME")
  assert_eq(Geometry.std_data_type(), "GEOMETRY")
}

///|
test "resolve_std_sql_type unknown -> ERR_DYN_UNKNOWN_STD_SQL_TYPE (:553-558)" {
  assert_eq(resolve_std_sql_type("DECIMAL"), Decimal)
  match catch_dyn(() => resolve_std_sql_type("WIERD_TYPE") |> ignore) {
    Some(@model.EUnknownStdSqlType(name)) => assert_eq(name, "WIERD_TYPE")
    _ => abort("expected EUnknownStdSqlType")
  }
}

///|
test "default_precision: DECIMAL=38 others=100 (:486-490)" {
  assert_eq(default_precision(Decimal), 38)
  assert_eq(default_precision(Numeric), 100)
  assert_eq(default_precision(Varchar), 100)
}

///|
test "isValidSqlName whitelist matrix (:492-502)" {
  assert_true(is_valid_sql_name("t_order"))
  assert_true(is_valid_sql_name("Order2"))
  assert_true(is_valid_sql_name("a"))
  // 空串拒绝
  assert_false(is_valid_sql_name(""))
  // 数字/下划线首位拒绝
  assert_false(is_valid_sql_name("1abc"))
  assert_false(is_valid_sql_name("_abc"))
  // 非白名单字符
  assert_false(is_valid_sql_name("a-b"))
  assert_false(is_valid_sql_name("a b"))
  assert_false(is_valid_sql_name("a.b"))
  // 数字/下划线后置合法
  assert_true(is_valid_sql_name("a_1"))
}

///|
test "checkDefaultValue five forbidden chars (:504-514)" {
  let chk = v => catch_dyn(() => check_default_value("Order", "a", Some(v)))
  assert_eq(chk("ok_value"), None)
  assert_eq(chk(""), None)
  assert_eq(check_default_value("Order", "a", None) |> ignore, ())
  for bad in ["a\nb", "a\rb", "a;b", "a--b", "a/*b"] {
    match chk(bad) {
      Some(@model.EInvalidDefaultValue(entity, prop, v)) => {
        assert_eq(entity, "Order")
        assert_eq(prop, "a")
        assert_eq(v, bad)
      }
      _ => abort("expected EInvalidDefaultValue for {bad}")
    }
  }
}

///|
fn mk_prop(name : String) -> @model.DynPropMeta {
  {
    prop_meta_id: "p_" + name,
    entity_meta_id: "e1",
    is_mandatory: None,
    prop_name: name,
    display_name: None,
    std_sql_type: "VARCHAR",
    precision: None,
    scale: None,
    prop_id: None,
    ui_show: None,
    ui_control: None,
    domain_id: None,
    std_domain_name: None,
    dict_name: None,
    dyn_prop_mapping: None,
    tags_text: None,
    default_value: None,
    ext_config: None,
    status: None,
    version: None,
    created_by: None,
    create_time: None,
    updated_by: None,
    update_time: None,
    remark: None,
  }
}

///|
test "project_column: name check / defaults / camel code (:415-490)" {
  let p = mk_prop("orderAmount")
  let col = project_column(p, None)
  assert_eq(col.code, "order_amount")
  assert_eq(col.std_sql_type, Varchar)
  // 精度缺省 100；VARCHAR 不允许 scale → None（isAllowScale 门 :441-447）
  assert_eq(col.precision, Some(100))
  assert_eq(col.scale, None)
  // DECIMAL 精度缺省 38
  let d = project_column({ ..p, std_sql_type: "DECIMAL", }, None)
  assert_eq(d.precision, Some(38))
  // 显式精度不覆盖
  let e = project_column({ ..p, precision: Some(10), }, None)
  assert_eq(e.precision, Some(10))
  // 命名违规
  match
    catch_dyn(() => project_column({ ..p, prop_name: "a-b", }, None) |> ignore) {
    Some(@model.EInvalidPropName(_, prop)) => assert_eq(prop, "a-b")
    _ => abort("expected EInvalidPropName")
  }
  // 默认值违规
  match
    catch_dyn(() => {
      project_column({ ..p, default_value: Some("x;y"), }, None) |> ignore
    }) {
    Some(@model.EInvalidDefaultValue(_, _, v)) => assert_eq(v, "x;y")
    _ => abort("expected EInvalidDefaultValue")
  }
}

///|
test "project_column domain override: type+precision+stdDomain (:456-480)" {
  let p = {
    ..mk_prop("amount"),
    domain_id: Some("d1"),
    std_domain_name: Some("base"),
  }
  let d : @model.DynDomain = {
    domain_id: "d1",
    module_id: "m1",
    domain_name: "Amount",
    display_name: None,
    std_domain_name: Some("stdAmount"),
    std_sql_type: "DECIMAL",
    precision: None,
    scale: None,
    version: None,
    created_by: None,
    create_time: None,
    updated_by: None,
    update_time: None,
    remark: None,
  }
  let domains : Map[String, @model.DynDomain] = Map::from_array([("d1", d)])
  let col = project_column(p, domains.get("d1"))
  assert_eq(col.std_sql_type, Decimal)
  assert_eq(col.precision, Some(38))
  assert_eq(col.scale, Some(0))
  assert_eq(col.std_domain, Some("stdAmount"))
  // domain 无 stdDomainName 时保留 prop 侧标注（:435 投影层）
  let d2 = { ..d, std_domain_name: None, precision: Some(18), }
  let col2 = project_column(p, Some(d2))
  assert_eq(col2.std_domain, Some("base"))
  assert_eq(col2.precision, Some(18))
}

///|
fn mk_entity() -> @model.DynEntityMeta {
  {
    entity_meta_id: "e1",
    module_id: "m1",
    entity_name: "Order",
    display_name: "Order",
    table_name: "t_order",
    query_space: None,
    store_type: "REAL",
    tags_text: None,
    is_external: None,
    status: None,
    ext_config: None,
    version: None,
    created_by: None,
    create_time: None,
    updated_by: None,
    update_time: None,
    remark: None,
  }
}

///|
test "project_entity real table: columns normalized + six std columns (:185-255)" {
  let props = [mk_prop("alpha"), mk_prop("betaAmount")]
  let proj = project_entity(
    mk_entity(),
    props,
    Map::from_array([]),
    Map::from_array([]),
  )
  assert_false(proj.is_virtual)
  assert_eq(proj.id_column, "sid")
  assert_eq(proj.table_name, "t_order")
  assert_eq(proj.std_columns.length(), 6)
  assert_eq(proj.std_columns[0], "version")
  assert_eq(proj.std_columns[5], "updatedBy")
  assert_eq(proj.std_columns.length(), 6)
  // normalizePropIds：顺序重排 1..n（:218-223）
  assert_eq(proj.columns[0].prop_id, Some(1))
  assert_eq(proj.columns[1].prop_id, Some(2))
  assert_eq(proj.columns[0].name, "alpha")
  // 真表无别名 / 无过滤器 / 无 EAV
  assert_eq(proj.aliases.length(), 0)
  assert_eq(proj.nop_obj_type_filter, None)
  assert_false(proj.eav_ext_fields)
}

///|
test "project_entity table-name whitelist -> ERR_DYN_INVALID_TABLE_NAME (:190-194)" {
  let bad = { ..mk_entity(), table_name: "1bad", }
  match
    catch_dyn(() => {
      project_entity(bad, [], Map::from_array([]), Map::from_array([]))
      |> ignore
    }) {
    Some(@model.EInvalidTableName(entity, table)) => {
      assert_eq(entity, "Order")
      assert_eq(table, "1bad")
    }
    _ => abort("expected EInvalidTableName")
  }
}

///|
test "project_entity virtual: mapping validation + sys alias + EAV (:359-419)" {
  let shared : Map[String, Bool] = Map::from_array([
    ("col_shared", true),
    ("same", true),
  ])
  let base = {
    ..mk_entity(),
    store_type: @model.STORE_TYPE_VIRTUAL,
    table_name: "t_virtual",
  }
  // 映射指向共享表不存在列 → ERR_DYN_VIRTUAL_ENTITY_PROP_MAPPING_NOT_VALID
  let bad_map = { ..mk_prop("alias1"), dyn_prop_mapping: Some("no_col"), }
  match
    catch_dyn(() => {
      project_entity(base, [bad_map], Map::from_array([]), shared) |> ignore
    }) {
    Some(@model.EVirtualPropMappingNotValid(entity, prop, mapping)) => {
      assert_eq(entity, "Order")
      assert_eq(prop, "alias1")
      assert_eq(mapping, "no_col")
    }
    _ => abort("expected EVirtualPropMappingNotValid")
  }
  let props = [
    // 映射≠属性名 → 别名 + TAG_SYS（内部列）
    { ..mk_prop("alias1"), dyn_prop_mapping: Some("col_shared"), },
    // 映射=属性名 → 列克隆（无 TAG_SYS 别名）
    { ..mk_prop("same"), dyn_prop_mapping: Some("same"), },
    // 无映射非 STD → EAV 别名 extFields.<name>.<stdDataType>
    mk_prop("score"),
    // STD_PROPS（version）跳过
    mk_prop("version"),
  ]
  let proj = project_entity(base, props, Map::from_array([]), shared)
  assert_true(proj.is_virtual)
  assert_eq(proj.nop_obj_type_filter, Some("Order"))
  assert_true(proj.eav_ext_fields)
  assert_eq(proj.columns.length(), 0)
  assert_eq(proj.aliases.length(), 2)
  assert_eq(proj.aliases[0], {
    name: "alias1",
    prop_path: "col_shared",
    sys_tag: true,
    eager_edit_tags: false,
  })
  assert_eq(proj.aliases[1], {
    name: "score",
    prop_path: "extFields.score.STRING",
    sys_tag: false,
    eager_edit_tags: true,
  })
}

///|
test "backfill m2m relations: mapping table -> relation pair sorted (:52-99)" {
  let r1 : @model.DynEntityRelationMeta = {
    rel_meta_id: "r1",
    entity_meta_id: "e1",
    ref_entity_meta_id: "e2",
    relation_name: "relZ",
    relation_display_name: None,
    relation_type: @model.M2M,
    middle_table_name: Some("t_middle"),
    middle_entity_name: None,
    left_prop_name: "a_id",
    right_prop_name: "b_id",
    ref_set_key_prop: None,
    ref_set_sort: None,
    status: None,
    tags_text: None,
    ext_config: None,
    version: None,
    created_by: None,
    create_time: None,
    updated_by: None,
    update_time: None,
    remark: None,
  }
  let r2 = { ..r1, relation_name: "relA", entity_meta_id: "e2", }
  let slots : @model.MiddleTableSlots = {
    entity_model_a: "t_middle",
    relation_a: None,
    entity_model_b: None,
    relation_b: None,
  }
  slots.add_relation("EntityZ", r1)
  slots.add_relation("EntityA", r2)
  let back = backfill_m2m_relations(slots)
  assert_eq(back.length(), 2)
  // 回填按实体名字典序（EntityA 先）
  assert_eq(back[0].relation_name, "relA")
  assert_eq(back[1].relation_name, "relZ")
}
