/// Signature verification orchestration contract (src/sig): SignatureVerifier
/// trait whose verify primitive is injected from the host (doctrine red line:
/// ZERO self-implemented cryptography — RSA/EC/hash primitives are host FFI),
/// plus pure orchestration: key_ref resolution -> KeyManager select ->
/// algorithm whitelist check (RSA-SHA256/ECDSA-SHA256 family) -> injected
/// verify -> result/error normalization (SigError suberror).

///|
/// 签名算法白名单缺省面（RSA-SHA256 / ECDSA-SHA256 家族名单；上游
/// SecurityConstants.ALG_RS256 / ALG_SHA256withRSA 命名族对齐）。数组非法
/// 常量类型，以函数面承载。
pub fn default_verify_algs() -> Array[String] {
  [
    "RS256", "RS384", "RS512", "ES256", "ES384", "ES512", "SHA256withRSA", "SHA256withECDSA",
  ]
}

///|
/// 验签编排错误域（结果/错误归一面）。
pub(all) suberror SigError {
  /// key_ref 无法解析为任何证书/公钥（上游 getCertificate → null 面）。
  UnknownKeyRef(String)
  /// 算法名不在白名单。
  AlgorithmNotAllowed(String)
  /// 证书已过期（时钟注入判定）。
  KeyExpired(String)
  /// 注入 verify 原语返回 false。
  VerificationFailed
  /// 宿主原语侧错误归一（消息面承载）。
  HostError(String)
}

///|
/// 验签原语契约（注入，宿主 FFI 面）：verify(alg, keyId, data, signature) -> Bool。
/// 本 module 零自有密码学——原语实现全部来自宿主成熟库（教义红线）。
pub(open) trait SignatureVerifier {
  fn verify(
    self : Self,
    alg~ : String,
    key_id~ : String,
    data~ : Array[Int32],
    signature~ : Array[Int32],
  ) -> Bool
}

///|
/// 编排纯逻辑：key_ref 解析（KeyManager + provider 派生公钥）→ 证书过期检查
/// （注入时钟）→ 算法白名单检查（KeyBean.alg）→ 注入 verify → 归一。
/// 通过返回 Unit，失败 raise SigError（错误归一面）。
pub fn verify_signature(
  verifier : &SignatureVerifier,
  key_manager : &@keys.KeyManager,
  provider~ : &@keys.PublicKeyProvider,
  whitelist~ : Array[String],
  now~ : String,
  data~ : Array[Int32],
  signature~ : Array[Int32],
  key_ref~ : String,
) -> Unit raise SigError {
  match @keys.get_public_key(key_manager, provider~, key_id=key_ref) {
    None => raise SigError::UnknownKeyRef(key_ref)
    Some(key) => {
      // 过期检查（时钟注入）：证书 endDate < now 即拒绝（上游证书有效性与
      // KeyStore 侧生命周期的可移植规则面）。
      // 白名单/verify 算法名取证书 labeled 增列 key_alg_name（上游 CertInfo 无
      // 算法名；派生 KeyBean.alg 固定 RS256 只是 JWKS 面），fallback key.alg。
      let mut alg = key.alg
      match @keys.KeyManager::get_certificate(key_manager, key_ref) {
        Some(cert) => {
          if @cert.cert_expired(cert, now~) {
            raise SigError::KeyExpired(key_ref)
          }
          alg = cert.key_alg_name
        }
        None => ()
      }
      // 算法白名单：证书算法名不在名单即拒绝（显式拒绝不静默放行）。
      let mut allowed = false
      for candidate in whitelist {
        if candidate == alg {
          allowed = true
        }
      }
      if !allowed {
        raise SigError::AlgorithmNotAllowed(alg)
      }
      let ok = SignatureVerifier::verify(
        verifier,
        alg~,
        key_id=key_ref,
        data~,
        signature~,
      )
      if !ok {
        raise SigError::VerificationFailed
      }
    }
  }
}
