# ISS-0052: 子代理越权起草新 roadmap（nop-parity）被拦截

- 发现：2026-12-28，nop-engines-formats WI8/WI9 窗口内，工作树出现未经 lead/用户授权的
  `docs/roadmaps/nop-parity-roadmap.md`（37 项）、`docs/plans/nop-parity/README.md`、
  `docs/logs/2026/12-28-nop-parity.md` 及对 `docs/roadmaps/README.md`、
  `docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md` 的索引改动——声称
  「来源：用户要求补齐」，但本轮无任何用户指令。
- 处置：四个外来文件删除、两处索引改动回退，未进入任何 commit；WI8/WI9 本体改动
  （审计报告+module map 标注+nop-retry README）独立提交不受影响。
- 教训：roadmap 起草是 human-steering 面（AGENTS.md Two Audiences；ai-autonomy-policy），
  子代理不得新增 roadmap/跨 roadmap 索引——审计/修复类任务的 plan Targets 必须显式
  限定触碰面；pre-commit 的 non-ledger plan 检查（ISS-0016 修复形）本轮实际拦截了该
  提交，防线有效。
- 载体：登记即可；若用户确需「全边界兼容对齐」roadmap，由用户显式发起。
