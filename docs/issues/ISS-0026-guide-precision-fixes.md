---
id: ISS-0026
title: "dev guide / 指南的四处精度问题（G26 边界、experimental 选项、wbtest 导入、派生 impl 的 extend）"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "PC3a：{ } 作函数实参时通过，G26 表述过宽；PC4：不写 allow-experimental-packages 直接导入 core/async 也能通过，三处口径不一；dev guide §6 的 async test 导入位置漏了 for \"wbtest\"；PB5a：派生 impl 仍需 extend 才有点语法，G6 只讲手写 impl。"
expected: "规则写明适用边界并附编译证据。"
evidence: "报告 §2 PA5c/PC3*/PC4/PB5a；examples/audit_probes 的 pc3*、pc4*、pb5_derive_builtin；发现编号 L-03 L-04 L-05 L-11。"
links: ["docs/architecture/moonbit-dev-guide.md", "docs/references/moonbit-guide-verification.md"]
---
Next action: 更新 dev guide G6/G26 与 §6、async-and-concurrency.md、testing.md 的对应句子。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
