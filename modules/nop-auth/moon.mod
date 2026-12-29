// MoonBit module manifest for nop-auth.
name = "entropy-cloud/nop-auth"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Three-tier auth decision pure-logic surface for the nop platform port (WI10 nop-data-service; WI3 service-runtime login/session contract faces; WI4 service-runtime action/data auth compat): HTTP path authentication (AuthFilterConfig.isPublicPath decision order + matchSimplePattern wildcard, non-regex), action permission (resource->roles set intersection with implicit ROLE_USER + admin-skip flag), data-auth projection (apply_data_auth -> nop-eql Cond with priority-sorted RoleDataAuth predicates), enable-action-auth gate face (beans default false + explicit override precedence + SiteMap filter gate), DB-driven permission declaration form (mergeRoleAuth: roleIds csv->set, priority default 100, filterConfig/whenConfig shape-preserving), builtin action-auth/data-auth model resource closed-set audit (4 resources, 50-permission dimension, delta-layer pairing), login/session declared contract faces (token types/KID/claims keys, AuthToken 7-field shape, parse decision chain incl. legacy grace, genToken claims assembly, password policy checks + encoder kind registry, MFA three-branch decision + mfa.enabled gate + scan channel declarations, config switch faces incl. nop.auth.service-public fail-closed default, four path-class declarations wired to pathauth), plus minimal UserCtx/RoleDataAuth/ResourceRoles model. JWT signing (KID/key management)/password crypto/TOTP/verifycode/session-id generation = host domain (zero-own-crypto doctrine); SSO/OAuth and sms/email sending channels = host; SiteMap provider/loading = host; real DB permission execution and XNode/XPL filter/when evaluation = host."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-biz@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
}
