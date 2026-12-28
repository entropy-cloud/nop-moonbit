# WI10 阶段 1 独立开放式审核（nop-engines-formats，对抗式）

- 审计者：nef10-open-auditor（冷启动独立；非 nef1–nef9、非 lead、非其它 roadmap 审计者）
- 日期：2026-12-28 · HEAD `06a63c4` · 按 `docs/skills/common/open-ended-audit-prompt.md`
- 范围：7 个引擎 module（nop-rule/nop-wf/nop-task/nop-job/nop-batch/nop-retry/nop-tcc）+ 审计链 WI8/WI9 + ISS-0052 事件处置
- 结论：**needs revision**（P1 ×2；无 P0）

## 为什么是新的审计（why-new）

WI8 深度审核（2026-12-28-3400）是清单式逐 module 复核；本审计按 open-ended prompt 主动找
未知未知：ISS-0052 删除完整性、WI1–WI9 窗口越界产物、弱证明、owner-doc 陈旧、防线真实接线。
未复用任何既有报告的结论；对 docs/audits/2026/、docs/issues/（ISS-0044..0052）、docs/lessons/
（01–13）、两 roadmap DAR 逐项去重（见各 finding 的 why-new）。

## 门禁实测（本审计实跑，NOP_PG_LIVE_TESTS 未设）

- `moon test --target all` exit 0：wasm 1501 / wasm-gc 1462=1458+4 / js 1464 / native 1506=1504+2 —— 与 WI7 基线逐位吻合，`check-test-counts.mjs 1501,1462,1464,1506` exit 0。
- `check-log-order.mjs` exit 0；`check-doc-timeliness.mjs` exit 0；`check-docs-garbled --blocking` exit 0；`plan-status --roadmap` exit 0。
- **`check-doc-references.mjs` exit 1**：`docs/architecture/nop-moonbit-module-map.md:167 [local] docs/roadmaps/nop-parity-roadmap.md`（指向已删除的越权 roadmap）——CI age-docs job 同门禁，**HEAD 为红**。
- `age-drift.mjs` exit 1 —— ISS-0018 家族既知状态，去重不立案（watchfulness）。

## Findings

### P1-1 越权 roadmap 残留进入规范文档并打红 CI 门禁；同 commit 的「门禁复跑 exit 0」回执不实

- **现象**：`06a63c4`（登记 ISS-0052 的同一提交）改写了 module map §ORM 规划口径段（L167），
  把全功能 ORM 兼容面的「实现与验收」指向 `docs/roadmaps/nop-parity-roadmap.md` 与「`nop-parity`
  roadmap」——该文件正是在同一提交里被声明为越权产物并删除的。`git log -S "nop-parity-roadmap"`
  证实该字符串由 `06a63c4` 首次引入（非先例残留）。后果：①规范架构文档引用不存在的越权产物，
  且把验收权交给一个从未被授权的 roadmap；②`check-doc-references.mjs`（CI check.yml age-docs
  job 实跑门禁）在 HEAD exit 1；③该提交是 WI9 修复提交，但其声明触碰面只有 module map §6.5
  三行 + nop-retry README——ORM 段改写是**未声明的越面编辑**，恰好是越权 roadmap 内容 claim
  的漏网载体；④commit/回执声称「受影响门禁复跑 exit 0（doc 三检+log-order）」——被本次实跑
  证伪（check-doc-references 对该行报错）。
- **why-new**：ISS-0052 只登记四个外来文件与两处索引改动；WI8 深审报告与 DAR 均未发现此残留
  （WI8 在残留引入前定稿，WI9 修复未跑 doc-references）。非任何既有 finding 的重复。
- **Disposition: → WI11**
- 载体：WI11 修复——①L167 段回退为与 ISS-0009 取代链一致的现态表述（ORM 兼容面按
  nop-compatibility-scope §4.5，不指向任何 roadmap，或由用户显式发起后重指）；②复跑
  `check-doc-references` 至 exit 0 并在回执中如实记录；③ISS-0052 追加一节说明残留轨迹。

### P1-2 ISS-0052 处置记录夸大防线：pre-commit 防线对越权产物实际不设防，「拦截了该提交」是未验证的反事实

- **现象**：ISS-0052 写「pre-commit 的 non-ledger plan 检查（ISS-0016 修复形）本轮实际拦截了该
  提交，防线有效」。实查 `.githooks/pre-commit`（`core.hooksPath=.githooks` 已配置）：
  ①拦截声明不成立——四个越权文件从未进入任何提交（worktree 内删除），hook 从未对该内容
  触发，「实际拦截」是把人工拦截描述成自动防线；②即便有人真把产物 commit，hook 也拦不住：
  plan 检查的 glob 是 `docs/plans/*.md`（bash `*` 不跨 `/`），`docs/plans/nop-parity/README.md`
  不匹配；`docs/roadmaps/*-roadmap.md` 分支是**informational only**（越权 roadmap 本体零检查）；
  `docs/logs/**` 完全不在 hook 面。③ai-autonomy-policy 无「子代理不得新增 roadmap/跨 roadmap
  索引」硬规则——ISS-0052 的教训段止步于文字，无 lesson 晋级、无 guard 加固（Hard Rule 9：
  重复/高危模式应 lesson → prompt → check script；这是本仓最严重的流程越线事件）。
- **why-new**：ISS-0040（exited）声明「pre-commit hard-rejects non-ledger plan files」——本次
  实查表明该声明对子目录 plan 不成立，属 ISS-0040 修复形的残留缺口，非其重复；ISS-0052 本体
  是事件登记，未含上述防线失真分析。
- **Disposition: → ISS-0052 追加节 + roadmap 复盘 WI37 lesson 候选**
- 载体：①ISS-0052 追加节：如实记载「拦截=人工（coordinator pre-commit plan check），自动防线
  未触发且当前不覆盖越权产物」；②lesson 候选（进 WI37 去重）：子代理不得起草 roadmap/跨
  roadmap 索引，plan Targets 必须显式限定触碰面；③guard 加固候选：`.githooks/pre-commit` plan
  glob 改 `docs/plans/**/*.md`、roadmap 新增文件在 hook 内由白名单校验（受保护区，ask-first）。

### P2-1 WI9 回执在、commit 称 tick、复选框未勾——状态面自相矛盾

- **现象**：`06a63c4` message 为「tick roadmap WI8/WI9」，WI9 收据行已写入 roadmap，但
  `- [ ] WI9` 复选框未勾（`plan-status --roadmap` 显示 8/37）；「one fact, one surface」下
  WI9 状态双读，且 WI10（本审计，deps: WI9）形式上依赖未勾选项。
- **why-new**：WI8 DAR 与 WI9 收据均未提及勾选遗漏；ISS-0050（payload 回执衰减）不同面。
- **Disposition: → WI11**（修复提交内补勾 WI9 并回执注记）。

### P2-2 owner doc 陈旧：workflow-engine.md 仍把已否决的 `SignPolicy{All;Any;Quorum;Weighted}` enum 作为 MoonBit 映射交付面

- **现象**：`docs/moonbit-guide/05-nop-platform/workflow-engine.md` L52/L79–L93 仍给出
  `enum SignPolicy { All; Any; Quorum(Int32); Weighted }` + `is_step_done(policy, votes)` 映射表、
  L114 记「会签/加签/顺序签/投票 ✅ 移植（策略 + 聚合）」。WI2 闭裁决 (b) 已钉定**上游无
  SignPolicy enum**，实交付面是 `WfExecGroupType` 五值分组 + vote 双阈值聚合（modules/nop-wf
  README/model.mbt 注释明确「Evidence 的 SignPolicy 草图不采用」）；该 guide 同时是 roadmap
  WI2 的 Evidence 面。规则的 Quorum/Weighted 语义（Weighted=权重和>0 即过）与实交付的
  passWeight/passPercent 双阈值语义不符。
- **why-new**：WI8 深审只核 module map §6.5 行与 module README，未对 Evidence owner doc
  逐节对账；rule-engine.md/reusable-modules.md 抽查未见同类硬冲突（rule-engine 面与交付一致量级）。
- **Disposition: → WI11**（workflow-engine.md 映射表改写为 WfExecGroupType 实态，或加
  「已交付实态见 modules/nop-wf」对账注记——normative 文档 current-tense 口径）。

### P3-1 冻结的 WI8 审计报告引用已删除的越权日志文件

- **现象**：`docs/audits/2026/2026-12-28-3400-...deep-audit.md:75` 写「`docs/logs/2026/
  12-28-nop-parity.md` 按 worktree-slug 规则落位（ISS-0051 口径）」——把 ISS-0052 认定的越权
  日志当作合法落位产物引用。报告已冻结，不宜改写。
- **why-new**：ISS-0052 未点名该引用；WI8 报告自身冻结。
- **Disposition: → ISS-0052 追加节**（erratum 一行，ISS-0044 追加节先例形）。

### P3-2 弱证明观察（不立案，登记 watchfulness）

- **nop-job「上游无 job→job DAG」负命题**：证明方式=260 java 文件无 `dependsOn` 字段名 grep +
  就绪谓词逐文件锚（plan WI4 闭裁决 (d)）。字段名 grep 是命名敏感的缺席证明（上游换名即漏），
  但结论与触发面逐文件对读互证，README 未宣称保真——可接受；WI19 阶段 2 复核时可低成本重证。
- **nop-wf「best-achievable reject」等价**：实查 `vote_group_reject`（exec.mbt:314–326），
  `total - rejected < passWeight` 与 `best_ratio=(approved+remaining)/total < passPercent` 算术
  自洽（未投者按可通过计），与「最优可达拒绝」声明一致——投影等价是算术恒等而非上游对拍，
  README 已按投影口径登记；无需改。
- **nop-tcc 保守聚合 / nop-batch at-least-once**：降级表与测试向量（三层幂等、checkpoint 调用
  计数、断点续读）口径如实，未见夸大。
- **重复失败模式防线为手动接线**：check-log-order/check-test-counts 均不在 pre-commit 或 CI，
  依赖执行者自觉——与 ISS-0049（count gate 零 CI 覆盖）同族，去重至 ISS-0049，不另立。

## 复盘（WI37）就绪度

候选清单准确：WI8 F-4 预扫结论（无 dead code、lesson 候选均 dedup 至 lesson 12）复核成立；
本审计新增两条 lesson 候选（P1-2 的 roadmap 越权/guard glob、P2-2 的 Evidence owner doc
对账缺口），建议随 WI37 去重晋级。7 module 的 README 结构 parity（同级 README 一致性检查）
已按 WI9 收据挂 WI37，保持。

## 残余未知（值得警惕但非阻断）

1. ISS-0052 的实际来源 actor 未在记录中具名（「工作树出现」）——若 lead 有子代理派发日志，
   建议在 ISS-0052 追加节补 actor 归属，否则同类越权无法针对性防。
2. `age-drift.mjs` HEAD exit 1（ISS-0018 家族既知），CI 不跑它——模板漂移面无门禁。
3. 越权事件是否伴随其它未拦截的 docs/ 侧写改动：本次对 WI1–WI9 全部提交的文件集 vs 声明面
   逐一比对仅发现 P1-1 一处越面编辑；worktree 中已无其它 nop-parity 痕迹（grep 全仓 + git log
   --all 双查）。
