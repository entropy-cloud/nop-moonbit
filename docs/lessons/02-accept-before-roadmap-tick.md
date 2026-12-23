# 02 — 独立验收 accepted 之后才勾选 roadmap

日期：2026-12-23（来源：WI7 closure audit round 1 rejected）

## 规则

Coordinator 在 roadmap 交付 payload 中勾选 WI 前必须满足两个条件之一，且全文措辞一致：

1. **先审计后勾选**：独立 closure auditor 给出 accepted 结论后，coordinator 再执行 roadmap tick（tick 本身因 digest 归一化可在 snapshot 前后落，但事实顺序必须是 accepted 之后）。
2. **或统一措辞**：若沿用「snapshot 前固化 tick」的流程纪律（digest 归一化允许），则 plan / index / 日志中所有「roadmap 勾选由 coordinator 验收后执行」类措辞必须同步改为「tick 属 coordinator 职责、随 payload 固化；审计若 reject 则回退」——禁止「已 tick + 文档说未 tick」并存的内部矛盾。

## 背景

WI7 审计 round 1 因 payload 内 roadmap 已 `[x]` 而 plan/index/日志措辞声称「验收后执行」被 reject。WI1–WI6 采用相同 tick 时序但未被质疑——说明该矛盾是否被抓取决于审计者对措辞一致性的敏感度，属于可重复的流程风险。

## 正确做法

- 推荐顺序：执行 → 验证 → snapshot → 审计 → accepted → coordinator tick →（如需）重 snapshot（tick 被 digest 归一化，收敛不受影响）→ commit。
- 收到 rejected 时：先回退 tick，处置 findings，重 snapshot，再提交 round 2 审计。

## 证据

`docs/plans/porting-difficulties/2026-12-23-0820-wi7-no-reflection-plan.md`（Closure 记录）、`docs/logs/2026/12-23-porting-difficulties.md` WI7 闭环条目。
