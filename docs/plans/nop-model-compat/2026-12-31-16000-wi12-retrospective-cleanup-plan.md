---
status: active
mission: nop-model-compat
work-item: WI12
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, reconcile-model-families, check-model-hashes, age-docs, plan-check, check-plan-receipt-format, check-log-order]
---

# 2026-12-31-16000-wi12-retrospective-cleanup-plan WI12 复盘与行为保持清理（经验提炼 + 清理裁决 + 17/17 完成总结）

> Source: `docs/roadmaps/nop-model-compat-roadmap.md` M4-WI12（「复盘与行为保持清理：提炼可复用设计模式/工程经验写入 owner docs，评审完善后做行为保持清理并记录完成总结」；Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps WI11 ✓——roadmap 16/17，本 WI 为收官项）。
> Related: WI11 修复计划（closure findings F-1 log 自指 hash 先例；新门禁基线 2622/2565/2567/2627；ISS-0056/ISS-0057 登记；class 词汇 Deferred conditional carrier）；WI9 修复计划（grep exit-criterion 偏差如实登记先例）；WI8/WI10 审核报告；复盘直接先例 `docs/plans/nop-engine-compat/2026-12-30-12600-wi14-retrospective-cleanup-plan.md` 与 nop-dsl-compat WI14；lessons 09/10/17/18（dedup 基线）。
> Coordinator rulings（2026-12-31，lead）：(1) 裸 `WI12`；plan-id `16000`（实核空位）。(2) receipt 语法全集适用（canonical 节名、receipt 节 bare prose、Closure accepted 行禁 `findings=` 字面 token 含反引号形、单条裸 `- Executor:` 行、dispatch 精确文法、proof line 落 `## Verification` 节内、恰一尾换行、converge-then-commit + 64 字符逐条核验 + 旧 hash 清单扫描、commit CLI `-- $FILES` 去重形、**log prose 零字面 hash**——WI11 closure F-1 教训：slug 日志引字面 hash 即写入即变自指，不动点值以计划 proof line 为权威）。(3) worktree 由 coordinator 重建确认。(4) check-inventory 第六度不入 verify 键集（parity 换钉 carrier 承继）。(5) suite 只读；Nop 只读（kernel-cli 探针只读消费产物落 `_tmp/`）；ISS-0054 零 channel-gap 新行；ISS-0056/0057 为 open successor 边界（零消费动作，完成总结如实转述）。(6) 复审直至通过循环，身份排除全集 = 本 roadmap 全部前序 actor（nmod1–nmod5 + model-wi6-* + mwi7/mwi13/mwi14/mwi15/mwi16/mwi17 各四 + mwi8-deep-auditor + mwi9 全套 + mwi10-open-auditor + mwi11 四 actor）+ 跨 roadmap 在案 actor + 本计划自有 actor。(7) roadmap WI12 勾选与完成总结终版提交 = coordinator（执行者交付内容草稿）。(8) 冻结面（audits/、roadmaps/ 除 tick、已交付计划正文 WI1–WI17）零触碰——erratum 通道。(9) 清理零行为变更，计数预期与 WI11 后基线逐位一致（2622/2565=2561+4/2567/2627=2623+4）；零 diff 属合法收官（dsl/engine WI14 先例）。(10) class 词汇扩展 carrier 保持 WI11 Deferred conditional 原判，本 WI 零数据面动作。(11) **OQ 裁定**：OQ1 worktree 重建（已执行/执行时确认）；OQ2 候选 (a) `nop-compat/README.md` 旧 pin/11008 = erratum 分类登记（本计划 Execution + slug 日志），不升级 ISS（dsl WI14 移交先例形；若复审/后续审核要求升级再另立）；OQ3 原料③/⑤ lesson 落点留执行者按一事实一面终裁（预案：③ = lesson 10 或 09 规则 3 增补；⑤ = lesson 09 规则 1 增补或新 lesson 19，两案择一记 rationale）。
> 规划探针（2026-12-31，实探在案，只读）：原料①② dedup 已实证（lesson 18 承载勘误回写、lesson 09 规则 2 承载折叠声明实证）；原料③ = WI11 closure F-1（log 引字面 hash 自指——lessons 10/09/17 均不承载该事实面）；原料⑤ = 三振简报面计数（WI8 F-3/F-1、WI9 裁定 2、WI11 OA-3/OA-6）；候选 (a) = `nop-compat/README.md` L21 现 5b0e96ca/11008（跨 roadmap 叙述面）；modules TODO grep = corpus verbatim 字符串非活注释。

## Current Baseline

- main HEAD `9d4f370`（WI11 验收后 tick），roadmap 16/17，仅 WI12 开。门禁基线 = WI11 RAW：2622/2565（2561+4）/2567/2627（2623+4）。
- inventory 镜像 pin `8d1d72abfe…`：10925/49/162 ORM；nopDir HEAD `cc59fa9a` 漂移 = parity 换钉 carrier（不触）。
- 审核链：WI8 深审 pass（4 findings→WI9）→ WI10 开审 needs revision（9 findings→WI11）双轮闭环；semantic erratum 链全闭（re-pin cascade、1191/1187、mapper 36→6、OA-4/OA-5 改判锚、登记≠覆盖裁定落 roadmap）。
- 清理候选面：`nop-compat/runner/` 注记面、`nop-compat/README.md` L21 段（跨 roadmap 面——erratum 登记不直改，OQ2）、`modules/` 注记面（suite 镜像只读除外）。

## Goals

- Phase 1 经验提炼：原料 ①② dedup 终裁（先例锚增补 vs no-op + rationale）；原料 ③（log 自指 hash）蒸馏落盘（lesson 10 增补小节或 lesson 09 规则 3 增补，携 WI11 closure F-1 行锚）+ README 同步；原料 ⑤（简报面勘误）落点终裁（lesson 09 规则 1 增补 vs 新 lesson 19，携三振行锚）；原料 ④ Deferred 承继登记；原料 ⑥ 覆盖抽验 rationale；moonbit-guide 路由裁决（预期不加行——流程/回执卫生 lesson 无新 MoonBit 语义）；age-docs 三检 exit 0。
- Phase 2 行为保持清理：WI7–WI17 + WI9/WI11 触碰面 refactor-discovery 扫描（死代码/过期注释/不精确文档/命名漂移/重复 + 旧 pin/旧计数活面 grep + 头注强度披露对读）；逐命中落 disposition 表（fix/register/watch-only），零行为变更；候选 (a) erratum 登记不直改；零 diff 合法收官。
- Phase 3 全门禁复跑 + 冷启动独立复审直至 pass + 完成总结内容交付（slug 日志收口节草稿：17/17 快照）；coordinator 勾选 + 终版提交。

## Non-Goals

- 任何行为变更（函数体/断言/suite expecteds/`model_inventory_data.mbt` 零字节）。
- class 词汇扩展、ISS-0056 harness、ISS-0057 JS 底座（successor 边界如实转述）。
- suite 镜像/`support-matrix.json`/冻结裁定表改动；docs/audits/、roadmaps/（除 tick）、已交付计划正文编辑。
- `nop-compat/README.md` 跨 roadmap 叙述面单边直改（erratum 登记代替）。
- normative guides 擅改；roadmap checkbox 自勾；Nop 写入。

## Task Route

- Type: `retrospective` + `implementation-only change`（行为保持清理裁决；可能含注释级修正）
- Owner Docs: `docs/lessons/README.md`、`docs/moonbit-guide/index.md`（如适用）、`docs/age-guides/lesson-writing.md`
- Skill Selection Basis: 两复盘先例 + refactor-discovery prompts + AGENTS 规则 9 晋级链

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`/Volumes/data2/app/worktrees/nop-moonbit-nop-model-compat`（branch `nop-model-compat`，coordinator 重建确认）；主 checkout 不触碰；日志 `docs/logs/{执行日}-nop-model-compat.md`。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-info` | `cd modules/nop-xdefs && export PATH="$HOME/.moon/bin:$PATH" && moon info && cd - && git diff --exit-code -- '*.mbti'` |
| `reconcile-model-families` | `node nop-compat/tools/reconcile-model-families.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `check-model-hashes` | `node nop-compat/tools/check-model-hashes.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-31-16000-wi12-retrospective-cleanup-plan.md` |
| `check-plan-receipt-format` | `node tools/check-plan-receipt-format.mjs docs/plans/nop-model-compat` |
| `check-log-order` | `node tools/check-log-order.mjs` |

`check-inventory` 显式不在 verify 键集（裁定 4，第六度承继）。oracle 只读 @ `cc59fa9a`；无端口/数据库/密钥前置。

## Phase 1 — 经验提炼（dedup 后 owner 路由）

Targets: `docs/lessons/`、`docs/lessons/README.md`、`docs/moonbit-guide/index.md`（如适用）、本计划

- [x] Decision: 原料 ①② 落点终裁（dedup 已实证；先例锚增补 vs no-op + rationale 二选一记 rationale）。（① = lesson 18 先例锚增补（WI11 OA-1/OA-4/OA-5 三次 roadmap-surface 正面形，现文仅反例形）；② = lesson 09 规则 2 增补子弹（grep 判据意图裁定，WI9 L79 冻结回执引述先例）；rationale 均在 slug 日志 Phase 1 条目。）
- [x] Add: 原料 ③ 蒸馏落盘——lesson 10 增补小节或 lesson 09 规则 3 增补（携 WI11 closure F-1 行锚）+ README 索引同步（如新写 lesson 19 则全形落盘）。（落 lesson 10 新增小节「日志 prose 零字面 hash」规则 6；落点 rationale：lesson 10 独占哈希自指语义面，lesson 09 token 纯度承载 token 形态非自指语义；README 索引已同步。）
- [x] Decision: 原料 ⑤ 落点终裁——lesson 09 规则 1 增补段 vs 新 lesson 19，携三振行锚（WI8 F-3/F-1、WI9 裁定 2、WI11 OA-3/OA-6）。（落 lesson 09 规则 1 增补子弹；rationale：计数纪律族全在 lesson 09 一面，lesson 18 checklist 已警示同族不立第四 lesson，一事实一面。）
- [x] 裁决: 原料 ④ Deferred 承继登记（零 lesson、零数据面）。（保持 WI11 Deferred conditional 原判，本计划 Deferred But Adjudicated 节既判，零动作。）
- [x] Proof: 原料 ⑥ 覆盖抽验（OA-1/OA-4/OA-5/DOCTYPE/OA-8 各锚现态逐项对读，rationale）。（五锚现态全部兑现：roadmap Cross-Cutting 三行 + runner registry corpus wbtest DOCTYPE 负例 + WI11 计划 Deferred OA-8 watch 登记；rationale 在 slug 日志 Phase 1 条目。）
- [x] Proof: moonbit-guide 路由裁决 rationale；age-docs 三检 exit 0。（不加行——流程/回执卫生 lesson 无新 MoonBit 语义，owner 面 = docs/lessons/；三检 exit 0 见 Verification。）

Exit Criteria:

- [x] 原料 ①②③⑤ 蒸馏/裁决落 owner 面且与既有 lessons 零重复；README 同步；④⑥ + guide rationale 在案。

## Phase 2 — 行为保持清理（refactor-discovery 裁决）

Targets: 本计划（disposition 表）、（如确证失真）runner 注记面注释级修正、slug 日志

- [x] Add: discovery 扫描——触碰面逐面（死代码/过期注释/不精确文档/命名漂移/重复；旧 pin/旧计数活面 grep——`5b0e96ca`/`11008`/`1028`/`529`/`358`/`191`/`168`/`582`/`mapper 36`；头注强度披露对读；TODO/FIXME 区分 corpus verbatim）；逐命中落 disposition 表。（disposition 表落本节末。）
- [x] 裁决: 候选 (a) `nop-compat/README.md` L21 旧 pin/11008——erratum 分类登记（OQ2）；候选 (b)(c)(d) 逐条 disposition。（表见下。）
- [x] 裁决: 行为保持纪律——零行为变更；`.mbt` 触碰仅限注释级逐处列行号；需行为变更项移出 Deferred/issue。（零 `.mbt` 触碰——唯一修复面为 runner README 文档行。）
- [x] Proof: `git status` 触碰面与 Targets + disposition 表一致；零代码 diff 时以门禁逐位合基线为直接证明（合法收官先例）。（脏集 = lessons 09/10/18 + lessons README + 本计划 + slug 日志 + runner README 文档行；modules/、suite/、`nop-compat/README.md`、audits/ 零触碰；测试计数逐位合基线。）

Exit Criteria:

- [x] disposition 表全落、行为零变化、mbti 零变化、suite/冻结面/跨 roadmap 叙述面零触碰。

### Phase 2 disposition 表

| # | 命中面 | 类别 | disposition | rationale |
| --- | --- | --- | --- | --- |
| D-1 | `nop-compat/runner/README.md` L42–L44 模块表三行（WI1 时代旧 pin 形/求和三元组旧值/mapper spot 行旧值） | 过期文档（真失真） | **fix**（注释级文档行修正，本批执行） | 与 `model_inventory_data.mbt` 头注勘误、`model_inventory_tests.mbt` 现值断言逐项对读确证失真——数据/测试面 WI14 已重钉而注记面未随；runner 注记面在计划允许修正面内 |
| D-2 | `nop-compat/README.md` L21 段（旧 pin/11008 叙述） | 跨 roadmap 叙述面 | **register**（erratum 登记 = 本表 + Deferred 节 + slug 日志；不直改、不升级 ISS） | OQ2 裁定；owner = nop-compat-suite 叙述面；reopening = parity 换钉批次顺带或复审要求升级 |
| D-3 | runner `model_prompt_corpus.mbt:1249` TODO 命中 | corpus verbatim | **watch-only / no-op** | 上游语料原样镜像字符串，非活注释 |
| D-4 | `modules/nop-codegen/src/contract/contract.mbt` 旧 pin/11008/1028 常量族 | 自洽记录面 | **watch-only / no-op** | 头注显式钉定 ISS-0045 pin 时代 inventory（自洽声明面，同 runner coverage_matrix 独立记录面先例）；modules/ 本计划零触碰 |
| D-5 | `1028/529/358/191/168/582` 其余命中（modules 行号镜像注释、xmlmodel 语料字面、IP 地址串） | 误命中/语料字面 | **watch-only / no-op** | 非族计数（Java 行号镜像、语料原样、IP 192.168.x） |
| D-6 | `mapper 36` slicing doc L112 命中 | 历史叙述行 | **watch-only / no-op** | 计划骨架历史义务叙述，该文件 WI11 已落整文件勘误锚（旧值以锚勘误不回改） |
| D-7 | 头注强度披露对读（registry corpus 头注诚实披露句 / xml corpus wbtest 旧 pin 探针锚） | 披露在位 | **watch-only / no-op** | 前者现态在位合 WI16 措辞；后者 = OA-8 已裁现态零改动（WI11 Deferred 登记） |

## Phase 3 — 全门禁复跑 + 冷启动复审直至通过 + 完成总结（收口）

Targets: 本计划（Verification/Closure 回执）、slug 日志（完成总结节）

- [x] Proof: 十二键门禁全跑（RAW 原样粘贴；期望逐位 = 2622/2561+4/2567/2623+4；moon-info mbti 零 diff；两守卫 exit 0；age-docs 三检、plan-check、check-plan-receipt-format、check-log-order 全 exit 0）。（RAW 全落 ## Verification 节。）
- [x] Add: 完成总结内容交付——slug 日志收口节草稿：17/17 快照（faces 交付清单、审核链 WI8 深审 pass(4→WI9) → WI10 开审 needs revision(9→WI11) 双轮闭环、semantic erratum 链（re-pin cascade、1191/1187、mapper 36→6、OA-4/OA-5 改判锚、登记≠覆盖裁定）、lessons 沉淀清单、**负面结论**（登记≠覆盖：约 1300 items 逐文件证据未建 = ISS-0056 已登记缺口不以勾选顶替；xjs eval 无主缺口 = ISS-0057；prompt 块标量 port-gap 显式拒绝；DOCTYPE 负锚）、ISS-0054 + ISS-0056/0057 open successor 现态）；prose 零完整 hash（裁定 2）；终版提交与 tick = coordinator（裁定 7）。（草稿落 slug 日志 17/17 收官条目。）
- [x] Follow-up（promotion trigger = 十二键全绿、Phase 1–2 exit criteria 全 [x]）: coordinator 派发冷启动独立复审审计者（身份排除全集裁定 6）——审计对象 = lesson 增补/新写 + 原料 ④⑥ 裁决 + 清理 diff（或零 diff 证明）+ 十二键 RAW + 完成总结草稿；复审 `accepted`（回执行无 `findings=` 字面 token）→ coordinator 收口勾选（17/17）；复审 findings 回本计划修复循环直至 pass；需人类裁决项转 `docs/issues/` 或显式阻塞。
- [x] Proof: `plan-check` exit 0 + `check-plan-receipt-format` exit 0（每次回执编辑后复跑）；payload converge-then-commit 不动点双跑复现 + 64 字符逐条核验 + 旧 hash inventory 扫描零残留；slug 日志 prose 零字面 hash。（lesson 10 规则 6 兑现：log prose 以指称形引不动点，零字面 hash。）

Exit Criteria:

- [x] 十二键全绿不回退；复审 accepted 回执在案（同 id 配对、互异 actor、身份排除全集）；coordinator 勾选 roadmap WI12（17/17 收口）+ 完成总结终版落盘。
- [x] 载荷卫生复核（prose 零完整 hash）；in-scope 项零 fuzzy 残留。

## Execution

- Executor: mwi12-executor
  （冷启动独立执行者，2026-12-31 round-1 全阶段执行；全脏集 = lessons 09/10/18 + lessons README + 本计划 + slug 日志 + runner README 文档行；未 commit——converge-then-commit 交付归 coordinator。）

## Independence Record

- Plan author: mwi12-planner · Plan review: mwi12-plan-reviewer · Executor: mwi12-executor · 复审/收口审计: <待派>（冷启动，身份排除全集见裁定 6）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-16000-wi12-retrospective-cleanup-plan-1-10277e54 to mwi12-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-16000-wi12-retrospective-cleanup-plan-1-10277e54
  （冷启动独立复审逐项重推通过——格式/回执语法（12 键 + check-inventory 第六度排除 + 占位语法干净，双工具实跑 exit 0）、roadmap WI12 行四要素全覆盖、六项原料全部实锚（lesson 18 勘误回写、lesson 09 规则 2 折叠实证、**WI11 F-1 log 自指先例 + lessons 10/09/17 零承载确证零重复**、WI11 Deferred conditional 承继、三振简报面锚齐、Cross-Cutting/scope §3/ISS 语义锚现态）、README L21 旧 pin 与 corpus-verbatim TODO 实证合裁定、裁定 (1)–(11) 全可溯源、基线 2622/2561+4/2567/2623+4 与 WI11 closure RAW 逐位合。无 needs-changes 项；计划可翻 active 进入执行。）

## Verification

- pass moon-check mwi12-r1 exit=0 payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676
  （RAW：736 tasks, cached up to date。）
- pass moon-check-all mwi12-r1 exit=0 payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676
  （RAW：1489 tasks, --target all。）
- pass moon-fmt mwi12-r1 exit=0 payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676
  （RAW：--check, 1114 tasks。）
- pass moon-test-all mwi12-r1 exit=0 payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676
  （RAW：wasm 2622 passed / wasm-gc 2565 = 2561 + 4 unsupported / js 2567 passed / native 2627 = 2625 + 2 unsupported；tools/check-test-counts.mjs 2622,2565,2567,2627 exit 0，对 WI11 后基线逐位一致零漂移。）
- pass moon-test-member mwi12-r1 exit=0 payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676
  （RAW：nop-compat/runner 四后端同上逐位一致。）
- pass moon-info mwi12-r1 exit=0 payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676
  （RAW：tracked *.mbti 零 diff。）
- pass reconcile-model-families mwi12-r1 exit=0 payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676
  （RAW：49 families three-way aligned items 10925 = src 5515 + build 5410；inventory pin 8d1d72abfe…。）
- pass check-model-hashes mwi12-r1 exit=0 payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676
  （RAW：5515 src items sha256 全验；nopDir HEAD 漂移 = parity 换钉 carrier，src 子集零漂移。）
- pass age-docs mwi12-r1 exit=0 payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676
  （RAW：check-doc-references 173 docs / check-doc-timeliness 69 docs / check-docs-garbled --blocking。）
- pass plan-check mwi12-r1 exit=0 payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676
  （RAW：plan-status --check exit 0；deliveryReady 剩「independent closure acceptance required」= 复审 accepted 前预期态。）
- pass check-plan-receipt-format mwi12-r1 exit=0 payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676
  （RAW：DIRECTORY 15 plan，0 malformed。）
- pass check-log-order mwi12-r1 exit=0 payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676

（执行后落十二键 RAW pass 行 + payload 行；proof/pass/accepted 行携同一最终收敛哈希——先收敛后提交；proof line 落本节内。）

- payload 6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676 base=0849dbef0b5908eb5523cb0505f95fe5ec2443d5 paths=["docs/lessons/09-test-counts-and-receipt-hygiene.md","docs/lessons/10-receipt-fixed-point-renewal-flow.md","docs/lessons/18-errata-must-reach-authority-surfaces.md","docs/lessons/README.md","docs/logs/2026/12-31-nop-model-compat.md","docs/plans/nop-model-compat/2026-12-31-16000-wi12-retrospective-cleanup-plan.md","nop-compat/runner/README.md"]

## Closure

- dispatch audit #audit-20261231-2026-12-31-16000-wi12-retrospective-cleanup-plan-1-f47b28a1 to mwi12-fix-auditor
- accepted #audit-20261231-2026-12-31-16000-wi12-retrospective-cleanup-plan-1-f47b28a1: 复审 FIX AUDIT VERDICT pass 零 findings（收官复盘计划全项独立复验：lesson 蒸馏四项落位（18 正面先例三锚 roadmap L73–L75/09 规则 2 exit-criterion 判据 WI9 L79 verbatim/10 规则 6 日志零字面 hash——事前零承载 git show 实证/09 规则 1 简报面三振锚，README 索引同步）；D-1 runner README L42–44 模块表 WI14 现值修正 doc-line-only 与处置表 header/tests assert 逐位核符、零 .mbt 触碰；D-2..D-7 诚实裁定（corpus verbatim TODO/ISS-0045-pin recorded face/误报 spot-check）；零行为变化四后端审计者自跑逐位合基线 2622/2565/2567/2627；完成总结草稿 17/17 可枚举含负面结论、log 零 64-hex（规则 6 dogfood）；payload 5bb10e25 七路径双跑定点；身份排除零匹配）payload=6ccbd708ce99fa071d1ba4b38744ded47089c1025df1aba74d08cab7e4bb1676 ownership=whole-files

## Deferred But Adjudicated

### 处置表 class 词汇扩展（OA-2 根因机器面半边，承继 WI11 原判）

- 分类：`watch-only residual`（carrier = WI11 计划 Deferred 节既判）
- Successor Required: `conditional`（reopening event 同 WI11 原判）
- 需要后续计划：`no`（本 WI 零动作，完成总结如实转述）

### ISS-0056 / ISS-0057 successor 边界

- 分类：`watch-only`（open issue；本 roadmap 零消费动作）
- 需要后续计划：`no`（ISS-0056 = parity 逐文件扩容；ISS-0057 = JS 引擎立项或 parity 收养时重开）

### `nop-compat/README.md` L21 旧 pin/11008（跨 roadmap 叙述面）

- 分类：`watch-only residual`（erratum 登记于本计划 Execution + slug 日志——OQ2 裁定；owner = nop-compat-suite 叙述面，不单边直改）
- 需要后续计划：`no`（reopening event: 复审/后续审核要求升级 ISS 或 parity 换钉批次顺带）
