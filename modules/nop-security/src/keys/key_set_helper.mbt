/// KeySetHelper JWKS derivation (upstream fidelity: io.nop.security.key.
/// KeySetHelper.getPublicKeySet + toMinimalUnsignedBytes, RFC 7518 §6.3.1.1/§6.3.1.2
/// minimal-octet base64url encoding with the two upstream correctness comments
/// translated) + SecurityHelper key-prefix naming convention
/// (io.nop.security.utils.SecurityHelper.getPublicKeyId/getPrivateKeyId — pure
/// string logic).
///
/// Host provides raw RSA public numbers via the injected PublicKeyProvider;
/// this package only orchestrates metadata. Deviation note: upstream encodes
/// with java.util.Base64.getUrlEncoder() which emits `=` padding, while strict
/// JWKS (RFC 7515 §A) clients expect unpadded base64url — this port emits
/// UNPADDED base64url (RFC 4648 §5), declared in README.

///|
/// 上游 KeySetHelper.getPublicKeySet 保真编排：certIds → 逐证书 KeyBean
/// （alg=RS256、kid=certId、use=sig、kty=RSA + n/e minimal-octet base64url）。
pub fn get_public_key_set(
  key_manager : &KeyManager,
  provider~ : &PublicKeyProvider,
) -> KeySetBean {
  let cert_ids = KeyManager::get_certificate_ids(key_manager)
  let keys : Array[KeyBean] = []
  for cert_id in cert_ids {
    match KeyManager::get_certificate(key_manager, cert_id) {
      None => continue
      Some(_) =>
        match PublicKeyProvider::rsa_numbers(provider, cert_id) {
          None => continue
          Some(nums) => {
            let key = {
              kid: cert_id,
              kty: KEY_TYPE_RSA,
              alg: ALG_RS256,
              key_use: KEY_USE_SIG,
              other_claims: Map::from_array([]),
            }
            // RFC 7518 §6.3.1.1/§6.3.1.2：modulus/exponent 必须使用 minimum
            // octets 的 base64url 编码——对最高位为 1 的正数，toByteArray() 会带
            // 一个前导零字节（2048 位模数常见 257 字节），严格 JWKS 客户端会拒绝
            // 或构造出错误公钥
            let key = key.with_other_claim(
              RSA_PROP_MODULUS,
              base64url_encode(to_minimal_unsigned_bytes(nums.modulus)),
            )
            // 指数必须取证书公钥的真实值：非 65537 指数（合法存在）硬编码
            // "AQAB" 会让验签方构造出错误公钥
            let key = key.with_other_claim(
              RSA_PROP_EXPONENT,
              base64url_encode(to_minimal_unsigned_bytes(nums.exponent)),
            )
            keys.push(key)
          }
        }
    }
  }
  { keys, }
}

///|
/// 上游 KeySetHelper.toMinimalUnsignedBytes 保真：剥离前导零字节（正数符号位
/// 补位），得到 RFC 7518 要求的最小八位组表示。输入为大端无符号字节序列
/// （宿主 BigInteger.toByteArray() 形态）。
pub fn to_minimal_unsigned_bytes(bytes : Array[Int32]) -> Array[Int32] {
  if bytes.length() > 1 && bytes[0] == 0 {
    let trimmed : Array[Int32] = []
    for i in 1..<bytes.length() {
      trimmed.push(bytes[i])
    }
    trimmed
  } else {
    bytes
  }
}

///|
/// RFC 4648 §5 base64url（无 `=` padding——RFC 7515 JWKS 约定；上游 java
/// padded encoder 怪癖偏差见文件头注记）。
pub fn base64url_encode(bytes : Array[Int32]) -> String {
  let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
  let builder = StringBuilder()
  let n = bytes.length()
  let mut i = 0
  while i < n {
    let b0 = bytes[i]
    let has1 = i + 1 < n
    let has2 = i + 2 < n
    let b1 = if has1 { bytes[i + 1] } else { 0 }
    let b2 = if has2 { bytes[i + 2] } else { 0 }
    builder.write_char(alphabet[(b0 >> 2) & 0x3F].to_int().unsafe_to_char())
    builder.write_char(
      alphabet[((b0 << 4) | (b1 >> 4)) & 0x3F].to_int().unsafe_to_char(),
    )
    if has1 {
      builder.write_char(
        alphabet[((b1 << 2) | (b2 >> 6)) & 0x3F].to_int().unsafe_to_char(),
      )
    }
    if has2 {
      builder.write_char(alphabet[b2 & 0x3F].to_int().unsafe_to_char())
    }
    i = i + 3
  }
  builder.to_string()
}

///|
/// 上游 SecurityHelper.getPublicKeyId 保真（纯字符串逻辑：prefix + "_pub"）。
pub fn get_public_key_id(key_prefix : String) -> String {
  key_prefix + PUBLIC_KEY_POSTFIX
}

///|
/// 上游 SecurityHelper.getPrivateKeyId 保真（纯字符串逻辑：prefix + "_pri"）。
pub fn get_private_key_id(key_prefix : String) -> String {
  key_prefix + PRIVATE_KEY_POSTFIX
}
