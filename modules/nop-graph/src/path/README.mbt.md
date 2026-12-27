# path — hop 约束过滤遍历（INV-G7）

`entropy-cloud/nop-graph/path` 对齐上游 `PathQuery.java`（纯配置）+ `PathQueryExecutor.execute`（受限 BFS 语义，Draft Review minor 裁决钉定）。

## 职责

- **PathQuery 纯配置**：`edge_type`（None = 不过滤）/ `min_hops`（默认 1）/ `max_hops`（默认 3）/ `node_filter`。上游链式 setter 返回 this → 本形态为**不可变 builder**（`with_*` 返回新配置）；校验面同上游：`min_hops < 1` / `max_hops < 1` → `InvalidArgument`，`max_hops > MAX_HOPS_LIMIT(16)` → `HopLimitExceeded`（裁决④错误面）。
- **execute**（上游 WI8/plan 2617 修复后实态）：全局 visited（BFS 首达即最短跳数，更长重复路径剪枝 → 线性复杂度）；被 node_filter 过滤节点**不进结果集且不可穿越**（硬切断，start 自身不受 filter 限制）；min_hops 生效；edge_type 过滤作用于出边。
- `findKShortestPaths`（k 最短路径）= 上游同文件范围裁剪，本期不落（module README Deferred 声明）。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 配置类型 | PathQuery 纯配置 + 链式 setter | PathQuery 不可变 builder（`with_*`） | ✅ 语义保真（形态适配） |
| hop 上限 | MAX_HOPS_LIMIT=16 + setMaxHops 校验 | `MAX_HOPS_LIMIT = 16` + `with_max_hops` 校验（越界 HopLimitExceeded） | ✅ 保真 |
| execute 遍历语义 | 首达剪枝 / 硬切断 / minHops / edgeType | 同语义逐项 | ✅ 保真 |
| k 最短路径 | findKShortestPaths | 本期不落 | ⬇ Deferred |
