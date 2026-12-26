---
id: ISS-0029
title: "审计记录存储位置四种口径，外加一个空的 docs/audits/2026/ 目录"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "doc-organization.md 与 audit-execution.md 规定 docs/audits/{year}/；docs/audits/README.md 给扁平示例名；AGENTS.md 文档地图写 docs/audits/（同行却写 docs/logs/{year}/）；现实是 4 份扁平记录加一个空的 2026/ 目录。"
expected: "只有一个存储口径，且与现实一致。"
evidence: "报告 §4.6 G-06；发现编号 G-06。"
links: ["docs/age-guides/audit-execution.md", "docs/age-guides/doc-organization.md", "docs/audits/README.md"]
---
Next action: 人工裁决后做一次机械迁移（更新入站引用后跑引用守卫），或修订两份指南与 AGENTS.md。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
