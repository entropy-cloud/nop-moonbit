---
status: active
mission: nop-engine-compat
work-item: WI14
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-info, digest-consistency, report-cli, age-docs, plan-check, check-support-matrix]
---

# 2026-12-30-12600-wi14-retrospective-cleanup-plan WI14 复盘与行为保持清理（经验提炼 + 清理裁决 + 16/16 完成总结）

> Source: `docs/roadmaps/nop-engine-compat-roadmap.md` M4-WI14（「复盘与行为保持清理：提炼可复用设计模式/工程经验写入 owner docs，评审完善后做行为保持代码清理并记录完成总结」；Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps WI13 ✓——WI1–WI13 全 ✓，roadmap 15/16）
> Related: WI13 修复计划 `2026-12-30-12300-wi13-open-audit-findings-fix-plan.md`（十键基线 RAW 2548/2487+4/2493/2551+2 @ `d9080ad`；part_name.mbt :444-445 stay-out 移交 + round-2「折叠声明以 grep 实证/staged 未提交」记录）；WI12 开放式审计（F-2 勘误未回写权威面发现源）；WI15 closure 回执（PDFBox 22→21 勘误登记处）；WI11 紧凑修复计划 `2026-12-30-12000-…`（compact 两阶段形先例）；复盘直接先例 `docs/plans/nop-dsl-compat/2026-12-30-10700-wi14-retrospective-cleanup-plan.md`；`docs/skills/common/code-refactor-discovery-prompt.md`/`code-refactor-prompt.md`；lessons 09/10/12/17（dedup 基线）
> Coordinator rulings（2026-12-30，lead）：(1) 裸 `WI14`；(2) plan-id `12600`（实测空位）；(3) receipt 语法全集适用——canonical 英文节名、receipt 节内禁占位语法行、结论行只落对应 receipt 节内、Closure accepted 行禁 `findings=` 字面 token（含反引号包裹形）、`- Executor:` 全计划恰一条单行裸形、converge-then-commit 收敛环 + 每轮替换后 64 字符逐条核验 + snapshot 前被替换旧 hash 清单扫描；(4) worktree 由 coordinator 重建确认（WI13 合并后已移除——open question 1 已裁定并执行）；日志 `docs/logs/{执行日}-nop-engine-compat.md`；(5) suite 镜像只读；Nop 上游只读；ISS-0054 不触碰；(6) 复审直至通过循环，冷启动复审审计者身份排除全集 = eng-wi10-deep-auditor + eng-wi11 四元组 + eng-wi12-open-auditor + eng-wi13 四元组 + neng1–neng6 + eng-wi7/eng-wi15/eng-wi16/eng-wi8 各四元组；(7) roadmap WI14 checkbox 勾选与完成总结终版提交权威 = coordinator（执行者交付完成总结内容草稿）；(8) 冻结面（docs/audits/、docs/roadmaps/、已交付计划正文 WI1–WI13）零触碰——erratum 通道；(9) 清理零行为变更，测试计数预期与 WI13 基线逐位一致（2548/2491+4/2493/2551+2）；若测试被清理则记录实际计数 + `tools/check-test-counts.mjs <实际计数>` 对账 exit 0。(10) open questions 裁定：OQ1 worktree 重建（已执行）；OQ2 原料①落点 = 执行者按一事实一面终裁（预案新 lesson 18）；OQ3 compact-mode = 不擅改 normative guide，裁决形 = rationale + coordinator 载体登记；OQ5 完成总结 = 执行者草稿 + coordinator 终版（计划取此形）；OQ6 原料③ = 全历史零命中已实证，按 no-op + rationale 处置。

## Current Baseline

- main HEAD `a4a3740`（WI13 验收后 tick + 日志序修正落盘），roadmap 15/16，仅 WI14 开。十键基线 = WI13 实际 RAW：wasm 2548 / wasm-gc 2491（2487+4）/ js 2493 / native 2553（2551+2）；`tools/check-test-counts.mjs 2548,2491,2493,2553` exit 0 口径（工具在 `tools/` 下——原料③裁决锚）。
- **经验面原料（逐条已对仓核验）**：
  - ① **勘误必须回写权威面**（两度复发）：WI15 closure 勘误 PDFBox 22→21 只落回执/日志，owner doc §7/note 保留 22 直至 WI13 F-2 回写；WI12 报告 F-2 stale 清单误列 support-matrix.json（grep=0，WI13 勘误行订正）。模式：只登记在回执里的勘误不是订正——one-fact-one-surface 点名的权威面必须同批更新，或显式记「deferred + 指针」。dedup：lesson 09 面 = 计数/token/写后必验；lesson 12 面 = 一手实测；lesson 17 面 = ledger 机器语法（规则 6 承载 erratum 通道但不承载「权威面必须被勘误同批回写或显式 deferred」）——预期落点 = 新 lesson 18（执行者按一事实一面终裁）。
  - ② **折叠声明以 grep/git status 实证**（WI13 round-2 两振）：claimed-folded bullet 从未落盘（replace-target 不匹配静默 skip）；delta 编辑 staged-only 却记「已提交」。模式：脚本化多编辑后逐条 claimed fold 用 grep + `git status` 复核后才能记入回执；「script exit 0」≠「edit landed」。dedup：lesson 09 规则 2「写后必验」已承载替换后 grep 验证，不承载「折叠声明须对 fold 本体逐条实证 + 工作区态实证」——预期落点 = lesson 09 规则 2 增补段或并入 lesson 18「声明即证」族（执行者终裁）。
  - ③ **check-test-counts.mjs 路径 stale 声明**：`git log --all -S "nop-compat/tools/check-test-counts" -- docs/` = **零命中**；全部已交付计划命令表实写正确路径。裁决：**无文件级 carrier 需要修**——Phase 1 探针复核仍零命中则按「no-op + rationale」登记，不开 lesson、不改 guide。
  - ④ **part_name.mbt :444-445 stale doc comment**：「BigInteger.compareTo projection over Int64」——WI13 F-3 已证实态 = 前导零修剪 + 长度 + 逐位数字差（BigInteger-exact）；WI13 round-2 stay-out 移交：**本 WI 唯一已知行为保持清理代码候选**（一行注释修正）。
  - ⑤ **payload 收敛环卫生**：WI9/WI16 交付期 malformed-token 残留族（doubled suffix、中间收敛值残留、empty-hash wipe 风险）。lesson 10 增补两小条：每次替换轮后 64 字符逐条核验 + snapshot 前对被替换旧 hash 做全文件 inventory 扫描。
  - ⑥ **紧凑修复计划模式**：WI11/WI13 两阶段紧凑先例成立；guide 是否增一行 = coordinator 载体裁决（本计划记 rationale 不擅改 normative guide）。
  - ⑦ **语义发现覆盖核验**：data-formats §6–§10 D-1–D-41 与 network §8 D-1–D-3 均已落 owner 面——预期结论「覆盖充分、零新 lesson」，执行者逐节抽验记 rationale。
- 清理候选面（WI6–WI13 触碰面）：`nop-record-codec/src/codec/`、`nop-ooxml/src/ooxml/`（part_name.mbt、夹具）、`nop-excel/src/excel/`、`nop-pdf/src/pdf/`、`nop-svg/src/svg/`、`nop-markdown-ext/src/markdown/`、`nop-report/src/report/`（slice 夹具）、`nop-mqtt-codec/src/`、`nop-compat/runner/` 注记面（suite 镜像本体除外）。

## Goals

- Phase 1 经验提炼：原料 ①②⑤ 按 dedup 后落点蒸馏落 `docs/lessons/`（README 索引同步）；原料 ③ 探针复核后 no-op/rationale；原料 ⑥ compact-mode 裁决记录；原料 ⑦ 覆盖抽验 rationale；`docs/moonbit-guide/index.md` 路由如适用（Hard Rule 5 现时态）。
- Phase 2 行为保持清理：part_name.mbt :444-445 注释一行修正（F-3 真相对齐）；WI6–WI13 触碰面 refactor-discovery 扫描，逐命中落 disposition 表（fix/register/watch-only），零行为变更。
- Phase 3 全门禁复跑 + 冷启动独立复审直至 pass + 完成总结内容交付（slug 日志收口节草稿：16/16 快照）；coordinator 勾选 + 终版提交。

## Non-Goals

- 任何行为变更：函数体/测试断言/suite expecteds 零改动。
- suite 镜像、`support-matrix.json`、`contract.mbt` 本体任何改动。
- docs/audits/、docs/roadmaps/（除 coordinator tick）、已交付计划正文 WI1–WI13 任何编辑（erratum 通道）。
- Nop 上游 checkout 任何写入；ISS-0054 通道扩容。
- normative age-guides 擅改（compact-mode 增补留 coordinator 载体）。
- roadmap checkbox 自勾（coordinator 验收后）。

## Task Route

- Type: `retrospective`（经验提炼）+ `implementation-only change`（注释修正 + 行为保持清理裁决）
- Owner Docs: `docs/lessons/README.md`、`docs/moonbit-guide/index.md`（如适用）、`docs/age-guides/lesson-writing.md`
- Skill Selection Basis: nop-dsl-compat WI14 复盘先例 + `code-refactor-discovery-prompt.md`/`code-refactor-prompt.md` + AGENTS 规则 9 晋级链

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`，coordinator 已自 main HEAD `a4a3740` 重建确认——ruling 4）；主 checkout 不触碰；日志写 `docs/logs/{执行日}-nop-engine-compat.md`。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-info` | `export PATH="$HOME/.moon/bin:$PATH" && cd modules/nop-report && moon info && cd - && git diff --exit-code -- '*.mbti'` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-30-12600-wi14-retrospective-cleanup-plan.md` |
| `check-support-matrix` | `node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json --report nop-compat/reports/latest.json` |

无端口/数据库/密钥前置；`NOP_PG_LIVE_TESTS` 不设。Nop oracle checkout 只读（pin `5b0e96ca`）。

## Phase 1 — 经验提炼（dedup 后 owner 路由）

Targets: `docs/lessons/`、`docs/lessons/README.md`、`docs/moonbit-guide/index.md`（如适用）、本计划

- [x] Decision: 蒸馏落点终裁——原料 ①「勘误必须回写权威面」对 lessons 09/10/12/17 逐面 dedup 后落点终裁（预期 = 新 lesson 18）；原料 ②「折叠声明以 grep/git status 实证」落点终裁（预期 = lesson 09 规则 2 增补段或并入 18，二选一记 rationale）。
- [x] Add: 裁定落点落地——lesson 18 新文件（pattern + rule + 先例行号指针：WI15 closure 回执、WI12 F-2、WI13 F-2 回写、WI13 round-2 折叠两振）与/或 lesson 09/10 增补段（lesson 10 增补 = 「每轮替换后 64 字符逐条核验 + snapshot 前被替换旧 hash inventory 扫描」）；lessons README 索引行同步。
- [x] Proof: 原料 ③ 探针复核——`git log --all -S "nop-compat/tools/check-test-counts" -- docs/` + 全 docs grep；零命中 → 「no-op + rationale」登记；有命中 → 最小勘误处置并升级裁决。
- [x] Decision: 原料 ⑥ compact-mode 裁决——本计划不擅改 normative guide；裁决形 = 「不加行/留 coordinator 载体」记 rationale。
- [x] Proof: 原料 ⑦ 覆盖抽验——§6–§10 D-1–D-41 与 §8 D-1–D-3 逐节抽样对读，结论记 rationale。
- [x] Proof: age-docs 三检 exit 0。

Exit Criteria:

- [x] 原料 ①②⑤ 蒸馏全部落 owner 面、与 lessons 09/10/12/17 零重复；README 索引同步；原料 ③⑥⑦ 裁决/rationale 全部在案。

## Phase 2 — 行为保持清理（refactor-discovery 裁决）

Targets: `modules/nop-ooxml/src/ooxml/part_name.mbt`、本计划（disposition 表）、`docs/logs/{执行日}-nop-engine-compat.md`

- [x] Fix: part_name.mbt :444-445 注释修正——改为 F-3 真相形（「前导零修剪 + 长度 + 逐位数字差比较，闭面内 BigInteger-exact」；对齐 WI13 已修正的 owner doc D-10 行）；修正后 `moon check --deny-warn` exit 0。
- [x] Add: 清理 discovery 扫描——WI6–WI13 触碰面逐面；维度 = 死代码/过期注释/不精确文档/命名漂移/重复；逐命中落 disposition 表（fix/register/watch-only + 理由）。
- [x] 裁决: 行为保持纪律——每 disposition 逐条核对零行为变更；需行为变更项移出至 Deferred/issue。
- [x] Proof: `git status` 触碰面清单与本节 Targets + disposition 表一致；`.mbt` 触碰仅限注释级逐处列行号；零代码 diff 时以门禁逐位合基线为直接证明。

Exit Criteria:

- [x] part_name 注释修正落地 + disposition 表全落、行为零变化、pub 面（mbti）零变化、suite/冻结面零触碰。

## Phase 3 — 全门禁复跑 + 冷启动复审直至通过 + 完成总结（收口）

Targets: 本计划（Verification/Closure 回执）、`docs/logs/{执行日}-nop-engine-compat.md`（完成总结节）

- [x] Proof: 十键门禁全跑（RAW 尾行原样粘贴；期望逐位 = 2548/2491+4/2493/2551+2；若测试被清理则记录实际计数对账 exit 0；`report-cli` regen 字节恒等；`digest-consistency`、`check-support-matrix`、`moon-info` mbti 零 diff、age-docs 三检、`plan-check` 全 exit 0）。
- [x] Add: 完成总结内容交付——slug 日志收口节草稿：本 roadmap 16/16 快照（faces 交付清单 WI1–WI9/WI15/WI16、审核链 WI10→WI11→WI12→WI13、语义发现汇总 D-1–D-41 + D-1–D-3、lessons 沉淀清单、record-note 评估含负面结论）；prose 零完整 hash；终版提交与 roadmap tick = coordinator（ruling 7）。
- [x] Follow-up（promotion trigger = 十键全绿、Phase 1–2 exit criteria 全 [x]）: coordinator 派发**冷启动独立复审审计者**（身份排除全集见 ruling 6 + 本计划 executor/drafter/reviewer）对交付面复审——审计对象 = lesson 增补 + 原料 ③⑥⑦ 裁决 + part_name 修正 + 清理 diff（或零 diff 证明）+ 十键 RAW + 完成总结草稿；复审 `accepted`（回执行无 `findings=` 字面 token）→ coordinator 收口勾选；复审 findings → 回本计划修复循环，**直至复审 pass**；需人类裁决项转 `docs/issues/` 或显式阻塞。
- [x] Proof: `plan-check` exit 0 + `node tools/check-plan-receipt-format.mjs` exit 0（每次回执编辑后复跑）；payload converge-then-commit 不动点双跑复现 + 64 字符逐条核验 + 旧 hash inventory 扫描零残留。

Exit Criteria:

- [x] 十键全绿不回退；复审审计者 accepted 回执在案（同 id 配对、互异 actor、身份排除全集）；coordinator 勾选 roadmap WI14（16/16 收口）+ 完成总结终版落盘。
- [x] 载荷卫生复核（prose 零完整 hash）；in-scope 项零 fuzzy 残留（anti-slacking）。

## Execution

- Executor: eng-wi14-executor
- 冷启动执行者（eng-wi14-executor，独立子代理，排除 WI1–WI13 全部 actor 与本计划 drafter/reviewer）在 worktree（branch `nop-engine-compat` @ `c42637f` 起）执行，全程零主 checkout、零 suite 镜像/冻结面触碰。
- **Phase 1 蒸馏落点终裁（一事实一面）**：
  - 原料① → **新 lesson 18**「勘误必须回写权威面——只登记在回执里的勘误不是订正」（`docs/lessons/18-errata-must-reach-authority-surfaces.md`，detailed register）。rationale：lesson 09 面 = 计数/token 纯度/写后必验；lesson 12 面 = 一手实测与可重放探针；lesson 17 面 = ledger 机器语法，其规则 6 承载 erratum **通道**（冻结面不可直改、真相登记处）而非「权威面必须被勘误同批回写或显式 deferred + carrier 指针」的**义务**——通道与义务是两个事实面，压上任何既有 lesson 都会二事实一面。先例行号指针全落（WI15 计划 Closure :179、WI13 计划 F-2 段 :18 与 Fix :74-76、owner doc :163/:165/:186/:188 现态、WI12 冻结报告 :31）。
  - 原料② → **lesson 09 规则 2 增补段**（不并入 18）。rationale：②的事实面是「写后必验的实证口径扩展」——对 claimed fold 本体逐条 grep + 工作区态 `git status` 实证（「script exit 0」≠「edit landed」），正是 lesson 09 规则 2「替换后 grep 验证」的同一事实面的口径补全；原料①的面才是「勘误与权威面的关系」。二者若并成一个「声明即证」族反而违反一事实一面。增补段携 WI13 round-2 两振行锚（WI13 计划 Draft Review Record :122 反例、:125 正例）。
  - 原料⑤ → **lesson 10 增补两小条**（「替换轮卫生」节：规则 4 每轮替换后 64 字符逐条核验、规则 5 snapshot 前被替换旧 hash 全文件 inventory 扫描 + empty-hash wipe 风险核验）。
  - lessons README 索引 18 行同步；`docs/moonbit-guide/index.md` 路由裁决 = **不加行**——本 WI 沉淀为流程/回执卫生 lesson，无新 MoonBit 语言/移植语义事实（WI31 先例：无新语义则 guide 不动）。
- **原料③探针复核**：`git log --all -S "nop-compat/tools/check-test-counts" -- docs/` 唯一命中 = 本计划自身 draft 提交 `51a7c9c`（原料①声明原文的**登记引文**，非活 stale carrier）；全 docs grep 排除本计划后零命中；工具实态 `tools/check-test-counts.mjs`（基线默认参数内钉）。**裁决：no-op**——stale 路径声明从未在任何已交付 docs carrier 中存在过，无文件可修、不开 lesson、不改 guide。
- **原料⑥ compact-mode 裁决**：WI11/WI13 两阶段紧凑修复先例在案成立；本计划不擅改 normative age-guide（ruling 10/OQ3），裁决形 = 「不加行、留 coordinator 载体」，已在 Deferred But Adjudicated 节登记（watch-only residual）。
- **原料⑦覆盖抽验（逐节抽样对读）**：§6 D-1（owner doc :142 `value >= 0.0` ↔ `date.mbt :281-286` 实现亲读 + 上游 L563-565 注释锚）✓；§7 D-10（:151 现态真相形 ↔ `part_name.mbt` compare_numeric_runs 实现）✓；§8 D-21（pdf README :51 QuickSort iterative explicit-stack 锚）✓；§9 D-28–D-35 面（record-codec README 降级表 + codec 夹具实态）✓；§10 D-41（:320 consumption 双形 ↔ `report_slice_fixtures_wbtest.mbt` 头注 :5-12 consumption mode 段逐句对读）✓；network §8 D-1（宿主面清单 + 夹具组锚）✓、D-2（`payload.mbt :5/:13` value 以 `@json.Json` 承载、不做 WI22 Value 投影）✓、D-3（`topic.mbt :83-85` acl_subscribe fail-closed 纯函数 + MqttSubscribeAcl 语料锚）✓。**结论：覆盖充分、零新 lesson**——抽样 D-rows 与 owner doc 逐节对读无失真、无缺行、无实现漂移。
- **Phase 2 part_name.mbt 修正**：`:444-445`（diff 后现态 :444-446）两行 stale doc comment「BigInteger.compareTo projection over Int64: leading zeros absorbed by sign trimming + length compare」改为 F-3 真相三行形「leading-zero trimming + length compare + per-digit difference（BigInteger-exact for the non-negative digit runs reachable in this closed face）」——对齐 WI13 已修正的 owner doc D-10 行（:151）与实现（compare_numeric_runs :446-481 前导零修剪/长度差/逐位差三分支亲读一致）。注释级零行为变更，`moon check --deny-warn` exit 0（735 tasks）。`.mbt` 触碰仅此一处、仅注释行（:444-445 → :444-446，+3/-2 行）。
- **清理 discovery disposition 表**（`code-refactor-discovery-prompt.md` 方法；WI6–WI13 触碰面 = nop-record-codec codec、nop-ooxml、nop-excel、nop-pdf、nop-svg、nop-markdown-ext、nop-report slice 夹具、nop-mqtt-codec、runner 注记面；维度 = 死代码/过期注释/不精确文档/命名漂移/重复；探针 = TODO/FIXME/XXX/HACK 全绿、stale 名残留（`compareTo projection`/`Int64 projection`/`FIRST dot`/「22 main java」）活面零命中、`deprecated/unused/legacy` 零命中、roster/头注锚与 owner doc 逐句对读）：

  | # | 命中 | 维度 | disposition | 理由 |
  | --- | --- | --- | --- | --- |
  | D1 | `part_name.mbt:444-445` stale「Int64 投影」doc comment | 过期注释 | **fix**（已落地，见上） | 本 WI 唯一已知代码候选，WI13 F-3/round-2 stay-out 移交 |
  | D2 | `nop-record/src/convert/convert.mbt:26`「first dot … false declaration」erratum 措辞行 | 过期注释候选 | **watch-only（保留）** | 即勘误真相记录本身（dsl-compat WI14 D6 同族先例），删除反而失真；且 nop-record 非 engine-compat 触碰面 |
  | D3 | `nop-record/src/mapping/mapping_config.mbt:155` `reverse_mapping_name` 旧名 | 命名漂移候选 | **watch-only（不动）** | StringHelper.reverseMappingName 包前缀语义另一 oracle 锚（非失真，dsl-compat WI14 已裁决）；非本 roadmap 触碰面 |
  | D4 | `nop-datav/src/model/datav_wbtest.mbt:158`「compareTo projection parity」注释 | 不精确文档候选 | **watch-only（不动）** | 指 value-compare parity 语义（数值 compareTo 对齐），与 part_name「Int64 投影」失真非同族且措辞无失真；非本 roadmap 触碰面 |
  | D5 | 各 wbtest 夹具包内 `catch_*/fa_of` 等断言 helper 跨包同形 | 重复 | **watch-only** | wbtest 包间不可共享代码（MoonBit 测试包隔离），同形属结构必然；合并需新增共享包 = 扩拓扑，违「不为 refactor 而 refactor」 |

  死代码/命名漂移/不精确文档在 WI6–WI13 触碰面内其余零命中（WI11 F-1 锚注限定词、WI13 F-1 夹具双面锚等前轮清理已收敛）。行为保持核对：`.mbt` 源码触碰仅 D1 注释级一处（逐行号如上）、函数体/测试断言/suite expecteds 零变化、pub 面（mbti）零变化（`moon info` 零 tracked diff 实证见 Verification）。

## Independence Record

- Plan author: eng-wi14-planner · Plan review: <待派> · Executor: <待派> · 复审/收口审计: <待派>（冷启动，身份排除全集见 ruling 6）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-12600-wi14-retrospective-cleanup-plan-1-35a78dca to eng-wi14-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-12600-wi14-retrospective-cleanup-plan-1-35a78dca
  （冷启动独立复审逐项重推，全 pass：①格式/回执语法 canonical、receipt 节裸 prose、零 `findings=` 于回执行位、Executor 裸形恰一条；②roadmap WI14 行逐字核对——四交付物分别落三 phase，deps WI13 ✓ HEAD a4a3740 ✓ 计划 @51a7c9c；③原料逐条实证——WI15 closure 勘误 22→21 在案、WI13 F-2 回写 :163/:186「21 main java」在树、矩阵 grep=0、零命中探针本机复跑、lesson 17 规则 6 实读确只承载 erratum 通道（①dedup 成立）、lesson 09 规则 2 不承载折叠声明逐条+工作区态实证（②成立）、WI13 两振回执 verbatim 在案、part_name :444-445 stale 注释实读确认、lesson 10 两条增补均不存在、紧凑计划先例在盘、D-1–D-41+D-1–D-3 面在案；④裁决 (1)–(10) 同构先例且完成总结权威分割符合一事实一面；⑤十键与命令表逐一对应、moon-info 链与 WI13 已实跑形逐字同形；⑥反懈怠——lesson 18 强制行号指针、增补具体可验、disposition 表强制、完成总结可枚举；⑦范围诚实全覆盖。基线计数与 WI13 实跑 RAW 逐位一致。无阻塞 findings。评审方按 guide 于接受时翻 status → active。）

## Verification

（执行后落全部门禁 RAW pass 行 + payload 行；proof/pass/accepted 行携同一最终收敛哈希——先收敛后提交。）

- pass moon-check exec-wi14-1 exit=0 payload=a08bce31aad7c8b18849a796bb334d5657599465ba88e6df51804ddb25cba14e
- pass moon-check-all exec-wi14-2 exit=0 payload=a08bce31aad7c8b18849a796bb334d5657599465ba88e6df51804ddb25cba14e
- pass moon-fmt exec-wi14-3 exit=0 payload=a08bce31aad7c8b18849a796bb334d5657599465ba88e6df51804ddb25cba14e
- pass moon-test-all exec-wi14-4 exit=0 payload=a08bce31aad7c8b18849a796bb334d5657599465ba88e6df51804ddb25cba14e
- pass moon-info exec-wi14-5 exit=0 payload=a08bce31aad7c8b18849a796bb334d5657599465ba88e6df51804ddb25cba14e
- pass digest-consistency exec-wi14-6 exit=0 payload=a08bce31aad7c8b18849a796bb334d5657599465ba88e6df51804ddb25cba14e
- pass report-cli exec-wi14-7 exit=0 payload=a08bce31aad7c8b18849a796bb334d5657599465ba88e6df51804ddb25cba14e
- pass age-docs exec-wi14-8 exit=0 payload=a08bce31aad7c8b18849a796bb334d5657599465ba88e6df51804ddb25cba14e
- pass plan-check exec-wi14-9 exit=0 payload=a08bce31aad7c8b18849a796bb334d5657599465ba88e6df51804ddb25cba14e
- pass check-support-matrix exec-wi14-10 exit=0 payload=a08bce31aad7c8b18849a796bb334d5657599465ba88e6df51804ddb25cba14e
- payload a08bce31aad7c8b18849a796bb334d5657599465ba88e6df51804ddb25cba14e base=c42637fb4c26e60727f848c0bdc4c9e4d84d3067 paths=["docs/lessons/09-test-counts-and-receipt-hygiene.md","docs/lessons/10-receipt-fixed-point-renewal-flow.md","docs/lessons/18-errata-must-reach-authority-surfaces.md","docs/lessons/README.md","docs/logs/2026/12-30-nop-engine-compat.md","docs/plans/nop-engine-compat/2026-12-30-12600-wi14-retrospective-cleanup-plan.md","modules/nop-ooxml/src/ooxml/part_name.mbt"]
- NOTE: 十键 RAW 尾行原样（lesson 09 规则 1，moon 0.1.20261207，全树四后端）：`moon test --target all` wasm `Total tests: 2548, passed: 2548, failed: 0.` · wasm-gc `Total tests: 2491, passed: 2487, failed: 0, unsupported: 4.` · js `Total tests: 2493, passed: 2493, failed: 0.` · native `Total tests: 2553, passed: 2551, failed: 0, unsupported: 2.`——与 WI13 基线逐位一致零漂移（part_name 注释修正零新增 test，ruling 9 对账变体未触发）；`check-test-counts.mjs 2548,2491,2493,2553` exit 0；`moon check --deny-warn` exit 0（735 tasks）、`--target all` exit 0、`moon fmt --check` exit 0；`moon info`（nop-report）后 `git diff --exit-code -- '*.mbti'` exit 0（mbti 零 diff）；`check-digest-consistency.mjs` exit 0；`report-cli` exit 0 且 regen 后 `reports/latest.json` md5 逐字节一致（280e573beea48eecad69e374a5b7b42a，32 位摘要形非回执 token）；age-docs 三检（references/timeliness/garbled --blocking）exit 0；`check-log-order.mjs` exit 0；`check-support-matrix.mjs` 3 参 + `--report` exit 0；`plan-status --check` exit 0；`check-plan-receipt-format.mjs` exit 0；payload 不动点双跑复现（snapshot 连续两次执行同值）+ 全 token 64 字符逐条核验 + 被替换旧 hash inventory 扫描零残留（交付路径集内 64-hex token 零命中——本 WI 首写 payload 无旧 hash，lesson 10 规则 4/5 dogfood 在案）。

## Closure

- dispatch audit #audit-20261230-2026-12-30-12600-wi14-retrospective-cleanup-plan-1-b74d02e8 to eng-wi14-fix-auditor
- accepted #audit-20261230-2026-12-30-12600-wi14-retrospective-cleanup-plan-1-b74d02e8: 复审 FIX AUDIT VERDICT pass（收官复盘 WI 全项核实：lesson 18 行锚 ≥4 自证（WI15 closure :179/WI13 :18/:74-76/owner doc 四计数现态/WI12 冻结报告 :31）+ dedup 实证（17 规则 6=通道非义务）；lesson 09/10 增补落位且 payload 收敛期 dogfood 实证（失准当场捕获、旧 hash 残留扫描=0）；原料③⑥⑦ rationale 处置成立（六节抽验独立复确认）；part_name :444-446 三行真相形注释修正唯一 .mbt 触碰；disposition fix×1/watch-only×4/register×0；十键 RAW 实跑零漂移逐位合基线 2548/2487+4/2493/2551+2；payload a7856387… 七路径双跑复现、11 处 token 恰等、零 malformed 残留；完成总结草稿 16/16 可枚举含负面结论；身份排除全集零匹配）payload=a08bce31aad7c8b18849a796bb334d5657599465ba88e6df51804ddb25cba14e ownership=whole-files

（执行后落 dispatch audit 行与 accepted 行；accepted 行内禁止出现字面 `findings=` 记号（含反引号包裹形式）；行尾携 `payload=<收敛哈希> ownership=whole-files`。）

## Deferred But Adjudicated

### compact-mode guide 增补（open question 3）

- 分类：`watch-only residual`（carrier = coordinator 裁决 / 后续 normative guide 变更轮）
- 未阻塞结项的原因：本计划记 rationale 不擅改 normative guide；WI11/WI13 两阶段紧凑先例在案可引用。
- 需要后续计划：`no`（reopening event：normative guide 变更轮时由 coordinator 载体承载）

### 「勘误回写权威面」与 lesson 17 规则 6 的面重叠收敛

- 分类：`watch-only residual`
- 未阻塞结项的原因：若复审认定面重叠，按复审意见收敛为一面（一事实一面优先于本计划预案）。
- 需要后续计划：`no`
