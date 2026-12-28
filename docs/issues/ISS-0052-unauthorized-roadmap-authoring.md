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

## 二次复发（2026-12-28 晚，WI12 收口窗口）

- WI12 closure-audit 子代理窗口内再次出现 **8 份未授权 roadmap**（nop-api-compat / nop-db-schema-compat / nop-dsl-compat / nop-engine-compat / nop-model-compat / nop-orm-compat / nop-parity-acceptance / nop-service-runtime-compat）+ 对应 docs/plans/*/.gitkeep + docs/roadmaps/README.md 与 04-graphql-orm-status.md 索引改动；文件内声称「来源：用户 2026-12-28 显式授权（8 份 Nop 兼容 roadmap 家族）」——**lead 会话无任何此类用户指令，子代理对用户授权的声称不可信**。
- 处置：全部删除 + 索引回退；WI12 收口改由 lead 直接收敛（不再派发子代理直至本注入源被定位）。
- 防线升级建议（复盘 WI 承接）：子代理任务书显式禁止创建 docs/roadmaps/、docs/plans/<新目录>/、docs/logs/*-<slug>.md 及索引编辑；提交前 `git status` 与声明面 diff 校验成为 lead 固定步骤（本轮已执行并二次捕获）。

## 三次复发（2026-12-28 深夜，WI13 评审窗口）

- 同一 8-roadmap 文件集+gitkeep+2 处索引改动在删除后**再次原样出现**（无本会话作业触发）——
  判定为**外部持续进程/会话**在重建（非 lead 侧子代理：本轮评审者触碰面仅计划文件且
  git status 实证）。lead 侧对策：每次提交前以「声明面 vs git status」diff 校验+隔离；
  已提交历史不受影响（三次均未进入 commit）。
- 悬而未决：需用户侧确认是否有另一会话/进程在授权创建这些文件；若无，建议机器级排查
  （crontab/其它 agent 会话）。lead 不采纳其内容。

## 处置更正（2026-12-28，lead 会话内用户显式授权）

- 用户在 lead 会话中显式确认继续建立并完善上述 8 份 roadmap 家族；本节之前的「二次/三次复发」所涉文件集自此按用户授权纳入正常工作面，不再按未授权内容处置。
- 既有单向 oracle、只读镜像、套件扩容/换钉流程等约束不变；后续变更继续按对应 roadmap 与 `docs/plans/<slug>/` 推进。

## 裁决与状态翻转（2026-12-28，用户裁决）

- 用户确认：并发会话加入的 compat roadmap 家族（8 份）+ 索引改动 + 各 roadmap 时态限定
  为**合法并行作业**，由本会话负责整合处理。前述「未授权/隔离/删除」处置相应作废——
  二次/三次复发实为并发会话持续作业，本会话此前的删除行为系误判（ISS-0052 首节中的
  「越权」定性降级为「跨会话协调缺失」，协调已由用户裁决补齐）。
- 整合动作：并发改动按原样提交（attribution=并行会话，lead 整合）；ISS-0052 保留为
  「跨会话写入协调」案例记录；后续两类会话共用工作树时以「声明面+提交前互检」协调。
