///|
/// INV-Q1~Q4 测试（黑盒）：四态判定向量 / 对账判定矩阵（含 50 上限边界）/
/// 语义层三面 struct 闭面。

///|
fn mk_rule(rt : RuleType) -> NopMetaQualityRule {
  {
    quality_rule_id: "qr1",
    entity_id: "e1",
    rule_name: "not_null_check",
    rule_type: rt,
    severity: "MAJOR",
    sql_expression: "SELECT COUNT(*) FROM t WHERE a IS NULL",
    threshold: 0.0,
    params: Map([]),
  }
}

///|
test "judgment: PASS when violations within threshold" {
  let j = judge(mk_rule(NotNull), Some(0.0))
  assert_eq(j.status, Pass)
  assert_eq(j.actual_value, "0")
  assert_eq(j.expected_value, "violations <= 0")
  assert_eq(j.message, "rule passed")
}

///|
test "judgment: FAIL when violations exceed threshold" {
  let rule = mk_rule(NotNull)
  let j = judge({ ..rule, threshold: 5.0, }, Some(9.0))
  assert_eq(j.status, Fail)
  assert_eq(j.actual_value, "9")
  assert_eq(j.expected_value, "violations <= 5")
  assert_eq(j.message, "violation count exceeds threshold")
}

///|
test "judgment: ERROR when actual missing (execution failure)" {
  let j = judge(mk_rule(Unique), None)
  assert_eq(j.status, Error)
  assert_eq(j.message, "detection SQL execution failed or produced no value")
  assert_eq(j.expected_value, "violations <= 0")
}

///|
test "judgment: ERROR when custom_sql missing sqlExpression" {
  let rule = mk_rule(CustomSql)
  let j = judge({ ..rule, sql_expression: "", }, None)
  assert_eq(j.status, Error)
  assert_eq(j.expected_value, "non-empty sqlExpression")
}

///|
test "judgment: SKIP for regex dialect unsupported" {
  let j = judge(mk_rule(Regex), Some(1.0))
  assert_eq(j.status, Skip)
  assert_eq(j.expected_value, "n/a")
}

///|
test "reconciliation: empty candidates unmatched" {
  let d = reconcile([], true, 0.8)
  assert_eq(d.status, Unmatched)
  assert_eq(d.candidates.length(), 0)
}

///|
test "reconciliation: autoMatch=false with candidate gives MULTIPLE" {
  let d = reconcile([{ candidate_key: "k1", score: 0.99, }], false, 0.8)
  assert_eq(d.status, Multiple)
  assert_eq(d.candidates.length(), 1)
}

///|
test "reconciliation: single candidate at/above threshold matched" {
  assert_eq(
    reconcile([{ candidate_key: "k1", score: 0.8, }], true, 0.8).status,
    Matched,
  )
  assert_eq(
    reconcile([{ candidate_key: "k1", score: 0.9, }], true, 0.8).status,
    Matched,
  )
}

///|
test "reconciliation: single candidate below threshold multiple" {
  let d = reconcile([{ candidate_key: "k1", score: 0.79, }], true, 0.8)
  assert_eq(d.status, Multiple)
}

///|
test "reconciliation: two candidates multiple with highest listed" {
  let d = reconcile(
    [
      { candidate_key: "low", score: 0.5, },
      { candidate_key: "high", score: 0.95, },
    ],
    true,
    0.8,
  )
  assert_eq(d.status, Multiple)
  assert_eq(d.candidates[0].candidate_key, "high")
  assert_eq(d.candidates[1].candidate_key, "low")
}

///|
test "reconciliation: candidate list capped at DEFAULT_CANDIDATE_LIMIT=50" {
  let many : Array[ReconciliationCandidate] = []
  for i in 0..<51 {
    many.push({ candidate_key: "k\{i}", score: 0.5, })
  }
  let d = reconcile(many, true, 0.8)
  assert_eq(d.status, Multiple)
  assert_eq(d.candidates.length(), 50)
  assert_eq(DEFAULT_CANDIDATE_LIMIT, 50)
}

///|
test "reconciliation manual state retained" {
  let d = reconcile_manual([{ candidate_key: "k1", score: 0.9, }])
  assert_eq(d.status, Manual)
  assert_eq(d.candidates.length(), 1)
}

///|
test "semantic layer minimal faces" {
  let m : NopMetaEntityMeasure = {
    measure_id: "m1",
    measure_name: "total_amount",
    display_name: "总金额",
    agg_func: "SUM",
    expression: "amount",
    format: "#,##0.00",
    currency_unit: "CNY",
    side: "LEFT",
    entity_field_id: "f1",
    meta_entity: "Order",
    business_domain_id: "d1",
  }
  assert_eq(m.agg_func, "SUM")
  let dim : NopMetaEntityDimension = {
    dimension_id: "dim1",
    dimension_name: "order_date",
    display_name: "下单日期",
    dimension_type: "TIME",
    granularity: "DAY",
    format: "yyyy-MM-dd",
    sort_order: 1,
    side: "LEFT",
    entity_field_id: "f2",
    meta_entity: "Order",
    business_domain_id: "d1",
  }
  assert_eq(dim.granularity, "DAY")
  assert_eq(dim.sort_order, 1)
  let st : NopMetaSemanticType = {
    semantic_type_id: "st1",
    type_name: "email",
    display_name: "邮箱",
    description: "email address",
    applicable_to: "STRING",
  }
  assert_eq(st.type_name, "email")
  assert_eq(st.applicable_to, "STRING")
}
