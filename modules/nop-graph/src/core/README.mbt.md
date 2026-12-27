# core — 图模型契约（INV-G1/G2）

`entropy-cloud/nop-graph/core` 是图模型底座：`Edge` 值语义四字段（对齐上游 `Edge.java`）、`Graph` 只读有向图 trait（对齐 `IGraph.java`）、`InMemoryGraph`（对齐 `InMemoryGraph.java`）、`GraphError` 域 suberror。

## 职责

- **Graph trait**（`pub(open)`，get_out_edges/get_in_edges 最小两方法面）：单态 trait = 上游实态（上游 IGraph 无类型参数、节点 id String 钉定于 javadoc，Draft Review 裁决③）；工具链不支持泛型 trait 声明（WI3 偏差① parse error 先例）。`pub impl` 跨包可见（指南实证）。
- **InMemoryGraph**：幂等 `add_node`（Set 语义，保插入序）、`add_edge`/`add_edge_weighted`（隐式补两端节点、出/入边表追加序、自环允许）、读面防御拷贝、未知名空数组、`edge_count` 值语义去重（上游 Set<Edge> 面；出/入边表为追加序列表，平行边保留——上游 ArrayList 语义）、`out_degree` 出度直达面（PageRank 一次预计算支撑，上游 5.6-W-07）。
- **GraphError**（裁决④）：`InvalidArgument`（上游 IllegalArgumentException 入参校验面）/ `CycleDetected`（TopologicalSort 环判面）/ `HopLimitExceeded`（PathQuery maxHops 边界面）。NopGraphErrors 两码属 Deferred 介数族，不指向。
- Java `synchronized` 结构级线程安全 = 宿主面降级（MoonBit 单线程）；`Edge.attrs` 可变扩展载荷 = 调用方/宿主面（算法不读取；volatile 发布可见性契约 = 宿主面）。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 图接口 | `IGraph` 两方法 | `Graph` trait（单态） | ✅ 保真 |
| Edge 值语义 | 四字段 equals（attrs 不参与） | `Edge` 四字段 `#derive(Eq)` | ✅ 保真 |
| 节点集 | LinkedHashSet 插入序 | `node_set()` 插入序数组 | ✅ 保真 |
| 线程安全 | synchronized | 单线程；并发 = 宿主面 | ❌ 宿主 |
| attrs | volatile 可变 Map | 调用方/宿主面 | ❌ 宿主 |
