/// nop-dao/logical_delete 逻辑删除契约测试（WI5 证据形，闭裁决 (e)：注入
/// 闭包/事件序可观察断言，零真实 SQL 执行）。

///|
/// 逻辑删除实体模型构造
fn del_model() -> @mdl.OrmEntityModel {
  let m = @mdl.OrmEntityModel::new("Order", "t_order")
  {
    ..m,
    use_logical_delete: true,
    delete_flag_prop: "deleted",
    delete_version_prop: "del_version",
  }
}

///|
fn del_fixture() -> @session.SessionEntity {
  {
    entity_name: "Order",
    id: "1",
    state: @session.Deleting,
    props: Map([]),
    inited: Map([]),
    dirty: false,
  }
}

///|
test "wi5 删除标志常量 DaoConstants NO/YES face" {
  assert_eq(DELETE_FLAG_NO, 0L)
  assert_eq(DELETE_FLAG_YES, 1L)
  assert_eq(DISABLE_LOGICAL_DELETE_PROP, "orm_disableLogicalDelete")
  assert_eq(use_logical_delete(del_model()), true)
  // 未声明逻辑删除字段/标志 = 非逻辑删除模型
  let plain = @mdl.OrmEntityModel::new("Log", "t_log")
  assert_eq(use_logical_delete(plain), false)
  let flag_only = {
    ..del_model(),
    use_logical_delete: true,
    delete_version_prop: "",
  }
  assert_eq(use_logical_delete(flag_only), false)
}

///|
test "wi5 on_save_init flag=0/version=0 自动初始化（L308 + onSave）" {
  let m = del_model()
  let e = del_fixture()
  e.state = @session.Saving
  on_save_init(m, e)
  assert_eq(e.props.get("deleted"), Some(@vae.Value::VInt(0L)))
  assert_eq(e.props.get("del_version"), Some(@vae.Value::VInt(0L)))
}

///|
test "wi5 on_save_init 已有值不覆盖 + 非逻辑删除模型零操作" {
  let m = del_model()
  let e = del_fixture()
  e.props["deleted"] = @vae.Value::VInt(1L)
  e.props["del_version"] = @vae.Value::VInt(9L)
  on_save_init(m, e)
  assert_eq(e.props.get("deleted"), Some(@vae.Value::VInt(1L)))
  assert_eq(e.props.get("del_version"), Some(@vae.Value::VInt(9L)))
  let plain = @mdl.OrmEntityModel::new("Log", "t_log")
  let e2 = del_fixture()
  on_save_init(plain, e2)
  assert_eq(e2.props.get("deleted"), None)
}

///|
test "wi5 on_delete_convert 异列：flag=1 + newDeleteVersion（onDelete）" {
  let m = del_model()
  let e = del_fixture()
  let gen = MockDeleteVersions::new()
  let plan = on_delete_convert(m, e, gen)
  assert_eq(plan.logical, true)
  assert_eq(plan.writes, [
    ("deleted", @vae.Value::VInt(1L)),
    ("del_version", @vae.Value::VInt(1L)),
  ])
  // 事件序：onSave 初始化 → 删除转换版本单调递增（第二次删除版本 = 2）
  let e2 = del_fixture()
  on_save_init(m, e2)
  let plan2 = on_delete_convert(m, e2, gen)
  assert_eq(plan2.writes, [
    ("deleted", @vae.Value::VInt(1L)),
    ("del_version", @vae.Value::VInt(2L)),
  ])
}

///|
test "wi5 on_delete_convert 同列：仅写 newDeleteVersion 零 flag 列写" {
  let m = { ..del_model(), delete_version_prop: "deleted", }
  let e = del_fixture()
  let plan = on_delete_convert(m, e, MockDeleteVersions::new())
  assert_eq(plan.logical, true)
  assert_eq(plan.writes, [("deleted", @vae.Value::VInt(1L))])
}

///|
test "wi5 orm_disableLogicalDelete 绕过位 → 物理 DELETE" {
  let m = del_model()
  let e = del_fixture()
  e.props["orm_disableLogicalDelete"] = @vae.Value::VBool(true)
  let plan = on_delete_convert(m, e, MockDeleteVersions::new())
  assert_eq(plan.logical, false)
  assert_eq(plan.writes, [])
  // 绕过位缺省/非 true 不生效
  let e2 = del_fixture()
  e2.props["orm_disableLogicalDelete"] = @vae.Value::VBool(false)
  assert_eq(on_delete_convert(m, e2, MockDeleteVersions::new()).logical, true)
  assert_eq(entity_disable_logical_delete(del_fixture()), false)
}

///|
test "wi5 非逻辑删除模型 → 物理 DELETE" {
  let plain = @mdl.OrmEntityModel::new("Log", "t_log")
  let plan = on_delete_convert(plain, del_fixture(), MockDeleteVersions::new())
  assert_eq(plan.logical, false)
  assert_eq(plan.writes, [])
}

///|
test "wi5 转换面不触碰实体状态（终态 DELETED 归 WI2 状态机）" {
  let m = del_model()
  let e = del_fixture()
  let plan = on_delete_convert(m, e, MockDeleteVersions::new())
  // 转换后状态仍 DELETING（persisterPostDelete 置 DELETED 位归已交付
  // orm_session.mbt，本面零触碰）
  assert_eq(e.state is @session.Deleting, true)
  assert_eq(plan.logical, true)
}

///|
test "wi5 delete_flag_filter L838-839/L495 查询自动补 flag 过滤" {
  let m = del_model()
  let conds : Array[String] = ["id = :id"]
  assert_eq(delete_flag_filter(m, false, conds), true)
  assert_eq(conds, ["id = :id", "deleted = 0"])
  // disable 位（compileSql disableLogicalDelete）→ 零注入
  let conds2 : Array[String] = ["id = :id"]
  assert_eq(delete_flag_filter(m, true, conds2), false)
  assert_eq(conds2, ["id = :id"])
  // 非逻辑删除模型零注入
  let plain = @mdl.OrmEntityModel::new("Log", "t_log")
  let conds3 : Array[String] = []
  assert_eq(delete_flag_filter(plain, false, conds3), false)
  assert_eq(conds3, [])
}

///|
test "wi5 compile_sql disableLogicalDelete 位随计划承载" {
  let m = del_model()
  let p = @tenant.MockTenantProvider::new(Some("42"))
  let enabled = compile_sql(m, ["id = :id"], false, true, p)
  assert_eq(
    enabled.text,
    "SELECT * FROM t_order WHERE id = :id AND deleted = 0",
  )
  assert_eq(enabled.disable_logical_delete, false)
  let disabled = compile_sql(m, ["id = :id"], true, true, p)
  assert_eq(disabled.text, "SELECT * FROM t_order WHERE id = :id")
  assert_eq(disabled.disable_logical_delete, true)
}

///|
test "wi13 OA-1 compile_sql 租户 eq 注入可观察（TENANT_PARAM 槽）" {
  // 模型 tenant_prop 活位 + 上下文有租户 → 注入 `table.column = :tenant`
  // （上游 GenSqlHelper L485-492 tenant eq 位 + EqlTransformVisitor
  // L454-470 collectDefaultEntityFilter isUseTenant 位实名锚）
  let m = { ..del_model(), tenant_prop: "tenant_id", }
  let p = @tenant.MockTenantProvider::new(Some("42"))
  let plan = compile_sql(m, ["id = :id"], false, false, p)
  assert_eq(
    plan.text,
    "SELECT * FROM t_order WHERE id = :id AND t_order.tenant_id = :tenant AND deleted = 0",
  )
  // 参数槽承载（参数名 TENANT_PARAM + 生效租户值；值不经常量插值进文本）
  assert_eq(plan.tenant_param, Some(("tenant", "42")))
}

///|
test "wi13 OA-1 compile_sql 租户 disable 位透传（零注入）" {
  let m = { ..del_model(), tenant_prop: "tenant_id", }
  // orm_disableTenantFilter 跳过位（tenant_disable）→ 零注入、参数槽 None
  let p = @tenant.MockTenantProvider::new(Some("42"))
  let plan = compile_sql(m, ["id = :id"], false, true, p)
  assert_eq(plan.text, "SELECT * FROM t_order WHERE id = :id AND deleted = 0")
  assert_eq(plan.tenant_param is None, true)
}

///|
test "wi13 OA-1 compile_sql 非租户模型零注入" {
  // 模型未声明 tenant_prop → 零注入（tenant_filter 模型位）
  let m = del_model()
  let p = @tenant.MockTenantProvider::new(Some("42"))
  let plan = compile_sql(m, [], false, false, p)
  assert_eq(plan.text, "SELECT * FROM t_order WHERE deleted = 0")
  assert_eq(plan.tenant_param is None, true)
}

///|
test "wi13 OA-1 compile_sql 上下文无租户 fail-closed（tenant_filter 门禁）" {
  let m = { ..del_model(), tenant_prop: "tenant_id", }
  let p = @tenant.MockTenantProvider::new(None)
  let mut hit = false
  try compile_sql(m, [], false, false, p) catch {
    @tenant.TenantError::ETenantMissingInContext(name) => {
      assert_eq(name, "Order")
      hit = true
    }
    _ => fail("unexpected error")
  } noraise {
    _ => fail("missing tenant context must fail closed")
  }
  assert_eq(hit, true)
}

///|
test "wi5 MockDeleteVersions 单调递增（env.newDeleteVersion 注入面）" {
  let gen = MockDeleteVersions::new()
  assert_eq(DeleteVersionGenerator::new_delete_version(gen), 1L)
  assert_eq(DeleteVersionGenerator::new_delete_version(gen), 2L)
  assert_eq(DeleteVersionGenerator::new_delete_version(gen), 3L)
}
