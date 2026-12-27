/// keys 包测试：composite ordering / duplicate-ID warning / JWKS 编码向量
/// （RFC 7518 + RFC 4648）/ key-prefix 命名约定 / getKeyById 线性查找 /
/// get_public_key 派生面。

///|
fn bytes_of(s : String) -> Array[Int32] {
  let arr : Array[Int32] = []
  for i in 0..<s.length() {
    arr.push(s[i].to_int())
  }
  arr
}

///|
fn make_cert(common_name : String) -> @cert.CertInfo {
  {
    common_name,
    organization_unit: "OU",
    organization: "O",
    locality: "L",
    state: "ST",
    country: "C",
    key_alg_name: "RS256",
    serial: "01",
    begin_date: "2026-01-01",
    end_date: "2027-01-01",
  }
}

///|
fn make_manager(
  entries : Array[(String, @cert.CertInfo)],
) -> @keys.DefaultKeyManager {
  let certs : Map[String, @cert.CertInfo] = Map([])
  for entry in entries {
    certs.set(entry.0, entry.1)
  }
  { certificates: certs, private_keys: Map([("k1", "handle-1")]), }
}

///|
struct NumProvider {
  table : Map[String, (Array[Int32], Array[Int32])]
}

///|
impl @keys.PublicKeyProvider for NumProvider with fn rsa_numbers(self, cert_id) {
  match self.table.get(cert_id) {
    Some(pair) => Some({ modulus: pair.0, exponent: pair.1, })
    None => None
  }
}

///|
test "composite ordering: first-match-wins by manager order" {
  let first = make_manager([("cert-a", make_cert("first"))])
  let second = make_manager([
    ("cert-a", make_cert("second")),
    ("cert-b", make_cert("b")),
  ])
  let warnings : Array[Array[String]] = []
  let composite : @keys.CompositeKeyManager = {
    managers: [first, second],
    warn: fn(dups) { warnings.push(dups) },
  }
  let hit = @keys.KeyManager::get_certificate(composite, "cert-a")
  assert_true(hit is Some(_))
  inspect(hit.unwrap().common_name, content="first")
  // 第二个 manager 独有的 id 仍可解析（first 未命中回落 second）
  inspect(
    @keys.KeyManager::get_certificate(composite, "cert-b") is Some(_),
    content="true",
  )
  inspect(
    @keys.KeyManager::get_certificate(composite, "missing") is Some(_),
    content="false",
  )
  // private key passthrough first-match
  assert_true(@keys.KeyManager::get_private_key(composite, "k1") is Some(_))
  inspect(
    @keys.KeyManager::get_private_key(composite, "k1").unwrap(),
    content="handle-1",
  )
}

///|
test "duplicate-ID detection warning: first-match order preserved" {
  let first = make_manager([
    ("dup", make_cert("first")),
    ("only1", make_cert("x")),
  ])
  let second = make_manager([
    ("dup", make_cert("ignored")),
    ("only2", make_cert("y")),
  ])
  let warnings : Array[Array[String]] = []
  let composite : @keys.CompositeKeyManager = {
    managers: [first, second],
    warn: fn(dups) { warnings.push(dups) },
  }
  let ids = @keys.KeyManager::get_certificate_ids(composite)
  inspect(ids.length(), content="4")
  inspect(warnings.length(), content="1")
  inspect(warnings[0].length(), content="1")
  inspect(warnings[0][0], content="dup")
  // 无重复时不告警
  let clean : @keys.CompositeKeyManager = {
    managers: [first],
    warn: fn(_dups) { abort("must not warn") },
  }
  let _ = @keys.KeyManager::get_certificate_ids(clean)
}

///|
test "JWKS encoding vectors: RFC 4648 base64url unpadded" {
  inspect(@keys.base64url_encode([]), content="")
  inspect(@keys.base64url_encode(bytes_of("f")), content="Zg")
  inspect(@keys.base64url_encode(bytes_of("fo")), content="Zm8")
  inspect(@keys.base64url_encode(bytes_of("foo")), content="Zm9v")
  inspect(@keys.base64url_encode(bytes_of("foob")), content="Zm9vYg")
  inspect(@keys.base64url_encode(bytes_of("fooba")), content="Zm9vYmE")
  inspect(@keys.base64url_encode(bytes_of("foobar")), content="Zm9vYmFy")
}

///|
test "to_minimal_unsigned_bytes: leading zero strip (RFC 7518 minimal octets)" {
  // 无前导零：原样
  inspect(
    @keys.to_minimal_unsigned_bytes([0x01, 0x00, 0x01]).length(),
    content="3",
  )
  // 前导零剥离（2048 位高位为 1 模数 toByteArray() 常见 257 字节 → 256）
  let padded : Array[Int32] = [0]
  for _ in 0..<256 {
    padded.push(0x9a)
  }
  let minimal = @keys.to_minimal_unsigned_bytes(padded)
  inspect(minimal.length(), content="256")
  inspect(minimal[0], content="154")
  // 单零字节保留（上游 length>1 条件）
  inspect(@keys.to_minimal_unsigned_bytes([0]).length(), content="1")
}

///|
test "JWKS derivation: modulus/exponent real values, no hardcoded AQAB" {
  let manager = make_manager([("cert-a", make_cert("a"))])
  // 指数 3（非 65537，合法存在）——不得硬编码 "AQAB"
  let provider : NumProvider = {
    table: Map([("cert-a", ([0x00, 0xC7, 0xAB], [0x03]))]),
  }
  let key_set = @keys.get_public_key_set(manager, provider~)
  let key = key_set.get_key_by_id("cert-a")
  assert_true(key is Some(_))
  let key = key.unwrap()
  inspect(key.kty, content="RSA")
  inspect(key.alg, content="RS256")
  inspect(key.key_use, content="sig")
  let exp = key.get_rsa_exponent()
  assert_true(exp is Some(_))
  inspect(exp.unwrap(), content="Aw")
  // 模数前导零剥离后编码
  let modulus = key.get_rsa_modulus()
  assert_true(modulus is Some(_))
  inspect(modulus.unwrap(), content="x6s")
  // 65537 指数 → AQAB
  let provider65537 : NumProvider = {
    table: Map([("cert-a", ([0xC7, 0xAB], [0x01, 0x00, 0x01]))]),
  }
  let key2 = @keys.get_public_key_set(manager, provider=provider65537)
  let key2_exp = key2.get_key_by_id("cert-a").unwrap().get_rsa_exponent()
  assert_true(key2_exp is Some(_))
  inspect(key2_exp.unwrap(), content="AQAB")
}

///|
test "get_key_by_id: linear first-match lookup" {
  let key_a : @keys.KeyBean = {
    kid: "k1",
    kty: "RSA",
    alg: "RS256",
    key_use: "sig",
    other_claims: Map([]),
  }
  let key_b : @keys.KeyBean = { ..key_a, kid: "k2", }
  let key_set : @keys.KeySetBean = { keys: [key_a, key_b], }
  assert_true(key_set.get_key_by_id("k2") is Some(_))
  inspect(key_set.get_key_by_id("k2").unwrap().kid, content="k2")
  inspect(key_set.get_key_by_id("nope") is Some(_), content="false")
}

///|
test "get_public_key default: derive from cert via injected provider" {
  let manager = make_manager([("cert-a", make_cert("a"))])
  let provider : NumProvider = { table: Map([("cert-a", ([0xC7], [0x03]))]), }
  let key = @keys.get_public_key(manager, provider~, key_id="cert-a")
  assert_true(key is Some(_))
  let modulus = key.unwrap().get_rsa_modulus()
  assert_true(modulus is Some(_))
  inspect(modulus.unwrap(), content="xw")
  // 证书缺失 → None
  inspect(
    @keys.get_public_key(manager, provider~, key_id="ghost") is Some(_),
    content="false",
  )
  // provider 无数值 → None
  let empty_provider : NumProvider = { table: Map([]), }
  inspect(
    @keys.get_public_key(manager, provider=empty_provider, key_id="cert-a")
    is Some(_),
    content="false",
  )
}

///|
test "SecurityHelper key-prefix naming convention (pure string logic)" {
  inspect(@keys.get_public_key_id("auth"), content="auth_pub")
  inspect(@keys.get_private_key_id("auth"), content="auth_pri")
  inspect(@keys.get_public_key_id(""), content="_pub")
}
