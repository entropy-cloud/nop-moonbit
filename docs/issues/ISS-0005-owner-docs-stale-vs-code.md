---
id: ISS-0005
title: "owner docs 滞后于已提交代码：system-baseline / module-boundaries / project-context / codebase-map / feature-inventory"
status: exited
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "system-baseline 写「Data access approach: none」，moon.mod 却导入 postgres、rabbita、moonback；module-boundaries 写「cmd/main is the only executable package」且 examples 只允许依赖 src/lib 与 core，实际 examples/web 有 4 个可执行包并依赖 mooncakes；project-context 写「Database/model source: none」「E2E: none」并漏勾 docs/analysis；codebase-map 缺 nop-compat、examples/web、examples/prototypes、parser_walkthrough；feature-inventory / mvp / product-scope 仍把已交付的 G21 列为 deferred。"
expected: "owner docs 描述当前已提交的基线；freshness 标记与内容一致。"
evidence: "报告 §4.2 X-03；moon.mod 的 import 历史（3b36488 / dec0644 / 4703e6a / 4f0189c）；发现编号 X-03。"
links: ["docs/architecture/system-baseline.md", "docs/architecture/module-boundaries.md", "docs/context/project-context.md", "docs/context/codebase-map.md"]
---
Next action: 一个文档同步切片内逐项更新；可并入 ISS-0002 的身份层改写。

Disposition: `fixed`——system-baseline / module-boundaries / project-context / codebase-map / feature-inventory 五个 stale 面已逐项与 live tree 对齐；证据：`docs/plans/standalone/2026-12-26-1510-identity-owner-docs-rewrite-plan.md` Phase 3。记录冻结。
