---
id: ISS-0018
title: "age-drift.mjs 实跑 exit 2，而 AGE 0.2 迁移报告声称 origin schema 2 兼容"
status: exited
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "tools/age-drift.mjs 校验 origin.schema !== 1 即抛 Invalid AGE origin metadata；.age-origin.json 的 schema 为 2；迁移报告写「origin schema 2 兼容」；age-guides、AGENTS.md、docs/index.md、docs/context 对该工具与 AGE_VERSION 零提及。"
expected: "工具在当前 origin 下可用；迁移报告的验证声明为真；工具有 owner doc。"
evidence: "报告 §4.6 G-05；node tools/age-drift.mjs 的输出与退出码；发现编号 G-05。"
links: ["tools/age-drift.mjs", "docs/audits/2026/2026-12-25-1700-age-docs-v2-refactor-report.md"]
---
Next action: 升级 age-drift.mjs 支持 schema 2（受保护区域，ask first）或在工具层登记为退役；为 AGE_VERSION / .age-origin.json 补一行 owner doc。

已 `exited`（exited (fixed): tools/age-drift.mjs readOrigin now accepts origin schema 2 alongside schema 1; node tools/age-drift.mjs exits 1-with-reported-drift (no longer exit 2 "Invalid AGE origin metadata"); owner note for AGE_VERSION/.age-origin.json landed in docs/age-guides/doc-organization.md）。证据：`docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md` `## Verification`（无 git commit；交付为工作树，本计划 Non-Goals 声明 no commit/push）。
