---
id: ISS-0038
title: "web-frameworks 的 plans 目录 slug 与 roadmap 不一致"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "roadmap 文件是 moonbit-web-framework-roadmap.md，plans 目录却是 docs/plans/web-frameworks/（mission: web-frameworks）；行标签 W1–W11 偏离 WI<n> 惯例；roadmap 无 Deep Audit Record 节。"
expected: "plans 子目录名与 roadmap slug 一致。"
evidence: "报告 §4.7 S-06；发现编号 S-06。"
links: ["docs/roadmaps/moonbit-web-framework-roadmap.md", "docs/plans/web-frameworks/"]
---
处置（2026-12-26，exec-s01，fixed as recorded decision，per `docs/plans/standalone/2026-12-26-1520-status-truth-receipts-plan.md` Phase 4 Decision (a)）：不改名——入站引用扫描（`grep -rn "plans/web-frameworks" docs/ tools/`）证实 11 份已完结计划的 payload 回执 paths、`docs/logs/2026/12-24-web-frameworks.md` 指针与 guide 文档 Related 行均依赖现路径，改名断裂成本高于收益；映射说明已落 `docs/roadmaps/README.md`（`moonbit-web-framework-roadmap.md` ↔ `docs/plans/web-frameworks/`，mission: web-frameworks；W1–W11 为该 roadmap 历史标签形态，偏离 `WI<n>` 惯例登记为残留）。验证：`node tools/check-doc-references.mjs` exit 0。已冻结。
