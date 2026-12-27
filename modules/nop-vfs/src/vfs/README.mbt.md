# vfs — LayeredVfs 组合入口（Tenant → Delta → Base）

`entropy-cloud/nop-vfs/vfs` 是分层 VFS 的装配与门面：`InMemoryResourceStore`（Base）→ `DeltaResourceStore`（delta 前缀路由）→ 显式租户前缀组合 → `get_raw_resource`/`exists`/`list` 门面（对应 Java `IVirtualFileSystem.getRawResource`）。

## 有效查找形（本计划裁决① 钉定）

```
/tenant:<id>/_delta/app/<path>
→ /tenant:<id>/_delta/product/<path>
→ /tenant:<id>/_delta/platform/<path>
→ /tenant:<id>/<path>
```

租户前缀包裹 delta+base 空间（同构于 Java「扁平路径空间内 /_delta 前缀路由 + /tenant:<id> 包裹」的前缀组合）。跨层组合测试按**精确有效路径形**在 base 空间预置哨兵并逐层断言命中顺序（`vfs.mbt` 内联测试），同时断言未被 `/tenant:<id>` 包裹的共享裸条目对租户查找不可见（隔离）。

## 写入 / 读取面

- `mount_base`/`mount_delta`/`mount_raw`：写入 base 共享空间（未租户化）；delta 层条目形 `/_delta/<layerId><path>`，租户可见性由查找侧前缀组合决定。
- `get_raw_resource(tenant_id, path)`/`exists`/`list`：每次调用显式传 tenant_id（无全局租户状态，INV-R3），经 `TenantStore(tenant_id)` 组合后沿 delta 层序解析。

## 契约来源

- V1 组合裁决与门面（IVirtualFileSystem :21/:29/:38/:42）：`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` §4。
- 有效查找路径形：本计划 Draft Review Record 裁决①。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| getRawResource | :21 接口 | `get_raw_resource` 门面 | 保真 |
| namespace handler | `registerNamespaceHandler`（:29） | 未移植 | **宿主面降级声明**（Non-Goal） |
| classpath 资源集 | classpath 扫描集合 | 未移植 | **宿主面降级声明** |
| 缓存/监听面 | `IRefreshable`/watch/history | 未移植 | **宿主面降级声明**（V3 推迟） |
| 真实文件系统 IO | 本地文件/jar/URL | 仅内存 | **宿主面降级声明** |
