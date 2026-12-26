/// W10 graphql_exec: 查询文档连接层——示例专用残留面。
/// 通用连接助手（`parse_pg_url`/`PgTarget`/`pool_config`/`with_pool`）与
/// 适配层（`adapter.mbt`）已提升为 `entropy-cloud/nop-postgres`（WI17），
/// 错误统一为发布面 `PgAdapterError`；本文件只保留示例演示常量与 live 测试
/// 环境门。URL 来自环境变量 `PG_EXEC_URL`，缺省本地 trust 连接串。

///|
/// This example's own error type: the published `nop-postgres.PgAdapterError`
/// is a read-only `suberror` outside its module (constructors cannot be
/// raised by consumers), so example-side failures keep raising a local error.
pub suberror GqlExecError {
  Invalid(String)
}

///|
/// Default connection URL (overridable via `PG_EXEC_URL`).
pub const DEFAULT_PG_URL : String = "postgres://abc@127.0.0.1:5432/web_frameworks_w7"

///|
/// Resolved connection URL: env var wins, otherwise the local default.
pub fn pg_url() -> String {
  @env.get_env_var("PG_EXEC_URL").unwrap_or(DEFAULT_PG_URL)
}

///|
/// Environment gate for the real-PostgreSQL tests (ISS-0001 / V-03): the live
/// tests only run when `NOP_PG_LIVE_TESTS` is exactly `1`. With the gate off
/// they return before any connection work, so default `moon test --target all`
/// never opens a socket (no DNS, no pool, no hang against a non-PostgreSQL
/// listener on 5432).
pub fn pg_live_tests_enabled() -> Bool {
  match @env.get_env_var("NOP_PG_LIVE_TESTS") {
    Some("1") => true
    _ => false
  }
}
