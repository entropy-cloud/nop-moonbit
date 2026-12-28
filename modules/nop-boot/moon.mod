// MoonBit module manifest for nop-boot.
name = "entropy-cloud/nop-boot"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "boot" ]

description = "Application boot for the nop platform port: explicit AppConfig config face, App assembly struct, paradigm-shift startup sequence config→registry→plugins→app, explicit ordered initializer list (ServiceLoader replacement), and phased lifecycle orchestration with true reverse-LIFO shutdown and StartupInfoLogger text projection."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-config@0.1.0",
  "entropy-cloud/nop-ioc@0.1.0",
  "entropy-cloud/nop-plugin@0.1.0",
  "entropy-cloud/nop-biz@0.1.0",
}
