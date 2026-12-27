# contract — `Cache` 契约 trait + stats/config 面（INV-C1）

`entropy-cloud/nop-cache/contract` 是 nop 平台 MoonBit 移植的缓存契约底座（Evidence：`docs/moonbit-guide/05-nop-platform/resources-and-cache.md` §3 ICache 契约权威描述）。

## 职责

- **Cache trait**（`pub(open)`，get / put / put_if_absent / compute_if_absent 最小四方法面，对齐 ICache 契约表）。`pub(open)` 因本 module 的 local/tiered 包需为本模块类型提供 impl（跨包 impl 需开放 trait，工具链实测，WI2 先例）；本包测试内本地类型 `MemCache` 亦为开放性证明。
- **工具链裁决（trait 单态化）**：本工具链（moon 0.1.20261207）**不支持泛型 trait 声明**（`trait Cache[K, V]` 语法 parse error——guide §4 `trait Cache[K, V]` 映射草图为目标形而非现工具链形）。契约 trait 落为端口动态值域单态实例：key = `String`、value = `entropy-cloud/nop-core/value` 的 `Value`（nop 平台统一动态值出口，谱系唯一）；算法结构体保持全泛型 `[K, V]`，仅在 `[String, Value]` 契约实例上 impl trait，泛型面语义经各实现包泛型测试承载（同方法面、同契约）。
- **原子契约（单线程重入语义，本 module 核心裁决）**：
  - `put_if_absent`：check-then-act 原子——同 key 首调 true 并写入，后续 false；失败方经 `get` 回读胜者值（失败方回读断言纳入契约测试，Draft Review advisory）。Java 并发多线程单一胜者语义 = 宿主分布式缓存面降级（MoonBit 无数据竞争）。
  - `compute_if_absent`：单一胜者——已存在 key 不执行 loader；absent key loader 恰执行一次；loader `None` 不写入（null-not-write）；同 key 重入显式 raise `CacheReentrantError`（防自引用死循环；Java「返回进行中的既有值」语义不可用——无并发；多线程单一胜者 = 宿主分布式缓存面，与指南 §6 错误表「缓存不做并发语义说明」正对）。
- **CacheStats**：hits/misses/puts/evictions 计数面（对齐 LocalCache/Caffeine metrics 命名）；单线程计数（并发计数器 = 宿主面）。
- **CacheConfig**：maximum_size / expire_after_write / expire_after_access + ttl_jitter（对齐 LocalCache 唯一 nop 侧配置面语义 + Draft Review 裁决②雪崩防护）。热刷新 / `IConfigRefreshable` = 宿主面降级；trait 无 config 面——`getConfig() == null` 不支持配置的实现家族由「构造即定」表达。
- **负缓存模式（裁决②穿透防护）**：不与 null-not-write 契约冲突的显式形态是实例化 `Cache[K, Option[V]]`（泛型结构体面）：外层 `V?` 表命中/未命中、内层 `None` 表负条目；loader 形 `(K) -> Option[Option[V]]`——外层 `None` = 不写入（契约不变）、`Some(None)` = 写入负条目。运行期语义见 local 包负缓存测试。

## 契约来源

- ICache 契约表 / 5 类实现差异：`docs/moonbit-guide/05-nop-platform/resources-and-cache.md` §3。
- trait 单态化、负缓存 Option 变体、ttl_jitter、noop 包移除：本计划 Draft Review Record 裁决①②③。

## 保真 / 降级

| 面 | Java/ICache 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 契约四方法 | `ICache[K,V]` get/putIfAbsent/computeIfAbsent… | trait get/put/put_if_absent/compute_if_absent（单态 `[String, Value]`） | 保真（最小面；泛型 trait 工具链不支持 → 单态化裁决） |
| putIfAbsent 原子 | `synchronized(this)` 多线程单一胜者 | 单线程 check-then-act + 失败方回读 | 单线程面保真；并发 = 宿主面降级 |
| computeIfAbsent | 走 putIfAbsent 原子路径 + null 不写入 | 单一胜者 + null-not-write + 重入显式报错 | 单线程面保真；重入裁决为本期核心裁决 |
| metrics | Caffeine hits/misses/puts/evictions | `CacheStats` 计数面 | 保真（命名对齐）；并发计数 = 宿主面 |
| 配置面 | LocalCache 唯一支持 maximumSize/expireAfter* | `CacheConfig` 构造即定 + ttl_jitter | 保真（字段对齐）；热刷新 = 宿主面 |
| 负缓存 | 无一等支持（调用方约定） | `Cache[K, Option[V]]` 显式文档模式 | 显式化（裁决②） |
