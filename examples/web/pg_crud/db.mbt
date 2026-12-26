/// W7 pg_crud: connection layer.
/// URL comes from env var `PG_CRUD_URL` with a local-dev default
/// (trust auth, no password); TLS must be explicitly disabled for the local
/// non-TLS server because `Config` defaults to `ssl_mode = VerifyFull` and
/// `ready()` fails immediately against a plaintext server (W3 §1.2).

///|
/// Default connection URL (overridable via `PG_CRUD_URL`).
pub const DEFAULT_PG_URL : String = "postgres://abc@127.0.0.1:5432/web_frameworks_w7"

///|
struct PgTarget {
  user : String
  host : String
  port : Int32
  database : String
}

///|
/// This example's own error type: postgres.mbt exposes `ClientError` as a
/// `suberror` (constructors are read-only outside its packages), so demo-side
/// failures raise a local error instead.
pub suberror PgCrudError {
  Invalid(String)
  ExpectedRow(String)
}

///|
/// Minimal parser for the `postgres://user@host:port/db` shape this example
/// uses; anything else is rejected (no password / options support — keep the
/// demo surface small and explicit).
pub fn parse_pg_url(url : String) -> PgTarget raise {
  let prefix = "postgres://"
  let segs : Array[StringView] = url.split(prefix).collect()
  guard segs.length() == 2 else {
    raise PgCrudError::Invalid(
      "PG_CRUD_URL must start with postgres://, got: \{url}",
    )
  }
  let rest = segs[1]
  let at_parts : Array[StringView] = rest.split("@").collect()
  guard at_parts.length() == 2 else {
    raise PgCrudError::Invalid(
      "PG_CRUD_URL must be postgres://user@host:port/db, got: \{url}",
    )
  }
  let user = at_parts[0].to_owned()
  let colon_parts : Array[StringView] = at_parts[1].split(":").collect()
  guard colon_parts.length() == 2 else {
    raise PgCrudError::Invalid(
      "PG_CRUD_URL must be postgres://user@host:port/db, got: \{url}",
    )
  }
  let host = colon_parts[0].to_owned()
  let slash_parts : Array[StringView] = colon_parts[1].split("/").collect()
  guard slash_parts.length() == 2 else {
    raise PgCrudError::Invalid(
      "PG_CRUD_URL must be postgres://user@host:port/db, got: \{url}",
    )
  }
  // manual decimal parse (port only)
  let mut port = 0
  let digits = slash_parts[0].to_owned()
  for ch in digits {
    guard ch >= '0' && ch <= '9' else {
      raise PgCrudError::Invalid("bad port in PG_CRUD_URL: \{url}")
    }
    port = port * 10 + (ch.to_int() - '0'.to_int())
  }
  { user, host, port, database: slash_parts[1].to_owned(), }
}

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

///|
/// Pool config for the resolved URL. `ssl_mode = Disable` is REQUIRED for the
/// local plaintext server (default VerifyFull fails `ready()`).
pub fn pool_config(url : String) -> @pgpool.Config raise {
  let t = parse_pg_url(url)
  @pgpool.Config::Config(
    [@pgpool.ConnectionTarget(host=t.host, port=t.port)],
    user=t.user,
    dbname=t.database,
    ssl_mode=@client.SslMode::Disable,
    application_name="pg_crud",
    pool=@pgpool.PoolConfig::PoolConfig(2),
  )
}

///|
/// Standalone (FIFO, single-session) client config for the client-side
/// transaction demo.
pub fn client_config(url : String) -> @client.Config raise {
  let t = parse_pg_url(url)
  @client.Config::Config(
    t.host,
    port=t.port,
    user=t.user,
    database=t.database,
    ssl_mode=@client.SslMode::Disable,
    application_name="pg_crud_client_demo",
  )
}

///|
/// Open a pool, wait for readiness, run `body`, then close the pool and wait
/// for the executor task. Readiness per upstream README: workers accept
/// requests; physical connections open on checkout.
pub async fn[T] with_pool(url : String, body : async (@pgpool.Pool) -> T) -> T {
  let (pool, executor) = @pgpool.Pool::create(pool_config(url))
  let cell : Array[T] = []
  @async.with_task_group(group => {
    let task = group.spawn(no_wait=true, () => executor.run())
    pool.ready()
    cell.push(body(pool))
    pool.close()
    task.wait()
  })
  cell[0]
}

///|
/// Open a standalone client, wait for readiness, run `body`, then shut down.
pub async fn[T] with_client(
  url : String,
  body : async (@client.Client) -> T,
) -> T {
  let (client, executor) = @client.Client::create(client_config(url))
  let cell : Array[T] = []
  @async.with_task_group(group => {
    let task = group.spawn(no_wait=true, () => executor.run())
    defer client.close()
    client.ready()
    cell.push(body(client))
    client.shutdown()
    task.wait()
  })
  cell[0]
}
