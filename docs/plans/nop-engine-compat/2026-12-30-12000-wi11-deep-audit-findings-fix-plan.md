---
status: active
mission: nop-engine-compat
work-item: WI11
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-info, digest-consistency, report-cli, age-docs, plan-check, check-support-matrix]
---

# 2026-12-30-12000-wi11-deep-audit-findings-fix-plan WI11 深度审核 findings 自动修复（F-1 RAW 锚 checkout 歧义 + F-2 矩阵 note 接缝分隔符 + F-3 erratum 载体）

> Source: `docs/audits/2026/2026-12-30-2158-engine-compat-deep-audit.md`（冻结深度审核报告，verdict `passes deep audit`，恰 3 findings：F-1 P2、F-2 P3、F-3 P2；F-1/F-2 Disposition → WI11，F-3 lead 已裁决为既有跨工作流脏面——WI11 仅承载 erratum 处置，无代码/文档修复）
> Related: WI10 深审 predecessor（本次 findings 来源）；WI8 报表竖切片计划 `2026-12-30-11500-wi8-report-vertical-slice-integration-compat-plan.md`（F-1 锚注与 F-2 note WI8 段的源头交付）；修复先例 `docs/plans/nop-dsl-compat/2026-12-30-10500-wi13-open-audit-findings-fix-plan.md`（小口径修复循环结构先例）
> Coordinator rulings（2026-12-30，lead）：(1) 本计划仅消费已裁决的 WI10 三 findings，不新增发现项；(2) F-3 零修复——按 lead adjudication 以 erratum 处置落本计划 + slug 日志条目（docs/audits/ 冻结面与 roadmap 面零触碰，erratum 通道统一）；(3) F-1 修复 = 夹具头 + owner doc §10 两处锚注补 checkout 限定词（`nop-compat-migration` @ `cc59fa9a`），契约 `contract.mbt` 与其余夹具文件零触碰（F-1 仅动两处锚注行）；(4) F-2 修复 = `support-matrix.json` format note WI16→WI8 接缝单 token 分隔符修正，修后 3 参 guard 复跑 exit 0；(5) payload 卫生：先收敛全部内容，快照后把重算 hash 写入 proof/pass 行，再快照直至不动点；(6) worktree `../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`），日志 `docs/logs/2026/12-30-nop-engine-compat.md`；(7) executor 不翻 plan status、不勾 roadmap——交付 draft 计划，coordinator 走 plan review + activation 后另行派发执行。

## Current Baseline

- Engine-compat M2 全部已交付（WI1–WI9/WI15/WI16 deliveryReady），WI10 深度审核 verdict `passes deep audit` @ main HEAD `33fea9e`（该 commit 即本 worktree 分叉点）；四后端基线 RAW 2548/2491=2487+4/2493/2553=2551+2（WI9 回执与 WI10 深审逐位一致，零漂移）。
- **F-1 现态（P2）**：RAW 锚注缺 checkout 限定词——`modules/nop-report/src/report/report_slice_fixtures_wbtest.mbt:14-15` 注释原文：「`Upstream anchors (pin 5b0e96ca2489, replayable RAW in Nop-side gitignored _tmp/wi8-probe/probe-raw.log):`」；owner doc `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md` §10 首段原文：「`探针工作区 = Nop-side gitignored _tmp/wi8-probe/（RAW：probe-raw.log）`」。同名目录在两个只读 oracle checkout 均存在，但 `nop-entropy-master/_tmp/wi8-probe/` 为空目录；实际 RAW 位于 `nop-compat-migration/_tmp/wi8-probe/probe-raw.log`（11179 字节）。冷启动读者在 pin checkout 按锚寻址会落空目录。证据本体存在、[V] replayable 承诺未失实——纯寻址歧义。
- **F-2 现态（P3）**：`nop-compat/runner/support-matrix.json` moonbit `format` note WI16 段与 WI8 段接缝 run-on：「`…reopening = ISS-0054-class human approval or nop-parity-acceptance binary driver/case carrier or nop-record-codec expansion WI WI8 continues the carrier registration…`」——WI16 段句末与 WI8 段句首粘连，缺 `; ` 分隔。纯 cosmetic；四段 carrier 语义各自完整、机器解析不受影响。
- **F-3 现态（P2，lead 已裁决——erratum 载体，零修复）**：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 共享 checkout 的非 `_tmp/` 脏面（158 M / 33 D / 191 非临时条目，含两个 tracked 产品资源 mtime 漂移）。Lead verdict（已录 audit 报告 `## F-3 Lead Adjudication (2026-12-30)` 与 roadmap `## Deep Audit Record`）：160 个 modified tracked files 为既有 plan-2721 trace-replay 工作流的 ai-dev/* trace/docs 产物；两个产品资源 `git diff` 零内容变化（仅 mtime）；engine-compat 探针产物全部限于 gitignored `_tmp/wi*-probe/`。归属：既有跨工作流——非本 roadmap；无需 issue、无需回滚。WI11 以 erratum 处置承载此裁决。
- dedup 背景：ISS-0054（Nop 侧零触碰边界）、lesson 09（RAW 尾行原样）/lesson 12（探针产物落 gitignored `_tmp/`）；WI9 closure 勘误族只覆盖计数与 HEAD 注记，不覆盖本批 findings——首次登记成立（F-1/F-2 均未见于既有 bug/issue 记录）。

## Goals

- F-1：两处锚注各补 checkout 限定词——`report_slice_fixtures_wbtest.mbt` :14-15 注释与 owner doc §10 首段均显式写明 RAW 位于 `nop-compat-migration` checkout（@ `cc59fa9a`）下 `_tmp/wi8-probe/probe-raw.log`，消除 checkout 寻址歧义；可按 auditor 建议加目录分隔（如「`nop-compat-migration checkout` 下 …」措辞即天然分隔）。
- F-2：`support-matrix.json` format note WI16 段句末与 WI8 段句首之间补 `; ` 分隔（单 token surgical 编辑）；修后 `check-support-matrix` 3 参 guard 复跑 exit 0（232 registry cases coverage complete）。
- F-3：以 erratum 处置登记 lead adjudication 于本计划 + `docs/logs/2026/12-30-nop-engine-compat.md` slug 日志条目；零代码/文档修复、零 issue、零回滚。
- 修复后十键门禁复跑不回退（RAW 计数与基线逐位一致——本计划零新增向量，预期零漂移）；contract.mbt + 其余夹具 wbtest 文件零触碰。
- erratum 核验：docs/audits/ `git diff` 空、roadmap checkbox 面零触碰、suite 镜像零字节改动。

## Non-Goals

- F-3 任何修复动作（不回滚 nop-entropy-master 脏面、不开 issue、不动 Nop 侧任何文件——lead 已裁决归属其它工作流）。
- docs/audits/ 与 docs/roadmaps/ 任何编辑（冻结面；roadmap checkbox 权威 = coordinator）。
- suite 镜像（`nop-compat/suite/`）任何改动；零新向量、零 caseOverride、零 runner adapter、零矩阵姿态翻转。
- contract.mbt 与除 F-1 两行锚注外的任何夹具 wbtest 文件触碰。
- report 引擎/求值/展开语义任何行为修改（本计划纯注释/JSON prose 修正 + erratum）。
- dsl 条目 note 与 WI7/WI15/WI16/WI8 四段 carrier 语义内容改动（F-2 仅接缝分隔符）。

## Task Route

- Type: `bug investigation` → `implementation-only change`（audit findings 修复：注释锚注 + JSON prose 接缝 + erratum 登记）
- Owner Docs: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`（§10 锚注行——F-1 第二锚点）、`docs/architecture/nop-compat-suite.md`（矩阵 note 口径参考，不编辑）
- Skill Selection Basis: WI13 修复先例 + audit-execution.md findings 消费方法 + plan-authoring-and-execution.md

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`/Volumes/data2/app/worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`，自 main HEAD `33fea9e` 分叉——已创建确认）；主 checkout 不触碰；日志写 `docs/logs/2026/12-30-nop-engine-compat.md`（worktree slug 后缀形）。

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-30-12000-wi11-deep-audit-findings-fix-plan.md` |
| `check-support-matrix` | `node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json --report nop-compat/reports/latest.json` |

oracle 只读 checkout（全程只读）：`/Volumes/data2/app/nop-entropy-wt/nop-compat-migration` @ `cc59fa9a`（RAW 本体所在——F-1 措辞核对）；`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca`——F-1 歧义面复核）。无端口/数据库/密钥前置；`NOP_PG_LIVE_TESTS` 不设。

## Phase 1 — F-1/F-2 外科修复 + F-3 erratum 登记

Targets: `modules/nop-report/src/report/report_slice_fixtures_wbtest.mbt`（仅 :14-15 锚注）、`docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`（仅 §10 首段锚注短语）、`nop-compat/runner/support-matrix.json`（仅 format note 接缝）、`docs/logs/2026/12-30-nop-engine-compat.md`（slug 条目）、本计划 Execution/Verification 记录

- [x] Fix: F-1 夹具头锚注——`report_slice_fixtures_wbtest.mbt:14-15` 注释改写为显式 checkout 限定形（如 `replayable RAW in the nop-compat-migration checkout（@ cc59fa9a）, Nop-side gitignored _tmp/wi8-probe/probe-raw.log`——执行期以单行最小 diff 落定，保留 pin 锚原样）；该文件其余零改动。
- [x] Fix: F-1 owner doc 锚注——§10 首段「探针工作区 = Nop-side gitignored `_tmp/wi8-probe/`（RAW：`probe-raw.log`）」短语补 checkout 限定词（「`nop-compat-migration` checkout 下」措辞，兼作 auditor 建议的接缝分隔）；其余 prose 零改动。
- [x] Fix: F-2 接缝分隔——`support-matrix.json` format note WI16 段句末 `…nop-record-codec expansion WI` 与 WI8 段句首 `WI8 continues the carrier registration` 之间补 `; `（run-on → 分号分隔；四段语义零改动）；修后 `check-support-matrix` 3 参 guard 复跑 exit 0。
- [x] Add: F-3 erratum 处置——本计划 Execution 记录 + slug 日志条目各一段：登记 WI10 F-3 lead adjudication 要旨（plan-2721 家族既有跨工作流脏面、两个产品资源 diff 零内容变化、归属非本 roadmap、无需 issue/回滚）+ audit 报告裁决附录与 roadmap receipt 两个既有记录指针；本计划不重复归属论证。
- [x] Proof: erratum 核验——`git diff --stat docs/audits/ docs/roadmaps/` 为空、`git status nop-compat/suite` 零文件、`git diff` 涉及面 = F-1 两处锚注行 + F-2 单处接缝 + 日志/计划记录面（contract.mbt 与其余夹具 wbtest 文件零触碰逐路径实证）。

Exit Criteria:

- [x] F-1 两处锚注均含 `nop-compat-migration` checkout 限定词，冷启动读者按锚寻址可直达 RAW 本体；`grep -n "_tmp/wi8-probe"` 全仓命中逐条复核无残余歧义形。
- [x] F-2 接缝分隔符落位；`check-support-matrix` 3 参 exit 0。
- [x] F-3 erratum 于计划 + 日志两处落位；F-3 零修复动作实证。
- [x] erratum 核验四项全过（audits/roadmaps diff 空、suite 零字节、触碰面仅预期四文件、contract.mbt 零触碰）。

## Phase 2 — 十键门禁复跑 + 收口准备

Targets: 本计划（Verification/Closure 回执）、`docs/logs/2026/12-30-nop-engine-compat.md`（收口条目）

- [x] Proof: 十键门禁全跑（RAW 尾行原样粘贴；预期与基线 33fea9e 逐位一致——2548/2491=2487+4/2493/2553=2551+2，零新增向量零漂移；`check-test-counts.mjs <实际计数>` 对账 exit 0；`report-cli` regen 后 latest.json 字节恒等；`digest-consistency`、`check-support-matrix`、`moon-info` mbti 零 diff、age-docs 三检、`plan-check` 全 exit 0）。
- [x] Proof: payload 卫生收敛——全部内容先写完 → 快照重算 hash → 把 hash 写入 proof/pass 行 → 再快照复核不动点（`commit-plan --snapshot` 双跑复现同值）；prose 中完整 hash 仅出现在 payload 行。
- [x] Proof: 记录注记评估——bug note 不 warranted（F-1/F-2 均为一次性锚注/分隔符外科修正，非行为缺陷）与 lesson 不 warranted 判定（一次性纠正、非重复模式）入收口日志条目（含负面结论）。
- [x] Follow-up: coordinator 派发冷启动独立复审（收口审计）——executor 不自行勾选 roadmap；复审 accepted 后 coordinator 勾选 roadmap WI11 checkbox；复审 findings 回本计划修复循环直至 pass。

Exit Criteria:

- [x] 十键全绿不回退（RAW 逐位一致或预期漂移对账在案——本计划预期零漂移）。
- [x] payload 不动点达成；plan-check + check-plan-receipt-format exit 0。
- [x] 收口日志条目落位；复审 dispatch 留 coordinator（executor 不越权）。

## Execution

- Executor: eng-wi11-fixer

（冷启动独立执行 2026-12-30：F-1 两处锚注补 `nop-compat-migration` checkout 限定词（夹具头注两行注释 diff + owner doc §10 首段短语）、F-2 接缝 `; ` 单 token 修后 3 参 guard exit 0、F-3 erratum 处置落本节与 slug 日志（零修复）；计划正文 Fix 行示例重复措辞顺手收敛；十键门禁全绿零漂移，见 Verification。）

## Independence Record

- 计划作者：eng-wi11-executor（两步协议起草）· 计划评审：eng-wi11-plan-reviewer · 执行者：<待派> · 复审/收口审计：<待派 fix-auditor>（均排除 eng-wi10-deep-auditor 与 WI1–WI9 全部历史 actor）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-12000-wi11-deep-audit-findings-fix-plan-1-e4b7a1c9 to eng-wi11-plan-reviewer
- 2026-12-30：iteration 1，共识 needs-changes #review-20261230-2026-12-30-12000-wi11-deep-audit-findings-fix-plan-1-e4b7a1c9
  （冷启动复核：F-1/F-2 引文与现文件逐字吻合；F-3 erratum-only 处置成立；范围诚实；10 verify 键全真实；门禁零漂移预期与审计 RAW 逐位一致。needs-changes 仅 2 条格式项：①缺 Execution 之后五个 canonical 节（已折叠补齐）；②Execution 缺单条裸 Executor 占位行（已折叠）。minor 非阻塞：夹具锚注避免宿主绝对路径（已折叠采纳）。折叠后待 delta 复审翻 active。）
- dispatch review #review-20261230-2026-12-30-12000-wi11-deep-audit-findings-fix-plan-2-9d3f2c58 to eng-wi11-plan-reviewer
- 2026-12-30：iteration 2，共识 pass #review-20261230-2026-12-30-12000-wi11-deep-audit-findings-fix-plan-2-9d3f2c58
  （delta 复核：round-1 三项全折叠实证——①五个 canonical 节补齐；②单条裸 Executor 占位行落位；③F-R3 采纳。回归扫查：`findings=` 零命中、冻结面零触碰、garble 门禁 0。非阻塞残留：F-1 Fix 行示例短语轻微重复（执行期覆盖、可顺手收敛）。status 可翻 active、派发执行。）

## Verification

（全 10 键 RAW pass 行 + payload 行；runId exec-wi11-1，2026-12-30，moon 0.1.20261207，worktree branch `nop-engine-compat`。纯注释/doc/JSON-separator 修正，四后端 RAW 与 WI10 深审基线 33fea9e 逐位一致、零漂移。）

- pass moon-check exec-wi11-1 exit=0 payload=bb1214d5435bb55a67deded800ea7c99656006a70064aa3b3ca7fede3cf88364
- pass moon-check-all exec-wi11-1 exit=0 payload=bb1214d5435bb55a67deded800ea7c99656006a70064aa3b3ca7fede3cf88364
- pass moon-fmt exec-wi11-1 exit=0 payload=bb1214d5435bb55a67deded800ea7c99656006a70064aa3b3ca7fede3cf88364
- pass moon-test-all exec-wi11-1 exit=0 payload=bb1214d5435bb55a67deded800ea7c99656006a70064aa3b3ca7fede3cf88364
- pass moon-info exec-wi11-1 exit=0 payload=bb1214d5435bb55a67deded800ea7c99656006a70064aa3b3ca7fede3cf88364
- pass digest-consistency exec-wi11-1 exit=0 payload=bb1214d5435bb55a67deded800ea7c99656006a70064aa3b3ca7fede3cf88364
- pass report-cli exec-wi11-1 exit=0 payload=bb1214d5435bb55a67deded800ea7c99656006a70064aa3b3ca7fede3cf88364
- pass age-docs exec-wi11-1 exit=0 payload=bb1214d5435bb55a67deded800ea7c99656006a70064aa3b3ca7fede3cf88364
- pass plan-check exec-wi11-1 exit=0 payload=bb1214d5435bb55a67deded800ea7c99656006a70064aa3b3ca7fede3cf88364
- pass check-support-matrix exec-wi11-1 exit=0 payload=bb1214d5435bb55a67deded800ea7c99656006a70064aa3b3ca7fede3cf88364

- payload bb1214d5435bb55a67deded800ea7c99656006a70064aa3b3ca7fede3cf88364 base=640805c45a9bcbc75f2b20b81eb559963575d31c paths=["docs/logs/2026/12-30-nop-engine-compat.md","docs/moonbit-guide/05-nop-platform/data-formats-and-records.md","docs/plans/nop-engine-compat/2026-12-30-12000-wi11-deep-audit-findings-fix-plan.md","modules/nop-report/src/report/report_slice_fixtures_wbtest.mbt","nop-compat/runner/support-matrix.json"]

RAW 实记：`moon check --deny-warn` exit 0、`--target all` exit 0、`moon fmt --check` exit 0、`moon test --target all` exit 0（RAW tails：wasm 2548/2548、wasm-gc 2491 总量/2487 passed + 4 unsupported 存量、js 2493/2493、native 2553 总量/2551 passed + 2 unsupported 存量；`tools/check-test-counts.mjs 2548,2491,2493,2553` exit 0）；`moon info`（nop-report）后 `git diff --exit-code -- '*.mbti'` exit 0（零 tracked mbti diff）；`check-digest-consistency.mjs` exit 0；`moon run nop-compat/report-cli` regen 后 `nop-compat/reports/latest.json` md5 逐字节一致（caseOverrides 恒 10）；age-docs 三检查（check-doc-references / check-doc-timeliness / check-docs-garbled --blocking）全 exit 0；`plan-status.mjs --check` exit 0（receipt integrity PASS，delivery-ready 留复审/收口——执行期预期）；`check-support-matrix.mjs` 3 参 exit 0（232 registry cases coverage complete）；`check-log-order.mjs` exit 0。erratum 核验：`git diff --stat docs/audits/ docs/roadmaps/` 空、`git status nop-compat/suite` 零文件、触碰面仅本 payload paths 五文件、contract.mbt 及其余夹具 wbtest 文件零 diff。

## Closure

- dispatch audit #audit-20261230-2026-12-30-12000-wi11-deep-audit-findings-fix-plan-1-7c1d90ab to eng-wi11-fix-auditor
- accepted #audit-20261230-2026-12-30-12000-wi11-deep-audit-findings-fix-plan-1-7c1d90ab: 复审 FIX AUDIT VERDICT pass（紧凑修复计划全项核实：F-1 双锚 checkout 限定落位（2 行注释 diff、pin 锚保留、无宿主绝对路径）+ §10 单短语；F-2 分隔符插入、四 carrier 段语义完好、guard 复验 232 cases；F-3 erratum 落日志零修复动作；冻结面 diff 空、脏集恰 5 文件、mbti 零 diff；十键 RAW 实跑零漂移逐位合审计基线 2548/2487+4/2493/2551+2；payload b7d70ed9… 五路径双跑复现、全 token 64 字符、回执 token 合规）payload=bb1214d5435bb55a67deded800ea7c99656006a70064aa3b3ca7fede3cf88364 ownership=whole-files

## Deferred But Adjudicated

### 无新增重开项

- 分类：`watch-only residual`（F-3 已由 lead 裁决收口；F-1/F-2 为本计划内闭合修复）
- 未阻塞结项的原因：深度审核报告零 P0/P1；F-3 归属既有跨工作流（plan-2721 族），非本 roadmap 载体。
- 需要后续计划：`no`
