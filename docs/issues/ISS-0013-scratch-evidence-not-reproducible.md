---
id: ISS-0013
title: "20 份移植难点文档的 [V] 验证包位于被 gitignore 的 _tmp/ 且已不存在"
status: open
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

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
