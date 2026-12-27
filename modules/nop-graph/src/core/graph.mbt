/// INV-G1 图模型契约（上游只读探针逐文件对齐）：
/// - `IGraph.java`（nop-graph/nop-graph-api）：通用只读有向图接口——节点以
///   String ID 标识、算法返回节点也是 String ID（javadoc 明文，Draft Review
///   裁决③钉定）；边为通用 Edge 类型，领域属性算法不读取。契约 trait 单态化
///   （工具链不支持泛型 trait 声明——WI3 偏差①先例，`trait Cache[K, V]`
///   parse error 实测）；节点 id 钉 String 后 trait 无剩余类型参数，单态即
///   上游实态（上游 IGraph 本就无类型参数）。
/// - `Edge.java`：sourceId/targetId/weight/type 四拓扑字段，weight 默认 1.0、
///   type 默认 null；相等性基于四字段值语义（attrs 不参与）；attrs 可变扩展
///   面算法不读取——MoonBit 形态下 attrs = 宿主/调用方面（本包不承载可变
///   扩展载荷），值语义四字段相等性保真。
/// - `InMemoryGraph.java`（nop-graph/nop-graph-core/impl）：addNode 幂等
///   （Set 语义）、addEdge 隐式补节点、getOutEdges/getInEdges 未知名返回空
///   列表 + 防御拷贝；nodeSet/edgeSet/getNodeCount/getEdgeCount 读面。
///   Java synchronized 结构级线程安全 = 宿主面（MoonBit 单线程，README
///   声明降级）；出度查询 `out_degree` 为 PageRank 出度一次预计算（上游
///   5.6-W-07 裁定经 `getOutEdges(node).size()` 承载，本包提供等价直达面）。
/// - `GraphError`（Draft Review 裁决④）：重指向保留族真实错误面——无效参数
///   （上游 IllegalArgumentException 面）、环检测（上游 TopologicalSort
///   cycle 报错面）、hop 上限（上游 PathQuery maxHops ∈ [1, 16] 边界面）。
///   NopGraphErrors 两码属 Deferred 介数族，不在本 module 范围。

///|
/// 通用边（对齐上游 `Edge.java` 值语义四字段）。
/// `edge_type` 对齐上游 `type`（null → `None`）；相等性仅基于四字段，
/// 不含任何扩展载荷（上游 attrs 不参与 equals 的值语义保真）。
#derive(Eq, Debug)
pub(all) struct Edge {
  source_id : String
  target_id : String
  weight : Double
  edge_type : String?
}

///|
/// 默认边：weight = 1.0、type = None（对齐上游 `Edge(sourceId, targetId)`
/// 二参构造）。
pub fn Edge::of(source_id : String, target_id : String) -> Edge {
  { source_id, target_id, weight: 1.0, edge_type: None, }
}

///|
/// 全字段边（对齐上游 `Edge(sourceId, targetId, weight, type)` 四参构造）。
pub fn Edge::make(
  source_id : String,
  target_id : String,
  weight : Double,
  edge_type : String?,
) -> Edge {
  { source_id, target_id, weight, edge_type, }
}

///|
/// 图错误域（Draft Review 裁决④：保留族真实错误面，非 NopGraphErrors——
/// 其两码属 Deferred 介数族）。显式分类、可 `match` 判别、`raise` 受检传播。
#derive(Eq, Debug)
pub(all) suberror GraphError {
  /// 无效参数（对齐上游各算法 `IllegalArgumentException` 入参校验面：
  /// 空 nodes 集 / 非正 iterations / minHops < 1 / maxHops < 1）
  InvalidArgument(String)
  /// 环检测（对齐上游 `TopologicalSort.sort` result.size() != nodes.size()
  /// 报错面，Draft Review 裁决②Kahn 环判语义）
  CycleDetected(String)
  /// hop 上限 exceeded（对齐上游 `PathQuery.setMaxHops` 的
  /// `maxHops > MAX_HOPS_LIMIT(16)` 边界面）
  HopLimitExceeded(String)
}

///|
/// 通用只读有向图契约 trait（INV-G1，对齐上游 `IGraph.java` 最小两方法面）。
/// 单态化裁决（Draft Review 裁决③）：工具链不支持泛型 trait 声明（WI3
/// 先例 parse error 实测）；上游 IGraph 本为无类型参数接口、节点 id 钉
/// String（上游 javadoc），故单态 trait = 上游实态；泛型面经算法结构体
/// 类型参数 + 泛型 pub fn 承载（本 module 算法均为 String 图算法，无泛型
/// 结构体需求，见 algo/path 包）。
/// `pub(open)`：跨包 impl 工具链约束（WI2 先例），InMemoryGraph 实现落
/// 本包、包外消费者可为本模块/自有类型提供实现。
pub(open) trait Graph {
  /// 指定节点的全部出边；未知名返回空数组（对齐上游 getOutEdges 契约）
  fn get_out_edges(Self, String) -> Array[Edge]
  /// 指向指定节点的全部入边；未知名返回空数组（对齐上游 getInEdges 契约）
  fn get_in_edges(Self, String) -> Array[Edge]
}

///|
/// 内存图实现（INV-G2，对齐上游 `InMemoryGraph.java`）。
/// 节点集保持插入序（对齐上游 LinkedHashSet）、出/入边表按追加序（对齐
/// 上游 ArrayList）；全部读面返回防御拷贝（对齐上游 `new ArrayList<>(edges)`）。
/// 结构级线程安全（Java synchronized）= 宿主面降级（MoonBit 单线程）。
/// 出度直达面 `out_degree` 供 PageRank 出度一次预计算（上游 5.6-W-07）。
pub struct InMemoryGraph {
  priv nodes : Array[String]
  priv membership : Map[String, Bool]
  priv out_edges : Map[String, Array[Edge]]
  priv in_edges : Map[String, Array[Edge]]
  priv all_edges : Array[Edge]
}

///|
/// 构造空图。
pub fn InMemoryGraph::new() -> InMemoryGraph {
  {
    nodes: [],
    membership: Map([], capacity=8),
    out_edges: Map([], capacity=8),
    in_edges: Map([], capacity=8),
    all_edges: [],
  }
}

///|
/// 幂等加节点（对齐上游 `addNode` Set 语义：重复 addNode 无效果、保插入序）。
pub fn InMemoryGraph::add_node(self : InMemoryGraph, node_id : String) -> Unit {
  if self.membership.get(node_id) is Some(_) {
    return
  }
  self.membership.set(node_id, true)
  self.nodes.push(node_id)
}

///|
/// 默认权值加边（对齐上游 `addEdge(sourceId, targetId)` 二参构造）。
pub fn InMemoryGraph::add_edge(
  self : InMemoryGraph,
  source_id : String,
  target_id : String,
) -> Unit {
  self.add_edge_weighted(source_id, target_id, 1.0, None)
}

///|
/// 全字段加边（对齐上游 `addEdge(Edge)`）：隐式补两端节点、追加出/入边表、
/// all_edges 值语义去重（对齐上游 Set<Edge>；重复同值边不重复计数）。
/// 自环允许（上游无自环禁制，测试钉定）。
pub fn InMemoryGraph::add_edge_weighted(
  self : InMemoryGraph,
  source_id : String,
  target_id : String,
  weight : Double,
  edge_type : String?,
) -> Unit {
  self.add_node(source_id)
  self.add_node(target_id)
  let edge = Edge::make(source_id, target_id, weight, edge_type)
  self.append_out(source_id, edge)
  self.append_in(target_id, edge)
  let mut seen = false
  for e in self.all_edges {
    if e == edge {
      seen = true
      break
    }
  }
  if !seen {
    self.all_edges.push(edge)
  }
}

///|
fn InMemoryGraph::append_out(
  self : InMemoryGraph,
  node_id : String,
  edge : Edge,
) -> Unit {
  match self.out_edges.get(node_id) {
    Some(list) => list.push(edge)
    None => self.out_edges.set(node_id, [edge])
  }
}

///|
fn InMemoryGraph::append_in(
  self : InMemoryGraph,
  node_id : String,
  edge : Edge,
) -> Unit {
  match self.in_edges.get(node_id) {
    Some(list) => list.push(edge)
    None => self.in_edges.set(node_id, [edge])
  }
}

///|
fn copy_edges(edges : Array[Edge]) -> Array[Edge] {
  let out = []
  for e in edges {
    out.push(e)
  }
  out
}

///|
/// 出边直达面（具体方法，供调用方无需 trait 分发；语义同 trait 契约）。
pub fn InMemoryGraph::out_edges(
  self : InMemoryGraph,
  node_id : String,
) -> Array[Edge] {
  match self.out_edges.get(node_id) {
    Some(list) => copy_edges(list)
    None => []
  }
}

///|
/// 入边直达面（具体方法，语义同 trait 契约）。
pub fn InMemoryGraph::in_edges(
  self : InMemoryGraph,
  node_id : String,
) -> Array[Edge] {
  match self.in_edges.get(node_id) {
    Some(list) => copy_edges(list)
    None => []
  }
}

///|
/// 出边读面（trait 实现，`pub impl` 跨包可见性——指南 G 实证）：防御拷贝、
/// 未知名空数组（对齐上游契约）。
pub impl Graph for InMemoryGraph with fn get_out_edges(self, node_id) -> Array[
  Edge,
] {
  self.out_edges(node_id)
}

///|
/// 入边读面（trait 实现）：防御拷贝、未知名空数组（对齐上游契约）。
pub impl Graph for InMemoryGraph with fn get_in_edges(self, node_id) -> Array[
  Edge,
] {
  self.in_edges(node_id)
}

///|
/// 节点集（插入序拷贝，对齐上游 `nodeSet()` LinkedHashSet 语义）。
pub fn InMemoryGraph::node_set(self : InMemoryGraph) -> Array[String] {
  let out = []
  for n in self.nodes {
    out.push(n)
  }
  out
}

///|
/// 节点数（对齐上游 `getNodeCount()`）。
pub fn InMemoryGraph::node_count(self : InMemoryGraph) -> Int32 {
  self.nodes.length()
}

///|
/// 边数（值语义去重后，对齐上游 `getEdgeCount()` Set 语义）。
pub fn InMemoryGraph::edge_count(self : InMemoryGraph) -> Int32 {
  self.all_edges.length()
}

///|
/// 出度直达面：一次预计算支撑（上游 5.6-W-07 PageRank 出度预计算裁定，
/// 经 getOutEdges(node).size() 承载；本方法为等价直达面，未知名返回 0）。
pub fn InMemoryGraph::out_degree(
  self : InMemoryGraph,
  node_id : String,
) -> Int32 {
  match self.out_edges.get(node_id) {
    Some(list) => list.length()
    None => 0
  }
}
