// CredentialError suberror face — mirrors the NopCredentialErrors variants
// named by the Closed Adjudication (c), realized in
// nop-credential-service/src/main/java/io/nop/credential/crypto/
// CredentialErrors.java (the error codes live in the service crypto errors
// file upstream). Upstream ErrorCode .param(...) mechanism = host; detail
// args are folded into variant payloads (README degradation table):
//   ERR_CREDENTIAL_UNKNOWN_TYPE            -> EUnknownType(type_name)
//   ERR_CREDENTIAL_NAME_REQUIRED           -> ENameRequired
//   ERR_CREDENTIAL_FIELDS_REQUIRED         -> EFieldsRequired
//   ERR_CREDENTIAL_INVALID_SCOPE           -> EInvalidScope(scope)
//   ERR_CREDENTIAL_RESERVED_FIELD_INPUT    -> EReservedFieldInput(field_names)
//   ERR_CREDENTIAL_OWNER_REQUIRED          -> EOwnerRequired(credential_id)
//   ERR_CREDENTIAL_OWNERSHIP_IMMUTABLE     -> EOwnershipImmutable(credential_id, scope, owner_id)
//   ERR_CREDENTIAL_AUTH_NOT_SYSTEM_SCOPE   -> EAuthNotSystemScope(credential_id, scope, owner_id)
//   ERR_CREDENTIAL_NOT_FOUND               -> ENotFound(credential_id)
//   ERR_CREDENTIAL_DELETED                 -> EDeleted(credential_id)

///|
pub(all) suberror CredentialError {
  EUnknownType(String)
  ENameRequired
  EFieldsRequired
  EInvalidScope(String)
  EReservedFieldInput(Array[String])
  EOwnerRequired(String)
  EOwnershipImmutable(String, String?, String?)
  EAuthNotSystemScope(String, String?, String?)
  ENotFound(String)
  EDeleted(String)
}
