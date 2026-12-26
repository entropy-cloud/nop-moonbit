---
id: ISS-0030
title: "docs/analysis/README.md 两条死链，且该目录不在任何引用守卫范围内"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "README 链接 2026-11-17-0230-goal-roadmap-capability-boundaries.md 与 2026-11-17-0100-age-v2-refactor-effectiveness-review.md，全仓不存在且日期早于首个提交；实际的 2026-12-22-moonbit-porting-candidates.md 未入索引；check-doc-references.mjs 的 DOC_ROOTS 不含 docs/analysis。"
expected: "索引链接全部可解析；引用守卫覆盖 analysis 目录。"
evidence: "报告 §4.6 G-07；发现编号 G-07。"
links: ["docs/analysis/README.md", "tools/check-doc-references.mjs"]
---
Next action: 删除死链、补登现有分析；把 docs/analysis 加入 DOC_ROOTS（受保护区域，ask first）。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
