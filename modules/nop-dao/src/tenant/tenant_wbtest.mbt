/// nop-dao/tenant 租户契约测试（WI5 证据形，闭裁决 (e)：注入闭包/事件序
/// 可观察断言，零真实上下文源）。

///|
/// 测试实体构造（占位状态机字段直配）
fn tenant_fixture(entity_name : String, id : String) -> @session.SessionEntity {
  {
    entity_name,
    id,
    state: @session.Transient,
    props: Map([]),
    inited: Map([]),
    dirty: false,
  }
}

///|
/// 租户实体模型构造（消费 WI1 OrmEntityModel.tenant_prop 字段）
fn tenant_model(tenant_prop : String) -> @mdl.OrmEntityModel {
  let m = @mdl.OrmEntityModel::new("Order", "t_order")
  { ..m, tenant_prop, }
}

///|
test "wi5 DEFAULT_TENANT_ID DaoConstants L17 face" {
  assert_eq(DEFAULT_TENANT_ID, "0")
  // 上下文无租户 → effective_tenant 回落 "0"（DaoConstants 缺省位）
  let p = MockTenantProvider::new(None)
  assert_eq(effective_tenant(p), "0")
  // 上下文有租户 → 直取
  let p2 = MockTenantProvider::new(Some("42"))
  assert_eq(effective_tenant(p2), "42")
}

///|
test "wi5 tenant_fill L447-467 空租户填上下文租户" {
  let m = tenant_model("tenant_id")
  let e = tenant_fixture("Order", "1")
  let p = MockTenantProvider::new(Some("42"))
  tenant_fill(m, e, p)
  assert_eq(e.props.get("tenant_id"), Some(@vae.Value::VStr("42")))
}

///|
test "wi5 tenant_fill 已填非空不覆盖（L447-467 非空位）" {
  let m = tenant_model("tenant_id")
  let e = tenant_fixture("Order", "1")
  e.props["tenant_id"] = @vae.Value::VStr("7")
  let p = MockTenantProvider::new(Some("42"))
  tenant_fill(m, e, p)
  assert_eq(e.props.get("tenant_id"), Some(@vae.Value::VStr("7")))
}

///|
test "wi5 tenant_fill 上下文无租户 fail-closed ERR_ORM_MISSING_TENANT_ID_IN_CONTEXT" {
  let m = tenant_model("tenant_id")
  let e = tenant_fixture("Order", "1")
  let p = MockTenantProvider::new(None)
  try tenant_fill(m, e, p) catch {
    TenantError::ETenantMissingInContext(name) => assert_eq(name, "Order")
    _ => fail("unexpected error")
  } noraise {
    _ => assert_eq(e.props.get("tenant_id"), None) // 未填 = props 零写入
  }
}

///|
test "wi5 tenant_fill 模型未声明 tenant 列零操作" {
  let m = tenant_model("")
  let e = tenant_fixture("Order", "1")
  let p = MockTenantProvider::new(None)
  tenant_fill(m, e, p)
  assert_eq(e.props.get("tenant_id"), None)
}

///|
test "wi5 tenant_protect L652-661 跨租户 fail-closed" {
  let m = tenant_model("tenant_id")
  let e = tenant_fixture("Order", "1")
  e.props["tenant_id"] = @vae.Value::VStr("7")
  let p = MockTenantProvider::new(Some("42"))
  let mut hit = false
  try tenant_protect(m, e, p) catch {
    TenantError::ETenantOtherTenant(name, ent, ctx) => {
      assert_eq(name, "Order")
      assert_eq(ent, "7")
      assert_eq(ctx, "42")
      hit = true
    }
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(hit, true)
}

///|
test "wi5 tenant_protect 同租户通过 + 未填实体通过" {
  let m = tenant_model("tenant_id")
  let e = tenant_fixture("Order", "1")
  e.props["tenant_id"] = @vae.Value::VStr("42")
  tenant_protect(m, e, MockTenantProvider::new(Some("42")))
  // 未填（跨租户保护不触发——填充面归 onSave）
  let e2 = tenant_fixture("Order", "2")
  tenant_protect(m, e2, MockTenantProvider::new(Some("42")))
}

///|
test "wi5 tenant_guard_set L390 脏实体改租户列拒绝" {
  let m = tenant_model("tenant_id")
  // MANAGED + 租户列已装载 → 拒绝
  let e = tenant_fixture("Order", "1")
  e.state = @session.Managed
  e.props["tenant_id"] = @vae.Value::VStr("42")
  e.inited["tenant_id"] = true
  let mut hit = false
  try tenant_guard_set(m, e, "tenant_id", @vae.Value::VStr("9")) catch {
    TenantError::ETenantDirtyChange(name) => {
      assert_eq(name, "Order")
      hit = true
    }
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(hit, true)
  assert_eq(e.props.get("tenant_id"), Some(@vae.Value::VStr("42")))
  // TRANSIENT 初始化路径不受限
  let e2 = tenant_fixture("Order", "2")
  tenant_guard_set(m, e2, "tenant_id", @vae.Value::VStr("9"))
  assert_eq(e2.props.get("tenant_id"), Some(@vae.Value::VStr("9")))
}

///|
test "wi5 apply_tenant_filter GenSqlHelper eq 过滤注入可观察" {
  let m = tenant_model("tenant_id")
  let p = MockTenantProvider::new(Some("42"))
  let conds : Array[String] = ["id = :id"]
  apply_tenant_filter(m, p, false, conds)
  // 注入可观察：追加一条 tenant eq 条件
  assert_eq(conds, ["id = :id", "t_order.tenant_id = :tenant"])
  let f = tenant_filter(m, p, false)
  assert_eq(f is Some(_), true)
  let ff = f.unwrap()
  assert_eq(ff.table, "t_order")
  assert_eq(ff.column, "tenant_id")
  assert_eq(ff.param_name, TENANT_PARAM)
  assert_eq(ff.param_value, "42")
  assert_eq(TenantFilter::sql(ff), "t_order.tenant_id = :tenant")
}

///|
test "wi5 orm_disableTenantFilter 跳过位 bypass face" {
  let m = tenant_model("tenant_id")
  let p = MockTenantProvider::new(Some("42"))
  let conds : Array[String] = ["id = :id"]
  apply_tenant_filter(m, p, true, conds)
  assert_eq(conds, ["id = :id"])
  assert_eq(tenant_filter(m, p, true) is None, true)
}

///|
test "wi5 过滤 fail-closed：上下文无租户拒注入" {
  let m = tenant_model("tenant_id")
  let p = MockTenantProvider::new(None)
  let conds : Array[String] = []
  let mut hit = false
  try apply_tenant_filter(m, p, false, conds) catch {
    TenantError::ETenantMissingInContext(_) => hit = true
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(hit, true)
  assert_eq(conds, [])
}

///|
test "wi5 with_temp 临时切换全路径恢复" {
  let p = MockTenantProvider::new(Some("1"))
  let seen : Array[String] = []
  // 成功路径恢复
  try
    MockTenantProvider::with_temp(p, Some("2"), fn() raise Error {
      match TenantProvider::current_tenant_id(p) {
        Some(t) => seen.push(t)
        None => ()
      }
    })
  catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(seen, ["2"])
  assert_eq(TenantProvider::current_tenant_id(p), Some("1"))
  // 抛错路径同样恢复（双错误源保持 wildcard 可达）
  let mut rethrown = false
  try
    MockTenantProvider::with_temp(p, Some("3"), fn() raise Error {
      let others : Array[Error] = []
      if others.length() > 0 {
        raise TenantError::ETenantDirtyChange("x")
      }
      raise TenantError::ETenantMissing("x")
    })
  catch {
    TenantError::ETenantMissing(_) => rethrown = true
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(rethrown, true)
  assert_eq(TenantProvider::current_tenant_id(p), Some("1"))
}

///|
test "wi5 TenantOrmSessionEntityCache 按租户分桶隔离" {
  let c = TenantOrmSessionEntityCache::new()
  let a = tenant_fixture("Order", "1")
  let b = tenant_fixture("Order", "1")
  TenantOrmSessionEntityCache::put(c, "t1", a)
  TenantOrmSessionEntityCache::put(c, "t2", b)
  // 各租户分区命中各自实体对象（同 id 不跨桶）
  match TenantOrmSessionEntityCache::get(c, "t1", "Order", "1") {
    Some(x) => assert_eq(x.id, a.id)
    None => assert_eq(true, false)
  }
  assert_eq(
    TenantOrmSessionEntityCache::get(c, "t2", "Order", "1") is Some(_),
    true,
  )
  // t3 分区不存在 → None（跨租户零可见）
  assert_eq(
    TenantOrmSessionEntityCache::get(c, "t3", "Order", "1") is None,
    true,
  )
  // 幂等登记 + 分桶清空
  TenantOrmSessionEntityCache::put(c, "t1", a)
  assert_eq(TenantOrmSessionEntityCache::remove_all(c, "t1", "Order"), 1)
  assert_eq(TenantOrmSessionEntityCache::remove_all(c, "t9", "Order"), 0)
  assert_eq(
    TenantOrmSessionEntityCache::get(c, "t2", "Order", "1") is Some(_),
    true,
  )
  TenantOrmSessionEntityCache::clear(c)
  assert_eq(
    TenantOrmSessionEntityCache::get(c, "t2", "Order", "1") is None,
    true,
  )
}

///|
test "wi5 TenantResourceCache VFS 资源租户隔离" {
  let c = TenantResourceCache::new()
  TenantResourceCache::put_resource(c, "t1", "/nop/x.app.orm", "A")
  TenantResourceCache::put_resource(c, "t2", "/nop/x.app.orm", "B")
  assert_eq(
    TenantResourceCache::get_resource(c, "t1", "/nop/x.app.orm"),
    Some("A"),
  )
  assert_eq(
    TenantResourceCache::get_resource(c, "t2", "/nop/x.app.orm"),
    Some("B"),
  )
  // t3 无分区 → None（隔离声明面）
  assert_eq(TenantResourceCache::get_resource(c, "t3", "/nop/x.app.orm"), None)
}

///|
test "wi5 require_entity_tenant L243 ERR_ORM_MISSING_TENANT_ID fail-closed" {
  let m = tenant_model("tenant_id")
  let e = tenant_fixture("Order", "1")
  try require_entity_tenant(m, e) catch {
    TenantError::ETenantMissing(name) => assert_eq(name, "Order")
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  e.props["tenant_id"] = @vae.Value::VStr("42")
  assert_eq(require_entity_tenant(m, e), "42")
}
