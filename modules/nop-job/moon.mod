// MoonBit module manifest for nop-job.
name = "entropy-cloud/nop-job"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Scheduled-job pure-logic core (6/7-field cron parse with Quartz extensions L/L-n/nW/LW/d#N/dL, strictly-after whole-second next-fire computation, dom∧dow AND day predicates, trigger readiness predicates — window/misfire/count caps/pause calendars/once — and injected Clock+JobRunner trigger-loop projection) for the nop platform port."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
