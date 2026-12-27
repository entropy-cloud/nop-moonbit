/// cert 包测试：to_x500_name 装配 / 时钟注入过期判定 / 算法白名单 / loader stub。

///|
fn sample_cert() -> @cert.CertInfo {
  {
    common_name: "example.com",
    organization_unit: "Engineering",
    organization: "Example Org",
    locality: "Hangzhou",
    state: "Zhejiang",
    country: "CN",
    key_alg_name: "RS256",
    serial: "4f9a",
    begin_date: "2026-01-01",
    end_date: "2026-12-31",
  }
}

///|
test "to_x500_name: string assembly, zero DER dependency" {
  inspect(
    sample_cert().to_x500_name(),
    content="CN=example.com, OU=Engineering, O=Example Org, L=Hangzhou, ST=Zhejiang, C=CN",
  )
}

///|
test "clock-injected expiry: endDate < now strict, boundary day valid" {
  let info = sample_cert()
  inspect(@cert.cert_expired(info, now="2026-06-15"), content="false")
  inspect(@cert.cert_expired(info, now="2026-12-31"), content="false")
  inspect(@cert.cert_expired(info, now="2027-01-01"), content="true")
  inspect(@cert.cert_expired(info, now="2030-01-01"), content="true")
  inspect(@cert.cert_not_yet_valid(info, now="2025-12-31"), content="true")
  inspect(@cert.cert_not_yet_valid(info, now="2026-01-01"), content="false")
  // 注入时钟形态：闭包承载（宿主/测试供给）
  let clock = fn() { "2027-01-01" }
  inspect(@cert.cert_expired(info, now=clock()), content="true")
}

///|
test "iso_date_lex_cmp: code-point order (not length-first)" {
  inspect(@cert.iso_date_lex_cmp("2026-12-31", "2027-01-01"), content="-1")
  inspect(@cert.iso_date_lex_cmp("2027-01-01", "2026-12-31"), content="1")
  inspect(@cert.iso_date_lex_cmp("2026-12-31", "2026-12-31"), content="0")
  inspect(@cert.iso_date_lex_cmp("2026-1-1", "2026-12-31"), content="-1")
}

///|
test "algorithm whitelist: labeled key_alg_name consumed" {
  let info = sample_cert()
  inspect(
    @cert.cert_alg_allowed(info, whitelist=["RS256", "ES256"]),
    content="true",
  )
  inspect(@cert.cert_alg_allowed(info, whitelist=["ES256"]), content="false")
  inspect(@cert.cert_alg_allowed(info, whitelist=[]), content="false")
  let ec_cert : @cert.CertInfo = { ..sample_cert(), key_alg_name: "ES256", }
  inspect(@cert.cert_alg_allowed(ec_cert, whitelist=["ES256"]), content="true")
}

///|
test "loader stub: injected CertInfo supply (DER/PEM parsing = host FFI)" {
  let loader : @cert.InMemoryCertLoader = {
    certs: Map::from_array([("cert-a", sample_cert())]),
  }
  assert_true(@cert.CertLoader::load(loader, "cert-a") is Some(_))
  inspect(@cert.CertLoader::load(loader, "ghost") is Some(_), content="false")
}
