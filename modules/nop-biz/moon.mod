// MoonBit module manifest for nop-biz.
name = "entropy-cloud/nop-biz"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Service-framework pure-logic surface for the nop platform port: ServiceContext minimal projection, BizModel registry with fail-fast duplicate check, action dispatch (BizObjectImpl.method_invoke projection: ERR_BIZ_OBJECT_NOT_SUPPORT_ACTION / ERR_BIZ_ACTION_NO_SVC_CONTEXT), ordered-priority decorator chain with short-circuit, and CrudBiz five-method face (get/save/update/delete/findPage) over an injected BizStore trait with @Mutation-default-tx via nop-dao with_tx. WI3: full nine-operation face (CrudOps), ORM interceptor family with XPL-config projection (eval = injected closures), batch size limit (override only raises), and prepare/validation extension chain. WI2: bizsem execution-semantics faces (annotation family SemKind, operationName {bizObj}__{method} + @query: fetch prefix, 1-5 arity + RequestBean arg kinds, Entity/Dto/DataBean returns, BizLoader autoCreateField/forType/LazyLoad declaration faces, bo: binding, CrudBizModel standard-method collision guard, three-case BizObject resolution order with unified post-processing, xmeta selection trimming + dict _label faces, bizObjCache registration cache) wired to the nop-biz-model WI4 projection."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-dao@0.1.0",
  "entropy-cloud/nop-orm-model@0.1.0",
  "entropy-cloud/nop-biz-model@0.1.0",
}
