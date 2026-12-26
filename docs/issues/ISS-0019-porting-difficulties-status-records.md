---
id: ISS-0019
title: "porting-difficulties：已勾 WI 无 plan、roadmap 内嵌过期「完成总结」、回执与 audit-rounds 失真"
status: open
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "WI36 与 WI39 已勾，docs/plans/ 下无对应计划，验收回执只在 docs/audits 的设计评审里；roadmap 内有「## 完成总结（2026-12-24，WI35 验收中——…WI35 勾选后由 coordinator 校准）」且校准未执行；frontmatter audit-rounds: 0 与已消费的深度审计不符；Deep Audit Record 的 findings=major:3 minor:6 不是规定的 none|items 且无配对 dispatch 行。"
expected: "tick 的前置是有 plan 回执；roadmap 不含 changelog 节；frontmatter 与回执一致。"
evidence: "报告 §4.7 S-02；发现编号 S-02。"
links: ["docs/roadmaps/porting-difficulties-roadmap.md", "docs/age-guides/roadmap-authoring.md"]
---
Next action: 为无 plan 的 WI 补计划或把回执落进 Deep Audit Record；删除 roadmap 内的完成总结节（内容已在 12-23 日志）；校准 audit-rounds 与回执语法。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
