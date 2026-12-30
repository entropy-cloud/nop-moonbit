---
status: active
mission: nop-engine-compat
work-item: WI13
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-info, digest-consistency, report-cli, age-docs, plan-check, check-support-matrix]
---

# 2026-12-30-12300-wi13-open-audit-findings-fix-plan WI13 开放式审核 findings 自动修复（F-1 LV decode 语义真相修正 + F-2 erratum 权威面回写 + F-3 D-10 措辞对齐实现 + F-4 计数快照口径）

> Source: `docs/audits/2026/2026-12-30-2245-engine-compat-open-audit.md`（冻结开放式审核报告，verdict `passes open-ended audit`，恰 4 findings：F-1 P2、F-2 P2、F-3 P3、F-4 P3；全部 Disposition carrier=WI13）
> Related: WI12 开放式审计报告（findings 来源，附可重放探针 `/tmp/wi12-open-audit-probe/lv_audit_probe_wbtest.mbt` 全源）；WI15 closure 回执（PDFBox 22→21 勘误登记处）；WI11 修复计划 `2026-12-30-12000-wi11-deep-audit-findings-fix-plan.md`（两步协议 + 小口径修复循环结构先例）；dsl-compat WI13 修复先例 `docs/plans/nop-dsl-compat/2026-12-30-10500-wi13-open-audit-findings-fix-plan.md`
> Coordinator rulings（2026-12-30，lead dispatch）：(1) 本计划仅消费 WI12 报告四 findings，不新增发现项；(2) 全部修复 = 文档真相修正 + 夹具注释/向量面，零行为修改、零姿态翻转；(3) 冻结面（docs/audits/、docs/roadmaps/、nop-compat/suite/、contract.mbt、已交付计划正文）零触碰；(4) 夹具 decode-side 真相向量落**既有测试体内**（新增断言而非新增 test），四后端 Total 计数零漂移；(5) worktree `../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`，自 main HEAD `fe90d8e` 分叉），日志 `docs/logs/2026/12-30-nop-engine-compat.md`；(6) executor 交付 draft 计划即停——coordinator 走 plan review + activation 后另行派发执行。

## Current Baseline

- Engine-compat M2 全交付 + WI10 深审 + WI11 修复 + WI12 开放式审计 verdict `passes open-ended audit` @ main HEAD `fe90d8e`（本 worktree 分叉点）；四后端基线 RAW 2548/2491=2487+4/2493/2553=2551+2（WI12 Dimension 0 独立实跑逐位一致，md5 280e573beea48eecad69e374a5b7b42a 零漂移）。
- **F-1 现态（P2）**：owner doc §9 四态表显式拒绝行（`docs/moonbit-guide/05-nop-platform/data-formats-and-records.md:256`）声明解码侧拒绝形「`LV len > max（ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG）`」。实现面 `modules/nop-record-codec/src/codec/scalar.mbt:197-204` TLVBytes decode 分支仅 `len == 0 → 空体` 与 `read_bytes(len)` 两形态——无 declared-length 概念参数，wire 声明 len 静默接受，缓冲不足 → `NoEnoughData`；唯一超长检查在 encode 侧体长 > 0xFFFF（`scalar.mbt:146-153`）。夹具组头注释（`codec_contract_fixtures_wbtest.mbt:278-281`）锚「`len>max → ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG L37-40 [S]`」，但其「超长拒绝」向量实为 encode 侧 0xFFFF 检查——与上游 L37-40 decode declared-length 构造不同面。WI12 探针实跑 RAW：wire len=0x00FF、体 3 字节 → `PROBE RESULT: NoEnoughData (no declared-length face: wire len silently accepted)`（Total 27/27）。
- **F-2 现态（P2）**：WI15 closure 勘误（PDFBox 22→21）只落计划回执 prose 与日志，normative 权威面残留 stale 计数——owner doc §7 探针段（`:163`「`pom.xml + 22 main java（… extract/parser 五件、tabula 八件 …）`」）+ §7 四态表 channel-gap 行（`:186`「`22 main java @pin`」）；同段 commonmark 行（`:165`）自相矛盾「`5 main java`…（六文件点名）`6 main java 429 行总量`」+ 四态表行（`:188`「`5 main java @pin`」）。本计划 executor @pin 独立复放：`git -C /Volumes/data2/app/nop-entropy-wt/nop-entropy-master grep -l "org.apache.pdfbox" 5b0e96ca -- nop-format/nop-pdf | grep "src/main" | wc -l` → **21**；markdown main = **6**（六文件点名自洽）。**边界裁决修正记录**：审计报告 F-2 stale 面清单含 `nop-compat/runner/support-matrix.json` format note「22 main java」——executor @ `fe90d8e` 逐字验证 `grep -c "22 main java" nop-compat/runner/support-matrix.json` = **0**，format note 实含计数仅 27/74/57/38/9/31/10（均准确）：矩阵面**无需编辑**（审计者该清单项 stale，非矩阵漂移；`check-support-matrix` 门禁照常复跑证明零触碰可过）。
- **F-3 现态（P3）**：§6 偏差清单 D-10 行（`:151`）「`| D-10 | compare(BigInteger) | 任意精度数字段 | Int64 投影（超 Int64 数字段名落闭面之外） | nop-ooxml README 降级表 |`」。实现 `modules/nop-ooxml/src/ooxml/part_name.mbt:446-476` `compare_numeric_runs` = 前导零修剪 + 长度比较 + 逐位数字差——对 pchar 闭面内非负数字段 BigInteger-exact，**无 Int64 溢出上界**。方向 = 声明弱于实现；偏差清单须与代码一致。
- **F-4 现态（P3）**：module map `nop-report` 行（`docs/architecture/nop-moonbit-module-map.md:195`）「`src/report 单包 33 测试`」——executor 实测 `grep -c "^test "`：`report_wbtest.mbt` 33 + `report_slice_fixtures_wbtest.mbt` 12 = **45**（WI8 slice 后模块总）；owner doc §9（`:243`）「`INV-C1~C6 + 19 测试实态`」——`codec_wbtest.mbt` 19 + `codec_contract_fixtures_wbtest.mbt` 7 = **26**。措辞使冷读者按「单包/实态总数」理解即落空；属快照口径歧义非事实错误。mqtt 29 = 10+19 抽验通过（不动）。
- dedup 背景：ISS-0054 族（Nop 侧零触碰）、lesson 09（RAW 尾行原样）/lesson 12（探针产物落 `_tmp/`）；「erratum 只落回执不回写权威面」为 WI15/WI10 两度出现的弱证明形态（WI12 报告 C3），本计划以 F-2 回写闭合该实例；不与既有 bug/issue 记录重复。

## Goals

- F-1：§9 显式拒绝行真相修正——LV 拒绝形限定为 encode 侧体长 > 0xFFFF（u16 位宽）+ decode 侧实态明示（wire len 原样接受、无 declared-length 面、缓冲不足 → NoEnoughData；上游 L37-40 declared-length 拒绝 = D-31 元模型收窄面之外）；夹具组头注释同批诚实证锚（LV「超长拒绝」向量 = encode 侧 0xFFFF 检查）；既有 LV 测试体内新增 decode-side 真相断言（wire len 0x00FF 静默接受 + 截断 → NoEnoughData，即 WI12 探针本质落可回放夹具——lesson 12 结论落 artifact）。**零新增 test**，Total 计数零漂移。
- F-2：erratum 回写权威面（one-fact-one-surface）——§7 探针段与四态表行 22→21、五件→四件、八件→七件、补勘误指针（WI15 closure 回执 + WI12 报告 F-2）；commonmark 5/6 矛盾统一为 6（探针段六文件点名 + 429 行总量自洽、四态表行 5→6）；`support-matrix.json` **零编辑**（executor 验证其无 22 残留——审计清单该项 stale，见 Current Baseline F-2 修正记录）。
- F-3：D-10 行措辞对齐实现——「Int64 投影（超 Int64 数字段名落闭面之外）」改为「前导零修剪 + 长度 + 逐位数字差比较（pchar 闭面内非负数字段 BigInteger-exact，无 Int64 上界）」。
- F-4：计数快照口径精确化——module map nop-report 行「33 测试」→「WI8 前时点 33 + WI8 slice 12 = 45 测试」形；owner doc §9「19 测试实态」→「19 + contract 夹具 7 = 26 测试」形（现态为权威、时点拆分为注记）。
- 修复后十键门禁复跑不回退：四后端 RAW 与基线 `fe90d8e` 逐位一致（零新增 test、零行为修改，预期零漂移）；`contract.mbt` 与其余夹具文件、suite 镜像零触碰。
- erratum 核验：docs/audits/ `git diff` 空、docs/roadmaps/ `git diff` 空、`nop-compat/suite/` 零字节改动。

## Non-Goals

- docs/audits/ 与 docs/roadmaps/ 任何编辑（冻结面；roadmap checkbox 权威 = coordinator）。
- suite 镜像（`nop-compat/suite/`）任何改动；零新 test、零 caseOverride、零 runner adapter、零矩阵姿态翻转。
- `nop-compat/runner/support-matrix.json` 编辑（F-2 executor 验证其无 22 残留；WI12 报告该清单项 stale 已在案）。
- `contract.mbt` 与既有夹具文件除本计划点名的组头注释/测试体两处外任何触碰。
- codec/compare 任何行为修改（纯注释 + 断言追加 + 文档真相修正）；无 declared-length decode 面的**实现**补齐（WI12 residual watchfulness：仅当未来放开 RecordObjectMeta 元模型面才须补，本计划不补）。
- module map `nop-record-codec` 行「19 测试」（`:205`）与 `nop-report` §10 引文等 F-4 同族未点名措辞（audit 仅 carrier nop-report 行 + §9 两处；同族条目留冷读者按新口径自行折算，不在本计划扩散触碰面）。
- mqtt 29 计数行（抽验通过，不动）。

## Task Route

- Type: `bug investigation` → `implementation-only change`（audit findings 修复：文档真相修正 + 注释证锚 + 测试体断言追加）
- Owner Docs: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`（§6/§7/§9）、`docs/architecture/nop-moonbit-module-map.md`（nop-report 行）
- Skill Selection Basis: WI11 修复先例 + audit-execution.md findings 消费方法 + plan-authoring-and-execution.md

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`/Volumes/data2/app/worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`，自 main HEAD `fe90d8e` 分叉——已创建确认）；主 checkout 不触碰；日志写 `docs/logs/2026/12-30-nop-engine-compat.md`（worktree slug 后缀形）。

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-30-12300-wi13-open-audit-findings-fix-plan.md` |
| `check-support-matrix` | `node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json --report nop-compat/reports/latest.json` |

oracle 只读 checkout（全程只读）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca`——F-2 计数复放）；WI12 探针工作区 `/tmp/wi12-open-audit-probe/`（只读参照，不追加）。无端口/数据库/密钥前置；`NOP_PG_LIVE_TESTS` 不设。

## Phase 1 — F-1/F-2/F-3/F-4 外科修复

Targets: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`（§6 D-10 行、§7 两段、§9 两处、§9 显式拒绝行）、`docs/architecture/nop-moonbit-module-map.md`（nop-report 行计数短语）、`modules/nop-record-codec/src/codec/codec_contract_fixtures_wbtest.mbt`（组头注释 + LV 测试体断言）、本计划 Execution/Verification 记录

- [x] Fix: F-1 §9 显式拒绝行——`:256` 行 LV 子句「`LV len > max（ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG）`」改为 encode 侧限定形（如「`LV encode 体长 > 0xFFFF（DecodeLengthTooLong，u16 位宽）`」）+ 行内补 decode 实态限定（「LV decode 无 declared-length 面：wire len 原样接受、缓冲不足 → NoEnoughData；上游 L37-40 declared-length 拒绝 = 元模型收窄面之外」）；行尾锚「`RecordErrors.java :71；LVFieldBinaryCodec L37-40`」同步校正（0xFFFF 检查锚 `scalar.mbt` encode 面）。
- [x] Fix: F-1 夹具组头注释——`codec_contract_fixtures_wbtest.mbt:278-281` 注释中「`len>max → ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG L37-40 [S]`」改为诚实双面锚：LV「超长拒绝」向量 = encode 侧体长 > 0xFFFF（u16 位宽）；decode 侧无 declared-length 面（wire len 静默接受、截断 → NoEnoughData），上游 L37-40 分支属 declared-length 构造、在 D-31 元模型收窄面之外。
- [x] Fix: F-1 decode-side 真相向量——既有测试 `codec-field [V] FixedStr pad/overflow-fail + LV empty/oversize-reject` 体内（LV roundtrip 向量之后）追加两段断言（**不新增 test**）：(a) 手工构造 wire len=0x00FF + 3 体字节 → `decode_field` 产出 NoEnoughData（非 DecodeLengthTooLong——wire len 被静默接受）；(b) 注释引用 WI12 探针 RAW 结论（`PROBE RESULT: NoEnoughData …`，`/tmp/wi12-open-audit-probe/lv_audit_probe_wbtest.mbt`）作可回放对读锚。
- [x] Fix: F-2 §7 探针段——`:163` 行「`pom.xml + 22 main java（… extract/parser 五件、tabula 八件 …）`」改「`pom.xml + 21 main java（… extract/parser 四件、tabula 七件 …）`」+ 行尾补勘误指针（「22→21/五→四/八→七勘误：WI15 closure 回执 + WI12 开放式审核 F-2」）。
- [x] Fix: F-2 §7 四态表 channel-gap 行——`:186` 行「`22 main java @pin`」→「`21 main java @pin`」。
- [x] Fix: F-2 commonmark 计数统一——`:165` 行「`命中 pom.xml + 5 main java`」→「`命中 pom.xml + 6 main java`」（与同句六文件点名及「6 main java 429 行总量」自洽）；`:188` 四态表行「`5 main java @pin`」→「`6 main java @pin`」。
- [x] Fix: F-3 D-10 行——`:151` 行偏差描述「`Int64 投影（超 Int64 数字段名落闭面之外）`」改为「`前导零修剪 + 长度 + 逐位数字差比较（pchar 闭面内非负数字段 BigInteger-exact，无 Int64 上界）`」；行尾锚补 `part_name.mbt` compare_numeric_runs 行锚。
- [x] Fix: F-4 计数口径——module map `:195` nop-report 行「`src/report 单包 33 测试`」→「`src/report 45 测试（WI8 前 report_wbtest 33 + WI8 slice 夹具 12）`」形；owner doc `:243` §9「`INV-C1~C6 + 19 测试实态`」→「`INV-C1~C6 + 26 测试实态（codec_wbtest 19 + contract 夹具 7）`」形。
- [x] Proof: erratum 核验——`git diff --stat docs/audits/ docs/roadmaps/` 为空、`git status nop-compat/suite` 零文件、`git diff` 涉及面 = owner doc 六处 + module map 一处 + 夹具注释/测试体一处 + 日志/计划记录面（`contract.mbt` 与其余夹具文件零触碰逐路径实证）。

Exit Criteria:

- [x] 收口日志条目含 WI12 报告 F-2 勘误行（见 Phase 2 Fix）；
- [x] §9 显式拒绝行读为「encode 侧 0xFFFF 超长 + decode 侧 wire len 接受/NoEnoughData 兜底」，与 `scalar.mbt:146-153/:197-204` 实现逐字对读一致。
- [x] 夹具注释双面锚诚实；新增两段断言实跑通过且**未新增 test 计数**（`grep -c "^test "` 仍 7）。
- [x] §7 全部计数 21/四件/七件/6 与 @pin 复放一致、无 5/6 矛盾残留；勘误指针落位。
- [x] D-10 与 `compare_numeric_runs` 实现一致；F-4 两处计数现态权威 + 时点拆分注记。
- [x] erratum 核验四项全过（audits/roadmaps diff 空、suite 零字节、触碰面仅预期文件集、support-matrix.json 零 diff）。

## Phase 2 — 十键门禁复跑 + 收口准备

Targets: 本计划（Verification/Closure 回执）、`docs/logs/2026/12-30-nop-engine-compat.md`（收口条目）

- [x] Proof: 十键门禁全跑（RAW 尾行原样粘贴；预期与基线 `fe90d8e` 逐位一致——2548/2491=2487+4/2493/2553=2551+2，零新增 test 零漂移；`check-test-counts.mjs <实际计数>` 对账 exit 0；`report-cli` regen 后 latest.json 字节恒等；`digest-consistency`、`check-support-matrix`、`moon-info` mbti 零 diff、age-docs 三检、`plan-check` 全 exit 0）。
- [x] Fix: 收口日志条目含 WI12 报告 F-2 勘误——其 stale 面清单误列 support-matrix.json「22 main java」（grep=0 实证），矩阵零编辑；冻结审计 → erratum 通道 = 收口日志/计划，报告本体不编辑；日志 :36 既有陈旧表述不回改（append-only），由本勘误行指认。
- [x] Proof: payload 卫生收敛——全部内容先写完 → 快照重算 hash → 把 hash 写入 proof/pass 行 → 再快照复核不动点（`commit-plan --snapshot` 双跑复现同值）；prose 中完整 hash 仅出现在 payload 行；64 字符长度逐条核验。
- [x] Proof: 记录注记评估——bug note 不 warranted（四 findings 均为文档真相/计数口径修正 + 断言追加，非行为缺陷）与 lesson 不 warranted 判定（「勘误回写权威面」模式已由 WI12 报告 residual watchfulness 建议 lesson 化——裁决：本计划仅消费不另立，lesson 立案留 coordinator 载体）入收口日志条目（含负面结论）。
- [x] Follow-up: coordinator 派发冷启动独立复审（收口审计）——executor 不自行勾选 roadmap；复审 accepted 后 coordinator 勾选 roadmap WI13 checkbox；复审 findings 回本计划修复循环直至 pass。

Exit Criteria:

- [x] 十键全绿不回退（RAW 逐位一致或预期漂移对账在案——本计划预期零漂移）。
- [x] payload 不动点达成；plan-check + check-plan-receipt-format exit 0。
- [x] 收口日志条目落位；复审 dispatch 留 coordinator（executor 不越权）。

## Execution

- Executor: eng-wi13-fixer
  （冷启动独立执行者；@pin 计数亲验 pdf 21/extract-parser 4/tabula 7、markdown-ext 6、矩阵 grep=0；触碰面恰五文件；part_name.mbt stay-out 裁定遵守。）

## Independence Record

- 计划作者：eng-wi13-executor（两步协议起草）· 计划评审：<待派 plan-reviewer> · 执行者：<待派> · 复审/收口审计：<待派 fix-auditor>（均排除 eng-wi12-open-auditor、eng-wi10-deep-auditor、eng-wi11 全 actor 与 WI1–WI9/WI15/WI16 全部历史 actor）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-12300-wi13-open-audit-findings-fix-plan-1-2c1c093d to eng-wi13-plan-reviewer
- 2026-12-30：iteration 1，共识 needs-changes #review-20261230-2026-12-30-12300-wi13-open-audit-findings-fix-plan-1-2c1c093d
  （冷启动复核：findings 保真/code 主张（scalar.mbt decode :197-204 逐字）/保总数设计（断言入体内不改计数）/F-2 矩阵纠错（grep=0 实证背书）/F-3 方向/F-4 范围纪律/反懈怠全 pass。2 项折叠：A encode 锚行号 150-156→146-153（全处，含 exit criterion）；B Phase 2 增 WI12 报告 F-2 勘误落日志指令（冻结审计 erratum 通道）。note：part_name.mbt:444-445 陈旧 doc comment 同病但不在目标集——留给执行者裁量或 WI14。折叠后待 delta 复审翻 active。）
- dispatch review #review-20261230-2026-12-30-12300-wi13-open-audit-findings-fix-plan-2-34eac011 to eng-wi13-plan-reviewer
- 2026-12-30：iteration 2，共识 needs-changes #review-20261230-2026-12-30-12300-wi13-open-audit-findings-fix-plan-2-34eac011
  （delta 复核：A 折叠实证（146-153 全处 normative 命中，150-156 仅存 verbatim 引文）；B 实际未折叠——Phase 2 原四 bullet 无勘误指令，Draft Review Record 记载与文件不符（评审抓出）；delta 编辑 staged 未提交（HEAD 仍 b1379d9）——先提交再激活。裁定：part_name.mbt:444-445 陈旧 doc comment stay-out（描述性注释、函数体已证正确、不在规范引用面）——记 WI14 follow-up 候选，禁止执行者顺手修以保证 proof 行涉及面恰等。流程注记：折叠声明以 grep 实证为准，不得以脚本执行成功为准——本轮后再犯即 lesson 化。）
- dispatch review #review-20261230-2026-12-30-12300-wi13-open-audit-findings-fix-plan-3-078518cd to eng-wi13-plan-reviewer
- 2026-12-30：iteration 3，共识 pass #review-20261230-2026-12-30-12300-wi13-open-audit-findings-fix-plan-3-078518cd
  （delta 复核：B 折叠实证——Phase 2 Fix bullet 具体可证伪（grep=0/矩阵零编辑/erratum 通道=收口日志与计划/报告本体不编辑/:36 append-only 指认）全要素在案；A 完好（146-153 全处 normative）；两轮先期回执 + stay-out 裁定 verbatim 在案。Exit Criteria 经既有「收口日志条目落位」项覆盖勘误，评审接受。计划清准激活 → 提交 → 派发执行。worktree 编辑 staged 状态于激活提交时一并落盘。）

（待 coordinator 派发 plan review——本计划 status: active，作者即停。）

## Verification

- pass moon-check exec-wi13-fix-1 exit=0 payload=437c90848629cf605c307a8d12ff1ec72f7539cad94db48adbbbd497f6d8cf29
- pass moon-check-all exec-wi13-fix-2 exit=0 payload=437c90848629cf605c307a8d12ff1ec72f7539cad94db48adbbbd497f6d8cf29
- pass moon-fmt exec-wi13-fix-3 exit=0 payload=437c90848629cf605c307a8d12ff1ec72f7539cad94db48adbbbd497f6d8cf29
- pass moon-test-all exec-wi13-fix-4 exit=0 payload=437c90848629cf605c307a8d12ff1ec72f7539cad94db48adbbbd497f6d8cf29
- pass moon-info exec-wi13-fix-5 exit=0 payload=437c90848629cf605c307a8d12ff1ec72f7539cad94db48adbbbd497f6d8cf29
- pass digest-consistency exec-wi13-fix-6 exit=0 payload=437c90848629cf605c307a8d12ff1ec72f7539cad94db48adbbbd497f6d8cf29
- pass report-cli exec-wi13-fix-7 exit=0 payload=437c90848629cf605c307a8d12ff1ec72f7539cad94db48adbbbd497f6d8cf29
- pass age-docs exec-wi13-fix-8 exit=0 payload=437c90848629cf605c307a8d12ff1ec72f7539cad94db48adbbbd497f6d8cf29
- pass plan-check exec-wi13-fix-9 exit=0 payload=437c90848629cf605c307a8d12ff1ec72f7539cad94db48adbbbd497f6d8cf29
- pass check-support-matrix exec-wi13-fix-10 exit=0 payload=437c90848629cf605c307a8d12ff1ec72f7539cad94db48adbbbd497f6d8cf29
- payload 437c90848629cf605c307a8d12ff1ec72f7539cad94db48adbbbd497f6d8cf29 base=d9080ad61719fb4b0593ea52b81ba82f01eb94b0 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-30-nop-engine-compat.md","docs/moonbit-guide/05-nop-platform/data-formats-and-records.md","docs/plans/nop-engine-compat/2026-12-30-12300-wi13-open-audit-findings-fix-plan.md","modules/nop-record-codec/src/codec/codec_contract_fixtures_wbtest.mbt"]

门禁实跑（moon 0.1.20261207，全树四后端）：`moon test --target all` RAW tails = wasm 2548/2548、wasm-gc 2491 总量/2487 passed + 4 unsupported（存量）、js 2493/2493、native 2553 总量/2551 passed + 2 unsupported（存量）——与基线 d9080ad 逐位一致零漂移（断言零新增 test）；`check-test-counts.mjs 2548,2491,2493,2553` exit 0；codec 夹具文件 `grep -c "^test "` 仍 7。`moon info` 零 tracked mbti diff；`report-cli` regen 后 latest.json 字节恒等、registry_generated.mbt 零 diff；suite 只读镜像零字节改动；docs/audits/ 与 docs/roadmaps/ git diff 空；support-matrix.json 零 diff。触碰面恰五文件（payload paths 全集）。

## Closure

- dispatch audit #audit-20261230-2026-12-30-12300-wi13-open-audit-findings-fix-plan-1-a642b913 to eng-wi13-fix-auditor
- accepted #audit-20261230-2026-12-30-12300-wi13-open-audit-findings-fix-plan-1-a642b913: 复审 FIX AUDIT VERDICT pass（紧凑修复计划全项核实零 findings：F-1 语义真相落位（scalar.mbt :138-206 亲读——encode 0xFFFF @146-153、decode TLVBytes :197-204 无 declared-length face，doc 与 code 恒等；夹具双面诚实重标签 + 体内两断言 0x00FF→NoEnoughData 实跑、7 test 块计数不变实证）；F-2 权威面回写 21/四件/七件/markdown 6 + @pin 复验 + 矩阵零编辑勘误路由（grep=0）；F-3 D-10 强化对齐 part_name.mbt:446-478 逐项；F-4 快照措辞；冻结面/diff-file-set 恰等 5 文件证明；十键 RAW 实跑零漂移 2548/2487+4/2493/2551+2；payload ba8559c1… 五路径双跑复现、全 token 64 字符、无 awk 失误残留；回执 token 合规）payload=437c90848629cf605c307a8d12ff1ec72f7539cad94db48adbbbd497f6d8cf29 ownership=whole-files
