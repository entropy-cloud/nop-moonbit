/// nop-dao/session/orm_session：WI2 DELTA ③④⑤⑥——load/get 语义分叉、代理占位、
/// flush 写序与 evict/detach、关系懒加载投影。
///
/// 上游锚（@ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，逐文件）：
/// - `OrmSessionImpl.java`：get→非 proxy 即返（gone→null ~L363）/proxy 走
///   internalLoad，失败 markMissing（L457）→MISSING；load→makeProxy 进 PROXY
///   （~L462/:886-898，identity map 命中即复用）；save 仅 TRANSIENT
///   （L548-551）→SAVING→MANAGED；updateDirectly/internalUpdate/deleteDirectly
///   非 MANAGED 抛 ERR_ORM_UPDATE_ENTITY_NOT_MANAGED（L580/603/645）；
///   internalDelete L1072-1083（deleting 即返/proxy 先装载/transient+saving→
///   DELETED/missing 不动/其余→DELETING）；persisterPostDelete L1264→DELETED；
///   evict/evictAll/clear L331-345。
/// - `CascadeFlusher.java`：execute L81——forEachDirty cascadeEntity →
///   flushBatchLoadQueue → processWaitDeletes → forEachDirty internalFlush →
///   flushChanged；internalFlush L248-254——SAVING→flushSave / DELETING→
///   flushDelete / MANAGED+dirty→flushUpdate；flushChanged L114-135
///   MAX_FLUSH_LOOP_COUNT=10（L36）防死循环。
///
/// 投影边界（闭裁决 (d)(e)）：真实 DB = 宿主注入闭包（`OrmRowLoader`，
/// 延续 WI3 形）；真实 SQL 执行 = 宿主；本面派发序经 `FlushOp` 记录面承载
/// （契约测试断言状态迁移与派发顺序）；级联图展开 = WI3 `cascade.mbt`
/// `CascadeGraph` 注入面（本面 cascade 位仅记 CascadePass 序）；nop-biz CRUD
/// 面（WI3）不进本状态机。
///
/// INV-OS1（load/get 分叉）：`load` 恒返 PROXY 占位（identity map 命中复用，
/// 零 DB 触碰）；`get` 非命中装载——行缺 → markMissing + None（get-miss→null），
/// gone → None，命中 → Managed 实体。
/// INV-OS2（save 门禁）：仅 TRANSIENT 可 save（否则 ESaveNotTransient =
///   nop.err.orm.save-entity-not-transient 投影）→SAVING→SaveOp→MANAGED
///   （persisterPostSave 回调位）。
/// INV-OS3（update/delete 门禁）：`update`/`update_direct`/`delete_direct` 非
///   MANAGED 抛 EUpdateNotManaged（L580/603/645；internalUpdate 位另允许
///   SAVING，逐位对齐）；delete 按 internalDelete 迁移表（INV-OS5）。
/// INV-OS4（flush 写序）：CascadePass（forEachDirty cascadeEntity）→ BatchLoad
///   （flushBatchLoadQueue）→ WaitDelete 位（processWaitDeletes；internalDelete
///   已在 delete()/wait_delete_lazy() 落位）→ forEachDirty internalFlush
///   （SAVING→SaveOp/DELETING→DeleteOp+DELETED/MANAGED+dirty→UpdateOp）按
///   identity map 插入序 → flushChanged（MAX_FLUSH_LOOP_COUNT=10 守卫）。
/// INV-OS5（delete 迁移表）：deleting 即返；proxy 先 internalLoad（状态可变，
///   重读）；TRANSIENT|SAVING→DELETED（无 DeleteOp——无行可删）；MISSING 不动；
///   其余（MANAGED/PROXY 已装载）→DELETING 入 waitDeletes → flush 时 DeleteOp
///   +DELETED（persisterPostDelete）。
/// INV-OS6（assemble）：DELETING/DELETED 跳过（~L399 裁定语义）；未 Managed
///   全量装载→MANAGED；Managed 分支仅补未 inited 属性，`_version` 属性变化
///   抛 EVersionChanged（复用 WI3 INV-CA1 错误面）。
/// INV-OS7（懒加载投影）：to-one 关系访问位 `proxy_for`——identity map 命中
///   即返已装载实体，否则 PROXY 占位（_makeProxy 持久化投影）；占位经 `get`
///   触发真实装载。

///|
/// 宿主 DB 装载闭包（闭裁决 (d)：延续 WI3 注入形；None=行缺）
pub(open) trait OrmRowLoader {
  fn load_row(self : Self, entity_name : String, id : String) -> Array[
    (String, @vae.Value),
  ]? raise Error
}

///|
/// WI2 状态机错误面（additive；上游 OrmErrors 码面投影）
#derive(Eq, Debug)
pub suberror OrmStateError {
  /// nop.err.orm.save-entity-not-transient（OrmSessionImpl L548-551）
  ESaveNotTransient(String, EntityState)
  /// nop.err.orm.dao.update-entity-not-managed（L580/603/645）
  EUpdateNotManaged(String, EntityState)
  /// ERR_ORM_FLUSH_LOOP_COUNT_EXCEED_LIMIT（CascadeFlusher L36/L120）
  EFlushLoopExceeded(Int32)
}

///|
/// 版本属性名（上游 versionPropId 投影位：entity model 声明版本列）
pub const VERSION_PROP : String = "_version"

///|
/// flush 派发操作（写序证据载体；MAX_FLUSH_LOOP_COUNT=10 上游 L36）
#derive(Eq, Debug)
pub(all) enum FlushOpKind {
  CascadePass
  BatchLoad
  SaveOp
  UpdateOp
  DeleteOp
}

///|
#derive(Eq, Debug)
pub(all) struct FlushOp {
  kind : FlushOpKind
  entity_name : String
  id : String
}

///|
/// ORM 会话（上游 OrmSessionImpl + CascadeFlusher 会话侧投影）
pub struct OrmSession {
  loader : &OrmRowLoader
  cache : EntityCache
  ops : Array[FlushOp]
  mut wait_deletes : Array[SessionEntity]
  mut batch_loads : Array[SessionEntity]
  mut changed_during_flush : Array[SessionEntity]
  mut flushed : Array[SessionEntity]
  mut flushing : Bool
  /// post-update 回调位（上游 interceptPostUpdate 投影；flush 窗口内修改其他
  /// 实体 → addChangeDuringFlush → flushChanged 循环）
  mut post_update : (SessionEntity) -> Unit
}

///|
pub fn OrmSession::new(loader : &OrmRowLoader) -> OrmSession {
  {
    loader,
    cache: EntityCache::new(),
    ops: [],
    wait_deletes: [],
    batch_loads: [],
    changed_during_flush: [],
    flushed: [],
    flushing: false,
    post_update: fn(_) {  },
  }
}

///|
/// post-update 回调注册位（flush 窗口内修改其他实体的宿主注入面）
pub fn OrmSession::set_post_update(
  self : OrmSession,
  f : (SessionEntity) -> Unit,
) -> Unit {
  self.post_update = f
}

///|
fn OrmSession::record(
  self : OrmSession,
  kind : FlushOpKind,
  e : SessionEntity,
) -> Unit {
  self.ops.push(FlushOp::{ kind, entity_name: e.entity_name, id: e.id, })
}

///|
/// flush 脏判定（sessionCache.forEachDirty 遍历域：登记脏或 SAVING/DELETING）
fn OrmSession::is_flush_dirty(e : SessionEntity) -> Bool {
  e.dirty || e.state is (Saving | Deleting)
}

///|
/// forEachDirty 遍历序 = identity map 插入序（LinkedHashMap 语义）
fn OrmSession::dirty_entities(self : OrmSession) -> Array[SessionEntity] {
  let out : Array[SessionEntity] = []
  for e in self.cache.entries {
    if OrmSession::is_flush_dirty(e) {
      out.push(e)
    }
  }
  out
}

///|
fn OrmSession::is_already_flushed(self : OrmSession, e : SessionEntity) -> Bool {
  for x in self.flushed {
    if x.entity_name == e.entity_name && x.id == e.id {
      return true
    }
  }
  false
}

///|
/// addChangeDuringFlush 投影（连续重复去重，上游 L70-78）
pub fn OrmSession::mark_change_during_flush(
  self : OrmSession,
  e : SessionEntity,
) -> Unit {
  let n = self.changed_during_flush.length()
  if n > 1 {
    let last = self.changed_during_flush[n - 1]
    if last.entity_name == e.entity_name && last.id == e.id {
      return
    }
  }
  self.changed_during_flush.push(e)
}

///|
/// makeProxy（L886-898）：identity map 命中即复用；未命中建 PROXY 占位并
/// 入 identity map（持久化投影：占位即会话可见面，无 DB 触碰）
pub fn OrmSession::make_proxy(
  self : OrmSession,
  entity_name : String,
  id : String,
) -> SessionEntity {
  match EntityCache::get(self.cache, entity_name, id) {
    Some(e) => e
    None => {
      let e : SessionEntity = {
        entity_name,
        id,
        state: Proxy,
        props: Map([]),
        inited: Map([]),
        dirty: false,
      }
      EntityCache::put(self.cache, e)
      e
    }
  }
}

///|
/// load：恒返 PROXY 占位（~L462 load→makeProxy；INV-OS1）
pub fn OrmSession::load(
  self : OrmSession,
  entity_name : String,
  id : String,
) -> SessionEntity {
  OrmSession::make_proxy(self, entity_name, id)
}

///|
/// to-one 关系访问位懒加载投影（INV-OS7：_makeProxy 持久化投影——命中即已
/// 装载实体，否则 PROXY 占位）
pub fn OrmSession::proxy_for(
  self : OrmSession,
  entity_name : String,
  id : String,
) -> SessionEntity {
  OrmSession::make_proxy(self, entity_name, id)
}

///|
/// internalAssemble（~L399）：DELETING/DELETED 跳过；未 Managed 全量装载→
/// MANAGED；Managed 分支仅补未 inited 属性 + `_version` 冲突投影（INV-OS6）
pub fn SessionEntity::assemble(
  self : SessionEntity,
  values : Array[(String, @vae.Value)],
) -> Unit raise SessionError {
  if self.state is (Deleting | Deleted) {
    return
  }
  if !(self.state is Managed) {
    for pair in values {
      self.props[pair.0] = pair.1
      self.inited[pair.0] = true
    }
    self.state = Managed
  } else {
    for pair in values {
      let inited = self.inited.get(pair.0)
      if !(inited is Some(true)) {
        self.props[pair.0] = pair.1
        self.inited[pair.0] = true
      } else if pair.0 == VERSION_PROP {
        // 乐观锁版本冲突投影（OrmSessionImpl L414-426 → WI3 check_version）
        match (self.props.get(VERSION_PROP), pair.1) {
          (Some(@vae.Value::VInt(old)), @vae.Value::VInt(new)) =>
            check_version(self.entity_name, self.id, old, new)
          _ => ()
        }
      }
    }
  }
}

///|
/// internalLoad：宿主闭包装载——行缺 → markMissing + false（L457）
pub fn OrmSession::internal_load(
  self : OrmSession,
  e : SessionEntity,
) -> Bool raise Error {
  match OrmRowLoader::load_row(self.loader, e.entity_name, e.id) {
    None => {
      e.state = Missing
      false
    }
    Some(values) => {
      e.assemble(values)
      true
    }
  }
}

///|
/// get（~L363）：非 proxy 即返（gone→null）；proxy 装载——失败/装载后 gone →
/// None（get-miss→null 分叉；INV-OS1）
pub fn OrmSession::get(
  self : OrmSession,
  entity_name : String,
  id : String,
) -> SessionEntity? raise Error {
  let e = OrmSession::load(self, entity_name, id)
  if !(e.state is Proxy) {
    if EntityState::is_gone(e.state) {
      return None
    }
    return Some(e)
  }
  let loaded = OrmSession::internal_load(self, e)
  if !loaded {
    return None
  }
  if EntityState::is_gone(e.state) {
    return None
  }
  Some(e)
}

///|
/// internalMarkDirty 投影：属性写 + 脏登记
pub fn SessionEntity::set(
  self : SessionEntity,
  prop : String,
  value : @vae.Value,
) -> Unit {
  self.props[prop] = value
  self.dirty = true
}

///|
/// save（L548-551）：仅 TRANSIENT →SAVING→SaveOp→MANAGED（INV-OS2）
pub fn OrmSession::save(
  self : OrmSession,
  e : SessionEntity,
) -> Unit raise OrmStateError {
  if !(e.state is Transient) {
    raise OrmStateError::ESaveNotTransient(e.entity_name, e.state)
  }
  e.state = Saving
  EntityCache::put(self.cache, e)
  OrmSession::record(self, SaveOp, e)
  e.state = Managed
}

///|
/// internalUpdate（L603 位）：MANAGED|SAVING 门禁；flush 窗口内 → 重放登记
pub fn OrmSession::update(
  self : OrmSession,
  e : SessionEntity,
) -> Unit raise OrmStateError {
  if !(e.state is (Managed | Saving)) {
    raise OrmStateError::EUpdateNotManaged(e.entity_name, e.state)
  }
  if self.flushing && !OrmSession::is_already_flushed(self, e) {
    OrmSession::mark_change_during_flush(self, e)
  }
}

///|
/// updateDirectly（L580 位）：仅 MANAGED；脏 → 立即 flushUpdate
pub fn OrmSession::update_direct(
  self : OrmSession,
  e : SessionEntity,
) -> Unit raise OrmStateError {
  if !(e.state is Managed) {
    raise OrmStateError::EUpdateNotManaged(e.entity_name, e.state)
  }
  ignore(OrmSession::flush_update(self, e))
}

///|
/// deleteDirectly（L645 位）：仅 MANAGED；立即 flushDelete + DELETED
/// （WI13 OA-7：旧 `if e.state is Deleting { return }` 分支为死分支——前置
/// 门禁已拒绝非 MANAGED 态，Managed 与 Deleting 不相交，分支不可达且其
/// 「幂等」语义与上游 deleteDirectly 无对应——机械清除，行为保持）
pub fn OrmSession::delete_direct(
  self : OrmSession,
  e : SessionEntity,
) -> Unit raise OrmStateError {
  if !(e.state is Managed) {
    raise OrmStateError::EUpdateNotManaged(e.entity_name, e.state)
  }
  OrmSession::record(self, DeleteOp, e)
  e.state = Deleted
  e.dirty = false
}

///|
fn OrmSession::flush_update(self : OrmSession, e : SessionEntity) -> Bool {
  if e.state is Managed && e.dirty {
    OrmSession::record(self, UpdateOp, e)
    e.dirty = false
    (self.post_update)(e)
    return true
  }
  false
}

///|
/// internalDelete（L1072-1083）：迁移表见 INV-OS5
pub fn OrmSession::delete(
  self : OrmSession,
  e : SessionEntity,
) -> Unit raise Error {
  if e.state is Deleting {
    return
  }
  if e.state is Proxy {
    ignore(OrmSession::internal_load(self, e))
  }
  if e.state is (Transient | Saving) {
    e.state = Deleted
    return
  }
  if e.state is Missing {
    return
  }
  e.state = Deleting
  self.wait_deletes.push(e)
}

///|
/// cascade waitDelete 入队位（CascadeFlusher cascadeDeleteEntity：未装载 →
/// waitDeletes 入队不递归——装载归 flushBatchLoadQueue 位）
pub fn OrmSession::wait_delete_lazy(
  self : OrmSession,
  e : SessionEntity,
) -> Unit {
  self.batch_loads.push(e)
  self.wait_deletes.push(e)
}

///|
/// internalFlush（L248-254）：SAVING→flushSave / DELETING→flushDelete+DELETED
/// （persisterPostDelete）/ MANAGED+dirty→flushUpdate；返回是否产生动作
fn OrmSession::internal_flush(self : OrmSession, e : SessionEntity) -> Bool {
  match e.state {
    Saving => {
      OrmSession::record(self, SaveOp, e)
      e.state = Managed
      true
    }
    Deleting => {
      OrmSession::record(self, DeleteOp, e)
      e.state = Deleted
      e.dirty = false
      true
    }
    Managed => OrmSession::flush_update(self, e)
    _ => false
  }
}

///|
/// flushChanged（L114-135）：MAX_FLUSH_LOOP_COUNT 守卫（INV-OS4 尾段）
pub fn OrmSession::flush_changed(self : OrmSession) -> Unit raise OrmStateError {
  let mut count = 0
  while self.changed_during_flush.length() > 0 {
    if count > 10 {
      raise OrmStateError::EFlushLoopExceeded(count)
    }
    let changed = self.changed_during_flush
    self.changed_during_flush = []
    for e in changed {
      if !OrmSession::is_already_flushed(self, e) &&
        OrmSession::internal_flush(self, e) {
        self.flushed.push(e)
      }
    }
    count = count + 1
  }
}

///|
/// flush（CascadeFlusher execute L81 写序，INV-OS4）
pub fn OrmSession::flush(self : OrmSession) -> Unit raise Error {
  self.flushed = []
  // 1. forEachDirty cascadeEntity（级联展开=W3 cascade.mbt CascadeGraph 注入面；
  //    本位记录 cascade 遍历序）
  for e in OrmSession::dirty_entities(self) {
    OrmSession::record(self, CascadePass, e)
  }
  // 2. flushBatchLoadQueue（waitDelete 等待装载位）
  for e in self.batch_loads {
    ignore(OrmSession::internal_load(self, e))
    OrmSession::record(self, BatchLoad, e)
  }
  self.batch_loads = []
  // 3. processWaitDeletes（对每个等待删除实体执行 internalDelete 迁移表——
  //    步骤 2 已装载：TRANSIENT|SAVING→DELETED / MISSING 不动 / 其余→DELETING；
  //    DeleteOp 写序由步骤 4 的 internalFlush 承载）
  for e in self.wait_deletes {
    if e.state is (Transient | Saving) {
      e.state = Deleted
    } else if !(e.state is (Missing | Deleted)) {
      e.state = Deleting
    }
  }
  self.wait_deletes = []
  // 4. forEachDirty internalFlush（identity map 插入序）
  self.flushing = true
  for e in OrmSession::dirty_entities(self) {
    if OrmSession::internal_flush(self, e) {
      self.flushed.push(e)
    }
  }
  // 5. flushChanged（MAX_FLUSH_LOOP_COUNT 守卫）
  let res : Result[Unit, Error] = Ok(OrmSession::flush_changed(self)) catch {
    err => Err(err)
  }
  self.flushing = false
  match res {
    Ok(_) => ()
    Err(err) => raise err
  }
}

///|
/// evict（L336）
pub fn OrmSession::evict(self : OrmSession, e : SessionEntity) -> Unit {
  ignore(EntityCache::remove(self.cache, e))
}

///|
/// evictAll（L340）
pub fn OrmSession::evict_all(self : OrmSession, entity_name : String) -> Unit {
  ignore(EntityCache::remove_all(self.cache, entity_name))
}

///|
/// clear（L345）
pub fn OrmSession::clear(self : OrmSession) -> Unit {
  EntityCache::clear(self.cache)
  self.wait_deletes = []
  self.batch_loads = []
}
