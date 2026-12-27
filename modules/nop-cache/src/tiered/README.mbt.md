# tiered — TieredCache 两级缓存组合（INV-T1）

`entropy-cloud/nop-cache/tiered` 是 Draft Review 裁决①的两级/多级缓存面：near (L1) / far (L2) 均为注入的 `&@contract.Cache` 纯逻辑组合（不复制算法面）。

## 职责

- **get 近层优先 + miss-promotion**：L1 命中即返回不触 L2；L1 miss → L2 hit → **promote 回填 L1**（write-back 一次）→ 后续 get 直接 L1 命中；双 miss = miss。调用序以共享 log 探针测试钉定（`["L1:get", "L2:get"]`）。
- **write-through 两层同写**：put / put_if_absent（胜者判定近层优先；L1 无而 L2 有 = 败并 promote 回填 L1；失败方经 get 回读胜者值）/ compute_if_absent（近层任一命中即不执行 loader；双 miss 单次 loader `Some(v)` 两层同写；loader `None` 两层均不写——null-not-write 贯穿）。
- **重入守卫**：TieredCache 自持 loading 集，同 key 重入 raise `CacheReentrantError`（INV-C1 重入裁决在组合面贯彻）。
- **统计面**：组合级 `CacheStats`（hits/misses/puts）自持；分量统计经 L1/L2 实例 `stats()` 直读。
- 方法面为 pub 类型方法（get/put/put_if_absent/compute_if_absent/new/stats），trait impl 委托（impl 方法不可直接 dot 调用，工具链需显式 promote）。

## 契约来源

- 两级/多级缓存补入 + 近层优先测试：本计划 Draft Review Record 裁决①。
- Evidence §4/§5：`docs/moonbit-guide/05-nop-platform/resources-and-cache.md`（缓存算法与契约语义 = ✅ 移植；Redis/Hazelcast/Ehcache = ❌ 宿主）。

## 保真 / 降级

| 面 | Java/Nop 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 两级组合 | Caffeine L1 + Redis/Hazelcast L2 | 注入双 `&Cache` 纯逻辑组合（near/far） | 组合面保真；真分布式 L2 = 宿主 FFI 降级 |
| 近层优先/回填 | 加载后写 L1（Caffeine loading cache 形） | miss-promotion 回填 L1（测试以调用序探针钉定） | 保真 |
| 分层写入 | write-through 双写 | put/put_if_absent/compute_if_absent 两层同写 | 保真（单线程语义） |
| 分布式一致性 | 服务端原子（Hazelcast IMap putIfAbsent） | 单线程重入语义 + 失败方回读 | 宿主分布式缓存面降级 |
