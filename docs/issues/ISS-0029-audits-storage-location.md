---
id: ISS-0029
title: "审计记录存储位置四种口径，外加一个空的 docs/audits/2026/ 目录"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "doc-organization.md 与 audit-execution.md 规定 docs/audits/{year}/；docs/audits/README.md 给扁平示例名；AGENTS.md 文档地图写 docs/audits/（同行却写 docs/logs/{year}/）；现实是 4 份扁平记录加一个空的 2026/ 目录。"
expected: "只有一个存储口径，且与现实一致。"
evidence: "报告 §4.6 G-06；发现编号 G-06。"
links: ["docs/age-guides/audit-execution.md", "docs/age-guides/doc-organization.md", "docs/audits/README.md"]
---
处置（2026-12-26，exited (fixed)，承运计划 `docs/plans/standalone/2026-12-26-1610-age-guides-skills-plan.md` Phase 2）：存储口径统一为 `docs/audits/{year}/`——`docs/audits/README.md` 推荐文件名改 `{year}/` 形式，与 `audit-execution.md` Filename Guidance、`doc-organization.md` Volume Partitioning 一致；4 份扁平记录机械迁移入 `docs/audits/2026/`（2026-12-21-closure-audit、2026-12-22-moonbit-guide-audit、2026-12-24-porting-difficulties-deep-audit、2026-12-26-reflection-metadata-design-review），入站引用全部机械更新，`node tools/check-doc-references.mjs` exit 0。真实约束：第 5 份扁平记录 `2026-12-26-comment-metadata-design-review.md` 本计划不迁——其入站引用面含受保护在途 WI40 计划 prose、并发 1520 计划 prose、不可改写的追加日志与冻结分析报告（unwritable reference surfaces，非守卫失败）；后继义务记录于承运计划 `## Deferred But Adjudicated`。另一份新增扁平记录 `2026-12-26-wi40-docmeta-closure-audit.md` 归 WI40 计划所有，同受其后继迁移。已冻结。
