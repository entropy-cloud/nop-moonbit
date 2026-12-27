/// CertInfo descriptive model (upstream fidelity: io.nop.security.rsa.CertInfo —
/// commonName/organizationUnit/organization/locality/state/country/beginDate/endDate,
/// toX500Name string assembly, zero DER dependency). key_alg_name / serial are
/// BEYOND-FIDELITY additions (labeled): the upstream CertInfo carries no key
/// algorithm name or serial number; they are added here to support the algorithm
/// whitelist rules in this module without parsing the certificate body (which is
/// host FFI by doctrine).
///
/// Dates are ISO-8601 `yyyy-MM-dd` strings (upstream java.time.LocalDate
/// projected to string; ordering by code-point lexicographic compare).
/// DER/PEM parsing = host FFI degradation (doctrine red line: zero self-implemented
/// cryptography).

///|
/// 上游描述性实态 + 两项 labeled beyond-fidelity 增列（key_alg_name/serial）。
pub(all) struct CertInfo {
  common_name : String
  organization_unit : String
  organization : String
  locality : String
  state : String
  country : String
  /// BEYOND-FIDELITY addition (upstream CertInfo has no key algorithm name).
  key_alg_name : String
  /// BEYOND-FIDELITY addition (upstream CertInfo has no serial number).
  serial : String
  /// ISO-8601 yyyy-MM-dd (upstream java.time.LocalDate).
  begin_date : String
  /// ISO-8601 yyyy-MM-dd (upstream java.time.LocalDate).
  end_date : String
}

///|
/// 上游 CertInfo.toX500Name 字符串装配保真（无 DER 依赖——纯字符串拼接）。
pub fn CertInfo::to_x500_name(self : CertInfo) -> String {
  "CN=" +
  self.common_name +
  ", OU=" +
  self.organization_unit +
  ", O=" +
  self.organization +
  ", L=" +
  self.locality +
  ", ST=" +
  self.state +
  ", C=" +
  self.country
}

///|
/// ISO 日期码点字典序比较（上游 LocalDate.isBefore/isAfter 语义承载；本工具链
/// String 内建序为长度优先，ISO 等长日期不适用，显式码点序承载——nop-vfs lex_cmp
/// 同款先例）。
pub fn iso_date_lex_cmp(a : String, b : String) -> Int32 {
  let mut i = 0
  let la = a.length()
  let lb = b.length()
  let n = if la < lb { la } else { lb }
  while i < n {
    let ca = a[i]
    let cb = b[i]
    if ca != cb {
      return if ca < cb { -1 } else { 1 }
    }
    i = i + 1
  }
  if la < lb {
    -1
  } else if la > lb {
    1
  } else {
    0
  }
}

///|
/// 过期判定：endDate < now（严格小于——endDate 当日仍有效，上游 notAfter
/// 边界语义的日期粒度投影）。时钟注入（`now` 由调用方供给，可测试）。
pub fn cert_expired(info : CertInfo, now~ : String) -> Bool {
  iso_date_lex_cmp(info.end_date, now) < 0
}

///|
/// 未生效判定：beginDate > now。时钟注入同上。
pub fn cert_not_yet_valid(info : CertInfo, now~ : String) -> Bool {
  iso_date_lex_cmp(info.begin_date, now) > 0
}

///|
/// 密钥算法名白名单（BEYOND-FIDELITY 规则面：上游 CertInfo 无算法名，本判定
/// 消费 labeled 增列 key_alg_name；完整证书算法校验 = 宿主 FFI）。
pub fn cert_alg_allowed(info : CertInfo, whitelist~ : Array[String]) -> Bool {
  for alg in whitelist {
    if alg == info.key_alg_name {
      return true
    }
  }
  false
}

///|
/// 证书加载契约（stub 本期面）：CertInfo 由注入 loader 供给，真实 DER/PEM 解析
/// = 宿主 FFI 降级（教义红线）。对齐上游证书实体供给侧（KeyStore.getCertificate）
/// 的可移植面。
pub(open) trait CertLoader {
  fn load(self : Self, cert_id : String) -> CertInfo?
}

///|
/// 测试/装配 stub loader：内存表承载（first-match 唯一 key）。
pub(all) struct InMemoryCertLoader {
  certs : Map[String, CertInfo]
}

///|
pub impl CertLoader for InMemoryCertLoader with fn load(self, cert_id) -> CertInfo? {
  self.certs.get(cert_id)
}

///|
/// trait 方法调用门面（trait 方法不可直接 dot 调用，nop-jpath 先例；同时承载
/// DefaultKeyManager 证书供给侧的最小消费面）。
pub fn load_cert(loader : &CertLoader, cert_id : String) -> CertInfo? {
  CertLoader::load(loader, cert_id)
}

///|
/// stub loader 直达门面（ concreteness 消费面：DefaultKeyManager 装配测试与
/// 上游 KeyStore.getCertificate 对位）。
pub fn load_in_memory_cert(
  loader : InMemoryCertLoader,
  cert_id : String,
) -> CertInfo? {
  CertLoader::load(loader, cert_id)
}
