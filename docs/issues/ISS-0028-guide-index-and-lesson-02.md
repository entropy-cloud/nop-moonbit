---
id: ISS-0028
title: "moonbit-guide index §3 缺两行；lesson 02 的措辞禁令复发"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "index.md §3 登记表缺 08-web-frameworks/00-index.md 与 01-ecosystem-matrix.md（违反其自身「三者缺一即视为索引不完整」）；08-web-frameworks/00-index.md 保留了 lesson 02 明令替换的「roadmap 勾选由 coordinator 在验收后执行」措辞，指南语料没有任何一处引用 docs/lessons/。"
expected: "索引满足自己的完整性规则；lesson 的规则在后续文档中被遵守。"
evidence: "报告 §4.4 L-08/L-09；发现编号 L-08 L-09。"
links: ["docs/moonbit-guide/index.md", "docs/lessons/02-accept-before-roadmap-tick.md", "docs/moonbit-guide/08-web-frameworks/00-index.md"]
---
Next action: 补两行登记；按 lesson 02 统一措辞；在 dev guide 或 testing.md 引用 lessons。

## Disposition (exited 2026-12-26)

`fixed`——index.md §3 登记表补 `08-web-frameworks/00-index.md` 与 `01-ecosystem-matrix.md` 两行；`08-web-frameworks/00-index.md` 措辞改为「实现先验收，roadmap 勾选由 coordinator 侧流程在验收后执行（accept-then-tick）」；dev guide §6 新增对 `docs/lessons/01`、`docs/lessons/02` 的引用。
