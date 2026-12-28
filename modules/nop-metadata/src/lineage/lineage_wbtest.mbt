///|
/// INV-ML1~ML7 测试（黑盒）：direct/aggregated/derived 向量 / 别名作用域 /
/// 未限定多表 unresolved / CTE 递归穿透与环路守卫 / WITH RECURSIVE /
/// SELECT * / 显式错误面 / 标签传播闭包 / 表达式渲染。

///|
fn attempt(sql : String) -> LineageResult raise LineageError {
  extract_lineage(sql, "p1")
}

///|
fn edge_pairs(edges : Array[LineageEdge]) -> Array[String] {
  let out : Array[String] = []
  for e in edges {
    out.push(
      "\{e.source_entity}.\{e.source_column}->\{e.target_entity}.\{e.target_column}",
    )
  }
  out
}

///|
test "direct vector: plain column projection" {
  let r = extract_lineage("SELECT a, b FROM t_order", "p1")
  assert_eq(r.edges.length(), 2)
  assert_eq(edge_pairs(r.edges), [
    "t_order.a->t_order.a", "t_order.b->t_order.b",
  ])
  assert_eq(r.edges[0].transform_type, Direct)
  assert_eq(r.edges[0].confidence, 1.0)
  assert_eq(r.edges[0].lineage_source, "sql")
  assert_eq(r.edges[0].pipeline_id, "p1")
  assert_eq(r.unresolved.length(), 0)
}

///|
test "alias scope: qualified column resolves via alias" {
  let r = extract_lineage("SELECT o.amount FROM t_order o", "p1")
  assert_eq(edge_pairs(r.edges), ["t_order.amount->t_order.amount"])
  assert_eq(r.edges[0].transform_type, Direct)
}

///|
test "aggregated transform: COUNT inside projection" {
  let r = extract_lineage("SELECT COUNT(id) AS cnt FROM t_user", "p1")
  assert_eq(r.edges.length(), 1)
  assert_eq(edge_pairs(r.edges), ["t_user.id->t_user.cnt"])
  assert_eq(r.edges[0].transform_type, Aggregated)
  assert_eq(r.edges[0].confidence, 0.8)
  assert_eq(r.edges[0].transform_expr, "COUNT(id)")
}

///|
test "derived transform: binary expression walks N columns" {
  let r = extract_lineage("SELECT a + b AS total FROM t_calc", "p1")
  assert_eq(r.edges.length(), 2)
  assert_eq(edge_pairs(r.edges), [
    "t_calc.a->t_calc.total", "t_calc.b->t_calc.total",
  ])
  assert_eq(r.edges[0].transform_type, Derived)
  assert_eq(r.edges[0].confidence, 0.6)
  assert_eq(r.edges[0].transform_expr, "a + b")
}

///|
test "unqualified column in multi-table join is unresolved" {
  let r = extract_lineage("SELECT x FROM t1, t2", "p1")
  assert_eq(r.edges.length(), 0)
  assert_eq(r.unresolved.length(), 1)
  assert_eq(r.unresolved[0], "x <- unresolved 'x'")
}

///|
test "CTE penetration resolves through named source map" {
  let r = extract_lineage(
    "WITH c AS (SELECT id FROM t_base) SELECT id FROM c", "p1",
  )
  assert_eq(edge_pairs(r.edges), ["t_base.id->c.id"])
  assert_eq(r.unresolved.length(), 0)
}

///|
test "nested CTE penetration" {
  let r = extract_lineage(
    "WITH c1 AS (SELECT id FROM t_base), c2 AS (SELECT id FROM c1) SELECT id FROM c2",
    "p1",
  )
  assert_eq(edge_pairs(r.edges), ["t_base.id->c2.id"])
}

///|
test "CTE self-reference cycle guard terminates with unresolved" {
  let r = extract_lineage("WITH a AS (SELECT x FROM a) SELECT x FROM a", "p1")
  assert_eq(r.edges.length(), 0)
  assert_eq(r.unresolved.length(), 1)
}

///|
test "WITH RECURSIVE is explicitly unsupported" {
  let r : Result[LineageResult, LineageError] = Ok(
    attempt("WITH RECURSIVE c AS (SELECT id FROM t) SELECT id FROM c"),
  ) catch {
    e => Err(e)
  }
  assert_eq(r, Err(EWithRecursiveUnsupported))
}

///|
test "SELECT star is explicitly unresolved" {
  let r = extract_lineage("SELECT * FROM t_wide", "p1")
  assert_eq(r.edges.length(), 0)
  assert_eq(r.unresolved, ["* <- select-star"])
}

///|
test "literal projection carries no fabricated edge" {
  let r = extract_lineage("SELECT 'x' AS k FROM t1", "p1")
  assert_eq(r.edges.length(), 0)
  assert_eq(r.unresolved, ["k <- literal-no-source-column"])
}

///|
test "error: empty sql" {
  let r : Result[LineageResult, LineageError] = Ok(attempt("   ")) catch {
    e => Err(e)
  }
  assert_eq(r, Err(EEmptySql))
}

///|
test "error: non-select statement" {
  let r : Result[LineageResult, LineageError] = Ok(
    attempt("UPDATE t SET a = 1"),
  ) catch {
    e => Err(e)
  }
  assert_eq(r, Err(ENotSelect("UPDATE")))
}

///|
test "error: multiple statements" {
  let r : Result[LineageResult, LineageError] = Ok(
    attempt("SELECT 1; SELECT 2"),
  ) catch {
    e => Err(e)
  }
  assert_eq(r, Err(EMultipleStatements("SELECT")))
}

///|
test "error: unparseable clause outside closed set" {
  let r : Result[LineageResult, LineageError] = Ok(
    attempt("SELECT a FROM t GROUP BY a"),
  ) catch {
    e => Err(e)
  }
  assert_eq(r, Err(EUnparseable("clause 'GROUP' outside closed set")))
}

///|
test "where clause parses without changing lineage" {
  let r = extract_lineage(
    "SELECT o.amount FROM t_order o WHERE o.amount > 100", "p1",
  )
  assert_eq(edge_pairs(r.edges), ["t_order.amount->t_order.amount"])
}

///|
test "tag propagation closure: transitive along edge set" {
  let e1 : LineageEdge = {
    source_entity: "t1",
    source_column: "a",
    target_entity: "t2",
    target_column: "b",
    transform_type: Direct,
    transform_expr: "a",
    lineage_source: "sql",
    confidence: 1.0,
    pipeline_id: "p1",
  }
  let e2 : LineageEdge = {
    source_entity: "t2",
    source_column: "b",
    target_entity: "t3",
    target_column: "c",
    transform_type: Derived,
    transform_expr: "b",
    lineage_source: "sql",
    confidence: 0.6,
    pipeline_id: "p1",
  }
  let initial : Map[String, Array[String]] = Map([])
  initial.set("t1.a", ["pii"])
  let tags = tag_propagation([e1, e2], initial)
  assert_eq(tags.get("t1.a"), Some(["pii"]))
  assert_eq(tags.get("t2.b"), Some(["pii"]))
  assert_eq(tags.get("t3.c"), Some(["pii"]))
  assert_eq(tags.get("t4.x"), None)
}

///|
test "expr_to_string renders function and operator forms" {
  assert_eq(expr_to_string(Column(Some("o"), "amount")), "o.amount")
  assert_eq(expr_to_string(Func("COUNT", [Column(None, "id")])), "COUNT(id)")
  assert_eq(
    expr_to_string(BinOp("+", Column(None, "a"), Column(None, "b"))),
    "a + b",
  )
}

///|
test "transform_type_of three-value classification" {
  assert_eq(transform_type_of(Column(None, "a")), Direct)
  assert_eq(transform_type_of(Func("SUM", [Column(None, "a")])), Aggregated)
  assert_eq(transform_type_of(Func("CONCAT", [Column(None, "a")])), Derived)
  assert_eq(
    transform_type_of(BinOp("+", Column(None, "a"), Column(None, "b"))),
    Derived,
  )
}
