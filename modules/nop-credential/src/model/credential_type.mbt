// CredentialType type face (Closed Adjudication (b)) — upstream
// nop-credential-api/src/main/java/io/nop/credential/api/registry/
// CredentialType.java (242L): AUTH_TYPE_* L29-32 closed domain,
// OAUTH_RESERVED_FIELD_NAMES L38-40 closed set, isOauth2Type L112,
// OAuth2Metadata refreshWindowSeconds L134, CredentialField POJO L172-241.
// XML loading (DefaultCredentialTypeRegistry) = host — the POJO faces are
// portable, loading is not.

///|
/// Upstream AUTH_TYPE_NONE (L29).
pub const AUTH_TYPE_NONE : String = "none"

///|
/// Upstream AUTH_TYPE_API_KEY (L30).
pub const AUTH_TYPE_API_KEY : String = "apiKey"

///|
/// Upstream AUTH_TYPE_BASIC (L31).
pub const AUTH_TYPE_BASIC : String = "basic"

///|
/// Upstream AUTH_TYPE_OAUTH2 (L32).
pub const AUTH_TYPE_OAUTH2 : String = "oauth2"

///|
/// OAUTH_RESERVED_FIELD_NAMES L38-40 closed set, insertion order preserved:
/// accessToken / refreshToken / expiresAt / tokenType / scope. (`pub const`
/// arrays are not supported — zero-arg fn projection, nop-dyn precedent.)
pub fn oauth_reserved_field_names() -> Array[String] {
  ["accessToken", "refreshToken", "expiresAt", "tokenType", "scope"]
}

///|
/// Set membership projection of the reserved-name face.
pub fn is_oauth_reserved_field_name(name : String) -> Bool {
  oauth_reserved_field_names().contains(name)
}

///|
/// OAuth2Metadata L128-167: authorizationEndpoint / tokenEndpoint / scopes /
/// refreshWindowSeconds (Integer -> Int? projection; None = NULL, i.e. no
/// lazy-refresh window configured).
pub(all) struct OAuth2Metadata {
  authorization_endpoint : String?
  token_endpoint : String?
  scopes : String?
  refresh_window_seconds : Int32?
}

///|
/// refreshWindowSeconds L134/160-166 accessor projection.
pub fn refresh_window_seconds(meta : OAuth2Metadata) -> Int32? {
  meta.refresh_window_seconds
}

///|
/// CredentialField L172-241: name / label / type / sensitive / defaultValue /
/// required.
#derive(Eq, Debug)
pub(all) struct CredentialField {
  name : String
  label : String?
  field_type : String?
  sensitive : Bool
  default_value : String?
  required : Bool
}

///|
/// CredentialType POJO face L41-48 + L112: name / version / displayName /
/// authType / testUrl / testAuth / oauth2 (non-null only for authType=oauth2
/// by registry-load guarantee = host) / fields.
pub(all) struct CredentialType {
  name : String?
  version : String?
  display_name : String?
  auth_type : String?
  test_url : String?
  test_auth : String?
  oauth2 : OAuth2Metadata?
  fields : Array[CredentialField]
}

///|
/// isOauth2Type L112-114: authType equals "oauth2".
pub fn CredentialType::is_oauth2_type(self : CredentialType) -> Bool {
  match self.auth_type {
    Some(t) => t == AUTH_TYPE_OAUTH2
    None => false
  }
}

///|
/// typeList masked field filter (NopCredentialBizModel L576, applied in the
/// L155-171 oauth2 copy branch): for oauth2 types the listed field schema
/// excludes the engine-reserved field names; non-oauth2 types pass through
/// unchanged (the projection returns the same array).
pub fn visible_fields(self : CredentialType) -> Array[CredentialField] {
  if !self.is_oauth2_type() {
    return self.fields
  }
  let kept : Array[CredentialField] = []
  for f in self.fields {
    if !is_oauth_reserved_field_name(f.name) {
      kept.push(f)
    }
  }
  kept
}
