---
id: ISS-0007
title: "nop-compat 套件 roadmap 与 first-batch 互不设依赖，「套件是唯一验收权威」的义务无 carrier"
status: open
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "parity 文档要求声明兼容面的交付先往套件补 case，不能以无 case 视为通过；first-batch 的 24 个 WI 无一含套件贡献动作，也不依赖 compat-suite 的任何 WI；compat-suite WI13（端口侧 adapter）不依赖任何 module 交付。"
expected: "验收义务在两条 roadmap 的 deps 或 Cross-Cutting 中互指。"
evidence: "报告 §4.3 A-03；docs/roadmaps/nop-first-batch-roadmap.md Cross-Cutting 与 nop-compat-suite-roadmap.md WI13 的原文对照；发现编号 A-03。"
links: ["docs/roadmaps/nop-compat-suite-roadmap.md", "docs/architecture/nop-compatibility-and-parity-testing.md"]
---
Next action: first-batch 各 module WI 增补「如声明兼容面则先落 case」子句或 deps；WI13 的 deps 指向 first-batch 的相应交付。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
