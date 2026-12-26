---
id: ISS-0016
title: "两份 standalone 计划脱离 ledger 格式，pre-commit 对其静默跳过"
status: open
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
Next action: 把两份计划补成 ledger 格式或转 superseded 并说明；report.md 移到 audits/；hook 的 skip 分支改为 DENY（受保护区域，ask first）。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
