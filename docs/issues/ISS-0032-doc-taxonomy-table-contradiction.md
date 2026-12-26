---
id: ISS-0032
title: "doc-organization.md 两分类表自相矛盾"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "docs/roadmaps/ 同时出现在 Normative 与 Timeliness 两行；docs/requirements/ 标为 baseline 却有 dated 命名示例；docs/debt-register.md 与 docs/registered-exemptions.md 不属任何目录。"
expected: "「每文档必属一类」的总则与表格一致，且覆盖 AGENTS.md 引用的全部规范文件。"
evidence: "报告 §4.6 G-09；发现编号 G-09。"
links: ["docs/age-guides/doc-organization.md"]
---
处置（2026-12-26，exited (fixed)，承运计划 `docs/plans/standalone/2026-12-26-1610-age-guides-skills-plan.md` Phase 3）：`docs/age-guides/doc-organization.md` 两分类表——`docs/roadmaps/` 移出 Normative 行（仅存 Timeliness 行并注明 stable/undated living status surface）；Naming quick-copy 的 dated requirements 示例替换为 stable-name 基线示例（`docs/requirements/README.md` 本就区分 baseline stable 名与 one-off dated 名）；`docs/debt-register.md` 与 `docs/registered-exemptions.md` 加入 Normative 行。现每份 AGENTS.md 引用的规范文件恰属一类。已冻结。
