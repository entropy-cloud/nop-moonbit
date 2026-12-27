# local — 本地缓存算法：LruCache / LfuCache / TtlCache（INV-L1）

`entropy-cloud/nop-cache/local` 是 Evidence §3/§4「Caffeine W-TinyLFU 的可移植算法面」的落地：三个全泛型 `[K, V]` 本地缓存算法实现，同一 `@contract.Cache` 四方法语义面。

## 职责

- **LruCache**：容量 + 访问序驱逐（get/put 命中移至最新端；满时驱逐最旧端）。`entries` 数组即访问序（O(n) 小容量语义面，无额外界）。
- **LfuCache**：频率驱逐（命中计频；满时驱逐最低频，同频取访问序最旧端）。
- **TtlCache**：写/访问过期——时钟注入 `now : () -> Int`（tick 任意单位，测试确定性）；过期点 `now + ttl + jitter()`；get 命中按 `expire_after_access` 滑动续期；`jitter : () -> Int` 为注入的确定性抖动函数（裁决②雪崩防护；测试注入恒值钉定边界，生产面接宿主随机源 = 宿主 FFI）。`TtlCache::from_config` 为 `@contract.CacheConfig`（expire_after_write/access + ttl_jitter）的构造接线（`maximum_size` 归 Lru/Lfu 容量面，本实现无界——README 声明）。
- **契约面（INV-C1 工具链裁决）**：泛型 trait 不可声明 → 四方法以同名 pub 泛型方法承载全实例语义，契约 trait impl 落 `[String, @value.Value]` 具体实例（委托）；单线程重入语义全实例一致——`compute_if_absent` 已存在 key 不执行 loader、loader 恰一次、`None` 不写入、同 key 重入显式 `CacheReentrantError`（loading 守卫，loader 返回后必清理）。
- **统计面**：各实现自持 `CacheStats`；TTL 过期移除计 evictions（对齐 Caffeine 过期计入 eviction 口径）+ 该次 get 计 miss。
- **容量边界**：capacity >= 1 构造即定；0 容量与 Caffeine `maximumSize=0` 同形——写入即驱逐（测试钉定）。
- **负缓存模式（裁决②）**：`Cache[K, Option[V]]` 实例 + loader `(K) -> Option[Option[V]]`（外层 None 不写入 / `Some(None)` 写负条目）——测试验证负条目写入后 loader 不再执行、不穿透。

## 契约来源

- Evidence §3/§4：`docs/moonbit-guide/05-nop-platform/resources-and-cache.md`。
- trait 单态化 / ttl_jitter / 负缓存 Option 变体 / noop 包移除：本计划 Draft Review Record 裁决①②③。

## 保真 / 降级

| 面 | Java/Caffeine 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| W-TinyLFU | Caffeine W-TinyLFU（窗口 + 频率 sketch + 钟摆） | 经典 LRU/LFU 代替 | 降级声明（Draft Review Non-Goal） |
| 容量/访问序/频率/TTL | maximumSize / expireAfterWrite / expireAfterAccess | Lru/Lfu 容量 + Ttl 双过期面 | 保真（算法面） |
| 时间源 | 纳秒系统时钟 | 注入 `now : () -> Int`（tick 单位） | 确定性可测；真实时间 = 宿主面 |
| ttl_jitter | 无（Caffeine 无内建抖动） | 注入 `jitter : () -> Int` 施加于过期点 | 裁决②新增（雪崩防护）；随机源 = 宿主 FFI |
| metrics | Caffeine recorder | `CacheStats` 自持计数 | 保真（命名对齐） |
| 并发 | 分条锁/无锁并发结构 | 单线程纯结构 | 宿主面降级（MoonBit 无数据竞争） |
