/// W17 nop-postgres: 连接助手离线单测（URL/Config 纯面，不建任何连接）。
/// with_pool/with_client 需真库（GenericClient/Pool 离线不可构造），
/// 为示例级 live 面（README 覆盖边界）。

///|
test "parse_pg_url: postgres://user@host:port/db parsed" {
  let t = parse_pg_url("postgres://abc@127.0.0.1:5432/web_frameworks_w7")
  assert_eq(t.user, "abc")
  assert_eq(t.host, "127.0.0.1")
  assert_eq(t.port, 5432)
  assert_eq(t.database, "web_frameworks_w7")
}

///|
test "parse_pg_url: malformed URLs raise PgAdapterError::Invalid" {
  fn expect_invalid(url : String) raise {
    let e = @test.expect_error(() => {
      let _ = parse_pg_url(url)
    })
    assert_true(e is PgAdapterError::Invalid(_))
  }

  expect_invalid("http://abc@127.0.0.1:5432/db")
  expect_invalid("postgres://127.0.0.1:5432/db")
  expect_invalid("postgres://abc@127.0.0.1/db")
  expect_invalid("postgres://abc@127.0.0.1:5432/db/extra")
  expect_invalid("postgres://abc@127.0.0.1:port/db")
}

///|
test "pool_config: derived from URL, ssl_mode Disable (W7 §1.2)" {
  let cfg = pool_config("postgres://abc@127.0.0.1:5432/web_frameworks_w7")
  assert_eq(cfg.user, "abc")
  assert_eq(cfg.dbname, "web_frameworks_w7")
  assert_eq(cfg.application_name, "nop-postgres")
  assert_eq(cfg.ssl_mode, Some(@client.SslMode::Disable))
}

///|
test "client_config: standalone client config from URL, ssl_mode Disable" {
  let cfg = client_config("postgres://abc@127.0.0.1:5432/web_frameworks_w7")
  assert_eq(cfg.host, "127.0.0.1")
  assert_eq(cfg.port, 5432)
  assert_eq(cfg.user, "abc")
  assert_eq(cfg.database, "web_frameworks_w7")
  assert_eq(cfg.application_name, "nop-postgres-client")
  assert_eq(cfg.ssl_mode, @client.SslMode::Disable)
}
