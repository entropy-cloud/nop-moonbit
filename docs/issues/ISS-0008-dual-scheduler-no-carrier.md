---
id: ISS-0008
title: "moonback 与 postgres.mbt 双调度器互斥（HTTP+DB 同进程不可行）没有任何 carrier"
status: exited
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "08-web-frameworks/11-closeout 裁决「同进程装配不可行」，05-recommended-architecture 把需要 db 的 HTTP 绑定 deferred 并给出三条重开条件，价值分析称之为服务端整栈的前置闸门；六条 nop roadmap 无任一 WI 涉及调度器或进程隔离，而 nop-compatibility-scope §4.1 要求 REST/GraphQL + 事务的边界兼容。"
expected: "结构性前置风险有明确的 carrier 与重开条件。"
evidence: "报告 §4.3 A-05；docs/logs/2026/12-24-web-frameworks.md 的 Dual-scheduler Decision；发现编号 A-05。"
links: ["docs/moonbit-guide/08-web-frameworks/11-closeout.md", "docs/architecture/nop-compatibility-scope.md"]
---
Next action: 在 nop-data-service 或 nop-compat-suite roadmap 立一个 WI（进程隔离原型或跟踪上游调度器统一），并登记套件 http surface 的运行时故事。

Exited（fixed，2026-12-26）：dual-scheduler 互斥的 carrier 落位 `docs/roadmaps/nop-data-service-roadmap.md` WI19（进程隔离原型 + 上游调度器统一跟踪，重开条件承袭 11-closeout §4）；`docs/architecture/nop-compatibility-scope.md` §4.1 登记 `http` surface 运行时故事。载体与证据：`docs/plans/standalone/2026-12-26-1540-compat-architecture-alignment-plan.md` Phase 1。
