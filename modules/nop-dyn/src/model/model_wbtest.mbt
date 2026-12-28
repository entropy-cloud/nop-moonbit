// INV-DY1~DY5 测试（黑盒）：三层闭面字段计数 / m2m 两槽位冲突与排序 /
// 必填投影谓词 / 关系四型 / 页面原文面 / 错误面封闭。

///|
fn mk_entity() -> DynEntityMeta {
  {
    entity_meta_id: "e1",
    module_id: "m1",
    entity_name: "Order",
    display_name: "订单",
    table_name: "t_order",
    query_space: Some("default"),
    store_type: "REAL",
    tags_text: None,
    is_external: Some(false),
    status: Some(1),
    ext_config: None,
    version: Some(0),
    created_by: None,
    create_time: None,
    updated_by: None,
    update_time: None,
    remark: None,
  }
}

///|
fn mk_prop(name : String) -> DynPropMeta {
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
test "DynEntityMeta 17-field closed face + is_virtual (INV-DY1)" {
  let e = mk_entity()
  assert_eq(e.entity_name, "Order")
  assert_false(e.is_virtual())
  assert_true({ ..e, store_type: STORE_TYPE_VIRTUAL, }.is_virtual())
  assert_eq(STORE_TYPE_VIRTUAL, "VIRTUAL")
  assert_eq(std_columns().length(), 6)
}

///|
test "DynPropMeta mandatory projection: only Some(true) (INV-DY2 :429)" {
  let p = mk_prop("amount")
  assert_false(p.mandatory())
  assert_false({ ..p, is_mandatory: Some(false), }.mandatory())
  assert_true({ ..p, is_mandatory: Some(true), }.mandatory())
}

///|
test "m2m middle-table two slots + third conflict + sort (INV-DY4b :100-121)" {
  let slots : MiddleTableSlots = {
    entity_model_a: "t_middle",
    relation_a: None,
    entity_model_b: None,
    relation_b: None,
  }
  let r1 : DynEntityRelationMeta = {
    rel_meta_id: "r1",
    entity_meta_id: "e1",
    ref_entity_meta_id: "e2",
    relation_name: "relZ",
    relation_display_name: None,
    relation_type: M2M,
    middle_table_name: Some("t_middle"),
    middle_entity_name: Some("Middle"),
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
  let r2 = {
    ..r1,
    relation_name: "relA",
    entity_meta_id: "e2",
    ref_entity_meta_id: "e1",
  }
  slots.add_relation("EntityZ", r1)
  slots.add_relation("EntityA", r2)
  // 第三关系显式抛（源注释：静默覆盖 relationB 会导致关系丢失）
  try {
    slots.add_relation("EntityC", r1)
    abort("expected EMiddleEntityConflict")
  } catch {
    EMiddleEntityConflict(entity, rel) => {
      assert_eq(entity, "EntityZ")
      assert_eq(rel, "relZ")
    }
    _ => abort("unexpected error")
  }
  // 槽位排序：按实体名字典序（:110-121）
  slots.sort_slots()
  assert_eq(slots.entity_model_a, "EntityA")
  assert_eq(slots.entity_model_b, Some("EntityZ"))
  match slots.relation_a {
    Some(rel) => assert_eq(rel.relation_name, "relA")
    None => abort("expected relation_a")
  }
}

///|
test "relation four-type closed set + relation meta face (INV-DY4)" {
  let types : Array[RelationType] = [O2O, O2M, M2O, M2M]
  assert_eq(types.length(), 4)
  assert_true(types.contains(M2M))
}

///|
test "DynDomain 8-field and DynPage 7-field closed faces (INV-DY3/DY5)" {
  let d : DynDomain = {
    domain_id: "d1",
    module_id: "m1",
    domain_name: "Amount",
    display_name: None,
    std_domain_name: None,
    std_sql_type: "DECIMAL",
    precision: Some(38),
    scale: Some(2),
    version: None,
    created_by: None,
    create_time: None,
    updated_by: None,
    update_time: None,
    remark: None,
  }
  assert_eq(d.precision, Some(38))
  // pageContent JSON 原样携带（闭裁决 (b)：不解析）
  let page : DynPage = {
    page_id: "pg1",
    module_id: "m1",
    page_name: "order-page",
    page_group: None,
    page_schema_type: Some("json"),
    page_content: Some("{\"components\":[]}"),
    status: Some(1),
    version: None,
    created_by: None,
    create_time: None,
    updated_by: None,
    update_time: None,
    remark: None,
  }
  assert_eq(page.page_content, Some("{\"components\":[]}"))
}

///|
test "error face closed via mk_ helpers (cross-package read-only face)" {
  assert_eq(mk_unknown_std_sql_type("NOPE"), EUnknownStdSqlType("NOPE"))
  assert_eq(
    mk_invalid_table_name("Order", "1bad"),
    EInvalidTableName("Order", "1bad"),
  )
  assert_eq(
    mk_invalid_prop_name("Order", "a-b"),
    EInvalidPropName("Order", "a-b"),
  )
  assert_eq(
    mk_invalid_default_value("Order", "a", "x;--"),
    EInvalidDefaultValue("Order", "a", "x;--"),
  )
  assert_eq(
    mk_virtual_prop_mapping_not_valid("Order", "a", "no_col"),
    EVirtualPropMappingNotValid("Order", "a", "no_col"),
  )
  assert_eq(
    mk_middle_entity_conflict("A", "r"),
    EMiddleEntityConflict("A", "r"),
  )
}
