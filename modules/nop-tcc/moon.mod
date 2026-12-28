// MoonBit module manifest for nop-tcc (WI7 nop-engines-formats).
name = "entropy-cloud/nop-tcc"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "TCC distributed-transaction pure-logic core for the nop platform port (WI7 nop-engines-formats): 16-value TccStatus state set + derived predicates, composite-key transaction/branch records (no XID value object), branch begin/finish phase guards with CAS-guarded store writes, endAsync priority routing (confirm-half force-confirm / cancel-half force-cancel / timeout-undirected cancel / rollbackOnly-or-exec-failure decision) and conservative branch aggregation with three-layer compensation idempotency. Persistence = injected TccRecordStore trait; resource locking/network propagation/recovery scanner/RPC interceptor = host."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
