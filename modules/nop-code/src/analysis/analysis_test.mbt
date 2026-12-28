///|
// analysis 包测试：调用图构建（edge_type="calls"）、显式入口 BFS 可达性、
// 死代码补集、SCC 环报告、拓扑调用序、未知入口/未知 callee 排除。

///|
fn chain_index() -> @index.CodeIndex raise {
  // a → b → c
  let b = @index.IndexBuilder::new()
  b.add_unit_text("a", "b()")
  b.add_unit_text("b", "c()")
  b.add_unit_text("c", "1 + 2")
  b.finish()
}

///|
test "INV-N1 调用图构建：resolved 边 edge_type=calls、unresolved 边不入图" {
  let b = @index.IndexBuilder::new()
  b.add_unit_text("u", "ghost()")
  b.add_unit_text("v", "w()")
  b.add_unit_text("w", "1")
  let g = @analysis.build_graph(b.finish())
  assert_eq(g.node_count(), 3)
  // 仅 v→w resolved；u→ghost 不入图
  assert_eq(g.edge_count(), 1)
  let outs = g.out_edges("v")
  assert_eq(outs.length(), 1)
  assert_eq(outs[0].target_id, "w")
  assert_eq(outs[0].edge_type, Some("calls"))
}

///|
test "INV-N2 三单元链 a→b→c、入口 {a}：全部可达，死代码空" {
  let idx = chain_index()
  let g = @analysis.build_graph(idx)
  let reach = @analysis.reachable_units(g, ["a"], @analysis.MAX_DEPTH)
  assert_eq(reach, ["a", "b", "c"])
  assert_eq(@analysis.dead_units(idx, reach), [])
}

///|
test "INV-N3 链 a→b + 孤儿 d、入口 {a}：死代码 = {d}" {
  let b = @index.IndexBuilder::new()
  b.add_unit_text("a", "b()")
  b.add_unit_text("b", "1")
  b.add_unit_text("d", "2")
  let idx = b.finish()
  let g = @analysis.build_graph(idx)
  let reach = @analysis.reachable_units(g, ["a"], @analysis.MAX_DEPTH)
  assert_eq(reach, ["a", "b"])
  assert_eq(@analysis.dead_units(idx, reach), ["d"])
}

///|
test "INV-N4 空入口集：全部单元死代码（显式入口语义）" {
  let idx = chain_index()
  let g = @analysis.build_graph(idx)
  let reach = @analysis.reachable_units(g, [], @analysis.MAX_DEPTH)
  assert_eq(reach, [])
  assert_eq(@analysis.dead_units(idx, reach), ["a", "b", "c"])
}

///|
test "INV-N5 递归环 a↔b：SCC 报告单环 [a,b]，可达性含双方" {
  let b = @index.IndexBuilder::new()
  b.add_unit_text("a", "b()")
  b.add_unit_text("b", "a()")
  let idx = b.finish()
  let g = @analysis.build_graph(idx)
  let reach = @analysis.reachable_units(g, ["a"], @analysis.MAX_DEPTH)
  assert_eq(reach, ["a", "b"])
  assert_eq(@analysis.dead_units(idx, reach), [])
  let cycles = @analysis.cycle_report(g)
  assert_eq(cycles.length(), 1)
  assert_eq(cycles[0], ["a", "b"])
}

///|
test "INV-N5 菱形 a→{b,c}→d：单入口全可达，零环" {
  let b = @index.IndexBuilder::new()
  b.add_unit_text("a", "b() + c()")
  b.add_unit_text("b", "d()")
  b.add_unit_text("c", "d()")
  b.add_unit_text("d", "1")
  let idx = b.finish()
  let g = @analysis.build_graph(idx)
  assert_eq(g.edge_count(), 4)
  let report = @analysis.analyze(idx, ["a"], @analysis.MAX_DEPTH)
  assert_eq(report.reachable, ["a", "b", "c", "d"])
  assert_eq(report.dead_units, [])
  assert_eq(report.cycles, [])
}

///|
test "INV-N6 拓扑调用序：链 a→b→c（nop-graph topological_sort 复用）" {
  let idx = chain_index()
  let g = @analysis.build_graph(idx)
  assert_eq(@analysis.call_order(g), ["a", "b", "c"])
}

///|
test "INV-N7 未知入口 EUnknownUnit fail-loud；未知 callee 排除出可达性" {
  let b = @index.IndexBuilder::new()
  b.add_unit_text("u", "ghost()")
  let idx = b.finish()
  let g = @analysis.build_graph(idx)
  // u 为入口自身可达；ghost 无边不可达（且不存在该节点）
  assert_eq(@analysis.reachable_units(g, ["u"], @analysis.MAX_DEPTH), ["u"])
  let r = Ok(@analysis.analyze(idx, ["nosuch"], @analysis.MAX_DEPTH)) catch {
    e => Err(e)
  }
  match r {
    Err(@index.CodeError::EUnknownUnit("nosuch")) => ()
    _ => abort("expected EUnknownUnit(nosuch)")
  }
}

///|
test "INV-N2 BFS 深度层：max_depth=1 时仅入口直接层" {
  let idx = chain_index()
  let g = @analysis.build_graph(idx)
  assert_eq(@analysis.reachable_units(g, ["a"], 1), ["a", "b"])
  assert_eq(@analysis.reachable_units(g, ["a"], 0), ["a"])
}
