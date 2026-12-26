---
id: ISS-0002
title: "身份层对 Nop 移植零记载，vision 的 non-goals 与 nop roadmap 家族正面冲突"
status: exited
severity: critical
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "project-vision.md 把产品定义为「MoonBit 开发工作台」并把「维护业务领域（无用户/权限/支付/数据删除面）」列为显式 non-goal；requirements 与 design 全文无 \"Nop\"；nop-data-service WI10（nop-auth）与 nop-engines-formats WI18（nop-credential）却要移植权限与授权。"
expected: "vision / requirements / design / README.mbt.md / moon.mod description 描述同一个产品；non-goals 与立项的 roadmap 不冲突；家族级「什么算完成」可判定。"
evidence: "报告 §4.2 X-01；对 docs/requirements/*.md、docs/design/*.md、project-vision.md、README.mbt.md 检索 \"Nop\"（排除仓库名）零命中；发现编号 X-01。"
links: ["docs/roadmaps/README.md", "docs/analysis/2026-12-24-2045-nop-platform-on-moonbit-value-analysis.md"]
---
Next action: 需人工裁决产品定义后一次性改写 vision、product-scope、mvp、app-overview、README.mbt.md、moon.mod description，并补家族级 done 定义（建议以 first-batch 的可测 done 为模板）。

Disposition: `fixed`——产品定位由 owner 裁决为「Nop 的 MoonBit 参考实现 + 生态种子」并已落进身份层（含家族级 done 定义）；证据：`docs/plans/standalone/2026-12-26-1510-identity-owner-docs-rewrite-plan.md` Phase 1。「需人工裁决」标记由 owner 定位裁决 + 该计划 Phase 1 关闭。记录冻结。
