/// W10 graphql_exec: 查询文档连接层（承袭 pg_crud db.mbt W7 先例）。
/// URL 来自环境变量 `PG_EXEC_URL`，缺省本地 trust 连接串；TLS 必须
/// 显式 Disable（`Config` 默认 VerifyFull，对明文服务器 `ready()` 立即失败，
/// W3 §1.2）。pool 必须跑 standalone async 调度器（`moonbitlang/async`，
/// W7 §8.1：core/async 任务组下 `pool.ready()` 硬崩溃）。

///|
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

///|
/// Pool config for the resolved URL (`ssl_mode = Disable` REQUIRED, W7 §1.2).
pub fn pool_config(url : String) -> @pgpool.Config raise {
  let target = parse_pg_url(url)
  @pgpool.Config::Config(
    [@pgpool.ConnectionTarget(host=target.host, port=target.port)],
    user=target.user,
    dbname=target.database,
    ssl_mode=@client.SslMode::Disable,
    application_name="graphql_exec",
    pool=@pgpool.PoolConfig::PoolConfig(2),
  )
}

///|
/// Minimal parser for the `postgres://user@host:port/db` shape (W7 db.mbt 同款).
pub fn parse_pg_url(url : String) -> PgTarget raise {
  let prefix = "postgres://"
  let segs : Array[StringView] = url.split(prefix).collect()
  guard segs.length() == 2 else {
    raise GqlExecError::Invalid(
      "PG_EXEC_URL must start with postgres://, got: \{url}",
    )
  }
  let rest = segs[1]
  let at_parts : Array[StringView] = rest.split("@").collect()
  guard at_parts.length() == 2 else {
    raise GqlExecError::Invalid(
      "PG_EXEC_URL must be postgres://user@host:port/db, got: \{url}",
    )
  }
  let user = at_parts[0].to_owned()
  let colon_parts : Array[StringView] = at_parts[1].split(":").collect()
  guard colon_parts.length() == 2 else {
    raise GqlExecError::Invalid(
      "PG_EXEC_URL must be postgres://user@host:port/db, got: \{url}",
    )
  }
  let host = colon_parts[0].to_owned()
  let slash_parts : Array[StringView] = colon_parts[1].split("/").collect()
  guard slash_parts.length() == 2 else {
    raise GqlExecError::Invalid(
      "PG_EXEC_URL must be postgres://user@host:port/db, got: \{url}",
    )
  }
  let mut port = 0
  let digits = slash_parts[0].to_owned()
  for ch in digits {
    guard ch >= '0' && ch <= '9' else {
      raise GqlExecError::Invalid("bad port in PG_EXEC_URL: \{url}")
    }
    port = port * 10 + (ch.to_int() - '0'.to_int())
  }
  { user, host, port, database: slash_parts[1].to_owned(), }
}

///|
pub(all) struct PgTarget {
  user : String
  host : String
  port : Int32
  database : String
}

///|
/// Open a pool, wait for readiness, run `body`, then close (W7 with_pool 同款;
/// standalone async 任务组与 postgres 同源调度器, W7 §8.1).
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
