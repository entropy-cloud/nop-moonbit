/// nop-service-example/pg/live.mbt — live 驱动面（裁决③门 + 裁决①c 桥链）。
///
/// postgres client（moonbit-community/postgres）仅在本包 import（裁决①a：
/// 离线路径零 postgres 依赖；本包 supported_targets="native+wasm"，
/// 与 nop-postgres 后端矩阵一致——裁决④）。
///
/// 本示例错误面：nop-postgres `PgAdapterError` 为 suberror（构造子只读），
/// 桥面失败 raise 本地错误类型（example-owned surface，pg_crud 先例）。

///|
pub suberror PgLiveError {
  Invalid(String)
  ExpectedRow(String)
}

///|
/// Default connection URL (overridable via `NOP_SERVICE_PG_URL`).
pub const DEFAULT_NOP_SERVICE_PG_URL : String = "postgres://abc@127.0.0.1:5432/nop_service_wi12"

///|
/// Resolved connection URL: env var wins, otherwise the local default.
pub fn pg_url() -> String {
  @env.get_env_var("NOP_SERVICE_PG_URL").unwrap_or(DEFAULT_NOP_SERVICE_PG_URL)
}

///|
/// Environment gate for the real-PostgreSQL tests (pg_crud db.mbt L32-37
/// verbatim form): the live tests only run when `NOP_PG_LIVE_TESTS` is exactly
/// `1`. With the gate off they return before any connection work, so default
/// `moon test --target all` never opens a socket (no DNS, no pool, no hang
/// against a non-PostgreSQL listener on 5432).
pub fn pg_live_tests_enabled() -> Bool {
  match @env.get_env_var("NOP_PG_LIVE_TESTS") {
    Some("1") => true
    _ => false
  }
}

///|
/// live 查询桥（裁决①c 三步链逐字落形）：
/// `gen_sql(Select, Postgres)` → `rewrite_placeholders`（`?`→`$n`）→
/// 客户端查询 → `unbox_row` 按 shape 解箱回 @value.Value。
/// 全部 postgres 触点（gen_sql 装配后的占位符改写/装箱/解箱）经
/// nop-postgres 已交付面，本文件零自实现协议代码。
/// 注记：nop-query `QueryRunner` trait 为同步面而本桥为 async（客户端 I/O），
/// 故 live 冒烟直接驱动本桥（README 降级表登记）。

///|
/// shape 空校验（Invalid 构造面——本包错误类型在主代码中被使用，
/// 避免 deny-warn unused_constructor；pg_crud users.mbt 同形）。
pub fn expect_shape(shape : Array[@value.Value]) -> Unit raise {
  if shape.length() == 0 {
    raise Invalid("shape must not be empty")
  }
}

///|
/// 行数断言助手（ExpectedRow 构造面）。
pub fn expect_rows(rows : Array[Array[@value.Value]], n : Int32) -> Unit raise {
  if rows.length() != n {
    raise ExpectedRow("expected \{n} rows, got \{rows.length()}")
  }
}

///|
pub async fn run_select_bridge(
  c : &@pgpool.GenericClient,
  sel : @eql.Select,
  shape : Array[@value.Value],
) -> Array[Array[@value.Value]] {
  expect_shape(shape)
  // ① Select → SqlDesc（Postgres 方言，值永不进文本）
  let desc = @eql.gen_sql(sel, @eql.Dialect::Postgres)
  // ② `?` → `$n` + Value 装箱下发
  let rows = c.query_all(
    @pgx.rewrite_placeholders(desc.sql),
    params=@pgx.box_args(desc.values),
  )
  // ③ 按 shape 解箱回统一值域
  let out : Array[Array[@value.Value]] = []
  for row in rows {
    out.push(@pgx.unbox_row(row, shape))
  }
  out
}
