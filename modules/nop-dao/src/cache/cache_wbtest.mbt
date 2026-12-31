/// WI9 契约测试族（五族 + 边界登记 + 占位消费；runId morm9-exec-1）：
/// ① region/键形态（entityName region + idString/租户前缀复合键 +
/// isGlobalUniqueId 免前缀 + useGlobalCache 双半区默认关）；② 读写穿透与命中
/// （读穿透回填版本化值 + loader 恰一次 + 写穿透 put 投影 + 一级命中优先）；
/// ③ 失效 + 事件投影（save/update/delete evict + 事务聚合 listener
/// COMMIT 派发/ROLLBACK 仅清理 + GenerationFence 迟到回填 CAS 必败）；
/// ④ 租户键隔离 + 逻辑删除失效交互（跨租户不可见 + delVersion 推进旧值不可
/// 命中）；⑤ 批量一致性（批量逐键 evict + updateByQuery/deleteByQuery region
/// 级聚合失效）；边界登记表 + 墓碑移除投影披露。

///|
fn props_of(pairs : Array[(String, @vae.Value)]) -> Map[String, @vae.Value] {
  let m : Map[String, @vae.Value] = Map([])
  for p in pairs {
    m[p.0] = p.1
  }
  m
}

///|
fn loader_from(
  rows : Map[String, Map[String, @vae.Value]]?,
) -> (String) -> Map[String, @vae.Value]? {
  fn(key) {
    match rows {
      None => None
      Some(r) => r.get(key)
    }
  }
}

///|
/// 族①：region 按 entityName 命名 + 键形态三支（idString / 租户前缀复合键 /
/// isGlobalUniqueId 免前缀；getCacheKey L649-668 + TenantOrmSessionEntityCache
/// globalUniqueId 回退 sharedCache 同源）
test "cache_region_named_by_entity_name_and_key_forms" {
  let store = GlobalCacheStore::new()
  let r1 = GlobalCacheStore::region(store, "User")
  let r2 = GlobalCacheStore::region(store, "Task")
  assert_eq(r1.entity_name, "User")
  assert_eq(r2.entity_name, "Task")
  // 同 entityName 惰性建复用同 region（同名回取 entity_name 一致）
  assert_eq(GlobalCacheStore::region(store, "User").entity_name, "User")
  // 键形态：无租户 = 裸 idString
  assert_eq(cache_key("7", None, false), "7")
  // 租户位复合键：tenantId + ":" + idString
  assert_eq(cache_key("7", Some("t1"), false), "t1:7")
  // 空租户回退裸 idString
  assert_eq(cache_key("7", Some(""), false), "7")
  // isGlobalUniqueId 免前缀（prefix-free）
  assert_eq(cache_key("7", Some("t1"), true), "7")
}

///|
/// 族①：useGlobalCache 双半区默认关（模型位默认 false + store 开关默认
/// false）——region_for None = 二级缓存不生效；显式开启两半区后才生效
/// （EntityPersisterImpl init L78 投影）
test "use_global_cache_bit_default_off_explicit_enable" {
  let store = GlobalCacheStore::new()
  // 模型位默认关（默认模型位 face；OrmEntityModel 封闭清单零触碰——probe 披露）
  assert_eq(EntityCacheModelBits::default("User").use_global_cache, false)
  // 双半区默认关：region_for None
  assert_eq(
    GlobalCacheStore::region_for(store, EntityCacheModelBits::default("User"))
    is None,
    true,
  )
  // 仅开 store 半区，模型位仍关 → None
  GlobalCacheStore::enable(store)
  assert_eq(
    GlobalCacheStore::region_for(store, EntityCacheModelBits::default("User"))
    is None,
    true,
  )
  // 显式启用模型位 → 生效（显式 enable；默认关，显式启用形）
  let enabled : EntityCacheModelBits = {
    entity_name: "User",
    use_global_cache: true,
  }
  match GlobalCacheStore::region_for(store, enabled) {
    Some(r) => assert_eq(r.entity_name, "User")
    None => fail("expected region after explicit enable")
  }
}

///|
/// 族②：读穿透——miss → loader 恰一次 → 回填版本化值（VMap 携带 _gen）→
/// 二次读命中不再触 loader；loader None 不写入（null-not-write）
test "read_through_backfills_versioned_value_loader_once" {
  let r = CacheRegion::new("User")
  let rows : Map[String, Map[String, @vae.Value]] = Map([
    ("7", props_of([("name", @vae.Value::VStr("n1"))])),
  ])
  let mut calls = 0
  let loader = fn(key) {
    calls += 1
    loader_from(Some(rows))(key)
  }
  let p1 = CacheRegion::read_through(r, "7", loader)
  assert_eq(calls, 1)
  match p1 {
    Some(m) => assert_eq(m.get("name"), Some(@vae.Value::VStr("n1")))
    None => fail("expected props after read-through")
  }
  // 回填值为版本化封装（_gen 载荷位）
  match @ccon.Cache::get(r.cache, "7") {
    Some(@vae.Value::VMap(m)) =>
      assert_eq(m.get(GEN_PROP), Some(@vae.Value::VInt(0L)))
    _ => fail("expected versioned VMap backfill")
  }
  // 二次读：命中，loader 不再执行
  let p2 = CacheRegion::read_through(r, "7", loader)
  assert_eq(calls, 1)
  match p2 {
    Some(m) => assert_eq(m.get("name"), Some(@vae.Value::VStr("n1")))
    None => fail("expected hit on second read")
  }
  // loader None：不写入
  assert_eq(CacheRegion::read_through(r, "8", loader_from(None)), None)
  match CacheRegion::cached_props(r, "8") {
    None => ()
    Some(_) => fail("null-not-write violated")
  }
}

///|
/// 族②：写穿透 put 投影（flush 后 put 位）+ missing 位 invalidate+移除
/// （updateGlobalCache L555-561 双分支投影）
test "write_through_put_and_missing_branch" {
  let r = CacheRegion::new("User")
  CacheRegion::write_through(
    r,
    "7",
    props_of([("name", @vae.Value::VStr("n1"))]),
  )
  match CacheRegion::cached_props(r, "7") {
    Some(m) => assert_eq(m.get("name"), Some(@vae.Value::VStr("n1")))
    None => fail("expected write-through value")
  }
  assert_eq(r.puts, 1)
  // missing 位：invalidate + 移除（墓碑 → unwrap None = miss）
  CacheRegion::write_through_missing(r, "7")
  assert_eq(CacheRegion::cached_props(r, "7") is None, true)
}

///|
/// 族②：一级命中优先（INV-C2-5）——session identity map 命中即返，region 与
/// loader 均不触碰；region 关（None）直接 loader（useGlobalCache=false 短路）
test "first_level_cache_hit_priority" {
  let r = CacheRegion::new("User")
  let session_hit = props_of([("name", @vae.Value::VStr("session-side"))])
  let mut loader_calls = 0
  let loader = fn(_key) {
    loader_calls += 1
    None
  }
  // 一级命中：region 未命中也不触 loader（identity map 命中复用）
  let out = resolve_props(Some(session_hit), Some(r), "7", loader)
  assert_eq(loader_calls, 0)
  match out {
    Some(m) => assert_eq(m.get("name"), Some(@vae.Value::VStr("session-side")))
    None => fail("expected session hit")
  }
  assert_eq(r.puts, 0)
  // 一级未命中 + region 生效：读穿透触 loader（None 装载不写入）
  assert_eq(resolve_props(None, Some(r), "7", loader) is None, true)
  assert_eq(loader_calls, 1)
  // 一级未命中 + region 关：直接 loader
  let mut direct_calls = 0
  let direct = fn(_key) {
    direct_calls += 1
    Some(props_of([("name", @vae.Value::VStr("db"))]))
  }
  match resolve_props(None, None, "7", direct) {
    Some(m) => assert_eq(m.get("name"), Some(@vae.Value::VStr("db")))
    None => fail("expected direct loader")
  }
  assert_eq(direct_calls, 1)
}

///|
/// 族③：GenerationFence 世代位 + 迟到回填 CAS 必败（GenerationFence.java
/// 唯一回填公式 readGen == fenceGen；evict 点推进使旧 readGen CAS 必败）
test "generation_fence_late_backfill_cas_must_fail" {
  let r = CacheRegion::new("User")
  // 快照 = 初始世代 0
  let read_gen = CacheRegion::snapshot(r, "7")
  assert_eq(read_gen, 0L)
  // evict 点：fence 推进（记失效世代）
  CacheRegion::evict(r, "7")
  assert_eq(CacheRegion::snapshot(r, "7"), 1L)
  // 迟到回填（持有旧 readGen）：CAS 必败，不写入
  assert_eq(CacheRegion::try_acquire_repair(r, "7", read_gen), false)
  assert_eq(r.repairs_dropped, 0)
  // 读穿透路径的迟到回填同样放弃：loader 装载窗口内他方 evict（fence 0→1）
  // → 回填 CAS（readGen=0）必败，loader 结果被丢弃（repairs_dropped 计数）
  let r2 = CacheRegion::new("User")
  let rows : Map[String, Map[String, @vae.Value]] = Map([
    ("7", props_of([("name", @vae.Value::VStr("racer"))])),
  ])
  let loader_racing = fn(key) {
    CacheRegion::evict(r2, key)
    rows.get(key)
  }
  assert_eq(CacheRegion::read_through(r2, "7", loader_racing) is None, true)
  assert_eq(r2.repairs_dropped, 1)
  match CacheRegion::cached_props(r2, "7") {
    None => ()
    Some(_) => fail("stale backfill must not land")
  }
  // 胜者路径：快照与当前世代相等 → CAS 胜 → 回填落地
  let fresh_gen = CacheRegion::snapshot(r, "7")
  assert_eq(CacheRegion::try_acquire_repair(r, "7", fresh_gen), true)
  assert_eq(CacheRegion::snapshot(r, "7"), fresh_gen + 1L)
}

///|
/// 族③：save/update/delete flush 路径 evict（flush_evict 装配）——evict 后
/// 旧值不可命中 + fence 推进（evictGlobalCache L600-605 投影）
test "save_update_delete_flush_path_evict" {
  let r = CacheRegion::new("User")
  CacheRegion::write_through(
    r,
    "7",
    props_of([("name", @vae.Value::VStr("n1"))]),
  )
  // 非事务 flush evict：save/update/delete 共用同一失效路
  flush_evict(r, None, None, "7")
  assert_eq(CacheRegion::cached_props(r, "7") is None, true)
  assert_eq(r.evicts, 1)
  assert_eq(CacheRegion::snapshot(r, "7"), 1L)
  // 事务位 flush evict：fence 立即推进，移除延至 commit（listener 面测）
  let l = TxnEvictListener::new()
  flush_evict(r, Some(l), Some("txn-1"), "7")
  assert_eq(CacheRegion::snapshot(r, "7"), 2L)
}

///|
/// 族③：事务级聚合 evict listener——COMMIT 派发移除；ROLLBACK 仅清理不失效；
/// close 放弃路径同步清理（pendingTxnEvictKeys L592-640 投影，裁定 10 形态）
test "txn_aggregate_evict_listener_commit_dispatch_rollback_clean_only" {
  let r = CacheRegion::new("User")
  let l = TxnEvictListener::new()
  CacheRegion::write_through(
    r,
    "7",
    props_of([("name", @vae.Value::VStr("n1"))]),
  )
  CacheRegion::write_through(
    r,
    "8",
    props_of([("name", @vae.Value::VStr("n2"))]),
  )
  // 事务内两次 evict：集聚不立即移除
  TxnEvictListener::evict_in_txn(l, r, "txn-1", "7")
  TxnEvictListener::evict_in_txn(l, r, "txn-1", "8")
  // fence 已在 evict 点推进，但墓碑未置——旧值在 commit 前仍可读（未提交不失效）
  match CacheRegion::cached_props(r, "7") {
    Some(_) => ()
    None => fail("pre-commit value must remain readable")
  }
  // COMMIT：集聚 key 逐个派发移除 + 集聚状态清理
  let dispatched : Array[String] = []
  let n = TxnEvictListener::after_commit(l, "txn-1", fn(k) {
    dispatched.push(k)
    // 派发位 = 移除投影（evictGlobalCache onAfterCommit 逐 key removeAsync）
    CacheRegion::evict(r, k)
  })
  assert_eq(n, 2)
  assert_eq(dispatched, ["7", "8"])
  assert_eq(CacheRegion::cached_props(r, "7") is None, true)
  assert_eq(CacheRegion::cached_props(r, "8") is None, true)
  // ROLLBACK：仅清理集聚状态，零失效派发（未提交不失效——新值仍可读）
  CacheRegion::write_through(
    r,
    "9",
    props_of([("name", @vae.Value::VStr("n9"))]),
  )
  TxnEvictListener::evict_in_txn(l, r, "txn-2", "9")
  assert_eq(TxnEvictListener::after_rollback(l, "txn-2"), 1)
  let mut rolled_dispatch = 0
  ignore(
    TxnEvictListener::after_commit(l, "txn-2", fn(_k) { rolled_dispatch += 1 }),
  )
  assert_eq(rolled_dispatch, 0)
  match CacheRegion::cached_props(r, "9") {
    Some(_) => ()
    None => fail("rollback must not invalidate")
  }
  // close 放弃路径：同步清理（与 ROLLBACK 语义一致）
  TxnEvictListener::evict_in_txn(l, r, "txn-3", "8")
  assert_eq(TxnEvictListener::on_close(l, "txn-3"), 1)
}

///|
/// 族④：租户前缀键隔离——跨租户互不可见（t1:7 与 t2:7 为不同键位）
test "tenant_prefix_key_isolation_cross_tenant_invisible" {
  let r = CacheRegion::new("User")
  // t1 装载回填
  let rows_t1 : Map[String, Map[String, @vae.Value]] = Map([
    ("t1:7", props_of([("name", @vae.Value::VStr("tenant-one"))])),
  ])
  let v1 = CacheRegion::read_through(
    r,
    cache_key("7", Some("t1"), false),
    loader_from(Some(rows_t1)),
  )
  match v1 {
    Some(m) => assert_eq(m.get("name"), Some(@vae.Value::VStr("tenant-one")))
    None => fail("expected t1 hit")
  }
  // t2 同 id 读：键不同 → miss → loader（t2 视角无行）→ None（不可见）
  let mut t2_loader_calls = 0
  let loader_t2 = fn(_key) {
    t2_loader_calls += 1
    None
  }
  assert_eq(
    CacheRegion::read_through(r, cache_key("7", Some("t2"), false), loader_t2)
    is None,
    true,
  )
  assert_eq(t2_loader_calls, 1)
  // t1 值仍在原键位，未被 t2 读污染
  match CacheRegion::cached_props(r, "t1:7") {
    Some(m) => assert_eq(m.get("name"), Some(@vae.Value::VStr("tenant-one")))
    None => fail("t1 value must persist")
  }
}

///|
/// 族④：逻辑删除失效交互（INV-C2-8）——删除转 UPDATE 走同一失效路：
/// on_delete_convert → flush_evict → delVersion 推进后旧值不可命中（旧世代
/// 迟到回填 CAS 必败）
test "logical_delete_same_invalidation_path_del_version_advance" {
  let base = @mdl.OrmEntityModel::new("User", "t_user")
  let model = {
    ..base,
    use_logical_delete: true,
    delete_flag_prop: "deleted",
    delete_version_prop: "del_version",
  }
  let r = CacheRegion::new("User")
  // 旧值在缓存
  CacheRegion::write_through(
    r,
    "7",
    props_of([
      ("name", @vae.Value::VStr("n1")),
      ("deleted", @vae.Value::VInt(0)),
      ("del_version", @vae.Value::VInt(0L)),
    ]),
  )
  let read_gen = CacheRegion::snapshot(r, "7")
  // 逻辑删除转 UPDATE（WI5 面）+ 同一 flush evict 路
  let e : @session.SessionEntity = {
    entity_name: "User",
    id: "7",
    state: Managed,
    props: props_of([
      ("deleted", @vae.Value::VInt(0)),
      ("del_version", @vae.Value::VInt(0L)),
    ]),
    inited: Map([]),
    dirty: false,
  }
  let gen : @ldel.MockDeleteVersions = @ldel.MockDeleteVersions::new()
  let converted = logical_delete_evict(
    r,
    None,
    None,
    model,
    e,
    gen as &@ldel.DeleteVersionGenerator,
  )
  assert_eq(converted, true)
  // 旧值不可命中（墓碑）+ fence 推进（旧 readGen 迟到回填必败）
  assert_eq(CacheRegion::cached_props(r, "7") is None, true)
  assert_eq(CacheRegion::try_acquire_repair(r, "7", read_gen), false)
  // 删除写集携带推进后的 delVersion（同一 UPDATE 失效路的写面证据）
  let plan = @ldel.on_delete_convert(
    model,
    e,
    gen as &@ldel.DeleteVersionGenerator,
  )
  assert_eq(plan.logical, true)
  assert_eq(plan.writes.length(), 2)
}

///|
/// 族⑤：批量一致性——批量 save/update/delete 逐键聚合 evict；
/// updateByQuery/deleteByQuery 位 region 级聚合失效（INV-C2-7）
test "batch_and_query_level_aggregate_invalidation" {
  let r = CacheRegion::new("User")
  CacheRegion::write_through(
    r,
    "1",
    props_of([("name", @vae.Value::VStr("a"))]),
  )
  CacheRegion::write_through(
    r,
    "2",
    props_of([("name", @vae.Value::VStr("b"))]),
  )
  CacheRegion::write_through(
    r,
    "3",
    props_of([("name", @vae.Value::VStr("c"))]),
  )
  // 批量逐键 evict（batchExecuteAsync 位投影）
  assert_eq(CacheRegion::batch_evict(r, ["1", "2"]), 2)
  assert_eq(CacheRegion::cached_props(r, "1") is None, true)
  assert_eq(CacheRegion::cached_props(r, "2") is None, true)
  match CacheRegion::cached_props(r, "3") {
    Some(_) => ()
    None => fail("key 3 not in batch, must remain")
  }
  // 事务内批量：listener 聚合集聚 + commit 派发
  let l = TxnEvictListener::new()
  ignore(TxnEvictListener::evict_in_txn(l, r, "txn-b", "3"))
  let mut dispatched = 0
  ignore(TxnEvictListener::after_commit(l, "txn-b", fn(_k) { dispatched += 1 }))
  assert_eq(dispatched, 1)
  // updateByQuery/deleteByQuery 位：region 级聚合失效（全键墓碑）
  CacheRegion::write_through(
    r,
    "4",
    props_of([("name", @vae.Value::VStr("d"))]),
  )
  assert_eq(CacheRegion::invalidate_all(r) >= 1, true)
  assert_eq(CacheRegion::cached_props(r, "4") is None, true)
}

///|
/// 边界登记表（裁定 11）：宿主分布式缓存边界显式登记行——声明不实现
/// OA-6 独立期望断言（WI13）：登记声明之外加行为面反向探针——墓碑移除后
/// 键真实不可命中（cached_props None + fence 世代推进），与登记行声明的
/// 「移除位 = 世代推进 + 墓碑投影」互相印证（非自证：探针走缓存行为面而非
/// 复读登记表）。落选路径披露注记：独立字面断言路径（对 face 声明文本做
/// verbatim 子串断言）被放弃——其仍复读同源字符串，自证性与原测试同构。
test "host_boundary_registry_declared_not_implemented" {
  let rows = host_boundary_registry()
  assert_eq(rows.length(), 4)
  for row in rows {
    assert_eq(row.declared_not_implemented, true)
  }
  let mut has_broadcast = false
  for row in rows {
    if row.capability == "distributed-invalidation-broadcast" {
      has_broadcast = true
    }
  }
  assert_eq(has_broadcast, true)
  // 独立期望断言（反向探针）：真实移除位行为与登记声明互证
  let store = GlobalCacheStore::new()
  GlobalCacheStore::enable(store)
  let enabled : EntityCacheModelBits = {
    entity_name: "Order",
    use_global_cache: true,
  }
  match GlobalCacheStore::region_for(store, enabled) {
    Some(r) => {
      CacheRegion::write_through(
        r,
        "9",
        props_of([("name", @vae.Value::VStr("v"))]),
      )
      assert_eq(CacheRegion::cached_props(r, "9") is Some(_), true)
      // 墓碑移除：键真实不可命中（零 remove 面契约下的移除投影）
      CacheRegion::evict(r, "9")
      assert_eq(CacheRegion::cached_props(r, "9") is None, true)
      // 墓碑后再写穿透可恢复（世代推进不阻塞新值）
      CacheRegion::write_through(
        r,
        "9",
        props_of([("name", @vae.Value::VStr("v2"))]),
      )
      match CacheRegion::cached_props(r, "9") {
        Some(m) => assert_eq(m.get("name"), Some(@vae.Value::VStr("v2")))
        None => fail("tombstone must not block fresh write-through")
      }
    }
    None => fail("region expected after explicit enable")
  }
}

///|
/// 版本化值兼容解包（VersionedCacheValue.unwrap 投影）：版本化封装与历史裸
/// VMap 均还原；非 VMap 形 = None
test "versioned_cache_value_wrap_unwrap_compat" {
  let props = props_of([("name", @vae.Value::VStr("n1"))])
  let wrapped = versioned_wrap(5L, props)
  match versioned_unwrap(wrapped) {
    Some(m) => {
      assert_eq(m.get("name"), Some(@vae.Value::VStr("n1")))
      // 世代载荷不外泄（GEN_PROP 剥离）
      assert_eq(m.get(GEN_PROP) is None, true)
    }
    None => fail("expected unwrap")
  }
  // 历史裸 VMap 兼容
  match versioned_unwrap(@vae.Value::VMap(props)) {
    Some(m) => assert_eq(m.get("name"), Some(@vae.Value::VStr("n1")))
    None => fail("bare VMap must unwrap")
  }
  // 非 VMap 形
  assert_eq(versioned_unwrap(@vae.Value::VStr("x")) is None, true)
}
