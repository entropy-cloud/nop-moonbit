///|
/// W7 pg_crud: connection layer — example-only remainder.
/// The generic connection helpers (`parse_pg_url`/`pool_config`/
/// `client_config`/`with_pool`/`with_client`) moved into
/// `entropy-cloud/nop-postgres` (WI17); this file keeps the demo URL constant
/// with the `PG_CRUD_URL` override and the live-test env gate.
/// URL comes from env var `PG_CRUD_URL` with a local-dev default
/// (trust auth, no password); TLS handling lives in the published
/// `nop-postgres` connection layer (`ssl_mode = Disable`, W3 §1.2).
///
/// This example's own error type: postgres.mbt exposes `ClientError` as a
/// `suberror` (constructors are read-only outside its packages), so demo-side
/// failures raise a local error instead (example-owned surface, §2 注 —
/// not part of any published API).
pub suberror PgCrudError {
  Invalid(String)
  ExpectedRow(String)
}

///|
/// Default connection URL (overridable via `PG_CRUD_URL`).
pub const DEFAULT_PG_URL : String = "postgres://abc@127.0.0.1:5432/web_frameworks_w7"

///|
/// Resolved connection URL: env var wins, otherwise the local default.
pub fn pg_url() -> String {
  @env.get_env_var("PG_CRUD_URL").unwrap_or(DEFAULT_PG_URL)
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
