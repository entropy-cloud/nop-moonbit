// MoonBit module manifest for nop-security.
name = "entropy-cloud/nop-security"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "security" ]

description = "Key/certificate/signature pure-algorithm layer for the nop platform port: KeyBean/KeySetBean (kid/kty/alg/use/otherClaims) + KeyManager trait (certId->metadata resolution, publicKey-from-cert derivation via injected provider, composite first-match-wins with duplicate-ID warning, DefaultKeyManager keystore passthrough) + KeySetHelper JWKS derivation (RFC 7518 minimal-octet base64url) + SecurityHelper key-prefix naming + CertInfo descriptive model with clock-injected validation rules + SignatureVerifier orchestration contract with algorithm whitelist. ZERO self-implemented cryptography: all crypto primitives (RSA/EC/hash/DER-PEM parsing) are host FFI."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
