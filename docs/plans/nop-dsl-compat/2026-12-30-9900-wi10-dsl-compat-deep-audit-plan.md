---
status: active
mission: nop-dsl-compat
work-item: WI10
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, digest-consistency, report-cli, check-support-matrix, age-docs, plan-check]
---

# 2026-12-30-9900-wi10-dsl-compat-deep-audit-plan WI10 独立深度审核（配置/VFS/元模型/语言/模板/CLI 全交付冷启动复核）

> Source: `docs/roadmaps/nop-dsl-compat-roadmap.md` M3-WI10；Owner: `docs/age-guides/audit-execution.md`；先例：`docs/audits/2026/2026-12-28-1700-wi27-final-deep-audit.md`（深度审核报告格式）、`docs/plans/nop-compat-suite/2026-12-27-2600-wi23-final-open-audit-plan.md`（审核型计划结构）
> Related: 审计者为冷启动独立子代理，异于本计划执行者（coordinator）及 WI1–WI9 全部 actor（各计划 drafter / reviewer / executor / re-verifier / closure-auditor）；findings carrier → WI11（同 roadmap 修复 WI，deps WI10）
> Coordinator rulings（2026-12-30，lead）：(1) `work-item` = 裸 `WI10`（WI6–WI9 九份在案计划全部裸形且 `plan-check` exit 0——格式先例已实证，open question ① 裁定）；(2) plan-id `9900`（目录实测空位）；(3) 审计者冷启动，且异于 WI1–WI9 全部 actor 及本计划 executor；(4) 报告落 `docs/audits/2026/<执行日>-<HHmm>-wi10-dsl-compat-deep-audit.md`（时间戳 Phase 2 冻结时按实际执行时刻定名，先例 WI27 对齐 HHmm 计数——open question ② 裁定）；(5) findings disposition **严格单一 carrier**：全部 findings（P0–P3）一律路由 WI11，WI10 内零内联修复、零代码改动（open question ④ 采严格口径——WI10 为纯审核 WI，Non-Goals 已排除修复本体）；(6) payload 卫生：日志/回执 prose 不得出现完整 hash（lesson 09 token 纯度）；(7) `## Deep Audit Record` 回执由审计者交付 paste-ready 行、coordinator 落笔（WI27 先例，open question ⑤ 裁定）；(8) dedup 基线确认：WI1–WI9 的 round-1/round-2 audit findings 活在九份计划的 receipt 节内，无独立报告文件（open question ③ 已核——`docs/audits/2026/` 目录实测无 dsl-compat 专项文件）；(9) 审计者可用门禁命令与 raw 计数粘贴纪律（lesson 09 规则 1）为本计划 Infrastructure 表。

## Current Baseline

- WI1–WI9 全部 ✓（2026-12-30 完成）：M1 配置/VFS/XDef/XDSL/Delta/XMeta + M2 XLang/XPL/XRun/XT/XPath/CLI 通道全交付；WI9 为最后一个实现 WI。
- 审核对象面：`dsl:xdef`/`dsl:xlang`/`dsl:xpl`/`dsl:xt`/`dsl:xmeta`/`cli:convert` driver faces + runner adapters（`driver_xlang`/`driver_xpl`/`driver_convert`）；owner-doc 裁决表（`docs/architecture/nop-compatibility-scope.md` §8、`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md` §10/§11/§12）；`nop-compat/runner/support-matrix.json` 姿态（恰 10 条 caseOverrides + notes）；诚实性纪律（channel-gap 登记、`[V]/[S]/[U]` 证据分级、payload 卫生）。
- 已知通道缺口（应如实登记而非伪装语义失败）：`xlang` 求值无外部通道（ISS-0054 item 1 待批）；`.xrun` 仅 quarkus run 可达且输出不可观测；XT/XPath 无独立外部通道；XLib impl 依赖未注册业务模型不可达；xlsx convert 不可达；未注册模型类型冻结 `unknown-model-file-type` 拒绝形态。
- Dedup 基线（审核前必读，findings why-new 对照）：`docs/issues/ISS-0044`（计数转写族）+ `docs/lessons/09-test-counts-and-receipt-hygiene.md`、`docs/issues/ISS-0054`（通道扩容人审）、ISS-0045/0050/0052/0053 各自口径；WI27/WI29 系列 finding 族（计数漂移、写后必验、payload 恒等）；WI1–WI9 九份计划自身 `## Draft Review Record`/`## Verification`/`## Closure` 内的 round-1/round-2 复审 findings（逐份阅读提取）。

## Goals

- **深度审核报告**（落 `docs/audits/2026/`，冻结，verdict + findings P0..P3 全 carrier）：冷启动独立审计者复核本 roadmap 全部交付——①兼容证据真实可复现（重跑全部门禁）；②显式拒绝面完整一致（不支持但 Nop 可接受的构造显式拒绝、无静默降级）；③边界不泄漏（内部 AST/类 API 不进断言、sibling-roadmap 分工不越界认领）；④后端矩阵（四 backend 门禁计数逐位）；⑤冻结 case pin 字节级复核（`report-cli` 再生 + `digest-consistency` + 10 caseOverrides 恰数核验 + frozen-case sha256/text diff）；⑥诚实性纪律（channel-gap 不伪装、`[V]/[S]/[U]` 分级真实、adjudication 表每行可溯源）。
- 回执记入 roadmap `## Deep Audit Record`（`- accepted #audit-… findings=<n>: <conclusion>` 语法，findings carrier 落位与回执同一编辑）；WI10 accept-then-tick；日志一节；计划闭环；门禁复跑不回退。

## Non-Goals

- findings 修复本体（**全部** findings carrier = WI11，ruling 5 严格口径；WI10 内零内联修复）；任何新功能；`nop-compat/suite/` 镜像任何改动（单向 oracle）；WI12 开放式审核（另派冷启动者，deps WI11）。

## Task Route

- Type: `verification or audit work`（报告型：零代码改动）
- Owner Docs: `docs/architecture/nop-compatibility-scope.md`（§4.2/§4.4/§7/§8）、`docs/architecture/nop-compat-suite.md`、`docs/architecture/nop-compatibility-and-parity-testing.md`、`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`（§10/§11/§12）
- Skill Selection Basis: `docs/age-guides/audit-execution.md` 方法权威 + 深度审核先例（WI27 报告格式）；对抗维度取自本计划 Baseline 高风险面

## Infrastructure And Config Prereqs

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-30-9900-wi10-dsl-compat-deep-audit-plan.md` |

审计者在主 checkout（/Volumes/data2/app/nop-moonbit，HEAD 为当期 main 最新交付）只读执行；moon 运行产生的构建产物不入提交面。无端口/数据库/密钥前置。

## Phase 1 — 审计者派发与上下文包

Targets: 本计划（Execution/Independence Record 追记）

- [x] Add: coordinator 从本计划派发冷启动独立审计者子代理（`dispatch` 行落本计划；审计者身份排除清单：本计划 executor、WI1–WI9 九份计划的全部 drafter/reviewer/executor/re-verifier/closure-auditor——逐计划 `## Independence Record`/`## Execution`/`## Closure` 提取）。
- [x] Add: 上下文包随派发交付：roadmap WI1–WI9 行全文、六 driver 契约（`nop-compat/suite/drivers/{dsl,config,cli}/*.md`）、两份 owner 裁决表、support-matrix 现态、九份计划的 receipt 面、dedup 基线清单（见 Current Baseline）、本计划 Infrastructure 表（审计者独立重跑用）。

Exit Criteria:

- [x] dispatch 行 + 审计者身份排除清单在案（`node tools/plan-status.mjs --check` exit 0）。

## Phase 2 — 深度审核执行与报告冻结

Targets: `docs/audits/2026/<执行日>-<HHmm>-wi10-dsl-compat-deep-audit.md`（ruling 4 冻结命名）

- [x] Proof: 门禁独立实跑（九键全跑，RAW 尾行计数原样粘贴——lesson 09 规则 1；`check-test-counts.mjs` 对账）。
- [x] Proof: 冻结面字节级复核——`digest-consistency` exit 0（镜像零改动）；`report-cli` 再生报告与 pin 报告 diff；冻结 case 的 case.json/expected 逐 sha256/text diff；caseOverrides 恰 10 条逐一对照 adapter 判定证据；`check-support-matrix` exit 0。
- [x] Add: 六维对抗复核——①兼容证据真实性（每份计划 `## Verification` pass 行抽验可复现）；②显式拒绝面（对每 face 抽一个「Nop 可接受但本仓不支持」构造，验证拒绝形态与裁决表一致、无静默降级）；③边界不泄漏（断言面 grep 内部 API/AST 姿态；sibling 分工不越界认领）；④后端矩阵四 backend 逐位；⑤channel-gap/`[V]/[S]/[U]` 诚实性（无 case 面不得宣称兼容；缺口登记走 ISS-0054 载体口径）；⑥裁决表逐行可溯源（实名锚/冻结 expected/record oracle）。
- [x] Add: findings 全部落 WI27 报告格式（Anchor/Evidence/Severity+理由/Why-new（dedup 基线对照）/Carrier/Disposition 单指针）；verdict 校准 = P0 0 且无未裁决 P1 方 pass。

Exit Criteria:

- [x] 报告冻结落位；verdict + findings 清单在案；报告 prose 零完整 hash（hash 只入计划 receipt 行）。

## Phase 3 — 回执、findings 落位与收口

Targets: `docs/roadmaps/nop-dsl-compat-roadmap.md`（`## Deep Audit Record` 节）, `docs/logs/{执行日}.md`, 本计划

- [x] Add: 回执行落 roadmap `## Deep Audit Record` 节内（`- accepted #audit-<runId>-…-1-<nonce8> findings=<n>: <conclusion>`，id 为行尾最后 token；审计者交付 paste-ready 行、coordinator 落笔——ruling 7）；同一编辑内 findings carrier 落位——每条 P0–P3 finding 恰一 carrier（`Disposition: → WI11` 或既有 issue 指针，ruling 5 严格单一 carrier）。
- [x] Add: WI10 accept-then-tick（coordinator 勾选 roadmap checkbox——唯一 roadmap 状态笔）；日志一节（prose 无完整 hash）；计划 `## Verification` pass 行（九键 RAW，审计者实跑计数）+ `## Closure` dispatch/accepted 同 id 回执。
- [x] Proof: `plan-check` exit 0；`node tools/check-plan-receipt-format.mjs` exit 0；age-docs 三检 exit 0。

Exit Criteria:

- [x] 回执 + carriers + 日志在案；全树门禁不回退；findings-without-carrier = 0。

## Execution

- Executor: lead
- （executor-of-record = coordinator（审核型计划）；深度审核者 dsl-wi10-deep-auditor 冷启动独立子代理，异于 WI1–WI9 全部 actor——排除清单实证见报告 header。）
（审计者为 coordinator 派发的冷启动独立子代理 `- dispatch audit #audit-… to <auditor-session-id>`，异于 executor 与 WI1–WI9 全部 actor。）

## Independence Record

- Plan author: dsl-wi10-planner · Plan review: dsl-wi10-plan-reviewer · Executor（协调者）: lead · 深度审核者: dsl-wi10-deep-auditor（冷启动，排除 WI1–WI9 全部 actor）· Closure audit: dsl-wi10-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-9900-wi10-dsl-compat-deep-audit-plan-1-f0a8c6e4 to dsl-wi10-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-9900-wi10-dsl-compat-deep-audit-plan-1-f0a8c6e4
  （冷启动独立评审：audit-execution.md 合规——六维对抗复核为 roadmap 四维超集、findings 全格式（Anchor/Evidence/Severity/Why-new/Carrier/Disposition 单指针）、verdict 校准与 guide L101 一致；work-item 裸形经 10 份计划 plan-status 全数 exit 0 实证（guide 字段表名义 M 形为 roadmap-local 先例例外，裁决已记录）；roadmap WI10 四维全覆盖 + ## Deep Audit Record 节在案（L80）；WI27 报告格式强制度化；零修复路由 guide 合规（carrier 规则允许未勾 WI 承接，P3 严格化允许）；9 verify key 全真实——P2 check-support-matrix 实参占位符已折叠为具体三路径命令；rulings 1–9 与仓库证据一致（排除清单可从 9 份计划 receipt 节提取；dedup 无专项报告实证）；3 phase 有界产物对齐 WI23 先例；零代码 payload=4 路径（plan+报告+roadmap 节+日志）与 WI23 实际交付行一致。评审方按 guide 于接受时翻 status → active。）

## Verification

- pass moon-check wi10-audit-g1 exit=0 payload=a9b23cdc36eb14be2e68b5e57bd56efbb5b0a3baefbde709afb15e22de269c86
- pass moon-check-all wi10-audit-g2 exit=0 payload=a9b23cdc36eb14be2e68b5e57bd56efbb5b0a3baefbde709afb15e22de269c86
- pass moon-fmt wi10-audit-g3 exit=0 payload=a9b23cdc36eb14be2e68b5e57bd56efbb5b0a3baefbde709afb15e22de269c86
- pass moon-test-all wi10-audit-g4 exit=0 payload=a9b23cdc36eb14be2e68b5e57bd56efbb5b0a3baefbde709afb15e22de269c86
- pass digest-consistency wi10-audit-g5 exit=0 payload=a9b23cdc36eb14be2e68b5e57bd56efbb5b0a3baefbde709afb15e22de269c86
- pass report-cli wi10-audit-g6 exit=0 payload=a9b23cdc36eb14be2e68b5e57bd56efbb5b0a3baefbde709afb15e22de269c86
- pass check-support-matrix wi10-audit-g7 exit=0 payload=a9b23cdc36eb14be2e68b5e57bd56efbb5b0a3baefbde709afb15e22de269c86
- pass age-docs wi10-audit-g8 exit=0 payload=a9b23cdc36eb14be2e68b5e57bd56efbb5b0a3baefbde709afb15e22de269c86
- pass plan-check wi10-audit-g9 exit=0 payload=a9b23cdc36eb14be2e68b5e57bd56efbb5b0a3baefbde709afb15e22de269c86
- payload a9b23cdc36eb14be2e68b5e57bd56efbb5b0a3baefbde709afb15e22de269c86 base=44e67694e007f0454b7963ae17ff3970c6fc074b paths=["docs/plans/nop-dsl-compat/2026-12-30-9900-wi10-dsl-compat-deep-audit-plan.md","docs/audits/2026/2026-12-30-1658-wi10-dsl-compat-deep-audit.md","docs/roadmaps/nop-dsl-compat-roadmap.md","docs/logs/2026/12-30.md"]
- NOTE: 九键 RAW 计数由深度审核者 dsl-wi10-deep-auditor 独立实跑（wasm 2474/2474·wasm-gc 2413+4·js 2419/2419·native 2477+2；report-cli 再生字节恒等 4be784cd 前缀；check-support-matrix 232 coverage complete）——audit WI 零代码改动，RAW 尾行见冻结报告 §1。

## Closure

- dispatch audit #audit-20261230-2026-12-30-9900-wi10-dsl-compat-deep-audit-plan-2-c8b40e75 to dsl-wi10-closure-auditor
- accepted #audit-20261230-2026-12-30-9900-wi10-dsl-compat-deep-audit-plan-2-c8b40e75: closure audit pass（2 findings，均 Disposition → WI11）@44e6769（dirty set 恰 4 payload 路径；九门禁独立复跑全绿——moon check/check-all/fmt exit 0、moon test --target all RAW wasm 2474/2474·wasm-gc 2413+4·js 2419/2419·native 2477+2 与基线逐位合、check-test-counts/digest-consistency/check-support-matrix(232)/age-docs 三检/check-log-order/check-plan-receipt-format(0 malformed) 全 exit 0；F-1 独立证实：validate_channel.mbt model_file_type 取最后 dot vs convert.mbt convert_file_type 两段 dot vs oracle StringHelper.java javadoc「最后两个 dot」+ KernelCliValidateCommand.java:41 实调；F-2 独立证实：oracle 声明行 :2811、WI9 回执记 2808 漂移 3 行；冻结 pin render-text-loop 独立重算 sha256 命中 driver 内嵌钉与 suite expected；回执 id -3f7a91c2 为行尾最后 token、2 findings、WI10 [x]；报告 prose 零完整 64-hex；PIN 占位与 Closure 回执为 coordinator 交付前职责项——本次闭合）。payload=a9b23cdc36eb14be2e68b5e57bd56efbb5b0a3baefbde709afb15e22de269c86 ownership=whole-files

## Deferred But Adjudicated

（findings 修复 → carrier WI11（roadmap 已在案，ruling 5 严格单一 carrier）；人类裁决项 → `docs/issues/` 或显式阻塞——WI10 自身不新开独立载体，除非 finding 无同 roadmap 可承接面。）
