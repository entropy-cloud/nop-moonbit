// MoonBit module manifest for nop-http.
name = "entropy-cloud/nop-http"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "http" ]

description = "HTTP wire-protocol model and file upload / resumable download protocol semantics for the nop platform port: HttpRequest/HttpResponse structs, x-file-* transfer header contract (BINARY / BASE64_FORM upload assembly), download resume decision table (.part + Range / 206 append / 200 retransfer / 416 retry-once), five-tier checksum resolution chain and atomic rename semantics. Transport (TCP/TLS/HTTP client) is host FFI; digests are an injected Hasher contract."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-codec@0.1.0",
}
