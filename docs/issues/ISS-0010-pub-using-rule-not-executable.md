---
id: ISS-0010
title: "命名规范的「pub using 选择性 re-export」语法不存在"
status: open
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
Next action: 删除 pub using 条款，改为显式包装函数 / 类型别名，并补证据等级标记。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
