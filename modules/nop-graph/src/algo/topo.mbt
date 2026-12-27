/// INV-G6 拓扑排序（对齐上游 `TopologicalSort.java` Kahn 核心算法，
/// Draft Review 裁决②：上游实态，非「补充」）：
/// - 入度表仅统计 nodes 集内边（上游 inDegree.containsKey 门）；入度 0 队列
///   按 nodes 集序入队（对齐上游 entrySet 迭代序入队）； Kahn 主循环逐节点
///   消减入度。
/// - 环判 = **结果数 != 节点数** → CycleDetected（上游
///   `result.size() != nodes.size()` → IllegalArgumentException；裁决④
///   错误面重指向 GraphError）。
/// - 入参校验：nodes 空 → InvalidArgument。

///|
/// Kahn 拓扑排序；环 → raise CycleDetected。
pub fn topological_sort(
  graph : &@core.Graph,
  nodes : Array[String],
) -> Array[String] raise @core.GraphError {
  if nodes.length() == 0 {
    raise InvalidArgument("nodes must not be empty")
  }
  let in_degree : Map[String, Int32] = Map([], capacity=8)
  for node_id in nodes {
    let _ = in_degree.set(node_id, 0)
  }
  for node_id in nodes {
    for edge in graph.get_out_edges(node_id) {
      let target = edge.target_id
      if in_degree.get(target) is Some(deg) {
        let _ = in_degree.set(target, deg + 1)
      }
    }
  }
  let queue : Array[String] = []
  for node_id in nodes {
    if in_degree.get(node_id) is Some(0) {
      queue.push(node_id)
    }
  }
  let result : Array[String] = []
  let mut head = 0
  while head < queue.length() {
    let node_id = queue[head]
    head += 1
    result.push(node_id)
    for edge in graph.get_out_edges(node_id) {
      let target = edge.target_id
      match in_degree.get(target) {
        Some(deg) => {
          let new_deg = deg - 1
          let _ = in_degree.set(target, new_deg)
          if new_deg == 0 {
            queue.push(target)
          }
        }
        None => ()
      }
    }
  }
  if result.length() != nodes.length() {
    raise CycleDetected("Graph contains a cycle, cannot topologically sort")
  }
  result
}
