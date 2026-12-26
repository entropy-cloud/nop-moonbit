---
id: ISS-0009
title: "ORM 裁决两处相反且无取代链：采用 moonorm 不自研 vs 规划自研 nop-orm / nop-dao"
status: open
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "08-web-frameworks/04-graphql-orm-status 写「需要全功能 ORM 时正确动作是采用 moonorm…不是自研」，nop-moonbit-module-map 规划自研 nop-orm / nop-dao，两处都没有注明取代关系。"
expected: "同一问题只有一个现行裁决，被取代的裁决有指针。"
evidence: "报告 §4.3 A-06；发现编号 A-06。"
links: ["docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md", "docs/architecture/nop-moonbit-module-map.md"]
---
Next action: 给 04-graphql-orm-status 加「被 Nop 兼容目标取代」注记，并在 module map 登记否决理由。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
