---
id: ISS-0013
title: "20 份移植难点文档的 [V] 验证包位于被 gitignore 的 _tmp/ 且已不存在"
status: exited
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "07-porting-difficulties 各文档 §5 把验证包指向 _tmp/<topic>-scratch/（独立 moon 包，gitignore，不入库）；_tmp/ 现只剩 docs-garbled-check/，内联代码是含桩函数的节选，本身不可编译。"
expected: "每个 exit criterion 的证明留在仓库内、可复跑（AGENTS.md Hard Rule 1；plan guide「proof in the repo」）。"
evidence: "报告 §4.5 R-01；examples/audit_probes 展示了入库探针的做法（PC1a/PC2a 即「看似正确的片段其实编译不过」的实例）；发现编号 R-01。"
links: ["docs/moonbit-guide/07-porting-difficulties/index.md", "docs/age-guides/plan-authoring-and-execution.md"]
---
Next action: 把验证包迁入仓库（examples/prototypes/ 或文档同级 verify/ 包）并让每份文档 §5 指向入库路径；新增计划把 [V] 证据路径写进 verify 绑定。

## Disposition (exited 2026-12-26)

`fixed`——20 个 [V] 验证包已迁入 `examples/prototypes/porting_verify/`（根 moon.mod 内的包，桩函数重建为最小可编译实现，每包 README 登记重建依据与缺口），20 份难点文档 §5/[V] 段全部指向入库路径与逐包复跑命令。证据：`grep -rn "_tmp/.*-scratch" docs/moonbit-guide/07-porting-difficulties/` 零命中；20 包逐包 `moon check --deny-warn` 0 告警、`moon test --target all` 四后端全绿（合计 157 个内联测试，2026-12-26 实跑）。Carrier：docs/plans/standalone/2026-12-26-1550-guide-language-facts-plan.md Phases 3–5。
