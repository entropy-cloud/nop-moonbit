# nop-vfs

`entropy-cloud/nop-vfs` 是 nop 平台 MoonBit 移植的分层虚拟文件系统 module：纯函数路径归一化 + 内存资源存储 + delta 前缀路由 + 显式租户前缀，组合成 `Tenant → Delta → Base` 的分层解析面（对应 Java `io.nop.core.resource` VFS 契约面）。

## 包布局（`source = "src"`）

- `path`（`entropy-cloud/nop-vfs/path`）：纯函数路径归一化——`/` 前缀校验、`.`/`..` 解析、重复分隔符压缩、反斜杠→正斜杠、`..` 越出根显式 `VfsBadPath`（INV-R1）；`VfsError` 域 suberror 定义于此，全 module 共用。
- `store`（`entropy-cloud/nop-vfs/store`）：`ResourceStore` trait（read/exists/list 最小面）+ `InMemoryResourceStore` 实现（Map 承载，写路径归一化，重复 mount 报 `VfsIsMount`）。
- `delta`（`entropy-cloud/nop-vfs/delta`）：`DeltaResourceStore`——`/_delta/{app,product,platform}/` 前缀路由逐层尝试，先命中先返回（覆盖语义，未命中层不干扰），全未命中透传 wrapped base store（INV-R2）。
- `tenant`（`entropy-cloud/nop-vfs/tenant`）：`tenant_path` 纯函数 + `TenantStore` wrapper——租户隔离为显式路径前缀 `/tenant:<id>/…` 组合，非全局状态（INV-R3；Java `ResourceTenantManager` ThreadLocal 形态标注为宿主面降级）。
- `vfs`（`entropy-cloud/nop-vfs/vfs`）：组合入口 `LayeredVfs`——`TenantStore(DeltaResourceStore(InMemoryResourceStore))` 装配 + `get_raw_resource`/`exists`/`list` 门面；有效查找形 `/tenant:<id>/_delta/app/<path> → /tenant:<id>/_delta/product/<path> → /tenant:<id>/_delta/platform/<path> → /tenant:<id>/<path>`。

依赖方向：`store`/`delta`/`tenant`/`vfs` 均依赖 `path`（error 域 + 归一化）；`delta`/`tenant`/`vfs` 面向 `store` 的 trait 编程；module 显式 `import entropy-cloud/nop-core@0.1.0`（module map §6.1 dep；本期五包未消费其面——包级依赖经 `path` 包内聚承载，保留 module 图谱一致性，与 nop-security/nop-jpath 披露口径统一）。无真实文件系统 IO，四后端可用。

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
| 租户隔离 | `ResourceTenantManager` ThreadLocal（:70） | 显式 `/tenant:<id>/` 路径前缀组合（`tenant_path`/`TenantStore`） | 形态迁移保真；隐式线程局部承载**降级为显式前缀**（裁决面，INV-R3） |
| namespace handler | `registerNamespaceHandler`（:29）注册协议分派 | 未移植 | **宿主面降级声明**（Non-Goal；路径面已覆盖协议前缀语义的最小子集） |
| classpath 资源集 | classpath 扫描资源集合 | 未移植 | **宿主面降级声明**（依赖宿主 IO/类加载模型） |
| 缓存/监听面 | `IRefreshable`/watch/refresh/history | 未移植 | **宿主面降级声明**（依赖宿主事件循环，V3 推迟裁决） |
| 真实文件系统 IO | 本地文件/jar/URL resource 实现 | 仅内存实现 | **宿主面降级声明**（宿主桥接后续 WI） |
| 错误面 | Java 异常层级 | `VfsError` 裸 suberror 携带归一化路径，`raise` 受检传播（裁决②，不引入 ErrCtx） | 形态迁移保真 |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                 # workspace 全树四后端
cd modules/nop-vfs && moon test --target all   # 成员级四后端
```
