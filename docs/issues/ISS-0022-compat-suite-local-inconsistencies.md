---
id: ISS-0022
title: "nop-compat / module map / 难点索引的局部不一致"
status: exited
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

Exited（fixed，2026-12-26）：8 项逐项落地——recorder README WI19、suite §2.2 补 `inventories/`、磁盘 `nop-compat/suite/inventories/` 骨架+README、难点索引计数重校（42 WI，M1–M9）、module map §6.7 脚注矛盾消除、kernel WI9 归类措辞修正、INV-F6 补出处链接、`nop-record-netty` 命名注记（改名本身按注记在 WI24 立项时裁决，非本 issue 遗留义务）。载体与证据：`docs/plans/standalone/2026-12-26-1540-compat-architecture-alignment-plan.md` Phase 4。
