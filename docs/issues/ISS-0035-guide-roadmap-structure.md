---
id: ISS-0035
title: "moonbit-guide roadmap 的 M4–M7 整体嵌在 Deep Audit Record 节内"
status: exited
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
处置（2026-12-26，exec-s01，fixed，per `docs/plans/standalone/2026-12-26-1520-status-truth-receipts-plan.md` Phase 1）：`### M4`…`### M7`（WI12–WI39，28 个 checkbox 行逐字）移入 `## Work Item Status`（M3 之后）；M4/M7 标题日期括注去掉；`## Deep Audit Record` 只承载回执行（现含 7 组配对 dispatch+结论行）。验证：迁移前后 `grep -c "^- \[.\]"` 均 39、WI12–WI39 行数一致；`node tools/plan-status.mjs --roadmap docs/roadmaps/moonbit-guide-roadmap.md` exit 0。已冻结。
