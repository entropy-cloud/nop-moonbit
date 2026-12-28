# cache — 资源缓存条目刷新/失效可观察契约（WI2 增量）

`entropy-cloud/nop-vfs/cache` 承载资源缓存条目的**契约级**刷新/失效面
（非文件监听——文件监听为宿主面，Non-Goal）。

## 职责

- **ResourceCacheEntry**：`last_load_time` + 值承载；`is_refresh_enabled(now, refresh_min_interval_ms)`
  = `now - last_load_time > interval`（Java `ResourceCacheEntry.isRefreshEnabled`，
  ResourceCacheEntry.java:149-154 判定结构逐形对应；时钟为注入的纳秒单调值，非 epoch——
  上游 R4-32 单调时钟注记同口径）；`invalidate` 失效标记（取值显式 `VfsNotFound`）。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 刷新判定 | `isRefreshEnabled(refreshMinInterval)`（:149-154） | 注入时钟阈值判定 | 保真（判定结构） |
| 失效标记 | 监视器内 `object = null` | `invalidate` + 取值显式报错 | 形态迁移保真 |
| 文件监听/watch | `resource/watch/*` | 未移植 | 宿主面降级（Non-Goal） |
