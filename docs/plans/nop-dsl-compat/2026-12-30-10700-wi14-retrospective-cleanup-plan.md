---
status: active
mission: nop-dsl-compat
work-item: WI14
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, digest-consistency, report-cli, check-support-matrix, age-docs, plan-check]
---

# 2026-12-30-10700-wi14-retrospective-cleanup-plan WI14 复盘与行为保持清理（经验提炼 + 移交小项处置 + 清理裁决 + 完成总结）

> Source: `docs/roadmaps/nop-dsl-compat-roadmap.md` M4-WI14（「提炼可复用设计模式/语言陷阱/工程经验写入 owner docs，评审完善后做行为保持代码清理并记录完成总结」；Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps WI13 ✓——WI1–WI13 全 ✓，roadmap 13/14）
> Related: WI13 修复计划 `2026-12-30-10500-wi13-open-audit-findings-fix-plan.md`（Closure 移交 2 小项 + 九键基线 RAW 2476/2415+4/2421/2479+2 @ HEAD `e46c9ab`）；WI12/WI10 审核计划与报告（回执语法/计数陷阱原料）；清理先例 `docs/plans/nop-kernel-runtime/2026-12-28-2100-wi31-retrospective-cleanup-plan.md`（零 diff 裁决形）与 nop-engines-formats WI37 复盘（roadmap closure 记录——lesson ×2 新写 + moonbit-guide 路由 + 零清理 diff 先例；其计划文件不存在，结构模板取 WI31）；`docs/skills/common/code-refactor-discovery-prompt.md`/`code-refactor-prompt.md`；lessons 05/09/10/12（dedup 基线）
> Coordinator rulings（2026-12-30，lead）：(1) 裸 `WI14`；(2) plan-id `10700`（实测空位）；(3) WI13 移交 2 小项 IN SCOPE——(b) `modules/nop-record/src/convert/README.mbt.md:28` 旧函数名 `reverse_mapping_name`（LIVE 面，直接修正为 `xlib_reverse_mapping_name`；doc-test 面修正后须 moon-check 证仍编译/通过——open question 5）；(a) suite checks README 两处同族「FIRST dot」虚假声明——suite 镜像 DIGEST-FROZEN 只读，Phase 1 探针历史套件变更方式（WI4 经 parity 载体 + digest bump 扩容先例），预期 = **erratum 分类登记 + 载体注记**（指向 nop-parity-acceptance 下次套件变更轮），不做套件内直接编辑；erratum 登记落点（本计划 Execution + WI14 日志 vs docs/issues/）由执行者 Phase 2 探针后裁决（open question 3）；(4) lesson 提炼 = 回执语法/载荷卫生陷阱族蒸馏（lesson 09 增补或新 lesson「ledger receipt grammar pitfalls」，与 lessons 05/09/10 dedup 后按一事实一面裁决落点——open question 1 留执行者裁定）+ Proof 项核验 lesson 12 已含「证伪/探针结论须附可重放产物」增补（2026-12-30 WI13 在案）；(5) 行为保持清理须过九键门禁且 RAW 计数逐位合 WI13 实际基线 2476,2419,2421,2481——清理不改测试计数（除非测试本身被清理：记录实际值 + `check-test-counts.mjs <实际计数>` 对账 exit 0）；(6) payload 卫生：日志/回执 prose 零完整 hash；(7) Closure accepted 行禁 `findings=` 字面 token；结论行形 `- accepted #…` / `- YYYY-MM-DD：iteration N，共识 …` 且位于对应 receipt 节内；receipt 节内不预写占位回执语法行；(8) worktree `../worktrees/nop-moonbit-nop-dsl-compat`（branch `nop-dsl-compat`），日志 `docs/logs/{执行日}-nop-dsl-compat.md`；(9) 复审直至通过循环，冷启动独立复审审计者身份排除全 WI1–WI13 actor；(10) roadmap checkbox 由 coordinator 于收口时勾选（本计划不勾、不 commit 主 checkout）。

## Current Baseline

- HEAD `e46c9ab`（WI13 验收后 tick 落盘），roadmap 13/14，仅 WI14 开。九键基线 = WI13 实际 RAW：wasm 2476 / wasm-gc 2419（2415+4）/ js 2421 / native 2481（2479+2）（`check-test-counts.mjs 2476,2419,2421,2481` exit 0 口径；该工具默认基线为 kernel-runtime 旧值，必须显式传参）。
- **经验面原料（WI6–WI13 执行产出，蒸馏输入）**：回执/载荷陷阱族——payload fixed-point prose-hash 归一化缺口（lesson 10 已承载续期流）；回执语法陷阱（本 goal 三振新沉淀）——receipt 节内占位语法行被解析为 malformed、Closure accepted 行禁 `findings=` token、结论必须位于 receipt 节内、`payload=`/`ownership=whole-files` 字面英文 token（中文化写法拒收）、ledger 要求 canonical 英文节名（中文名不被扫描）、单条裸 `- Executor:` 行、base-hash 全长（截断形拒收）、staged/unstaged 混合态拒收、交付路径集须与 proof paths 恰等；delivered 计划体 erratum 通道（WI13 ruling 3 先例：WI11 :125 / WI12 Baseline :22/:16 均未编辑，真相由 erratum 承载）；探针结论冻结须附可重放产物（lesson 12 增补已落）。语义面发现（已被 owner doc §8/§10–§12 + lessons 覆盖）：WI10 F-1 model_file_type 两段 dot、WI12 F-1 证伪反转、WI12 F-2 GenReverseMappings 守卫、WI13 真 split 语义 + dict.mbt 同族声明。
- **移交小项 (a)**：两 suite checks README（`record-mapping-xml-to-yaml`/`dict-yaml-to-xml` 各 :5）仍写「FIRST dot」——与 WI13 勘误的 oracle 两段 dot 真相矛盾；suite 镜像 DIGEST-FROZEN（只读镜像纪律），WI4 扩容先例 = parity 载体 + digest bump。
- **移交小项 (b)**：`modules/nop-record/src/convert/README.mbt.md:28` 残留旧名 `reverse_mapping_name`（WI13 已改名 `xlib_reverse_mapping_name`）——LIVE doc-test 面，直接修正。
- 清理候选面（WI6–WI13 触碰面）：`nop-compat/runner/` driver 面（driver_xpl D-6 族）、`nop-xpl` gen、`nop-record` convert/dict、`nop-xdefs` check、`nop-datav` dict.mbt。

## Goals

- Phase 1 经验提炼：回执语法/载荷卫生陷阱族按 owner 路由蒸馏落盘（dedup lessons 05/09/10/12 后裁决落点）；lesson 12 可重放产物规则核验在案；moonbit-guide 对应主题最小现时态增补（如适用，Hard Rule 5 现时态纪律）。
- Phase 2 移交小项处置 + 行为保持清理：suite README 两处 erratum 分类登记（探针后裁决，预期不直改镜像）；README.mbt.md:28 LIVE 直接修正；WI6–WI13 触碰面 refactor-discovery 扫描，行为保持裁决（死代码/过期注释/不精确文档/命名漂移），不夹带行为变更。
- Phase 3 全门禁复跑 + 冷启动独立复审直至 pass + roadmap 完成总结（`docs/logs/` 收口节：14/14 交付快照）。

## Non-Goals

- 任何行为变更：函数体/测试断言/suite expecteds 零改动（发现需行为变更的问题另立 WI/issue）。
- suite 镜像任何直改（digest/inventory pin 不动；修正走 erratum 登记 + nop-parity-acceptance 载体）。
- delivered 计划（WI6–WI13）体与 WI12/WI13 审计报告本体编辑（erratum 通道统一处置）。
- 新建共享 module/包、pub 面（mbti）变化、跨 roadmap 面单边改动。
- roadmap checkbox 自勾（coordinator 验收后）。

## Task Route

- Type: `retrospective`（经验提炼）+ `implementation-only change`（移交小项 + 行为保持清理裁决）
- Owner Docs: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`、`docs/age-guides/lesson-writing.md`、`docs/architecture/nop-compat-suite.md`（erratum 载体面）
- Skill Selection Basis: kernel-runtime WI31 + engines-formats WI37 复盘先例 + `code-refactor-discovery-prompt.md`/`code-refactor-prompt.md` + AGENTS 规则 9 晋级链

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-nop-dsl-compat`（branch `nop-dsl-compat`）；主 checkout 不触碰；日志写 `docs/logs/{执行日}-nop-dsl-compat.md`。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `check-support-matrix` | `node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json --report nop-compat/reports/latest.json` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-30-10700-wi14-retrospective-cleanup-plan.md` |

无端口/数据库/密钥前置；`NOP_PG_LIVE_TESTS` 不设。

## Phase 1 — 经验提炼（回执语法/载荷卫生蒸馏，dedup 后 owner 路由）

Targets: `docs/lessons/`、`docs/moonbit-guide/`（如适用）、本计划

- [ ] Decision: 蒸馏落点裁决——原料族逐条对 lessons 05（回执机器语法 guard 先例）/09（计数+回执卫生）/10（fixed-point 续期流）dedup；未被承载的陷阱族（占位语法行 malformed、Closure accepted 行禁 `findings=`、结论须在 receipt 节内、`payload=`/`ownership=whole-files` 字面 token、canonical 英文节名、单条裸 `- Executor:` 行、base-hash 全长、staged/unstaged 混合态、交付路径集恰等、delivered 计划体 erratum 通道）→ lesson 09 增补或新 lesson 17「ledger receipt grammar pitfalls」二选一（一事实一面裁决 + rationale 落本计划）。
- [ ] Add: 裁定落点落地——按裁决写 lesson 增补/新 lesson 文件（pattern + rule + 先例行号指针），lessons README 索引行同步。
- [ ] Proof: lesson 12 核验——「证伪/探针结论冻结须附可重放产物」增补（2026-12-30 WI13）在案且读法正确，无需重复登记（结论注记入本计划 Execution）。
- [ ] Decision: moonbit-guide 路由裁决——本 roadmap 语义发现（两段 dot fileType 语义、split 退化名语义、JS split 空侧计入陷阱等）是否已有 owner 主题承载（`05-nop-platform/xlang-xpl-xpath.md`、`data-formats-and-records.md`）；缺则最小现时态增补 + index 关键词路由，不缺则裁决「不加行」记 rationale（kernel-runtime WI31 先例）。
- [ ] Proof: age-docs 三检 exit 0（新增文档三者齐备：目录/登记表/路由）。

Exit Criteria:

- [ ] 陷阱族蒸馏全部落 owner 面、与既有 lessons 零重复；lessons README 索引同步；guide 增补（或明确不加行裁决）在案。

## Phase 2 — 移交小项处置 + 行为保持清理（refactor-discovery 裁决）

Targets: `modules/nop-record/src/convert/README.mbt.md`、本计划（dispositions/erratum 登记）、`docs/logs/{执行日}-nop-dsl-compat.md`（erratum 注记）

- [ ] Proof: 移交小项 (a) 探针——suite 历史变更方式实证（WI4 扩容 carrier + digest bump 记录 grep）；裁决：erratum 分类登记（落点按 open question 3 探针后裁定）vs 套件内直改；预期 = erratum 登记，直改须证不破 DIGEST-FROZEN 纪律方可。
- [ ] Fix: 移交小项 (b) LIVE 直改——`README.mbt.md:28` `reverse_mapping_name` → `xlib_reverse_mapping_name`（对齐 WI13 改名；通读该 README 无其他残留旧名）；修正后 moon-check 证 doc-test 面仍编译/通过。
- [ ] Add: 清理 discovery 扫描（`code-refactor-discovery-prompt.md` 方法）——WI6–WI13 触碰面逐面：`nop-compat/runner/`（drivers + driver_xpl D-6 族）、`nop-xpl` gen、`nop-record` convert/dict、`nop-xdefs` check、`nop-datav` dict.mbt；维度 = 死代码/过期注释/不精确文档/命名漂移/重复；逐命中落 disposition 表（修/登记不动/watch-only + 理由）。
- [ ] 裁决: 行为保持纪律——每 disposition 逐条核对「零行为变更」；不为 refactor 而 refactor；需行为变更项一律移出至 Deferred/issue，不在清理夹带。
- [ ] Proof: `git status` 触碰面清单与本节 Targets + disposition 表一致；如零代码 diff 则以门禁逐位合基线为直接证明（WI31/WI37 先例形）；`.mbt` 触碰（如有）仅限注释/文档/死代码删除级，逐处列行号。

Exit Criteria:

- [ ] 两移交小项闭环（(a) erratum 登记在案、(b) 修正落地 grep 零残留）；disposition 表全落、行为零变化、pub 面零变化。

## Phase 3 — 全门禁复跑 + 冷启动复审直至通过（收口）

Targets: 本计划（Verification/Closure 回执）、`docs/logs/{执行日}-nop-dsl-compat.md`（roadmap 完成总结节）

- [ ] Proof: 九键门禁全跑（RAW 尾行原样粘贴；期望逐位 = 2476/2419+4/2421/2479+2；若测试本身被清理则记录实际计数 + `check-test-counts.mjs <实际计数>` 对账 exit 0；`report-cli` 再生 latest.json diff 为空；`digest-consistency`、`check-support-matrix`、age-docs 三检、`plan-check` 全 exit 0）。
- [ ] Add: roadmap 完成总结——`docs/logs/{执行日}-nop-dsl-compat.md` 收口节：本 roadmap 14/14 交付快照（六 face 兼容证据、审核循环、语义发现、经验沉淀清单）；prose 零完整 hash；记录注记评估（bug note/lesson 是否再需，含负面结论）。
- [ ] Follow-up（promotion trigger = 九键全绿、Phase 1–2 exit criteria 全 [x]）: coordinator 派发**冷启动独立复审审计者**（`dispatch audit` 行落 `## Closure`；身份排除：本计划 executor/drafter/reviewer + WI1–WI13 全部 actor——含 dsl-wi10-deep-auditor、dsl-wi11 五元组、dsl-wi12-planner/plan-reviewer/open-auditor、dsl-wi13-executor/fix-auditor）对交付面复审——审计对象 = lesson/guide 增补 + 两移交小项闭环 + 清理 diff（或零 diff 证明）+ 九键 RAW；复审 `accepted`（回执行**无 `findings=` 字面 token**——ruling 7）→ 收口；复审 findings → 回本计划修复循环，**直至复审 pass**；需人类裁决项转 `docs/issues/` 或显式阻塞。
- [ ] Proof: `plan-check` exit 0 + `node tools/check-plan-receipt-format.mjs` exit 0（每次回执编辑后复跑）；完成总结节落位。

Exit Criteria:

- [ ] 九键全绿不回退；复审审计者 accepted 回执在案（同 id 配对、互异 actor、身份排除全 WI1–WI13）；coordinator 勾选 roadmap WI14 checkbox（本 roadmap 14/14 收口）。
- [ ] 载荷卫生复核（prose 零完整 hash）；in-scope 项零 fuzzy 残留（anti-slacking）。

## Independence Record

- Plan author: dsl-wi14-planner · Plan review: <reviewer-session-id> · Executor: <executor-session-id> · 复审/收口审计: <fix-auditor-session-id>（冷启动，排除 WI1–WI14 全部 actor）

## Execution

- Executor: <executor-session-id>

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-10700-wi14-retrospective-cleanup-plan-1-7497b356 to dsl-wi14-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-10700-wi14-retrospective-cleanup-plan-1-7497b356
  （冷启动独立复审逐项重推：九键键位/工具面实证、WI13 移交 2 小项与 RAW 基线、lessons 05/09/10/12 dedup、lesson 12 增补、WI31/WI37 先例、ISS-0054、DIGEST-FROZEN 纪律与 WI4 载体先例、裁决 1–10、范围诚实与三阶段分解全部核实；2 项 minor 不阻塞（erratum 登记落点在执行面完成；DIGEST-FROZEN 为计划自铸术语）。评审方按 guide 于接受时翻 status → active。）

## Verification

## Closure

## Deferred But Adjudicated

### 跨 roadmap 残余（本 roadmap 收口后仍开放的 carrier 面）

- 分类：`out-of-scope improvement`（sibling carrier）
- 未阻塞结项的原因：本 roadmap 六 face 兼容证据与审核循环全部交付；残余开放项均有实名 carrier——ISS-0054 第 1/2 项（通道扩容人类批准，carrier=nop-parity-acceptance）、多段名 validate case（同上）、suite checks README「FIRST dot」修正（erratum 已登记，载体=下次套件变更轮）、db-migration 173 case（`nop-db-schema-compat` WI3/WI13）。
- 需要后续计划：`no`（由各 carrier roadmap 自行承载；本 roadmap 14/14 收口）
