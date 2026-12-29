// WI18 tests (black-box): ownership decision matrix (scope system/user/NULL,
// owner/canSee/writeDenialReason, injected admin roles, CSV parse,
// normalizeEmptyToNull) / type faces (oauth2 detection, reserved field names,
// refresh window) / save validation vectors (typeName fail-closed, name /
// fields required, scope normalize, reserved-field rejection, status
// default, effective scope) / masked field filter / decision rules (grant
// scope rejection, invisible -> NOT_FOUND fail-closed) / error paths.

///|
fn err_name(e : CredentialError) -> String {
  match e {
    EUnknownType(_) => "EUnknownType"
    ENameRequired => "ENameRequired"
    EFieldsRequired => "EFieldsRequired"
    EInvalidScope(_) => "EInvalidScope"
    EReservedFieldInput(_) => "EReservedFieldInput"
    EOwnerRequired(_) => "EOwnerRequired"
    EOwnershipImmutable(_, _, _) => "EOwnershipImmutable"
    EAuthNotSystemScope(_, _, _) => "EAuthNotSystemScope"
    ENotFound(_) => "ENotFound"
    EDeleted(_) => "EDeleted"
  }
}

///|
fn err_kind(f : () -> Unit raise CredentialError) -> String {
  try {
    f()
    "ok"
  } catch {
    e => err_name(e)
  }
}

///|
fn save_err_kind(
  type_name : String?,
  is_known_type : Bool,
  name : String?,
  fields : Map[String, String]?,
  scope : String?,
  owner_id : String?,
  is_oauth2 : Bool,
) -> String {
  try {
    ignore(
      validate_save_credential(
        type_name, is_known_type, name, fields, scope, owner_id, is_oauth2,
      ),
    )
    "ok"
  } catch {
    e => err_name(e)
  }
}

///|
fn vopt(o : String?) -> String {
  match o {
    Some(s) => s
    None => "<null>"
  }
}

///|
/// Ownership matrix: isValidScope closed domain + NULL.
test "is_valid_scope closed domain" {
  assert_true(is_valid_scope(Some("system")))
  assert_true(is_valid_scope(Some("user")))
  assert_false(is_valid_scope(Some("tenant")))
  assert_false(is_valid_scope(Some("")))
  assert_false(is_valid_scope(None))
}

///|
/// isUserScope L43-44: NULL = system (not user); only "user" is user scope.
test "is_user_scope null is system" {
  assert_true(is_user_scope(Some("user")))
  assert_false(is_user_scope(Some("system")))
  assert_false(is_user_scope(None))
  assert_false(is_user_scope(Some("")))
}

///|
/// hasLoginUser L48-49: context present AND userId non-empty.
test "has_login_user" {
  assert_true(has_login_user(Some({ user_id: Some("u1"), roles: [], })))
  assert_false(has_login_user(Some({ user_id: Some(""), roles: [], })))
  assert_false(has_login_user(Some({ user_id: None, roles: [], })))
  assert_false(has_login_user(None))
}

///|
/// adminRoles L69-81 pure projection with injected CSV: split, trim,
/// drop-empty, dedupe keeping first-seen order.
test "parse_admin_roles csv" {
  let roles = parse_admin_roles(Some(" admin, nop-admin , admin,,ops "))
  assert_eq(roles, ["admin", "nop-admin", "ops"])
  assert_eq(parse_admin_roles(None), [])
  assert_eq(parse_admin_roles(Some("")), [])
}

///|
/// isAdmin L58-64 with the injected role set: no context -> false; empty
/// admin set -> false; role intersection -> true.
test "is_admin injected roles" {
  let ctx : UserContext = { user_id: Some("u1"), roles: ["ops"], }
  let admins : Array[String] = ["admin", "nop-admin"]
  assert_false(is_admin(None, admins))
  assert_false(is_admin(Some(ctx), []))
  assert_false(is_admin(Some(ctx), admins))
  assert_true(
    is_admin(Some({ user_id: Some("u1"), roles: ["ops", "admin"], }), admins),
  )
}

///|
/// isOwner L91-92: login + exact owner match; NULL owner never matches.
test "is_owner matrix" {
  let ctx : UserContext = { user_id: Some("u1"), roles: [], }
  assert_true(is_owner(Some(ctx), Some("u1")))
  assert_false(is_owner(Some(ctx), Some("u2")))
  assert_false(is_owner(Some(ctx), None))
  assert_false(is_owner(None, Some("u1")))
  let nologin : UserContext = { user_id: Some(""), roles: [], }
  assert_false(is_owner(Some(nologin), Some("")))
}

///|
/// canSee L94-101: system (and NULL = system) visible to everyone; user
/// scope owner-or-admin only.
test "can_see matrix" {
  let owner : UserContext = { user_id: Some("u1"), roles: [], }
  let other : UserContext = { user_id: Some("u2"), roles: [], }
  let admin : UserContext = { user_id: Some("u2"), roles: ["admin"], }
  let admins : Array[String] = ["admin"]
  assert_true(can_see(Some(other), Some("system"), None, admins))
  assert_true(can_see(Some(other), None, Some("u1"), admins))
  assert_true(can_see(Some(owner), Some("user"), Some("u1"), admins))
  assert_false(can_see(Some(other), Some("user"), Some("u1"), admins))
  assert_true(can_see(Some(admin), Some("user"), Some("u1"), admins))
  assert_false(can_see(None, Some("user"), Some("u1"), admins))
}

///|
/// writeDenialReason L107-121: user scope -> "owner-or-admin" unless owner
/// or admin; system scope -> "admin-required" for a logged-in non-admin;
/// no-login system call allowed (phase-1 internal-call behavior).
test "write_denial_reason matrix" {
  let owner : UserContext = { user_id: Some("u1"), roles: [], }
  let other : UserContext = { user_id: Some("u2"), roles: [], }
  let admin : UserContext = { user_id: Some("u2"), roles: ["admin"], }
  let admins : Array[String] = ["admin"]
  assert_eq(
    write_denial_reason(Some(owner), Some("user"), Some("u1"), admins),
    None,
  )
  assert_eq(
    write_denial_reason(Some(admin), Some("user"), Some("u1"), admins),
    None,
  )
  assert_eq(
    write_denial_reason(Some(other), Some("user"), Some("u1"), admins),
    Some("owner-or-admin"),
  )
  assert_eq(
    write_denial_reason(None, Some("user"), Some("u1"), admins),
    Some("owner-or-admin"),
  )
  assert_eq(
    write_denial_reason(Some(admin), Some("system"), None, admins),
    None,
  )
  assert_eq(
    write_denial_reason(Some(other), Some("system"), None, admins),
    Some("admin-required"),
  )
  assert_eq(write_denial_reason(None, Some("system"), None, admins), None)
  assert_eq(write_denial_reason(None, None, None, admins), None)
}

///|
/// normalizeEmptyToNull L122-124 + adminRolesAsString L131-133.
test "normalize empty and roles string" {
  assert_eq(normalize_empty_to_null(Some("")), None)
  assert_eq(normalize_empty_to_null(None), None)
  assert_eq(normalize_empty_to_null(Some("user")), Some("user"))
  assert_eq(admin_roles_as_string(["admin", "ops"]), "admin,ops")
  assert_eq(admin_roles_as_string([]), "")
}

///|
/// Type face: AUTH_TYPE_* closed domain + isOauth2Type L112.
test "auth type face and oauth2 detection" {
  assert_eq(AUTH_TYPE_NONE, "none")
  assert_eq(AUTH_TYPE_API_KEY, "apiKey")
  assert_eq(AUTH_TYPE_BASIC, "basic")
  assert_eq(AUTH_TYPE_OAUTH2, "oauth2")
  let t = (auth : String?) => {
    name: Some("t"),
    version: None,
    display_name: None,
    auth_type: auth,
    test_url: None,
    test_auth: None,
    oauth2: None,
    fields: [],
  }
  assert_true(t(Some("oauth2")).is_oauth2_type())
  assert_false(t(Some("apiKey")).is_oauth2_type())
  assert_false(t(Some("none")).is_oauth2_type())
  assert_false(t(Some("basic")).is_oauth2_type())
  assert_false(t(Some("other")).is_oauth2_type())
  assert_false(t(None).is_oauth2_type())
}

///|
/// OAUTH_RESERVED_FIELD_NAMES L38-40 closed set, insertion order + member
/// projection.
test "reserved field names closed set" {
  assert_eq(oauth_reserved_field_names(), [
    "accessToken", "refreshToken", "expiresAt", "tokenType", "scope",
  ])
  assert_true(is_oauth_reserved_field_name("refreshToken"))
  assert_false(is_oauth_reserved_field_name("apiKeyField"))
  assert_false(is_oauth_reserved_field_name("scope2"))
}

///|
/// OAuth2Metadata refreshWindowSeconds L134 projection (None = NULL).
test "refresh window seconds projection" {
  let meta : OAuth2Metadata = {
    authorization_endpoint: Some("https://a/auth"),
    token_endpoint: Some("https://a/token"),
    scopes: Some("read write"),
    refresh_window_seconds: Some(300),
  }
  assert_eq(refresh_window_seconds(meta), Some(300))
  let bare : OAuth2Metadata = {
    authorization_endpoint: None,
    token_endpoint: None,
    scopes: None,
    refresh_window_seconds: None,
  }
  assert_eq(refresh_window_seconds(bare), None)
}

///|
/// typeName fail-closed (L195-198): empty AND unknown both fold into
/// EUnknownType, before any other rule.
test "save validation typeName fail-closed" {
  let fields : Map[String, String] = Map::from_array([("k", "v")])
  assert_eq(
    save_err_kind(Some(""), true, Some("n"), Some(fields), None, None, false),
    "EUnknownType",
  )
  assert_eq(
    save_err_kind(None, true, Some("n"), Some(fields), None, None, false),
    "EUnknownType",
  )
  assert_eq(
    save_err_kind(
      Some("yunpian-sms"),
      false,
      Some("n"),
      Some(fields),
      None,
      None,
      false,
    ),
    "EUnknownType",
  )
  assert_eq(
    save_err_kind(
      Some("yunpian-sms"),
      true,
      Some("n"),
      Some(fields),
      None,
      None,
      false,
    ),
    "ok",
  )
}

///|
/// name required (L201-204) + fields required (L206-209), in upstream order
/// after the type gate.
test "save validation name and fields required" {
  let fields : Map[String, String] = Map::from_array([("k", "v")])
  assert_eq(
    save_err_kind(Some("t"), true, Some(""), Some(fields), None, None, false),
    "ENameRequired",
  )
  assert_eq(
    save_err_kind(Some("t"), true, None, Some(fields), None, None, false),
    "ENameRequired",
  )
  assert_eq(
    save_err_kind(Some("t"), true, Some("n"), None, None, None, false),
    "EFieldsRequired",
  )
  assert_eq(
    save_err_kind(
      Some("t"),
      true,
      Some("n"),
      Some(Map::from_array([])),
      None,
      None,
      false,
    ),
    "EFieldsRequired",
  )
}

///|
/// scope normalize + isValidScope (L211-217): "" -> NULL (create default
/// system), invalid value -> EInvalidScope; plan carries the normalized
/// optional scope/owner.
test "save validation scope normalize and invalid" {
  let fields : Map[String, String] = Map::from_array([("k", "v")])
  assert_eq(
    save_err_kind(
      Some("t"),
      true,
      Some("n"),
      Some(fields),
      Some("tenant"),
      None,
      false,
    ),
    "EInvalidScope",
  )
  let plan = validate_save_credential(
    Some("t"),
    true,
    Some("n"),
    Some(fields),
    Some(""),
    Some(""),
    false,
  )
  assert_eq(vopt(plan.scope), "<null>")
  assert_eq(vopt(plan.owner_id), "<null>")
  assert_eq(plan.type_name, "t")
  assert_eq(plan.name, "n")
  assert_eq(effective_scope(plan.scope), "system")
  let plan2 = validate_save_credential(
    Some("t"),
    true,
    Some("n"),
    Some(fields),
    Some("user"),
    Some("u1"),
    false,
  )
  assert_eq(vopt(plan2.scope), "user")
  assert_eq(effective_scope(plan2.scope), "user")
}

///|
/// oauth2 reserved-field-input rejection (L219-230): only oauth2 types gate;
/// offending names listed; non-oauth2 types accept the same names.
test "save validation reserved field input" {
  let fields : Map[String, String] = Map::from_array([
    ("apiKey", "x"),
    ("accessToken", "tok"),
    ("scope", "s"),
  ])
  assert_eq(
    save_err_kind(
      Some("oauth-app"),
      true,
      Some("n"),
      Some(fields),
      None,
      None,
      true,
    ),
    "EReservedFieldInput",
  )
  assert_eq(
    save_err_kind(
      Some("api-key"),
      true,
      Some("n"),
      Some(fields),
      None,
      None,
      false,
    ),
    "ok",
  )
  let clean : Map[String, String] = Map::from_array([
    ("apiKey", "x"),
    ("secret", "y"),
  ])
  let plan = validate_save_credential(
    Some("oauth-app"),
    true,
    Some("n"),
    Some(clean),
    None,
    None,
    true,
  )
  assert_eq(plan.status, "enabled")
}

///|
/// Status default L333-334: empty/NULL -> "enabled"; existing preserved.
test "status default enabled" {
  assert_eq(effective_status(None), "enabled")
  assert_eq(effective_status(Some("")), "enabled")
  assert_eq(effective_status(Some("disabled")), "disabled")
}

///|
/// Masked field filter (typeList L576 / L155-171): oauth2 type schema
/// excludes reserved names; non-oauth2 passthrough (same array).
test "visible fields mask filter" {
  let f = (name : String) => {
    name,
    label: None,
    field_type: None,
    sensitive: false,
    default_value: None,
    required: false,
  }
  let oauth_type : CredentialType = {
    name: Some("oauth-app"),
    version: None,
    display_name: None,
    auth_type: Some("oauth2"),
    test_url: None,
    test_auth: None,
    oauth2: None,
    fields: [f("apiKey"), f("accessToken"), f("clientSecret"), f("scope")],
  }
  let visible : Array[CredentialField] = visible_fields(oauth_type)
  assert_eq(visible.length(), 2)
  assert_eq(visible[0].name, "apiKey")
  assert_eq(visible[1].name, "clientSecret")
  let plain : CredentialType = {
    name: Some("api-key"),
    version: None,
    display_name: None,
    auth_type: Some("apiKey"),
    test_url: None,
    test_auth: None,
    oauth2: None,
    fields: [f("accessToken")],
  }
  assert_eq(visible_fields(plain), plain.fields)
}

///|
/// Decision rule (NopCredentialAuthBizModel L183-187): missing -> ENotFound;
/// delFlag != 0 -> EDeleted; user scope -> EAuthNotSystemScope; system/NULL
/// scope grantable.
test "grant scope decision rule" {
  assert_eq(
    err_kind(() => check_grantable(false, "c1", None, Some("system"))),
    "ENotFound",
  )
  assert_eq(
    err_kind(() => check_grantable(true, "c1", Some(1), Some("system"))),
    "EDeleted",
  )
  assert_eq(
    err_kind(() => check_grantable(true, "c1", Some(0), Some("user"))),
    "EAuthNotSystemScope",
  )
  assert_eq(err_kind(() => check_grantable(true, "c1", Some(0), None)), "ok")
  assert_eq(
    err_kind(() => check_grantable(true, "c1", None, Some("system"))),
    "ok",
  )
}

///|
/// Decision rule (NopCredentialBizModel L518+): invisible OR missing is
/// normalized to ENotFound (fail-closed existence oracle guard) — a
/// user-scope row hidden from a non-owner non-admin caller reports
/// NOT_FOUND, not a visibility-specific error.
test "single access invisible fail-closed not_found" {
  let admins : Array[String] = ["admin"]
  let other : UserContext = { user_id: Some("u2"), roles: [], }
  assert_eq(
    err_kind(() => {
      check_single_access_visible(
        false,
        "c1",
        Some("system"),
        None,
        Some(other),
        admins,
      )
    }),
    "ENotFound",
  )
  assert_eq(
    err_kind(() => {
      check_single_access_visible(
        true,
        "c1",
        Some("user"),
        Some("u1"),
        Some(other),
        admins,
      )
    }),
    "ENotFound",
  )
  assert_eq(
    err_kind(() => {
      check_single_access_visible(
        true,
        "c1",
        Some("system"),
        None,
        Some(other),
        admins,
      )
    }),
    "ok",
  )
  let owner : UserContext = { user_id: Some("u1"), roles: [], }
  assert_eq(
    err_kind(() => {
      check_single_access_visible(
        true,
        "c1",
        Some("user"),
        Some("u1"),
        Some(owner),
        admins,
      )
    }),
    "ok",
  )
  let admin : UserContext = { user_id: Some("u9"), roles: ["admin"], }
  assert_eq(
    err_kind(() => {
      check_single_access_visible(
        true,
        "c1",
        Some("user"),
        Some("u1"),
        Some(admin),
        admins,
      )
    }),
    "ok",
  )
}

///|
/// Error paths: variant payload projection (EUnknownType carries the type
/// name; EInvalidScope the scope; ENotFound the credential id;
/// EReservedFieldInput the offending names; EAuthNotSystemScope the id).
test "error payloads" {
  try {
    ignore(
      validate_save_credential(
        Some("bad-type"),
        false,
        Some("n"),
        Some(Map::from_array([("k", "v")])),
        None,
        None,
        false,
      ),
    )
    assert_true(false)
  } catch {
    EUnknownType(tn) => assert_eq(tn, "bad-type")
    _ => assert_true(false)
  }
  try {
    check_grantable(true, "c9", Some(0), Some("user"))
    assert_true(false)
  } catch {
    EAuthNotSystemScope(id, scope, _) => {
      assert_eq(id, "c9")
      assert_eq(vopt(scope), "user")
    }
    _ => assert_true(false)
  }
  try {
    check_single_access_visible(
      true,
      "c7",
      Some("user"),
      Some("u1"),
      Some({ user_id: Some("u2"), roles: [], }),
      ["admin"],
    )
    assert_true(false)
  } catch {
    ENotFound(id) => assert_eq(id, "c7")
    _ => assert_true(false)
  }
}

///|
/// Record faces round-trip: 15-field NopCredential + auth/usage/oauth-state
/// field faces + api POJO faces (CredentialData get_field, MaskedCredential,
/// TestResult).
test "record field faces and api pojos" {
  let rec : NopCredential = {
    credential_id: "c1",
    name: "n1",
    type_name: "t1",
    data: Some("cv1:k1:v1:AA=="),
    status: Some("enabled"),
    del_flag: Some(0),
    usage_scope: Some("global"),
    last_used_at: Some(1000L),
    expire_at: None,
    test_result: None,
    version: Some(1),
    create_time: Some(1L),
    created_by: Some("u1"),
    update_time: Some(2L),
    updated_by: Some("u1"),
  }
  assert_eq(rec.credential_id, "c1")
  assert_eq(rec.version.unwrap(), 1)
  assert_eq(PROP_ID_CREDENTIAL_ID, 1)
  assert_eq(PROP_ID_USAGE_SCOPE, 7)
  assert_eq(PROP_ID_TEST_RESULT, 10)
  assert_eq(PROP_ID_VERSION, 11)
  assert_eq(PROP_ID_UPDATED_BY, 15)
  let auth : NopCredentialAuth = {
    auth_id: "a1",
    credential_id: "c1",
    role_id: "r1",
    create_time: None,
    created_by: None,
  }
  assert_eq(auth.auth_id, "a1")
  let usage : NopCredentialUsage = {
    usage_id: "u1",
    credential_id: "c1",
    consumer_ref: "sms-channel",
    create_time: None,
  }
  assert_eq(usage.consumer_ref, "sms-channel")
  let st : NopCredentialOauthState = {
    state: "s1",
    credential_id: "c1",
    user_id: "u1",
    expire_at: Some(9L),
    consumed: Some(false),
    create_time: None,
    created_by: None,
  }
  assert_eq(st.state, "s1")
  let data = CredentialData::make(Map::from_array([("apiKey", "k")]))
  assert_eq(data.get_field("apiKey").unwrap(), "k")
  assert_eq(data.get_field("nope"), None)
  let data2 : CredentialData = {
    type_name: Some("t1"),
    fields: Map::from_array([]),
  }
  assert_eq(vopt(data2.type_name), "t1")
  let masked : MaskedCredential = {
    fields: Map::from_array([("apiKey", "****")]),
  }
  assert_eq(masked.fields.get("apiKey").unwrap(), "****")
  let tr : TestResult = {
    success: false,
    message: "not implemented",
    tested_at: None,
  }
  assert_false(tr.success)
  assert_eq(tr.message, "not implemented")
}

///|
/// WI5 DELTA（闭裁决 (b) 切片，对 NopCredentialAuth 授权判定面）：grant
/// 守卫链序钉死——缺行优先于已删（不泄露行存在性/delFlag 面），已删
/// 优先于 user-scope；NULL delFlag = 非删除态不触发 EDeleted。
test "authz decision face: grant guard precedence missing-row > deleted > user-scope (WI5 DELTA)" {
  // 缺行 + 已删 + user scope：缺行门最先（存在性 oracle 防护）
  assert_eq(
    err_kind(() => check_grantable(false, "c1", Some(1), Some("user"))),
    "ENotFound",
  )
  // 已删 + user scope：已删门先于 scope 门（fail-closed 链序）
  assert_eq(
    err_kind(() => check_grantable(true, "c1", Some(1), Some("user"))),
    "EDeleted",
  )
  // NULL delFlag（NULL 行非删除态）不触发 EDeleted → user-scope 门命中
  assert_eq(
    err_kind(() => check_grantable(true, "c1", None, Some("user"))),
    "EAuthNotSystemScope",
  )
  // system scope（NULL scope = system 语义）+ 未删 → 放行
  assert_eq(err_kind(() => check_grantable(true, "c1", Some(0), None)), "ok")
}

///|
/// WI5 DELTA（闭裁决 (b)/(e) 切片，对 NopCredentialAuth 授权判定面）：
/// 单条访问无登录态 fail-closed 投影——无登录上下文在 user scope 不可见
/// （归一 ENotFound）、system/NULL scope 全员可读。OAuth 流程全量
/// （OAuthFlowService/OAuthTokenClient）= 宿主边界声明行，不落测试。
test "authz decision face: no-login context fail-closed on user scope, system scope readable (WI5 DELTA)" {
  let no_login : UserContext? = None
  let admins : Array[String] = ["admin"]
  // 无登录态 + user scope → ENotFound（存在也看不见）
  assert_eq(
    err_kind(() => {
      check_single_access_visible(
        true,
        "c1",
        Some("user"),
        Some("u1"),
        no_login,
        admins,
      )
    }),
    "ENotFound",
  )
  // 无登录态 + system scope / NULL scope（= system）→ 可见
  assert_eq(
    err_kind(() => {
      check_single_access_visible(
        true,
        "c1",
        Some("system"),
        None,
        no_login,
        admins,
      )
    }),
    "ok",
  )
  assert_eq(
    err_kind(() => {
      check_single_access_visible(true, "c1", None, None, no_login, admins)
    }),
    "ok",
  )
  // user_id 为空的登录态同样 fail-closed（hasLoginUser 投影）
  let empty_login : UserContext = { user_id: Some(""), roles: [], }
  assert_eq(
    err_kind(() => {
      check_single_access_visible(
        true,
        "c1",
        Some("user"),
        Some("u1"),
        Some(empty_login),
        admins,
      )
    }),
    "ENotFound",
  )
}
