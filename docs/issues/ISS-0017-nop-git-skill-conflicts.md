---
id: ISS-0017
title: "nop-git 技能与工作流指南对 worktree 与共享文件提交的规定相反，并携带 Maven 模板内容"
status: exited
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "SKILL.md 写「Default: do not use worktrees」「main branch is the primary workplace」，roadmap-goal-execution.md 写「Each active roadmap executes in its own dedicated worktree…The main checkout stays untouched」；SKILL.md 的「declare and substantiate」共享文件提交法与 helper 的「rejects mixed ownership…no admit and declare path」相反；ib state import / pom.xml / -Dtest= 章节与 MoonBit 仓库无关；篇幅 207 行超出 README 的约 120 行上限。"
expected: "操作技能与规范指南一致，只含本仓可执行的内容。"
evidence: "报告 §4.6 G-04；发现编号 G-04。"
links: ["docs/age-guides/roadmap-goal-execution.md", ".agents/skills/README.md"]
---
处置（2026-12-26，exited (fixed)，承运计划 `docs/plans/standalone/2026-12-26-1610-age-guides-skills-plan.md` Phase 4）：`.agents/skills/nop-git/SKILL.md` 重写为 89 行（README 预算 ~120 内）：worktree 规则与 `roadmap-goal-execution.md` 一致（每 active roadmap 专用 worktree、main 检出不承载执行、worktree+branch 一生命周期），删除「Default: do not use worktrees」「main branch is the primary workplace」与「Concurrent plan execution … single execution」节（fast-mode 指向 `parallel-roadmap-execution.md`）；共享文件规则改为 helper 口径（只带声明交付路径、无 admit-and-declare、不手拆共享文件）；删除全部 Maven/`ib`/`-Dtest=` 模板内容；验证规则改写为本仓真实 runner（`docs/context/project-context.md`）。`grep -nE "mvn|pom\.xml|ib state|-Dtest=" ` 零命中。已冻结。
