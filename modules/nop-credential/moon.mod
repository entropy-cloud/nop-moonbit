// MoonBit module manifest for nop-credential (WI18 nop-engines-formats).
name = "entropy-cloud/nop-credential"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Credential model and ownership-authorization pure-logic core for the nop platform port (WI18 nop-engines-formats): the adjudicated 15-field NopCredential face (credentialId PK / name / typeName / data / status / delFlag / usageScope / lastUsedAt / expireAt / testResult / version / audit x4, PROP_ID 1-15) plus _NopCredentialAuth / _NopCredentialUsage / _NopCredentialOauthState field faces (Closed Adjudication (a)), the CredentialOwnership pure decision face (isValidScope / isUserScope NULL=system / hasLoginUser / isAdmin / isOwner / canSee / writeDenialReason / normalizeEmptyToNull) with the user context and admin-role set injected as parameters (upstream reads IUserContext + nop.credential.admin-roles CSV = host config; Closed Adjudication (b)), the CredentialType face (AUTH_TYPE_* closed domain, OAUTH_RESERVED_FIELD_NAMES, isOauth2Type, refreshWindowSeconds), the pure saveCredential validation face (typeName fail-closed / name / fields / scope normalize + isValidScope / oauth2 reserved-field-input rejection, status default \"enabled\", reserved-field mask filter) and the ported decision rules (grant scope!=system rejection, single-access invisible -> NOT_FOUND fail-closed) with the CredentialError suberror face mirroring NopCredentialErrors variants (Closed Adjudication (b)/(c)). OAuth flow, token issuance / crypto / KMS, storage / dao, registry / config loading, web / dao / app / service mechanics and orchestration = host."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
