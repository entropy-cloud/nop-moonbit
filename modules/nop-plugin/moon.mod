// MoonBit module manifest for nop-plugin.
name = "entropy-cloud/nop-plugin"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "plugin" ]

description = "Plugin definitions (*.plugin.xml declaration faces), six-state plugin state machine with coeffect gate and auto-activation pause, LIFO effect/disposer stack, and injected hash-contract faces for the nop platform port."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-state-machine@0.1.0",
  "entropy-cloud/nop-ioc@0.1.0",
  "entropy-cloud/nop-serialization@0.1.0",
}
