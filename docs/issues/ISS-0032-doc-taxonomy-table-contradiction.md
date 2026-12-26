---
id: ISS-0032
title: "doc-organization.md 两分类表自相矛盾"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "docs/roadmaps/ 同时出现在 Normative 与 Timeliness 两行；docs/requirements/ 标为 baseline 却有 dated 命名示例；docs/debt-register.md 与 docs/registered-exemptions.md 不属任何目录。"
expected: "「每文档必属一类」的总则与表格一致，且覆盖 AGENTS.md 引用的全部规范文件。"
evidence: "报告 §4.6 G-09；发现编号 G-09。"
links: ["docs/age-guides/doc-organization.md"]
---
Next action: 修订两分类表；为 docs 根级规范文件指明类别与守卫覆盖。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
