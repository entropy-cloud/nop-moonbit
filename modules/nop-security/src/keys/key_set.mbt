/// Key metadata model (upstream fidelity: io.nop.security.key.KeyBean —
/// kid/kty/alg/use/otherClaims; NO expiry/status fields — the plan's original
/// KeyEntry expiry/status design was falsified by the upstream probe and
/// rewritten per Draft Review binding constraint ①).
///
/// Doctrine red line: this package holds METADATA ONLY — no key material,
/// zero self-implemented cryptography. Key material and crypto primitives are
/// host FFI (SecurityConstants/RsaHelper surface).

///|
/// 上游 SecurityConstants 常量面保真子集（SecurityConstants.java）。
pub const KEY_USE_SIG : String = "sig"

///|
pub const KEY_USE_ENC : String = "enc"

///|
pub const KEY_TYPE_RSA : String = "RSA"

///|
pub const KEY_TYPE_EC : String = "EC"

///|
pub const ALG_RS256 : String = "RS256"

///|
pub const RSA_PROP_MODULUS : String = "n"

///|
pub const RSA_PROP_EXPONENT : String = "e"

///|
pub const PRIVATE_KEY_POSTFIX : String = "_pri"

///|
pub const PUBLIC_KEY_POSTFIX : String = "_pub"

///|
/// 上游 KeyBean 保真（DataBean）：kid/kty/alg/use 四标头字段 + otherClaims
/// 任意键扩展（本移植以 String 值 map 承载上游 Map<String,Object> 的字符串面；
/// getRSAModulus/getRSAExponent = otherClaims 派生读面保真）。无过期/状态字段
/// ——上游实态（Draft Review 绑定约束①）。
pub(all) struct KeyBean {
  kid : String
  kty : String
  alg : String
  key_use : String
  other_claims : Map[String, String]
}

///|
/// 上游 KeyBean.getOtherClaim 保真。
pub fn KeyBean::get_other_claim(self : KeyBean, name : String) -> String? {
  self.other_claims.get(name)
}

///|
/// 上游 KeyBean.setOtherClaim 承载为不可变写形（struct mut 字段本工具链不可用，
/// WI5 先例）：返回带新增 claim 的新 KeyBean。
pub fn KeyBean::with_other_claim(
  self : KeyBean,
  name : String,
  value : String,
) -> KeyBean {
  let claims : Map[String, String] = Map([])
  for k in self.other_claims.keys() {
    claims.set(k, self.other_claims.get(k).unwrap())
  }
  claims.set(name, value)
  {
    kid: self.kid,
    kty: self.kty,
    alg: self.alg,
    key_use: self.key_use,
    other_claims: claims,
  }
}

///|
/// 上游 KeyBean.getRSAModulus 保真（otherClaims 派生读）。
pub fn KeyBean::get_rsa_modulus(self : KeyBean) -> String? {
  self.get_other_claim(RSA_PROP_MODULUS)
}

///|
/// 上游 KeyBean.getRSAExponent 保真。
pub fn KeyBean::get_rsa_exponent(self : KeyBean) -> String? {
  self.get_other_claim(RSA_PROP_EXPONENT)
}

///|
/// 上游 KeySetBean 保真：keys 列表 + getKeyById 线性 kid 查找（首匹配）。
pub(all) struct KeySetBean {
  keys : Array[KeyBean]
}

///|
/// 上游 KeySetBean.getKeyById 保真（keys==null → null 以空表承载；线性首匹配）。
pub fn KeySetBean::get_key_by_id(
  self : KeySetBean,
  key_id : String,
) -> KeyBean? {
  for key in self.keys {
    if key.kid == key_id {
      return Some(key)
    }
  }
  None
}
