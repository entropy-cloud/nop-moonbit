---
id: ISS-0012
title: "xlang-porting.md 的 L1 AST 枚举整块解析失败"
status: exited
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "构造器位置参数写了字段名（Binary(op : BinaryOp, …)）并使用尾部 } derive(Debug)；逐字编译报 Parse error, unexpected token :。该块是 XLang 移植路线的第一块代码。"
expected: "同 ISS-0011。"
evidence: "报告 §2 PC2a/PC2b；examples/audit_probes/pc2a_xlang_enum_verbatim 与 pc2b_xlang_enum_corrected；发现编号 L-02。"
links: ["docs/moonbit-guide/01-parsing/xlang-porting.md", "docs/architecture/moonbit-dev-guide.md"]
---
Next action: 按 G7 改写为 label~ 字段 + 前置 #derive(Debug)（PC2b 即修正形）。

## Disposition (exited 2026-12-26)

`fixed`——L1 AST 块已改为 `label~` 标签字段 + 块前独立 `#derive(Debug)`（与 PC2b 修正形一致），块下规则列表保持自洽。证据：落地文本原样提取探针 `examples/audit_probes/scripts/l02_xlang_enum_fixed.sh` 实跑 exit 0（wasm/wasm-gc/js/native 四后端 `moon check --deny-warn`，2026-12-26）；既有 `pc2b_xlang_enum_corrected` 复跑确认基线无漂移。
