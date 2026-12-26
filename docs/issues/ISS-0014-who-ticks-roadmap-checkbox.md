---
id: ISS-0014
title: "「谁勾 roadmap checkbox」在四份指南里分成两个派别"
status: exited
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
处置（2026-12-26，exited (fixed)，承运计划 `docs/plans/standalone/2026-12-26-1610-age-guides-skills-plan.md` Phase 3）：`docs/age-guides/doc-organization.md` Bookkeeping #3 改为「coordinator 在 closure acceptance 后勾选」（owner 规则：plan guide When Closing step 9 + `docs/age-guides/roadmap-goal-execution.md`；subagent 不直接编辑共享面）；`docs/age-guides/change-handoff-checklist.md` After Closure 行同步改为「by the coordinator after closure acceptance」并链接 roadmap-goal-execution.md。现存唯一勾选归属陈述，其余文档链接之。已冻结。
