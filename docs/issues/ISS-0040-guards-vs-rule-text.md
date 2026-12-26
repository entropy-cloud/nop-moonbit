---
id: ISS-0040
title: "守卫行为与规则表述不一致（garbled 永不阻断、Hard Rule 5 范围、consumer-ledger 未记载语法）"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "check-docs-garbled 在 pre-commit 与 CI 都是诊断模式，现存 5 个 likely garbled 候选无载体；AGENTS.md Hard Rule 5 的目录列表与 timeliness 工具的实际扫描面不一致；consumer-ledger.mjs 接受指南未记载的 models= 后缀与 M1-WI1+WI2 组合形且不校验 hold；另有若干 nit（workflow Stage 0 重复条目、plan-audit-prompt 两套严重级、skills README 表格错列、START-HERE 引用不存在的 install-age.sh、grillme 注册名无前缀、publishing 顺序相反、nop-moonbit-kernel 命名、debugging.md 错误码表）。"
expected: "规则文本、工具行为与门禁接线三者一致；nit 逐条修正。"
evidence: "报告 §4.4 L-10、§4.6 G-12、§4.7 S-08；发现编号 G-12 L-10 S-08。"
links: ["AGENTS.md", "tools/check-docs-garbled.mjs", "START-HERE-after-copy.md"]
---
Next action: 逐条修订；garbled 是否改为阻断、Hard Rule 5 是否改写由人工裁决（受保护区域）。

已 `exited`（exited (fixed): garbled gate is blocking at pre-commit and CI with a recorded adjudicated-false-positive allowlist (5 candidates adjudicated), pre-commit hard-rejects non-ledger plan files, consumer-ledger validates hold↔held, Hard Rule 5 scope aligned to the timeliness tool, and the listed nit drift fixed）。证据：`docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md` `## Verification`（无 git commit；交付为工作树，本计划 Non-Goals 声明 no commit/push）。
