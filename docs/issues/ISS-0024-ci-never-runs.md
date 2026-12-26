---
id: ISS-0024
title: "CI 定义存在但本克隆无 remote，工具链未钉版本"
status: exited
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

已 `exited`（exited (fixed): .github/workflows/check.yml pins setup-moonbit@04293a8 with version: 0.1.20261207 (input name verified against the pinned action.yml); CI activation (git remote) is a recorded human decision, deferred in the carrying plan）。证据：`docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md` `## Verification`（无 git commit；交付为工作树，本计划 Non-Goals 声明 no commit/push）。
