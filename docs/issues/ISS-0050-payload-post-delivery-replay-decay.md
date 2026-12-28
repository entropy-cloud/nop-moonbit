# ISS-0050: 计划 payload 交付后不可重放（replay decay）

- 发现：WI16 开放式审核 F-3（wi16ds-open-auditor，报告 docs/audits/2026/2026-12-28-2600-wi16-data-service-final-open-audit.md，HEAD fb02a3b）。
- 现象：8 个已交付 plan 的 snapshot payload 在交付后不再可重放——WI1 硬失败（路径集含后已删除的 modules/nop-eql/src/driver.mbt）、WI12 漂移（共享文件后续编辑致 21f29bfd≠c04a7e12）；「git payload check still required」成为全部 plan 的常态态。
- 根因：payload 锚定工作树内容而非 commit；收口后共享文件（log/module map）继续演进。
- 载体：登记不修（工具 backlog：commit-plan 落地时把最终 payload/路径集快照持久化到 plan 或 tag，使「git payload check」可对 commit 静态重放）。
- 关联：lesson 10（自指面收敛流）；ISS-0044 家族（本 roadmap 8 交付零新实例）。
