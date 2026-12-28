// MoonBit module manifest for nop-stream (WI15 nop-engines-formats).
name = "entropy-cloud/nop-stream"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Stream-processing pure-logic core for the nop platform port (WI15 nop-engines-formats): GraphIR graph model + SHA-256(canonicalJson) fingerprint + deterministic runtime-face derivation + typed contracts (Closed Adjudication (a)), the stream.xml normalize transform as a pure function over a native declaration tree (Closed Adjudication (b) — upstream's only real implementation lives in nop-stream-flow; XNode is projected natively, nop-serialization declared-unconsumed per WI11), the pure operator/window face (map/filter/flatMap/keyed-reduce/union + TimeWindow/GlobalWindow, Closed Adjudication (c)), and the CEP pattern algebra + NFA single-event-step matching semantics with DeweyNumber versioning and after-match skip strategies (Closed Adjudication (d)). WI4 (nop-engine-compat): stream SQL frontend declared face (expression parse + aggregate catalog + statement compile onto the operator/window faces; full SQL engine = host), session/merging window contracts (WindowingStrategy + MergingWindowAssigner semantics), the SharedBuffer explicit projection (Lockable/Node/Accessor scope regimes + CEP×RocksDB fail-closed), the timer contract (InternalTimer/HeapInternalTimerService/TimerServiceManager) and the SuspendDataPolicy SKIP_GAP registered limitation. Runtime/checkpoint storage/rocksdb/connectors/threads/backpressure/watermark sources = host."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
