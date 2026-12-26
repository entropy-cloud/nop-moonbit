---
id: ISS-0003
title: "moonbit-guide roadmap 39/39 全勾，但唯一计划永久 draft、第 7 轮审计没有结论回执"
status: open
severity: critical
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "plan 的 status 为 draft 且无 Draft Review Record / Closure，工作却已执行并全部勾选；roadmap Deep Audit Record 末行是 dispatch audit …-7-0e5a2b71 to guide-auditor-7，之后没有 accepted/rejected；审计文档第七轮 Verdict 为 reject（无 blocking），协调者自行裁定收口。plan-status --unfinished 永远列出这份计划。"
expected: "ticked checkbox 意味着 closure audit 通过并有配对回执；计划状态由 frontmatter 与回执派生，不存在「已执行但永远 draft」。"
evidence: "报告 §4.7 S-01；node tools/plan-status.mjs --list 与 --unfinished 的输出（52 plan(s): active=48, draft=1）；发现编号 S-01。"
links: ["docs/roadmaps/moonbit-guide-roadmap.md", "docs/audits/2026-12-22-moonbit-guide-audit.md"]
---
Next action: 为第 7 轮补结论回执或追加一轮确认审计；给 corpus plan 补配对的 draft-review / closure 回执，或将其转为 superseded 并在 roadmap 记录实际载体。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
