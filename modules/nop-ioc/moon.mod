// MoonBit module manifest for nop-ioc.
name = "entropy-cloud/nop-ioc"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "ioc", "di", "bean-registry" ]

description = "Explicit-registry DI/bean container for the nop platform port (no runtime reflection): BeanMeta explicit metadata table (name/type tag/deps/scope/lifecycle hook names/annotation info as struct fields, INV-5/6) + trait-impl-as-meta-object property access via non-generic trait BeanOps with fn[T : BeanOps] generic free functions (INV-4) + BeanRegistry (Map[String, BeanRef] closed enum Static/Dyn) with by-name lookup failing BeanError::UnknownBean (INV-1), type-predicate findAutowireCandidate disambiguation (INV-2), pure dependency-order assembly (INV-3), singleton/prototype scope + destroy hooks (IocConstants subset), registry-owned annotation query by meta-table scan (INV-6) and a Value-interpreted dynamic bean minimal face (INV-7) cooperating with nop-core Value."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-xdefs@0.1.0",
}
