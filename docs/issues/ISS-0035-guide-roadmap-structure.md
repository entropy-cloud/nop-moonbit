---
id: ISS-0035
title: "moonbit-guide roadmap 的 M4–M7 整体嵌在 Deep Audit Record 节内"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "## Work Item Status 只覆盖 M1–M3；28 个 checkbox 工作项位于 ## Deep Audit Record 标题之后；M4 标题带日期括注。"
expected: "Work Item Status 是唯一的动态状态块；Deep Audit Record 只承载审计回执。"
evidence: "报告 §4.7 S-03；发现编号 S-03。"
links: ["docs/roadmaps/moonbit-guide-roadmap.md"]
---
Next action: 把 M4–M7 移回 Work Item Status，去掉标题里的日期括注。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
