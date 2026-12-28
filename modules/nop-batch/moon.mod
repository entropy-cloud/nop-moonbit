// MoonBit module manifest for nop-batch.
name = "entropy-cloud/nop-batch"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Batch-processing pure-logic core (deterministic range split — Int64 long + radix-128 ASCII string over doBigIntegerSplit semantics; chunk read-process-write loop with per-chunk checkpoint, skip/retry counting, int-ladder task state machine with error/cancelReason derivation, execCount-fenced conditional state store and resume projection) for the nop platform port."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
