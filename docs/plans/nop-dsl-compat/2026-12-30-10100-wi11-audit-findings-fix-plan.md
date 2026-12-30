---
status: active
mission: nop-dsl-compat
work-item: WI11
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, digest-consistency, report-cli, check-support-matrix, age-docs, plan-check]
---

# 2026-12-30-10100-wi11-audit-findings-fix-plan WI11 深度审核 findings 自动修复（F-1 fileType 两段 dot 收敛 + F-2 锚行漂移记录）

> Source: `docs/audits/2026/2026-12-30-1658-wi10-dsl-compat-deep-audit.md`（冻结深度审核报告，恰 2 findings，Disposition 均 → WI11）；`docs/roadmaps/nop-dsl-compat-roadmap.md` M3-WI11（「AI 逐条消费 findings 修复并复跑验证、请求复审直至通过；需人类裁决项转 docs/issues/ 或显式阻塞」，deps WI10 ✓）
> Related: WI10 深度审核计划 `2026-12-30-9900-wi10-dsl-compat-deep-audit-plan.md`（findings 源头，已 accept-then-tick）；WI3 计划（`model_file_type` 引入）；WI9 计划（convert 通道 fileType 先例 + F-2 回执所在）；修复先例 `docs/plans/nop-first-batch/2026-12-27-0900-wi6-stage1-autofix-plan.md` 族（审核 findings 修复计划结构）
> Coordinator rulings（2026-12-30，lead）：(1) `work-item` = 裸 `WI11`（WI6–WI10 在案计划全裸形、plan-check exit 0 先例）；(2) plan-id `10100`（现有至 9900，实测空位）；(3) F-1 修复方向 = **收敛至上游 `StringHelper.fileType` 的 lastIndexOf 两段算法语义**（Decision 对齐 oracle Java body 算法而非 convert 代码——评审 round-1 P1：`convert_file_type` 实为**首 dot** 语义，≥3 dot 基名与上游分歧（`x.a.b.xml` → convert=`a.b.xml` vs 上游=`b.xml`），WI10 报告「正确实现」标签不精确；不做「声明单段子集」裁决——ISS-0054 冻结证据「fileType=orm.xml」与平台命名常态要求真两段语义；实现形态由 Phase 1 Decision 裁定：若取共享 helper，**显式声明 convert 面在 ≥3 dot 基名下行为改变**（其 6 向量仍全绿、冻结 case 零影响），convert 面潜在分歧在计划内注记登记（不入 F-1 carrier 范围，不改其 WI10 disposition）；裁定与理由落本计划）；(4) F-2 修复 = **仅记录 + live-surface 扫描**：WI9 冻结回执 prose 不改写（FROZEN），在 WI11 修复日志/记录中注明锚行现值 :2811；grep 全部 LIVE 面（owner doc、guide、driver 契约、matrix notes），有引 :2808 者修 LIVE 面（审计实证 owner doc §8.3 仅引文件路径无行号）；**已知候选命中**：`docs/logs/2026/12-30.md` :74/:83（WI9/WI10 交付条目 prose 引 :2808）——日志 append-only，处置=WI11 日志条目内更正注记，不回写；(5) payload 卫生：日志/回执 prose 零完整 hash（lesson 09）；(6) 回执语法：计划 `## Closure` accepted 行**不得出现字面 token `findings=`**（ledger parser 拒绝；WI10 交付教训——用「N findings」措辞）；(7) 「请求复审直至通过」= 修复落位后派发**冷启动独立复审审计者**（异于本计划 executor、drafter、closure-auditor，且异于 WI10 深度审核者）对修复面复审，未通过则修复循环直至 pass，回执落本计划；(8) **计数漂移预裁决**（open question ④）：新增回归向量致 RAW 四计数自基线 +N 属预期——执行时记录实际计数并以 `check-test-counts.mjs <新计数>` 对账 exit 0 为准，不要求逐位等于旧基线；report-cli/digest-consistency/check-support-matrix 仍须 exit 0（suite 镜像零触碰，计数面不变）。

## Current Baseline

- WI1–WI10 全部 ✓（roadmap checkboxes；WI10 深度审核 verdict pass，2 findings 均 carrier WI11）。
- **F-1 现态**：`modules/nop-xdefs/src/check/validate_channel.mbt:107` `pub fn model_file_type` 取**最后一个 dot** 后段（`"a.orm.xml"` → `"xml"`），函数 doc 注释自称「上游 StringHelper.fileType 面」——为 doc-vs-code 误归属（oracle `StringHelper.java:2808-2811` javadoc 明文最后**两个** dot，`a.orm.xml` → `orm.xml`）。同 face 调用点 `validate_channel`（validate_channel.mbt:144）以该值做注册表比对并填入拒绝面 `UnknownModelFileType(file, file_type)` 第二元——多段模型名的拒绝面 fileType 与 oracle 不一致。同仓 `modules/nop-record/src/convert/convert.mbt` `pub fn convert_file_type` 为**首 dot** 语义（其注释自称「basename 首个 dot 后余段」；≤2 dot 基名与上游巧合一致——`demo.record-mappings.xml`→`record-mappings.xml` 成立，≥3 dot 基名分歧，WI9 六向量仍全绿但冻结 case 均≤2 dot 故未暴露；WI10 报告对该函数「正确两段 dot 实现」的标签经评审 round-1 证伪——评审 P1）。现冻结 case 与既有测试全为单后缀名（`check_wi3_test.mbt:589-591`：`run.xwf`/`b.xdef`/`noext`；suite xdef face 全 `.xdef`/`.xmeta`/`.xwf`/`.xbiz`），故行为收敛**零 case 漂移**、门禁现态全绿。
- **F-2 现态**：WI9 计划 `## Closure` accepted 行记 `StringHelper.fileType:2808`，oracle 实测声明行 **:2811**（:2808 空行）。owner doc `nop-compatibility-scope.md` §8.3（:150）只引文件路径未引行号，权威面无漂移；WI9 回执 prose 冻结不改。日志面 `docs/logs/2026/12-30.md` :74/:83 引 :2808（append-only，WI11 条目更正注记处置）。
- ISS-0054（`docs/issues/ISS-0054-nop-reference-channel-extensions-human-approval.md`）：其「fileType=orm.xml / fileType=xbiz」措辞与 oracle 行为一致、**与单 dot 语义无冲突**（该 issue 记录的是 oracle 侧行为，非 MoonBit 实现）；WI11 修复后 MoonBit 侧可复现性与该证据一致——预期零措辞修改，执行时实证（open question ①）。
- 已知通道缺口不变（ISS-0054 第 1/2 项仍待人类批准）：xlang evaluate、orm/xbiz validate `[OK]` 形态维持 channel-gap 冻结。

## Goals

- F-1：`model_file_type` 收敛至上游两段 dot 语义（`"a.orm.xml"` → `"orm.xml"`、单后缀行为不变、无 dot/无后缀名 → 空串），与上游 `lastIndexOf` 两段算法对齐（共享 helper 或本地实现，Phase 1 Decision 对 oracle Java body 算法裁定——非以 convert 代码为参照）；修正 doc 注释误归属；补回归向量**含 ≥3 dot 判别向量**（如 `x.a.b.xml` → `b.xml`）；validate face 多段名拒绝面 fileType 与 oracle 一致。
- F-2：WI11 修复日志/记录中注明 :2808→:2811 锚行现值（含日志面 :74/:83 更正注记）；LIVE 面零未处置的 :2808 漂移引用（扫描实证）；WI9 冻结回执与两份 owner doc 权威面不动。
- 修复后全部门禁复跑不回退（九键；RAW 计数按 ruling 8 处置）；冷启动独立复审审计者对修复面复审 **pass** 后收口（「复审直至通过」循环）。

## Non-Goals

- 任何新功能、任何 suite 镜像（`nop-compat/suite/` 单向 oracle）改动、任何新冻结 case 落位（本计划只加 **MoonBit 侧单测向量**，不动 `support-matrix.json` 姿态与 case 族——多段名 validate case 属 ISS-0054 第 2 项待批通道，不越界）。
- ISS-0054 登记本体修改（该 issue 的裁决请求面不受 F-1 影响，见 Baseline）。
- WI9/WI10 计划 receipt prose、冻结审计报告的任何改写。
- WI12 开放式审核（deps WI11，另行派发）。

## Task Route

- Type: `bug investigation` → `implementation-only change`（audit findings 修复）
- Owner Docs: `docs/architecture/nop-compatibility-scope.md`（§8/§8.3）、`docs/architecture/nop-compat-suite.md`、`docs/architecture/nop-compatibility-and-parity-testing.md`、`docs/age-guides/audit-execution.md`（复审方法）
- Skill Selection Basis: 修复先例 `nop-first-batch` autofix 计划族 + WI10 深度审核报告 findings 格式（Anchor/Evidence/Severity/Carrier）；复审 = 冷启动独立审计者（audit-execution.md）

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-nop-dsl-compat`（branch `nop-dsl-compat`，自当期 main HEAD 含 WI10 交付分叉——Phase 1 首日显式确认/创建），主 checkout 不触碰；日志写 `docs/logs/{year}/{month}-{day}-nop-dsl-compat.md`（slug 后缀）。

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-30-10100-wi11-audit-findings-fix-plan.md` |

oracle 只读 checkout：`/Volumes/data2/app/nop-entropy-wt/nop-compat-migration` @ `cc59fa9a`（复核 `StringHelper.java:2811` 声明与 javadoc 时只读直读）。无端口/数据库/密钥前置；`NOP_PG_LIVE_TESTS` 不设。

## Phase 1 — 语义探针与实现形态 Decision

Targets: 本计划（Decision 记录）、`modules/nop-xdefs/src/check/validate_channel.mbt`（只读探针）

- [x] Proof: 双实现逐字精读 + 行为探针——`model_file_type`（单 dot：多段名/单后缀/无 dot/带路径）与 `convert_file_type`（pos/pos2/pos3 三段逻辑：多段名/单后缀/无 dot/带路径/首 dot 在路径前）全分支对照表落本计划；oracle **Java body 算法**（`lastIndexOf('.')` + 次级 `lastIndexOf` 对偶）逐行核对（评审 minor-b：仅 javadoc prose 不足以暴露 ≥3 dot 分歧）；对照表含 ≥3 dot 判别向量（`x.a.b.xml`：上游=`b.xml` vs convert=`a.b.xml`——分歧实证）。
- [x] Proof: LIVE 面扫描（F-2 ruling 4）——grep `2808` 于 `docs/architecture/`、`docs/moonbit-guide/`、`nop-compat/suite/drivers/`、`nop-compat/runner/support-matrix.json`、`docs/issues/`（冻结回执与审计报告为 FROZEN 面，命中不改写，仅登记）；逐命中分类 fix-live / frozen-note；ISS-0054 措辞对照单 dot 语义核验（预期零命中零修改）。
- [x] Decision: 实现形态裁定——共享 helper（两模块公共化 `file_type` 语义）vs 各 face 本地对齐实现；按 no-second-semantics 规则（同一语义不得两套实现并存）+ 模块依赖方向裁定，含备选与残余风险记录。
- [x] Proof: caller 面穷举——`model_file_type` 全部调用点（现 1 处 + 测试 3 向量）与未来 caller 面确认收敛无隐藏破坏。

Exit Criteria:

- [x] 对照表（含 ≥3 dot 判别行）+ Decision（对 oracle body 算法裁定，含 rationale/alternatives/residual risk；若共享 helper 则含 convert 面 ≥3 dot 行为改变声明与潜在分歧注记）在案于本计划；LIVE 面扫描结论在案。
- [x] 「No owner-doc update required」或 owner-doc 更新项判定落本计划（预期无需——owner doc 未声明 validate face fileType 解析规则，仅 convert face，且 convert 行本已正确）。

## Phase 2 — F-1 收敛修复 + 回归向量 + F-2 记录

Targets: `modules/nop-xdefs/src/check/validate_channel.mbt`、`modules/nop-xdefs/src/check/check_wi3_test.mbt`（或 Phase 1 裁定的共享模块）、`docs/logs/{执行日}-nop-dsl-compat.md`

- [x] Fix: `model_file_type` 收敛两段 dot 语义（Phase 1 裁定形态：共享 helper 或本地实现 oracle `lastIndexOf` 两段算法语义）；doc 注释修正为如实描述两段 dot 语义与 oracle 来源，移除「最后一个 '.' 后的段」误归属表述。
- [x] Add: 回归向量——`model_file_type("a.orm.xml") == "orm.xml"`、`model_file_type("demo.record-mappings.xml") == "record-mappings.xml"`、带路径多段名、**≥3 dot 判别向量（`x.a.b.xml` → `b.xml`）**、单后缀不变（`run.xwf`/`b.xdef`/`code-semantics.xdef`）、无 dot 空串、无后缀名空串、首 dot 边界（`.xdef`）与 `convert_file_type` 行为对齐断言；validate face 集成向量：未注册多段名拒绝 `UnknownModelFileType(file, "orm.xml")` 第二元值断言。
- [x] Fix: F-2 记录——日志/本计划修复记录注明「WI9 回执 :2808 系手写锚漂移，oracle 现值 :2811；冻结回执不改写，LIVE 面扫描结论（Phase 1 实证）+ 日志面 :74/:83 更正注记」；若 Phase 1 发现其他 LIVE 命中则同 phase 修 LIVE 面。
- [x] Proof: 成员级验证 `moon test` 于 `nop-xdefs`（现 33 向量 + 新向量）与 `nop-record/src/convert`（6 向量，确认共享 helper（若取）不破坏）；`moon check --deny-warn` + `moon fmt --check` exit 0。

Exit Criteria:

- [x] 多段名行为 = oracle 语义（`a.orm.xml` → `orm.xml`）；单后缀面零漂移（既有 33 向量 + suite 冻结 case 全绿）。
- [x] F-2 记录落位（日志 prose 零完整 hash）；WI9/WI10 冻结面字节未动（`git diff` 实证）。
- [x] `docs/logs/` 更新（修复决策 + F-2 现值注记）；owner-doc 更新或「No owner-doc update required」在案。

## Phase 3 — 全门禁复跑 + 冷启动复审直至通过（收口循环）

Targets: 本计划（Verification/Closure 回执）、`docs/logs/{执行日}-nop-dsl-compat.md`（收口条目）

- [x] Proof: 九键门禁全跑（RAW 尾行计数原样粘贴——lesson 09 规则 1；`moon test --target all` RAW 计数按 ruling 8 处置（记录实际计数 + `check-test-counts.mjs <实际计数>` 对账 exit 0）；`report-cli` 再生 latest.json diff 为空；`digest-consistency`、`check-support-matrix`、age-docs 三检、`plan-check` 全 exit 0）。
- [x] Add: 记录注记评估（guide When Closing 第 8 步）——(a) bug note：F-1 属 doc-vs-code 误归属 + 语义纠偏，评估是否值得 `docs/bugs/` 根因记录；(b) lesson：锚行手写转写漂移（lesson 09 族新形态复发）评估是否需 lesson 增补；评估结论（含负面）入收口日志条目。
- [x] Follow-up（promotion trigger = 本计划九键全绿、Phase 1–2 exit criteria 全 [x]）: coordinator 派发**冷启动独立复审审计者**（`dispatch audit` 行落 `## Closure`；身份排除：本计划 executor/drafter/reviewer/closure-auditor + WI10 深度审核者 dsl-wi10-deep-auditor + WI1–WI10 全部 actor）对修复面复审——审计对象 = F-1 收敛 diff + F-2 记录 + 九键 RAW；复审 `accepted`（回执行**无 `findings=` 字面 token**，用「N findings」措辞——ruling 6）→ 收口；复审 findings → 回本计划修复循环（Phase 2 迭代），**直至复审 pass**；需人类裁决项转 `docs/issues/` 或显式阻塞（roadmap WI11 行口径）。
- [x] Proof: `plan-check` exit 0 + `node tools/check-plan-receipt-format.mjs` exit 0（每次回执编辑后复跑——lesson 09 规则 4/5）；收口日志条目落位（含记录注记评估结论；prose 零完整 hash）。

Exit Criteria:

- [x] 九键全绿不回退（RAW 计数按 ruling 8）；复审审计者 accepted 回执在案（同 id dispatch + accepted 配对、互异 actor）；coordinator 勾选 roadmap WI11 checkbox。
- [x] findings-without-carrier = 0（2/2 已修复闭合）；payload 卫生复核（回执/日志 prose 零完整 64-hex）。

## Execution

- Executor: dsl-wi11-executor
- （executor-of-record：dsl-wi11-executor，冷启动独立子代理，worktree HEAD `829921a` branch `nop-dsl-compat`——裸行后附注按 WI6 先例格式。）

### Phase 1 记录（2026-12-30）

**对照表**（oracle body = `nop-kernel/nop-commons/src/main/java/io/nop/commons/util/StringHelper.java` fileType body 逐行实读：`pos = path.lastIndexOf('/')`（<0 → 0）；`pos2 = path.lastIndexOf('.')`；`pos2 < pos` → `""`；`pos2 == 0` → `substring(pos2+1)`；`pos3 = path.lastIndexOf('.', pos2-1)`；`pos3 < pos` → `substring(pos2+1)`，否则 `substring(pos3+1)`。修复前 `model_file_type` = 全 path 最后 dot 扫描无目录段意识；`convert_file_type` = pos/pos2/pos3 三段逻辑，`pos3` 为全 path **首** dot（即首 dot 语义））：

| 输入 | oracle body | convert_file_type（首 dot） | model_file_type 修复前 | model_file_type 修复后 |
| --- | --- | --- | --- | --- |
| `a.orm.xml` | `orm.xml` | `orm.xml` | `xml` | `orm.xml` |
| `demo.record-mappings.xml` | `record-mappings.xml` | `record-mappings.xml` | `xml` | `record-mappings.xml` |
| `x.a.b.xml`（≥3 dot 判别行） | `b.xml` | `a.b.xml`（**分歧实证**） | `xml` | `b.xml` |
| `run.xwf` | `xwf` | `xwf` | `xwf` | `xwf` |
| `.xdef`（首字符 dot） | `xdef`（pos2==0 分支） | `xdef` | `xdef` | `xdef` |
| `noext` | `""` | `""` | `""` | `""` |
| `/nop/_vfs/a/b.xdef`（带路径） | `xdef` | `xdef` | `xdef` | `xdef` |
| `d.x/f`（dot 仅在目录段） | `""`（pos2<pos） | `""` | `x/f`（**修复前目录段 BUG**） | `""` |
| `dir.x/file.xml`（目录段 + 基名 dot） | `xml`（pos3<pos） | `xml` | `xml` | `xml` |

**LIVE 面扫描结论（F-2 ruling 4）**：grep `2808` 于 `docs/architecture/`、`docs/moonbit-guide/`、`nop-compat/suite/drivers/`、`nop-compat/runner/support-matrix.json`、`docs/issues/` → **零命中**（exit 1），无 fix-live 项。prose 命中（全为 frozen/append-only，登记不改写）：roadmap `:82`（WI10 收口回执 prose）、WI9 计划 `:151`、WI10 计划 `:121`（冻结回执）、`docs/logs/2026/12-30.md` `:74`/`:83`（append-only，WI11 日志条目更正注记处置）；`nop-compat/` 内其余命中均为 sha256 子串巧合（非锚引用）。ISS-0054 措辞核验：零 `:2808` 引用，其「fileType=orm.xml / fileType=xbiz」与两段 dot 语义一致——**零修改**（实证收口 open question ①）。

**Decision：本地 oracle 算法实现（不取共享 helper）**。Rationale：`nop-record`（imports `nop-core`、`nop-xlang`）与 `nop-xdefs`（imports `nop-core`、`nop-serialization`、`nop-validate`、`nop-vfs`）**无任一方向的依赖边**——共享 helper 需新增公共 module 或新依赖边，属新面（Non-Goals「任何新功能」排除，audit-findings 修复不扩拓扑）；convert 面语义系 WI9 冻结交付（6 向量全绿、冻结 case 全 ≤2 dot 与 oracle 巧合一致），ruling 3 明确不改其 WI10 disposition，本地实现使 convert 面**零改动**（无需 convert 面 ≥3 dot 行为改变声明——该声明仅共享 helper 分支触发，本裁定未触发）。`model_file_type` 逐字镜像 oracle body 三点算法（含 pos==0 目录段语义），单一上游方法单一实现。Alternatives：(a) 共享 helper 入 nop-core——被依赖拓扑扩张否决；(b) 直接改 convert 为两段语义——被 ruling 3 + WI9 冻结否决；(c) nop-xdefs 内新建公共 util 包——单函数无受益，取同文件本地实现。Residual risk：两套后缀解析实现并存（convert=首 dot vs validate=两段），仅 ≥3 dot 基名分歧——现无 caller/frozen case 触及该形态（suite 全 `.xdef`/`.xmeta`/`.xwf`/`.xbiz` 单后缀 + record-mappings 3 dot 巧合一致），若未来出现 ≥3 dot record-mappings 名需 reopen 审视 convert 面。≤2 dot 巧合一致面的对齐断言以固定面值钉定（跨模块直引需新依赖边，不可取）。

**Caller 面穷举**：`model_file_type` 全仓 grep——实现 1 处（validate_channel.mbt）、调用 1 处（`validate_channel` 内 fileType 比对，喂入 `UnknownModelFileType(file, file_type)` 第二元）、测试断言 3 处（check_wi3_test.mbt:589-591 `run.xwf`/`b.xdef`(带路径)/`noext`）；无其他 caller，收敛无隐藏破坏。

**Owner-doc 判定**：No owner-doc update required——owner doc 未声明 validate face fileType 解析规则（§8.3 仅引文件路径无行号，sweep 实证零 `:2808`）；convert 面规则声明在 convert.mbt 头注且本已如实（首 dot），均不动。

## Independence Record

- Plan author: dsl-wi11-planner · Plan review: dsl-wi11-plan-reviewer · Executor: dsl-wi11-executor · 复审审计者: dsl-wi11-fix-auditor（冷启动，排除 WI1–WI11 全部 actor 及 WI10 深度审核者）· Closure audit: dsl-wi11-fix-auditor（复审即收口审计——修复循环 WI 的复审审计者兼任 closure 角色，身份排除已含全 actor）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-10100-wi11-audit-findings-fix-plan-1-a3c7e91b to dsl-wi11-plan-reviewer
- 2026-12-30：iteration 1，共识 needs-changes #review-20261230-2026-12-30-10100-wi11-audit-findings-fix-plan-1-a3c7e91b
  （冷启动独立评审 oracle 直读证伪 WI10 报告一处标签：convert_file_type 为首 dot 语义非「正确两段 dot」——≥3 dot 基名分歧（`x.a.b.xml`→`a.b.xml` vs 上游 `b.xml`），现存向量集（≤2 dot）未覆盖故未暴露。**P1**：Goals/ruling 3「与 convert_file_type 语义统一」系错误前提——已折叠为「对 oracle Java body lastIndexOf 算法裁定」+ 对照表/向量集补 ≥3 dot 判别行（`x.a.b.xml`→`b.xml`）+ 共享 helper 分支显式声明 convert 面 ≥3 dot 行为改变（6 向量仍绿、冻结 case 零影响）+ 潜在分歧计划内注记；minor-a Baseline 措辞同步修正（已折叠）；minor-b Phase 1 核对升级为 body 算法逐行（已折叠）。其余维度全清：F-1/F-2 重述忠实、`findings=` 禁令实证（consumer-ledger.mjs:99）、注册表零漂移（单后缀名两算法同值）、verify key/实参形正确、ruling 8 合理、F-2 候选命中在案、3 phase 实质、范围诚实。）
- 2026-12-30：iteration 2，共识 pass #review-20261230-2026-12-30-10100-wi11-audit-findings-fix-plan-1-a3c7e91b
  （delta 轮：P1/minor-a/b 折叠确认全实——ruling 3/Baseline/对照表/向量集/exit criterion/shared-helper 声明全落位；唯一残留=Phase 2 Fix 行「本地对齐 convert_file_type 语义」与 corrected ruling 3 矛盾（executor-facing 指令会导向首 dot 语义）——已改「本地实现 oracle lastIndexOf 两段算法语义」；cosmetic=Related「两段 dot 先例」残留标签——已改「convert 通道 fileType 先例」。评审方按 guide 于接受时翻 status → active。）


## Verification

- pass moon-check wi11-fix-g1 exit=0 payload=76db24a4aa8b88b8dc463f4f1ee8e40e17ace9b897cac91fdbc854b4ab02948b
- pass moon-check-all wi11-fix-g2 exit=0 payload=76db24a4aa8b88b8dc463f4f1ee8e40e17ace9b897cac91fdbc854b4ab02948b
- pass moon-fmt wi11-fix-g3 exit=0 payload=76db24a4aa8b88b8dc463f4f1ee8e40e17ace9b897cac91fdbc854b4ab02948b
- pass moon-test-all wi11-fix-g4 exit=0 payload=76db24a4aa8b88b8dc463f4f1ee8e40e17ace9b897cac91fdbc854b4ab02948b
- pass digest-consistency wi11-fix-g5 exit=0 payload=76db24a4aa8b88b8dc463f4f1ee8e40e17ace9b897cac91fdbc854b4ab02948b
- pass report-cli wi11-fix-g6 exit=0 payload=76db24a4aa8b88b8dc463f4f1ee8e40e17ace9b897cac91fdbc854b4ab02948b
- pass check-support-matrix wi11-fix-g7 exit=0 payload=76db24a4aa8b88b8dc463f4f1ee8e40e17ace9b897cac91fdbc854b4ab02948b
- pass age-docs wi11-fix-g8 exit=0 payload=76db24a4aa8b88b8dc463f4f1ee8e40e17ace9b897cac91fdbc854b4ab02948b
- pass plan-check wi11-fix-g9 exit=0 payload=76db24a4aa8b88b8dc463f4f1ee8e40e17ace9b897cac91fdbc854b4ab02948b
- payload 76db24a4aa8b88b8dc463f4f1ee8e40e17ace9b897cac91fdbc854b4ab02948b base=829921a08c58e3823265685066d6add1077445bc paths=["docs/bugs/2026-12-30-wi11-model-file-type-two-dot.md","modules/nop-xdefs/src/check/validate_channel.mbt","modules/nop-xdefs/src/check/check_wi3_test.mbt","docs/plans/nop-dsl-compat/2026-12-30-10100-wi11-audit-findings-fix-plan.md","docs/logs/2026/12-30-nop-dsl-compat.md"]
- NOTE: 九键 RAW 尾行原样（lesson 09 规则 1）：moon test --target all wasm `Total tests: 2474, passed: 2474, failed: 0.` · wasm-gc `Total tests: 2417, passed: 2413, failed: 0, unsupported: 4.` · js `Total tests: 2419, passed: 2419, failed: 0.` · native `Total tests: 2479, passed: 2477, failed: 0, unsupported: 2.`（与 WI10 收口基线逐位一致——新增 13 断言均入既有测试块，测试块计数零漂移，ruling 8 无需动用）；`check-test-counts.mjs 2474,2417,2419,2479` exit 0；report-cli 再生后 `git status nop-compat/reports/` 零改动（latest.json 字节恒等）；check-support-matrix `232 registry case(s), moonbit coverage complete`；digest-consistency/age-docs 三检/check-log-order/plan-check 全 exit 0。

## Closure

- dispatch audit #audit-20261230-2026-12-30-10100-wi11-audit-findings-fix-plan-1-9e3d52b4 to dsl-wi11-fix-auditor
- 2026-12-30：复审 round 1 共识 needs-fixes（2 项回执机械缺陷：base 指向不存在 commit、4/5 路径集合错位）——coordinator 按 auditor resolution path 重钉闭合
- accepted #audit-20261230-2026-12-30-10100-wi11-audit-findings-fix-plan-1-9e3d52b4: 复审 round 2 FIX AUDIT RE-VERDICT pass（修复面终审通过；2 findings 全闭合）payload=76db24a4aa8b88b8dc463f4f1ee8e40e17ace9b897cac91fdbc854b4ab02948b ownership=whole-files
  （复审叙事：base=829921a08c58e3823265685066d6add1077445bc cat-file 实证；payload= 5 路径 76db24a4aa8b88b8dc463f4f1ee8e40e17ace9b897cac91fdbc854b4ab02948b 审计者双跑复现、9+proof 行全携现值、零外来 token 残留；内容审计 verdict 不变——F-1 修复为 oracle body 忠实转写（`d.x/f` bonus case 对 Java 语义独立验证）、F-2 记录/bug note/lesson 否定成立、九门禁 RAW 合基线。）

## Deferred But Adjudicated

### 多段名 validate face 可执行 case

- 分类：`watch-only residual`（ISS-0054 第 2 项待批通道）
- 未阻塞结项的原因：F-1 修复后 MoonBit 侧行为已对齐 oracle；落可执行 case 需 ISS-0054 第 2 项人类批准扩容载体，归 parity carrier。
- 需要后续计划：`no`（reopening event：ISS-0054 获批后经 nop-parity-acceptance 落 case 时另行处理）
