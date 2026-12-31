/// WI8 测试族：端到端竖切片（读/写/事务/租户 → 桥接 DB 逐字可观察断言）。
/// case 表权威面：modules/nop-dao/README.mbt.md 竖切片节（裁定 4）；本文件
/// 逐 case 逐字断言。WI9 carrier 位见 INV-SL3（占位已消费为真实 face，
/// C11/C12 二级缓存切片）。

///|
/// C7 反例错误类型
suberror SliceAbort {
  Abort
}

///|
/// 竖切片模型：User（id/name/tenant 列；租户实体）
fn slice_model() -> @mdl.OrmEntityModel raise Error {
  let m = @mdl.OrmEntityModel::new("User", "t_user")
  let id = @mdl.OrmColumnModel::new("id", "INTEGER")
  id.primary = true
  ignore(m.add_column(id))
  ignore(m.add_column(@mdl.OrmColumnModel::new("name", "VARCHAR")))
  ignore(m.add_column(@mdl.OrmColumnModel::new("tenant", "VARCHAR")))
  { ..m, tenant_prop: "tenant", }
}

///|
/// 桥接装配：BridgeDriver + BridgeRowLoader（INV-SL1 确定性桥）
fn slice_fixture() -> (BridgeDriver, BridgeRowLoader) {
  let d = BridgeDriver::new()
  let tables : Map[String, (String, String)] = Map::from_array([
    ("User", ("t_user", "id")),
  ])
  let l = BridgeRowLoader::new(tables, d)
  (d, l)
}

///|
/// C1 读路径 get 命中：桥内行 → Managed 实体（逐字属性投影）
test "竖切片 C1 读 get 命中：桥接行装载 → Managed + 逐字属性" {
  let (d, l) = slice_fixture()
  // 桥内落行（INSERT 逐字派发）供读路径装载
  ignore(
    @driver.Driver::execute(d, @eql.SqlDesc::{
      sql: "INSERT INTO t_user (id, name, tenant) VALUES (?, ?, ?)",
      values: [
        @vae.Value::VInt(7L),
        @vae.Value::VStr("n1"),
        @vae.Value::VStr("t0"),
      ],
    }),
  )
  let s = @session.OrmSession::new(l)
  let got = @session.OrmSession::get(s, "User", "7")
  assert_eq(got is Some(_), true)
  let e = got.unwrap()
  assert_eq(e.state, @session.Managed)
  assert_eq(e.props.get("name"), Some(@vae.Value::VStr("n1")))
  assert_eq(e.props.get("tenant"), Some(@vae.Value::VStr("t0")))
  // 派发序 = 1 条 INSERT（写路径登记 + 读路径零 SQL——装载经内存桥闭包）
  assert_eq(BridgeDriver::dispatched_sqls(d).length(), 1)
  assert_eq(
    BridgeDriver::dispatched_sqls(d)[0],
    "INSERT INTO t_user (id, name, tenant) VALUES (?, ?, ?)",
  )
}

///|
/// C2 读路径 get miss：行缺 → None + MISSING（错误投影 = 空结果非异常）
test "竖切片 C2 读 get miss：行缺 → None + MISSING（get-miss→null 分叉）" {
  let (_, l) = slice_fixture()
  let s = @session.OrmSession::new(l)
  let got = @session.OrmSession::get(s, "User", "404")
  assert_eq(got is None, true)
  // markMissing 投影：identity map 中该实体 MISSING
  let e = @session.OrmSession::load(s, "User", "404")
  assert_eq(e.state, @session.Missing)
}

///|
/// C3 写路径 save→flush：INSERT 参数化 SQL 逐字派发 + 桥内行集落位
test "竖切片 C3 写 save→flush：INSERT SQL 逐字派发 + 内存桥行集" {
  let (d, _) = slice_fixture()
  let s = @session.Session::new(d as &@driver.Driver)
  @session.Session::attach(s, "t_user", [
    ("id", @vae.Value::VInt(7L)),
    ("name", @vae.Value::VStr("n1")),
    ("tenant", @vae.Value::VStr("t0")),
  ])
  try @session.Session::flush(s) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(BridgeDriver::dispatched_sqls(d).length(), 1)
  assert_eq(
    BridgeDriver::dispatched_sqls(d)[0],
    "INSERT INTO t_user (id, name, tenant) VALUES (?, ?, ?)",
  )
  // 参数化：值不进 SQL 文本（INV-SE2 沿用）
  assert_eq(@session.Session::is_dirty(s), false)
  // 桥内行集逐字
  let rows = BridgeDriver::rows(d, "t_user")
  assert_eq(rows.length(), 1)
  assert_eq(rows[0].get("id"), Some(@vae.Value::VInt(7L)))
  assert_eq(rows[0].get("name"), Some(@vae.Value::VStr("n1")))
}

///|
/// C4 写路径最小更新集：UPDATE 仅变更列逐字
test "竖切片 C4 写 update 最小更新集：UPDATE 仅变更列逐字派发 + 桥内全行应用" {
  let (d, _) = slice_fixture()
  let s = @session.Session::new(d as &@driver.Driver)
  @session.Session::attach(s, "t_user", [
    ("id", @vae.Value::VInt(7L)),
    ("name", @vae.Value::VStr("n1")),
    ("tenant", @vae.Value::VStr("t0")),
  ])
  try @session.Session::flush(s) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  @session.Session::set(s, "t_user", "name", @vae.Value::VStr("n2"))
  try @session.Session::flush(s) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  let sqls = BridgeDriver::dispatched_sqls(d)
  assert_eq(sqls.length(), 2)
  assert_eq(sqls[1], "UPDATE t_user SET name = ?")
  // 桥内行集：name 已更新、tenant 不变
  let rows = BridgeDriver::rows(d, "t_user")
  assert_eq(rows[0].get("name"), Some(@vae.Value::VStr("n2")))
  assert_eq(rows[0].get("tenant"), Some(@vae.Value::VStr("t0")))
}

///|
/// C5 错误投影：负行数失败注入 → EFlushFailed + 脏标记保持（INV-SL2）
test "竖切片 C5 flush 失败错误投影：EFlushFailed + 脏标记保持可重试" {
  let (d, _) = slice_fixture()
  BridgeDriver::fail_on(d, "INSERT INTO t_user", -1)
  let s = @session.Session::new(d as &@driver.Driver)
  @session.Session::attach(s, "t_user", [("id", @vae.Value::VInt(1L))])
  assert_eq(@session.Session::try_flush(s), false)
  // 失败保脏（INV-SE1）：重试 flush 不被 !dirty 短路
  assert_eq(@session.Session::is_dirty(s), true)
  // 撤销注入后重试成功
  BridgeDriver::fail_on(d, "INSERT INTO t_user", 1)
  assert_eq(@session.Session::try_flush(s), true)
  assert_eq(@session.Session::is_dirty(s), false)
}

///|
/// C6 事务提交序：begin → exec → commit（with_tx 边界）
test "竖切片 C6 事务提交序：TxBegin → Exec → TxCommit（with_tx）" {
  let (d, _) = slice_fixture()
  try
    @driver.with_tx(d, fn() {
      let _ = @driver.Driver::execute(d, @eql.SqlDesc::{
        sql: "UPDATE t_user SET name = ?",
        values: [@vae.Value::VStr("n2")],
      })
    })
  catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(@driver.Driver::events(d).length(), 3)
  assert_eq(@driver.Driver::events(d)[0], @driver.TxBegin)
  assert_eq(@driver.Driver::events(d)[2], @driver.TxCommit)
  assert_eq(BridgeDriver::dispatched_sqls(d)[0], "UPDATE t_user SET name = ?")
}

///|
/// C7 事务回滚序：body 失败 → TxRollback，先前 Exec 保留
test "竖切片 C7 事务回滚序：body 失败 → TxRollback + 先前事件保留" {
  let (d, _) = slice_fixture()
  let raised = try
    @driver.with_tx(d, fn() -> Unit raise Error {
      let _ = @driver.Driver::execute(d, @eql.SqlDesc::{
        sql: "UPDATE t_user SET name = ?",
        values: [],
      })
      raise SliceAbort::Abort
    })
  catch {
    _ => true
  } noraise {
    _ => false
  }
  assert_eq(raised, true)
  let events = @driver.Driver::events(d)
  assert_eq(events.length(), 3)
  assert_eq(events[0], @driver.TxBegin)
  assert_eq(events[2], @driver.TxRollback)
  // 先前 Exec 保留（INV-D2）；桥内行集已应用（确定性桥不做回滚值恢复——
  // 值恢复归 WI9 事务语义边界，Non-Goal 沿用）
  assert_eq(BridgeDriver::dispatched_sqls(d)[0], "UPDATE t_user SET name = ?")
}

///|
/// C8 租户：fill 自动填 + 过滤自动注入（写/读两路可观察）
test "竖切片 C8 租户 fill+filter：persist 前自动填上下文租户 + 查询条件自动注入" {
  let (d, _) = slice_fixture()
  let p = @tenant.MockTenantProvider::new(Some("t9"))
  // 写路径：租户空 → 自动填（EntityPersisterImpl L447-467 位）
  let e : @session.SessionEntity = {
    entity_name: "User",
    id: "7",
    state: @session.Transient,
    props: Map::from_array([("name", @vae.Value::VStr("n1"))]),
    inited: Map::from_array([("name", true)]),
    dirty: false,
  }
  try @tenant.tenant_fill(slice_model(), e, p) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(e.props.get("tenant"), Some(@vae.Value::VStr("t9")))
  // 填后写桥：SQL 逐字含 tenant 列
  let s = @session.Session::new(d as &@driver.Driver)
  @session.Session::attach(s, "t_user", [
    ("id", @vae.Value::VInt(7L)),
    ("name", @vae.Value::VStr("n1")),
    ("tenant", @vae.Value::VStr("t9")),
  ])
  try @session.Session::flush(s) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(
    BridgeDriver::dispatched_sqls(d)[0],
    "INSERT INTO t_user (id, name, tenant) VALUES (?, ?, ?)",
  )
  // 读路径：查询条件自动注入（GenSqlHelper L485-487 位）
  let conds : Array[String] = []
  try @tenant.apply_tenant_filter(slice_model(), p, false, conds) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(conds.length(), 1)
  assert_eq(conds[0], "t_user.tenant = :tenant")
  // bypass 位：disabled → 零注入
  let conds2 : Array[String] = []
  try @tenant.apply_tenant_filter(slice_model(), p, true, conds2) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  assert_eq(conds2.length(), 0)
}

///|
/// C9 租户跨租户 fail-closed：错误投影 ETenantOtherTenant
test "竖切片 C9 跨租户 fail-closed：实体租户 != 上下文租户 → 拒绝（L652-661 位）" {
  let p = @tenant.MockTenantProvider::new(Some("t9"))
  let e : @session.SessionEntity = {
    entity_name: "User",
    id: "7",
    state: Managed,
    props: Map::from_array([("tenant", @vae.Value::VStr("t1"))]),
    inited: Map::from_array([("tenant", true)]),
    dirty: false,
  }
  let raised = try {
    @tenant.tenant_protect(slice_model(), e, p)
    false
  } catch {
    @tenant.TenantError::ETenantOtherTenant("User", "t1", "t9") => true
    _ => false
  } noraise {
    _ => false
  }
  assert_eq(raised, true)
}

///|
/// C10 逻辑删除过滤投影进竖切片读计划 + 动态实体经同一 session 面
test "竖切片 C10 逻辑删除 flag 过滤 + 动态实体同一 session 面 SaveOp + WI9 carrier 占位" {
  let m = {
    ..slice_model(),
    use_logical_delete: true,
    delete_flag_prop: "deleted",
    delete_version_prop: "del_version",
  }
  // 读计划：flag = 0 自动尾插（L838-839/L495 位）
  let conds : Array[String] = ["id = 7"]
  assert_eq(@ldel.delete_flag_filter(m, false, conds), true)
  assert_eq(conds[1], "deleted = 0")
  // WI13 compile_sql 面扩形：切片组合位租户关（零注入，行为与既有逐字同）
  let plan = @ldel.compile_sql(
    m,
    ["id = 7"],
    false,
    true,
    @tenant.MockTenantProvider::new(None),
  )
  assert_eq(plan.text, "SELECT * FROM t_user WHERE id = 7 AND deleted = 0")
  // 动态实体经同一 session 面（DynamicOrmEntity → SessionEntity → SaveOp）
  let ent = @dynamic.DynamicOrmEntity::new(slice_model())
  @dynamic.DynamicOrmEntity::prop_set(ent, "id", @vae.Value::VInt(7L))
  @dynamic.DynamicOrmEntity::prop_set(ent, "name", @vae.Value::VStr("n1"))
  @dynamic.DynamicOrmEntity::prop_set(ent, "tenant", @vae.Value::VStr("t9"))
  let se = @dynamic.DynamicOrmEntity::to_session_entity(ent)
  let (_, l) = slice_fixture()
  let s = @session.OrmSession::new(l)
  @session.OrmSession::save(s, se)
  assert_eq(s.ops.length(), 1)
  assert_eq(s.ops[0].kind, @session.SaveOp)
  assert_eq(s.ops[0].entity_name, "User")
  // WI9 缓存可观察位：carrier 占位消费兑现为真实 face 披露（INV-SL3）
  assert_eq(
    WI9_CACHE_CARRIER,
    "WI9 cache delivered: src/cache region/key/read-through/invalidation face (placeholder consumed)",
  )
}

///|
/// C11 WI9 二级缓存读位：region 关（模型位默认关）→ 直接 loader（一级优先/
/// 二级短路）；region 显式开启 → 读穿透回填 + 二次读命中（loader 恰一次）
test "竖切片 C11 WI9 二级缓存消费：开关默认关/显式开启读穿透" {
  let store = @cache.GlobalCacheStore::new()
  let rows : Map[String, Map[String, @vae.Value]] = Map::from_array([
    ("7", Map::from_array([("name", @vae.Value::VStr("n1"))])),
  ])
  let mut calls = 0
  let loader = fn(_key) {
    calls += 1
    rows.get(_key)
  }
  // 默认关：直接 loader（useGlobalCache 双半区默认关）
  let v1 = slice_cached_props(
    store,
    @cache.EntityCacheModelBits::default("User"),
    None,
    None,
    false,
    "7",
    loader,
  )
  assert_eq(calls, 1)
  assert_eq(v1.unwrap().get("name"), Some(@vae.Value::VStr("n1")))
  // 显式开启（store 开关 + 模型位）→ region 读穿透；二次读命中零 loader
  @cache.GlobalCacheStore::enable(store)
  let enabled : @cache.EntityCacheModelBits = {
    entity_name: "User",
    use_global_cache: true,
  }
  let r = @cache.GlobalCacheStore::region_for(store, enabled).unwrap()
  let v2 = @cache.CacheRegion::read_through(
    r,
    @cache.cache_key("7", None, false),
    loader,
  )
  assert_eq(calls, 2)
  assert_eq(v2.unwrap().get("name"), Some(@vae.Value::VStr("n1")))
  let v3 = @cache.CacheRegion::read_through(
    r,
    @cache.cache_key("7", None, false),
    loader,
  )
  assert_eq(calls, 2)
  assert_eq(v3.unwrap().get("name"), Some(@vae.Value::VStr("n1")))
  // flush 后失效位（save/update/delete 同一 evict 路）→ 再读重新穿透
  @cache.flush_evict(r, None, None, "7")
  ignore(
    @cache.CacheRegion::read_through(
      r,
      @cache.cache_key("7", None, false),
      loader,
    ),
  )
  assert_eq(calls, 3)
}

///|
/// C12 WI9 租户键隔离切片：t1 回填值对 t2 不可见（租户前缀复合键）
test "竖切片 C12 WI9 租户键隔离切片" {
  let store = @cache.GlobalCacheStore::new()
  @cache.GlobalCacheStore::enable(store)
  let enabled : @cache.EntityCacheModelBits = {
    entity_name: "User",
    use_global_cache: true,
  }
  ignore(@cache.GlobalCacheStore::region_for(store, enabled))
  let rows_t1 : Map[String, Map[String, @vae.Value]] = Map::from_array([
    ("t1:7", Map::from_array([("name", @vae.Value::VStr("tenant-one"))])),
  ])
  let v1 = slice_cached_props(store, enabled, None, Some("t1"), false, "7", fn(
    _k,
  ) {
    rows_t1.get(_k)
  })
  assert_eq(v1.unwrap().get("name"), Some(@vae.Value::VStr("tenant-one")))
  // t2 同 id：键不同 → 不可见（loader miss）
  let v2 = slice_cached_props(store, enabled, None, Some("t2"), false, "7", fn(
    _k,
  ) {
    None
  })
  assert_eq(v2 is None, true)
}
