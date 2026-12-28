# VFS、资源解析与缓存契约

> 何时读我：要移植 Nop 的虚拟文件系统/Delta 资源层、理解模块资源如何合并，或实现/对接缓存时。
> 证据：`~/app/nop-entropy/docs-for-ai/02-core-guides/vfs-and-resource-resolution.md`、`~/app/nop-entropy/docs-for-ai/03-modules/nop-commons-cache-contract.md`。`[S]` 官方文档。

## 1. VFS 是什么

`vfs-and-resource-resolution.md` 的默认结论 `[S]`：

1. VFS 是跨模块的**单一平坦命名空间**：所有 Maven 模块 `src/main/resources/_vfs/` 下的文件合并到统一虚拟路径空间，没有模块间隔离。
2. 路径解析顺序：**Tenant → Delta Layers（高优先级→低优先级）→ Base**。Base 内部再按 **外部覆盖目录 → VFS 索引 → Classpath 扫描 → libPaths → 当前项目源码** 合并。
3. 不同模块的 `_vfs` 下**不允许相同路径**（`_module` 文件除外）；默认抛 `NopException`，开发模式可降级为 INFO。
4. VFS 内容靠 **Classpath 扫描**发现（扫描所有 JAR 与 classpath 目录下的 `_vfs/`），不是手动注册。

物理布局：

```
src/main/resources/_vfs/
  _delta/{deltaDir}/{moduleId}/...     # Delta 覆盖层
  i18n/{en,zh-CN}/{module}.i18n.yaml
  dict/{category}/{name}.dict.yaml
  {moduleId}/                         # 模块根，如 nop/core
    _module                           # 模块标记（空文件，允许重复）
    beans/ orm/ model/ pages/ xlib/ auth/ xdef/ dialect/
```

## 2. 解析链

```
/nop/core/a.xml
  → 1. Tenant: /_tenant/{tenantId}/...
  → 2. Delta:  /_delta/{layer[0]}/...（最高）… /_delta/{layer[n]}/...（最低）
  → 3. Base:   外部覆盖目录 → VFS 索引 → Classpath 扫描 → libPaths → 当前项目源码
```

这是一个**分层资源覆盖**问题，与 Delta 合并是同一思想的两种形态（整文件覆盖 vs 结构合并）。

## 3. 缓存契约（ICache）

`nop-commons-cache-contract.md` 是 `io.nop.commons.cache` 的唯一权威描述 `[S]`：

| 方法 | 契约 | 默认实现 |
| --- | --- | --- |
| `putIfAbsent(K,V)` | check-then-act 原子：并发同 key 只有一个返回 true | `synchronized(this)`；性能敏感实现应覆写 |
| `computeIfAbsent(K, Function)` | 单一胜者：并发时只有一个写入生效，所有线程最终拿到同一个值；mapping 可能被执行多次但只有一个结果生效；返回 null 不写入 | 走 `putIfAbsent` 原子路径，失败方回读 |

5 类实现的差异 `[S]`：

- `LocalCache`：Caffeine（W-TinyLFU、有界、metrics），唯一支持 nop 侧 `maximumSize`/`expireAfter*` 配置与热刷新。
- `MapCache`：`ConcurrentHashMap`（session 级）。
- `NosqlCache`：委托 Redis。
- `EhcacheCache`：包 Ehcache 3；`computeIfAbsent` 无原子实现（走锁化 default）；`getConfig()` 恒 null，`refreshConfig()` 是**有意的空实现**。
- `HazelcastCache`：包 Hazelcast `IMap`；`putIfAbsent`/`computeIfAbsent` 服务端原子；`getConfig()` 恒 null。

另外：`EhcacheCache.getAndSet` 非原子（Ehcache 3 无原子 getAndPut）；调用方应以 `getConfig() == null` 判断该实现是否支持 nop 侧配置。`IConfigRefreshable` 由 IoC 容器在配置变化时反射调用——文档还记录了一个历史坑：刷新守卫曾判错对象导致热刷新在 IoC 部署中静默失效。

## 4. MoonBit 映射

| Nop/Java | MoonBit |
| --- | --- |
| `VirtualFileSystem` | `trait ResourceStore { read; exists; list }` + `LayeredVfs` 组合入口（`modules/nop-vfs`） |
| 路径分层（tenant/delta/base） | `TenantStore(DeltaResourceStore(OverrideResourceStore(override, InMemoryResourceStore)))` trait 组合；有效查找形 `/tenant:<id>/_delta/<layer><path> → … → /tenant:<id>/<path>` |
| Delta 层 | `DeltaResourceStore` `/_delta/<layerId>` 前缀路由，先命中先返回（复用 Delta 模型） |
| 外部覆盖目录（`dir-override-vfs`） | `OverrideResourceStore` 包裹（override 遮蔽 base、未命中回落）；目录快照由注入闭包提供——真实目录 IO = 宿主 FFI |
| 重复路径检测 | `ModuleResourceRegistry`：同路径多模块冲突显式 `VfsDuplicateResource`（`/_module` 结尾 allow-duplicate 例外；`check_duplicate` 配置位投影） |
| `_module` 模块发现/启禁用 | `discover_modules`：`*/*/_module` 扫描 + 启用/禁用名单投影 + 同名 first-match（app.module.yaml 解析/DI 装配 = 宿主 FFI） |
| 资源缓存刷新/失效 | `ResourceCacheEntry`：注入单调时钟阈值判定 `is_refresh_enabled` + `invalidate` 失效标记（文件监听 = 宿主 FFI） |
| `ICache[K,V]` | `trait Cache[K, V] { get; put; put_if_absent; compute_if_absent }` |
| Caffeine W-TinyLFU | 可移植的缓存算法（LRU/LFU/TTL）或简单 `Map` + 淘汰 |
| Redis/Hazelcast/Ehcache | 宿主 FFI |
| `IConfigRefreshable` | 显式 `fn refresh_config(self) -> Unit`（无反射） |

设计草图：

```moonbit
///|
pub trait ResourceResolver {
  resolve(Self, path : String) -> Resource?
}

///|
pub struct LayeredResolver {
  layers : Array[String] // 每层的根前缀，如 ["/_tenant/t1", "/_delta/app", "/_delta/default", ""]
}

///|
pub fn LayeredResolver::resolve(self : LayeredResolver, path : String) -> Resource? {
  for prefix in self.layers {
    match resolve_in_prefix(prefix + path) {
      Some(resource) => return Some(resource)
      None => ()
    }
  }
  None
}
```

缓存的核心算法（有界、TTL、淘汰）在 MoonBit 里是纯数据结构，完全可以单测；分布式缓存交给宿主。

## 5. 移植结论

| 部分 | 结论 |
| --- | --- |
| VFS 路径分层/解析顺序/重复检测 | ✅ 移植（纯逻辑） |
| Delta 资源覆盖 | ✅ 复用 Delta |
| 缓存算法与契约语义 | ✅ 移植（LRU/LFU/TTL/原子语义测试） |
| `_module` 发现/多模块冲突拒绝/缓存刷新失效契约 | ✅ 移植（`modules/nop-vfs` module/cache 包；目录快照/时钟注入式） |
| Classpath 扫描、文件 IO、模块装配（app.module.yaml/DI） | ❌ 宿主 |
| Redis/Hazelcast/Ehcache | ❌ 宿主 |

## 6. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 把 VFS 当真实文件系统 | 它是分层命名空间 |
| 忽略解析顺序 | Tenant → Delta → Base |
| 允许多个模块同路径 | 显式检测并报错 |
| 假设 `refreshConfig` 一定有效 | `getConfig() == null` 表示不支持 |
| 在 MoonBit 里实现 Redis | 宿主 FFI |
| 缓存不做并发语义说明 | 明确 putIfAbsent/computeIfAbsent 契约 |

## 7. 证据

- `~/app/nop-entropy/docs-for-ai/02-core-guides/vfs-and-resource-resolution.md`
- `~/app/nop-entropy/docs-for-ai/03-modules/nop-commons-cache-contract.md`
- `~/app/nop-entropy/nop-kernel/nop-commons/src/main/java/io/nop/commons/cache/`
- Delta 合并：`../01-parsing/delta-merge.md`
