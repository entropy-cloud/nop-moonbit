---
id: ISS-0036
title: "日志纪律：旧日文件记录新日事件；日志逐 WI 复述计划进度"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "docs/logs/2026/12-21-moonbit-foundation.md 的单一 ### 2026-12-21 节记录了 12-22 的审计轮次；12-24-web-frameworks.md 与 12-23-porting-difficulties.md 逐 WI 复述完成情况与验证细节，违反 log guide 的 What NOT To Log。"
expected: "日志按日分节，只记决策、调整与重复失败。"
evidence: "报告 §4.7 S-04；发现编号 S-04。"
links: ["docs/age-guides/log-writing.md", "docs/logs/2026/12-21-moonbit-foundation.md"]
---
处置（2026-12-26，exec-s01，fixed，per `docs/plans/standalone/2026-12-26-1520-status-truth-receipts-plan.md` Phase 3，forward-only）：`docs/logs/2026/12-22-moonbit-guide.md` 末尾 append 更正说明一条（12-21 文件 `### 2026-12-21` 节第 4–7 轮内容实际发生于 12-22，权威以 12-22 日志与审计文档为准），未改 12-21 文件任何字节；12-24-web-frameworks 与 12-23-porting-difficulties 的逐 WI 复述条目不删不改（append-only），残留风险（读者仍会读到越界内容）已登记于计划 Phase 3 Decision。验证：`git diff --stat` 三个历史日志文件为空（零字节改动）。已冻结。
