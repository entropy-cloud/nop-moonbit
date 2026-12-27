/// algo 包测试（runId exec-wi5kr-1）：BFS 可达/深度/-1 语义、PageRank
/// 已知小图手算近似 + 悬挂节点 + 固定循环、Tarjan SCC 分组、Kahn 拓扑序
/// 与环判；边界：空图/自环/非连通。

///|
/// 受检错误捕获（WI3 偏差③事实族先例：工具链 `try?` 已移除）。
#derive(Eq, Debug)
enum Att[T] {
  AOk(T)
  AErr(@core.GraphError)
}

///|
fn[T] attempt(f : () -> T raise @core.GraphError) -> Att[T] {
  AOk(f()) catch {
    e => AErr(e)
  }
}

///|
/// BFS 用有向链 + 分支图：a→b→c→d、b→e。
fn chain_graph() -> @core.InMemoryGraph {
  let g = @core.InMemoryGraph::new()
  g.add_edge("a", "b")
  g.add_edge("b", "c")
  g.add_edge("c", "d")
  g.add_edge("b", "e")
  g
}

///|
test "BFS @algo.traverse 不含起点、层内可达、max_depth<=0 空集（INV-G3）" {
  let g = chain_graph()
  assert_eq(@algo.traverse(g, "a", 1), ["b"])
  assert_eq(@algo.traverse(g, "a", 2), ["b", "c", "e"])
  assert_eq(@algo.traverse(g, "a", 3), ["b", "c", "e", "d"])
  assert_eq(@algo.traverse(g, "a", 0), [])
  assert_eq(@algo.traverse(g, "a", -1), [])
}

///|
test "BFS @algo.traverse_with_depth 含起点 depth0、get_depth -1 语义（INV-G3）" {
  let g = chain_graph()
  let r = @algo.traverse_with_depth(g, "a", 10)
  assert_eq(r.get_depth("a"), 0)
  assert_eq(r.get_depth("b"), 1)
  assert_eq(r.get_depth("c"), 2)
  assert_eq(r.get_depth("e"), 2)
  assert_eq(r.get_depth("d"), 3)
  // 未达/未知 → -1（上游 getOrDefault(-1)）
  assert_eq(r.get_depth("ghost"), -1)
  // 不可达分支节点（从 b 出发，d 不在）
  let r2 = @algo.traverse_with_depth(g, "e", 10)
  assert_eq(r2.get_depth("a"), -1)
  assert_eq(r2.size(), 1)
  assert_eq(r2.get_depth("e"), 0)
}

///|
test "BFS 边界：空图/未知起点/自环/非连通（INV-G3）" {
  let empty = @core.InMemoryGraph::new()
  assert_eq(@algo.traverse(empty, "a", 5), [])
  let r = @algo.traverse_with_depth(empty, "a", 5)
  assert_eq(r.size(), 1)
  assert_eq(r.get_depth("a"), 0)
  let g = chain_graph()
  // 孤立节点 z 与主链非连通
  g.add_node("z")
  assert_eq(@algo.traverse(g, "z", 5), [])
  // 自环不产生重复节点
  let s = @core.InMemoryGraph::new()
  s.add_edge("a", "a")
  assert_eq(@algo.traverse(s, "a", 5), [])
  assert_eq(s.out_degree("a"), 1)
}

///|
/// PageRank 用图（手算基准）：a→b、a→c、b→c、c→a、d 无出边（悬挂）。
fn pr_graph() -> @core.InMemoryGraph {
  let g = @core.InMemoryGraph::new()
  g.add_edge("a", "b")
  g.add_edge("a", "c")
  g.add_edge("b", "c")
  g.add_edge("c", "a")
  g.add_node("d")
  g
}

///|
fn close(actual : Double, expected : Double, eps : Double) -> Bool {
  let d = actual - expected
  (if d < 0.0 { -d } else { d }) < eps
}

///|
test "PageRank damping=0.85 常量 + 迭代1 手算近似（INV-G4）" {
  assert_eq(@algo.DAMPING_FACTOR, 0.85)
  let g = pr_graph()
  let ranks = @algo.compute(g, ["a", "b", "c", "d"], 1)
  // 初始 0.25；danglingSum = rank_d = 0.25
  // base = 0.15/4 + 0.85*0.25/4 = 0.090625
  // a = base + 0.85*rank_c/1；b = base + 0.85*rank_a/2；
  // c = base + 0.85*rank_a/2 + 0.85*rank_b/1；d = base
  let eps = 1.0e-12
  let a = ranks.get("a").unwrap_or(-1.0)
  let b = ranks.get("b").unwrap_or(-1.0)
  let c = ranks.get("c").unwrap_or(-1.0)
  let d = ranks.get("d").unwrap_or(-1.0)
  assert_eq(close(a, 0.303125, eps), true)
  assert_eq(close(b, 0.196875, eps), true)
  assert_eq(close(c, 0.409375, eps), true)
  assert_eq(close(d, 0.090625, eps), true)
  // 质量守恒：总和 ≈ 1.0（悬挂重分配公式面）
  let total = a + b + c + d
  assert_eq(close(total, 1.0, 1.0e-9), true)
}

///|
test "PageRank 固定 iterations 循环（无收敛检查）+ 多轮悬挂重分配（INV-G4）" {
  let g = pr_graph()
  // 固定循环语义：iterations=1 与 2 结果不同（无收敛提前终止面）
  let r1 = @algo.compute(g, ["a", "b", "c", "d"], 1)
  let r2 = @algo.compute(g, ["a", "b", "c", "d"], 2)
  let eq = fn(x : Double, y : Double) { close(x, y, 1.0e-15) }
  assert_eq(eq(r1.get("a").unwrap_or(-1.0), r2.get("a").unwrap_or(-1.0)), false)
  // 多轮后总和仍守恒（含悬挂 d 全程无出边）
  let r20 = @algo.compute(g, ["a", "b", "c", "d"], 20)
  let total = r20.get("a").unwrap_or(0.0) +
    r20.get("b").unwrap_or(0.0) +
    r20.get("c").unwrap_or(0.0) +
    r20.get("d").unwrap_or(0.0)
  assert_eq(close(total, 1.0, 1.0e-9), true)
  // 对称双环 a→b→a：稳定 0.5/0.5（固定循环下逐步不变）
  let sym = @core.InMemoryGraph::new()
  sym.add_edge("a", "b")
  sym.add_edge("b", "a")
  let rs = @algo.compute(sym, ["a", "b"], 7)
  assert_eq(close(rs.get("a").unwrap_or(-1.0), 0.5, 1.0e-9), true)
  assert_eq(close(rs.get("b").unwrap_or(-1.0), 0.5, 1.0e-9), true)
}

///|
test "PageRank 入参校验 + 全悬挂图（INV-G4）" {
  let g = pr_graph()
  assert_eq(
    attempt(() => @algo.compute(g, [], 1)),
    AErr(@core.InvalidArgument("nodes must not be empty")),
  )
  assert_eq(
    attempt(() => @algo.compute(g, ["a"], 0)),
    AErr(@core.InvalidArgument("iterations must be positive: 0")),
  )
  // 全悬挂（无边图）：每轮 rank = (1-d)/n + d*1/n = 1/n 恒定
  let lonely = @core.InMemoryGraph::new()
  lonely.add_node("x")
  lonely.add_node("y")
  let rl = @algo.compute(lonely, ["x", "y"], 5)
  assert_eq(close(rl.get("x").unwrap_or(-1.0), 0.5, 1.0e-9), true)
}

///|
/// Tarjan 用图：a→b→c→a（环）+ c→d + 孤立 e。
fn scc_graph() -> @core.InMemoryGraph {
  let g = @core.InMemoryGraph::new()
  g.add_edge("a", "b")
  g.add_edge("b", "c")
  g.add_edge("c", "a")
  g.add_edge("c", "d")
  g.add_node("e")
  g
}

///|
fn has_scc(sccs : Array[Array[String]], expected : Array[String]) -> Bool {
  for scc in sccs {
    if scc.length() == expected.length() {
      let mut all = true
      for node_id in expected {
        if !scc.contains(node_id) {
          all = false
          break
        }
      }
      if all {
        return true
      }
    }
  }
  false
}

///|
test "Tarjan SCC 环分组 + 单点 + 孤立节点（INV-G5）" {
  let g = scc_graph()
  let sccs = @algo.compute_scc(g, ["a", "b", "c", "d", "e"])
  assert_eq(sccs.length(), 3)
  assert_eq(has_scc(sccs, ["a", "b", "c"]), true)
  assert_eq(has_scc(sccs, ["d"]), true)
  assert_eq(has_scc(sccs, ["e"]), true)
  // 起点在环内后段（b 进入同一 SCC）
  let sccs2 = @algo.compute_scc(g, ["b", "c", "a", "d", "e"])
  assert_eq(sccs2.length(), 3)
  assert_eq(has_scc(sccs2, ["a", "b", "c"]), true)
  // 全单点（DAG 无环）
  let dag = @core.InMemoryGraph::new()
  dag.add_edge("p", "q")
  assert_eq(@algo.compute_scc(dag, ["p", "q"]).length(), 2)
  // 自环节点 = 自身 SCC
  let s = @core.InMemoryGraph::new()
  s.add_edge("x", "x")
  let sccs = @algo.compute_scc(s, ["x"])
  assert_eq(sccs.length(), 1)
  assert_eq(sccs[0], ["x"])
}

///|
test "Tarjan SCC 入参校验：空 nodes → InvalidArgument（INV-G5）" {
  let g = scc_graph()
  assert_eq(
    attempt(() => @algo.compute_scc(g, [])),
    AErr(@core.InvalidArgument("nodes must not be empty")),
  )
}

///|
test "拓扑排序 Kahn：合法序、环判 result!=nodeCount、空/自环边界（INV-G6）" {
  let dag = @core.InMemoryGraph::new()
  dag.add_edge("a", "b")
  dag.add_edge("a", "c")
  dag.add_edge("b", "d")
  dag.add_edge("c", "d")
  assert_eq(@algo.topological_sort(dag, ["a", "b", "c", "d"]), [
    "a", "b", "c", "d",
  ])
  // 非连通 DAG
  dag.add_edge("x", "y")
  let r = @algo.topological_sort(dag, ["a", "b", "c", "d", "x", "y"])
  assert_eq(r.length(), 6)
  assert_eq(r[0], "a")
  // 环：a→b→a → CycleDetected
  let cyc = @core.InMemoryGraph::new()
  cyc.add_edge("a", "b")
  cyc.add_edge("b", "a")
  assert_eq(
    attempt(() => @algo.topological_sort(cyc, ["a", "b"])),
    AErr(
      @core.CycleDetected("Graph contains a cycle, cannot topologically sort"),
    ),
  )
  // 自环 = 环
  let s = @core.InMemoryGraph::new()
  s.add_edge("a", "a")
  match attempt(() => @algo.topological_sort(s, ["a"])) {
    AErr(@core.CycleDetected(_)) => ()
    _ => assert_false(true, msg="expected CycleDetected variant")
  }
  // 空 nodes
  let g = @core.InMemoryGraph::new()
  assert_eq(
    attempt(() => @algo.topological_sort(g, [])),
    AErr(@core.InvalidArgument("nodes must not be empty")),
  )
}

///|
test "拓扑排序 序合法性性质断言：所有边由前指后（INV-G6）" {
  let dag = chain_graph()
  let order = @algo.topological_sort(dag, ["a", "b", "c", "d", "e"])
  assert_eq(order.length(), 5)
  let pos : Map[String, Int32] = Map([], capacity=8)
  for i in 0..<order.length() {
    let _ = pos.set(order[i], i)
  }
  for node_id in order {
    for edge in dag.out_edges(node_id) {
      let pv = pos.get(edge.source_id).unwrap_or(-1)
      let pw = pos.get(edge.target_id).unwrap_or(-1)
      assert_eq(pv < pw, true)
    }
  }
}
