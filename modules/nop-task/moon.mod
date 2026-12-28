// MoonBit module manifest for nop-task.
name = "entropy-cloud/nop-task"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Task orchestration pure-logic core (graph-mode step DAG with three-channel wait arrival, deterministic topo order, fail-fast graph validation, choose/if/selector routing, 8-value task + 9-value step state machine with terminal no-revert guard, injected-runner execution driver) for the nop platform port."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-xlang@0.1.0",
}
