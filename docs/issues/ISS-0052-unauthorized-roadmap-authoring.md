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

## 追加节（2026-12-28，WI10 开放式审核 nef10-open-auditor P1-2/P3-1 修正）

1. **「pre-commit 拦截」为未验证反事实，勘误**：越权文件从未到达 commit（人工拦截）；
   且 hook 亦拦不住——`docs/plans/*.md` glob 不跨目录（不匹配 `docs/plans/nop-parity/README.md`），
   roadmap 分支在 hook 中为 informational，logs 未覆盖。真实防线 = 人工复核 + plan-status
   的 non-ledger 检查仅对已入 docs/plans/<dir>/README.md 形生效。
2. **遗留越面编辑（P1，WI11 修正）**：commit `06a63c4`（WI9 修复提交本身）把已删除的
   `nop-parity-roadmap.md` 指针写入 module map §ORM 规划口径段（`git log -S` 实证为该
   commit 引入，机制=WI9 提交时 `git add -A` 把越权 actor 留在同文件的其它 hunk 一并
   带入）——HEAD 上 check-doc-references exit 1，WI9「门禁复跑 exit 0」回执证伪。
   WI11 已修正：该段改为以 `docs/architecture/nop-compatibility-scope.md` 为唯一口径锚。
3. **erratum**：WI8 冻结报告（2026-12-28-3400）L75 曾引用已删 `12-28-nop-parity.md` 为
   合法落位——该引用随本追加节作废（冻结报告不改，ISS-0044 先例）。
4. **防线缺口**：无子代理禁止起草 roadmap 的 autonomy 硬规则、无 lesson/guard 晋级
   （Hard Rule 9 待复盘 WI 承接：候选=「子代理触碰面必须显式枚举 + 提交前
   `git log -S <新增引用串>` 扫描」）。
