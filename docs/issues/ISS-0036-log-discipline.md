---
id: ISS-0036
title: "日志纪律：旧日文件记录新日事件；日志逐 WI 复述计划进度"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "docs/logs/2026/12-21-moonbit-foundation.md 的单一 ### 2026-12-21 节记录了 12-22 的审计轮次；12-24-web-frameworks.md 与 12-23-porting-difficulties.md 逐 WI 复述完成情况与验证细节，违反 log guide 的 What NOT To Log。"
expected: "日志按日分节，只记决策、调整与重复失败。"
evidence: "报告 §4.7 S-04；发现编号 S-04。"
links: ["docs/age-guides/log-writing.md", "docs/logs/2026/12-21-moonbit-foundation.md"]
---
Next action: append-only 原则下不改旧文件；在 12-22 的 slug 文件补一条指向说明，后续条目只写决策面。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
