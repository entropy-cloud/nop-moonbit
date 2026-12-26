---
id: ISS-0004
title: "ai-autonomy-policy 把权限面标为「本项目不涉及」，并含不可判定的 backlog 条件"
status: exited
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "Protected Areas 行「支付 / 数据删除 / 鉴权权限 | none（本项目不涉及）」，而 nop-data-service / nop-engines-formats 已立项权限与授权 module；「for backlog-selected work, the backlog row is ready」在本仓无 backlog 可查；autonomy 标签被要求标在 backlog/roadmap 工作项上，但 roadmap 又声明不承载 autonomy 列。"
expected: "受保护区域表与实际工作方向一致；「AI may proceed」的每条条件都可在仓内判定；autonomy 标签有规定的书写位置。"
evidence: "报告 §4.2 X-02；docs/context/ai-autonomy-policy.md 与 docs/age-guides/roadmap-authoring.md 的原文对照；发现编号 X-02。"
links: ["docs/roadmaps/nop-data-service-roadmap.md"]
---
Next action: 人工把权限面改为受控行；删除或改写 backlog 与 payment 残留；规定 autonomy 标签在 roadmap 工作项上的 sanctioned 元数据槽位。

Disposition: `fixed`——Protected Areas 权限面改为 plan-first 受控行、backlog 条件删除、autonomy 标签槽位（`autonomy: <label>` 行内注记）已有明文规定；证据：`docs/plans/standalone/2026-12-26-1510-identity-owner-docs-rewrite-plan.md` Phase 2。记录冻结。
