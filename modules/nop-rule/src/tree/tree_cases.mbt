/// INV-R1 契约测试（闭裁决 (a)/(c)/(e) 逐项）：first-match 声明序、multiMatch
/// 收集、ALWAYS_TRUE 兜底、结构性叶、输出顺序累积（含 valueExpr 表达式面）、
/// 错误路径（EBadExpr/EDimOverflow）、谓词子集正负例。

///|
fn err_name(e : RuleError) -> String {
  match e {
    EBadExpr(n) => "EBadExpr(\{n})"
    EDimOverflow(n) => "EDimOverflow(\{n})"
    EOutputEmpty(n) => "EOutputEmpty(\{n})"
    EWeightSizeMismatch(n) => "EWeightSizeMismatch(\{n})"
    EBadAggregate(n) => "EBadAggregate(\{n})"
  }
}

///|
fn ev(pairs : Array[(String, @vae.Value)]) -> Evidence {
  let e = Evidence::new()
  for p in pairs {
    e.set(p.0, p.1)
  }
  e
}

///|
fn out(name : String, v : @vae.Value) -> RuleOutputValue {
  { name, source: OLit(v), }
}

///|
fn out_expr(name : String, e : @xlang.Expr) -> RuleOutputValue {
  { name, source: OExpr(e), }
}

///|
fn run(t : TreeNode, e : Evidence) -> RuleResult raise Error {
  let box : Array[RuleError] = []
  let r = execute_tree(t, e) catch {
    err => {
      box.push(err)
      { hit: false, rt: RuleRuntime::new(), }
    }
  }
  if box.length() > 0 {
    fail("unexpected rule error: \{err_name(box[0])}")
  }
  r
}

///|
fn fail_run(t : TreeNode, e : Evidence) -> RuleError raise Error {
  let box : Array[RuleError] = []
  let r = execute_tree(t, e) catch {
    err => {
      box.push(err)
      { hit: false, rt: RuleRuntime::new(), }
    }
  }
  if box.length() == 0 {
    fail("expected error, got hit=\{r.hit}")
  }
  box[0]
}

///|
/// ① first-match 声明序：三个子分支按声明序求值，仅首个命中分支（child2）射输出
test "① first-match: declaration order, first matching branch wins" {
  let c1 = node(predicate=Compare(OpEq, "x", VStr("a")), outputs=[
    out("o", VStr("c1")),
  ])
  let c2 = node(predicate=Compare(OpEq, "x", VStr("b")), outputs=[
    out("o", VStr("c2")),
  ])
  let c3 = node(predicate=Compare(OpEq, "x", VStr("b")), outputs=[
    out("o", VStr("c3")),
  ])
  let root = node(children=[c1, c2, c3])
  let r = run(root, ev([("x", VStr("b"))]))
  assert_true(r.hit)
  assert_eq(r.rt.outputs, [("o", VStr("c2"))])
}

///|
/// ② multiMatch=true 继续收集全部命中分支（声明序累积）
test "② multi-match: collect all matching branches in declaration order" {
  let c1 = node(predicate=Compare(OpEq, "x", VStr("b")), outputs=[
    out("o", VInt(1L)),
  ])
  let c2 = node(predicate=In("x", [VStr("a"), VStr("b")]), outputs=[
    out("o", VInt(2L)),
  ])
  let c3 = node(predicate=Compare(OpEq, "x", VStr("c")), outputs=[
    out("o", VInt(3L)),
  ])
  let root = node(multi_match=true, children=[c1, c2, c3])
  let r = run(root, ev([("x", VStr("b"))]))
  assert_true(r.hit)
  assert_eq(r.rt.outputs, [("o", VInt(1L)), ("o", VInt(2L))])
}

///|
/// ③ predicate 缺省 → ALWAYS_TRUE 兜底（compilePredicate 投影）：无条件命中
test "③ always-true: default predicate is unconditional fallback branch" {
  let c1 = node(predicate=Compare(OpEq, "x", VStr("zzz")), outputs=[
    out("hit", VBool(true)),
  ])
  let fallback = leaf(outputs=[out("hit", VBool(false))]) // 无 children + 默认谓词 = 兜底分支形态
  let root = node(children=[c1, fallback])
  let r = run(root, ev([("x", VStr("b"))]))
  assert_true(r.hit)
  assert_eq(r.rt.outputs, [("hit", VBool(false))])
}

///|
/// ④ 结构性叶：无 children 即叶（即便带谓词）；谓词失败子树整体 false
test "④ structural leaf + subtree-false semantics" {
  let l = leaf(predicate=Compare(OpEq, "x", VStr("b")), outputs=[
    out("o", VStr("leaf")),
  ])
  let r1 = run(l, ev([("x", VStr("b"))]))
  assert_true(r1.hit)
  assert_eq(r1.rt.outputs, [("o", VStr("leaf"))])
  let r2 = run(l, ev([("x", VStr("a"))]))
  assert_false(r2.hit)
  assert_eq(r2.rt.outputs.length(), 0)
}

///|
/// ⑤ 输出顺序累积（SeqEvalAction 顺序面）+ valueExpr 经 nop-xlang 求值
test "⑤ outputs: sequential accumulation incl. valueExpr via xlang" {
  let l = leaf(outputs=[
    out("a", VInt(2L)),
    out_expr("b", EBin("+", EVar("a"), ENum("40"))),
    out("c", VStr("lit")),
  ])
  let r = run(l, ev([("a", VInt(2L))]))
  assert_true(r.hit)
  assert_eq(r.rt.outputs, [
    ("a", VInt(2L)),
    ("b", VInt(42L)),
    ("c", VStr("lit")),
  ])
}

///|
/// ⑥ 错误路径：valueExpr 求值失败 → EBadExpr
test "⑥ error: bad valueExpr raises EBadExpr" {
  let l = leaf(outputs=[out_expr("x", EBin("+", EVar("missing"), ENum("1")))])
  assert_eq(fail_run(l, ev([])), EBadExpr("x"))
}

///|
/// ⑦ 维度上限：叶数 ≥500 → build_tree EDimOverflow（compileMatrix Guard 投影）
test "⑦ dim cap: 500 leaves raise EDimOverflow" {
  let kids : Array[TreeNode] = []
  for _ in 0..<500 {
    kids.push(leaf(outputs=[out("k", VInt(0L))]))
  }
  let root = node(children=kids)
  let box : Array[RuleError] = []
  let _ = build_tree(root, what="row") catch {
    e => {
      box.push(e)
      root
    }
  }
  assert_eq(box[0], EDimOverflow("row"))
}

///|
/// ⑧ 上限以下正常：499 叶 build_tree 成功且叶下标按声明序编号（calcLeafIndex 面）
test "⑧ leaf index numbering below cap (499 leaves ok)" {
  let kids : Array[TreeNode] = []
  for _ in 0..<499 {
    kids.push(leaf())
  }
  let root = build_tree(node(children=kids), what="t")
  assert_eq(root.children[0].leaf_index, 0)
  assert_eq(root.children[498].leaf_index, 498)
  let m = match_leaves(root, ev([]), true)
  assert_eq(m.length(), 499)
  assert_eq(m[0], 0)
  assert_eq(m[498], 498)
}

///|
/// ⑨ 谓词子集矩阵：eq/ne/gt/ge/lt/le/in/and/or 正负例 + 证据缺失/VNull/不可比不命中
test "⑨ predicate subset matrix over Value (eq/ne/compare/in/and/or)" {
  let e2 = ev([
    ("n", VInt(2L)),
    ("s", VStr("x")),
    ("d", VDec(@vae.Dec::{ unscaled: 150L, scale: 2, })),
  ])
  assert_true(eval_predicate(Compare(OpEq, "n", VInt(2L)), e2))
  assert_false(eval_predicate(Compare(OpEq, "n", VInt(3L)), e2))
  assert_true(eval_predicate(Compare(OpNe, "n", VInt(3L)), e2))
  assert_true(
    eval_predicate(
      Compare(OpGt, "d", VDec(@vae.Dec::{ unscaled: 100L, scale: 2, })),
      e2,
    ),
  )
  assert_true(eval_predicate(Compare(OpGe, "n", VInt(2L)), e2))
  assert_true(eval_predicate(Compare(OpLt, "n", VInt(3L)), e2))
  assert_false(eval_predicate(Compare(OpLe, "n", VInt(1L)), e2))
  // 序比较跨类型不可比 → 不命中
  assert_false(eval_predicate(Compare(OpGt, "n", VStr("zz")), e2))
  assert_true(eval_predicate(In("s", [VStr("a"), VStr("x")]), e2))
  assert_false(eval_predicate(In("s", [VStr("a")]), e2))
  assert_false(eval_predicate(In("missing", [VStr("a")]), e2))
  assert_true(eval_predicate(And(Compare(OpEq, "n", VInt(2L)), AlwaysTrue), e2))
  assert_false(
    eval_predicate(And(Compare(OpEq, "n", VInt(9L)), AlwaysTrue), e2),
  )
  assert_true(eval_predicate(Or(Compare(OpEq, "n", VInt(9L)), AlwaysTrue), e2))
  // 证据缺失 / VNull 比较一律不命中
  assert_false(eval_predicate(Compare(OpEq, "missing", VStr("x")), e2))
  assert_false(eval_predicate(Compare(OpEq, "n", VNull), e2))
}

///|
/// ⑩ multiMatch 语义在分支层消费：根 first-match 但内层分支 multi=true 继续收集
test "⑩ multi-match flag consumed at branch level" {
  let inner = node(multi_match=true, children=[
    leaf(predicate=Compare(OpEq, "x", VStr("b")), outputs=[out("o", VInt(1L))]),
    leaf(predicate=Compare(OpEq, "x", VStr("b")), outputs=[out("o", VInt(2L))]),
  ])
  let root = node(children=[
    leaf(predicate=Compare(OpEq, "x", VStr("zz"))),
    inner,
  ])
  let r = run(root, ev([("x", VStr("b"))]))
  assert_true(r.hit)
  assert_eq(r.rt.outputs, [("o", VInt(1L)), ("o", VInt(2L))])
}

///|
/// ⑪ 未命中：decider 全败 → hit=false 且输出空（NULL_ACTION 形态）
test "⑪ no match: hit=false, outputs empty" {
  let root = node(children=[
    leaf(predicate=Compare(OpEq, "x", VStr("a")), outputs=[out("o", VInt(1L))]),
  ])
  let r = run(root, ev([("x", VStr("q"))]))
  assert_false(r.hit)
  assert_eq(r.rt.outputs.length(), 0)
}

///|
/// ⑫ get_output_list 同名累积（聚合面输入）与 RuleRuntime 扁平列表形态
test "⑫ runtime: get_output_list accumulates by name" {
  let rt = RuleRuntime::new()
  rt.add_output("a", VInt(1L))
  rt.add_output("b", VStr("x"))
  rt.add_output("a", VInt(2L))
  assert_eq(rt.outputs.length(), 3)
  assert_eq(rt.get_output_list("a"), [VInt(1L), VInt(2L)])
  assert_eq(rt.get_output_list("zz"), [])
}
