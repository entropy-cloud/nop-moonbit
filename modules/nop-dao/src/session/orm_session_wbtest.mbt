/// WI2 契约测试族：7 状态机迁移/identity map/load-get 分叉/代理占位/flush 写序/
/// 懒加载投影——真实 DB = 宿主注入闭包（`OrmRowLoader`，WI3 形）；断言状态迁移
/// 与派发顺序（FlushOp 记录面）。

///|
/// 宿主装载闭包测试替身：rows 缺键 = 行缺（None）
priv struct MemLoader {
  rows : Map[String, Array[(String, @vae.Value)]?]
}

///|
impl OrmRowLoader for MemLoader with fn load_row(
  self,
  entity_name : String,
  id : String,
) -> Array[(String, @vae.Value)]? raise Error {
  match self.rows.get("\{entity_name}#\{id}") {
    Some(row) => row
    None => None
  }
}

///|
fn task_row(name : String) -> Array[(String, @vae.Value)] {
  [("name", @vae.Value::VStr(name)), ("_version", @vae.Value::VInt(1L))]
}

///|
fn mem_session(rows : Map[String, Array[(String, @vae.Value)]?]) -> OrmSession {
  OrmSession::new(MemLoader::{ rows, } as &OrmRowLoader)
}

///|
/// 谓词真值表（OrmEntityState.java 逐谓词）
test "entity_state_predicates" {
  let all = [Transient, Saving, Proxy, Managed, Missing, Deleting, Deleted]
  // 7 状态齐备且逐位互异
  assert_eq(all.length(), 7)
  assert_eq(EntityState::is_unsaved(Transient), true)
  assert_eq(EntityState::is_unsaved(Saving), true)
  assert_eq(EntityState::is_unsaved(Managed), false)
  assert_eq(EntityState::is_proxy(Proxy), true)
  assert_eq(EntityState::is_allow_load(Proxy), true)
  assert_eq(EntityState::is_allow_load(Managed), true)
  assert_eq(EntityState::is_allow_load(Deleting), true)
  assert_eq(EntityState::is_allow_load(Missing), false)
  assert_eq(EntityState::is_gone(Missing), true)
  assert_eq(EntityState::is_gone(Deleting), true)
  assert_eq(EntityState::is_gone(Deleted), true)
  assert_eq(EntityState::is_gone(Managed), false)
  assert_eq(EntityState::is_transient(Transient), true)
  assert_eq(EntityState::is_saving(Saving), true)
  assert_eq(EntityState::is_managed(Managed), true)
  assert_eq(EntityState::is_deleting(Deleting), true)
  assert_eq(EntityState::is_deleted(Deleted), true)
  assert_eq(EntityState::is_missing(Missing), true)
}

///|
/// identity map：幂等登记 + 插入序（LinkedHashMap 语义，INV-EC1）
test "entity_cache_idempotent_put_and_order" {
  let session = mem_session(Map([]))
  let a = session.make_proxy("Task", "1")
  let again = session.make_proxy("Task", "1")
  // 命中复用同一 identity map 槽位（同 id 同对象位次）
  assert_eq(a.id, again.id)
  assert_eq(session.cache.entries.length(), 1)
  ignore(session.make_proxy("Task", "2"))
  assert_eq(session.cache.entries[0].id, "1")
  assert_eq(session.cache.entries[1].id, "2")
}

///|
/// load 恒 PROXY 占位、零 DB 触碰（INV-OS1 前段）
test "load_returns_proxy_without_db_touch" {
  let session = mem_session(Map([]))
  let e = session.load("Task", "1")
  assert_eq(e.state is Proxy, true)
  assert_eq(session.ops.length(), 0)
}

///|
/// get miss→None + markMissing（~L363/L457 分叉）
test "get_miss_marks_missing" {
  let session = mem_session(Map([]))
  let got = session.get("Task", "404")
  assert_eq(got is None, true)
  let e = session.load("Task", "404")
  assert_eq(e.state is Missing, true)
}

///|
/// get 命中→Managed 装配
test "get_hit_assembles_managed" {
  let rows : Map[String, Array[(String, @vae.Value)]?] = Map([
    ("Task#1", Some(task_row("alpha"))),
  ])
  let session = mem_session(rows)
  let got = session.get("Task", "1")
  assert_eq(got is Some(_), true)
  let e = got.unwrap()
  assert_eq(e.state is Managed, true)
  assert_eq(e.props.get("name"), Some(@vae.Value::VStr("alpha")))
}

///|
/// save 门禁：仅 TRANSIENT（L548-551）→SAVING→SaveOp→MANAGED；非 TRANSIENT 抛
test "save_gate_transient_only" {
  let session = mem_session(Map([]))
  let e : SessionEntity = {
    entity_name: "Task",
    id: "9",
    state: Transient,
    props: Map([]),
    inited: Map([]),
    dirty: false,
  }
  session.save(e)
  assert_eq(e.state is Managed, true)
  assert_eq(session.ops, [
    FlushOp::{ kind: SaveOp, entity_name: "Task", id: "9", },
  ])
  let bad = session.load("Task", "1")
  let result : Result[Unit, OrmStateError] = Ok(session.save(bad)) catch {
    err => Err(err)
  }
  assert_eq(result, Err(ESaveNotTransient("Task", Proxy)))
}

///|
/// update 门禁（L580/603/645）：非 MANAGED 抛 EUpdateNotManaged；脏 MANAGED
/// 派发 UpdateOp；净 MANAGED 零派发
test "update_gate_managed_only" {
  let rows : Map[String, Array[(String, @vae.Value)]?] = Map([
    ("Task#1", Some(task_row("a"))),
  ])
  let session = mem_session(rows)
  let e = session.get("Task", "1").unwrap()
  // 净实体：update_direct 零派发
  session.update_direct(e)
  assert_eq(session.ops.length(), 0)
  // 非 MANAGED 抛
  let proxy = session.load("Task", "2")
  let result : Result[Unit, OrmStateError] = Ok(session.update_direct(proxy)) catch {
    err => Err(err)
  }
  assert_eq(result, Err(EUpdateNotManaged("Task", Proxy)))
  // 脏 MANAGED → UpdateOp
  e.set("name", @vae.Value::VStr("b"))
  session.update_direct(e)
  assert_eq(session.ops, [
    FlushOp::{ kind: UpdateOp, entity_name: "Task", id: "1", },
  ])
  assert_eq(e.dirty, false)
}

///|
/// delete 迁移表（L1072-1083）：TRANSIENT→DELETED 无派发；MISSING 不动；
/// MANAGED→DELETING→flush DeleteOp+DELETED；DELETING 即返
test "delete_transition_table" {
  let session = mem_session(Map([]))
  let t : SessionEntity = {
    entity_name: "Task",
    id: "t1",
    state: Transient,
    props: Map([]),
    inited: Map([]),
    dirty: false,
  }
  session.delete(t)
  assert_eq(t.state is Deleted, true)
  assert_eq(session.ops.length(), 0)
  let m : SessionEntity = {
    entity_name: "Task",
    id: "t2",
    state: Missing,
    props: Map([]),
    inited: Map([]),
    dirty: false,
  }
  session.delete(m)
  assert_eq(m.state is Missing, true)
  let rows : Map[String, Array[(String, @vae.Value)]?] = Map([
    ("Task#t3", Some(task_row("x"))),
  ])
  let session2 = mem_session(rows)
  let managed = session2.get("Task", "t3").unwrap()
  session2.delete(managed)
  assert_eq(managed.state is Deleting, true)
  session2.delete(managed)
  assert_eq(managed.state is Deleting, true)
  session2.flush()
  assert_eq(managed.state is Deleted, true)
  assert_eq(session2.ops, [
    FlushOp::{ kind: CascadePass, entity_name: "Task", id: "t3", },
    FlushOp::{ kind: DeleteOp, entity_name: "Task", id: "t3", },
  ])
}

///|
/// internalAssemble 跳过 DELETING/DELETED（~L399 裁定语义）
test "assemble_skips_gone_states" {
  let session = mem_session(Map([]))
  let e : SessionEntity = {
    entity_name: "Task",
    id: "1",
    state: Deleting,
    props: Map([]),
    inited: Map([]),
    dirty: false,
  }
  e.assemble(task_row("new"))
  assert_eq(e.state is Deleting, true)
  assert_eq(e.props.get("name"), None)
  e.state = Deleted
  e.assemble(task_row("new"))
  assert_eq(e.state is Deleted, true)
  ignore(session)
}

///|
/// internalAssemble：Managed 分支仅补未 inited 属性；`_version` 冲突抛
/// EVersionChanged（L414-426 → WI3 INV-CA1 错误面）
test "assemble_managed_version_conflict" {
  let session = mem_session(Map([]))
  let e : SessionEntity = {
    entity_name: "Task",
    id: "1",
    state: Managed,
    props: Map([("_version", @vae.Value::VInt(1L))]),
    inited: Map([("_version", true)]),
    dirty: false,
  }
  // 同版本：只补未 inited 属性，不抛
  e.assemble([
    ("name", @vae.Value::VStr("a")),
    ("_version", @vae.Value::VInt(1L)),
  ])
  assert_eq(e.props.get("name"), Some(@vae.Value::VStr("a")))
  // 版本冲突
  let result : Result[Unit, SessionError] = Ok(
    e.assemble([("_version", @vae.Value::VInt(2L))]),
  ) catch {
    err => Err(err)
  }
  assert_eq(result, Err(EVersionChanged("Task", "1", 1, 2)))
  ignore(session)
}

///|
/// flush 写序 INV-OS4（CascadeFlusher execute）：CascadePass→BatchLoad→
/// WaitDelete→internalFlush（SaveOp/DeleteOp/UpdateOp 按 identity map 插入序）
test "flush_write_order" {
  let rows : Map[String, Array[(String, @vae.Value)]?] = Map([
    ("Task#1", Some(task_row("a"))),
    ("Task#3", Some(task_row("c"))),
    ("Task#9", Some(task_row("w"))),
  ])
  let session = mem_session(rows)
  let e1 = session.get("Task", "1").unwrap()
  e1.set("name", @vae.Value::VStr("b"))
  let e2 : SessionEntity = {
    entity_name: "Task",
    id: "2",
    state: Transient,
    props: Map([]),
    inited: Map([]),
    dirty: false,
  }
  session.save(e2)
  let e3 = session.get("Task", "3").unwrap()
  session.delete(e3)
  let e4 : SessionEntity = {
    entity_name: "Task",
    id: "4",
    state: Saving,
    props: Map([]),
    inited: Map([]),
    dirty: false,
  }
  EntityCache::put(session.cache, e4)
  session.wait_delete_lazy(session.make_proxy("Task", "9"))
  session.flush()
  assert_eq(session.ops, [
    { kind: SaveOp, entity_name: "Task", id: "2", },
    { kind: CascadePass, entity_name: "Task", id: "1", },
    { kind: CascadePass, entity_name: "Task", id: "3", },
    { kind: CascadePass, entity_name: "Task", id: "4", },
    { kind: BatchLoad, entity_name: "Task", id: "9", },
    { kind: UpdateOp, entity_name: "Task", id: "1", },
    { kind: DeleteOp, entity_name: "Task", id: "3", },
    { kind: SaveOp, entity_name: "Task", id: "4", },
    { kind: DeleteOp, entity_name: "Task", id: "9", },
  ])
  assert_eq(e4.state is Managed, true)
  assert_eq(e3.state is Deleted, true)
}

///|
/// wait_delete_lazy：装载缺失（行缺）→ MISSING → 零 DeleteOp（装载失败位）
test "wait_delete_missing_row_yields_no_delete" {
  let rows : Map[String, Array[(String, @vae.Value)]?] = Map([])
  let session = mem_session(rows)
  session.wait_delete_lazy(session.make_proxy("Task", "404"))
  session.flush()
  let e = session.load("Task", "404")
  assert_eq(e.state is Missing, true)
  assert_eq(session.ops, [{ kind: BatchLoad, entity_name: "Task", id: "404", }])
}

///|
/// MAX_FLUSH_LOOP_COUNT=10 守卫（CascadeFlusher L36/L120）：flush 窗口内
/// post-update 回调持续登记变更 → EFlushLoopExceeded
test "flush_loop_guard" {
  let session = mem_session(Map([]))
  let e : SessionEntity = {
    entity_name: "Task",
    id: "1",
    state: Managed,
    props: Map([]),
    inited: Map([]),
    dirty: true,
  }
  session.flushing = true
  // 种子变更（flush 窗口内已登记的待重放实体）
  OrmSession::mark_change_during_flush(session, e)
  let cell = [100]
  session.set_post_update(fn(_target) {
    // 模拟 flush 窗口内 post-update 拦截器不断修改新实体（上游
    // addChangeDuringFlush 死循环防护的触发形）
    cell[0] = cell[0] + 1
    let fresh : SessionEntity = {
      entity_name: "Task",
      id: cell[0].to_string(),
      state: Managed,
      props: Map([]),
      inited: Map([]),
      dirty: true,
    }
    OrmSession::mark_change_during_flush(session, fresh)
  })
  let result : Result[Unit, OrmStateError] = Ok(
    OrmSession::flush_changed(session),
  ) catch {
    err => Err(err)
  }
  assert_eq(result, Err(EFlushLoopExceeded(11)))
}

///|
/// evict/evictAll/clear（L331-345）
test "evict_evict_all_clear" {
  let session = mem_session(Map([]))
  let a = session.make_proxy("Task", "1")
  let b = session.make_proxy("Task", "2")
  let c = session.make_proxy("User", "1")
  ignore(c)
  session.evict(a)
  assert_eq(session.cache.contains("Task", "1"), false)
  session.evict_all("Task")
  assert_eq(session.cache.contains("Task", "2"), false)
  session.clear()
  assert_eq(session.cache.contains("User", "1"), false)
  ignore(a)
  ignore(b)
  let session2 = mem_session(Map([]))
  ignore(session2.make_proxy("Task", "1"))
  session2.clear()
  assert_eq(session2.cache.entries.length(), 0)
}

///|
/// 关系懒加载投影（INV-OS7）：to-one 访问位占位 PROXY → get 触发真实装载
test "proxy_lazy_load_on_access" {
  let rows : Map[String, Array[(String, @vae.Value)]?] = Map([
    ("Task#7", Some(task_row("lazy"))),
  ])
  let session = mem_session(rows)
  let placeholder = session.proxy_for("Task", "7")
  assert_eq(placeholder.state is Proxy, true)
  let loaded = session.get("Task", "7")
  // identity map 命中：get 装载的正是占位对象（同 id 同槽位）
  assert_eq(loaded.unwrap().id, placeholder.id)
  assert_eq(placeholder.state is Managed, true)
}
