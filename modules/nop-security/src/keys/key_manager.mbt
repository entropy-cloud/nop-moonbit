/// KeyManager contract (upstream fidelity: io.nop.security.key.IKeyManager /
/// DefaultKeyManager / CompositeKeyManager).
/// - IKeyManager: certId -> certificate resolution + getPublicKey default that
///   derives the public key from the certificate (here: host-injected provider
///   supplies raw RSA public numbers; doctrine red line — no crypto here).
/// - DefaultKeyManager: pure keystore passthrough (upstream has NO selection/
///   matching/rotation logic — plan's original assumption falsified, rewritten
///   per Draft Review binding constraint ①).
/// - CompositeKeyManager: first-match-wins by manager order + duplicate-ID
///   detection warning (F-C1-1).

///|
/// RSA 公钥数值供给契约（宿主注入面）：宿主从证书体解析出 raw RSA public
/// numbers（modulus/exponent 大端无符号最小八位组字节序列）——本 module 零
/// DER/零密码学（教义红线），数值只做 JWKS 编排。
pub(all) struct RsaPublicKeyNumbers {
  modulus : Array[Int32]
  exponent : Array[Int32]
}

///|
/// 公钥派生 provider 契约（注入）：certId -> RSA 公钥数值（宿主 FFI 面）。
pub(open) trait PublicKeyProvider {
  fn rsa_numbers(self : Self, cert_id : String) -> RsaPublicKeyNumbers?
}

///|
/// 上游 IKeyManager 保真：getCertificate/getPrivateKey/getCertificateIds 三方法
/// + getPublicKey default（证书派生公钥）。DefaultKeyManager 无选择/匹配/轮换
/// 逻辑——keystore passthrough（上游实态，Draft Review 绑定约束①）。
/// get_private_key 返回宿主密钥句柄（String，非密钥材料本体）。
pub(open) trait KeyManager {
  fn get_certificate(self : Self, cert_id : String) -> @cert.CertInfo?
  fn get_private_key(self : Self, key_id : String) -> String?
  fn get_certificate_ids(self : Self) -> Array[String]
}

///|
/// 上游 IKeyManager.getPublicKey default 方法面（本工具链 trait 方法默认实现体
/// parse 拒——WI6 先例族，降为自由函数承载同一 default 语义）：cert==null →
/// None；否则由证书派生公钥（本移植：注入 provider 供 raw RSA numbers →
/// KeyBean n/e）。
pub fn get_public_key(
  key_manager : &KeyManager,
  provider~ : &PublicKeyProvider,
  key_id~ : String,
) -> KeyBean? {
  match KeyManager::get_certificate(key_manager, key_id) {
    None => None
    Some(_) =>
      match PublicKeyProvider::rsa_numbers(provider, key_id) {
        None => None
        Some(nums) =>
          Some({
            kid: key_id,
            kty: KEY_TYPE_RSA,
            alg: ALG_RS256,
            key_use: KEY_USE_SIG,
            other_claims: Map::from_array([
              (
                RSA_PROP_MODULUS,
                base64url_encode(to_minimal_unsigned_bytes(nums.modulus)),
              ),
              (
                RSA_PROP_EXPONENT,
                base64url_encode(to_minimal_unsigned_bytes(nums.exponent)),
              ),
            ]),
          })
      }
  }
}

///|
/// 上游 DefaultKeyManager keystore passthrough 保真（storeType JKS/密码清理/
/// VirtualFileSystem 加载 = 宿主降级；本移植以注入的内存快照承载 keystore 面）。
pub(all) struct DefaultKeyManager {
  /// keystore certificate aliases（注入快照）。
  certificates : Map[String, @cert.CertInfo]
  /// keystore private key entries（注入句柄快照，非密钥材料本体）。
  private_keys : Map[String, String]
}

///|
pub impl KeyManager for DefaultKeyManager with fn get_certificate(self, cert_id) -> @cert.CertInfo? {
  self.certificates.get(cert_id)
}

///|
/// keystore.getKey passthrough（上游 DefaultKeyManager.getPrivateKey 同形）。
pub impl KeyManager for DefaultKeyManager with fn get_private_key(self, key_id) -> String? {
  self.private_keys.get(key_id)
}

///|
/// keystore.aliases + isCertificateEntry 过滤 passthrough（保真语义：只列
/// certificate entry）。
pub impl KeyManager for DefaultKeyManager with fn get_certificate_ids(self) -> Array[
  String,
] {
  let ret : Array[String] = []
  for id, _ in self.certificates {
    ret.push(id)
  }
  ret
}

///|
/// 上游 CompositeKeyManager 保真：按构造列表顺序 first-match-wins（装配顺序即
/// 优先级）；重复 ID 不报错、先注册者胜出；getCertificateIds 对重复 ID 输出
/// 告警（F-C1-1）——本移植以注入 warn 回调承载上游 LOG.warn 面。
pub(all) struct CompositeKeyManager {
  managers : Array[&KeyManager]
  /// 注入告警面（上游 LOG.warn 承载；测试以 Array 单元捕获）。
  warn : (Array[String]) -> Unit
}

///|
pub impl KeyManager for CompositeKeyManager with fn get_certificate(
  self,
  cert_id,
) -> @cert.CertInfo? {
  for manager in self.managers {
    match KeyManager::get_certificate(manager, cert_id) {
      Some(hit) => return Some(hit)
      None => continue
    }
  }
  None
}

///|
pub impl KeyManager for CompositeKeyManager with fn get_private_key(
  self,
  key_id,
) -> String? {
  for manager in self.managers {
    match KeyManager::get_private_key(manager, key_id) {
      Some(hit) => return Some(hit)
      None => continue
    }
  }
  None
}

///|
/// 汇总各 manager certificateIds + 重复 ID 告警（上游 CompositeKeyManager.
/// getCertificateIds + warnDuplicateIds 保真）。
pub impl KeyManager for CompositeKeyManager with fn get_certificate_ids(self) -> Array[
  String,
] {
  let ret : Array[String] = []
  for manager in self.managers {
    for id in KeyManager::get_certificate_ids(manager) {
      ret.push(id)
    }
  }
  let duplicates = detect_duplicate_ids(ret)
  if !duplicates.is_empty() {
    (self.warn)(duplicates)
  }
  ret
}

///|
/// 上游 warnDuplicateIds 保真（保持首现序 LinkedHashSet 语义）：返回按首现序
/// 去重的重复 ID 列表。
pub fn detect_duplicate_ids(ids : Array[String]) -> Array[String] {
  let seen : Map[String, Bool] = Map::from_array([])
  let duplicates : Map[String, Bool] = Map::from_array([])
  let ordered : Array[String] = []
  for id in ids {
    if seen.contains(id) {
      if !duplicates.contains(id) {
        duplicates.set(id, true)
        ordered.push(id)
      }
    } else {
      seen.set(id, true)
    }
  }
  ordered
}
