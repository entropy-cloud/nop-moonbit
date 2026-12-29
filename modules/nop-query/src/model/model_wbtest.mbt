/// model 包白盒测试矩阵：透传清单封闭常量（INV-QM2）、label 派生（INV-QM4）、
/// 校验序封闭（INV-QM3 ⑤裁决）、维度推断三规则（INV-QM5 ③裁决）。

///|
fn fld(name : String) -> QueryFieldBean {
  {
    owner: None,
    name,
    alias_name: None,
    agg_func: None,
    has_expression: false,
    formula: None,
    internal: false,
  }
}

///|
fn grp(name : String) -> GroupFieldBean {
  { owner: None, name, }
}

///|
fn default_query() -> QueryBean {
  {
    name: None,
    offset: 0L,
    limit: 0,
    cursor: None,
    find_prev: false,
    distinct: false,
    fields: None,
    aggregates: false,
    source_name: Some("t_main"),
    dim_fields: None,
    joins: None,
    left_join_props: None,
    filter: None,
    order_by: None,
    group_by: None,
    timeout: None,
    disable_logical_delete: false,
  }
}

///|
/// 校验错误分类（受检错误捕获：按变体具名臂 + 提前 return 承载）
fn validation_error(q : QueryBean) -> String {
  let _ = validate_query(q) catch {
    EUnsupportedFieldAttr(attr=a) => return "attr:\{a}"
    EDuplicateFieldLabel(label=l) => return "dup:\{l}"
    _ => return "other"
  }
  "none"
}

///|
test "透传清单封闭常量 11 项逐字（INV-QM2）" {
  assert_eq(pass_through_fields(), [
    "name", "sourceName", "filter", "cursor", "groupBy", "orderBy", "limit", "offset",
    "distinct", "leftJoinProps", "disableLogicalDelete",
  ])
}

///|
test "label 派生三态：alias ?? aggFunc(name) ?? name（INV-QM4）" {
  assert_eq(fld("amount").label(), "amount")
  assert_eq({ ..fld("amount"), agg_func: Some("sum"), }.label(), "sum(amount)")
  assert_eq(
    { ..fld("amount"), agg_func: Some("sum"), alias_name: Some("amt"), }.label(),
    "amt",
  )
}

///|
test "校验序 ①：query 级 aggregates 先于字段 expression（INV-QM3）" {
  let q = {
    ..default_query(),
    aggregates: true,
    fields: Some([{ ..fld("a"), has_expression: true, }]),
  }
  assert_eq(validation_error(q), "attr:aggregates")
}

///|
test "校验序 ②：expression 先于 formula（INV-QM3）" {
  let q = {
    ..default_query(),
    fields: Some([{ ..fld("a"), has_expression: true, formula: Some("x"), }]),
  }
  assert_eq(validation_error(q), "attr:expression")
}

///|
test "校验序 ③：formula 先于 label 唯一（INV-QM3）" {
  let q = {
    ..default_query(),
    fields: Some([{ ..fld("a"), formula: Some("x"), }, fld("a")]),
  }
  assert_eq(validation_error(q), "attr:formula")
}

///|
test "label 唯一：重复 label 报错（INV-QM3）" {
  let q = {
    ..default_query(),
    fields: Some([fld("a"), { ..fld("b"), alias_name: Some("a"), }]),
  }
  assert_eq(validation_error(q), "dup:a")
}

///|
test "干净查询校验通过（INV-QM3）" {
  assert_eq(
    validation_error({ ..default_query(), fields: Some([fld("a"), fld("b")]), }),
    "none",
  )
}

///|
test "推断规则一：显式 dimFields 逐字采用且优先于 groupBy（INV-QM5）" {
  let plan = infer_main_dims([fld("a")], Some(["d1", "d2"]), Some([grp("a")]), [
    "id",
  ])
  assert_eq(plan.dim_fields, ["d1", "d2"])
  assert_false(plan.global_agg)
}

///|
test "推断规则二：无显式维度 → groupBy 字段名序列（INV-QM5）" {
  let plan = infer_main_dims(
    [fld("a")],
    None,
    Some([grp("org"), grp("dept")]),
    ["id"],
  )
  assert_eq(plan.dim_fields, ["org", "dept"])
  assert_false(plan.global_agg)
}

///|
test "推断规则三：无聚合无维度 → 主键回退（INV-QM5）" {
  let plan = infer_main_dims([fld("a")], None, None, ["id"])
  assert_eq(plan.dim_fields, ["id"])
  assert_false(plan.global_agg)
}

///|
test "推断规则四：全聚合且无 groupBy/dimFields → 全局聚合空维度（INV-QM5）" {
  let agg = { ..fld("amount"), agg_func: Some("sum"), }
  let plan = infer_main_dims([agg], None, None, ["id"])
  assert_eq(plan.dim_fields, [])
  assert_true(plan.global_agg)
}

///|
test "contains_group_field 命中/未命中" {
  assert_true(contains_group_field([grp("org")], "org"))
  assert_false(contains_group_field([grp("org")], "dept"))
}

///|
/// INV-QF1 直映集合逐操作投影矩阵（FilterBeans FILTER_OP_* → Cond）
fn leaf_node(op : String, name : String, v : @vae.Value) -> FilterNode {
  FilterNode::leaf(op, name, v)
}

///|
test "Filter TreeBean 直映族：比较六操作/in/like 派生三操作/isNull/notNull → Cond（INV-QF1）" {
  assert_eq(
    filter_to_cond(leaf_node("eq", "a", @vae.VInt(1L))),
    @eql.Cond::Compare(
      @eql.Expr::Col("a"),
      @eql.CmpOp::CmpEq,
      @eql.Expr::Lit(@vae.VInt(1L)),
    ),
  )
  assert_eq(
    filter_to_cond(leaf_node("ne", "a", @vae.VInt(1L))),
    @eql.Cond::Compare(
      @eql.Expr::Col("a"),
      @eql.CmpOp::CmpNe,
      @eql.Expr::Lit(@vae.VInt(1L)),
    ),
  )
  assert_eq(
    filter_to_cond(leaf_node("gt", "a", @vae.VInt(1L))),
    @eql.Cond::Compare(
      @eql.Expr::Col("a"),
      @eql.CmpOp::CmpGt,
      @eql.Expr::Lit(@vae.VInt(1L)),
    ),
  )
  assert_eq(
    filter_to_cond(leaf_node("ge", "a", @vae.VInt(1L))),
    @eql.Cond::Compare(
      @eql.Expr::Col("a"),
      @eql.CmpOp::CmpGe,
      @eql.Expr::Lit(@vae.VInt(1L)),
    ),
  )
  assert_eq(
    filter_to_cond(leaf_node("lt", "a", @vae.VInt(1L))),
    @eql.Cond::Compare(
      @eql.Expr::Col("a"),
      @eql.CmpOp::CmpLt,
      @eql.Expr::Lit(@vae.VInt(1L)),
    ),
  )
  assert_eq(
    filter_to_cond(leaf_node("le", "a", @vae.VInt(1L))),
    @eql.Cond::Compare(
      @eql.Expr::Col("a"),
      @eql.CmpOp::CmpLe,
      @eql.Expr::Lit(@vae.VInt(1L)),
    ),
  )
  assert_eq(
    filter_to_cond(FilterNode::multi("in", "a", [@vae.VInt(1L), @vae.VInt(2L)])),
    @eql.Cond::In(@eql.Expr::Col("a"), [@vae.VInt(1L), @vae.VInt(2L)]),
  )
  assert_eq(
    filter_to_cond(leaf_node("like", "a", @vae.VStr("x%"))),
    @eql.Cond::Like(@eql.Expr::Col("a"), @eql.Expr::Lit(@vae.VStr("x%"))),
  )
  assert_eq(
    filter_to_cond(leaf_node("contains", "a", @vae.VStr("bc"))),
    @eql.Cond::Like(@eql.Expr::Col("a"), @eql.Expr::Lit(@vae.VStr("%bc%"))),
  )
  assert_eq(
    filter_to_cond(leaf_node("startsWith", "a", @vae.VStr("bc"))),
    @eql.Cond::Like(@eql.Expr::Col("a"), @eql.Expr::Lit(@vae.VStr("bc%"))),
  )
  assert_eq(
    filter_to_cond(leaf_node("endsWith", "a", @vae.VStr("bc"))),
    @eql.Cond::Like(@eql.Expr::Col("a"), @eql.Expr::Lit(@vae.VStr("%bc"))),
  )
  assert_eq(
    filter_to_cond(FilterNode::leaf("isNull", "a", @vae.VNull)),
    @eql.Cond::IsNull(@eql.Expr::Col("a")),
  )
  assert_eq(
    filter_to_cond(FilterNode::leaf("notNull", "a", @vae.VNull)),
    @eql.Cond::IsNotNull(@eql.Expr::Col("a")),
  )
}

///|
test "Filter TreeBean 组合族 and/or + 非直映集合显式报错（INV-QF1）" {
  let l = leaf_node("eq", "a", @vae.VInt(1L))
  let r2 = leaf_node("eq", "b", @vae.VInt(2L))
  assert_eq(
    filter_to_cond(FilterNode::group("and", [l, r2])),
    @eql.Cond::And(
      @eql.Cond::Compare(
        @eql.Expr::Col("a"),
        @eql.CmpOp::CmpEq,
        @eql.Expr::Lit(@vae.VInt(1L)),
      ),
      @eql.Cond::Compare(
        @eql.Expr::Col("b"),
        @eql.CmpOp::CmpEq,
        @eql.Expr::Lit(@vae.VInt(2L)),
      ),
    ),
  )
  assert_eq(
    filter_to_cond(FilterNode::group("or", [l, r2])),
    @eql.Cond::Or(
      @eql.Cond::Compare(
        @eql.Expr::Col("a"),
        @eql.CmpOp::CmpEq,
        @eql.Expr::Lit(@vae.VInt(1L)),
      ),
      @eql.Cond::Compare(
        @eql.Expr::Col("b"),
        @eql.CmpOp::CmpEq,
        @eql.Expr::Lit(@vae.VInt(2L)),
      ),
    ),
  )
  // 非直映集合（not/between 族/blank 族/regex/sql/alwaysTrue/alwaysFalse/notIn）显式报错
  for
    op in [
      "not", "between", "notIn", "isBlank", "isEmpty", "regex", "sql", "alwaysTrue",
      "alwaysFalse", "length",
    ] {
    assert_eq(filter_err_op(FilterNode::group(op, [l])), "unsupported:\{op}")
  }
  // and/or 空子节点 → 报错（无恒真/恒假 Cond 形）
  assert_eq(
    filter_err_op(FilterNode::group("and", [])),
    "unsupported:and(!children)",
  )
  assert_eq(
    filter_err_op(FilterNode::group("or", [])),
    "unsupported:or(!children)",
  )
  // like 派生操作非字符串值 → 报错
  assert_eq(
    filter_err_op(leaf_node("contains", "a", @vae.VInt(1L))),
    "unsupported:contains(!str)",
  )
}

///|
fn filter_err_op(node : FilterNode) -> String {
  let _ = filter_to_cond(node) catch {
    EUnsupportedFilterOp(op=o) => return "unsupported:\{o}"
    _ => return "other"
  }
  "ok"
}
