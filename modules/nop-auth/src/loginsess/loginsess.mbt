/// nop-auth/loginsess：登录/会话外部契约声明面投影（WI3 nop-service-runtime-compat，
/// 封闭裁决①-⑦）。上游宿主包 = io.nop.auth.core（nop-biz-auth-core），pathauth 判定面
/// 已在 module nop-auth（裁决③同源内聚落位）；真实 JWT 签发/密码学/SSO/发送通道 = 宿主
/// 安全域（裁决④，README fidelity 表显式登记），本包只投声明面。
///
/// 上游探锚（path@commit 钉定：nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2，
/// 已验为 HEAD 祖先）：
/// - `nop-service-framework/nop-biz-auth-core/src/main/java/io/nop/auth/core/filter/jwt/
///   JwtHelper.java`：TOKEN_TYPE_ACCESS/REFRESH/CODE L55-57、`toAuthToken` L67-77、
///   过期→`NopExpiredJwtException` L89-91/142、legacy key 宽限 L145-158/216-228、
///   `genToken` claims 写入 L193-219。
/// - `.../jwt/JwtAuthTokenProvider.java` L22-24（KID_ACCESS/REFRESH/CODE 按用途分独立
///   签名密钥 KID，H-1 防令牌混用）。
/// - `.../login/AuthToken.java` L16-22（token/subject/sessionId/userName/expireAt/
///   expireSeconds/claims 七面）+ `isExpired` L67-69（expireAt < now）。
/// - `.../login/AbstractLoginService.java` L43-53（`@cfg:nop.login.return-user-id|true`）。
/// - `nop-service-framework/nop-biz-auth-api/.../AuthApiConstants.java` L74-85
///   （claims 键面 preferred_username/sid/typ/realm_access/roles）。
/// - `.../password/DefaultPasswordPolicy.java` L88-125（minLength/upper/lower/special/
///   digit/notUserName 校验序）+ `IPasswordEncoder` + BCrypt/SHA256/Composite 编码器
///   （kind 注册表；真实摘要计算 = 宿主）。
/// - `.../mfa/MfaLoginDecision.java` L22-33（三分支：null 放行 / restricted 受限签发 /
///   challenge 携 challengeToken+mfaType）+ `nop-auth-service/.../login/LoginServiceImpl.java`
///   L168（`nop.auth.mfa.enabled` 开关门）+ ChannelTypeCodes CHANNEL_TYPE_* L27-30
///   （扫码/通道声明面，真实 OAuth/网络边界 = 宿主）。
/// - `.../AuthCoreConfigs.java` L20-35（support-debug/use-secure-cookie/
///   trust-forwarded-tenant/use-user-id-for-audit-fields 四键缺省）+ `nop.auth.service-public`
///   缺省 false（beans `auth-service.beans.xml` L329 `@cfg:nop.auth.service-public|false`；
///   上游 docs/dev-guide/auth/service-auth.md L7/L26 显式 true = 服务对象匿名放行）。
/// - 默认路径声明 = `nop-auth-service/src/main/resources/_vfs/nop/auth/beans/
///   auth-service.beans.xml` L268-330（defaultPublic/publicPaths/authPaths/servicePaths/
///   loginUrl/logoutUrl 逐行钉定）。
///
/// INV-LS1：令牌用途/claims 键/KID 常量逐字同构（JwtHelper L55-57 + AuthApiConstants
///   L74-85 + JwtAuthTokenProvider L22-24）；typ claim 写 payload，区分 access/refresh/code
///   防令牌混用。
/// INV-LS2：`AuthToken` 七面 + `session_id` 非空 fail-loud（Guard.notEmpty 同构）+
///   `is_expired` = expire_at_ms < now（L67-69 同构，now 注入）。
/// INV-LS3：`to_auth_token` 逐序同构（L67-77）：sid claim 缺省回退 jti；expire_seconds =
///   (exp - iat)/1000 整除；user_name 取 preferred_username claim；iat 缺失 fail-closed。
/// INV-LS4：`parse_token_face` 决策链逐序同构（L142-176）：KID 命中密钥表→否则
///   legacy 门（legacyKey 缺/grace<=0/iat 缺/age 越窗→ERR_JWT_INVALID_TOKEN）；验签失败→
///   EInvalidToken；过期→EExpiredJwt（NopExpiredJwtException 同位）；legacy 分支跳过
///   issuer/audience/typ 校验（L157 宽限语义）；非 legacy 逐项 fail-closed。
/// INV-LS5：`gen_token_claims` claims 装配形状同构（L193-219）：iss/sub/exp=iat+expire*1000/
///   iat/jti=sessionId（非空守卫）/preferred_username；audience 与 typ 条件挂载；真实验签/
///   序列化 = 宿主（HMAC-SHA256 零自有密码学红线）。
/// INV-LS6：配置开关面——`@cfg:` 缺省 vs 显式覆盖 precedence（显式值优先、缺省 fail-closed
///   不放宽）：service-public 缺省 false、return-user-id 缺省 true、secure-cookie 缺省 true、
///   其余缺省 false；非法布尔字面量 fail-closed（EBadSwitchValue）。
/// INV-LS7：service 路径判定 = servicePaths 命中（isServicePath L159-165 同匹配器）×
///   servicePublic 开关——开关 false（缺省）恒不放行，true 才匿名放行（fail-closed）。
/// INV-LS8：密码策略判定序（DefaultPasswordPolicy L88-125 同构）：null→空串、minLength、
///   upper/lower/special/digit 计数门（仅 >0 启用）、notUserName 等值拒；编码器 = kind
///   注册表声明面（bcrypt/sha256/composite），真实摘要 = 宿主。
/// INV-LS9：MFA 判定三分支闭集（null 放行/restricted/challenge{challengeToken,mfaType}，
///   L22-33 同构）+ `nop.auth.mfa.enabled` 门缺省 false（LoginServiceImpl L168）+ 扫码/
///   通道声明面（ChannelTypeCodes feishu/dingtalk/wecom/webhook 注册，feishu = 扫码绑定
///   登录先例 TestChannelScanBindLoginE2E；真实 OAuth/网络/TOTP/sms/email = 宿主）。
/// INV-LS10：四类路径声明投影（登录/静态/文件/健康）——默认声明逐行钉定 beans L268-330，
///   判定 wire `pathauth::is_public_path`（WI10 面零重做）：登录 `/r/LoginApi_*` public、
///   健康 `/q/health*`|`/q/metrics*` public、文件 `/f/*` auth（`/f/download/*` feature 门
///   可选 public）、静态 = defaultPublic 回退（js/css/image）。

///|
/// 令牌用途常量（JwtHelper L55-57；payload `typ` claim 值）。
pub const TOKEN_TYPE_ACCESS : String = "access"

///|
pub const TOKEN_TYPE_REFRESH : String = "refresh"

///|
pub const TOKEN_TYPE_CODE : String = "code"

///|
/// KID 常量（JwtAuthTokenProvider L22-24）：按令牌用途分独立签名密钥。
pub const KID_ACCESS : String = "access"

///|
pub const KID_REFRESH : String = "refresh"

///|
pub const KID_CODE : String = "code"

///|
/// claims 键面（AuthApiConstants L74-85 逐字）。
pub const JWT_CLAIMS_USERNAME : String = "preferred_username"

///|
pub const JWT_CLAIMS_SID : String = "sid"

///|
pub const JWT_CLAIMS_TYPE : String = "typ"

///|
pub const JWT_CLAIMS_REALM_ACCESS : String = "realm_access"

///|
pub const JWT_CLAIMS_ROLES : String = "roles"

///|
/// 配置键面（AbstractLoginService L48 + AuthCoreConfigs L20-35 + beans L329）。
pub const CFG_RETURN_USER_ID : String = "nop.login.return-user-id"

///|
pub const CFG_SERVICE_PUBLIC : String = "nop.auth.service-public"

///|
/// 令牌用途 → KID（JwtAuthTokenProvider per-type 分派面；未知用途→None）。
pub fn kid_for_token_type(typ : String) -> String? {
  match typ {
    "access" => Some(KID_ACCESS)
    "refresh" => Some(KID_REFRESH)
    "code" => Some(KID_CODE)
    _ => None
  }
}

///|
/// JWT claims 面（上游 JWTClaimsSet 判定输入面最小投影；真实验签/解析 = 宿主）。
pub(all) struct JwtClaims {
  /// iss
  issuer : String?
  /// aud
  audience : String?
  /// sub
  subject : String
  /// iat（可缺失——上游 legacy 分支显式检查 getIssueTime()==null）
  issued_at_ms : Int64?
  /// exp
  expires_at_ms : Int64
  /// jti（toAuthToken 的 sessionId 兜底面）
  session_id : String
  /// 自定义 claims（preferred_username/typ/realm_access 等）
  values : Map[String, @vae.Value]
}

///|
pub fn JwtClaims::new(
  issuer~ : String? = None,
  audience~ : String? = None,
  subject~ : String = "",
  issued_at_ms~ : Int64? = None,
  expires_at_ms~ : Int64 = 0L,
  session_id~ : String = "",
  values~ : Map[String, @vae.Value] = Map([]),
) -> JwtClaims {
  {
    issuer,
    audience,
    subject,
    issued_at_ms,
    expires_at_ms,
    session_id,
    values,
  }
}

///|
/// 字符串 claim 提取（非 VStr 值忽略）。
fn claim_str(claims : JwtClaims, name : String) -> String? {
  match claims.values.get(name) {
    Some(@vae.VStr(s)) => Some(s)
    _ => None
  }
}

///|
/// realm_access.roles 提取（VList 多值；缺省空表）。
pub fn claims_roles(claims : JwtClaims) -> Array[String] {
  let roles : Array[String] = []
  match claims.values.get(JWT_CLAIMS_REALM_ACCESS) {
    Some(@vae.VMap(inner)) =>
      match inner.get(JWT_CLAIMS_ROLES) {
        Some(@vae.VList(items)) =>
          for it in items {
            match it {
              @vae.VStr(r) => roles.push(r)
              _ => ()
            }
          }
        _ => ()
      }
    _ => ()
  }
  roles
}

///|
/// LoginSessError：错误面（上游 NopException 错误码 → suberror 变体）。
#derive(Eq, Debug)
pub suberror LoginSessError {
  /// 上游 ERR_JWT_INVALID_TOKEN（NopExpiredJwtException 前置门族）
  EInvalidToken(String)
  /// 上游 NopExpiredJwtException（L89-91/142：过期令牌显式错误，不静默放行）
  EExpiredJwt(String)
  /// 上游 ERR_JWT_INVALID_ISSUER
  EInvalidIssuer(String)
  /// 上游 ERR_JWT_INVALID_AUDIENCE
  EInvalidAudience(String)
  /// 上游 ERR_JWT_WRONG_TOKEN_TYPE
  EWrongTokenType(String)
  /// 上游 Guard.notEmpty(sessionId)
  EEmptySessionId(String)
  /// 上游 ERR_PASSWORD_LENGTH_TOO_SHORT(minLength, length)
  EPasswordTooShort(Int32, Int32)
  /// 上游 ERR_PASSWORD_TOO_FEW_UPPER_CASE/LOWER_CASE/SPECIAL_CHAR/DIGIT(minCount)
  EPasswordTooFew(Int32)
  /// 上游 ERR_PASSWORD_MUST_NOT_BE_SAME_AS_USER_NAME
  EPasswordSameAsUserName
  /// 配置布尔字面量非法（fail-closed 投影增强：@cfg 转换器拒绝面）
  EBadSwitchValue(String)
}

///|
/// AuthToken 七面（上游 AuthToken L16-22 逐字段同构）。
pub(all) struct AuthToken {
  token : String
  subject : String
  session_id : String
  user_name : String?
  expire_at_ms : Int64
  expire_seconds : Int32
  claims : JwtClaims
}

///|
pub fn AuthToken::new(
  token : String,
  subject : String,
  session_id : String,
  user_name~ : String? = None,
  expire_at_ms~ : Int64 = 0L,
  expire_seconds~ : Int32 = 0,
  claims~ : JwtClaims,
) -> AuthToken raise LoginSessError {
  if session_id.is_empty() {
    raise EEmptySessionId("sessionId")
  }
  {
    token,
    subject,
    session_id,
    user_name,
    expire_at_ms,
    expire_seconds,
    claims,
  }
}

///|
/// 是否过期（上游 AuthToken.isExpired L67-69 同构：expireAt < now，now 注入）。
pub fn AuthToken::is_expired(self : AuthToken, now_ms : Int64) -> Bool {
  self.expire_at_ms < now_ms
}

///|
/// `JwtHelper.toAuthToken`（L67-77）逐序同构（INV-LS3）：
/// sessionId = sid claim，缺省回退 jti；expireSeconds = (exp - iat)/1000 整除；
/// userName = preferred_username claim；iat 缺失 fail-closed（上游 NPE 面→显式错误）。
pub fn to_auth_token(
  token : String,
  claims : JwtClaims,
) -> AuthToken raise LoginSessError {
  let iat = match claims.issued_at_ms {
    Some(v) => v
    None => raise EInvalidToken("missing issueTime")
  }
  let sid = match claim_str(claims, JWT_CLAIMS_SID) {
    Some(s) => s
    None => claims.session_id
  }
  let seconds = ((claims.expires_at_ms - iat) / 1000L).to_int()
  AuthToken::new(
    token,
    claims.subject,
    sid,
    user_name=claim_str(claims, JWT_CLAIMS_USERNAME),
    expire_at_ms=claims.expires_at_ms,
    expire_seconds=seconds,
    claims~,
  )
}

///|
/// 验签输入面（真实签名/验签 = 宿主注入的可观察判定输入）。
pub(all) struct TokenFace {
  /// JOSE header KID；None = 旧版令牌（legacy 分支）
  kid : String?
  /// KID 命中密钥表（keyLocator.apply 非 null；密钥表 = 宿主）
  key_resolved : Bool
  /// 验签结果（真实 verifier = 宿主）
  signature_verified : Bool
  claims : JwtClaims
}

///|
pub fn TokenFace::new(
  kid~ : String? = None,
  key_resolved~ : Bool = false,
  signature_verified~ : Bool = false,
  claims~ : JwtClaims,
) -> TokenFace {
  { kid, key_resolved, signature_verified, claims, }
}

///|
/// JWT 解析决策链（INV-LS4，上游 parseToken L142-176 逐序同构；真实解析 = 宿主）：
/// KID 分派密钥→legacy 门（宽限期）→验签→toAuthToken→过期→issuer/audience/typ。
pub fn parse_token_face(
  face : TokenFace,
  expected_issuer~ : String? = None,
  expected_audience~ : String? = None,
  expected_type~ : String? = None,
  legacy_key_present~ : Bool = false,
  legacy_grace_seconds~ : Int64 = 0L,
  now_ms~ : Int64,
) -> AuthToken raise LoginSessError {
  // 1. KID 分派：无 KID 视为旧版令牌，仅在显式开启宽限期且仍在窗口内时才接受
  let legacy = face.kid is None
  if legacy {
    if !legacy_key_present || legacy_grace_seconds <= 0L {
      raise EInvalidToken("legacy key not accepted")
    }
    match face.claims.issued_at_ms {
      Some(iat) => {
        let age = now_ms - iat
        if age < 0L || age > legacy_grace_seconds * 1000L {
          raise EInvalidToken("legacy token out of grace window")
        }
      }
      None => raise EInvalidToken("missing issueTime")
    }
  } else if !face.key_resolved {
    // keyLocator.apply(kid) == null → ERR_JWT_INVALID_TOKEN
    raise EInvalidToken("kid not resolved")
  }
  // 2. 验签失败 → ERR_JWT_INVALID_TOKEN（不返回 null、不静默放行）
  if !face.signature_verified {
    raise EInvalidToken("signature verify failed")
  }
  // 3. toAuthToken + 过期 → NopExpiredJwtException
  let auth_token = to_auth_token("bearer-token", face.claims)
  if auth_token.is_expired(now_ms) {
    raise EExpiredJwt("token expired")
  }
  // 4. legacy 分支跳过 issuer/audience/typ 校验（L157 宽限语义）
  if !legacy {
    match expected_issuer {
      Some(exp) =>
        if face.claims.issuer is Some(v) && v != exp {
          raise EInvalidIssuer("issuer mismatch")
        }
      None => ()
    }
    match expected_audience {
      Some(exp) =>
        if face.claims.audience is Some(v) && v != exp {
          raise EInvalidAudience("audience mismatch")
        }
      None => ()
    }
    match expected_type {
      Some(exp) =>
        match claim_str(face.claims, JWT_CLAIMS_TYPE) {
          Some(v) =>
            if v != exp {
              raise EWrongTokenType("token type mismatch")
            }
          None => ()
        }
      None => ()
    }
  }
  auth_token
}

///|
/// `JwtHelper.genToken` claims 装配面（INV-LS5，L193-219 同构；真实签名/序列化 = 宿主）：
/// iss/sub/exp=iat+expire*1000/iat/jti=sessionId（非空守卫）/preferred_username，
/// audience 与 typ 条件挂载；issuer 缺省 "nop"（上游单参重载 L188）。
pub fn gen_token_claims(
  subject : String,
  session_id : String,
  expire_seconds : Int32,
  user_name~ : String? = None,
  issuer~ : String? = Some("nop"),
  audience~ : String? = None,
  typ~ : String? = None,
  now_ms~ : Int64,
) -> JwtClaims raise LoginSessError {
  if session_id.is_empty() {
    raise EEmptySessionId("sessionId")
  }
  let values : Map[String, @vae.Value] = Map([])
  match user_name {
    Some(u) => values[JWT_CLAIMS_USERNAME] = @vae.VStr(u)
    None => ()
  }
  match typ {
    Some(t) => values[JWT_CLAIMS_TYPE] = @vae.VStr(t)
    None => ()
  }
  {
    issuer,
    audience,
    subject,
    issued_at_ms: Some(now_ms),
    expires_at_ms: now_ms + expire_seconds.to_int64() * 1000L,
    session_id,
    values,
  }
}

///|
/// genToken 头 KID 面（JwtAuthTokenProvider per-type 分派；用途→KID，未知→None）。
pub fn gen_token_kid(typ : String) -> String? {
  kid_for_token_type(typ)
}

///|
/// 认证配置开关面（INV-LS6：`@cfg:` 键缺省 vs 显式覆盖 precedence——显式值优先，
/// 缺省 fail-closed 不放宽；AuthCoreConfigs 四键 + service-public + return-user-id）。
pub(all) struct AuthSwitches {
  /// nop.auth.service-public：缺省 false（fail-closed）；显式 true = 服务对象匿名放行
  service_public : Bool
  /// nop.auth.site-map.support-debug：缺省 false
  site_map_support_debug : Bool
  /// nop.auth.use-secure-cookie：缺省 true
  use_secure_cookie : Bool
  /// nop.auth.trust-forwarded-tenant：缺省 false（不信任客户端租户头）
  trust_forwarded_tenant : Bool
  /// nop.auth.use-user-id-for-audit-fields：缺省 false
  use_user_id_for_audit_fields : Bool
  /// nop.login.return-user-id：缺省 true（AbstractLoginService L48）
  return_user_id : Bool
}

///|
/// `@cfg:<key>|<default>` 布尔绑定投影：absent→default；"true"/"false" 字面量逐字；
/// 其余字面量 fail-closed EBadSwitchValue（不猜测）。
pub fn cfg_switch(
  present : Bool,
  raw : String?,
  default : Bool,
) -> Bool raise LoginSessError {
  if !present {
    return default
  }
  match raw {
    Some("true") => true
    Some("false") => false
    Some(other) => raise EBadSwitchValue(other)
    None => default
  }
}

///|
/// 开关面装配（显式覆盖优先于 @cfg 缺省；未知键不入面——上游 AppConfig 只查已知键）。
pub fn auth_switches(
  explicit~ : Map[String, Bool] = Map([]),
  cfg~ : Map[String, String] = Map([]),
) -> AuthSwitches raise LoginSessError {
  fn resolve(key : String, default : Bool) -> Bool raise LoginSessError {
    match explicit.get(key) {
      Some(v) => v
      None => cfg_switch(cfg.contains(key), cfg.get(key), default)
    }
  }
  {
    service_public: resolve(CFG_SERVICE_PUBLIC, false),
    site_map_support_debug: resolve("nop.auth.site-map.support-debug", false),
    use_secure_cookie: resolve("nop.auth.use-secure-cookie", true),
    trust_forwarded_tenant: resolve("nop.auth.trust-forwarded-tenant", false),
    use_user_id_for_audit_fields: resolve(
      "nop.auth.use-user-id-for-audit-fields", false,
    ),
    return_user_id: resolve(CFG_RETURN_USER_ID, true),
  }
}

///|
/// service 路径命中（上游 AuthFilterConfig.isServicePath L159-165 同构：
/// servicePaths 逐条 matchSimplePattern；匹配器 wire pathauth 五形态通配）。
pub fn is_service_path(service_paths : Array[String], path : String) -> Bool {
  @pathauth.match_any_pattern(path, service_paths)
}

///|
/// service 路径匿名放行判定（INV-LS7 fail-closed）：servicePublic=false（缺省）恒不放行；
/// 显式 true 且路径为 service 路径→匿名放行；非 service 路径→不放行。
pub fn service_anonymous_allowed(
  service_paths : Array[String],
  path : String,
  service_public : Bool,
) -> Bool {
  service_public && is_service_path(service_paths, path)
}

///|
/// 密码策略声明面（上游 DefaultPasswordPolicy 字段族投影；真实编码 = 宿主 kind 注册表）。
pub(all) struct PasswordPolicy {
  min_length : Int32
  upper_case_count : Int32
  lower_case_count : Int32
  special_char_count : Int32
  digit_count : Int32
  not_user_name : Bool
}

///|
pub fn PasswordPolicy::new(
  min_length~ : Int32 = 0,
  upper_case_count~ : Int32 = 0,
  lower_case_count~ : Int32 = 0,
  special_char_count~ : Int32 = 0,
  digit_count~ : Int32 = 0,
  not_user_name~ : Bool = false,
) -> PasswordPolicy {
  {
    min_length,
    upper_case_count,
    lower_case_count,
    special_char_count,
    digit_count,
    not_user_name,
  }
}

///|
/// 字符集常量（StringHelper L4378-4381 逐字投影）。
const UPPER_CASE : String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

///|
const LOWER_CASE : String = "abcdefghijklmnopqrstuvwxyz"

///|
const DIGITS : String = "0123456789"

///|
const SPECIAL_CHARS : String = "`~!@#$%^&*()-_=+{[]}|\\:;’“<,>.?/"

///|
/// 集合字符计数（StringHelper.countContains 同构）。
fn count_in_set(password : String, set : String) -> Int32 {
  let mut n = 0
  for ch in password {
    for sc in set {
      if sc == ch {
        n = n + 1
        break
      }
    }
  }
  n
}

///|
/// 密码策略判定（INV-LS8，DefaultPasswordPolicy.checkAllowedPassword L88-125 逐序同构）：
/// null→空串（MoonBit 非空型由调用方传 ""）；minLength→upper→lower→special→digit→
/// notUserName，逐门 fail-loud 不静默。
pub fn check_allowed_password(
  policy : PasswordPolicy,
  user_name : String,
  password : String,
) -> Unit raise LoginSessError {
  if password.length() < policy.min_length {
    raise EPasswordTooShort(policy.min_length, password.length())
  }
  if policy.upper_case_count > 0 &&
    count_in_set(password, UPPER_CASE) < policy.upper_case_count {
    raise EPasswordTooFew(policy.upper_case_count)
  }
  if policy.lower_case_count > 0 &&
    count_in_set(password, LOWER_CASE) < policy.lower_case_count {
    raise EPasswordTooFew(policy.lower_case_count)
  }
  if policy.special_char_count > 0 &&
    count_in_set(password, SPECIAL_CHARS) < policy.special_char_count {
    raise EPasswordTooFew(policy.special_char_count)
  }
  if policy.digit_count > 0 &&
    count_in_set(password, DIGITS) < policy.digit_count {
    raise EPasswordTooFew(policy.digit_count)
  }
  if policy.not_user_name && password == user_name {
    raise EPasswordSameAsUserName
  }
}

///|
/// 密码编码器 kind 注册表（BCrypt/SHA256/Composite 声明面；真实摘要计算 = 宿主
/// 安全域，零自有密码学红线）。
pub(all) enum PasswordEncoderKind {
  Bcrypt
  Sha256
  Composite
}

///|
/// kind → 声明名（上游 BCryptPasswordEncoder/SHA256PasswordEncoder/
/// CompositePasswordEncoder 实名面对应）。
pub fn encoder_kind_name(kind : PasswordEncoderKind) -> String {
  match kind {
    Bcrypt => "bcrypt"
    Sha256 => "sha256"
    Composite => "composite"
  }
}

///|
/// 注册表面（封闭三值，无静默扩展位；扩展编码器 = 宿主新增后显式登记）。
pub fn encoder_kind_registry() -> Array[PasswordEncoderKind] {
  [Bcrypt, Sha256, Composite]
}

///|
/// MFA 登录判定三分支闭集（INV-LS9，MfaLoginDecision L22-33 同构）：
/// Pass = 上游 null 放行；Restricted = 受限签发（isRestricted()）；Challenge =
/// challenge 分支（challengeToken + mfaType 经 ERR_AUTH_MFA_REQUIRED errorParams 携带）。
pub(all) enum MfaLoginDecision {
  Pass
  Restricted
  Challenge(String, String)
}

///|
/// MFA 开关门（LoginServiceImpl L168：仅在 nop.auth.mfa.enabled=true 时访问
/// challenge store；缺省 false fail-closed）。
pub fn mfa_gate_enabled(
  present : Bool,
  raw : String?,
) -> Bool raise LoginSessError {
  cfg_switch(present, raw, false)
}

///|
/// 扫码/通道声明注册面（ChannelTypeCodes CHANNEL_TYPE_* L27-30 逐字；feishu =
/// 扫码绑定登录先例 TestChannelScanBindLoginE2E；真实 OAuth/网络边界、TOTP/sms/email
/// 发送 = 宿主安全域，README fidelity 表登记）。
pub fn scan_login_channels() -> Array[String] {
  ["feishu", "dingtalk", "wecom", "webhook"]
}

///|
/// 四类路径分类（INV-LS10 声明投影；判定本体 wire pathauth 零重做）。
#derive(Eq, Debug)
pub(all) enum PathClass {
  /// 登录：/r/LoginApi_*（publicPaths 显式公开）
  Login
  /// 健康/指标：/q/health*、/q/metrics*（publicPaths 显式公开）
  Health
  /// 文件上传下载：/f/*（authPaths 命中；/f/download/* 经 feature 门可选 public）
  File
  /// 静态资源：defaultPublic=true 回退（js/css/image 等）
  Static
  /// 其余（authPaths 命中且无 public 声明）
  Other
}

///|
/// 默认路径声明面（beans `auth-service.beans.xml` L268-330 逐行钉定；
/// feature:on/off 门为宿主配置装载面，此处登记声明、不装载）。
pub(all) struct AuthPathDeclarations {
  default_public : Bool
  public_paths : Array[String]
  auth_paths : Array[String]
  service_paths : Array[String]
  login_url : String
  logout_url : String
}

///|
pub fn AuthPathDeclarations::new(
  default_public~ : Bool = true,
  public_paths~ : Array[String] = [],
  auth_paths~ : Array[String] = [],
  service_paths~ : Array[String] = [],
  login_url~ : String = "/index.html#/login",
  logout_url~ : String = "/r/LoginApi__logout",
) -> AuthPathDeclarations {
  {
    default_public,
    public_paths,
    auth_paths,
    service_paths,
    login_url,
    logout_url,
  }
}

///|
/// 上游默认声明（beans L268-330 逐行）。
pub fn default_auth_declarations() -> AuthPathDeclarations {
  AuthPathDeclarations::new(
    default_public=true,
    public_paths=[
      "/r/LoginApi_*", "/q/health*", "/q/metrics*",
      // feature:on="nop.auth.quarkus-dev-public"
       "/q/*",
      // feature:on="nop.auth.download-file-public"
       "/f/download/*",
    ],
    auth_paths=[
      "/graphql*", "/r/*",
      // feature:off="nop.auth.quarkus-dev-public"
       "/q/*", "/p/*", "/f/*", "/jsonrpc", "/px/*",
    ],
    service_paths=["/graphql*", "/r/*", "/p/*", "/f/*", "/jsonrpc", "/px/*"],
    login_url="/index.html#/login",
    logout_url="/r/LoginApi__logout",
  )
}

///|
/// 声明 → pathauth 判定配置（wire WI10 面，零重做）。
pub fn to_filter_config(d : AuthPathDeclarations) -> @pathauth.AuthFilterConfig {
  @pathauth.AuthFilterConfig::new(
    public_paths=d.public_paths,
    login_url=Some(d.login_url),
    auth_paths=d.auth_paths,
    default_public=d.default_public,
  )
}

///|
/// 匿名可达判定（wire `pathauth::is_public_path` 判定序，零重做）。
pub fn is_anonymous_allowed(d : AuthPathDeclarations, path : String) -> Bool {
  @pathauth.is_public_path(to_filter_config(d), path)
}

///|
/// 四类路径声明投影：登录（publicPaths `/r/LoginApi_*`）、健康（`/q/health*`|`/q/metrics*`）、
/// 文件（`/f/*` auth、`/f/download/*` feature 门）、静态（defaultPublic 回退）。
/// 分类按声明面词法前缀投影，判定可达性仍经 `is_anonymous_allowed` wire。
pub fn path_class_of(path : String) -> PathClass {
  if @pathauth.match_simple_pattern(path, "/r/LoginApi_*") {
    return Login
  }
  if @pathauth.match_simple_pattern(path, "/q/health*") ||
    @pathauth.match_simple_pattern(path, "/q/metrics*") {
    return Health
  }
  if @pathauth.match_simple_pattern(path, "/f/*") {
    return File
  }
  // 未命中显式声明的公开路径默认按静态资源声明面（defaultPublic=true 场景）
  Static
}

///|
/// return-user-id 返回形态判定（AbstractLoginService L48 `@cfg:nop.login.return-user-id|true`：
/// 登录返回体携带 userId 与否的声明开关，缺省 true）。
pub fn login_returns_user_id(switches : AuthSwitches) -> Bool {
  switches.return_user_id
}
