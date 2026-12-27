# nop-graph

`entropy-cloud/nop-graph` 是 nop 平台 MoonBit 移植的图底座 module：通用图模型（String 节点 id + 有向边 + InMemoryGraph）+ 核心图算法（BFS / PageRank / Tarjan SCC / Kahn 拓扑排序）+ hop 约束过滤遍历（PathQuery execute）。纯泛型算法底座，**零 module 依赖**（module map 上游行「—」；WI3 零依赖先例）。

## 上游来源（只读探针，逐文件）

- `nop-graph/nop-graph-api`：`IGraph.java`（只读有向图接口，节点 String id）、`Edge.java`（sourceId/targetId/weight/type 值语义四字段）、`PathQuery.java`（纯配置 + `MAX_HOPS_LIMIT = 16`）、`BfsResult.java`（reachable + depth，getDepth 缺省 -1）。
- `nop-graph/nop-graph-core`：`impl/InMemoryGraph.java`（幂等 addNode、隐式补节点、防御拷贝读面、Set<Edge> 计数）、`algorithm/Bfs.java`（traverse 不含起点 / traverseWithDepth）、`algorithm/PageRank.java`（damping=0.85 常量、固定 iterations 无收敛检查、悬挂重分配、出度一次预计算 5.6-W-07）、`algorithm/TarjanSCC.java`（迭代式 + 子树回传 lowLink）、`algorithm/TopologicalSort.java`（Kahn；环判 = 结果数 ≠ 节点数）、`algorithm/PathQueryExecutor.java`（execute：全局 visited 首达剪枝、被过滤节点不可穿越、minHops 生效）。

## 包布局（`source = "src"`）

- `core`（`entropy-cloud/nop-graph/core`）：`Edge` 值语义四字段 + `Graph` 契约 trait（get_out_edges/get_in_edges，`pub(open)`）+ `InMemoryGraph`（插入序节点集、追加序边表、`out_degree` 出度直达面）+ `GraphError` suberror（`InvalidArgument` / `CycleDetected` / `HopLimitExceeded`——保留族真实错误面，非 NopGraphErrors，Draft Review 裁决④）。INV-G1/G2。
- `algo`（`entropy-cloud/nop-graph/algo`）：`traverse` / `traverse_with_depth`（BFS，INV-G3）、`compute`（PageRank，INV-G4，裁决①逐项钉定）、`compute_scc`（Tarjan SCC 迭代式，INV-G5）、`topological_sort`（Kahn + CycleDetected，INV-G6）。
- `path`（`entropy-cloud/nop-graph/path`）：`PathQuery` 不可变 builder（with_edge_type/with_min_hops/with_max_hops/with_node_filter）+ `execute` hop 约束过滤遍历（INV-G7，Draft Review minor 裁决）。

依赖方向：`algo`/`path` → `core`；无其他依赖，四后端可用。

## 保真 / 降级表

| 上游文件 | Java 形态 | 本 module 面 | 判定 |
| --- | --- | --- | --- |
| `IGraph.java` | 只读有向图接口，节点 String id | `Graph` trait（单态 trait = 上游实态；泛型 trait 工具链不支持，WI3 偏差①先例） | ✅ 保真 |
| `Edge.java` | sourceId/targetId/weight/type；attrs 可变扩展（volatile 发布可见性） | `Edge` 四字段值语义；attrs = 调用方/宿主面（算法不读取的领域载荷，本包不承载可变载荷）；attrs 并发可见性契约 = 宿主面 | ✅ 拓扑/值语义保真；attrs/并发 = 宿主 |
| `InMemoryGraph.java` | HashMap + LinkedHashSet + synchronized 结构级线程安全 | `InMemoryGraph`（插入序节点集、追加序边表、`edge_count` 值去重）；线程安全 = 宿主面 | ✅ 单线程面保真；并发 = 宿主降级 |
| `Bfs.java` / `BfsResult.java` | traverse（不含起点）/ traverseWithDepth / getDepth default -1 / maxDepth<=0 空集 | `traverse` / `traverse_with_depth` / `BfsResult::get_depth`（-1）/ 同边界 | ✅ 保真 |
| `PageRank.java` | damping=0.85 常量、固定 iterations 幂迭代（CONVERGENCE_THRESHOLD 声明未用）、悬挂重分配 `(1-d)/n + d·danglingSum/n`、出度一次预计算（5.6-W-07） | `DAMPING_FACTOR = 0.85` 常量、`compute(nodes, iterations)` 固定循环无收敛检查、同悬挂公式、出度迭代前一次预计算；收敛变体不落（裁决①，注册即须显式偏差） | ✅ 忠实上游实态 |
| `TarjanSCC.java` | 迭代式强连通分量 + 子树回传 lowLink（G11-15-01） | `compute_scc` 显式帧栈 + 回传帧合并 | ✅ 保真 |
| `TopologicalSort.java` | Kahn；`result.size() != nodes.size()` → IllegalArgumentException | `topological_sort`；环判同 → `CycleDetected`（裁决②④） | ✅ 保真（错误面重指向） |
| `PathQuery.java` | 纯配置；minHops=1/maxHops=3 默认；setMaxHops ∈ [1, MAX_HOPS_LIMIT=16]；链式 setter 返回 this | `PathQuery` 不可变 builder（`with_*` 返回新配置——结构体可变字段面未采用）；校验面同（越界 `HopLimitExceeded` / `InvalidArgument`） | ✅ 语义保真（builder 形态适配） |
| `PathQueryExecutor.execute` | 受限 BFS：全局 visited 首达剪枝、被过滤节点不可穿越（start 例外）、minHops 生效、edgeType 出边过滤 | `execute` 同语义逐项 | ✅ 保真 |
| `PathQueryExecutor.findKShortestPaths` | k 最短路径（best-first + 路径局部访问 + 平局决胜） | 本期不落 | ⬇ Deferred（范围裁剪，见下） |
| `LabelPropagation.java` / `LeidenDetector.java` | 社区检测 | 本期不落 | ⬇ Deferred |
| `BetweennessCentrality.java` | 介数中心性（NopGraphErrors 两码所属族） | 本期不落（GraphError 面故不含 NopGraphErrors 码，裁决④） | ⬇ Deferred |
| `ImpactPropagator.java` | Impact 传播 | 本期不落 | ⬇ Deferred |
| `GraphDiffer.java` / `GraphExporter.java` | 图差异/导出 | 本期不落 | ⬇ Deferred |

## 契约来源

- Draft Review Record 裁决①②③④ + minor：`docs/plans/nop-kernel-runtime/2026-12-28-0600-wi5-nop-graph-plan.md`。
- 包命名与发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §3/§4；module 拆分与依赖边：`docs/architecture/nop-moonbit-module-map.md` §6.1 行 `nop-graph`。
- trait 单态化先例：`docs/plans/nop-kernel-runtime/2026-12-28-0400-wi3-nop-cache-plan.md` 偏差①（泛型 trait parse error 实测）。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                 # workspace 全树四后端
cd modules/nop-graph && moon test --target all   # 成员级四后端
```
