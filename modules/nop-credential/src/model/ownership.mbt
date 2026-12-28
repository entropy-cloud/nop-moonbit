// CredentialOwnership pure decision face (Closed Adjudication (b)) — upstream
// nop-credential-service/src/main/java/io/nop/credential/service/
// CredentialOwnership.java (134L), line-cited. Every function is pure given
// the injected user-context parameter (upstream IUserContext = interface
// parameter; here the struct UserContext with user_id + roles) and the
// injected admin-role set (upstream adminRoles() L54-58 reads
// CredentialConfigs CFG_CREDENTIAL_ADMIN_ROLES CSV = host config; the CSV is
// a parameter here, parsed by parse_admin_roles with the upstream split ->
// trim -> drop-empty -> dedupe semantics L69-81).

///|
/// Upstream SCOPE_SYSTEM (L27).
pub const SCOPE_SYSTEM : String = "system"

///|
/// Upstream SCOPE_USER (L28).
pub const SCOPE_USER : String = "user"

///|
/// Injected user-context parameter (upstream IUserContext = injected
/// interface param). user_id None/empty = no login; roles = the caller's
/// role set, checked against the injected admin-role set.
pub(all) struct UserContext {
  user_id : String?
  roles : Array[String]
}

///|
/// isValidScope L36-38: scope in the closed {system, user} domain; NULL (and
/// any other value) is not a valid scope.
pub fn is_valid_scope(scope : String?) -> Bool {
  match scope {
    Some(s) => s == SCOPE_SYSTEM || s == SCOPE_USER
    None => false
  }
}

///|
/// isUserScope L43-44: user-scope check only — a NULL scope is NOT user
/// scope (NULL = system by the W11 semantics ruling, so is_user_scope(None)
/// == false).
pub fn is_user_scope(scope : String?) -> Bool {
  match scope {
    Some(s) => s == SCOPE_USER
    None => false
  }
}

///|
/// hasLoginUser L48-49: user context present AND userId non-empty.
pub fn has_login_user(ctx : UserContext?) -> Bool {
  match ctx {
    Some(c) =>
      match c.user_id {
        Some(id) => id != ""
        None => false
      }
    None => false
  }
}

///|
/// adminRoles() L69-81 pure projection with the CSV injected: split on ",",
/// trim each segment, drop empties, dedupe keeping first-seen order.
pub fn parse_admin_roles(csv : String?) -> Array[String] {
  let roles : Array[String] = []
  match csv {
    Some(text) =>
      for seg in text.split(",") {
        let trimmed = seg.trim().to_owned()
        if trimmed != "" && !roles.contains(trimmed) {
          roles.push(trimmed)
        }
      }
    None => ()
  }
  roles
}

///|
/// isAdmin L58-64 with the role set injected: no user context -> false;
/// empty admin-role set -> false; else context roles intersect admin roles
/// (upstream IUserContext.isUserInAnyRole(roles)).
pub fn is_admin(ctx : UserContext?, admin_roles : Array[String]) -> Bool {
  match ctx {
    Some(c) =>
      if admin_roles.is_empty() {
        false
      } else {
        for r in c.roles {
          if admin_roles.contains(r) {
            return true
          }
        }
        false
      }
    None => false
  }
}

///|
/// isOwner L91-92: valid login AND userId equals the row owner. A NULL
/// owner_id never matches (upstream String.equals(null) = false).
pub fn is_owner(ctx : UserContext?, owner_id : String?) -> Bool {
  match ctx {
    Some(c) =>
      match c.user_id {
        Some(uid) =>
          match owner_id {
            Some(oid) => has_login_user(ctx) && uid == oid
            None => false
          }
        None => false
      }
    None => false
  }
}

///|
/// canSee L94-101 row-level read visibility: system scope (incl. NULL =
/// system) visible to everyone; user scope visible to owner or admin.
pub fn can_see(
  ctx : UserContext?,
  scope : String?,
  owner_id : String?,
  admin_roles : Array[String],
) -> Bool {
  if !is_user_scope(scope) {
    return true
  }
  is_owner(ctx, owner_id) || is_admin(ctx, admin_roles)
}

///|
/// writeDenialReason L107-121: returns the denial reason; None = allowed.
/// user scope: owner-or-admin allowed, else "owner-or-admin"; system scope:
/// no-login (internal call, phase-1 behavior) or admin allowed, else
/// "admin-required".
pub fn write_denial_reason(
  ctx : UserContext?,
  scope : String?,
  owner_id : String?,
  admin_roles : Array[String],
) -> String? {
  if is_user_scope(scope) {
    if is_admin(ctx, admin_roles) || is_owner(ctx, owner_id) {
      return None
    }
    return Some("owner-or-admin")
  }
  if !has_login_user(ctx) || is_admin(ctx, admin_roles) {
    return None
  }
  Some("admin-required")
}

///|
/// normalizeEmptyToNull L122-124: empty string (incl. NULL) -> None; used for
/// the saveCredential scope/ownerId optional-input semantics.
pub fn normalize_empty_to_null(value : String?) -> String? {
  match value {
    Some(v) => if v == "" { None } else { Some(v) }
    None => None
  }
}

///|
/// adminRolesAsString L131-133: join with "," (error param face).
pub fn admin_roles_as_string(roles : Array[String]) -> String {
  let mut acc = ""
  let mut first = true
  for r in roles {
    if first {
      acc = r
      first = false
    } else {
      acc = acc + "," + r
    }
  }
  acc
}
