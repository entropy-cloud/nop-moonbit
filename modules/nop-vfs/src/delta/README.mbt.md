# delta — DeltaResourceStore 前缀路由（INV-R2）

`entropy-cloud/nop-vfs/delta` 实现 delta 层叠覆盖语义：`/_delta/{layerId}` 前缀路由、逐层尝试、先命中先返回、未命中层不干扰、全未命中透传 wrapped base。

## 解析顺序（Java 行号证据）

Java 侧裁决依据 `DeltaResourceStore.java`：

- **第 37-38 行注释**：delta 路径形 `/_delta/<layerId><path>`；层序即覆盖优先级。
- **第 139-142 行循环**：按层 id 顺序逐层探测，上层命中即胜出且未命中层不干扰（first-hit-wins）。

本包落地面（INV-R2）：

1. 对归一化入径 `p`，按层序（默认 `app → product → platform`，可用 `layers~` 覆写，首层最高）逐层探测。
2. **租户前缀敏感（本计划裁决①）**：`p` 带 `/tenant:<id>` 前缀时 delta 候选为 `/tenant:<id>/_delta/<layerId><rest>`（delta 前缀插在租户段之后——租户前缀包裹 delta+base 空间）；无租户前缀时为裸形 `/_delta/<layerId><p>`。
3. 层候选在 base 命中即读取返回；全层未命中 → base 原路径 `p` 直查；仍未命中显式 `VfsNotFound`（携带归一化路径）。
4. `list` 清单面透传 wrapped base（delta 覆盖不改写目录清单——最小面裁决，见保真/降级表）。

## 契约来源

- INV-R2 与 Java 行号：`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` §2（:37-38/:139-142）。
- 租户前缀包裹形（有效查找 `/tenant:<id>/_delta/app/<path> → … → /tenant:<id>/<path>`）：本计划 Draft Review Record 裁决①。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| delta 路径形 | `/_delta/<layerId><path>`（:37-38） | `delta_path` + 层候选产出口径 | 保真 |
| 层序覆盖 | 逐层循环先命中先返回（:139-142） | `layers` 数组层序 + first-hit-wins | 保真（测试钉定 app>product>platform>base） |
| 租户 × delta 组合 | 扁平路径空间内前缀叠加 | 同构前缀组合（租户段后插 delta 段） | 保真（裁决①路径形） |
| 目录清单 | children 含 delta 命中合并 | 透传 base 清单 | 显式降级（最小面） |
