/// W7 pg_crud: SqlDesc read-path binding demo (W5 §7.2 ruling; generic
/// adapter promoted to `entropy-cloud/nop-postgres`, WI17/WI18).
/// Chain: eql Select (`?` placeholders, values : @vae.Value)
///   → gen_sql -> SqlDesc
///   → `?` → `$n` rewrite (postgres.mbt only accepts $1..$n, W3 §6.1 gap ①)
///   → Value boxed as &@client.ToSql (VDec via the published codec, W3 §6.3 ①)
///   → execute on the real DB → FromSql unbox back to @vae.Value.
/// The generic steps above are the published `query_sqldesc` in
/// `entropy-cloud/nop-postgres`; only the demo Select and the demo entry
/// remain here (demo code does not enter the published module, §2 注).

///|
/// Build a Select over the users table filtered by age/balance bound values.
pub fn build_select(
  table : String,
  min_age : Int64,
  min_balance : @vae.Dec,
) -> @eql.Select {
  {
    distinct: false,
    columns: ["name", "age", "active", "balance"],
    entity: table,
    where_cond: Some(
      @eql.Cond::And(
        @eql.Cond::Compare(
          @eql.Expr::Col("age"),
          @eql.CmpOp::CmpGt,
          @eql.Expr::Lit(@vae.VInt(min_age)),
        ),
        @eql.Cond::Compare(
          @eql.Expr::Col("balance"),
          @eql.CmpOp::CmpGe,
          @eql.Expr::Lit(@vae.VDec(min_balance)),
        ),
      ),
    ),
    order_by: [],
    limit: Some({ limit: 100, offset: 0, }),
  }
}

///|
/// Full demo chain against a live pool. Returns one row of the filtered
/// result, with every selected column unboxed back to @vae.Value.
/// Real rewrite on the published `nop-postgres` surface (WI18): the demo
/// delegates the whole read chain to the published `query_sqldesc`
/// (Select → gen_sql → `?`→`$n` → box → query → `unbox_row` with a
/// per-column shape), replacing its former local `qmarks_to_dollars` /
/// `box_value` / `unbox_to_value(row, col, expect)` copies.
pub async fn sqldesc_read_demo(
  c : &@pgpool.GenericClient,
  table : String,
  min_age : Int64,
  min_balance : @vae.Dec,
) -> Array[@vae.Value] {
  let sel = build_select(table, min_age, min_balance)
  // Expected column shapes aligned with Select.columns.
  let shape : Array[@vae.Value] = [
    @vae.VStr(""),
    @vae.VInt(0),
    @vae.VBool(true),
    @vae.VDec(@vae.Dec::{ unscaled: 0L, scale: 0, }),
  ]
  let rows = @pgx.query_sqldesc(c, sel, shape)
  if rows.is_empty() {
    raise PgCrudError::ExpectedRow("sqldesc demo expected at least one row")
  }
  rows[0]
}
