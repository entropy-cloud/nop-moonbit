// nop-dao/tenant
//
// WI5 DELTA ①——多租户语义投影（上游 @ pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
// 逐文件实名锚，cite 见 `tenant.mbt` 包头注）：租户上下文源 = 宿主注入
// `TenantProvider` trait（ContextProvider.currentTenantId() 投影，WI2/WI4
// 注入闭包先例形）；实体模型面消费 WI1 已交付 `nop-orm-model`
// `OrmEntityModel.tenant_prop`（wire-not-rebuild）。
//
// - `tenant_fill`（EntityPersisterImpl L447-467）：persist 前实体租户空则填
//   上下文租户；上下文无租户 fail-closed。
// - `tenant_protect`（L652-661）：实体租户非空且 != 上下文租户 → 跨租户错
//   fail-closed；`tenant_guard_set`（OrmErrors L390）：MANAGED 脏实体改租户
//   列拒绝。
// - `tenant_filter`/`apply_tenant_filter`（GenSqlHelper L101-105/L485-487 +
//   TenantParamBuilder）：SQL 侧 eq 自动过滤投影，filter 注入可观察；
//   `disabled` = `orm_disableTenantFilter` 跳过位（bypass face）；编译缝
//   租户 eq 注入已由 logical_delete `compile_sql` 承载（WI13 OA-1）——勘误：
//   旧表述「编译期 EQL 默认过滤归 WI6/WI7」路由目标不存在，一般 EQL AST
//   注入残余面归 ISS-0059。
// - `DEFAULT_TENANT_ID = "0"`（DaoConstants L17）+ `effective_tenant` 缺省位。
// - `MockTenantProvider::with_temp`：临时切换（ContextProvider switch），
//   全路径恢复原租户。
// - `TenantOrmSessionEntityCache`：WI2 `EntityCache` 按 tenantId 分桶投影
//   （上游 TenantOrmSessionEntityCache.java）——每租户独立 identity map
//   分区，跨租户互不可见。
// - `TenantResourceCache`：VFS 资源按租户隔离声明（TenantAwareResourceLoadingCache）。
//
// 错误名面（OrmErrors.java）：L243 ERR_ORM_MISSING_TENANT_ID（登记字面）·
// L246 ERR_ORM_MISSING_TENANT_ID_IN_CONTEXT · L253
// ERR_ORM_NOT_ALLOW_PROCESS_ENTITY_IN_OTHER_TENANT · L390
// ERR_ORM_DIRTY_ENTITY_SET_NOT_ALLOW_CHANGE_TENANT。
//
// 投影边界：真实上下文源（ThreadLocal/请求作用域）与真实 VFS = 宿主注入；
// 零真实多数据源、零真实连接（闭裁决 (e)）。
