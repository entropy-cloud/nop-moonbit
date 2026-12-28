// Pure saveCredential validation face (Closed Adjudication (c)) — upstream
// nop-credential-service/.../service/entity/NopCredentialBizModel.java
// L190-215 input rules, status default "enabled" L333-334, plus the
// portable decision rules: grant scope!=system rejection
// (NopCredentialAuthBizModel L183-187 requireGrantableCredential, including
// the delFlag deleted guard and the missing-row guard) and the single-access
// invisible -> NOT_FOUND fail-closed rule (NopCredentialBizModel L518+
// requireVisibleForSingleAccess). Registry lookup, dao writes, cipher,
// ownership immutability comparison against the stored row = host; the
// caller injects the registry facts (type known / oauth2 flag).

///|
/// Validated save input projection: the normalized scope ("" -> None; create
/// default = system, applied by effective_scope), the normalized owner_id
/// and the default status ("enabled" when empty, L333-334).
pub(all) struct SavePlan {
  type_name : String
  name : String
  scope : String?
  owner_id : String?
  status : String
}

///|
/// saveCredential input rules L190-215, in upstream order:
///   1. typeName empty -> EUnknownType (fail-closed, L195-198; the registry
///      miss also folds into EUnknownType — caller passes is_known_type)
///   2. name empty -> ENameRequired (L201-204)
///   3. fields null/empty -> EFieldsRequired (L206-209)
///   4. scope/ownerId normalizeEmptyToNull; scope non-null and invalid ->
///      EInvalidScope (L211-217 normalize + isValidScope L213-215)
///   5. oauth2 type with any reserved field name in the input ->
///      EReservedFieldInput with the offending names (L219-230); non-oauth2
///      types accept reserved names without rejection (upstream gate is
///      type.isOauth2Type() only)
pub fn validate_save_credential(
  type_name : String?,
  is_known_type : Bool,
  name : String?,
  fields : Map[String, String]?,
  scope : String?,
  owner_id : String?,
  is_oauth2 : Bool,
) -> SavePlan raise CredentialError {
  // fail-closed: type must be known (empty name or registry miss)
  let tn = normalize_empty_to_null(type_name)
  if tn is None || !is_known_type {
    raise EUnknownType(tn.unwrap_or(""))
  }
  if normalize_empty_to_null(name) is None {
    raise ENameRequired
  }
  let non_empty_fields = match fields {
    Some(m) => m.length() > 0
    None => false
  }
  if !non_empty_fields {
    raise EFieldsRequired
  }
  let normalized_scope = normalize_empty_to_null(scope)
  if normalized_scope is Some(s) && !is_valid_scope(Some(s)) {
    raise EInvalidScope(s)
  }
  let normalized_owner = normalize_empty_to_null(owner_id)
  if is_oauth2 {
    let reserved_used : Array[String] = []
    match fields {
      Some(m) =>
        for kv in m {
          if is_oauth_reserved_field_name(kv.0) && !reserved_used.contains(kv.0) {
            reserved_used.push(kv.0)
          }
        }
      None => ()
    }
    if reserved_used.length() > 0 {
      raise EReservedFieldInput(reserved_used)
    }
  }
  {
    type_name: tn.unwrap(),
    name: name.unwrap(),
    scope: normalized_scope,
    owner_id: normalized_owner,
    status: effective_status(None),
  }
}

///|
/// Status default L333-334: empty/NULL status -> "enabled" (existing value
/// preserved on update).
pub fn effective_status(status : String?) -> String {
  match normalize_empty_to_null(status) {
    Some(s) => s
    None => "enabled"
  }
}

///|
/// Scope input projection for the create path: NULL scope -> system
/// (upstream L238-239 effectiveScope = scope == null ? SCOPE_SYSTEM : scope).
pub fn effective_scope(scope : String?) -> String {
  match scope {
    Some(s) => s
    None => SCOPE_SYSTEM
  }
}

///|
/// Grant decision rule (NopCredentialAuthBizModel L183-187
/// requireGrantableCredential pure core): missing row -> ENotFound;
/// delFlag != 0 -> EDeleted (fail-closed); user-scope credential ->
/// EAuthNotSystemScope (grants bind roles and are only meaningful for
/// system-level credentials). The dao lookup itself = host; the caller
/// injects existence, delFlag and scope.
pub fn check_grantable(
  exists : Bool,
  credential_id : String,
  del_flag : Int32?,
  scope : String?,
) -> Unit raise CredentialError {
  if !exists {
    raise ENotFound(credential_id)
  }
  if del_flag is Some(f) && f != 0 {
    raise EDeleted(credential_id)
  }
  if is_user_scope(scope) {
    raise EAuthNotSystemScope(credential_id, scope, None)
  }
}

///|
/// Single-access visibility rule (NopCredentialBizModel L518+
/// requireVisibleForSingleAccess): a credential that does not exist OR is
/// not visible to the caller is normalized to ENotFound — fail-closed,
/// never a visibility-specific error (existence oracle guard). Pure given
/// the injected user context, row scope/owner and admin-role set.
pub fn check_single_access_visible(
  exists : Bool,
  credential_id : String,
  scope : String?,
  owner_id : String?,
  ctx : UserContext?,
  admin_roles : Array[String],
) -> Unit raise CredentialError {
  if !exists || !can_see(ctx, scope, owner_id, admin_roles) {
    raise ENotFound(credential_id)
  }
}
