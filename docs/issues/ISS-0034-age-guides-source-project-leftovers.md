---
id: ISS-0034
title: "age-guides 残留源项目内容与无定义术语"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "parallel-roadmap-execution.md 含 pnpm / vite 端口分配与「the mission-driver web dashboard does this already」；roadmap-goal-execution.md 的 rawStatus、engine、mission-default、consumer 词汇在本仓无定义。违反 age-guides 的 project-independent 定位。"
expected: "age-guides 只含项目无关的方法。"
evidence: "报告 §4.6 G-11；发现编号 G-11。"
links: ["docs/age-guides/parallel-roadmap-execution.md", "docs/age-guides/roadmap-goal-execution.md"]
---
Next action: 删除项目残留段落；在 roadmap-goal-execution.md 开头定义 consumer / engine 等术语或改写为独立仓口径。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
