# store — ResourceStore trait + 内存实现（V1 裁决）

`entropy-cloud/nop-vfs/store` 是分层组合的底座：资源存储最小 trait + 内存实现。

## 职责

- **ResourceStore trait**（`pub(open)`，read/exists/list 最小面）：V1 裁决的分层组合载体——层序/delta/租户语义经 trait 组合表达，不压平进单一实现（V2 if-chain 否决）。`pub(open)` 因本 module 的 delta/tenant/vfs 组合包需为本模块类型提供 impl（跨包 impl 需开放 trait，工具链实测）。
- **InMemoryResourceStore**：Map 承载的 Base 层默认实现（对应 Java VirtualFileSystem in-memory 层 :38/:42）。mount 覆盖写 + read 直查/归一化重试 + 未命中显式 `VfsNotFound`（原型 `InMemoryVfs` 提升）；list 为前缀目录下直接子路径清单（码点字典序——本版 core 的 `String` 内建序为长度优先，已显式实现 `lex_cmp` 对齐 Java 逐码点序，工具链事实）。

## 契约来源

- V1/V2/V3 裁决：`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` §4。
- 最小面 read/exists/list：本计划 Draft Review Record（V1 裁决「store trait 最小面」）。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 资源查找/挂载 | `IResourceManager`（`IVirtualFileSystem` :21 extends） | trait read/exists/list | 保真（最小面） |
| in-memory 层 | :38/:42 | Map 实现 | 保真 |
| 子资源清单 | children 扫描 | 直接子路径（非递归） | 最小面；递归/过滤延后 |
| watch/refresh/history | `IRefreshable` 等 | 未移植 | 宿主面降级（V3 推迟） |
