---
id: ISS-0014
title: "「谁勾 roadmap checkbox」在四份指南里分成两个派别"
status: open
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "doc-organization.md Bookkeeping 第 3 条与 change-handoff-checklist.md 说由 closure-audit pass 勾选；plan guide When Closing 第 9 步、roadmap-goal-execution.md、parallel-roadmap-execution.md 说由 coordinator 勾选；roadmap-authoring.md 把所有权指给 roadmap-goal-execution.md。"
expected: "只有一处（owner doc）规定勾选者，其余文档链接过去。"
evidence: "报告 §4.6 G-01；四份文档的原文引文已逐条核对；发现编号 G-01。"
links: ["docs/age-guides/roadmap-goal-execution.md", "docs/age-guides/doc-organization.md", "docs/age-guides/change-handoff-checklist.md"]
---
Next action: 以 roadmap-goal-execution.md 为 owner，改写 doc-organization.md 与 change-handoff-checklist.md 为链接。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
