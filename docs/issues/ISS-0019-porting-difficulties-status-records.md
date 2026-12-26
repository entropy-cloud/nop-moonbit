---
id: ISS-0019
title: "porting-difficulties：已勾 WI 无 plan、roadmap 内嵌过期「完成总结」、回执与 audit-rounds 失真"
status: exited
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "WI36 与 WI39 已勾，docs/plans/ 下无对应计划，验收回执只在 docs/audits 的设计评审里；roadmap 内有「## 完成总结（2026-12-24，WI35 验收中——…WI35 勾选后由 coordinator 校准）」且校准未执行；frontmatter audit-rounds: 0 与已消费的深度审计不符；Deep Audit Record 的 findings=major:3 minor:6 不是规定的 none|items 且无配对 dispatch 行。"
expected: "tick 的前置是有 plan 回执；roadmap 不含 changelog 节；frontmatter 与回执一致。"
evidence: "报告 §4.7 S-02；发现编号 S-02。"
links: ["docs/roadmaps/porting-difficulties-roadmap.md", "docs/age-guides/roadmap-authoring.md"]
---
处置（2026-12-26，exec-s01，fixed，per `docs/plans/standalone/2026-12-26-1520-status-truth-receipts-plan.md` Phase 2，路线 (a)）：WI36/WI39 设计评审结论以合法配对回执（dispatch + accepted findings=none + verbatim provenance 续行，dispatch 行标注历史重建）记入 roadmap `## Deep Audit Record`（id `#audit-2026-12-26-wi36-reflect-spec-1-de809ce7`、`#audit-2026-12-26-wi39-comment-meta-1-f2ab5d85`）；`findings=major:3 minor:6` 行改合法 `findings=items` 语法并补同 id dispatch 行；`## 完成总结` 节删除（内容权威在 `docs/logs/2026/12-23-porting-difficulties.md`，Deferred 清单指针已在该日志 WI35 条目）；frontmatter `audit-rounds: 0 → 1`（只计 WI34 mission 级深度审计 1 轮；WI36/WI39 为 per-WI 设计评审，按 `docs/age-guides/roadmap-authoring.md` 定义不计入）。验证：`node tools/plan-status.mjs --roadmap docs/roadmaps/porting-difficulties-roadmap.md` exit 0（38/42）；`grep -n "findings=" …` 每行均 `findings=none|items`。已冻结。
