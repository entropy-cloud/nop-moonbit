// dual-scheduler-bridge — WI19 process-isolation prototype (STANDALONE nested
// moon module; examples/nop-service precedent). The root `moon` commands skip
// it — member-level gates only, run from this directory. The root moon.work is
// untouched, so tree-level test counts stay unchanged.
//
// Scope (WI19): during the dual-scheduler mutual exclusion (moonback binds
// core/async; postgres.mbt binds standalone async@0.22.5 — closeout 08 §4
// table row 1), an HTTP process + DB process isolation prototype bridged over
// IPC/HTTP. This module delivers the OFFLINE bridge-protocol face (four
// backends), an in-process two-worker simulation, and a default-skip live
// skeleton (NOP_DUAL_LIVE=1). No postgres/moonback/async dependency here —
// the live skeleton is registration-only; actual process spawn + HTTP IPC is
// host responsibility (tracked-open).
name = "entropy-cloud/dual-scheduler-bridge"

version = "0.1.0"

readme = "README.md"

repository = ""

license = "MIT"

keywords = [ "nop", "prototype", "bridge", "dual-scheduler", "ipc" ]

preferred_target = "wasm"

source = "src"

description = "WI19 dual-scheduler process-isolation prototype: JSON bridge protocol face (offline, four backends), in-process two-worker simulation, and a NOP_DUAL_LIVE-gated live bridge skeleton for the web-process + DB-process topology."
