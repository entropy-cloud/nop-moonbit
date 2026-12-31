/// nop-dao/tenant：WI5 DELTA ①——多租户语义投影（填充/过滤/临时切换/跳过/
/// 跨租户保护 fail-closed/缓存与 VFS 隔离声明）。
///
/// 上游锚（@ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，逐文件实名 cite，
/// 闭裁决 (a)）：
/// - `nop-kernel/nop-api-core/.../ContextProvider.java`：`currentTenantId()`
///   —— 租户上下文源（本面 `TenantProvider` 注入 trait，延续 WI2/WI4
///   `OrmRowLoader`/`TxResource` 注入闭包先例形，闭裁决 (e)）。
/// - `nop-persistence/nop-orm/.../persister/EntityPersisterImpl.java`
///   L447-467：persist 前 onSave——实体 tenantPropId 空则填
///   `ContextProvider.currentTenantId()`（`tenant_fill`）；上下文无租户 →
///   ERR_ORM_MISSING_TENANT_ID_IN_CONTEXT fail-closed。
/// - 同文件 L652-661：非空且 != 上下文租户 → 跨租户错 = fail-closed
///   （`tenant_protect`）；脏实体改 tenant 列 → ERR_ORM_DIRTY_ENTITY_SET_
///   NOT_ALLOW_CHANGE_TENANT（`tenant_guard_set`，OrmErrors L390）。
/// - `nop-persistence/nop-orm/.../sql/GenSqlHelper.java` L101-105（SQL 侧
///   tenant 列 eq 过滤）/L485-487（插入列）+ `nop-orm-eql/.../param/
///   TenantParamBuilder.java`（EQL 参数面；**勘误（WI13 OA-1）**：旧表述
///   「编译期注入归 WI6/WI7，Non-Goal (f)」路由目标不存在——编译期默认过滤
///   本体 = 上游 nop-orm-eql 模型感知编译层
///   `EqlTransformVisitor.collectDefaultEntityFilter()`，port 对应 =
///   nop-dao compile_sql 编译缝（已交付租户 eq 注入）；一般 EQL AST 注入
///   残余面归 ISS-0059）
///   —— 本面 `tenant_filter`/`apply_tenant_filter` 为 SQL 条件投影，
///   filter 注入可观察。
/// - `nop-persistence/nop-dao/.../DaoConstants.java` L17：
///   `DEFAULT_TENANT_ID = "0"`（`DEFAULT_TENANT_ID`/`effective_tenant`）。
/// - `nop-persistence/nop-orm/.../session/TenantOrmSessionEntityCache.java`：
///   session 一级缓存按 tenantId 分桶 = 缓存隔离
///   （`TenantOrmSessionEntityCache` 对 WI2 `EntityCache` 的分桶投影）。
/// - `nop-kernel/nop-core/.../resource/tenant/TenantAwareResourceLoadingCache`
///   等：VFS 资源按租户隔离声明（`TenantResourceCache` 声明面）。
/// - 错误码字面：OrmErrors.java L243 `ERR_ORM_MISSING_TENANT_ID`、L246
///   `ERR_ORM_MISSING_TENANT_ID_IN_CONTEXT`、L253
///   `ERR_ORM_NOT_ALLOW_PROCESS_ENTITY_IN_OTHER_TENANT`、L390
///   `ERR_ORM_DIRTY_ENTITY_SET_NOT_ALLOW_CHANGE_TENANT`（错误名面投影）。
///
/// 投影边界：真实上下文源（ThreadLocal/请求作用域）= 宿主注入；实体模型面
/// 消费 WI1 已交付 `nop-orm-model` `OrmEntityModel.tenant_prop`
/// （wire-not-rebuild，零重建）；临时切换/跳过 = 上游 ContextProvider
/// switch 与 `orm_disableTenantFilter` 位投影（bypass face）。

///|
/// DaoConstants.DEFAULT_TENANT_ID（DaoConstants.java L17 逐字）
pub const DEFAULT_TENANT_ID : String = "0"

///|
/// TenantParamBuilder 参数名位（EQL 参数面投影；编译缝注入已由
/// compile_sql 承载——WI13 OA-1，残余一般 AST 注入面归 ISS-0059）
pub const TENANT_PARAM : String = "tenant"

///|
/// 租户上下文源（ContextProvider.currentTenantId() 投影；None = 上下文无租户）
pub(open) trait TenantProvider {
  fn current_tenant_id(self : Self) -> String? raise Error
}

///|
/// mock 上下文源（测试/宿主注入面；可变字段承载临时切换）
pub struct MockTenantProvider {
  mut tenant : String?
}

///|
pub fn MockTenantProvider::new(tenant : String?) -> MockTenantProvider {
  { tenant, }
}

///|
pub impl TenantProvider for MockTenantProvider with fn current_tenant_id(self) -> String? raise Error {
  self.tenant
}

///|
/// WI5 租户错误面（OrmErrors.java L243/L246/L253/L390 错误名投影）
#derive(Eq, Debug)
pub suberror TenantError {
  /// ERR_ORM_MISSING_TENANT_ID（L243）
  ETenantMissing(String)
  /// ERR_ORM_MISSING_TENANT_ID_IN_CONTEXT（L246）
  ETenantMissingInContext(String)
  /// ERR_ORM_NOT_ALLOW_PROCESS_ENTITY_IN_OTHER_TENANT（L253）：
  /// entity, entity_tenant, context_tenant
  ETenantOtherTenant(String, String, String)
  /// ERR_ORM_DIRTY_ENTITY_SET_NOT_ALLOW_CHANGE_TENANT（L390）
  ETenantDirtyChange(String)
}

///|
/// 生效租户（DaoConstants DEFAULT_TENANT_ID 缺省位：上下文无租户回落 "0"）
pub fn effective_tenant(p : &TenantProvider) -> String raise Error {
  match TenantProvider::current_tenant_id(p) {
    Some(t) => t
    None => DEFAULT_TENANT_ID
  }
}

///|
/// 上下文租户严格读取（fill/protect 路径：无租户 = fail-closed，不回落缺省）
fn require_tenant(
  e : @session.SessionEntity,
  p : &TenantProvider,
) -> String raise Error {
  match TenantProvider::current_tenant_id(p) {
    Some(t) => t
    None => raise TenantError::ETenantMissingInContext(e.entity_name)
  }
}

///|
/// 实体租户值读取（空串/缺失/非串 = 未填）
fn entity_tenant(e : @session.SessionEntity, prop : String) -> String? {
  match e.props.get(prop) {
    Some(@vae.Value::VStr(t)) if t != "" => Some(t)
    _ => None
  }
}

///|
/// 实体租户严格读取（OrmErrors L243 ERR_ORM_MISSING_TENANT_ID 位）：需租户
/// 列的实体缺租户值 = fail-closed（query/load 严格路径投影）。
pub fn require_entity_tenant(
  model : @mdl.OrmEntityModel,
  e : @session.SessionEntity,
) -> String raise TenantError {
  match entity_tenant(e, model.tenant_prop) {
    Some(t) => t
    None => raise TenantError::ETenantMissing(e.entity_name)
  }
}

///|
/// tenant_fill（EntityPersisterImpl L447-467 onSave 位）：实体 tenantPropId
/// 空则填 `ContextProvider.currentTenantId()`；上下文无租户 fail-closed；
/// 非空不填（保护判定归 `tenant_protect`）；模型未声明 tenant 列 = 零操作。
pub fn tenant_fill(
  model : @mdl.OrmEntityModel,
  e : @session.SessionEntity,
  p : &TenantProvider,
) -> Unit raise Error {
  if model.tenant_prop == "" {
    return
  }
  if entity_tenant(e, model.tenant_prop) is Some(_) {
    return
  }
  let ctx = require_tenant(e, p)
  e.props[model.tenant_prop] = @vae.Value::VStr(ctx)
}

///|
/// tenant_protect（EntityPersisterImpl L652-661 跨租户保护）：实体租户非空
/// 且 != 上下文租户 → ETenantOtherTenant fail-closed（跨租户操作拒绝）。
pub fn tenant_protect(
  model : @mdl.OrmEntityModel,
  e : @session.SessionEntity,
  p : &TenantProvider,
) -> Unit raise Error {
  if model.tenant_prop == "" {
    return
  }
  let ctx = require_tenant(e, p)
  match entity_tenant(e, model.tenant_prop) {
    Some(t) =>
      if t != ctx {
        raise TenantError::ETenantOtherTenant(e.entity_name, t, ctx)
      }
    None => ()
  }
}

///|
/// tenant_guard_set（OrmErrors L390 脏实体租户列变更拒绝）：MANAGED 且租户列
/// 已装载的实体改 tenant 列 → ETenantDirtyChange fail-closed；其余按
/// `SessionEntity::set` 常规写（TRANSIENT 初始化路径不受限）。
pub fn tenant_guard_set(
  model : @mdl.OrmEntityModel,
  e : @session.SessionEntity,
  prop : String,
  value : @vae.Value,
) -> Unit raise TenantError {
  if model.tenant_prop != "" &&
    prop == model.tenant_prop &&
    @session.EntityState::is_managed(e.state) &&
    e.inited.get(prop) is Some(true) {
    raise TenantError::ETenantDirtyChange(e.entity_name)
  }
  @session.SessionEntity::set(e, prop, value)
}

///|
/// SQL 侧租户过滤条件（GenSqlHelper L101-101/L485-487 eq 过滤投影 +
/// TenantParamBuilder 参数面；单条件单参数）。
pub(all) struct TenantFilter {
  table : String
  column : String
  param_name : String
  param_value : String
}

///|
/// 过滤片段形（`table.column = :param`；eq 过滤投影）
pub fn TenantFilter::sql(self : TenantFilter) -> String {
  "\{self.table}.\{self.column} = :\{self.param_name}"
}

///|
/// 构造租户自动过滤条件：模型未声明 tenant 列 → None（零过滤）；`disabled`
/// = 上游 `orm_disableTenantFilter` 跳过位（bypass face）→ None；上下文无
/// 租户 = fail-closed（persist/查询路径同门禁）。
pub fn tenant_filter(
  model : @mdl.OrmEntityModel,
  p : &TenantProvider,
  disabled : Bool,
) -> TenantFilter? raise Error {
  if disabled || model.tenant_prop == "" {
    return None
  }
  let ctx = match TenantProvider::current_tenant_id(p) {
    Some(t) => t
    None => raise TenantError::ETenantMissingInContext(model.name)
  }
  Some({
    table: model.table_name,
    column: model.tenant_prop,
    param_name: TENANT_PARAM,
    param_value: ctx,
  })
}

///|
/// where 条件注入位（GenSqlHelper where 追加投影；filter injection
/// observable——注入与否/位置由调用方条件数组可观察断言）
pub fn apply_tenant_filter(
  model : @mdl.OrmEntityModel,
  p : &TenantProvider,
  disabled : Bool,
  conds : Array[String],
) -> Unit raise Error {
  match tenant_filter(model, p, disabled) {
    Some(f) => conds.push(TenantFilter::sql(f))
    None => ()
  }
}

///|
/// 临时租户切换（ContextProvider switch 投影）：作用域内置新租户，全路径
/// （含 body 抛错）恢复原租户——临时切换 face 的恢复不变量。
pub fn MockTenantProvider::with_temp(
  self : MockTenantProvider,
  temp : String?,
  body : () -> Unit raise Error,
) -> Unit raise Error {
  let old = self.tenant
  self.tenant = temp
  let res : Result[Unit, Error] = Ok(body()) catch { err => Err(err) }
  self.tenant = old
  match res {
    Ok(_) => ()
    Err(e) => raise e
  }
}

///|
/// TenantOrmSessionEntityCache 投影：WI2 `EntityCache`（identity map）按
/// tenantId 分桶（上游 session/TenantOrmSessionEntityCache.java 分桶语义）
/// ——每租户独立 identity map 分区；跨租户互不可见（缓存隔离声明面）。
pub struct TenantOrmSessionEntityCache {
  mut buckets : Map[String, @session.EntityCache]
}

///|
pub fn TenantOrmSessionEntityCache::new() -> TenantOrmSessionEntityCache {
  { buckets: Map([]), }
}

///|
/// 取租户分桶（懒建；每 tenantId 一个 identity map 分区）
pub fn TenantOrmSessionEntityCache::bucket(
  self : TenantOrmSessionEntityCache,
  tenant : String,
) -> @session.EntityCache {
  match self.buckets.get(tenant) {
    Some(c) => c
    None => {
      let c = @session.EntityCache::new()
      self.buckets[tenant] = c
      c
    }
  }
}

///|
/// 分桶登记（同租户内幂等 = WI2 INV-EC1 语义；跨租户各入各桶）
pub fn TenantOrmSessionEntityCache::put(
  self : TenantOrmSessionEntityCache,
  tenant : String,
  e : @session.SessionEntity,
) -> Unit {
  @session.EntityCache::put(
    TenantOrmSessionEntityCache::bucket(self, tenant),
    e,
  )
}

///|
/// 分桶查取（仅命中租户自有分区；跨租户零可见）
pub fn TenantOrmSessionEntityCache::get(
  self : TenantOrmSessionEntityCache,
  tenant : String,
  entity_name : String,
  id : String,
) -> @session.SessionEntity? {
  match self.buckets.get(tenant) {
    Some(c) => @session.EntityCache::get(c, entity_name, id)
    None => None
  }
}

///|
/// 分桶清空（evictAll 按 tenant+entity 清；返回移除数）
pub fn TenantOrmSessionEntityCache::remove_all(
  self : TenantOrmSessionEntityCache,
  tenant : String,
  entity_name : String,
) -> Int32 {
  match self.buckets.get(tenant) {
    Some(c) => @session.EntityCache::remove_all(c, entity_name)
    None => 0
  }
}

///|
/// 全清（clear；清全部租户分区）
pub fn TenantOrmSessionEntityCache::clear(
  self : TenantOrmSessionEntityCache,
) -> Unit {
  self.buckets = Map([])
}

///|
/// TenantResourceCache：VFS 资源按租户隔离声明面
/// （TenantAwareResourceLoadingCache 投影：resource path 按 tenantId 分区
/// 缓存，跨租户互不可见；真实 VFS = 宿主）。
pub struct TenantResourceCache {
  entries : Map[String, Map[String, String]]
}

///|
pub fn TenantResourceCache::new() -> TenantResourceCache {
  { entries: Map([]), }
}

///|
/// 资源缓存写入（tenant 分区键）
pub fn TenantResourceCache::put_resource(
  self : TenantResourceCache,
  tenant : String,
  path : String,
  content : String,
) -> Unit {
  let m = match self.entries.get(tenant) {
    Some(m) => m
    None => {
      let m : Map[String, String] = Map([])
      self.entries[tenant] = m
      m
    }
  }
  m[path] = content
}

///|
/// 资源缓存读取（仅命中租户自有分区；跨租户零可见）
pub fn TenantResourceCache::get_resource(
  self : TenantResourceCache,
  tenant : String,
  path : String,
) -> String? {
  match self.entries.get(tenant) {
    Some(m) => m.get(path)
    None => None
  }
}
