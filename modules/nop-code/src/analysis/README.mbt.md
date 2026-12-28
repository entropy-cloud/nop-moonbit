# analysis — 调用图 / 死代码补集 / 环与调用序（INV-N1~N7）

`entropy-cloud/nop-code/analysis` 消费 `@index.CodeIndex`，算法面 = **nop-graph 既有实现复用**（A3 封闭集）：`@core.InMemoryGraph` + `@algo.traverse_with_depth/compute_scc/topological_sort`；死代码 = 入口不可达补集（合成逻辑，非上游转写）。上游 `DeadCodeDetector`（Spring 注解/装饰器入口启发）与 nop-code-flow 全家族 = 降级/不在子集。

## 职责

- **INV-N1 图构建（`build_graph`）**：节点 = 单元 id；边 = **resolved** `CallEdge` 经 `add_edge_weighted(..., Some("calls"))`（unresolved 边不入图 → 未知 callee 天然排除出可达性）。
- **INV-N2/N3 可达性与死代码**：`reachable_units` 多入口 BFS 并集（`traverse_with_depth`，首达序去重；`MAX_DEPTH=64`，含起点 depth 0）；`dead_units` = 索引序下的不可达补集（入口由调用方显式给入——框架注解入口启发降级）。
- **INV-N5 环报告**：`cycle_report` = `compute_scc` 过滤成员数 > 1 的 SCC（组内排序稳定化）。
- **INV-N6 调用序**：`call_order` = `topological_sort`（含环索引 → nop-graph `CycleDetected` fail-loud；环场景用分面 API）。
- **INV-N7 综合面**：`analyze(index, entries, max_depth)` — 入口 id 校验（`EUnknownUnit` fail-loud）→ 图 → 可达/死代码/环/序一次产出（`AnalysisReport`）。执行流敏感分析不在子集；BFS 深度层（`get_depth` 面）即最小「调用深度」承载。

## 保真 / 降级（算法面）

| 面 | 上游形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 可达性 | 图遍历 | `traverse_with_depth` BFS 复用 | ✅ nop-graph 复用 |
| 死代码 | `DeadCodeDetector`（注解/装饰器入口模式） | 显式入口集不可达补集 | ⬇ 入口启发降级声明 |
| 环检测 / 调用序 | — | `compute_scc` / `topological_sort` 复用（可选面） | ✅ nop-graph 复用 |
| 执行流/流敏感（`ExecutionFlow`/`FlowDetector`） | nop-code-flow 全家族 | 不在子集；深度层最小面 | ⬇ 不在子集 |

测试见 `analysis_test.mbt`（链/孤儿/空入口/环/菱形/深度层/未知入口与未知 callee 排除/edge_type=calls）。
