/// loginsess 契约测试族（注入闭包先例形：TokenFace/claims/开关表全显式注入，
/// 零宿主依赖）——INV-LS1 常量面 / LS2 AuthToken 七面 / LS3 toAuthToken / LS4
/// parse 决策链（含 legacy 宽限）/ LS5 genToken claims 装配 / LS6 开关 precedence /
/// LS7 service-public fail-closed / LS8 密码策略判定序 / LS9 MFA 三分支+门+通道 /
/// LS10 四类路径声明投影 wire pathauth。

///|
fn catch_ls(f : () -> Unit raise LoginSessError) -> LoginSessError? {
  let captured : Array[LoginSessError] = []
  try f() catch {
    e => captured.push(e)
  } noraise {
    _ => ()
  }
  match captured {
    [] => None
    [e, ..] => Some(e)
  }
}

///|
fn claims(
  sid~ : String = "sess-1",
  subject~ : String = "u1",
  iat~ : Int64? = Some(1000L),
  exp~ : Int64 = 61000L,
  values~ : Map[String, @vae.Value] = Map([]),
) -> JwtClaims {
  JwtClaims::new(
    issuer=Some("nop"),
    audience=Some("nop"),
    subject~,
    issued_at_ms=iat,
    expires_at_ms=exp,
    session_id=sid,
    values~,
  )
}

///|

///|
test "INV-LS1：令牌用途/claims 键/KID 常量逐字 + 用途→KID 分派" {
  assert_eq(TOKEN_TYPE_ACCESS, "access")
  assert_eq(TOKEN_TYPE_REFRESH, "refresh")
  assert_eq(TOKEN_TYPE_CODE, "code")
  assert_eq(JWT_CLAIMS_USERNAME, "preferred_username")
  assert_eq(JWT_CLAIMS_SID, "sid")
  assert_eq(JWT_CLAIMS_TYPE, "typ")
  assert_eq(JWT_CLAIMS_REALM_ACCESS, "realm_access")
  assert_eq(JWT_CLAIMS_ROLES, "roles")
  assert_eq(kid_for_token_type(TOKEN_TYPE_ACCESS), Some(KID_ACCESS))
  assert_eq(kid_for_token_type(TOKEN_TYPE_REFRESH), Some(KID_REFRESH))
  assert_eq(kid_for_token_type(TOKEN_TYPE_CODE), Some(KID_CODE))
  assert_eq(kid_for_token_type("other"), None)
}

///|
test "INV-LS2：AuthToken 七面 + 空 sessionId fail-loud + is_expired 边界" {
  let t = AuthToken::new(
    "tok",
    "sub",
    "sess-1",
    user_name=Some("u1"),
    expire_at_ms=61000L,
    expire_seconds=60,
    claims=claims(),
  )
  assert_eq(t.token, "tok")
  assert_eq(t.subject, "sub")
  assert_eq(t.session_id, "sess-1")
  assert_eq(t.user_name, Some("u1"))
  assert_eq(t.expire_at_ms, 61000L)
  assert_eq(t.expire_seconds, 60)
  assert_eq(t.is_expired(61000L), false)
  assert_eq(t.is_expired(61001L), true)
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = AuthToken::new("t", "s", "", claims=claims())
    }),
    Some(EEmptySessionId("sessionId")),
  )
}

///|
test "INV-LS3：to_auth_token sid 回退 jti + expire_seconds 折算 + preferred_username" {
  let t = to_auth_token(
    "tok",
    claims(sid="sess-9", values={ "preferred_username": VStr("alice") }),
  )
  assert_eq(t.session_id, "sess-9")
  assert_eq(t.user_name, Some("alice"))
  assert_eq(t.expire_seconds, 60)
  // sid claim 缺失 → 回退 jti
  let t2 = to_auth_token("tok", claims(sid="jti-1"))
  assert_eq(t2.session_id, "jti-1")
  assert_eq(t2.user_name, None)
  // iat 缺失 fail-closed（上游 NPE 面 → 显式错误）
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = to_auth_token("tok", claims(iat=None))
    }),
    Some(EInvalidToken("missing issueTime")),
  )
}

///|
fn face(claims : JwtClaims, kid~ : String? = Some("access")) -> TokenFace {
  TokenFace::new(kid~, key_resolved=true, signature_verified=true, claims~)
}

///|
test "INV-LS4：parse 决策链——验签失败/过期/KID 密钥未命中 fail-closed" {
  let now = 2000L
  let ok = parse_token_face(
    face(claims()),
    expected_issuer=Some("nop"),
    expected_audience=Some("nop"),
    expected_type=Some("access"),
    now_ms=now,
  )
  assert_eq(ok.session_id, "sess-1")
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = parse_token_face(
        TokenFace::new(
          kid=Some("access"),
          key_resolved=true,
          signature_verified=false,
          claims=claims(),
        ),
        now_ms=now,
      )
    }),
    Some(EInvalidToken("signature verify failed")),
  )
  // KID 命中但密钥表未命中 → EInvalidToken
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = parse_token_face(
        TokenFace::new(
          kid=Some("access"),
          key_resolved=false,
          signature_verified=true,
          claims=claims(),
        ),
        now_ms=now,
      )
    }),
    Some(EInvalidToken("kid not resolved")),
  )
  // 过期（exp=61000 < now）→ NopExpiredJwtException 同位 EExpiredJwt
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = parse_token_face(face(claims()), now_ms=61001L)
    }),
    Some(EExpiredJwt("token expired")),
  )
}

///|
test "INV-LS4：legacy 宽限门——窗口内过且跳过 iss/aud/typ 校验、越窗/grace<=0 拒" {
  let now = 30000L
  // 无 KID + legacy key + 窗口内：即使 expected issuer/typ 不匹配也放行（L157 语义）
  let t = parse_token_face(
    face(claims(), kid=None),
    expected_issuer=Some("other"),
    expected_type=Some("refresh"),
    legacy_key_present=true,
    legacy_grace_seconds=60L,
    now_ms=now,
  )
  assert_eq(t.session_id, "sess-1")
  // age > grace*1000 → 拒
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = parse_token_face(
        face(claims(), kid=None),
        legacy_key_present=true,
        legacy_grace_seconds=5L,
        now_ms=now,
      )
    }),
    Some(EInvalidToken("legacy token out of grace window")),
  )
  // legacy key 未提供 / grace<=0 → 拒
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = parse_token_face(face(claims(), kid=None), now_ms=now)
    }),
    Some(EInvalidToken("legacy key not accepted")),
  )
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = parse_token_face(
        face(claims(), kid=None),
        legacy_key_present=true,
        legacy_grace_seconds=0L,
        now_ms=now,
      )
    }),
    Some(EInvalidToken("legacy key not accepted")),
  )
  // legacy 且 iat 缺失 → 拒
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = parse_token_face(
        face(claims(iat=None), kid=None),
        legacy_key_present=true,
        legacy_grace_seconds=60L,
        now_ms=now,
      )
    }),
    Some(EInvalidToken("missing issueTime")),
  )
}

///|
test "INV-LS4：非 legacy issuer/audience/typ 逐项 fail-closed 错误变体" {
  let now = 2000L
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = parse_token_face(
        face(claims()),
        expected_issuer=Some("other"),
        now_ms=now,
      )
    }),
    Some(EInvalidIssuer("issuer mismatch")),
  )
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = parse_token_face(
        face(claims()),
        expected_audience=Some("other"),
        now_ms=now,
      )
    }),
    Some(EInvalidAudience("audience mismatch")),
  )
  let typed = claims(values={ "typ": @vae.VStr("refresh") })
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = parse_token_face(
        face(typed),
        expected_type=Some("access"),
        now_ms=now,
      )
    }),
    Some(EWrongTokenType("token type mismatch")),
  )
  // expected 为 None 不校验（上游 null 跳过语义）
  let t = parse_token_face(face(typed), now_ms=now)
  assert_eq(t.expire_seconds, 60)
}

///|
test "INV-LS5：gen_token_claims 装配形状 + 条件挂载 + 空 sessionId 拒" {
  let c = gen_token_claims(
    "u1",
    "sess-1",
    60,
    user_name=Some("alice"),
    audience=Some("nop"),
    typ=Some("access"),
    now_ms=1000L,
  )
  assert_eq(c.issuer, Some("nop"))
  assert_eq(c.subject, "u1")
  assert_eq(c.issued_at_ms, Some(1000L))
  assert_eq(c.expires_at_ms, 61000L)
  assert_eq(c.session_id, "sess-1")
  assert_eq(c.values.get("preferred_username"), Some(@vae.VStr("alice")))
  assert_eq(c.values.get("typ"), Some(@vae.VStr("access")))
  // audience/typ 缺省不挂载
  let c2 = gen_token_claims("u1", "sess-2", 30, now_ms=1000L)
  assert_eq(c2.audience, None)
  assert_eq(c2.values.contains("typ"), false)
  assert_eq(gen_token_kid("refresh"), Some("refresh"))
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = gen_token_claims("u1", "", 30, now_ms=1000L)
    }),
    Some(EEmptySessionId("sessionId")),
  )
}

///|
test "INV-LS6：开关 precedence——缺省 fail-closed、显式覆盖优先、非法字面量拒" {
  // 全缺省：service-public false / secure-cookie true / 其余 false / return-user-id true
  let s = auth_switches()
  assert_eq(s.service_public, false)
  assert_eq(s.site_map_support_debug, false)
  assert_eq(s.use_secure_cookie, true)
  assert_eq(s.trust_forwarded_tenant, false)
  assert_eq(s.use_user_id_for_audit_fields, false)
  assert_eq(s.return_user_id, true)
  // 显式覆盖优先于 @cfg 缺省
  let s2 = auth_switches(
    explicit=Map::from_array([(CFG_SERVICE_PUBLIC, true)]),
    cfg=Map::from_array([(CFG_RETURN_USER_ID, "false")]),
  )
  assert_eq(s2.service_public, true)
  assert_eq(s2.return_user_id, false)
  // cfg 字面量逐字（false 显式关闭 secure-cookie = 开发逃生通道）
  let s3 = auth_switches(
    cfg=Map::from_array([("nop.auth.use-secure-cookie", "false")]),
  )
  assert_eq(s3.use_secure_cookie, false)
  // 非法布尔字面量 fail-closed
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = auth_switches(cfg=Map::from_array([(CFG_SERVICE_PUBLIC, "yes")]))
    }),
    Some(EBadSwitchValue("yes")),
  )
}

///|
test "INV-LS7：service 路径 × servicePublic fail-closed（缺省不放行）" {
  let paths = ["/graphql*", "/r/*", "/p/*", "/f/*", "/jsonrpc", "/px/*"]
  assert_eq(is_service_path(paths, "/r/NopAuthUser__get"), true)
  assert_eq(is_service_path(paths, "/index.html"), false)
  // 缺省 false：service 路径也不匿名放行
  assert_eq(
    service_anonymous_allowed(paths, "/r/NopAuthUser__get", false),
    false,
  )
  // 显式 true：service 路径匿名放行；非 service 路径仍不放行
  assert_eq(service_anonymous_allowed(paths, "/r/NopAuthUser__get", true), true)
  assert_eq(service_anonymous_allowed(paths, "/index.html", true), false)
}

///|
test "INV-LS8：密码策略判定序（minLength→计数门→notUserName 逐门 fail-loud）" {
  let p = PasswordPolicy::new(
    min_length=6,
    upper_case_count=1,
    lower_case_count=1,
    special_char_count=1,
    digit_count=1,
    not_user_name=true,
  )
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      check_allowed_password(p, "u1", "Ab1")
    }),
    Some(EPasswordTooShort(6, 3)),
  )
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      check_allowed_password(p, "u1", "abcde1!x")
    }),
    Some(EPasswordTooFew(1)),
  )
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      check_allowed_password(p, "u1", "ABCDEF1!")
    }),
    Some(EPasswordTooFew(1)),
  )
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      check_allowed_password(p, "u1", "Abcdef1x")
    }),
    Some(EPasswordTooFew(1)),
  )
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      check_allowed_password(p, "u1", "Abcdef!x")
    }),
    Some(EPasswordTooFew(1)),
  )
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      check_allowed_password(p, "Abcdef1!", "Abcdef1!")
    }),
    Some(EPasswordSameAsUserName),
  )
  check_allowed_password(p, "u1", "Abcdef1!x")
  // 计数门仅 >0 启用（上游 >0 条件同构）
  let lax = PasswordPolicy::new(min_length=4)
  check_allowed_password(lax, "u1", "abcd")
}

///|
test "INV-LS8：编码器 kind 注册表封闭三值 + 名称单射" {
  let reg = encoder_kind_registry()
  assert_eq(reg.length(), 3)
  assert_eq(encoder_kind_name(reg[0]), "bcrypt")
  assert_eq(encoder_kind_name(reg[1]), "sha256")
  assert_eq(encoder_kind_name(reg[2]), "composite")
}

///|
test "INV-LS9：MFA 三分支闭集 + mfa 门缺省 false + 通道声明面" {
  let pass : MfaLoginDecision = Pass
  let restricted : MfaLoginDecision = Restricted
  let challenge : MfaLoginDecision = Challenge("ct-1", "totp")
  match pass {
    Pass => assert_eq(true, true)
    _ => fail("Pass 分支应命中（上游 null 放行）")
  }
  match restricted {
    Restricted => assert_eq(true, true)
    _ => fail("Restricted 分支应命中（受限签发）")
  }
  match challenge {
    Challenge(token, mfa_type) => {
      assert_eq(token, "ct-1")
      assert_eq(mfa_type, "totp")
    }
    _ => fail("Challenge 分支应命中（challengeToken+mfaType）")
  }
  // nop.auth.mfa.enabled 缺省 false（LoginServiceImpl L168 fail-closed）
  assert_eq(mfa_gate_enabled(false, None), false)
  assert_eq(mfa_gate_enabled(true, Some("true")), true)
  assert_eq(mfa_gate_enabled(true, Some("false")), false)
  assert_eq(
    catch_ls(fn() raise LoginSessError {
      let _ = mfa_gate_enabled(true, Some("on"))
    }),
    Some(EBadSwitchValue("on")),
  )
  // 通道声明面：封闭四值注册，feishu = 扫码绑定登录先例
  let channels = scan_login_channels()
  assert_eq(channels.length(), 4)
  assert_eq(channels[0], "feishu")
}

///|
test "INV-LS10：默认路径声明逐项 + 四类分类 + wire pathauth 判定序（零重做）" {
  let d = default_auth_declarations()
  // beans L268-330 逐行钉定
  assert_eq(d.default_public, true)
  assert_eq(d.login_url, "/index.html#/login")
  assert_eq(d.logout_url, "/r/LoginApi__logout")
  assert_eq(d.public_paths.contains("/r/LoginApi_*"), true)
  assert_eq(d.public_paths.contains("/q/health*"), true)
  assert_eq(d.public_paths.contains("/q/metrics*"), true)
  assert_eq(d.public_paths.contains("/f/download/*"), true)
  assert_eq(d.auth_paths.contains("/graphql*"), true)
  assert_eq(d.auth_paths.contains("/r/*"), true)
  assert_eq(d.auth_paths.contains("/f/*"), true)
  assert_eq(d.service_paths.contains("/jsonrpc"), true)
  // 四类分类投影
  assert_eq(path_class_of("/r/LoginApi__login"), Login)
  assert_eq(path_class_of("/q/health"), Health)
  assert_eq(path_class_of("/q/metrics"), Health)
  assert_eq(path_class_of("/f/upload"), File)
  assert_eq(path_class_of("/js/app.js"), Static)
  // wire pathauth 判定序：登录/健康公开（publicPaths），文件 auth（authPaths 优先），
  // 静态经 defaultPublic 回退
  assert_eq(is_anonymous_allowed(d, "/r/LoginApi__login"), true)
  assert_eq(is_anonymous_allowed(d, "/q/health"), true)
  assert_eq(is_anonymous_allowed(d, "/f/upload"), false)
  assert_eq(is_anonymous_allowed(d, "/js/app.js"), true)
  assert_eq(is_anonymous_allowed(d, "/graphql"), false)
  // loginUrl 声明公开（pathauth ?query 剥离精确相等面）
  assert_eq(is_anonymous_allowed(d, "/index.html"), true)
}
