---
id: ISS-0024
title: "CI 定义存在但本克隆无 remote，工具链未钉版本"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: ".github/workflows/check.yml 定义了 moonbit 与 age-docs 两个 job，git remote -v 为空；setup-moonbit 步骤没有版本输入，而文档六处声明 moon 0.1.20261207 为版本基线。"
expected: "CI 实际运行且工具链版本与文档基线一致。"
evidence: "报告 §4.1 V-06；发现编号 V-06。"
links: [".github/workflows/check.yml", "docs/architecture/system-baseline.md"]
---
Next action: 配置 remote 或在 system-baseline 注明 CI 未启用；setup-moonbit 钉到基线版本。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
