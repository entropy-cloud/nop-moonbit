/// INV-G4 PageRank（对齐上游 `PageRank.java`，Draft Review 裁决①逐项钉定）：
/// - damping = 0.85 常量（上游 `DAMPING_FACTOR = 0.85`）；上游
///   `CONVERGENCE_THRESHOLD = 1e-6` 声明未用——本实现同样**固定 iterations
///   次幂迭代、无收敛检查**（忠实上游实态；收敛变体须显式偏差注册，
///   本期不落）。
/// - 出度一次预计算（上游 5.6-W-07 裁定）：迭代开始前对 nodes 恰每节点一次
///   出度查询，迭代体内悬挂判定与入边源出度读取全读映射，迭代期出边查询归零。
/// - 悬挂重分配：每轮对每个节点
///   `rank = (1-d)/n + d*danglingSum/n + Σ_入边 d*rank(source)*weight/outDegree(source)`
///   （上游 compute 迭代体逐式对齐；入边源不在 nodes 集内跳过——上游
///   containsKey 天然跳过语义；出度为 0 的源不分发——上游 sourceOutDegree > 0 门）。
/// - 入参校验：nodes 空 / iterations <= 0 → InvalidArgument（上游
///   IllegalArgumentException 面）。

///|
/// 阻尼系数常量（上游 `DAMPING_FACTOR`，Draft Review 裁决①）。
pub const DAMPING_FACTOR : Double = 0.85

///|
/// PageRank 计算：固定 iterations 次幂迭代、无收敛检查（忠实上游实态）。
/// 返回 nodeId → rank 映射（初始 1/n，迭代 iterations 轮后值）。
pub fn compute(
  graph : &@core.Graph,
  nodes : Array[String],
  iterations : Int32,
) -> Map[String, Double] raise @core.GraphError {
  if nodes.length() == 0 {
    raise InvalidArgument("nodes must not be empty")
  }
  if iterations <= 0 {
    raise InvalidArgument("iterations must be positive: \{iterations}")
  }
  let n = nodes.length()
  // 出度一次预计算（上游 5.6-W-07）：迭代期零出边查询
  let out_degree : Map[String, Int32] = Map([], capacity=8)
  for node_id in nodes {
    let _ = out_degree.set(node_id, graph.get_out_edges(node_id).length())
  }
  let mut ranks : Map[String, Double] = Map([], capacity=8)
  for node_id in nodes {
    let _ = ranks.set(node_id, 1.0 / n.to_double())
  }
  for _ in 0..<iterations {
    // 悬挂节点 rank 和（本轮）
    let mut dangling_sum = 0.0
    for node_id in nodes {
      if out_degree.get(node_id) is Some(deg) && deg == 0 {
        dangling_sum += ranks.get(node_id).unwrap_or(0.0)
      }
    }
    let new_ranks : Map[String, Double] = Map([], capacity=8)
    for node_id in nodes {
      let mut rank = (1.0 - DAMPING_FACTOR) / n.to_double()
      rank += DAMPING_FACTOR * dangling_sum / n.to_double()
      for edge in graph.get_in_edges(node_id) {
        let source = edge.source_id
        match (ranks.get(source), out_degree.get(source)) {
          (Some(source_rank), Some(source_out_degree)) =>
            if source_out_degree > 0 {
              rank += DAMPING_FACTOR *
                source_rank *
                edge.weight /
                source_out_degree.to_double()
            }
          // 入边源不在 nodes 集（无 rank/出度）→ 跳过（上游 containsKey 语义）
          _ => ()
        }
      }
      let _ = new_ranks.set(node_id, rank)
    }
    // 换代（上游 ranks = newRanks）
    ranks = new_ranks
  }
  ranks
}
