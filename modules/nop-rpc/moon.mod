// MoonBit module manifest for nop-rpc.
name = "entropy-cloud/nop-rpc"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "RPC pure-logic surface for the nop platform port: typed RpcService/RpcInvoker contract (call op:Bytes->Bytes raise, IRpcService/IRpcServiceInvoker projection), /px/ composite-path rule (split_pxy_path, service whitelist semantics, {bizObj}__{method} op format check), and the RPC token carrier projection (RpcHeaders capture filter + propagate-headers constants). HTTP transport/gateway/discovery/async = host."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
