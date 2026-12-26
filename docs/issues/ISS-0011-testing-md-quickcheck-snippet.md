---
id: ISS-0011
title: "testing.md §3 的 quickcheck 示例与其下规则互斥且不可编译"
status: exited
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "示例 @quickcheck.check((x : Int32, y : Int32) => x + y == y + x) 逐字编译报 [4013] … expects 1 argument(s), but is given 2；三行之后同一页写「属性必须是单参数」。"
expected: "指南中的规范性代码块有编译证据（lesson 01）。"
evidence: "报告 §2 PC1a/PC1b；examples/audit_probes/pc1a_quickcheck_two_args 与 pc1b_quickcheck_tuple；发现编号 L-01。"
links: ["docs/moonbit-guide/03-engineering/testing.md", "docs/lessons/01-verify-normative-claims-with-the-compiler.md"]
---
Next action: 把示例改为单参或元组写法（PC1b 即修正形，四后端通过）。

## Disposition (exited 2026-12-26)

`fixed`——示例已改为单参元组写法（与 PC1b 修正形一致），与同节「属性必须是单参数」规则互洽。证据：落地文本原样提取探针 `examples/audit_probes/scripts/l01_testing_quickcheck_fixed.sh` 实跑 exit 0（`moon check --deny-warn` + `moon test --target all` wasm/wasm-gc/js/native 各 1/1 通过，2026-12-26）；既有 `pc1b_quickcheck_tuple` 复跑确认基线无漂移。
