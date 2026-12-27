# nop-cache

`entropy-cloud/nop-cache` 是 nop 平台 MoonBit 移植的缓存底座 module：`ICache` 契约原子语义（put_if_absent / compute_if_absent 单线程重入裁决）+ 本地缓存算法（LRU/LFU/TTL）+ 两级缓存组合。

## 包布局（`source = "src"`）

- `contract`（`entropy-cloud/nop-cache/contract`）：`Cache` trait（get/put/put_if_absent/compute_if_absent 最小四方法面，对齐 ICache 权威描述；`pub(open)`——跨包 impl 工具链约束）+ `CacheStats`（hits/misses/puts/evictions，对齐 LocalCache metrics）+ `CacheConfig`（maximum_size/expire_after_write/expire_after_access/ttl_jitter，对齐 LocalCache 唯一 nop 侧配置面语义）。INV-C1 载 trait 单态化工具链裁决（泛型 trait 不可声明 → `[String, Value]` 契约实例）、单线程重入裁决（重入显式 `CacheReentrantError`）与负缓存 `Cache[K, Option[V]]` 文档模式（裁决②穿透防护，不与 null-not-write 冲突）。
- `local`（`entropy-cloud/nop-cache/local`）：本地算法三实现（全泛型 `[K, V]`）——`LruCache`（容量+访问序驱逐）、`LfuCache`（频率驱逐）、`TtlCache`（写/访问过期，时钟注入 `now : () -> Int` + 确定性 `jitter : () -> Int` 施加于过期点）；原子契约/驱逐/stats 测试全实例覆盖（put_if_absent 首 true 后 false + 失败方回读、compute_if_absent 单一胜者、existing-not-load、null-not-write、重入报错、TTL 过期边界含 jitter）。
- `tiered`（`entropy-cloud/nop-cache/tiered`）：`TieredCache` 两级组合（near=L1 / far=L2 注入 `&Cache`）——get 近层优先 + L2 hit promote 回填 L1、put/put_if_absent/compute_if_absent write-through 两层、近层优先调用序与 promotion 均以探针测试钉定（裁决①）。

依赖方向：`contract` 依赖 `entropy-cloud/nop-core/value`（`Value` 动态值出口）；`local`/`tiered` 依赖 contract（tiered 测试另依赖 local）；无外部 I/O 依赖，四后端可用。

## 契约来源

- Evidence 裁决（ICache 契约表、5 类实现差异、MoonBit 映射表）：`docs/moonbit-guide/05-nop-platform/resources-and-cache.md` §3/§4/§5/§6。
- Draft Review Record 裁决①（TieredCache 两级组合）/②（负缓存 Option 变体 + ttl_jitter；singleflight 单线程退化 = 重入裁决已覆盖）/③（noop 包移除）：`docs/plans/nop-kernel-runtime/2026-12-28-0400-wi3-nop-cache-plan.md`。
- 包命名与发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §3/§4/§6；module 拆分与依赖边：`docs/architecture/nop-moonbit-module-map.md` §6.1 行 `nop-cache`。

## 5 族 Java 实现 → MoonBit 面保真/降级表（Evidence §3 五族；裁决③：无 noop 族）

| Java 5 族 | Java 形态 | MoonBit 本 module 面 | 判定 |
| --- | --- | --- | --- |
| `LocalCache` | Caffeine（W-TinyLFU、有界、metrics、maximumSize/expireAfter* 唯一 nop 侧配置面 + 热刷新） | 本期落地面：`contract.CacheConfig` + `local.LruCache/LfuCache/TtlCache`（经典算法代替 W-TinyLFU，README 降级声明）+ `CacheStats` metrics 面；热刷新 = 宿主面降级 | ✅ 算法与契约语义移植（Non-Goal 降级：W-TinyLFU 完整算法） |
| `MapCache` | `ConcurrentHashMap`（session 级、无界 plain Map） | plain Map 承载即 `contract` 包 `MemCache` 文档形态 / 任意无界 `LruCache`/`TtlCache` 实例（无界 = 不设容量面）；并发语义 = 宿主面 | ✅ 契约面保真（单线程）；并发 = 宿主面降级 |
| `NosqlCache` | 委托 Redis | 宿主 FFI 降级（`TieredCache` 的 far 层可为宿主适配注入点） | ❌ 宿主 |
| `EhcacheCache` | 包 Ehcache 3；computeIfAbsent 无原子实现；`getConfig()` 恒 null、`refreshConfig()` 有意空实现 | 宿主 FFI 降级（`getConfig()==null` 不支持配置语义由「构造即定」形态表达） | ❌ 宿主 |
| `HazelcastCache` | 包 Hazelcast `IMap`；putIfAbsent/computeIfAbsent 服务端原子；`getConfig()` 恒 null | 宿主 FFI 降级（服务端原子 = 宿主分布式缓存面） | ❌ 宿主 |
| 热刷新 / `IConfigRefreshable` | IoC 容器反射调用；历史坑：刷新守卫判错对象致热刷新在 IoC 部署中静默失效 | 宿主面降级（`IConfigRefreshable` → 显式 `refresh_config` 形态迁移留宿主面；**历史坑注记**：MoonBit 形态下无反射，「守卫判错对象」类缺陷以构造即定 + 无隐式刷新面消除） | ❌ 宿主（历史坑注记在案，guide §6「假设 refreshConfig 一定有效」正对） |

**singleflight 说明（裁决②）**：单线程退化下 singleflight 由 `compute_if_absent` 重入裁决覆盖——同 key 重入显式 `CacheReentrantError`（防自引用死循环）；多线程单一胜者/分布式 singleflight = 宿主分布式缓存面。深度形式（布隆过滤器、分布式 singleflight）→ Deferred。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                 # workspace 全树四后端
cd modules/nop-cache && moon test --target all   # 成员级四后端
```
