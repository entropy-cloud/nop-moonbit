// MoonBit module manifest for nop-auth.
name = "entropy-cloud/nop-auth"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Three-tier auth decision pure-logic surface for the nop platform port (WI10 nop-data-service): HTTP path authentication (AuthFilterConfig.isPublicPath decision order + matchSimplePattern wildcard, non-regex), action permission (resource->roles set intersection with implicit ROLE_USER + admin-skip flag) and data-auth projection (apply_data_auth -> nop-eql Cond with priority-sorted RoleDataAuth predicates), plus minimal UserCtx/RoleDataAuth/ResourceRoles model. JWT/password encoders/TOTP/verifycode/session-id generation = host domain (zero-own-crypto doctrine); SiteMap provider/loading = host."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-biz@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
}
