/// INV-R3 契约测试（WI1 增量①-④，闭裁决 (a)-(d) 逐项）：复合键、Excel 行列
/// 投影（`-`/blank 缺格语义）、缺格 NULL_ACTION 面、双钩子（afterExecute 恒执行）、
/// 执行日志门控 + trace 面、RuleManager 复合键装载。

///|
test "rule key: name@version composite identity" {
  let k1 = rule_key("order.discount", "1.0.0")
  let k2 = rule_key("order.discount", "2.0.0")
  let k3 = rule_key("other.rule", "1.0.0")
  assert_true(k1.to_string() == "order.discount@1.0.0")
  assert_true(k1.to_string() != k2.to_string())
  assert_true(k1.to_string() != k3.to_string())
}

///|
test "project cell: dash / blank / whitespace / missing are CellMissing" {
  assert_true(project_cell(None) is CellMissing)
  assert_true(project_cell(Some("-")) is CellMissing)
  assert_true(project_cell(Some("")) is CellMissing)
  assert_true(project_cell(Some("  \t\n")) is CellMissing)
  match project_cell(Some("VIP >= 10")) {
    CellText(t) => assert_true(t == "VIP >= 10")
    CellMissing => fail("expected CellText")
  }
}

///|
test "project rule table: dims, missing count, out-of-range cell is missing" {
  let p = project_rule_table(["r0", "r1"], ["c0", "c1", "c2"], [
    [Some("a"), None, Some("-")],
    [Some("  "), Some("b"), None],
  ])
  assert_true(p is Ok(_))
  let proj = p.unwrap()
  assert_true(proj.row_labels == ["r0", "r1"])
  assert_true(proj.col_labels == ["c0", "c1", "c2"])
  assert_true(proj.missing_cell_count() == 4)
  // 越界下标 = 缺省格（宿主网格边界最小投影）
  assert_true(proj.cell(5, 5) is CellMissing)
  assert_true(proj.cell(1, 1) is CellText("b"))
}

///|
test "project rule table: dim mismatch is typed Err (Guard projection)" {
  let bad = project_rule_table(["r0"], ["c0", "c1"], [[Some("a")]])
  assert_true(bad is Err(_))
  let bad_rows = project_rule_table(["r0", "r1"], ["c0"], [[Some("a")]])
  assert_true(bad_rows is Err(_))
}

///|
test "null_action_outputs: empty list = NULL_ACTION face (skip, no error)" {
  // RuleModelCompiler.java:150：缺格 → outputs[i][j]=NULL_ACTION——查无输出即跳过
  assert_true(null_action_outputs().length() == 0)
}

///|
test "matrix cells from projection: missing cells map to empty outputs" {
  let p = project_rule_table(["r0", "r1"], ["c0", "c1"], [
    [Some("10"), None],
    [Some("-"), Some("20")],
  ]).unwrap()
  let compiled = matrix_cells_from_projection(p, fn(text) {
    [
      {
        name: "amount",
        source: @tree.OLit(@vae.VInt(text.length().to_int64())),
      },
    ]
  })
  assert_true(compiled.get(@mx.cell_key(0, 0)).unwrap().length() == 1)
  assert_true(compiled.get(@mx.cell_key(0, 1)).unwrap().length() == 0) // None → NULL_ACTION
  assert_true(compiled.get(@mx.cell_key(1, 0)).unwrap().length() == 0) // "-" → NULL_ACTION
  assert_true(compiled.get(@mx.cell_key(1, 1)).unwrap().length() == 1)
}

///|
test "missing cell end-to-end: matrix hit with NULL_ACTION cell yields no output" {
  let p = project_rule_table(["r0"], ["c0", "c1"], [[Some("x"), None]]).unwrap()
  let row_decider = @tree.leaf(predicate=Compare(OpEq, "r", @vae.VInt(0L)), outputs=[])
  let col_kids = [
    @tree.leaf(predicate=Compare(OpEq, "c", @vae.VInt(0L))),
    @tree.leaf(predicate=Compare(OpEq, "c", @vae.VInt(1L))),
  ]
  let col_decider = @tree.node(children=col_kids)
  let m = @mx.MatrixRule::new(
    row_decider,
    col_decider,
    matrix_cells_from_projection(p, fn(text) {
      [{ name: "grade", source: @tree.OLit(@vae.VStr(text)), }]
    }),
  )
  let e = @tree.Evidence::new()
  e.set("r", @vae.VInt(0L))
  e.set("c", @vae.VInt(0L))
  let hit = @mx.execute_matrix(m, e)
  assert_true(hit.hit)
  assert_true(hit.rt.get_output_list("grade").length() == 1)
  // 缺格列：命中但查无输出（NULL_ACTION 跳过，不报错无默认值）
  let e2 = @tree.Evidence::new()
  e2.set("r", @vae.VInt(0L))
  e2.set("c", @vae.VInt(1L))
  let miss = @mx.execute_matrix(m, e2)
  assert_true(miss.hit)
  assert_true(miss.rt.get_output_list("grade").length() == 0)
}

///|
test "hooks: before runs first, after runs REGARDLESS of match" {
  let events : Array[String] = []
  let ctx = RuleExecContext::new(rule_key("k", "1"), collect_log=true)
  let hooks = rule_hooks(
    before=Some(fn(c) {
      events.push("before")
      c.log("b")
    }),
    after=Some(fn(c) {
      events.push("after:\{c.last_matched.unwrap()}")
      c.log("a")
    }),
  )
  let miss_tree = @tree.node(children=[
    @tree.leaf(predicate=Compare(OpEq, "x", @vae.VStr("no")), outputs=[
      { name: "o", source: @tree.OLit(@vae.VInt(1L)), },
    ]),
  ])
  let e = @tree.Evidence::new()
  e.set("x", @vae.VStr("hit-me-not"))
  let r = execute_decorated(ctx, hooks, fn() raise @tree.RuleError {
    @tree.execute_tree(miss_tree, e)
  })
  // 未命中：after 仍然执行（DecoratedExecutableRule.java:16-36 钉定语义）
  assert_false(r.hit)
  assert_true(events == ["before", "after:false"])
  assert_true(ctx.log_messages == ["b", "a"])
  assert_true(ctx.last_matched.unwrap() == false)
}

///|
test "hooks: trace record captures outputs on hit" {
  let ctx = RuleExecContext::new(rule_key("k", "1"))
  let hooks = rule_hooks(after=Some(fn(_c) { () }))
  let tree = @tree.node(children=[
    @tree.leaf(predicate=Compare(OpEq, "x", @vae.VStr("y")), outputs=[
      { name: "o1", source: @tree.OLit(@vae.VInt(7L)), },
    ]),
  ])
  let e = @tree.Evidence::new()
  e.set("x", @vae.VStr("y"))
  let r = execute_decorated(ctx, hooks, fn() raise @tree.RuleError {
    @tree.execute_tree(tree, e)
  })
  assert_true(r.hit)
  assert_true(ctx.last_matched.unwrap() == true)
  assert_true(ctx.last_outputs == [("o1", @vae.VInt(7L))])
  // 默认 collect_log=false：不收集执行日志
  assert_true(ctx.log_messages.length() == 0)
}

///|
test "rule manager: register / load by composite key, dup rejected, miss Err" {
  let mgr = RuleManager::new()
  let tree = @tree.leaf(outputs=[
    { name: "o", source: @tree.OLit(@vae.VBool(true)), },
  ])
  let d1 = rule_definition(rule_key("r", "1.0.0"), RTree(tree))
  let d2 = rule_definition(rule_key("r", "2.0.0"), RTree(tree))
  assert_true(mgr.register(d1) is Ok(_))
  assert_true(mgr.register(d2) is Ok(_)) // 同名不同版本 = 不同身份
  assert_true(
    mgr.register(rule_definition(rule_key("r", "1.0.0"), RTree(tree))) is Err(_),
  )
  assert_true(mgr.size() == 2)
  assert_true(mgr.load(rule_key("r", "2.0.0")) is Ok(_))
  assert_true(mgr.load(rule_key("r", "9.9.9")) is Err(_))
}

///|
test "rule body: tree and matrix bodies load through one manager" {
  let mgr = RuleManager::new()
  let tree = @tree.leaf(outputs=[])
  let row = @tree.leaf(predicate=Compare(OpEq, "r", @vae.VInt(0L)))
  let col = @tree.leaf(predicate=Compare(OpEq, "c", @vae.VInt(0L)))
  let m = @mx.MatrixRule::new(row, col, Map::from_array([]))
  assert_true(
    mgr.register(rule_definition(rule_key("t", "1"), RTree(tree))) is Ok(_),
  )
  assert_true(
    mgr.register(rule_definition(rule_key("m", "1"), RMatrix(m))) is Ok(_),
  )
  match mgr.load(rule_key("m", "1")) {
    Ok(def) =>
      match def.body {
        RMatrix(_) => ()
        RTree(_) => fail("expected RMatrix")
      }
    Err(e) => fail(e)
  }
}
