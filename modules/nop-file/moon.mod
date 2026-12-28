// MoonBit module manifest for nop-file (WI17 nop-engines-formats).
name = "entropy-cloud/nop-file"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "File-metadata and dedup-hash pure-logic core for the nop platform port (WI17 nop-engines-formats): the closed 17-field NopFileRecord face (fileId PK ... remark, PROP_ID 1-17, Closed Adjudication (a)), pure date-dir path projection with the date injected (upstream newPath DateHelper.currentDate() un-injected), SHA-256 content hash as lowercase 64-hex integrity metadata persisted to fileHash — NOT a dedup lookup key (upstream has no hash->fileId index), the dedup key face = originFileId reference sharing projection + refcount re-verify per PendingDedupCleanup semantics (grace 600_000ms, 3 retries), pure validation face (checkMaxSize / bizObjName simple-var rule / fileExt [A-Za-z0-9]+ / octet-stream mime default / TEMP_BIZ_OBJ_ID / hash hex-shape) and the 7-code FileErrors face (Closed Adjudication (b)/(c)). Upload/download IO, storage and physical-delete/cleanup scheduling, streaming chunked hash, dao/web/app/codegen = host."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
