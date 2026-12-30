---
status: active
mission: nop-dsl-compat
work-item: WI12
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, digest-consistency, report-cli, check-support-matrix, age-docs, plan-check]
---

# 2026-12-30-10300-wi12-dsl-compat-open-audit-plan WI12 独立开放式审核（WI1–WI11 全交付冷启动对抗审查：隐藏语义漂移 / 宿主冒充 / 弱证明）

> Source: `docs/roadmaps/nop-dsl-compat-roadmap.md` M3-WI12；Owner: `docs/age-guides/audit-execution.md`；方法权威：`docs/skills/common/open-ended-audit-prompt.md`（审计者 verbatim 遵循）；先例：`docs/audits/2026/2026-12-29-0500-wi35-engines-formats-final-open-audit.md`（开放式审核报告格式）、`docs/plans/nop-dsl-compat/2026-12-30-9900-wi10-dsl-compat-deep-audit-plan.md`（姊妹审核型计划结构）
> Related: 审计者为冷启动独立子代理，异于本计划 executor（coordinator）及 WI1–WI11 全部 actor（含 dsl-wi10-deep-auditor 与 dsl-wi11-planner / dsl-wi11-plan-reviewer / dsl-wi11-executor / dsl-wi11-fix-auditor）；findings carrier → WI13（同 roadmap 修复 WI，deps WI12）
> Coordinator rulings（2026-12-30，lead）：(1) `work-item` = 裸 `WI12`（WI1–WI11 十一份在案计划全部裸形且 `plan-check` exit 0——先例已实证）；(2) plan-id `10300`（目录实测空位）；(3) 审计者冷启动，且异于 WI1–WI11 全部 actor 及本计划 draft reviewer / executor；(4) 报告落 `docs/audits/2026/<执行日>-<HHmm>-wi12-dsl-compat-open-audit.md`（时间戳 Phase 2 冻结时按实际执行时刻定名）；(5) findings disposition **严格单一 carrier**：全部 findings（P0–P3）一律路由 WI13，WI12 内零内联修复、零代码改动；(6) payload 卫生：报告/回执/日志 prose 不得出现完整 64-hex hash；(7) 回执节：roadmap `## Deep Audit Record` 为本 roadmap 唯一 audit 回执面（单一事实面，open question ① 裁定复用），回执由审计者交付 paste-ready 行、coordinator 落笔；结论行必须以 `- accepted ` 或 `- 2026-12-30：iteration N，共识` 起头且活在对应回执节内——`findings=` 字面 token 禁入本计划 `## Closure` accepted 行（consumer-ledger.mjs:99）；accepted 行 payload = live proof-line 值；(8) dedup 基线 = WI10 Baseline 全量 + WI10 报告自身 findings（F-1 已由 WI11 修复——审计者**验证修复**而非重发现；F-2 已登记不改写）+ WI11 计划 receipt 面 findings；(9) verify key 沿用 WI10 九键原集；RAW 尾行计数原样粘贴纪律（lesson 09 规则 1）；(10) open question ③ 裁定：字节级冻结面复核（report-cli 再生 diff + digest-consistency + check-support-matrix）保留为 Phase 2 **结构化 Proof 行**（沿 WI10 先例，非 discretionary）。

## Current Baseline

- WI1–WI11 全部 ✓（2026-12-30 完成）：M1 配置/VFS/XDef/XDSL/Delta/XMeta + M2 XLang/XPL/XRun/XT/XPath/CLI 通道全交付；WI11 修复已闭合（model_file_type 两段 dot 收敛 + 13 回归向量 + F-2 记录，HEAD `a42afd8`）。
- **审计对象面 = WI1–WI11 全部交付物**：`dsl:xdef`/`dsl:xlang`/`dsl:xpl`/`dsl:xt`/`dsl:xmeta`/`cli:convert` driver faces + runner adapters；owner-doc 裁决表（`docs/architecture/nop-compatibility-scope.md` §8、`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md` §10/§11/§12）；`nop-compat/runner/support-matrix.json` 姿态；诚实性纪律；**WI11 修复面本体**（`modules/nop-xdefs/src/check/validate_channel.mbt` model_file_type 三点算法 + `check_wi3_test.mbt` 新向量 + `docs/bugs/2026-12-30-wi11-model-file-type-two-dot.md`）。
- 已知通道缺口（应如实登记而非伪装语义失败）：`xlang` 求值无外部通道（ISS-0054 待批）；`.xrun` 仅 quarkus run 可达；XT/XPath 无独立外部通道；XLib impl 依赖未注册业务模型不可达；xlsx convert 不可达；未注册模型类型冻结 `unknown-model-file-type` 拒绝形态；多段名 validate 可执行 case 留 ISS-0054 第 2 项待批（WI11 Deferred 已裁决）。
- **Dedup 基线（审核前必读，findings why-new 对照）**：
  - WI10 Baseline 全量：`docs/issues/ISS-0044`（计数转写族）+ `docs/lessons/09-test-counts-and-receipt-hygiene.md`、ISS-0054（通道扩容人审）、ISS-0045/0050/0052/0053 各自口径；WI27/WI29 系列 finding 族；WI1–WI9 九份计划 receipt 节内 round-1/round-2 findings（逐份阅读提取）。
  - **WI10 报告 findings**（`docs/audits/2026/2026-12-30-1658-wi10-dsl-compat-deep-audit.md`，冻结）：F-1（P2，model_file_type 单 dot 分歧）——**已由 WI11 修复闭合，本审验证修复忠实性（oracle body 逐行比对 + `d.x/f`/`x.a.b.xml` 判别向量复现）而非重发现**；F-2（P3，StringHelper 锚行 2808→2811 漂移）——已按「登记不改写冻结回执」处置，重复报告即 dedup 违规。
  - **WI11 计划 receipt 面 findings**：draft review round-1 oracle 直读证伪——`convert_file_type` 为**首 dot 语义**非「正确两段 dot」（≥3 dot 基名 `x.a.b.xml`→`a.b.xml` vs 上游 `b.xml` 分歧，WI11 ruling 3 裁定不改 convert 面、residual risk 在案）；fix-audit round-1 两项回执机械缺陷（base 指向不存在 commit、payload 路径集合错位）——round 2 已闭合。

## Goals

- **开放式审核报告**（落 `docs/audits/2026/`，冻结，verdict = `passes open-ended audit` / `needs revision` + findings P0..P3 全 carrier）：冷启动独立审计者按 `docs/skills/common/open-ended-audit-prompt.md` **verbatim** 执行对抗式开放审核，不限于标准 checklist 类别，主动搜索 unknown unknowns——①未写下假设；②owner-doc 缺口；③fake closure / weak proof（证据不可复现、门禁未实跑即宣称绿、scoped pass 未标注）；④routing 错配；⑤仅靠窄验证侥幸通过的脆性路径（含 WI11 新向量集覆盖面是否仍窄）；⑥应晋级为可复用检查的复发失败模式（lesson 晋级规则）；⑦**隐藏语义漂移**（face 实现 vs oracle 逐行算法比对——「同源」标签须对读 oracle body 而非 javadoc prose）；⑧**宿主冒充**（断言面边界不泄漏 + sibling-roadmap 分工不越界认领 + channel-gap 不伪装）；⑨WI11 修复面验证（F-1 修复忠实 + convert residual risk 口径如实）。
- 回执记入 roadmap `## Deep Audit Record`（`- accepted #audit-… findings=<n>: <conclusion>` 语法；同一编辑内 findings carrier 落位）；WI12 accept-then-tick；日志一节；计划闭环；门禁复跑不回退。

## Non-Goals

- findings 修复本体（**全部** findings carrier = WI13，ruling 5 严格口径；WI12 内零内联修复）；任何新功能；`nop-compat/suite/` 镜像任何改动；WI13 修复循环本体；结构化深度审核六维清单复刻（WI10 已交付）。

## Task Route

- Type: `verification or audit work`（报告型：零代码改动）
- Owner Docs: `docs/architecture/nop-compatibility-scope.md`（§4.2/§4.4/§7/§8）、`docs/architecture/nop-compat-suite.md`、`docs/architecture/nop-compatibility-and-parity-testing.md`、`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`（§10/§11/§12）
- Skill Selection Basis: `docs/age-guides/audit-execution.md` 方法权威 + `docs/skills/common/open-ended-audit-prompt.md`（本 WI 方法权威，verbatim）+ WI35 开放式审核报告格式先例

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-30-10300-wi12-dsl-compat-open-audit-plan.md` |

审计者在主 checkout（/Volumes/data2/app/nop-moonbit，HEAD 为 WI11 收口后最新交付）只读执行；moon 运行产生的构建产物不入提交面；探针即建即删、收口 `git status` clean（WI35 先例）。无端口/数据库/密钥前置。

## Phase 1 — 审计者派发与上下文包

Targets: 本计划（Execution/Independence Record 追记）

- [x] Add: coordinator 从本计划派发冷启动独立审计者子代理（`dispatch` 行落本计划；审计者身份排除清单：本计划 executor 与 draft reviewer、WI1–WI9 九份计划的全部 drafter/reviewer/executor/re-verifier/closure-auditor、dsl-wi10-deep-auditor、dsl-wi10-closure-auditor、dsl-wi11-planner、dsl-wi11-plan-reviewer、dsl-wi11-executor、dsl-wi11-fix-auditor——逐计划 `## Independence Record`/`## Execution`/`## Closure` 提取）。
- [x] Add: 上下文包随派发交付：**`docs/skills/common/open-ended-audit-prompt.md` 全文（方法权威，要求 verbatim 遵循）** + roadmap WI1–WI11 行全文、六 driver 契约、两份 owner 裁决表、support-matrix 现态、WI1–WI11 十一份计划的 receipt 面、dedup 基线清单（含 WI10 报告与 WI11 bug note 全文）、WI11 修复 diff 面、本计划 Infrastructure 表、对抗偏置指示（隐藏语义漂移 / 宿主冒充 / 弱证明三主题 + 本仓已知高风险面：fileType 解析族、计数转写族、「同源」标签族）。

Exit Criteria:

- [x] dispatch 行 + 审计者身份排除清单在案（`node tools/plan-status.mjs --check` exit 0）。

## Phase 2 — 开放式审核执行与报告冻结

Targets: `docs/audits/2026/<执行日>-<HHmm>-wi12-dsl-compat-open-audit.md`（ruling 4 冻结命名）

- [x] Proof: 门禁独立实跑（九键全跑，RAW 尾行计数原样粘贴——lesson 09 规则 1；`check-test-counts.mjs` 对账；WI11 基线 wasm 2474/2474·wasm-gc 2413+4(2417)·js 2419/2419·native 2477+2(2479)）。
- [x] Proof: 字节级冻结面复核（ruling 10 结构化保留）——`digest-consistency` exit 0；`report-cli` 再生与 pin 报告 diff；`check-support-matrix` exit 0（232 coverage）。
- [x] Proof: 开放式对抗复核（不限于 checklist 类别）——①`open-ended-audit-prompt.md` 六类隐藏问题逐类搜查；②WI11 修复面验证：model_file_type vs oracle `StringHelper.fileType` body 逐行比对、`d.x/f`/`x.a.b.xml`/`a.orm.xml` 判别向量独立复现、convert 面首 dot residual risk 口径核对（验证而非重发现）；③隐藏语义漂移抽查：任选 ≥3 个「同源/上游投影」标签 face 做 oracle body 级（非 javadoc prose 级）对读；④宿主冒充：断言面 grep 内部 API/AST 姿态 + sibling-roadmap 分工不越界认领 + channel-gap 不伪装；⑤弱证明：抽样 ≥3 份计划 `## Verification` pass 行独立复跑核真、falsified-claim 检查；⑥复发失败模式→lesson 候选完整性。
- [x] Add: findings 全落 WI35 开放式审核报告格式（findings-first 按严重度排序；每条 Anchor/Evidence/Severity+理由/Why-new（dedup 全对照）/Carrier/Disposition 单指针）；verdict 校准 = P0 0 且无未裁决 P1 方 `passes open-ended audit`；报告含 Residual unknowns 节与 paste-ready 回执行。

Exit Criteria:

- [x] 报告冻结落位；verdict + findings 清单在案；报告 prose 零完整 hash；工作树收口 clean。

## Phase 3 — 回执、findings 落位与收口

Targets: `docs/roadmaps/nop-dsl-compat-roadmap.md`（`## Deep Audit Record` 节）, `docs/logs/{执行日}-{roadmap-slug}.md`, 本计划

- [x] Add: 回执行落 roadmap `## Deep Audit Record` 节内（`- accepted #audit-<runId>-…-1-<nonce8> findings=<n>: <conclusion>`，id 为行尾最后 token；审计者交付 paste-ready 行、coordinator 落笔——ruling 7）；同一编辑内 findings carrier 落位——每条 P0–P3 finding 恰一 carrier（`Disposition: → WI13` 或既有 issue 指针，ruling 5 严格单一 carrier）。
- [x] Add: WI12 accept-then-tick（coordinator 勾选 roadmap checkbox）；日志一节（prose 无完整 hash）；计划 `## Verification` pass 行（九键 RAW，审计者实跑计数）+ `## Closure` dispatch/accepted 同 id 回执（accepted 行 payload = live proof-line 值；行内禁 `findings=` 字面 token——ruling 7）。
- [x] Proof: `plan-check` exit 0；`node tools/check-plan-receipt-format.mjs` exit 0；age-docs 三检 exit 0。

Exit Criteria:

- [x] 回执 + carriers + 日志在案；全树门禁不回退；findings-without-carrier = 0。

## Execution

- Executor: lead
- （executor-of-record = coordinator（审核型计划）；开放式审核者 dsl-wi12-open-auditor 冷启动独立子代理，异于 WI1–WI11 全部 actor 与本计划 draft reviewer——排除清单实证见报告 header。）

## Independence Record

- Plan author: dsl-wi12-planner · Plan review: dsl-wi12-plan-reviewer · Executor（协调者）: lead · 开放式审核者: dsl-wi12-open-auditor（冷启动，排除 WI1–WI11 全部 actor + dsl-wi10-deep-auditor + dsl-wi11-* 五人——排除证明见报告 header）· Closure audit: dsl-wi12-closure-auditor（互异、冷启动——F-1 反转经其手推导独立证实）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-10300-wi12-dsl-compat-open-audit-plan-1-9c41e07b to dsl-wi12-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-10300-wi12-dsl-compat-open-audit-plan-1-9c41e07b
  （冷启动独立评审：Phase 2 对抗面逐条对齐 docs/skills/common/open-ended-audit-prompt.md 六类 + 隐藏语义漂移/宿主冒充/WI11 修复验证三扩展，verdict 措辞与校准合 audit-execution.md；WI13 deps WI12、WI12 deps WI11 ✓；WI35 报告 findings-first + `passes open-ended audit` 格式先例吻合；WI11 修复面实证——validate_channel.mbt 三点算法 + check_wi3_test.mbt 13 断言（含 d.x/f、x.a.b.xml 判别向量）+ bugs/wi11 笔记在案，HEAD a42afd8；WI10 报告 F-1/F-2 与 convert 首 dot residual risk 口径如实转写；rulings 1–10 与仓库证据一致——裸 work-item 先例实证、plan-id 10300 唯一、9 verify key 真实、consumer-ledger.mjs:99 findings= 拒绝在案；dedup 基线充分。评审方按 guide 于接受时翻 status → active。）
（评审通过时由评审方翻 `status: active` → `active`；dispatch/结论行由 coordinator 评审派发后落位——占位 prose 不预写 receipt 语法行。）

## Verification

- pass moon-check wi12-audit-g1 exit=0 payload=7780a7deba64a619fe1171f99efa0b24c968cfa6816c2e2430349762ea463bd1
- pass moon-check-all wi12-audit-g2 exit=0 payload=7780a7deba64a619fe1171f99efa0b24c968cfa6816c2e2430349762ea463bd1
- pass moon-fmt wi12-audit-g3 exit=0 payload=7780a7deba64a619fe1171f99efa0b24c968cfa6816c2e2430349762ea463bd1
- pass moon-test-all wi12-audit-g4 exit=0 payload=7780a7deba64a619fe1171f99efa0b24c968cfa6816c2e2430349762ea463bd1
- pass digest-consistency wi12-audit-g5 exit=0 payload=7780a7deba64a619fe1171f99efa0b24c968cfa6816c2e2430349762ea463bd1
- pass report-cli wi12-audit-g6 exit=0 payload=7780a7deba64a619fe1171f99efa0b24c968cfa6816c2e2430349762ea463bd1
- pass check-support-matrix wi12-audit-g7 exit=0 payload=7780a7deba64a619fe1171f99efa0b24c968cfa6816c2e2430349762ea463bd1
- pass age-docs wi12-audit-g8 exit=0 payload=7780a7deba64a619fe1171f99efa0b24c968cfa6816c2e2430349762ea463bd1
- pass plan-check wi12-audit-g9 exit=0 payload=7780a7deba64a619fe1171f99efa0b24c968cfa6816c2e2430349762ea463bd1
- payload 7780a7deba64a619fe1171f99efa0b24c968cfa6816c2e2430349762ea463bd1 base=5a59d24f03752a1e35f6085780c46febbef3010c paths=["docs/plans/nop-dsl-compat/2026-12-30-10300-wi12-dsl-compat-open-audit-plan.md","docs/audits/2026/2026-12-30-1915-wi12-dsl-compat-open-audit.md","docs/roadmaps/nop-dsl-compat-roadmap.md","docs/logs/2026/12-30.md"]
- NOTE: 九键 RAW 由 dsl-wi12-open-auditor 独立实跑（wasm 2474/2474·wasm-gc 2413+4·js 2419/2419·native 2477+2 逐位合 WI11 基线；report-cli 再生字节恒等；check-support-matrix 232 coverage complete）——RAW 尾行见冻结报告 §1。

## Closure

- dispatch audit #audit-20261230-2026-12-30-10300-wi12-dsl-compat-open-audit-plan-2-4d6e08f1 to dsl-wi12-closure-auditor
- accepted #audit-20261230-2026-12-30-10300-wi12-dsl-compat-open-audit-plan-2-4d6e08f1: closure audit pass（4 findings 交付组装全核实；F-1 反转经手推导独立证实——convert 循环保留最后命中 = oracle 两段语义，WI11 评审证伪确为误读；F-2 守卫缺口双侧证实；九门禁复跑全绿 RAW 2474/2413+4/2419/2477+2；dirty set 恰 4 payload 路径；report prose 零完整 hash；dedup 合规）payload=7780a7deba64a619fe1171f99efa0b24c968cfa6816c2e2430349762ea463bd1 ownership=whole-files

## Deferred But Adjudicated

（findings 修复 → carrier WI13（roadmap 已在案，ruling 5 严格单一 carrier）；人类裁决项 → `docs/issues/` 或显式阻塞——WI12 自身不新开独立载体，除非 finding 无同 roadmap 可承接面。）
