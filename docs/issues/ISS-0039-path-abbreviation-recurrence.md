---
id: ISS-0039
title: "同一错误模式三度复发而未晋升为 lesson / check"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "「…/ 路径缩写导致 check-doc-references 失败」在 12-22 日志、第六轮与第七轮 guide 审计中重复出现，docs/lessons/ 无对应条目，也没有检查脚本。"
expected: "重复出现的错误按 AGENTS.md Hard Rule 9 晋升。"
evidence: "报告 §4.7 S-07；docs/logs/2026/12-22-moonbit-guide.md 的 Repeat 条目；发现编号 S-07。"
links: ["docs/lessons/README.md", "docs/logs/2026/12-22-moonbit-guide.md"]
---
Next action: 立 lesson，并在 check-doc-references 或 garbled 守卫里加 …/ 缩写检测（受保护区域，ask first）。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
