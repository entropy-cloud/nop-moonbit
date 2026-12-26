---
id: ISS-0003
title: "moonbit-guide roadmap 39/39 全勾，但唯一计划永久 draft、第 7 轮审计没有结论回执"
status: exited
severity: critical
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "plan 的 status 为 draft 且无 Draft Review Record / Closure，工作却已执行并全部勾选；roadmap Deep Audit Record 末行是 dispatch audit …-7-0e5a2b71 to guide-auditor-7，之后没有 accepted/rejected；审计文档第七轮 Verdict 为 reject（无 blocking），协调者自行裁定收口。plan-status --unfinished 永远列出这份计划。"
expected: "ticked checkbox 意味着 closure audit 通过并有配对回执；计划状态由 frontmatter 与回执派生，不存在「已执行但永远 draft」。"
evidence: "报告 §4.7 S-01；node tools/plan-status.mjs --list 与 --unfinished 的输出（52 plan(s): active=48, draft=1）；发现编号 S-01。"
links: ["docs/roadmaps/moonbit-guide-roadmap.md", "docs/audits/2026/2026-12-22-moonbit-guide-audit.md"]
---
处置（2026-12-26，exec-s01，fixed，per `docs/plans/standalone/2026-12-26-1520-status-truth-receipts-plan.md` Phase 1）：moonbit-guide roadmap `## Deep Audit Record` 补第 7 轮 `rejected #audit-2026-12-22-moonbit-guide-7-0e5a2b71 findings=items: …` 结论回执（verbatim provenance：`docs/audits/2026/2026-12-22-moonbit-guide-audit.md`「## 第七轮」`Verdict: **reject**（无 blocking）` + `docs/logs/2026/12-22-moonbit-guide.md` L18 收口裁定原文）；corpus plan 翻终态 `superseded`（不补造配对回执——原 actor 不可再派发，验收由 roadmap 第 1–7 轮 mission 级回执真实承载）。验证：`node tools/plan-status.mjs --check docs/plans/moonbit-guide/2026-12-22-1200-moonbit-guide-corpus-plan.md` exit 0（PASS，残留告警均为终态类预期）；`node tools/plan-status.mjs --roadmap docs/roadmaps/moonbit-guide-roadmap.md` exit 0（39/39）。已冻结。
