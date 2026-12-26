---
id: ISS-0023
title: "CLI 契约的跨后端 argv 偏移未登记"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "PB6：moon run <pkg> -- args 可传参，但 js 后端 @env.args() 的前两项是 node 与脚本路径，用户参数从下标 2 开始；wasm / wasm-gc / native 从下标 1 开始。"
expected: "声明 CLI 兼容面的 module 有统一的参数入口；dev guide 记录该差异。"
evidence: "报告 §2 PB6；examples/audit_probes/pb6_argv；发现编号 A-09。"
links: ["docs/architecture/moonbit-dev-guide.md", "docs/architecture/reflection-metadata-codegen.md"]
---
Next action: 在 dev guide 与 nop-compatibility-scope 的 CLI 条目补记；reflect_gen 等 CLI 以「过滤 argv[0] 为脚本路径的项」方式取参。

Exited（fixed，2026-12-26）：PB6 argv 偏移事实登记于 `docs/architecture/reflection-metadata-codegen.md` §5 与 `docs/architecture/nop-compatibility-scope.md` §2 CLI 条目，措辞一致，无代码行为变更。载体与证据：`docs/plans/standalone/2026-12-26-1540-compat-architecture-alignment-plan.md` Phase 2。
