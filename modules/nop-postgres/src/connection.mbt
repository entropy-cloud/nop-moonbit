/// W17 nop-postgres: 连接助手（graphql_exec/db.mbt 与 pg_crud/db.mbt 两份
/// 同型实现去重合并为一份；两套示例错误类型 GqlExecError/PgCrudError 不进
/// 发布 API，统一为本包 PgAdapterError）。
/// TLS 必须 显式 Disable（`Config` 默认 VerifyFull，对明文服务器 `ready()`
/// 立即失败，W3 §1.2）。pool 必须跑 standalone async 调度器
/// （`moonbitlang/async`，W7 §8.1：core/async 任务组下 `pool.ready()` 硬崩溃）。
/// 配置通用化：DEFAULT_PG_URL 与 PG_EXEC_URL/PG_CRUD_URL env 演示键不进，
/// 调用方显式传 URL；NOP_PG_LIVE_TESTS env 门控是示例测试管线（live 测试
/// 归 examples，WI18），模块自身无 env 面，不进。

///|
/// 本包统一适配错误类型：postgres.mbt exposes `ClientError` as a `suberror`
/// （constructors are read-only outside its packages），适配层自身失败
/// （URL/参数解析、codec、装箱/解箱）raise 本地错误。合并后全部 raise 点
/// （URL 解析、numeric codec、装箱/解箱拒绝）均为 Invalid 形态，无独立的
/// 连接/协议分类需求——连接失败由 driver 的 ClientError 面透传。
pub suberror PgAdapterError {
  Invalid(String)
}

///|
pub(all) struct PgTarget {
  user : String
  host : String
  port : Int32
  database : String
}

///|
/// Minimal parser for the `postgres://user@host:port/db` shape（两份示例
/// db.mbt 同款去重）; anything else is rejected (no password / options
/// support — keep the surface small and explicit).
pub fn parse_pg_url(url : String) -> PgTarget raise {
  let prefix = "postgres://"
  let segs : Array[StringView] = url.split(prefix).collect()
  guard segs.length() == 2 else {
    raise PgAdapterError::Invalid(
      "PG URL must start with postgres://, got: \{url}",
    )
  }
  let rest = segs[1]
  let at_parts : Array[StringView] = rest.split("@").collect()
  guard at_parts.length() == 2 else {
    raise PgAdapterError::Invalid(
      "PG URL must be postgres://user@host:port/db, got: \{url}",
    )
  }
  let user = at_parts[0].to_owned()
  let colon_parts : Array[StringView] = at_parts[1].split(":").collect()
  guard colon_parts.length() == 2 else {
    raise PgAdapterError::Invalid(
      "PG URL must be postgres://user@host:port/db, got: \{url}",
    )
  }
  let host = colon_parts[0].to_owned()
  let slash_parts : Array[StringView] = colon_parts[1].split("/").collect()
  guard slash_parts.length() == 2 else {
    raise PgAdapterError::Invalid(
      "PG URL must be postgres://user@host:port/db, got: \{url}",
    )
  }
  // manual decimal parse (port only)
  let mut port = 0
  let digits = slash_parts[0].to_owned()
  for ch in digits {
    guard ch >= '0' && ch <= '9' else {
      raise PgAdapterError::Invalid("bad port in PG URL: \{url}")
    }
    port = port * 10 + (ch.to_int() - '0'.to_int())
  }
  { user, host, port, database: slash_parts[1].to_owned(), }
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
    application_name="nop-postgres",
    pool=@pgpool.PoolConfig::PoolConfig(2),
  )
}

///|
/// Standalone (FIFO, single-session) client config for the client-side
/// transaction path.
pub fn client_config(url : String) -> @client.Config raise {
  let target = parse_pg_url(url)
  @client.Config::Config(
    target.host,
    port=target.port,
    user=target.user,
    database=target.database,
    ssl_mode=@client.SslMode::Disable,
    application_name="nop-postgres-client",
  )
}

///|
/// Open a pool, wait for readiness, run `body`, then close the pool and wait
/// for the executor task. Readiness per upstream README: workers accept
/// requests; physical connections open on checkout. standalone async 任务组
/// 与 postgres 同源调度器 (W7 §8.1).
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
