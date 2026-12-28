///|
// nop-code/analysis — A3 封闭算法集：调用图构建（nop-graph InMemoryGraph，
// edge_type="calls"）+ 显式入口集 BFS 可达性（traverse_with_depth）+ 死代码 =
// 入口不可达补集 + SCC 环报告 / 拓扑调用序（可选面）。
// 执行流（nop-code-flow ExecutionFlow/FlowDetector）不在子集。

///|
// BFS 深度上限（封闭面；traverse_with_depth 含起点 depth 0）。
pub const MAX_DEPTH : Int32 = 64

///|
// A3 图结构：节点 = 单元 id；边 = resolved CallEdge（unresolved 边不入图 →
// 未知 callee 天然排除出可达性）。
pub fn build_graph(index : @index.CodeIndex) -> @core.InMemoryGraph {
  let g = @core.InMemoryGraph::new()
  for u in index.units {
    g.add_node(u.unit_id)
  }
  for e in index.call_edges {
    if e.resolved {
      g.add_edge_weighted(e.caller_unit, e.callee_name, 1.0, Some("calls"))
    }
  }
  g
}

///|
// 显式入口集 BFS 可达性（多入口并集，首达序，去重）。不解析入口 id 存在性
// ——未知入口交由 analyze 统一 fail-loud（EUnknownUnit）。
pub fn reachable_units(
  graph : @core.InMemoryGraph,
  entries : Array[String],
  max_depth : Int32,
) -> Array[String] {
  let seen : Map[String, Bool] = Map([])
  let out : Array[String] = []
  for entry in entries {
    let r = @algo.traverse_with_depth(graph, entry, max_depth)
    for n in r.reachable {
      if !seen.contains(n) {
        seen[n] = true
        out.push(n)
      }
    }
  }
  out
}

///|
// 死代码判定 = 显式入口集可达性的补集（保持索引内单元序）。
// 上游 DeadCodeDetector 的 Spring 注解/装饰器入口启发 = 降级（A4）。
pub fn dead_units(
  index : @index.CodeIndex,
  reachable : Array[String],
) -> Array[String] {
  let seen : Map[String, Bool] = Map([])
  for n in reachable {
    seen[n] = true
  }
  let out : Array[String] = []
  for u in index.units {
    if !seen.contains(u.unit_id) {
      out.push(u.unit_id)
    }
  }
  out
}

///|
// 递归环报告：compute_scc → 仅保留成员数 > 1 的 SCC（组内排序稳定化）。
pub fn cycle_report(
  graph : @core.InMemoryGraph,
) -> Array[Array[String]] raise @core.GraphError {
  let sccs = @algo.compute_scc(graph, graph.node_set())
  let out : Array[Array[String]] = []
  for scc in sccs {
    if scc.length() > 1 {
      let members = scc.copy()
      members.sort()
      out.push(members)
    }
  }
  out
}

///|
// 调用序报告：topological_sort（含环图上由 nop-graph CycleDetected fail-loud）。
pub fn call_order(
  graph : @core.InMemoryGraph,
) -> Array[String] raise @core.GraphError {
  @algo.topological_sort(graph, graph.node_set())
}

///|
// 综合报告面。
#derive(Eq, Debug)
pub(all) struct AnalysisReport {
  entries : Array[String]
  reachable : Array[String]
  dead_units : Array[String]
  cycles : Array[Array[String]]
  order : Array[String]
}

///|
// analyze：入口 id 校验（EUnknownUnit fail-loud）→ 图构建 → 可达性/死代码/
// 环报告/调用序。含环索引不可求拓扑序（nop-graph CycleDetected 透传）——
// 环场景请用 reachable_units / dead_units / cycle_report 分面。
pub fn analyze(
  index : @index.CodeIndex,
  entries : Array[String],
  max_depth : Int32,
) -> AnalysisReport raise {
  for e in entries {
    if !index.has_unit(e) {
      raise @index.CodeError::EUnknownUnit(e)
    }
  }
  let g = build_graph(index)
  let reach = reachable_units(g, entries, max_depth)
  {
    entries: entries.copy(),
    reachable: reach,
    dead_units: dead_units(index, reach),
    cycles: cycle_report(g),
    order: call_order(g),
  }
}
