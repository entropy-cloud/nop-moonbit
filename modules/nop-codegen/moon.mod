// MoonBit module manifest for nop-codegen.
name = "entropy-cloud/nop-codegen"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "codegen", "model-driven" ]

description = "Model-driven code generation for the nop platform port: OutputTarget contract (write(path, content) with in-memory / injected implementations), generation orchestration anchored to the upstream XCodeGenerator extends TemplateFileGenerator face (targetRootPath prefixing, content cache to skip unchanged writes, forceOverride flag, template loader abstraction), an injected TemplateRenderer contract with a built-in minimal string-template renderer as the degraded default until the XPL module lands ({{var}} / {{#each}} nested with inner-scope shadowing / {{#if}}-else with falsy = None/empty-string/empty-list/0/false, unknown var = empty string lenient + strict mode switch, {{ literal escaping), and a minimal entity-skeleton generator wired through nop-xdefs schema validation (XNode model parsed via nop-serialization, validated against a bundled entity xdef, rendered through the renderer)."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-biz-model@0.1.0",
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-orm-model@0.1.0",
  "entropy-cloud/nop-rpc-model@0.1.0",
  "entropy-cloud/nop-serialization@0.1.0",
  "entropy-cloud/nop-validate@0.1.0",
  "entropy-cloud/nop-xdefs@0.1.0",
}
