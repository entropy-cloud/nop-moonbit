/// live 冒烟（裁决③ registered-only）：NOP_PG_LIVE_TESTS 恰为 `1` 才连库；
/// 缺省 skip 路径在任何断言前 return（交付证明 = skip 绿 + 门代码在位）。
/// 门内证明：with_pool → 建表/insert（exec_values）→ apply-data-auth 无关的
/// 直连 Select 桥（run_select_bridge：gen_sql→rewrite→query→unbox 全链）
/// 往返断言 → 清理。真库实跑留待有端点环境（README 降级表）。

///|
async test "live smoke: 建表→insert→Select 桥往返→清理（NOP_PG_LIVE_TESTS=1 门，缺省 skip）" {
  if !pg_live_tests_enabled() {
    return
  }
  let table = "wi12_slice_smoke"
  @pgx.with_pool(pg_url(), pool => {
    ignore(pool.execute("drop table if exists \{table}"))
    ignore(
      pool.execute(
        "create table \{table} (id int8 primary key, name text not null)",
      ),
    )
    let inserted = @pgx.exec_values(
      pool,
      "insert into \{table} (id, name) values (?, ?)",
      [@value.VInt(1L), @value.VStr("alice")],
    )
    if inserted != 1UL {
      raise PgLiveError::ExpectedRow("insert affected \{inserted}")
    }
    let sel : @eql.Select = {
      distinct: false,
      columns: ["id", "name"],
      entity: table,
      where_cond: Some(
        @eql.Cond::Compare(
          @eql.Expr::Col("id"),
          @eql.CmpOp::CmpEq,
          @eql.Expr::Lit(@value.VInt(1L)),
        ),
      ),
      order_by: [],
      limit: None,
    }
    let rows = run_select_bridge(pool, sel, [@value.VInt(0L), @value.VStr("")])
    expect_rows(rows, 1)
    let row = rows[0]
    match row[0] {
      @value.VInt(1L) => ()
      _ => raise PgLiveError::Invalid("id mismatch")
    }
    match row[1] {
      @value.VStr("alice") => ()
      _ => raise PgLiveError::Invalid("name mismatch")
    }
    ignore(pool.execute("drop table if exists \{table}"))
    ()
  })
}
