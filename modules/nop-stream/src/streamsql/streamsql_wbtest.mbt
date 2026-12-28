/// WI4 evidence: stream SQL frontend contract (parse/catalog/compile).

///|
fn sql_msg(body : () -> Unit raise SqlError) -> String {
  try {
    body()
    "ok"
  } catch {
    e =>
      match e {
        EParseError(m) => m
        EUnsupportedConstruct(m) => m
        EGlobalAggregation(m) => m
        EUnknownAggregate(m) => m
        EAggMissingArg(m) => m
        EUnknownSchemaType(m) => m
      }
  }
}

///|
test "parseExpr: blank → None, column/arithmetic/comparison parse" {
  assert_eq(parse_expr("") is None, true)
  assert_eq(parse_expr("   ") is None, true)
  let e = parse_expr("a + 1").unwrap()
  assert_eq(e, EBin(OpAdd, ECol("a"), EInt(1)))
  let c = parse_expr("amount * 2 >= 100").unwrap()
  assert_eq(c, EBin(OpGe, EBin(OpMul, ECol("amount"), EInt(2)), EInt(100)))
  let l = parse_expr("status = 'ok'").unwrap()
  assert_eq(l, EBin(OpEq, ECol("status"), EStr("ok")))
}

///|
test "parseExpr: logic/NOT/IS NULL faces" {
  let e = parse_expr("NOT (a = 1) AND b IS NULL OR c").unwrap()
  assert_eq(e is EBin(OpOr, _, _), true)
  let n = parse_expr("not flag").unwrap()
  assert_eq(n, ENot(ECol("flag")))
  let isn = parse_expr("x is null").unwrap()
  assert_eq(isn, EIsNull(ECol("x")))
}

///|
test "aggregate catalog: builtin ids + unknown id → None (caller fail-fast)" {
  assert_eq(resolve("sum") is Some(_), true)
  assert_eq(resolve("count").unwrap().allows_no_arg, true)
  assert_eq(resolve("avg") is Some(_), true)
  assert_eq(resolve("min") is Some(_), true)
  assert_eq(resolve("max") is Some(_), true)
  // WI9 declaration-face ids
  assert_eq(resolve("maxBy") is Some(_), true)
  assert_eq(resolve("distinct") is Some(_), true)
  assert_eq(resolve("median") is None, true)
  assert_eq(resolve("SUM") is None, true)
  assert_eq(builtin_ids(), [
    "avg", "count", "distinct", "max", "maxBy", "min", "sum",
  ])
}

///|
test "aggregate parse: sum(x), count(*), count(distinct x), no-arg guard" {
  let e = parse_expr("sum(amount)").unwrap()
  assert_eq(e is EAgg("sum", Some(_), false, false), true)
  let c = parse_expr("count(*)").unwrap()
  assert_eq(c is EAgg("count", None, false, false), true)
  let d = parse_expr("count(distinct user_id)").unwrap()
  assert_eq(d is EAgg("count", Some(_), true, false), true)
  assert_eq(
    sql_msg(fn() raise SqlError { parse_expr("sum()") |> ignore }),
    "aggregate 'sum' requires an argument",
  )
}

///|
test "managed type closed set + schema validation fail-fast" {
  assert_eq(is_managed_type("bigint"), true)
  assert_eq(is_managed_type("bytes"), true)
  assert_eq(is_managed_type("decimal"), false)
  let schema : Map[String, String] = Map([
    ("user_id", "string"),
    ("amount", "double"),
  ])
  validate_schema(schema) catch {
    _ => fail("managed schema must pass")
  }
  let bad : Map[String, String] = Map([("amount", "decimal")])
  assert_eq(
    sql_msg(fn() raise SqlError { validate_schema(bad) }),
    "schema column 'amount' has non-managed type 'decimal'",
  )
}

///|
test "statement parse: TUMBLE/GROUP BY/HAVING face + fail-fast matrix" {
  let s = parse_select(
    "SELECT user_id, sum(amount) AS total FROM trades GROUP BY user_id TUMBLE(60000)",
  )
  assert_eq(s.from, "trades")
  assert_eq(s.group_by, ["user_id"])
  assert_eq(s.tumble_ms.unwrap(), 60000L)
  assert_eq(s.items[1].1.unwrap(), "total")
  let h = parse_select(
    "SELECT user_id, sum(amount) AS t FROM trades GROUP BY user_id HAVING sum(amount) > 10",
  )
  assert_eq(h.having is Some(_), true)
  let msgs : Array[String] = []
  for
    bad in [
      "SELECT * FROM trades", "SELECT DISTINCT user_id FROM trades", "SELECT a FROM trades UNION SELECT b FROM other",
      "SELECT a FROM trades ORDER BY a", "SELECT a FROM trades LIMIT 10", "WITH x AS (SELECT 1) SELECT a FROM trades",
      "SELECT a FROM trades t JOIN other ON t.a = other.a",
    ] {
    msgs.push(sql_msg(fn() raise SqlError { parse_select(bad) |> ignore }))
  }
  // every construct in the fail-fast matrix produces the unsupported message
  for m in msgs {
    assert_eq(m.contains("not support"), true)
  }
}

///|
test "compile dispatch: TUMBLE → WindowAgg(sql-row-agg), GROUP BY no TUMBLE → ContinuousReduce" {
  let schema : Map[String, String] = Map([
    ("user_id", "string"),
    ("amount", "double"),
  ])
  let w = compile(
    "SELECT user_id, sum(amount) AS total FROM trades GROUP BY user_id TUMBLE(60000)",
    schema, "sinkBean",
  )
  match w {
    WindowAgg(_stmt, dur, agg_fn) => {
      assert_eq(dur, 60000L)
      assert_eq(agg_fn, "sql-row-agg")
    }
    _ => fail("expected WindowAgg")
  }
  let r = compile(
    "SELECT user_id, sum(amount) AS total FROM trades GROUP BY user_id", schema,
    "sinkBean",
  )
  assert_eq(r is ContinuousReduce(_), true)
}

///|
test "compile fail-fast: global aggregation + GROUP BY without aggregate + blank sink" {
  let schema : Map[String, String] = Map([
    ("user_id", "string"),
    ("amount", "double"),
  ])
  assert_eq(
    sql_msg(fn() raise SqlError {
      compile("SELECT sum(amount) FROM trades", schema, "sinkBean") |> ignore
    }),
    "global aggregation (no GROUP BY) is not supported",
  )
  assert_eq(
    sql_msg(fn() raise SqlError {
      compile("SELECT user_id FROM trades GROUP BY user_id", schema, "sinkBean")
      |> ignore
    }),
    "GROUP BY without aggregate is not supported",
  )
  assert_eq(
    sql_msg(fn() raise SqlError {
      compile(
        "SELECT user_id, sum(amount) FROM trades GROUP BY user_id", schema, "",
      )
      |> ignore
    }),
    "sinkBean must not be blank",
  )
  assert_eq(
    sql_msg(fn() raise SqlError {
      compile(
        "SELECT median(amount) FROM trades GROUP BY user_id", schema, "sinkBean",
      )
      |> ignore
    }),
    "unknown aggregate fnId 'median': builtin ids are avg,count,distinct,max,maxBy,min,sum",
  )
}
