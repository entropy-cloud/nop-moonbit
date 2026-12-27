/// core 包测试：构造/边界面（INV-G1/G2）——重复节点幂等、自环、空图、
/// 值语义去重、防御拷贝、未知名空列表、出度直达面。

///|
fn bidir(a : String, b : String) -> @core.InMemoryGraph {
  let g = @core.InMemoryGraph::new()
  g.add_edge(a, b)
  g.add_edge(b, a)
  g
}

///|
test "INV-G1 Edge 值语义：默认边 weight=1.0/type=None；四字段相等；type 参与相等" {
  let e = @core.Edge::of("a", "b")
  assert_eq(e.weight, 1.0)
  assert_eq(e.edge_type, None)
  assert_eq(e, @core.Edge::make("a", "b", 1.0, None))
  assert_false(e == @core.Edge::make("a", "b", 1.0, Some("dep")))
  assert_false(e == @core.Edge::of("b", "a"))
}

///|
test "INV-G2 加边隐式补两端节点；node_set 插入序；node/edge count" {
  let g = @core.InMemoryGraph::new()
  g.add_edge("b", "a")
  g.add_edge("a", "c")
  assert_eq(g.node_set(), ["b", "a", "c"])
  assert_eq(g.node_count(), 3)
  assert_eq(g.edge_count(), 2)
}

///|
test "INV-G2 重复节点幂等（Set 语义）：add_node/add_edge 重复不扩节点集" {
  let g = @core.InMemoryGraph::new()
  g.add_node("a")
  g.add_node("a")
  g.add_edge("a", "b")
  g.add_edge("a", "b")
  assert_eq(g.node_count(), 2)
  assert_eq(g.node_set(), ["a", "b"])
  assert_eq(g.edge_count(), 1)
  // 出/入边表为追加序列表（上游 ArrayList 语义）：平行边保留、出度计数 2；
  // 值语义去重仅作用于 edge_count（上游 Set<Edge> 面）
  assert_eq(g.out_degree("a"), 2)
}

///|
test "INV-G2 自环允许：出/入边均含自环、出度含自环、SCC/拓扑面留 algo 包" {
  let g = @core.InMemoryGraph::new()
  g.add_edge("a", "a")
  assert_eq(g.node_count(), 1)
  assert_eq(g.edge_count(), 1)
  assert_eq(g.out_degree("a"), 1)
  let outs = g.out_edges("a")
  assert_eq(outs.length(), 1)
  assert_eq(outs[0].source_id, "a")
  assert_eq(outs[0].target_id, "a")
  assert_eq(g.in_edges("a").length(), 1)
}

///|
test "INV-G2 空图与未知名：node_set 空、get_out_edges/get_in_edges 空数组、out_degree 0" {
  let g = @core.InMemoryGraph::new()
  assert_eq(g.node_set().length(), 0)
  assert_eq(g.node_count(), 0)
  assert_eq(g.edge_count(), 0)
  assert_eq(g.out_edges("ghost").length(), 0)
  assert_eq(g.in_edges("ghost").length(), 0)
  assert_eq(g.out_degree("ghost"), 0)
}

///|
test "INV-G2 防御拷贝：读面返回副本，改副本不影响图内边表" {
  let g = bidir("a", "b")
  let outs = g.out_edges("a")
  let _ = outs.remove(0)
  assert_eq(g.out_edges("a").length(), 1)
}

///|
test "INV-G2 有向语义：a→b 不产生 b→a（有向边集）" {
  let g = @core.InMemoryGraph::new()
  g.add_edge("a", "b")
  assert_eq(g.out_edges("a").length(), 1)
  assert_eq(g.out_edges("b").length(), 0)
  assert_eq(g.in_edges("b").length(), 1)
  assert_eq(g.in_edges("a").length(), 0)
}

///|
test "INV-G2 加权/typed 边与 out_degree 直达面（PageRank 预计算支撑）" {
  let g = @core.InMemoryGraph::new()
  g.add_edge_weighted("a", "b", 2.0, Some("dep"))
  g.add_edge_weighted("a", "c", 1.0, None)
  g.add_edge("c", "b")
  assert_eq(g.out_edges("a").length(), 2)
  assert_eq(g.out_edges("a")[0].weight, 2.0)
  assert_eq(g.out_edges("a")[0].edge_type, Some("dep"))
  assert_eq(g.out_degree("a"), 2)
  assert_eq(g.out_degree("c"), 1)
  assert_eq(g.in_edges("b").length(), 2)
}
