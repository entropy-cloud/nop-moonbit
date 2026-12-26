---
id: ISS-0037
title: "debt-register 与 registered-exemptions 为空，已知红项只在日志里反复备案"
status: exited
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
Disposition: `exited` — `routed → docs/plans/standalone/2026-12-26-1620-records-hygiene-plan.md`（Phase 1 已落地）。
2026-12-26 执行记录：`docs/debt-register.md` 与 `docs/registered-exemptions.md` 已登记 DEBT-001
（5 个已裁决候选文件之外的 U+03A3 启发式标记）与 DEBT-002（01-domain-model-and-delta.md 的 é 标记），
附 survey 证据；guard 侧白名单/改动不在本 issue 范围，仍由 guards plan / ISS-0031 承载（引用，不重复）。
部分退出理由：本 issue 只覆盖"登记面为空"，登记面已补齐即满足 expected；非 U+03A3 类疑似乱码候选的实体缺陷裁决
仍归 ISS-0040 / guards plan Phase 5，不在本 carrier。
