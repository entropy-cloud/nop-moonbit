---
id: ISS-0026
title: "dev guide / 指南的四处精度问题（G26 边界、experimental 选项、wbtest 导入、派生 impl 的 extend）"
status: exited
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "PC3a：{ } 作函数实参时通过，G26 表述过宽；PC4：不写 allow-experimental-packages 直接导入 core/async 也能通过，三处口径不一；dev guide §6 的 async test 导入位置漏了 for \"wbtest\"；PB5a：派生 impl 仍需 extend 才有点语法，G6 只讲手写 impl。"
expected: "规则写明适用边界并附编译证据。"
evidence: "报告 §2 PA5c/PC3*/PC4/PB5a；examples/audit_probes 的 pc3*、pc4*、pb5_derive_builtin；发现编号 L-03 L-04 L-05 L-11。"
links: ["docs/architecture/moonbit-dev-guide.md", "docs/references/moonbit-guide-verification.md"]
---
Next action: 更新 dev guide G6/G26 与 §6、async-and-concurrency.md、testing.md 的对应句子。

## Disposition (exited 2026-12-26)

`fixed`——G26 规则句与映射表改为带边界表述（实参位置 `{}` 合法，引用 `examples/errors/errors.mbt`）；§6 异步测试行补 `for "wbtest"`；G6 补派生 impl 亦需 `extend`（L-11a）；`for a, b in xs` 首变量为下标（L-11b）入 dev guide；async-and-concurrency.md 与 testing.md 的 `allow-experimental-packages` 句改为实测口径（非必需）。证据：pc3a（实参 `{}` 通过）exit 0、pc3b（负例 `ambiguous_braces`）按基线 exit 1、pc4 exit 0、pb5_derive_builtin exit 0、新增 `scripts/l11b_for_pair.sh` 四后端 exit 0（2026-12-26）。
