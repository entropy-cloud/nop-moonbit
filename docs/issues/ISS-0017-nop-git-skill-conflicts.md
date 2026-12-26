---
id: ISS-0017
title: "nop-git 技能与工作流指南对 worktree 与共享文件提交的规定相反，并携带 Maven 模板内容"
status: open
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
Next action: 删除 Maven 章节；worktree 与共享文件两条规则改为与 roadmap-goal-execution.md 一致的措辞或显式声明例外。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
