/// sig 包测试：编排路径（stub 原语下）——happy path / 白名单拒绝 / 过期密钥拒绝
/// / 未知 key_ref / verify 失败归一。

///|
fn make_cert(end_date : String, alg : String) -> @cert.CertInfo {
  {
    common_name: "sig.example.com",
    organization_unit: "OU",
    organization: "O",
    locality: "L",
    state: "ST",
    country: "C",
    key_alg_name: alg,
    serial: "01",
    begin_date: "2026-01-01",
    end_date,
  }
}

///|
fn make_manager(
  entries : Array[(String, @cert.CertInfo)],
) -> @keys.DefaultKeyManager {
  let certs : Map[String, @cert.CertInfo] = Map::from_array([])
  for entry in entries {
    certs.set(entry.0, entry.1)
  }
  { certificates: certs, private_keys: Map::from_array([]), }
}

///|
struct FixedProvider {
  modulus : Array[Int32]
  exponent : Array[Int32]
}

///|
pub impl @keys.PublicKeyProvider for FixedProvider with fn rsa_numbers(
  self,
  _cert_id,
) -> @keys.RsaPublicKeyNumbers? {
  Some({ modulus: self.modulus, exponent: self.exponent, })
}

///|
struct StubVerifier {
  /// 预设原语返回值（宿主原语 stub）。
  result : Bool
  /// 记录注入调用参数（编排传参面测试）。
  calls : Array[String]
}

///|
pub impl SignatureVerifier for StubVerifier with fn verify(
  self,
  alg~,
  key_id~,
  data~,
  signature~,
) -> Bool {
  ignore(data)
  ignore(signature)
  self.calls.push(alg + ":" + key_id)
  self.result
}

///|
/// 结果/错误归一测试面：@sig.SigError → 静态字符串（不依赖 Show 插值）。
fn outcome(f : () -> Unit raise @sig.SigError) -> String {
  try {
    f()
    "ok"
  } catch {
    err =>
      match err {
        @sig.SigError::UnknownKeyRef(_) => "unknown-key-ref"
        @sig.SigError::AlgorithmNotAllowed(_) => "alg-not-allowed"
        @sig.SigError::KeyExpired(_) => "key-expired"
        @sig.SigError::VerificationFailed => "verification-failed"
        @sig.SigError::HostError(_) => "host-error"
      }
  }
}

///|
fn run_orchestration(
  verifier_result : Bool,
  cert_end : String,
  cert_alg : String,
  whitelist : Array[String],
  key_ref : String,
  calls : Array[String],
) -> String {
  let manager = make_manager([("cert-a", make_cert(cert_end, cert_alg))])
  let provider : FixedProvider = { modulus: [0xC7], exponent: [0x03], }
  let verifier : StubVerifier = { result: verifier_result, calls, }
  outcome(fn() raise @sig.SigError {
    @sig.verify_signature(
      verifier,
      manager,
      provider~,
      whitelist~,
      now="2026-06-15",
      data=[1, 2, 3],
      signature=[9, 9],
      key_ref~,
    )
  })
}

///|
test "happy path: resolve -> select -> whitelist -> injected verify" {
  let calls : Array[String] = []
  inspect(
    run_orchestration(
      true,
      "2026-12-31",
      "RS256",
      ["RS256", "ES256"],
      "cert-a",
      calls,
    ),
    content="ok",
  )
  // 注入原语收到编排传递的 alg + key_ref
  inspect(calls.length(), content="1")
  inspect(calls[0], content="RS256:cert-a")
}

///|
test "whitelist rejection: alg not in whitelist, verify never invoked" {
  let calls : Array[String] = []
  inspect(
    run_orchestration(
      true,
      "2026-12-31",
      "RS1",
      ["RS256", "ES256"],
      "cert-a",
      calls,
    ),
    content="alg-not-allowed",
  )
  // 白名单拒绝不触达注入原语（显式拒绝不静默放行）
  inspect(calls.length(), content="0")
}

///|
test "expired-key rejection: injected clock past endDate" {
  let calls : Array[String] = []
  inspect(
    run_orchestration(true, "2026-01-01", "RS256", ["RS256"], "cert-a", calls),
    content="key-expired",
  )
  inspect(calls.length(), content="0")
}

///|
test "unknown key_ref: unresolved certificate id" {
  let calls : Array[String] = []
  inspect(
    run_orchestration(true, "2026-12-31", "RS256", ["RS256"], "ghost", calls),
    content="unknown-key-ref",
  )
  inspect(calls.length(), content="0")
}

///|
test "verify-failure normalization: injected primitive returns false" {
  let calls : Array[String] = []
  inspect(
    run_orchestration(
      false,
      "2026-12-31",
      "ES256",
      ["RS256", "ES256"],
      "cert-a",
      calls,
    ),
    content="verification-failed",
  )
  inspect(calls.length(), content="1")
}

///|
test "DEFAULT_VERIFY_ALGS whitelist constant covers RSA/ECDSA SHA-256 family" {
  inspect(@sig.default_verify_algs().contains("RS256"), content="true")
  inspect(@sig.default_verify_algs().contains("SHA256withRSA"), content="true")
  inspect(
    @sig.default_verify_algs().contains("SHA256withECDSA"),
    content="true",
  )
  inspect(@sig.default_verify_algs().contains("MD5withRSA"), content="false")
}
