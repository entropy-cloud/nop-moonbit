# nop-dao/cache（WI9 二级缓存/失效面）

实体二级缓存 region/键形态、读写穿透与命中行为、更新/删除失效与事务级聚合事件投影、GenerationFence 世代围栏、多租户键隔离与逻辑删除失效交互、批量操作后缓存一致性、宿主分布式缓存边界登记。

上游锚 @ pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（逐文件实读，见 `cache.mbt` 头注）：`EntityPersisterImpl.java`（L78 useGlobalCache 双半区 init / L95 region by entityName / L543 读穿透 / L555-561 写穿透双分支 / L573-582 repairGlobalCache 世代围栏回填 / L592-640 pendingTxnEvictKeys 事务级聚合 evict listener / L600 evictGlobalCache / L649 getCacheKey 租户前缀复合键）、`GenerationFence.java`（唯一回填公式 readGen == fenceGen，CAS 胜者回填；evict 点 incrementAndGet 记失效世代——迟到回填 CAS 必败）、`VersionedCacheValue.java`（wrap/unwrap 兼容解包）、`CollectionPersisterImpl.java` L315（关联集合 owner 键面同源）、`SessionFactoryImpl.java` L76 getGlobalCache(referenceName) + L381 clearGlobalCacheFor、`OrmTemplateImpl.java` clearGlobalCache/evictAll、`TenantOrmSessionEntityCache.java`（isGlobalUniqueId 回退 sharedCache——键面免前缀同源）。

wire 消费：`modules/nop-cache` `contract.Cache` trait（`[String, Value]` 单态实例，local `LruCache` 承载）——nop-cache 本体零改动，moon 依赖 `nop-dao → nop-cache` 无环（`moon check` 实证）。

## Face 一览

- 键形态（INV-C2-1）：`cache_key(id_string, tenant_id, global_unique_id)`——`isGlobalUniqueId` 免前缀；租户位 `tenantId + ":" + idString` 复合键（跨租户不可见）；无租户 = 裸 idString。
- 模型位（INV-C2-2）：`EntityCacheModelBits`（默认关，显式启用）× `GlobalCacheStore::enable`（CFG_ENTITY_GLOBAL_CACHE_ENABLED 投影，默认关）双半区——`region_for` 关闭即 None（调用面直 loader）。
- region（SessionFactoryImpl L76 投影）：`CacheRegion::new(entity_name)` 按 entityName 命名；`GlobalCacheStore::region` 惰性建；`clear_region`/`clear_all`。
- 读穿透（INV-C2-3）：`CacheRegion::read_through`——miss → fence 快照 → loader 恰一次 → CAS 胜者回填版本化值（`versioned_wrap` 携 `_gen` 载荷）；loader None 不写入；迟到回填 CAS 必败（`repairs_dropped` 计数）。
- 写穿透（INV-C2-4）：`write_through`（flush 后 put 位投影）；`write_through_missing`（invalidate + 移除）。
- 一级命中优先（INV-C2-5）：`resolve_props`——session identity map 命中投影即返（region 与 loader 均不触碰）；region 关直接 loader。
- 失效 + 事件投影（INV-C2-6，裁定 10 形态：零 event bus）：`CacheRegion::evict`（fence 立即推进 + 墓碑）+ `TxnEvictListener`（pendingTxnEvictKeys 聚集聚：afterCommit 派发移除 / afterRollback·onClose 仅清理不失效）+ `flush_evict`（save/update/delete flush 路装配）。
- GenerationFence（世代围栏）：`snapshot`/`invalidate`/`try_acquire_repair`——唯一回填公式 readGen == fenceGen，CAS readGen → readGen+1。
- 批量一致性（INV-C2-7）：`batch_evict`（批量 save/update/delete 逐键聚合）；`invalidate_all`（updateByQuery/deleteByQuery 位 region 级聚合失效）。
- 逻辑删除交互（INV-C2-8）：`logical_delete_evict`——删除转 UPDATE（WI5 `on_delete_convert`）走同一 flush evict 路；delVersion 推进后旧值不可命中。
- 宿主边界登记表（裁定 11）：`host_boundary_registry()` 四行显式声明（分布式失效广播 / 分布式缓存簇 / removeAsync / 真实时钟 TTL——均宿主承载，本面零实现）。

## 保真/降级表

| 面 | 形态 |
| --- | --- |
| 全局缓存载体（ICacheProvider 远程簇） | wire 消费 nop-cache `Cache` trait（local LruCache `[String, Value]`）；分布式簇 = 宿主（边界登记行） |
| `globalCache.removeAsync` 移除位 | Cache 契约无 remove 面：本面投影 = 世代推进 + 墓碑置空（VNull → unwrap 即 miss）；真实 removeAsync = 宿主（边界登记行） |
| 并发多线程（pendingTxnEvictKeys ConcurrentHashMap / fence AtomicLong CAS） | 单线程重入语义投影（MoonBit 无数据竞争）；集聚/派发/清理事件序逐位对齐 |
| fence entry 弱可达 GC / 100_000 容量清空 | 宿主/运行时面（纯逻辑面按 key 存续） |
| 真实时钟 TTL | CacheConfig tick 注入（nop-cache local）；真实时钟 = 宿主（边界登记行） |
| `useGlobalCache` 模型位承载 | `EntityCacheModelBits` 显式输入面（默认关）——probe 实证：`OrmEntityModel` 封闭清单加字段破坏 `pub(all)` 全字段字面量构造位（nop-biz 全字段字面量即破，非 additive），模型清单零触碰；读取位经 `region_for` 双半区判定保真 |
| 事件投影 | 事务级聚合 evict listener（裁定 10：上游实探零 event bus/OrmEventType 命中，不发明总线面） |

## 测试

`cache_wbtest.mbt` 12 test 块：五契约族（region/键形态与模型位、读写穿透与一级命中优先、失效 + fence/CAS + 事务聚合 listener、租户键隔离 + 逻辑删除交互、批量与查询级聚合失效）+ 边界登记表 + 版本化值兼容解包；切片位见 `slice_wbtest.mbt` C11/C12（占位消费 + 租户隔离切片）。

- 投影差注记（收口复审观察 2）：read_through CAS 败者丢弃 loader 结果返回 miss（上游 repairGlobalCache 败者仍使用已载 DB 值仅跳过回填）；单线程重入投影下安全（无陈旧数据落地、调用方重载），如实登记。
