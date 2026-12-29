// MoonBit module manifest for nop-rpc-model.
name = "entropy-cloud/nop-rpc-model"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "API model (api.xdef / *.api.xml) structure and semantics projection for the nop platform port: ApiModel/ApiServiceModel/ApiMethodModel/ApiMessageModel/ApiMessageFieldModel faces, required-attr and per-level unique-attr validation, required ext:* codegen-attribute presence, method-to-operation contract projection and live corpus (4-item api family) load evidence."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-serialization@0.1.0",
}
