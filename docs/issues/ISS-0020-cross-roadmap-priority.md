---
id: ISS-0020
title: "十条 roadmap 没有跨 roadmap 优先序，WI37 与 first-batch WI14 的值谱系裁决抢跑"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "Next-Work Selection Rule 在未指名时取「scope best matches the request」的 roadmap，roadmaps/README 又声明「not a global serialization order」；按表序，下一个未勾项是 porting-difficulties WI37，而当前动量在 nop-first-batch。WI37 依赖 enum_vm（WI28），module map 却规定 enum_vm 只在「收敛到 nop-core Value」方案下才作 nop-xlang 来源。"
expected: "冷启动 AI 能从文件推断当前优先 roadmap；原型的依赖不与待裁决的收敛方向冲突。"
evidence: "报告 §4.2 X-04；发现编号 X-04。"
links: ["docs/roadmaps/README.md", "docs/context/ai-autonomy-policy.md"]
---
Next action: 在 roadmaps/README 声明当前优先 roadmap；给 WI37 加 deps 或注记指向 first-batch WI14 的裁决。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
