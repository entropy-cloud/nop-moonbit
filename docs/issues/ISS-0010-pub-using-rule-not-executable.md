---
id: ISS-0010
title: "命名规范的「pub using 选择性 re-export」语法不存在"
status: exited
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "PB7b/PB7c：pub using @sub 与 pub using @sub.{hi} 均解析错误（No public visibility for using）；PB7a/PB7d：合法的 using @pkg { … } 只是包内别名，下游包访问报 [4021] Value hi not found in package。命名规范 §0 决策表把该条款标为「应当」。"
expected: "规范中的每条工具链事实都有 [S]/[V] 证据等级；不可执行的条款被删除或改写。"
evidence: "报告 §2 PB7；examples/audit_probes 的 pb7*；发现编号 A-04。"
links: ["docs/architecture/nop-moonbit-naming-and-packaging.md"]
---

终局处置：fixed（fixing plan `docs/plans/standalone/2026-12-26-1530-reflection-naming-spec-revision-plan.md`，work-item `local:audit-fix-04`）。`docs/architecture/nop-moonbit-naming-and-packaging.md` §0 决策表与 §3.3 已删除 `pub using` 选择性 re-export 条款，替换为实测可行模式：跨包访问一律显式 `import` + `@短名` 限定；需要门面时由根包手写显式 re-export 包装函数（`pub fn hi() -> @sub.Hi { @sub.hi() }`，pb7d 的 `@facade.hi()` 形态）；类型层面用 `pub type` 别名或显式 newtype 包装；语法事实带 `[V]` 证据等级（PB7b/PB7c 解析错误 "No 'public' visibility for `using`"，PB7a/PB7d 下游访问报 `[4021]`）。验证：`moon check --deny-warn pb7c_pub_using_alias` 复跑与基线一致；normative 面 grep 确认无其他规范性残留。记录冻结，observed/evidence 不再改。
