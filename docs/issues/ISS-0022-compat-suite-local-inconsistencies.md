---
id: ISS-0022
title: "nop-compat / module map / 难点索引的局部不一致"
status: open
severity: minor
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "recorder README 写 WI18，编号顺延后迁移前基线是 WI19；nop-compat-suite §2.2 的资源清单漏列 inventories/，磁盘骨架也缺该目录；07-porting-difficulties/index.md 停在「35 个 WI，M1–M7」；module map §6.7 表已立项 nop-code 而脚注写「另行立项」；kernel roadmap WI9 把 nop-security 归入数据/序列化 module；反射规范的 INV-F6 定义在 nop-chaos-flux 文档里且无出处；nop-record-netty 不含 Netty 代码却以宿主实现命名。"
expected: "同一事实在各表面一致；索引登记全部 WI。"
evidence: "报告 §4.3 A-08；发现编号 A-08。"
links: ["nop-compat/recorder/nop/README.md", "docs/architecture/nop-compat-suite.md", "docs/architecture/nop-moonbit-module-map.md", "docs/moonbit-guide/07-porting-difficulties/index.md"]
---
Next action: 逐项单行修订；nop-record-netty 在 WI24 立项时裁决改名。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
