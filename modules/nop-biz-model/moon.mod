// MoonBit module manifest for nop-biz-model.
name = "entropy-cloud/nop-biz-model"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "BizModel (xbiz.xdef / *.xbiz) structure and semantics projection for the nop platform port: BizModel/BizActionModel/BizLoaderModel faces, required-attr and per-kind unique-attr validation, boolean default faces, auth declaration face, bo: triggerStateChange face, GraphQL operation projection (internal actions registered-not-projected), x:extends wire-only chain resolution with the ignore-unknown default-extends face and the live 912-item xbiz corpus closure evidence."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-serialization@0.1.0",
}
