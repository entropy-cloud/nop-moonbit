# ISS-0051: 主线 roadmap 日志 slug 文件惯例歧义

- 发现：WI16 开放式审核 F-7（报告 docs/audits/2026/2026-12-28-2600-wi16-data-service-final-open-audit.md）。
- 现象：log-writing 指南规定「roadmap 专属 worktree/分支交付写 12-28-<roadmap-slug>.md」，但本仓主线（同工作树）交付的 roadmap 全部写入共享 docs/logs/2026/12-28.md——指南文本与主线实践边界未明示。
- 载体：登记不修；WI18 复盘时按指南澄清条目处理（主线=共享日期文件；仅平行 worktree 用 slug 文件）或修订指南措辞。
