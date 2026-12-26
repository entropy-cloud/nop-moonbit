---
id: ISS-0038
title: "web-frameworks 的 plans 目录 slug 与 roadmap 不一致"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "roadmap 文件是 moonbit-web-framework-roadmap.md，plans 目录却是 docs/plans/web-frameworks/（mission: web-frameworks）；行标签 W1–W11 偏离 WI<n> 惯例；roadmap 无 Deep Audit Record 节。"
expected: "plans 子目录名与 roadmap slug 一致。"
evidence: "报告 §4.7 S-06；发现编号 S-06。"
links: ["docs/roadmaps/moonbit-web-framework-roadmap.md", "docs/plans/web-frameworks/"]
---
Next action: roadmap 已完成：人工决定是否做一次机械改名；至少在 roadmaps/README 注明映射。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
