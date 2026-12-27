# algo — 核心图算法（INV-G3~G6）

`entropy-cloud/nop-graph/algo` 落地上游四算法（只读探针 `nop-graph-core/algorithm/` 逐文件对齐）。

## 职责

- **BFS**（`Bfs.java` / `BfsResult.java`）：`traverse`（可达集不含起点；max_depth <= 0 空集）、`traverse_with_depth`（含起点 depth 0）、`BfsResult::get_depth`（未达/未知 → -1）。
- **PageRank**（`PageRank.java`，Draft Review 裁决①）：`DAMPING_FACTOR = 0.85` 常量；`compute` **固定 iterations 次幂迭代、无收敛检查**（上游 CONVERGENCE_THRESHOLD 声明未用的实态；收敛变体须显式偏差注册，本期不落）；悬挂重分配 `(1-d)/n + d·danglingSum/n`；出度迭代前一次预计算（5.6-W-07）；入边源不在 nodes 集跳过（上游 containsKey 语义）。
- **Tarjan SCC**（`TarjanSCC.java`）：`compute_scc` 迭代式（显式帧栈）+ 子树回传 lowLink 合并（上游 audit G11-15-01）+ 根判定弹栈成组。
- **拓扑排序**（`TopologicalSort.java`，裁决②）：`topological_sort` Kahn；**环判 = 结果数 ≠ 节点数 → `CycleDetected`**（裁决④错误面）。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| BFS 三面 | traverse/traverseWithDepth/traverseFiltered | traverse/traverse_with_depth（Filtered 面由 path 包 `execute` 承载） | ✅ 保真（Filtered 移交 path） |
| PageRank 迭代 | 固定 iterations、无收敛检查 | 同 | ✅ 忠实上游实态 |
| PageRank 预计算 | getOutEdges(node).size() 一次 | 出度迭代前一次预计算（`out_degree` 直达面辅助） | ✅ 保真 |
| Tarjan 迭代化 | 显式调用栈 | 显式帧栈 + 回传帧 | ✅ 保真 |
| Kahn 环判 | 结果数 ≠ 节点数 → IllegalArgumentException | 同 → `CycleDetected` | ✅ 保真（错误面重指向） |
| 入参校验 | IllegalArgumentException | `InvalidArgument` | ✅ 保真（错误面重指向） |
