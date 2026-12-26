---
id: ISS-0016
title: "两份 standalone 计划脱离 ledger 格式，pre-commit 对其静默跳过"
status: exited
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "两份计划无 YAML frontmatter、正文自写「已完成」；同目录的 report.md 被 plan-status 当作计划计数；pre-commit 对首行非 --- 的文件输出 legacy/non-ledger file skipped 而非拒绝。plan-status --list 恒有 3 行 invalid-yaml。"
expected: "plans 目录下的每个 .md 都满足 plan guide 的格式法；绕过格式法的文件被门禁拒绝或移到正确目录（执行报告属 docs/audits/ 或 docs/logs/）。"
evidence: "报告 §4.6 G-03；node tools/plan-status.mjs --list / --unfinished 输出；.githooks/pre-commit 的 plans 分支；发现编号 G-03。"
links: ["docs/age-guides/plan-authoring-and-execution.md", ".githooks/pre-commit"]
---
处置（2026-12-26，exited (fixed)，承运计划 `docs/plans/standalone/2026-12-26-1610-age-guides-skills-plan.md` Phase 1）：两份 standalone 计划（`2026-12-25-0900-guides-to-age-guides-migration-plan.md`、`2026-12-25-1700-age-docs-v2-refactor-plan.md`）转 ledger 合法终态 `superseded`（含 Supersede Rationale，四个 receipt 区域保持为空、不虚构 provenance）；执行报告移出 plans 树至 `docs/audits/2026/2026-12-25-1700-age-docs-v2-refactor-report.md`，`node tools/plan-status.mjs --list` 零 `invalid-yaml` 行。hook 的 DENY 分支由 sibling 1600 计划落地（`.githooks/pre-commit` 现对无 frontmatter 计划文件硬拒）。已冻结。
