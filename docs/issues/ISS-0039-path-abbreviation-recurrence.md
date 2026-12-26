---
id: ISS-0039
title: "同一错误模式三度复发而未晋升为 lesson / check"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "「…/ 路径缩写导致 check-doc-references 失败」在 12-22 日志、第六轮与第七轮 guide 审计中重复出现，docs/lessons/ 无对应条目，也没有检查脚本。"
expected: "重复出现的错误按 AGENTS.md Hard Rule 9 晋升。"
evidence: "报告 §4.7 S-07；docs/logs/2026/12-22-moonbit-guide.md 的 Repeat 条目；发现编号 S-07。"
links: ["docs/lessons/README.md", "docs/logs/2026/12-22-moonbit-guide.md"]
---
Disposition: `exited` — `routed → docs/plans/standalone/2026-12-26-1620-records-hygiene-plan.md`（Phase 2 已落地）。
2026-12-26 执行记录：lesson `docs/lessons/04-doc-paths-are-written-in-full.md` 已按
`docs/age-guides/lesson-writing.md` detailed register 落盘并登记进 `docs/lessons/README.md`；
晋升阶梯评估完成——本 rung 不新增 `docs/skills/common/` 提示（规则是已有门禁
`check-doc-references` 强制的机械纪律，提示只会复述 lesson + 门禁），check 脚本 rung 归
ISS-0031 / guards plan 承载（引用，不重复）。部分退出理由：lesson + rung 评估部分在此退出；
guard 侧 `.../` 检测仍由 ISS-0031 携带进度。
