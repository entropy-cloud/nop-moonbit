---
id: ISS-0037
title: "debt-register 与 registered-exemptions 为空，已知红项只在日志里反复备案"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "check-docs-garbled 的 Σ(U+03A3) 误报在 12-26 日志与 12-24 审计中被反复解释，docs/debt-register.md 与 docs/registered-exemptions.md 均为空。"
expected: "已知的、暂不修复的红项进入登记面，成为 fix-on-touch 豁免。"
evidence: "报告 §4.7 S-05；发现编号 S-05。"
links: ["docs/debt-register.md", "docs/registered-exemptions.md", "tools/check-docs-garbled.mjs"]
---
Next action: 登记 Σ 误报；或为 garbled 守卫加白名单（受保护区域，ask first）。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
