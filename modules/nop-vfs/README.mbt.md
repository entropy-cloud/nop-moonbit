# nop-vfs

`entropy-cloud/nop-vfs` 是 nop 平台 MoonBit 移植的分层虚拟文件系统 module：纯函数路径归一化 + 内存资源存储 + delta 前缀路由 + 显式租户前缀 + `_module` 模块标记投影/多模块冲突拒绝 + 资源缓存条目刷新/失效契约面，组合成 `Tenant → Delta → Base` 的分层解析面（对应 Java `io.nop.core.resource` VFS 契约面）。

## 包布局（`source = "src"`）

- `path`（`entropy-cloud/nop-vfs/path`）：纯函数路径归一化——`/` 前缀校验、`.`/`..` 解析、重复分隔符压缩、反斜杠→正斜杠、`..` 越出根显式 `VfsBadPath`（INV-R1）；`VfsError` 域 suberror 定义于此，全 module 共用（WI2 增量：`VfsDuplicateResource` 同路径多模块冲突，Java `duplicate-vfs-resource` 对应）。
- `store`（`entropy-cloud/nop-vfs/store`）：`ResourceStore` trait（read/exists/list 最小面）+ `InMemoryResourceStore` 实现（Map 承载，写路径归一化，重复 mount 报 `VfsIsMount`，`clear_all` 整体清空）+ `OverrideResourceStore` 包裹（first=override 命中遮蔽 base、未命中回落；list 按名合并 first 优先去重——Java OverrideResourceStore 包裹语义）。
- `delta`（`entropy-cloud/nop-vfs/delta`）：`DeltaResourceStore`——`/_delta/{app,product,platform}/` 前缀路由逐层尝试，先命中先返回（覆盖语义，未命中层不干扰），全未命中透传 wrapped base store（INV-R2）。
- `tenant`（`entropy-cloud/nop-vfs/tenant`）：`tenant_path` 纯函数 + `TenantStore` wrapper——租户隔离为显式路径前缀 `/tenant:<id>/…` 组合，非全局状态（INV-R3；Java `ResourceTenantManager` ThreadLocal 形态标注为宿主面降级）。
- `module`（`entropy-cloud/nop-vfs/module`，WI2 增量）：`_module` 标记投影——moduleId/moduleName 提取、`ModuleResourceRegistry` 同路径多模块冲突显式拒绝（`/_module` allow-duplicate 例外 + `check_duplicate` 配置位投影）、`discover_modules` 启禁用投影 + 同名 first-match（Java `ModuleManager`/`CoreInitialization` CFG_MODULE_ENABLED/DISABLED 投影）。
- `cache`（`entropy-cloud/nop-vfs/cache`，WI2 增量）：`ResourceCacheEntry` 刷新/失效可观察契约面——`is_refresh_enabled` 注入单调时钟阈值判定（Java `ResourceCacheEntry.isRefreshEnabled` 判定结构）、`invalidate` 失效标记 + 取值显式 `VfsNotFound`（非文件监听——监听为宿主面 Non-Goal）。
- `vfs`（`entropy-cloud/nop-vfs/vfs`）：组合入口 `LayeredVfs`——`TenantStore(DeltaResourceStore(OverrideResourceStore(override, InMemoryResourceStore)))` 装配 + `get_raw_resource`/`exists`/`list` 门面；有效查找形 `/tenant:<id>/_delta/app/<path> → /tenant:<id>/_delta/product/<path> → /tenant:<id>/_delta/platform/<path> → /tenant:<id>/<path>`；base 层内部 override 命中遮蔽 in-memory base（dir-override-vfs 注入闭包挂载：宿主目录快照 = 闭包提供，重挂载先整体清空）+ `discover_modules` 发现门面。

依赖方向：`store`/`delta`/`tenant`/`module`/`cache`/`vfs` 均依赖 `path`（error 域 + 归一化）；`delta`/`tenant`/`module`/`vfs` 面向 `store` 的 trait 编程；module 显式 `import entropy-cloud/nop-core@0.1.0`（module map §6.1 dep；本期六包未消费其面——包级依赖经 `path` 包内聚承载，保留 module 图谱一致性，与 nop-security/nop-jpath 披露口径统一）。无真实文件系统 IO，四后端可用。

## 契约来源

- Evidence 裁决与不变量（INV-R1 路径归一化 / INV-R2 delta 层叠 / INV-R3 租户显式前缀；V1 分层 trait 组合裁决，V2 if-chain 否决、V3 全量接口推迟）：`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` §2/§4。
- 跨层组合语义（租户前缀包裹 delta+base 空间，有效查找路径形钉定）、`VfsError` 裸 suberror 携带归一化路径（不引入 ErrCtx）：本计划 Draft Review Record 裁决①②。
- 包命名与发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §3/§4/§6；module 拆分与依赖边：`docs/architecture/nop-moonbit-module-map.md` §6.1 行 `nop-vfs`。

## 与 Java `IVirtualFileSystem` 的保真 / 降级

| 契约面 | Java 形态 | 本 module 形态 | 判定 |
| --- | --- | --- | --- |
| 资源查找/挂载 | `IVirtualFileSystem extends IResourceManager`（:21） | `ResourceStore` trait read/exists/list + `LayeredVfs` 门面 | 保真（V1 同构组合） |
| in-memory 层 | `VirtualFileSystem` in-memory mount（:38/:42） | `InMemoryResourceStore`（Map） | 保真 |
| delta 层叠 | `DeltaResourceStore` `/_delta/<layerId>` 前缀路由（:37-38 注释 + :139-142 循环） | `DeltaResourceStore` app→product→platform 逐层，先命中先返回 | 保真（INV-R2） |
| 外部覆盖目录 | `dir-override-vfs` → `LocalResourceStore` 包 `OverrideResourceStore`（DeltaResourceStoreBuilder.java:84-87 + ResourceHelper.java:1122） | 注入闭包快照装载 `OverrideResourceStore`（override 遮蔽 base、未命中回落；真实目录 IO = 宿主闭包） | 保真（包裹语义）；**真实目录 IO 降级为宿主注入闭包** |
| 同路径多模块冲突 | `check-duplicate-vfs-resource` + `ERR_RESOURCE_DUPLICATE_VFS_RESOURCE`（DeltaResourceStoreBuilder.java:149-151/:226-228 + CoreErrors.java:574） | `ModuleResourceRegistry` → `VfsDuplicateResource` | 保真（`/_module` allow-duplicate 例外 :277-278） |
| `_module` 模块发现/启禁用 | `findAll("*/*/_module")` + CFG_MODULE_ENABLED/DISABLED（ModuleManager.java:76-90 + CoreInitialization.java:273-277） | `discover_modules` 扫描 + 启/禁用名单投影 + 同名 first-match | 保真（投影形） |
| 资源缓存刷新/失效 | `ResourceCacheEntry.isRefreshEnabled`（:149-154） | `ResourceCacheEntry` 注入时钟阈值判定 + `invalidate` 失效标记 | 保真（判定结构，契约级） |
| 租户隔离 | `ResourceTenantManager` ThreadLocal（:70） | 显式 `/tenant:<id>/` 路径前缀组合（`tenant_path`/`TenantStore`） | 形态迁移保真；隐式线程局部承载**降级为显式前缀**（裁决面，INV-R3） |
| namespace handler | `registerNamespaceHandler`（:29）注册协议分派 | 未移植 | **宿主面降级声明**（Non-Goal；路径面已覆盖协议前缀语义的最小子集） |
| classpath 资源集 | classpath 扫描资源集合 | 未移植 | **宿主面降级声明**（依赖宿主 IO/类加载模型） |
| 文件监听/watch | `resource/watch/*` | 未移植 | **宿主面降级声明**（Non-Goal；刷新/失效仅契约级投影） |
| 缓存/监听面 | `IRefreshable`/watch/refresh/history | 未移植 | **宿主面降级声明**（依赖宿主事件循环，V3 推迟裁决） |
| 真实文件系统 IO | 本地文件/jar/URL resource 实现 | 仅内存实现 | **宿主面降级声明**（宿主桥接后续 WI） |
| 错误面 | Java 异常层级 | `VfsError` 裸 suberror 携带归一化路径，`raise` 受检传播（裁决②，不引入 ErrCtx） | 形态迁移保真 |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                 # workspace 全树四后端
cd modules/nop-vfs && moon test --target all   # 成员级四后端
```
