---
id: ISS-0033
title: "issue-writing.md 示例使用非法状态，审计严重级与 issue 严重级无映射"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "示例 frontmatter 写 status: routed，而生命周期只有 open | triaged | deferred | exited；audit-execution.md 的 P0–P3 与 issue-writing.md 的 critical | major | minor | low 没有对应关系。"
expected: "示例可照抄；两套严重级有映射。"
evidence: "报告 §4.6 G-10；发现编号 G-10。"
links: ["docs/age-guides/issue-writing.md", "docs/age-guides/audit-execution.md"]
---
Next action: 示例改为 status: exited + disposition routed → <carrier>；在 issue-writing.md 写明 P0→critical、P1→major、P2→minor。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
