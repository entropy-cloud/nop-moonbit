---
status: active
mission: nop-kernel-runtime
work-item: M1-WI3
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-28-0400-wi3-nop-cache-plan nop-cache module（ICache 契约原子语义 + LRU/LFU/TTL 本地缓存算法）

> Source: `docs/roadmaps/nop-kernel-runtime-roadmap.md` M1-WI3；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1 表行 `nop-cache`；Evidence: `docs/moonbit-guide/05-nop-platform/resources-and-cache.md` §3/§4/§5（ICache 契约权威描述、5 类实现差异、MoonBit 映射表：缓存算法与契约语义=✅移植，Redis/Hazelcast/Ehcache=❌宿主）
> Related: deps nop-first-batch WI4（nop-core）；WI1 先例（moon.work 增补/error suberror 风格/发布要件）；WI2（moon.work 12 members 现状——本期增补第 13）

## Current Baseline

- `modules/nop-core`（Value/error 域）、`modules/nop-serialization`（WI1 suberror 先例）、`modules/nop-vfs`（WI2 moon.work 增补先例、pub(open) trait 跨包 impl 工具链约束先例）。
- Evidence 契约面：`putIfAbsent` check-then-act 原子（并发同 key 单一胜者）；`computeIfAbsent` 单一胜者（mapping 可重入多次执行但只有一个结果生效、null 不写入、失败方回读）；LocalCache=Caffeine（W-TinyLFU/有界/metrics/maximumSize/expireAfter*）为唯一支持 nop 侧配置面；`getConfig()==null` 表示不支持配置/热刷新（历史坑：刷新守卫判错对象致静默失效）。
- MoonBit 无数据竞争——并发原子语义降格为**单线程重入语义**（本期核心裁决）：`compute_if_absent` 对同 key 重入加载返回「正在计算中的既有进行值」语义不可用（无并发），裁决为：重入检测显式报错（防自引用死循环）+ 契约文档声明多线程单一胜者语义属宿主分布式缓存面。

## Goals

- 新 module `modules/nop-cache/`（moon.mod §4.4 + import nop-core），子包划分：
  - `src/contract/`：`Cache` trait（get/put/put_if_absent/compute_if_absent 最小面，对齐 ICache 权威描述）+ `CacheStats`（hits/misses/puts/evictions 计数面，对齐 LocalCache metrics）+ `CacheConfig`（maximumSize/expire_after_write/expire_after_access——对齐 LocalCache 唯一配置面语义）。
  - `src/local/`：本地算法实现——`LruCache`（容量+访问序驱逐）、`LfuCache`（频率驱逐）、`TtlCache`（写/访问过期；时钟注入 `now : () -> Int` 便于测试）。原子契约测试：put_if_absent 首 true 后 false；compute_if_absent 单一胜者（loader 计数=1 对已存在 key 不执行）、null 不写入、重入显式 `CacheReentrantError`；驱逐正确性（容量边界/访问序/频率/TTL 过期边界，含时钟注入的过期测试）；stats 计数断言。
  - `src/noop/`：`NoopCache`（全 miss 语义，对齐「getConfig()==null 不支持」实现家族的存在性——配 README 声明）。
- 发布要件：INV 头 ×3、README ×3 + module README（含 5 类 Java 实现→MoonBit 面保真/降级表：LocalCache=本期 LRU/LFU/TTL 落地面、MapCache=InMemory 对应、Nosql/Ehcache/Hazelcast=宿主 FFI 降级、热刷新/IConfigRefreshable=宿主面降级+历史坑注记）、`moon info` mbti。
- `moon.work` 显式增补第 13 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- W-TinyLFU 完整算法（用经典 LRU/LFU 代替，README 声明降级）；Redis/Hazelcast/Ehcache 桥接（宿主 FFI）；分布式/多线程真原子（宿主面）；热刷新/IConfigRefreshable（宿主）；持久化。

## Task Route

- Type: `implementation`（新 module：契约 + 算法纯实现）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-cache && moon test --target all` |
| `moon-info` | `cd modules/nop-cache && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-kernel-runtime/2026-12-28-0400-wi3-nop-cache-plan.md` |

## Phase 1 — contract 包 + local 算法

Targets: `modules/nop-cache/{moon.mod, README.mbt.md, src/contract/*, src/local/*}`, moon.work, 本计划

- [x] Add: 脚手架 + moon.work 第 13 member + contract trait/stats/config + local LRU/LFU/TTL（时钟注入）+ 原子契约/驱逐/stats 测试。
- [x] Proof: 成员级四后端绿；mbti 重生成。

Exit Criteria:

- [x] contract/local 绿；要件就位。

## Phase 2 — noop 包 + 全树验证

Targets: `src/noop/*`, owner doc 状态同步, 本计划

- [x] Add: ~~NoopCache~~（Draft Review 裁决③移除）+ README 降级表（5 族映射表）；全树验证。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 三包就位、全树四后端绿、发布要件齐。

## Phase 3 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照 Evidence §3 契约逐项 + 门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi3kr-1-1 exit=0 payload=6c78734ed986574ed3c8c462d36b6f8f9d3d253053cb794d0838d387628a2fff
- pass moon-check-all exec-wi3kr-1-2 exit=0 payload=6c78734ed986574ed3c8c462d36b6f8f9d3d253053cb794d0838d387628a2fff
- pass moon-fmt exec-wi3kr-1-3 exit=0 payload=6c78734ed986574ed3c8c462d36b6f8f9d3d253053cb794d0838d387628a2fff
- pass moon-test-all exec-wi3kr-1-4 exit=0 payload=6c78734ed986574ed3c8c462d36b6f8f9d3d253053cb794d0838d387628a2fff
- pass moon-test-member exec-wi3kr-1-5 exit=0 payload=6c78734ed986574ed3c8c462d36b6f8f9d3d253053cb794d0838d387628a2fff
- pass moon-info exec-wi3kr-1-6 exit=0 payload=6c78734ed986574ed3c8c462d36b6f8f9d3d253053cb794d0838d387628a2fff
- pass age-docs exec-wi3kr-1-7 exit=0 payload=6c78734ed986574ed3c8c462d36b6f8f9d3d253053cb794d0838d387628a2fff
- pass plan-check exec-wi3kr-1-8 exit=0 payload=6c78734ed986574ed3c8c462d36b6f8f9d3d253053cb794d0838d387628a2fff
- payload 6c78734ed986574ed3c8c462d36b6f8f9d3d253053cb794d0838d387628a2fff base=a851d4432cd8d8585c1701237684d00745bd2303 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-kernel-runtime/2026-12-28-0400-wi3-nop-cache-plan.md","modules/nop-cache/moon.mod","modules/nop-cache/README.mbt.md","modules/nop-cache/src/contract/cache_test.mbt","modules/nop-cache/src/contract/cache.mbt","modules/nop-cache/src/contract/moon.pkg","modules/nop-cache/src/contract/README.mbt.md","modules/nop-cache/src/local/local_test.mbt","modules/nop-cache/src/local/local.mbt","modules/nop-cache/src/local/moon.pkg","modules/nop-cache/src/local/README.mbt.md","modules/nop-cache/src/tiered/moon.pkg","modules/nop-cache/src/tiered/README.mbt.md","modules/nop-cache/src/tiered/tiered_test.mbt","modules/nop-cache/src/tiered/tiered.mbt","moon.work"]


## Independence Record

- Plan author: lead · Plan review: wi3kr-plan-reviewer · Executor: wi3kr-executor · 复审: wi3kr-reverifier · Closure audit: wi3kr-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-0400-wi3-nop-cache-plan-1-5f9e2d81 to wi3kr-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-0400-wi3-nop-cache-plan-1-5f9e2d81
  （3 项必需修正后通过：①REQUIRED——两级/多级缓存补入（TieredCache miss-promotion+分层写入+近层优先测试，纯逻辑组合满足职责行）；②REQUIRED——穿透/雪崩防护最小形式：显式负缓存（Option 值变体，不与 null-not-write 契约冲突）+ ttl_jitter 配置字段（时钟注入抖动测试）；singleflight 单线程退化=重入裁决已覆盖（声明即可）；深度形式（布隆/分布式 singleflight）→ Deferred；③REQUIRED——noop 包移除（Evidence 5 族无 noop；getConfig()==null 属 Ehcache/Hazelcast 面），5 族映射表+README 降级注记即足；advisory——put_if_absent 失败方回读断言纳入。其余证实：单线程重入裁决 sound（CacheReentrantError 可测正确、多线程单一胜者=宿主面与指南 §6 错误表吻合）、时钟注入可测、stats 对齐 LocalCache metrics、moon.work 第 13 member、pub(open) trait 工具链约束意识、Independence Record 互异。）

## Execution

- Executor: wi3kr-executor
- Executed: 2026-12-28（冷启动独立执行）

- **Phase 1 contract 包 + local 算法**：新 module `modules/nop-cache/`（moon.mod §4.4：`entropy-cloud/nop-cache@0.1.0`、`source = "src"`、`repository = ""`、`license = "MIT"`、`preferred_target = "wasm"`、显式 `import { "entropy-cloud/nop-core@0.1.0" }`）+ module README.mbt.md（Evidence §3 五族保真/降级表 + 热刷新历史坑注记 + singleflight 重入裁决说明）+ `moon.work` 第 13 member。`src/contract/`：`Cache` trait 四方法面（`pub(open)`）+ `CacheStats` + `CacheConfig`（maximum_size/expire_after_write/expire_after_access/ttl_jitter 裁决②）+ `CacheError` 域 suberror；INV-C1 载 trait 单态化工具链裁决（**偏差①**：moon 0.1.20261207 不支持泛型 trait 声明——`trait Cache[K, V]`/方法级泛型均 parse error，实测——契约 trait 单态化为 `[String, @value.Value]` 契约实例（nop-core `Value` 动态值出口），算法结构体保持全泛型 `[K, V]`、四方法以同名 pub 泛型方法承载全实例语义、trait impl 委托）+ 负缓存 `Cache[K, Option[V]]` 文档模式（裁决②穿透防护：loader 外层 None 不写入、`Some(None)` 写负条目，与 null-not-write 不冲突）；5 test（config 默认、stats 零起点、suberror 可判别、`pub(open)` 开放性证明——测试内本地类型 `MemCache` impl + 四方法语义烟测、负缓存 loader 形类型面）。`src/local/`：`LruCache`（访问序驱逐）+ `LfuCache`（频率驱逐、同频最旧访问序）+ `TtlCache`（写/访问过期、时钟注入 `now : () -> Int`、确定性 `jitter : () -> Int` 施加于过期点、`from_config` 接线——struct 字面量直传 Option，工具链可选参数显式 Option 传参不合法）；14 test：put_if_absent 首 true 后 false + 失败方回读、compute_if_absent 单一胜者（absent loader 恰一次/seen_key、existing 不执行 loader、null-not-write + miss 计数）、重入显式 `CacheReentrantError`（Lru+Lfu）、负缓存运行期语义（负条目写入后不再穿透 + 对照外层 None）、LRU 容量边界 + 0 容量 maximumSize=0 同形 + 访问序、LFU 频率 + 同频 tie-break + 容量边界、TTL 写后过期边界 + 永久面、jitter 恒值注入边界（10 存活/15 过期 vs jitter=0 对照）+ 访问滑动续期 + from_config、TTL compute 契约复测 + 过期后重载 + stats 四元组。
- **Phase 2 tiered + 全树验证（noop 包按裁决③移除——`src/noop` 目标空转，5 族映射表 + README 降级注记替代）**：`src/tiered/`：`TieredCache`（near=L1/far=L2 注入 `&@contract.Cache`）——get 近层优先 + L2 hit promote 回填 L1、put/put_if_absent/compute_if_absent write-through 两层、put_if_absent 胜者判定近层优先 + L2 胜者 promote + 失败方回读、组合级 CacheStats、重入守卫；7 test：近层优先调用序（共享 log 探针 `["L1:get"]` / `["L1:get", "L2:get", "L1:put"]`——promotion 落层面在案）、miss-promotion 回填后仅 L1 命中 + 组合 hits、write-through 两层同写 + puts/misses、put_if_absent 三路（L1 有败不触 L2/双无胜两层写/L2 有败回填）、compute_if_absent 分层命中不执行 loader + 双 miss 单次 loader + None 两层不写、组合面重入显式报错、LruCache(L1)+LruCache(L2) 契约实例集成（L2 驱逐后 L1 副本存活 + 组合统计）。owner doc：module map §6.1 `nop-cache` 行 →「已提升为正式 module」。
- **发布要件**：三包 INV 注释头（contract INV-C1 含 trait 单态化/单线程重入/负缓存模式裁决；local INV-L1 算法面/容量边界/TTL 语义；tiered INV-T1 两级组合裁决①）+ README.mbt.md ×3 + module README（5 族保真/降级表 + singleflight 说明）+ `moon info` 三包 mbti 重生成（gitignored 生成面）。
- **验证记录（实跑，2026-12-28）**：`moon check --deny-warn` exit 0、`--target all` exit 0、`moon fmt --check` exit 0、`moon test --target all` exit 0——全树 wasm **636** / wasm-gc **597（593+4 unsupported）** / js **599** / native **641（639+2 unsupported）**（WI2 基线 610/571+4/573/615+2 零回退零失败，各后端 +26）。成员级 `cd modules/nop-cache && moon test --target all` 四后端全绿；包级 contract 5 / local 14 / tiered 7 = **26 新增测试**（各后端一致）。`moon info` 重生成无源面漂移；age-docs 三检查 exit 0；`check-plan-receipt-format` exit 0；`plan-status --check` exit 0（pending-reverify 符合预期）；`git diff examples/` 为空——原型未动；nop-serialization/nop-vfs/Nop 侧零触碰。
- **偏差注记**：①契约 trait 单态化 `[String, @value.Value]`（泛型 trait 工具链不支持，实测 parse error；泛型算法面保全，contract README 载裁决口径）——比计划 `Cache[K, V]` 草图字面收窄实例面；②noop 包按 Draft Review 裁决③移除（Phase 2 `src/noop` 目标空转，5 族映射表 + README 降级注记替代）；③工具链事实族：顶层泛型函数 `fn[T] name`、黑盒测试包 `@pkg.` 限定 + `import {...} for "test"`、闭包按值捕获 `let mut`（注入时钟以 `Array[Int]` 单元承载）、`} : T` 后置注解非法、可选 labeled 参数显式 Option 传参不合法。


- 2026-12-28：复审 pass #reverify-wi3kr-reverifier-1-a32c25ec（wi3kr-reverifier 冷启动独立，零编辑）：①TieredCache miss-promotion/write-through/near-first ordering（共享 log 探针断言）+ put_if_absent 三路 + loser 回读 ✓；②负缓存 Option 变体三处一致不违 null-not-write、ttl_jitter 确定性注入测试（jitter=0 对照）、singleflight=重入裁决覆盖 ✓；③无 noop、5 族映射表含热刷新历史坑注记 ✓；原子契约 substance 全过（loader 计数/既有不加载/null 不写/重入错；LRU 容量+0 容量+访问序、LFU tie→最旧、TTL 边界+滑动续期；stats 四元组）✓；偏差①独立复证（/tmp scratch 实跑泛型 trait Parse error 3002，契约 [String,Value] 委托 + 算法结构体全泛型）✓；门禁复跑全 exit 0（wasm 636/wasm-gc 593+4/js 599/native 639+2；包级 5/14/7）；snapshot payload=a32c25ec… base=a851d443… 与回执定点一致。
## Closure
- dispatch audit #audit-20261228-2026-12-28-0400-wi3-nop-cache-plan-1-2c7ea940 to wi3kr-closure-auditor
- accepted #audit-20261228-2026-12-28-0400-wi3-nop-cache-plan-1-2c7ea940: 2026-12-28 收口验收 pass（wi3kr-closure-auditor 冷启动独立审计，异于 plan author/reviewer/executor/reverifier）。实质抽检：TieredCache 近层优先（共享 log 探针断言）+ miss-promotion 回填 + write-through 测试源码核实；负缓存 Cache[K, Option[V]] Option 变体（INV-C1/contract README/local 测试三处一致、不违 null-not-write）+ ttl_jitter 确定性注入测试（jitter=0 对照）核实；无 src/noop、module README 5 族保真/降级表（含热刷新历史坑注记）、trait 单态化偏差①（contract README + INV-C1 双处裁决口径）核实。回执核验：pass 行 payload=cb3036a5… 一致、proof 行 regex 合规、复审回执 #reverify-wi3kr-reverifier-1-a32c25ec 在 Execution、Executor=wi3kr-executor、Independence Record 互异、日志 WI3 节在案；plan-status --check exit 0、check-plan-receipt-format exit 0。快照复算：18 dirty paths → payload=cb3036a5… base=a851d443… paths=[18] 与 proof 行逐项一致。复跑全绿：moon check/fmt exit 0、local 14/14 tiered 7/7（--target js）、age-docs 三检 exit 0。路线图 WI3 勾选为 commit 后 payload-excluded 状态面操作。payload=6c78734ed986574ed3c8c462d36b6f8f9d3d253053cb794d0838d387628a2fff ownership=whole-files



## Deferred But Adjudicated

（W-TinyLFU 完整算法 → 降级声明；Redis/Hazelcast/Ehcache → 宿主 FFI；热刷新 → 宿主；分布式原子 → 宿主分布式缓存面）
