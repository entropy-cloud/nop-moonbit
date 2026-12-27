/// path 包测试（runId exec-wi5kr-1）：PathQuery 默认值/hop 边界校验、
/// edge_type 过滤、min/max hops、node_filter 硬切断（start 例外）、
/// BFS 首达剪枝；MAX_HOPS_LIMIT=16 边界。

///|
/// 受检错误捕获（WI3 偏差③事实族先例；PathQuery 含函数字段不可 derive
/// Eq/Debug，判别经 match 模式完成、Ok 载荷经 unwrap 读取）。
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
fn[T] Att::unwrap(self : Att[T]) -> T? {
  match self {
    AOk(v) => Some(v)
    AErr(_) => None
  }
}

///|
/// typed 边图：a -dep→ b -dep→ c；a -rel→ x；x -dep→ c。
fn typed_graph() -> @core.InMemoryGraph {
  let g = @core.InMemoryGraph::new()
  g.add_edge_weighted("a", "b", 1.0, Some("dep"))
  g.add_edge_weighted("b", "c", 1.0, Some("dep"))
  g.add_edge_weighted("a", "x", 1.0, Some("rel"))
  g.add_edge_weighted("x", "c", 1.0, Some("dep"))
  g
}

///|
test "PathQuery 默认值 + hop 校验面：min<1/max<1 InvalidArgument、max>16 HopLimitExceeded、16 边界可过" {
  let q = @path.PathQuery::new()
  assert_eq(q.edge_type, None)
  assert_eq(q.node_filter is None, true)
  // hop 边界（上游 setMinHops/setMaxHops 校验面 + 裁决④错误面）
  match attempt(() => q.with_min_hops(0)) {
    AErr(@core.InvalidArgument(_)) => ()
    _ => assert_false(true, msg="min_hops=0 must raise InvalidArgument")
  }
  match attempt(() => q.with_max_hops(0)) {
    AErr(@core.InvalidArgument(_)) => ()
    _ => assert_false(true, msg="max_hops=0 must raise InvalidArgument")
  }
  match attempt(() => q.with_max_hops(17)) {
    AErr(@core.HopLimitExceeded(_)) => ()
    _ => assert_false(true, msg="max_hops=17 must raise HopLimitExceeded")
  }
  assert_eq(@path.MAX_HOPS_LIMIT, 16)
  // 上界边界值可过（builder 语义：返回新配置）
  assert_eq(attempt(() => q.with_max_hops(16)).unwrap() is Some(_), true)
}

///|
test "execute 默认查询：无过滤全可达（min_hops=1 起，不含 start）（INV-G7）" {
  let g = typed_graph()
  assert_eq(@path.execute(g, "a", @path.PathQuery::new()), ["b", "x", "c"])
  // 空/未知起点 → 仅 start 不入集（min_hops>=1）
  assert_eq(
    @path.execute(@core.InMemoryGraph::new(), "a", @path.PathQuery::new()),
    [],
  )
}

///|
test "execute edge_type 过滤作用于出边（INV-G7）" {
  let g = typed_graph()
  let q = @path.PathQuery::new().with_edge_type(Some("dep"))
  // a 出边仅 dep→b；x 被 rel 边隔离
  assert_eq(@path.execute(g, "a", q), ["b", "c"])
  let qr = @path.PathQuery::new().with_edge_type(Some("rel"))
  assert_eq(@path.execute(g, "a", qr), ["x"])
  // 不存在的类型 → 空集
  let qz = @path.PathQuery::new().with_edge_type(Some("ghost"))
  assert_eq(@path.execute(g, "a", qz), [])
}

///|
test "execute min/max hops 约束（INV-G7）" {
  let g = typed_graph()
  // min_hops=2：hop1 的 b/x 不入结果
  let q2 = @path.PathQuery::new().with_min_hops(2)
  assert_eq(@path.execute(g, "a", q2), ["c"])
  // min_hops=3 → 空集（无 3 跳可达节点）
  let q3 = @path.PathQuery::new().with_min_hops(3)
  assert_eq(@path.execute(g, "a", q3), [])
  // max_hops=1：仅 hop1 邻居入结果且不展开
  let q1 = @path.PathQuery::new().with_max_hops(1)
  assert_eq(@path.execute(g, "a", q1), ["b", "x"])
  // max_hops=1 + min_hops=1 组合
  let q11 = @path.PathQuery::new().with_min_hops(1).with_max_hops(1)
  assert_eq(@path.execute(g, "a", q11), ["b", "x"])
}

///|
test "execute node_filter：被过滤节点不进结果且不可穿越（start 例外）（INV-G7）" {
  let g = typed_graph()
  // 过滤 x：x 不入结果且被硬切断 → c 仅经 b 可达
  let qf = @path.PathQuery::new().with_node_filter(Some(fn(n) { n != "x" }))
  assert_eq(@path.execute(g, "a", qf), ["b", "c"])
  // 过滤 b：c 仍经 x 可达
  let qb = @path.PathQuery::new().with_node_filter(Some(fn(n) { n != "b" }))
  assert_eq(@path.execute(g, "a", qb), ["x", "c"])
  // 过滤 b + edge_type=rel：c 不可达
  let qbr = @path.PathQuery::new()
    .with_node_filter(Some(fn(n) { n != "b" }))
    .with_edge_type(Some("rel"))
  assert_eq(@path.execute(g, "a", qbr), ["x"])
  // start 自身被过滤仍可穿越（硬切断例外面）；其余过滤节点照常入结果
  let qs = @path.PathQuery::new().with_node_filter(
    Some(fn(n) { n != "a" && n != "b" }),
  )
  assert_eq(@path.execute(g, "a", qs), ["x", "c"])
}

///|
test "execute BFS 首达剪枝 + 环图线性终止（INV-G7）" {
  // 环 a→b→a + b→c：首达剪枝保证 a/b 不重复展开（线性复杂度）
  let g = @core.InMemoryGraph::new()
  g.add_edge("a", "b")
  g.add_edge("b", "a")
  g.add_edge("b", "c")
  assert_eq(@path.execute(g, "a", @path.PathQuery::new()), ["b", "c"])
  // 自环节点
  let s = @core.InMemoryGraph::new()
  s.add_edge("a", "a")
  assert_eq(@path.execute(s, "a", @path.PathQuery::new()), [])
}
