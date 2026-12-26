---
id: ISS-0027
title: "模块元数据卫生：多余依赖、改名混入 docs 提交、README 标题与嵌套模块的 org 不一致"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "根 moon.mod 导入 moonbitlang/x@0.5.10 却只有嵌套模块 examples/registry 使用；模块名 nop/nop-moonbit → entropy-cloud/nop-moonbit 的改名发生在 docs(age) 提交里（受保护区域）；README.mbt.md 标题仍是 nop/nop-moonbit；examples/registry/moon.mod 仍是 nop/registry-example。"
expected: "moon.mod / README / 嵌套模块命名一致，受保护区域变更经计划留痕。"
evidence: "报告 §4.4 L-06；git log -p -- moon.mod；发现编号 L-06。"
links: ["moon.mod", "README.mbt.md", "examples/registry/moon.mod"]
---
Next action: plan-first：移除多余依赖、统一 org、更新 README 标题。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
