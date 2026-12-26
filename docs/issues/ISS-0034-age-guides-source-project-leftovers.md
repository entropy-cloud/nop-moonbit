---
id: ISS-0034
title: "age-guides 残留源项目内容与无定义术语"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "parallel-roadmap-execution.md 含 pnpm / vite 端口分配与「the mission-driver web dashboard does this already」；roadmap-goal-execution.md 的 rawStatus、engine、mission-default、consumer 词汇在本仓无定义。违反 age-guides 的 project-independent 定位。"
expected: "age-guides 只含项目无关的方法。"
evidence: "报告 §4.6 G-11；发现编号 G-11。"
links: ["docs/age-guides/parallel-roadmap-execution.md", "docs/age-guides/roadmap-goal-execution.md"]
---
处置（2026-12-26，exited (fixed)，承运计划 `docs/plans/standalone/2026-12-26-1610-age-guides-skills-plan.md` Phase 5）：`docs/age-guides/parallel-roadmap-execution.md` 的 Per-Worktree Dev-Server Port 节删除 pnpm/vite/`node tools/dev-port.mjs`/`~/.age/dev-port-registry.json`/`AGE_DEV_PORT`/mission-driver dashboard 等源项目机制，保留项目中性规则（fast mode 下每 worktree 自有端口、不验证他 worktree 实例、清理 stale server）；`docs/age-guides/roadmap-goal-execution.md` 词汇修复——`rawStatus` 句改白话（the plan's recorded frontmatter status）、consumer 首次出现处一次性定义（由 `tools/consumer-ledger.mjs` 门控 AGE 方法的仓库）、mission 默认词汇改 plan-guide defaults、Backend Boundary 的 engine 内联定义（drives plan stages 的 automation backend），规则语义不变。`grep -nE "rawStatus|mission-default|pnpm|vite|dev-port-registry|mission-driver"` 两文件零命中。已冻结。
