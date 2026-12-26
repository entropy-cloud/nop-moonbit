---
id: ISS-0015
title: "--roadmap 承诺的结构校验不存在，lint 命令钉死在已完成的 roadmap 上"
status: open
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "roadmap-authoring.md 称 node tools/plan-status.mjs --roadmap 做 structural consistency check（WI 重复拒绝、milestone 外 checkbox 报错）；实现只做 fence 感知计数。project-context.md 的 Lint 行只检查 moonbit-foundation-roadmap.md，现在只输出 8/8 ALL COMPLETE。"
expected: "指南承诺的机械门禁真实存在；lint 覆盖全部 roadmap。"
evidence: "报告 §4.6 G-02；tools/plan-status.mjs 的 roadmap 分支；发现编号 G-02。"
links: ["docs/age-guides/roadmap-authoring.md", "docs/context/project-context.md"]
---
Next action: 要么在 plan-status.mjs 实现三项结构校验（受保护区域，ask first），要么删掉指南里的承诺；lint 行改为遍历 docs/roadmaps/*-roadmap.md。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
