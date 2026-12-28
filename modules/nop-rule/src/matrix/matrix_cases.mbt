/// INV-R2 契约测试（闭裁决 (b)/(c)/(d) 逐项）：row→col 求值序、笛卡尔积、
/// 缺格 NULL_ACTION、AB 单元名、维上限、8 聚合方法、默认 last、权重数校验、
/// mandatory 空、树/矩阵两条路径聚合覆盖。

///|
fn err_name(e : @tree.RuleError) -> String {
  match e {
    @tree.EBadExpr(n) => "EBadExpr(\{n})"
    @tree.EDimOverflow(n) => "EDimOverflow(\{n})"
    @tree.EOutputEmpty(n) => "EOutputEmpty(\{n})"
    @tree.EWeightSizeMismatch(n) => "EWeightSizeMismatch(\{n})"
    @tree.EBadAggregate(n) => "EBadAggregate(\{n})"
  }
}

///|
fn ev(pairs : Array[(String, @vae.Value)]) -> @tree.Evidence {
  let e = @tree.Evidence::new()
  for p in pairs {
    e.set(p.0, p.1)
  }
  e
}

///|
fn out(name : String, v : @vae.Value) -> @tree.RuleOutputValue {
  { name, source: @tree.OLit(v), }
}

///|
fn cells(
  entries : Array[(String, Array[@tree.RuleOutputValue])],
) -> Map[String, Array[@tree.RuleOutputValue]] {
  let m : Map[String, Array[@tree.RuleOutputValue]] = Map::from_array([])
  for en in entries {
    m.set(en.0, en.1)
  }
  m
}

///|
fn row_leaves(n : Int32, multi~ : Bool = false) -> @tree.TreeNode {
  let kids : Array[@tree.TreeNode] = []
  for i in 0..<n {
    kids.push(@tree.leaf(predicate=Compare(OpEq, "r", VInt(i.to_int64()))))
  }
  @tree.node(multi_match=multi, children=kids)
}

///|
fn col_leaves(n : Int32, multi~ : Bool = false) -> @tree.TreeNode {
  let kids : Array[@tree.TreeNode] = []
  for i in 0..<n {
    kids.push(@tree.leaf(predicate=Compare(OpEq, "c", VInt(i.to_int64()))))
  }
  @tree.node(multi_match=multi, children=kids)
}

///|
fn run_mx(m : MatrixRule, e : @tree.Evidence) -> @tree.RuleResult raise Error {
  let box : Array[@tree.RuleError] = []
  let r = execute_matrix(m, e) catch {
    err => {
      box.push(err)
      { hit: false, rt: @tree.RuleRuntime::new(), }
    }
  }
  if box.length() > 0 {
    fail("unexpected rule error: \{err_name(box[0])}")
  }
  r
}

///|
fn norm_ok(
  rt : @tree.RuleRuntime,
  defs : Array[OutputDefine],
) -> Array[(String, @vae.Value)] raise Error {
  let box : Array[@tree.RuleError] = []
  let r = normalize(rt, defs) catch {
    e => {
      box.push(e)
      []
    }
  }
  if box.length() > 0 {
    fail("unexpected aggregate error: \{err_name(box[0])}")
  }
  r
}

///|
fn norm_fail(
  rt : @tree.RuleRuntime,
  defs : Array[OutputDefine],
) -> @tree.RuleError raise Error {
  let box : Array[@tree.RuleError] = []
  let _ = normalize(rt, defs) catch {
    e => {
      box.push(e)
      []
    }
  }
  if box.length() == 0 {
    fail("expected aggregate error")
  }
  box[0]
}

///|
/// ① AB 单元名投影：0→A 25→Z 26→AA 701→ZZ 702→AAA；key = 行字母+列字母
test "① cell position AB-name projection" {
  assert_eq(col_letters(0), "A")
  assert_eq(col_letters(25), "Z")
  assert_eq(col_letters(26), "AA")
  assert_eq(col_letters(701), "ZZ")
  assert_eq(col_letters(702), "AAA")
  assert_eq(cell_key(0, 0), "AA")
  assert_eq(cell_key(1, 2), "BC")
  assert_eq(cell_key(26, 0), "AAA")
}

///|
/// ② 先 row 后 col：2×2 矩阵取 BA 格恰一次（非 multiMatch 单一 first-match）
test "② row-then-col: single first-match row×col → exactly one cell" {
  let m = MatrixRule::new(
    row_leaves(2),
    col_leaves(2),
    cells([
      ("AA", [out("o", VStr("aa"))]),
      ("BA", [out("o", VStr("ba"))]),
      ("AB", [out("o", VStr("ab"))]),
      ("BB", [out("o", VStr("bb"))]),
    ]),
  )
  let r = run_mx(m, ev([("r", VInt(1L)), ("c", VInt(0L))]))
  assert_true(r.hit)
  assert_eq(r.rt.outputs, [("o", VStr("ba"))])
}

///|
/// ③ multiMatch 笛卡尔积：2 row 叶 × 2 col 叶 → 4 格行优先序
test "③ cartesian: multiMatch rows × cols in row-major order" {
  let m = MatrixRule::new(
    row_leaves(2, multi=true),
    col_leaves(2, multi=true),
    cells([
      ("AA", [out("o", VInt(1L))]),
      ("AB", [out("o", VInt(2L))]),
      ("BA", [out("o", VInt(3L))]),
      ("BB", [out("o", VInt(4L))]),
    ]),
  )
  // 证据不区分行/列（两叶谓词同参不同证据——用 In 全命中）
  let e = ev([])
  let r = run_mx(m, e)
  assert_false(r.hit) // 谓词对空证据全不命中
  // 改用 ALWAYS_TRUE 叶重列
  let t1 = @tree.leaf(outputs=[out("o", VInt(1L))])
  let t2 = @tree.leaf(outputs=[out("o", VInt(2L))])
  let m2 = MatrixRule::new(
    @tree.node(multi_match=true, children=[t1, t2]),
    col_leaves(0),
    cells([]),
  )
  ignore(m2)
  let kids_r : Array[@tree.TreeNode] = [
    @tree.leaf(outputs=[out("o", VInt(1L))]),
    @tree.leaf(outputs=[out("o", VInt(2L))]),
  ]
  let kids_c : Array[@tree.TreeNode] = [
    @tree.leaf(outputs=[out("c", VStr("c0"))]),
    @tree.leaf(outputs=[out("c", VStr("c1"))]),
  ]
  let m3 = MatrixRule::new(
    @tree.node(multi_match=true, children=kids_r),
    @tree.node(multi_match=true, children=kids_c),
    cells([
      ("AA", [out("o", VInt(10L))]),
      ("AB", [out("o", VInt(20L))]),
      ("BA", [out("o", VInt(30L))]),
      ("BB", [out("o", VInt(40L))]),
    ]),
  )
  let r3 = run_mx(m3, e)
  assert_true(r3.hit)
  assert_eq(r3.rt.outputs, [
    ("o", VInt(10L)),
    ("o", VInt(20L)),
    ("o", VInt(30L)),
    ("o", VInt(40L)),
  ])
}

///|
/// ④ 缺格/空 outputs → NULL_ACTION：不报错、无默认值；hit 仍由 decider 决定
test "④ miss cell: NULL_ACTION, no error, no default" {
  let m = MatrixRule::new(
    row_leaves(2),
    col_leaves(2),
    cells([("AB", [out("o", VStr("ab"))])]),
  )
  let r1 = run_mx(m, ev([("r", VInt(0L)), ("c", VInt(0L))])) // 缺格 AA
  assert_true(r1.hit)
  assert_eq(r1.rt.outputs.length(), 0)
  let r2 = run_mx(m, ev([("r", VInt(0L)), ("c", VInt(1L))])) // 命中 AB
  assert_eq(r2.rt.outputs, [("o", VStr("ab"))])
  let empty = MatrixRule::new(
    row_leaves(2),
    col_leaves(2),
    cells([("BA", [])]), // 空 outputs 同 NULL_ACTION
  )
  let r3 = run_mx(empty, ev([("r", VInt(1L)), ("c", VInt(0L))]))
  assert_true(r3.hit)
  assert_eq(r3.rt.outputs.length(), 0)
  // decider 不命中 → hit=false（命中与否只由 decider 决定）
  let r4 = run_mx(m, ev([("r", VInt(9L)), ("c", VInt(0L))]))
  assert_false(r4.hit)
}

///|
/// ⑤ 维上限：<500 守卫——500 col 叶 → EDimOverflow(col)（构造期 Guard 投影）
test "⑤ dim cap: 500-leaf col decider raises EDimOverflow" {
  let kids : Array[@tree.TreeNode] = []
  for _ in 0..<500 {
    kids.push(@tree.leaf())
  }
  let over = @tree.node(children=kids)
  let box : Array[@tree.RuleError] = []
  let _ = MatrixRule::new(row_leaves(2), over, cells([])) catch {
    e => {
      box.push(e)
      MatrixRule::{
        row_decider: row_leaves(2),
        col_decider: over,
        cells: cells([]),
      }
    }
  }
  assert_eq(box[0], @tree.EDimOverflow("col"))
}

///|
/// ⑥ 聚合·树路径：multiMatch 多命中累积值列表 → min/max/sum/first/last/list
test "⑥ aggregation via tree path: min/max/sum/first/last/list" {
  let t = @tree.node(multi_match=true, children=[
    @tree.leaf(outputs=[out("v", VInt(3L)), out("s", VStr("a"))]),
    @tree.leaf(outputs=[out("v", VInt(1L))]),
    @tree.leaf(outputs=[out("v", VInt(2L))]),
  ])
  let r = @tree.execute_tree(t, ev([]))
  assert_eq(r.rt.get_output_list("v"), [VInt(3L), VInt(1L), VInt(2L)])
  assert_eq(norm_ok(r.rt, [out_define("v", aggregate=Some(AggMin))]), [
    ("v", VInt(1L)),
  ])
  assert_eq(norm_ok(r.rt, [out_define("v", aggregate=Some(AggMax))]), [
    ("v", VInt(3L)),
  ])
  assert_eq(norm_ok(r.rt, [out_define("v", aggregate=Some(AggSum))]), [
    ("v", VInt(6L)),
  ])
  assert_eq(norm_ok(r.rt, [out_define("v", aggregate=Some(AggFirst))]), [
    ("v", VInt(3L)),
  ])
  assert_eq(norm_ok(r.rt, [out_define("v", aggregate=Some(AggLast))]), [
    ("v", VInt(2L)),
  ])
  assert_eq(norm_ok(r.rt, [out_define("v", aggregate=Some(AggList))]), [
    ("v", VList([VInt(3L), VInt(1L), VInt(2L)])),
  ])
}

///|
/// ⑦ 聚合·矩阵路径：笛卡尔积累积 → avg + 默认 last（未声明 aggregate）
test "⑦ aggregation via matrix path: avg + undeclared default last" {
  let m = MatrixRule::new(
    @tree.node(multi_match=true, children=[@tree.leaf(), @tree.leaf()]),
    @tree.node(children=[@tree.leaf()]),
    cells([("AA", [out("v", VInt(10L))]), ("BA", [out("v", VInt(20L))])]),
  )
  let r = run_mx(m, ev([]))
  assert_true(r.hit)
  assert_eq(r.rt.get_output_list("v"), [VInt(10L), VInt(20L)])
  assert_eq(norm_ok(r.rt, [out_define("v", aggregate=Some(AggAvg))]), [
    ("v", VDec(@vae.Dec::{ unscaled: 15000000L, scale: 6, })),
  ])
  assert_eq(norm_ok(r.rt, [out_define("v")]), [("v", VInt(20L))])
}

///|
test "⑧ weighted_avg: <name>_weight outputs, weighted sum / weight sum" {
  let rt = @tree.RuleRuntime::new()
  rt.add_output("v", VDec(@vae.Dec::{ unscaled: 10L, scale: 0, }))
  rt.add_output("v_weight", VDec(@vae.Dec::{ unscaled: 1L, scale: 0, }))
  rt.add_output("v", VDec(@vae.Dec::{ unscaled: 20L, scale: 0, }))
  rt.add_output("v_weight", VDec(@vae.Dec::{ unscaled: 3L, scale: 0, }))
  assert_eq(
    norm_ok(rt, [out_define("v", aggregate=Some(AggWeightedAvg))]),
    [("v", VDec(@vae.Dec::{ unscaled: 17500000L, scale: 6, }))], // (10*1+20*3)/4=17.5
  )
}

///|
/// ⑨ 权重数≠值数 → EWeightSizeMismatch（ERR_RULE_AGGREGATE_WEIGHT_SIZE_NOT_MATCH）
test "⑨ weighted size mismatch raises EWeightSizeMismatch" {
  let rt = @tree.RuleRuntime::new()
  rt.add_output("v", VInt(1L))
  rt.add_output("v_weight", VInt(1L))
  rt.add_output("v", VInt(2L))
  assert_eq(
    norm_fail(rt, [
      out_define("v", aggregate=Some(AggWeightedAvg), use_weight=true),
    ]),
    EWeightSizeMismatch("v"),
  )
}

///|
/// ⑩ mandatory 空（命中时）→ EOutputEmpty；非 mandatory 空 → VNull 默认值
test "⑩ mandatory-empty error + non-mandatory VNull default" {
  let rt = @tree.RuleRuntime::new()
  assert_eq(
    norm_fail(rt, [out_define("x", aggregate=Some(AggSum), mandatory=true)]),
    EOutputEmpty("x"),
  )
  assert_eq(norm_ok(rt, [out_define("x", aggregate=Some(AggSum))]), [
    ("x", VNull),
  ])
  assert_eq(norm_ok(rt, [out_define("x")]), [("x", VNull)])
}

///|
/// ⑪ 未命中不聚合：miss → 输出空、mandatory 不强制（聚合仅命中后执行）
test "⑪ miss: no normalization, mandatory not enforced" {
  let m = MatrixRule::new(
    row_leaves(2),
    col_leaves(2),
    cells([("AA", [out("o", VInt(1L))])]),
  )
  let r = run_mx(m, ev([("r", VInt(9L)), ("c", VInt(9L))]))
  assert_false(r.hit)
  assert_eq(r.rt.outputs.length(), 0)
  // 上游聚合仅命中后执行：miss → normalize 不被调用、mandatory 不触发
  let outv : Array[(String, @vae.Value)] = if r.hit {
    norm_ok(r.rt, [out_define("o", aggregate=Some(AggSum), mandatory=true)])
  } else {
    []
  }
  assert_eq(outv, [])
}

///|
test "⑫ aggregate numeric convergence + incomparable EBadAggregate" {
  let rt = @tree.RuleRuntime::new()
  rt.add_output("v", VInt(1L))
  rt.add_output("v", VDec(@vae.Dec::{ unscaled: 25L, scale: 2, }))
  assert_eq(norm_ok(rt, [out_define("v", aggregate=Some(AggSum))]), [
    ("v", VDec(@vae.Dec::{ unscaled: 125L, scale: 2, })),
  ])
  // VList 不可比/不可加 → EBadAggregate（聚合数值面收敛失败）
  let bad = @tree.RuleRuntime::new()
  bad.add_output("t", VList([]))
  bad.add_output("t", VList([]))
  assert_eq(
    norm_fail(bad, [out_define("t", aggregate=Some(AggMin))]),
    EBadAggregate("t"),
  )
  assert_eq(
    norm_fail(bad, [out_define("t", aggregate=Some(AggSum))]),
    EBadAggregate("t"),
  )
}

///|
test "⑬ independent multiMatch flags: row multi × col single" {
  let m = MatrixRule::new(
    @tree.node(multi_match=true, children=[@tree.leaf(), @tree.leaf()]),
    @tree.node(children=[@tree.leaf()]),
    cells([("AA", [out("k", VStr("r0c0"))]), ("BA", [out("k", VStr("r1c0"))])]),
  )
  let r = run_mx(m, ev([]))
  assert_true(r.hit)
  assert_eq(r.rt.outputs, [("k", VStr("r0c0")), ("k", VStr("r1c0"))])
}
