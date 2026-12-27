/// INV-G3 BFS 遍历（对齐上游 `Bfs.java`，nop-graph-core/algorithm）：
/// - `traverse`：从 start 出发 BFS 到 max_depth 层，返回全部可达节点
///   （不含起点；上游 visited.remove(start) 语义）；max_depth <= 0 返回空集
///   （上游 `maxDepth <= 0 → emptySet`）；起点不存在 → 出边空表 → 空集。
/// - `traverse_with_depth`：带深度结果——reachable 含起点（depth 0，上游
///   BfsResult 实态）；`get_depth` 未达/未知 → -1（上游
///   `depthMap.getOrDefault(nodeId, -1)`）。
/// 可达序：BFS 首达序（对齐上游 LinkedHashSet 插入序）； MoonBit 单线程
/// 面保真。Java null 校验面 = MoonBit 类型系统非空（InvalidArgument 面由
/// 空/非法参数值承载）。

///|
/// BFS 结果（对齐上游 `BfsResult.java`：reachableNodes + depthMap）。
/// `reachable` 为 BFS 首达序（含起点 depth 0，traverse_with_depth 面）；
/// 深度查询经 `get_depth`（未达 → -1）。
pub(all) struct BfsResult {
  reachable : Array[String]
  priv depth : Map[String, Int32]
}

///|
/// 深度查询：起点 0、已达节点为其 BFS 最短跳数、未达/未知 → -1
/// （对齐上游 `getDepth` default -1 语义）。
pub fn BfsResult::get_depth(self : BfsResult, node_id : String) -> Int32 {
  match self.depth.get(node_id) {
    Some(d) => d
    None => -1
  }
}

///|
/// 可达节点数（对齐上游 `BfsResult.size()`）。
pub fn BfsResult::size(self : BfsResult) -> Int32 {
  self.reachable.length()
}

///|
fn bfs_depth_map(
  graph : &@core.Graph,
  start : String,
  max_depth : Int32,
) -> Map[String, Int32] {
  let depth : Map[String, Int32] = Map([], capacity=8)
  let queue : Array[(String, Int32)] = [(start, 0)]
  let _ = depth.set(start, 0)
  let mut head = 0
  while head < queue.length() {
    let (node_id, d) = queue[head]
    head += 1
    if d >= max_depth {
      continue
    }
    for edge in graph.get_out_edges(node_id) {
      let target = edge.target_id
      if depth.get(target) is None {
        let _ = depth.set(target, d + 1)
        queue.push((target, d + 1))
      }
    }
  }
  depth
}

///|
/// BFS 可达集（不含起点，对齐上游 `Bfs.traverse`）：max_depth <= 0 → 空集。
pub fn traverse(
  graph : &@core.Graph,
  start : String,
  max_depth : Int32,
) -> Array[String] {
  if max_depth <= 0 {
    return []
  }
  let result = traverse_with_depth(graph, start, max_depth)
  // 不含起点（上游 visited.remove(start) 语义）；保持 BFS 首达序
  let out = []
  for node_id in result.reachable {
    if node_id != start {
      out.push(node_id)
    }
  }
  out
}

///|
/// BFS 带深度结果（对齐上游 `Bfs.traverseWithDepth`）：reachable 含起点；
/// max_depth <= 0 → 仅起点自身。
pub fn traverse_with_depth(
  graph : &@core.Graph,
  start : String,
  max_depth : Int32,
) -> BfsResult {
  let depth = bfs_depth_map(graph, start, max_depth)
  // 深度分层输出 = BFS 首达序（同层保持邻边追加序）
  let ordered : Array[(String, Int32)] = []
  for (node_id, d) in depth {
    ordered.push((node_id, d))
  }
  let _ = ordered.sort_by(fn(a, b) { a.1.compare(b.1) })
  let reachable = []
  for entry in ordered {
    reachable.push(entry.0)
  }
  { reachable, depth, }
}
