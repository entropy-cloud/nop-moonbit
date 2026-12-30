/// nop-dao/cache：WI9 DELTA——实体二级缓存 region/键形态、读写穿透、失效与
/// 事件投影、租户/逻辑删除交互、批量一致性、宿主分布式缓存边界登记。
///
/// 上游锚（@ pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，逐文件实读）：
/// - `persister/EntityPersisterImpl.java`：L78 init——`useGlobalCache =
///   entityModel.isUseGlobalCache() && CFG_ENTITY_GLOBAL_CACHE_ENABLED`（模型位
///   默认关 + 显式开关双半区）；L95 region by entityName（`env.getGlobalCache(
///   entityModel.getName())`）；L543 loadFromGlobalCache 读穿透（unwrap→
///   internalAssemble 全属性）；L555 updateGlobalCache 写穿透（missing→
///   invalidate+removeAsync，否则 putAsync）；L573 repairGlobalCache 世代围栏
///   回填（tryAcquireRepair CAS 胜者才 put）；L600 evictGlobalCache（evict 点
///   fence.invalidate 即推进世代 + 事务聚合 listener）；L592-640
///   pendingTxnEvictKeys 事务级聚合 evict listener（onAfterCommit 派发移除/
///   onAfterCompletion+onClose 仅清理，ROLLBACK 不失效）；L649 getCacheKey——
///   useTenantCache 时 `tenantId + ":" + id`，非租户位 = orm_idString()。
/// - `persister/GenerationFence.java`：唯一回填公式 readGen == fenceGen 才
///   回填（CAS readGen→readGen+1）；evict 点 incrementAndGet 记失效世代——
///   迟到回填 CAS 必败。
/// - `persister/VersionedCacheValue.java`：wrap(gen, values)/unwrap 兼容解包
///   （版本化封装值与历史裸值均还原）。
/// - `persister/CollectionPersisterImpl.java` L315：关联集合经 owner
///   getCacheKey 走同一 region 键面（useTenantCache 前缀一致性注释）。
/// - `factory/SessionFactoryImpl.java` L76 getGlobalCache(referenceName)（
///   region 按 referenceName=entityName 命名）+ L381 clearGlobalCacheFor。
/// - `impl/OrmTemplateImpl.java`：evictAll(entityName) 会话级批量失效位。
/// - `session/TenantOrmSessionEntityCache.java`：isGlobalUniqueId 实体回退
///   sharedCache（免租户分桶）——键面 isGlobalUniqueId 免前缀同源。
///
/// wire 消费：`modules/nop-cache` `contract.Cache` trait（[String, Value] 单态
/// 实例，local LruCache 承载）——零 nop-cache 本体改动（裁定 2，依赖无环经
/// moon check 实证）。**契约消费降级披露**：`Cache` trait 无 remove 面，
/// 上游 `globalCache.removeAsync` 的移除位在本面投影为「世代推进 + 墓碑置空
/// （VNull → unwrap 即 miss）」；真实 removeAsync/失效广播 = 宿主分布式缓存
/// 边界（裁定 11，边界登记表 `host_boundary_registry`）。
///
/// INV-C2 族：
/// - INV-C2-1（键形态）：`isGlobalUniqueId` 免前缀（prefix-free）；租户位
///   `tenantId + ":" + idString` 复合键（跨租户互不可见）；无租户 = 裸
///   idString。
/// - INV-C2-2（模型位）：二级缓存仅当 `store.enabled && model.use_global_cache`
///   才生效（双半区，默认关，显式开启）。
/// - INV-C2-3（读穿透）：miss → loader → fence 快照 CAS 胜者才回填版本化值；
///   loader None 不写入；evict 后迟到回填 CAS 必败（repairs_dropped 计数）。
/// - INV-C2-4（写穿透）：flush 后 put 投影（put 位记 puts）；missing 位 =
///   invalidate + 移除（墓碑）。
/// - INV-C2-5（一级命中优先）：session identity map 命中即返——region 与
///   loader 均不触碰；region 关（None）直接 loader。
/// - INV-C2-6（失效 + 事件投影，裁定 10 形态）：save/update/delete flush 路径
///   evict（evict 点 fence 立即推进）；事务位聚合集聚 pendingTxnEvictKeys——
///   afterCommit 派发移除，afterRollback/onClose 仅清理不失效；零 event bus
///   （上游实探零命中，裁定 10）。
/// - INV-C2-7（批量一致性）：批量 save/update/delete → 逐键聚合 evict；
///   updateByQuery/deleteByQuery 位 → region 级聚合失效（全键墓碑 + 全键
///   世代推进）。
/// - INV-C2-8（逻辑删除交互）：删除转 UPDATE（WI5 on_delete_convert）走同一
///   flush evict 路径——delVersion 推进 + evict 后旧值不可命中。

///|
/// 模型位投影面（`isUseGlobalCache()` 模型半区投影，INV-C2-2）。**probe 裁定
/// 披露**：MoonBit 面 `OrmEntityModel` 封闭清单零触碰——实探加字段破坏
/// `pub(all)` 全字段字面量构造位（nop-biz 全字段字面量即破，非 additive），
/// 故模型位以显式输入面承载（默认关，调用面显式启用）；上游 init L78
/// `entityModel.isUseGlobalCache()` 的读取位经 `region_for` 双半区判定保真。
pub(all) struct EntityCacheModelBits {
  /// 实体名（region 命名域：entityName，SessionFactoryImpl L76 投影）
  entity_name : String
  /// useGlobalCache 模型位（默认 false = 关，显式启用）
  use_global_cache : Bool
}

///|
/// 默认模型位（默认关；实体名落位）
pub fn EntityCacheModelBits::default(
  entity_name : String,
) -> EntityCacheModelBits {
  { entity_name, use_global_cache: false, }
}

///|
/// 版本化值世代属性名（VersionedCacheValue.gen 载荷位投影：VMap 内保留键）
pub const GEN_PROP : String = "_gen"

///|
/// 版本化封装（VersionedCacheValue.wrap 投影：gen + 全属性 VMap 单值承载）
pub fn versioned_wrap(
  gen : Int64,
  props : Map[String, @vae.Value],
) -> @vae.Value {
  let m : Map[String, @vae.Value] = Map([])
  m[GEN_PROP] = @vae.Value::VInt(gen)
  for k, v in props {
    m[k] = v
  }
  @vae.Value::VMap(m)
}

///|
/// 兼容解包（VersionedCacheValue.unwrap 投影：版本化封装与历史裸 VMap 均
/// 还原为属性表；非 VMap 形 = None 不命中）
pub fn versioned_unwrap(v : @vae.Value) -> Map[String, @vae.Value]? {
  match v {
    @vae.Value::VMap(m) => {
      let out : Map[String, @vae.Value] = Map([])
      for k, val in m {
        if k != GEN_PROP {
          out[k] = val
        }
      }
      Some(out)
    }
    _ => None
  }
}

///|
/// 键形态（getCacheKey L649-668 投影，INV-C2-1）：isGlobalUniqueId 免前缀；
/// 租户位复合键 `tenantId + ":" + idString`；空租户 = 裸 idString（与
/// TenantOrmSessionEntityCache 空 tenantId 回退 sharedCache 同源）。
pub fn cache_key(
  id_string : String,
  tenant_id : String?,
  global_unique_id : Bool,
) -> String {
  if global_unique_id {
    return id_string
  }
  match tenant_id {
    Some(t) if t != "" => "\{t}:\{id_string}"
    _ => id_string
  }
}

///|
/// 二级缓存 region（SessionFactoryImpl L76 getGlobalCache(referenceName) 投影：
/// region 按 entityName 命名）。cache = wire 消费 nop-cache `Cache` trait 的
/// 单态实例（local LruCache[String, Value]）；fences = GenerationFence 世代位
/// （per key，初始 0）；keys = 已写键追踪（region 级聚合失效遍历域）。
pub struct CacheRegion {
  entity_name : String
  cache : &@ccon.Cache
  fences : Map[String, Int64]
  keys : Map[String, Bool]
  mut puts : Int32
  mut evicts : Int32
  mut repairs_dropped : Int32
}

///|
pub fn CacheRegion::new(entity_name : String) -> CacheRegion {
  let lru : @clocal.LruCache[String, @vae.Value] = @clocal.LruCache::new(64)
  {
    entity_name,
    cache: lru as &@ccon.Cache,
    fences: Map([]),
    keys: Map([]),
    puts: 0,
    evicts: 0,
    repairs_dropped: 0,
  }
}

///|
/// fence 快照（GenerationFence.snapshot：load 发起时的世代快照）
pub fn CacheRegion::snapshot(self : CacheRegion, key : String) -> Int64 {
  match self.fences.get(key) {
    Some(g) => g
    None => 0L
  }
}

///|
/// evict 点世代推进（GenerationFence.invalidate：incrementAndGet 记失效世代）
pub fn CacheRegion::invalidate(self : CacheRegion, key : String) -> Unit {
  self.fences[key] = CacheRegion::snapshot(self, key) + 1L
}

///|
/// 唯一回填公式（GenerationFence.tryAcquireRepair：readGen == fenceGen 才
/// 回填，CAS readGen → readGen+1；败者放弃）
pub fn CacheRegion::try_acquire_repair(
  self : CacheRegion,
  key : String,
  read_gen : Int64,
) -> Bool {
  if CacheRegion::snapshot(self, key) == read_gen {
    self.fences[key] = read_gen + 1L
    return true
  }
  false
}

///|
/// region 命中读出（loadFromGlobalCache unwrap 位投影；墓碑 VNull → unwrap
/// None = miss；INV-C2-3 前置位）
pub fn CacheRegion::cached_props(
  self : CacheRegion,
  key : String,
) -> Map[String, @vae.Value]? {
  match @ccon.Cache::get(self.cache, key) {
    Some(v) => versioned_unwrap(v)
    None => None
  }
}

///|
/// 读穿透（INV-C2-3）：miss → loader（快照先取）→ CAS 胜者回填版本化值；
/// loader None 不写入（null-not-write）；迟到回填 CAS 必败计数。
pub fn CacheRegion::read_through(
  self : CacheRegion,
  key : String,
  loader : (String) -> Map[String, @vae.Value]?,
) -> Map[String, @vae.Value]? {
  match CacheRegion::cached_props(self, key) {
    Some(props) => Some(props)
    None => {
      let read_gen = CacheRegion::snapshot(self, key)
      match loader(key) {
        None => None
        Some(props) => {
          if !CacheRegion::try_acquire_repair(self, key, read_gen) {
            self.repairs_dropped = self.repairs_dropped + 1
            return None
          }
          @ccon.Cache::put(self.cache, key, versioned_wrap(read_gen, props))
          self.keys[key] = true
          self.puts = self.puts + 1
          Some(props)
        }
      }
    }
  }
}

///|
/// 写穿透（updateGlobalCache 非 missing 位投影，INV-C2-4）：flush 后 put 位
/// 投影（世代不推进——上游写路径放裸值，本面携带当前快照世代）。
pub fn CacheRegion::write_through(
  self : CacheRegion,
  key : String,
  props : Map[String, @vae.Value],
) -> Unit {
  let gen = CacheRegion::snapshot(self, key)
  @ccon.Cache::put(self.cache, key, versioned_wrap(gen, props))
  self.keys[key] = true
  self.puts = self.puts + 1
}

///|
/// evict（evictGlobalCache L600-605 前段投影，INV-C2-6）：fence 立即推进 +
/// 墓碑置空（Cache 契约无 remove 面——真实 removeAsync = 宿主边界登记位）。
pub fn CacheRegion::evict(self : CacheRegion, key : String) -> Unit {
  CacheRegion::invalidate(self, key)
  @ccon.Cache::put(self.cache, key, @vae.Value::VNull)
  self.evicts = self.evicts + 1
}

///|
/// 写穿透 missing 位（updateGlobalCache missing 分支投影）：invalidate + 移除。
pub fn CacheRegion::write_through_missing(
  self : CacheRegion,
  key : String,
) -> Unit {
  CacheRegion::evict(self, key)
}

///|
/// 批量聚合 evict（INV-C2-7：batchExecuteAsync 批量 save/update/delete 位——
/// 逐键 fence 推进 + 墓碑），返回 evict 键数。
pub fn CacheRegion::batch_evict(
  self : CacheRegion,
  keys : Array[String],
) -> Int32 {
  for k in keys {
    CacheRegion::evict(self, k)
  }
  keys.length()
}

///|
/// region 级聚合失效（INV-C2-7：updateByQuery/deleteByQuery 位——不可逐键
/// 定位的查询级写，全键 fence 推进 + 全键墓碑），返回失效键数。
pub fn CacheRegion::invalidate_all(self : CacheRegion) -> Int32 {
  let ks : Array[String] = []
  for k, _ in self.keys {
    ks.push(k)
  }
  for k in ks {
    CacheRegion::evict(self, k)
  }
  ks.length()
}

///|
/// 二级缓存 store（SessionFactoryImpl ICacheProvider globalCache 投影位）：
/// enabled = CFG_ENTITY_GLOBAL_CACHE_ENABLED 显式开关投影（默认 false）。
pub struct GlobalCacheStore {
  mut regions : Map[String, CacheRegion]
  mut enabled : Bool
}

///|
pub fn GlobalCacheStore::new() -> GlobalCacheStore {
  { regions: Map([]), enabled: false, }
}

///|
/// 显式开启（CFG_ENTITY_GLOBAL_CACHE_ENABLED=true 投影；INV-C2-2 半区）
pub fn GlobalCacheStore::enable(self : GlobalCacheStore) -> Unit {
  self.enabled = true
}

///|
/// region 直取（getGlobalCache(referenceName) 投影：region 按 entityName
/// 命名，缺省惰性建）
pub fn GlobalCacheStore::region(
  self : GlobalCacheStore,
  entity_name : String,
) -> CacheRegion {
  match self.regions.get(entity_name) {
    Some(r) => r
    None => {
      let r = CacheRegion::new(entity_name)
      self.regions[entity_name] = r
      r
    }
  }
}

///|
/// 模型位生效判定（INV-C2-2 双半区：store 显式开关 && 模型位；init L78 投影）。
/// 关闭 → None（调用面直 loader，不经 region）。
pub fn GlobalCacheStore::region_for(
  self : GlobalCacheStore,
  bits : EntityCacheModelBits,
) -> CacheRegion? {
  if !(self.enabled && bits.use_global_cache) {
    return None
  }
  Some(GlobalCacheStore::region(self, bits.entity_name))
}

///|
/// clearGlobalCacheFor（SessionFactoryImpl L381 投影）
pub fn GlobalCacheStore::clear_region(
  self : GlobalCacheStore,
  entity_name : String,
) -> Unit {
  self.regions.remove(entity_name) |> ignore
}

///|
/// clearGlobalCache 全清投影（OrmTemplateImpl clearGlobalCache 位）
pub fn GlobalCacheStore::clear_all(self : GlobalCacheStore) -> Unit {
  self.regions = Map([])
}

///|
/// 一级命中优先解析（INV-C2-5）：session identity map 命中投影即返（region
/// 与 loader 均不触碰）；未命中走 region 读穿透；region 关（None）直接
/// loader（loadFromGlobalCache useGlobalCache=false 短路投影）。
pub fn resolve_props(
  session_hit : Map[String, @vae.Value]?,
  region : CacheRegion?,
  key : String,
  loader : (String) -> Map[String, @vae.Value]?,
) -> Map[String, @vae.Value]? {
  match session_hit {
    Some(m) => Some(m)
    None =>
      match region {
        Some(r) => CacheRegion::read_through(r, key, loader)
        None => loader(key)
      }
  }
}

///|
/// 事务级聚合 evict listener（evictGlobalCache pendingTxnEvictKeys 投影，
/// 裁定 10 事件投影形态：零 event bus，事务 listener 聚合集聚 + 终态派发）。
/// pending = txn 标识 →集聚 key 集（上游 ConcurrentHashMap<ITransaction, Set>）。
pub struct TxnEvictListener {
  pending : Map[String, Array[String]]
}

///|
pub fn TxnEvictListener::new() -> TxnEvictListener {
  { pending: Map([]), }
}

///|
/// 事务内 evict（L605-635 投影，INV-C2-6）：evict 点 fence 立即推进（世代
/// 失效先记），key 入事务集聚集——移除派发延至 afterCommit。
pub fn TxnEvictListener::evict_in_txn(
  self : TxnEvictListener,
  region : CacheRegion,
  txn_id : String,
  key : String,
) -> Unit {
  CacheRegion::invalidate(region, key)
  match self.pending.get(txn_id) {
    Some(ks) => ks.push(key)
    None => self.pending[txn_id] = [key]
  }
}

///|
/// 非事务路径 evict（L606-608 txn==null 分支投影：立即移除=墓碑）
pub fn TxnEvictListener::evict_now(
  _self : TxnEvictListener,
  region : CacheRegion,
  key : String,
) -> Unit {
  CacheRegion::evict(region, key)
}

///|
/// onAfterCommit（L619-622 投影）：集聚 key 逐个派发移除（墓碑），返回派发数。
pub fn TxnEvictListener::after_commit(
  self : TxnEvictListener,
  txn_id : String,
  dispatch : (String) -> Unit,
) -> Int32 {
  let ks = match self.pending.get(txn_id) {
    Some(ks) => ks
    None => []
  }
  self.pending.remove(txn_id) |> ignore
  for k in ks {
    dispatch(k)
  }
  ks.length()
}

///|
/// onAfterCompletion ROLLBACK/UNKNOWN 路径（L625-628 投影）：缓存无需失效
/// （未提交）——仅清理集聚状态，返回清理键数（零派发）。
pub fn TxnEvictListener::after_rollback(
  self : TxnEvictListener,
  txn_id : String,
) -> Int32 {
  let n = match self.pending.get(txn_id) {
    Some(ks) => ks.length()
    None => 0
  }
  self.pending.remove(txn_id) |> ignore
  n
}

///|
/// onClose 放弃路径（plan 2587 onClose 投影）：未走 commit/rollback 终态即
/// close——同步清理集聚状态（防 txn key 泄漏），语义与 ROLLBACK 路径一致。
pub fn TxnEvictListener::on_close(
  self : TxnEvictListener,
  txn_id : String,
) -> Int32 {
  TxnEvictListener::after_rollback(self, txn_id)
}

///|
/// flush 路径 evict 装配（save/update/delete flush 后失效位，INV-C2-6）：
/// 事务位走聚合 listener（evict_in_txn），非事务位立即移除。
pub fn flush_evict(
  region : CacheRegion,
  listener : TxnEvictListener?,
  txn_id : String?,
  key : String,
) -> Unit {
  match (listener, txn_id) {
    (Some(l), Some(t)) => TxnEvictListener::evict_in_txn(l, region, t, key)
    (Some(l), None) => TxnEvictListener::evict_now(l, region, key)
    _ => CacheRegion::evict(region, key)
  }
}

///|
/// 逻辑删除 flush 失效装配（INV-C2-8）：删除转 UPDATE（WI5 on_delete_convert）
/// 与常规 UPDATE 走同一失效路——flush 后对 owner 键 evict；delVersion 推进使
/// 旧缓存值不可命中（键面已 evict + fence 推进双保险）。
pub fn logical_delete_evict(
  region : CacheRegion,
  listener : TxnEvictListener?,
  txn_id : String?,
  model : @mdl.OrmEntityModel,
  e : @session.SessionEntity,
  gen : &@ldel.DeleteVersionGenerator,
) -> Bool {
  let plan = @ldel.on_delete_convert(model, e, gen)
  if plan.logical {
    flush_evict(region, listener, txn_id, e.id)
  }
  plan.logical
}

///|
/// 宿主缓存边界登记行（裁定 11：显式登记表，声明不实现）
pub(all) struct HostCacheBoundary {
  /// 能力名
  capability : String
  /// 宿主承载面声明
  face : String
  /// true = 本面仅登记声明不实现
  declared_not_implemented : Bool
}

///|
/// 宿主分布式缓存边界登记表（INV-C2 边界面；roadmap L45 / 裁定 11——分布式
/// 失效广播归宿主，本面零广播实现）。
pub fn host_boundary_registry() -> Array[HostCacheBoundary] {
  [
    {
      capability: "distributed-invalidation-broadcast",
      face: "跨节点失效广播归宿主分布式缓存（roadmap L45 显式登记；本面事务聚合 listener 仅单进程集聚+派发投影）",
      declared_not_implemented: true,
    },
    {
      capability: "distributed-cache-cluster",
      face: "ICacheProvider 远程缓存簇（SessionFactoryImpl getGlobalCache）= 宿主；本面 region = local LruCache wire 消费投影",
      declared_not_implemented: true,
    },
    {
      capability: "cache-remove-async",
      face: "Cache 契约无 remove 面：本面移除位 = 世代推进 + 墓碑置空投影；真实 removeAsync = 宿主",
      declared_not_implemented: true,
    },
    {
      capability: "real-clock-ttl",
      face: "CacheConfig tick 时钟为注入纯逻辑面（nop-cache local TtlCache）；真实时钟/TTL = 宿主",
      declared_not_implemented: true,
    },
  ]
}
