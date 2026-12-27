/// INV-G7 PathQuery hop 约束过滤遍历（对齐上游 `PathQuery.java` +
/// `PathQueryExecutor.execute`，Draft Review minor 裁决钉定语义）：
/// - `PathQuery` 纯配置（上游实态）：edge_type（None = 不过滤）/ min_hops
///   （默认 1）/ max_hops（默认 3）/ node_filter（None = 全通过）。
/// - `MAX_HOPS_LIMIT = 16`（上游 F-format-misc-04：无上限跳数放大遍历成本，
///   封顶防稠密图 CPU 热点）；max_hops ∈ [1, 16]：越上界 → HopLimitExceeded
///   （裁决④错误面）、< 1 → InvalidArgument；min_hops < 1 → InvalidArgument
///   （上游 IllegalArgumentException 面）。
/// - execute 语义（上游 WI8/plan 2617 修复后实态）：全局 visited（BFS 首达
///   即最短跳数，更长重复路径不产生新节点，线性复杂度剪枝）；被 node_filter
///   过滤节点**不进结果集且不可穿越**（硬切断，start 自身不受 filter 限制）；
///   min_hops 生效（< minHops 跳数不计入结果）；edge_type 过滤作用于出边。
/// - k 最短路径（findKShortestPaths）= 同文件上游范围裁剪，本期不落（README
///   声明；hop-bounded 过滤遍历面为本包范围）。

///|
/// hop 上限常量（上游 `PathQuery.MAX_HOPS_LIMIT`）。
pub const MAX_HOPS_LIMIT : Int32 = 16

///|
/// 路径查询配置（纯配置、无执行逻辑，对齐上游 `PathQuery.java` 实态；
/// 上游链式 setter 返回 this → 本形态为显式 `set_*` 可变面，构造即默认
/// min_hops=1 / max_hops=3）。
pub struct PathQuery {
  edge_type : String?
  priv min_hops : Int32
  priv max_hops : Int32
  node_filter : ((String) -> Bool)?
}

///|
/// 默认配置：min_hops=1、max_hops=3、无 edge_type、无 node_filter
/// （对齐上游字段默认值）。
pub fn PathQuery::new() -> PathQuery {
  { edge_type: None, min_hops: 1, max_hops: 3, node_filter: None, }
}

///|
/// 设边类型过滤（None = 不过滤，对齐上游 setEdgeType(null)）。
pub fn PathQuery::with_edge_type(
  self : PathQuery,
  edge_type : String?,
) -> PathQuery {
  {
    edge_type,
    min_hops: self.min_hops,
    max_hops: self.max_hops,
    node_filter: self.node_filter,
  }
}

///|
/// 设最小跳数（>= 1，对齐上游 `setMinHops` 校验面）。
pub fn PathQuery::with_min_hops(
  self : PathQuery,
  min_hops : Int32,
) -> PathQuery raise @core.GraphError {
  if min_hops < 1 {
    raise InvalidArgument("minHops must be positive: \{min_hops}")
  }
  {
    edge_type: self.edge_type,
    min_hops,
    max_hops: self.max_hops,
    node_filter: self.node_filter,
  }
}

///|
/// 设最大跳数（[1, 16]，对齐上游 `setMaxHops` 校验面；越 16 上界 =
/// HopLimitExceeded 裁决④错误面）。
pub fn PathQuery::with_max_hops(
  self : PathQuery,
  max_hops : Int32,
) -> PathQuery raise @core.GraphError {
  if max_hops < 1 {
    raise InvalidArgument(
      "maxHops must be in [1, \{MAX_HOPS_LIMIT}]: \{max_hops}",
    )
  }
  if max_hops > MAX_HOPS_LIMIT {
    raise HopLimitExceeded(
      "maxHops must be in [1, \{MAX_HOPS_LIMIT}]: \{max_hops}",
    )
  }
  {
    edge_type: self.edge_type,
    min_hops: self.min_hops,
    max_hops,
    node_filter: self.node_filter,
  }
}

///|
/// 设节点过滤谓词（None = 全通过）。
pub fn PathQuery::with_node_filter(
  self : PathQuery,
  node_filter : ((String) -> Bool)?,
) -> PathQuery {
  {
    edge_type: self.edge_type,
    min_hops: self.min_hops,
    max_hops: self.max_hops,
    node_filter,
  }
}

///|
fn PathQuery::effective_min_hops(self : PathQuery) -> Int32 {
  self.min_hops
}

///|
fn PathQuery::effective_max_hops(self : PathQuery) -> Int32 {
  self.max_hops
}

///|
/// 执行查询：返回命中节点集（首达序；start 自身 hops=0，仅当
/// min_hops = 0 形态可达——上游 minHops >= 1 默认下 start 不在命中集，
/// 除非它经环回到 min_hops 层）。
pub fn execute(
  graph : &@core.Graph,
  start : String,
  query : PathQuery,
) -> Array[String] {
  let edge_type = query.edge_type
  let min_hops = query.effective_min_hops()
  let max_hops = query.effective_max_hops()
  let result : Array[String] = []
  let result_set : Map[String, Bool] = Map([], capacity=8)
  let min_hops_seen : Map[String, Int32] = Map([], capacity=8)
  let _ = min_hops_seen.set(start, 0)
  let queue : Array[(String, Int32)] = [(start, 0)]
  let mut head = 0
  while head < queue.length() {
    let (node_id, hops) = queue[head]
    head += 1
    // 节点过滤（start 自身不受限制——上游硬切断语义）
    let accepted = match query.node_filter {
      Some(f) => f(node_id)
      None => true
    }
    if accepted {
      if hops >= min_hops {
        let _ = result_set.set(node_id, true)
        result.push(node_id)
      }
      if hops >= max_hops {
        continue
      }
    } else if node_id != start {
      // 被过滤节点不可穿越
      continue
    }
    let out_edges = graph.get_out_edges(node_id)
    for edge in out_edges {
      // edge_type 过滤作用于出边
      match edge_type {
        Some(t) => if edge.edge_type != Some(t) { continue }
        None => ()
      }
      let next = edge.target_id
      // BFS 首达即最短跳数：更长路径剪枝
      if min_hops_seen.get(next) is None {
        let _ = min_hops_seen.set(next, hops + 1)
        queue.push((next, hops + 1))
      }
    }
  }
  result
}
