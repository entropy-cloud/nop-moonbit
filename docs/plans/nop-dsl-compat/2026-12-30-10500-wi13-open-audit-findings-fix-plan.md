---
status: active
mission: nop-dsl-compat
work-item: WI13
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, digest-consistency, report-cli, check-support-matrix, age-docs, plan-check]
---

# 2026-12-30-10500-wi13-open-audit-findings-fix-plan WI13 开放式审核 findings 自动修复（F-1 虚假「首 dot」声明 LIVE 面修正 + F-2 反向名守卫 + F-3 对齐断言/计数勘误 + F-4 分类键评估）

> Source: `docs/audits/2026/2026-12-30-1915-wi12-dsl-compat-open-audit.md`（冻结开放式审核报告，恰 4 findings，P2×2 + P3×2，Disposition 全部 → WI13）；`docs/roadmaps/nop-dsl-compat-roadmap.md` M3-WI13（「AI 逐条消费 findings 修复并复跑验证、请求复审直至通过」，deps WI12 ✓）
> Related: WI12 开放式审核计划 `2026-12-30-10300-wi12-dsl-compat-open-audit-plan.md`（findings 源头计划，已 accept-then-tick）；WI11 修复计划 `2026-12-30-10100-wi11-audit-findings-fix-plan.md`（本计划修正其错误语义声明面 + 关闭其 residual risk 项）；WI9 计划（convert/record_model 冻结交付）；修复先例 `2026-12-30-10100-wi11-audit-findings-fix-plan.md`
> Coordinator rulings（2026-12-30，lead）：(1) 裸 `WI13`；(2) plan-id `10500`（实测空位）；(3) F-1 修复范围 = **仅 LIVE 面 + erratum**；**delivered 计划体一律 erratum 通道**（open question 4 裁定：WI11 :125 与 WI12 计划 :22/:16 均不编辑——已交付计划面统一 erratum，本计划体 + 日志 erratum + bug-note 承载真相；WI12 审计报告本体零触碰）；可编辑 LIVE 面 = `convert.mbt` docstring、`convert_wbtest.mbt` 测试名、`check_wi3_test.mbt` 注释、`docs/bugs/2026-12-30-wi11-model-file-type-two-dot.md`（bug notes 为可更正 LIVE 记录）；(4) F-2 不得漂移冻结 expecteds——4 冻结 `cli:convert` case 修复后字节级复验；(5) F-3 对齐断言按 F-1 真相口径（convert IS oracle 语义），落 `check_wi3_test.mbt` 面值断言沿 WI11 先例（无依赖边不可直引，不跨包重复向量）；(6) F-4 = decision-by-probe：类型化分类或 documented-acceptance 二选一（含 rationale 均可接受）；冻结 case 值零改变；(7) lesson 晋级项为 Phase 交付物：lesson 12 增补（或新 lesson）+ `open-ended-audit-prompt.md` 弱证明条款（± plan-audit-prompt.md，Phase 1 探针裁定组合）；(8) payload 卫生：日志/回执 prose 零完整 hash；(9) 回执语法：Closure accepted 行禁 `findings=` 字面 token（用「N findings」措辞）；结论行形 `- accepted #…` / `- YYYY-MM-DD：iteration N，共识 …` 且位于对应 receipt 节内；receipt 节内不预写占位回执语法行；每次回执编辑后复跑 plan-check + check-plan-receipt-format；(10) worktree `../worktrees/nop-moonbit-nop-dsl-compat`（branch `nop-dsl-compat`），日志 `docs/logs/{执行日}-nop-dsl-compat.md`；(11) 复审直至通过循环，冷启动独立复审审计者身份排除全 WI1–WI12 actor（含 dsl-wi10-deep-auditor、dsl-wi11 五元组、dsl-wi12-open-auditor/planner/reviewer）；(12) WI11 :125 residual risk = 显式关闭而非 reopen（虚假前提；WI11 计划本体不动——delivered 计划 erratum 通道，ruling 3）；(13) 新增向量致 RAW 计数漂移属预期——实际计数 + `check-test-counts.mjs <实际计数>` 对账 exit 0 为准；report-cli/digest/matrix 仍须 exit 0；(14) F-2 函数**改名**（open question 1 裁定）+ **边界语义真相修正**（评审 round-1 P2-1：oracle xlib 直读 `split('_to_')` 的 JS split 空**侧也计入**——`"_to_a"`→`["","a"]`→oracle 生成退化反向名 `"a_to_"`，**并非跳过**；WI12 冻结报告「两侧非空语义」表述不精确，本计划 Decision 以真 split 语义为准：实现真 `split==2` 语义（退化名按 oracle 字节生成）并钉 oracle 边界值，**或**保留较严两侧非空守卫但显式登记 deliberate divergence（rationale + 冻结 4 case/全部向量单分隔符实证零影响）——Phase 1 裁定；doc 区分两个 oracle 锚。)

## Current Baseline

- WI1–WI12 全部 ✓（WI12 开放式审核 verdict `passes open-ended audit`，4 findings 全 carrier WI13；九键基线 RAW 2474/2413+4/2419/2477+2 @ HEAD `f42cd6f`）。
- **F-1 现态**：`modules/nop-record/src/convert/convert.mbt:18-20` docstring 自称「the remainder after the FIRST dot of the basename」——**虚假声明**（实现体 pos2=全 path 末 dot、pos3=pos2 前末 dot，与 oracle `StringHelper.fileType` 三点算法恒等；WI12 审计执行探针 4 判别行全过 + 协调者独立源码精读 + closure auditor 手工推导三重证实）。同款虚假面：`convert_wbtest.mbt:22` 测试名、`check_wi3_test.mbt:600` 注释、WI12 计划 Dedup Baseline（erratum 通道）、WI11 计划 :125 residual risk（erratum + 显式关闭）、`docs/bugs/2026-12-30-wi11-model-file-type-two-dot.md:8`（LIVE 可更正）。`convert.mbt:19-20`「Java projection of `StringHelper.fileType`」归属真相下**正确**——保留并澄清。**不做任何 convert 行为修改**。
- **F-2 现态**：`modules/nop-record/src/convert/record_model.mbt:320-341` 本地 `reverse_mapping_name` 仅守 `idx<=0 / idx+4>=len`（首个 `_to_` 切分），双分隔符名 `a_to_b_to_c` 会生成反向映射；oracle xlib（`record-mapping-gen.xlib:31-40` inline JS）`split('_to_')` 长度==2 才生成（但 JS split 空侧计入——`"_to_a"`→`"a_to_"` 等退化名 oracle 仍生成；「两侧非空」为 WI12 报告不精确表述，评审 round-1 直读勘误）。同文件生成循环 + 显式名去重守卫已忠实镜像。`mapping/mapping_config.mbt:155` 同名函数是另一 oracle 锚（`StringHelper.reverseMappingName` 包前缀语义）的正确实现。冻结 4 case 与既有向量全单分隔符名，全绿、零现交付触发。
- **F-3 现态**：WI11 计划 :78 承诺「与 convert_file_type 行为对齐断言」已勾选未交付（`check_wi3_test.mbt:600` 注释后悬空）；`docs/bugs/…:16`「13 条回归向量」vs 实计 12 断言（ISS-0044 族）；WI12 计划 Baseline 同句转写同样 13（实计 12）（erratum 通道）。
- **F-4 现态**：`nop-compat/runner/driver_xpl.mbt:80-85` D-6b 映射以 `PEval(msg)` + `msg.contains("EBadCallTarget")` 为键；`PEval` 为 `PEval(String)`（parse/error.mbt:11）；owner doc §11.4 已披露；冻结 case 双向断言 + `EDivZero` 负例门控在。
- dedup 背景：ISS-0044/0045/0050/0052/0053/0054、lesson 09/12/15；WI10 F-1（validate 面，已修复）、WI10 F-2（锚行漂移，已登记）不重报。

## Goals

- F-1：全部 LIVE 面虚假「首 dot」声明修正为 oracle 两段 dot 真相；`StringHelper.fileType` 归属保留并澄清；冻结面零改写；WI12 报告 + WI11 :125 + WI12 计划 Baseline 以 erratum 注记处置（:125 显式关闭，不 reopen——虚假前提）。
- F-2：`reverse_mapping_name` 按 ruling 14 双分支裁定补守卫（真 `split==2` 语义 / 显式 deliberate divergence——评审 delta 指定替换）+ 双分隔符判别向量（单测级 + 生成级）+ 改名/doc 区分同名异锚函数；冻结 4 `cli:convert` case 修复后字节级恒等复验。
- F-3：补齐 convert 对齐断言（悬空注释处，面值断言 + `x.a.b.xml`→`b.xml` 判别行 + F-1 真相注记）；bug note 计数勘误（13→12）+ 假声明句修正；ISS-0044 append-only 追记。
- F-4：decision-by-probe——类型化分类或 documented-acceptance，裁定与理由落本计划；冻结 case 值零改变。
- Lesson 晋级：「证伪/探针型结论冻结前必须附可执行（可重放）探针产物」落 lesson 12 增补或新 lesson + `open-ended-audit-prompt.md` 弱证明条款（± plan-audit-prompt.md）。
- 修复后九键门禁复跑不回退（RAW 按实际计数对账）；冷启动独立复审审计者复审 **pass** 后收口（复审直至通过循环）。

## Non-Goals

- convert 面任何行为修改（函数体零改动——本计划只修记录/声明面）。
- 任何 suite 镜像改动、新冻结 case、support-matrix 姿态改动。
- 冻结面改写：WI12 审计报告本体、WI9–WI12 计划 receipt 区域与已交付计划体（erratum 通道统一处置，ruling 3）。
- GenReverseMappings 单分隔符主形态与显式名去重守卫改写。
- driver_xpl D-6a/c/D-6d 其余映射行改造（除非 F-4 取类型化分支且自然受益——超范围即 Deferred）。
- WI14 复盘清理（deps WI13）。

## Task Route

- Type: `bug investigation` → `implementation-only change`（audit findings 修复 + 记录勘误）
- Owner Docs: `docs/architecture/nop-compatibility-scope.md`（§8/§8.3/§11.4）、`docs/architecture/nop-compat-suite.md`、`docs/architecture/nop-compatibility-and-parity-testing.md`、`docs/age-guides/audit-execution.md`、`docs/age-guides/lesson-writing.md`
- Skill Selection Basis: WI11 修复先例 + audit-execution.md 复审方法 + AGENTS 规则 9 晋级链

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-nop-dsl-compat`（branch `nop-dsl-compat`，自当期 main HEAD 分叉——首日显式确认/创建），主 checkout 不触碰；日志写 `docs/logs/{执行日}-nop-dsl-compat.md`。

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-30-10500-wi13-open-audit-findings-fix-plan.md` |

oracle 只读 checkout：`/Volumes/data2/app/nop-entropy-wt/nop-compat-migration` @ `cc59fa9a`（复核 xlib inline JS 与 `StringHelper.fileType` 只读直读）。无端口/数据库/密钥前置；`NOP_PG_LIVE_TESTS` 不设。

## Phase 1 — 语义探针（可重放产物）与实现形态 Decision

Targets: 本计划（探针记录 + Decision）、convert/exec/error 面（只读探针）、oracle checkout（只读）

- [x] Proof: F-1 真值探针**附可执行产物**（本计划方法论核心——落 worktree 内临时测试实跑后删除，RAW 输出原样粘贴）：`convert_file_type("x.a.b.xml")=="b.xml"`、`"a.orm.xml"=="orm.xml"`、`"d.x/f"==""`、`".xdef"=="xdef"` 判别行逐行复现；`git log --follow convert.mbt`（WI9 起零改动）实跑记录；虚假面清单逐面标注处置通道（fix-live / frozen-erratum，ruling 3）。
- [x] Proof: F-2 oracle body 对读——oracle xlib inline JS `reverseMappingName` 逐行实读（split/length==2 语义——空侧计入，无两侧非空检查）；MoonBit 现实现逐行对照；守卫形态 Decision：oracle 真 split 语义边界表（评审 P2-1 勘误——`"_to_a"`→`"a_to_"`、`"a_to_"`→`"_to_a"`、`"_to_"`→`"_to_"` 均**生成**退化名，非跳过）；裁定：真 `split==2` 语义（字节对齐 oracle）或 deliberate divergence（显式登记）；调用面穷举（`record_model.mbt` 内两处，均 private 同文件）。
- [x] Decision: F-4 实现形态裁定——(a) 类型化分类：探明 `PEval(String)` → 携带 enum 原因改造的消费者面全仓 grep 穷举（parse/error Display、exec 构造、exec_test/gen_test、runner driver 消费），评估冻结 case 值零改变可行性；(b) documented-acceptance rationale。两分支任取其一（ruling 6），含理由/alternatives/residual risk；取 (a) 则全 match 臂迁移清单落本计划。
- [x] Decision: lesson 晋级落点探针——lesson 12 增补 vs 新 lesson；prompt 落点 = `open-ended-audit-prompt.md`（弱证明条款）± `plan-audit-prompt.md`；按一事实一面规则裁定组合（三振复发：ISS-0013 → ISS-0045 → WI12 F-1）。
- [x] Proof: 规则探针结论（ruling 3/12）在案——WI11 :125 位于 `## Execution` receipt region（append-only）且 WI11 计划已 delivered；结论 = 不编辑 WI11 计划与 WI12 计划，关闭登记落本计划 `## Execution` 记录 + WI13 日志 erratum。

Exit Criteria:

- [x] F-1 真值探针 RAW 产物 + 虚假面分类清单在案（每面 fix-live / frozen-erratum 标注）。
- [x] F-2 守卫形态 Decision（**真 split 语义边界表**——空侧输入 oracle 生成退化名的勘误值 + 分支裁定）+ F-4 形态裁定 + lesson 落点裁定在案。
- [x] WI11 :125 / WI12 Baseline 关闭与勘误通道（erratum，不编辑 delivered 计划）探针结论在案。

## Phase 2 — F-1 LIVE 面修正 + F-2 守卫修复（含判别向量）+ F-3 断言 + F-4 落地

Targets: `modules/nop-record/src/convert/convert.mbt`、`convert_wbtest.mbt`、`record_model.mbt`（+ wbtest 向量）、`modules/nop-xdefs/src/check/check_wi3_test.mbt`、`nop-compat/runner/`（仅 F-4 类型化分支时）、`docs/logs/{执行日}-nop-dsl-compat.md`

- [x] Fix: F-1 LIVE 面——`convert.mbt` docstring 如实描述 oracle 两段 dot 语义（basename 末两个 dot 规则；`StringHelper.fileType` 投影归属**保留**并补「与 validate face `model_file_type` 同 oracle 语义」）；`convert_wbtest.mbt:22` 测试名去 "first-dot"（如实命名）；`check_wi3_test.mbt:600` 注释改「oracle 两段语义（与 convert 面同语义，WI12 F-1 勘误）」。**函数体零改动**。
- [x] Fix: F-2 守卫——`record_model.mbt` 本地函数按 Phase 1 裁定补守卫（真 split==2 分支：退化名按 oracle 生成；divergence 分支：两侧非空且登记差异）；按 ruling 14 改名（如 `xlib_reverse_mapping_name`）+ doc 显式区分两个 oracle 锚（本函数 = xlib inline JS；`mapping/mapping_config.mbt` 同名 = `StringHelper.reverseMappingName` 包前缀语义）。
- [x] Add: F-2 判别向量——单测级：`a_to_b_to_c` → `None`、`x_to_y` → `Some("y_to_x")`（不变面）+ 边界行按 Phase 1 裁定钉值（真 split 语义分支：`"_to_a"`→`Some("a_to_")` 等退化值；divergence 分支：→`None` + 登记差异）；生成级：含双分隔符名的模型经生成循环后无反向 mapping 追加（计数断言）。
- [x] Add: F-3 对齐断言——`check_wi3_test.mbt` 悬空注释处补齐：≤2 dot 巧合集面值断言（`demo.record-mappings.xml`→`record-mappings.xml`、`out.record-mappings.yaml`→`record-mappings.yaml`、`out.yaml`→`yaml`、`code-semantics.xdef`→`xdef`——convert 冻结行为值）+ `x.a.b.xml`→`b.xml` 判别行 + F-1 真相注记（两 face 同 oracle 语义）。
- [x] Fix（条件，F-4 类型化分支）: PEval 携带 enum 原因 + 全 match 臂迁移 + runner 映射改键类型——冻结 case expected 值零改变；documented-acceptance 分支则本项 no-op 以 Decision 记录为准。
- [x] Proof: `moon test -p nop-record`（convert 向量 + 新判别向量）与 `moon test -p nop-xdefs`；`nop-compat/runner` 成员级（冻结 4 `cli:convert` 形镜像 + xpl D-6b case）全绿；`moon check --deny-warn` + `moon fmt --check` exit 0；**冻结 expecteds 字节级复验**——`convert_wbtest` bytes-exact 断言原样绿 + `report-cli`/`digest-consistency` exit 0。

Exit Criteria:

- [x] LIVE 面虚假声明 grep 零残留（`first-dot`/「首 dot」于 convert 声明面全仓 grep 仅剩冻结面与 erratum 注记命中，逐命中分类在案）。
- [x] `a_to_b_to_c` 不再生成反向映射；单分隔符面零漂移（冻结 4 case 字节恒等 + 既有向量全绿）。
- [x] F-3 对齐断言落位；F-4 分支落地或 Decision no-op 记录。
- [x] `docs/logs/` 更新（prose 零完整 hash）；owner-doc「No owner-doc update required」判定在案（预期无需——§8.3 无行号引用、§8 convert 规则行核对）。

## Phase 3 — erratum 族 + lesson 晋级落地

Targets: `docs/bugs/2026-12-30-wi11-model-file-type-two-dot.md`、`docs/issues/ISS-0044-*`（append-only 追记）、`docs/lessons/12-…`（或新 lesson）、`docs/skills/common/open-ended-audit-prompt.md`（± `plan-audit-prompt.md`）、`docs/logs/{执行日}-nop-dsl-compat.md`（erratum 注记）

- [x] Fix: bug note LIVE 修正——:8「首 dot 语义…与 oracle 分歧」句更正为两段语义真相（附 WI12 报告 erratum 指针）；:16「13 条回归向量」→ 实计 12 断言；通读全文无残余假声明。
- [x] Add: ISS-0044 append-only 追记——「## 追记 N（2026-12-30 WI13）」格式：bug-note/WI12 计划 Baseline 计数转写两实例（13 vs 12），引用本计划 carrier；不改动既有追记。
- [x] Add: lesson 晋级（Phase 1 裁定落点）——「证伪/探针型结论冻结前必须附可执行（可重放）探针产物」规则落 lesson 12 增补（一手实测族同源扩展）或新 lesson；并在 `open-ended-audit-prompt.md` 弱证明条款（探针声明冻结须附可重放产物，[x] 证明行不可复现即 weak proof）与/或 `plan-audit-prompt.md` 补对应审查条款；age-docs 三检过。
- [x] Proof: erratum 面核验——WI12 审计报告、WI9–WI12 计划本体 `git diff` 零改动；ISS-0044 仅追加（结构实证）；age-docs 三检 + `check-docs-garbled --blocking` exit 0。

Exit Criteria:

- [x] bug note / ISS-0044 追记 / WI11-WI12 erratum 登记 / lesson+prompt 晋级四项全部落位，冻结与 delivered 计划面字节未动。
- [x] erratum 注记入 WI13 日志条目（WI12 报告 + WI11 :125 + WI12 Baseline 三处处置各一条；prose 零完整 hash）。

## Phase 4 — 全门禁复跑 + 冷启动复审直至通过（收口循环）

Targets: 本计划（Verification/Closure 回执）、`docs/logs/{执行日}-nop-dsl-compat.md`（收口条目）

- [x] Proof: 九键门禁全跑（RAW 尾行原样粘贴；RAW 计数按 ruling 13 处置——实际计数 + `check-test-counts.mjs <实际计数>` 对账 exit 0；`report-cli` 再生 latest.json diff 为空；`digest-consistency`、`check-support-matrix`、age-docs 三检、`plan-check` 全 exit 0）。
- [x] Add: 记录注记评估——(a) bug note：F-1/F-2 处置是否需新 note 或并入既有 erratum；(b) lesson：晋级已落 Phase 3，评估是否再增补；结论（含负面）入收口日志条目。
- [x] Follow-up（promotion trigger = 九键全绿、Phase 1–3 exit criteria 全 [x]）: coordinator 派发**冷启动独立复审审计者**（`dispatch audit` 行落 `## Closure`；身份排除：本计划 executor/drafter/reviewer/closure-auditor + WI1–WI12 全部 actor——含 dsl-wi10-deep-auditor、dsl-wi11 五元组、dsl-wi12-planner/plan-reviewer/open-auditor）对修复面复审——审计对象 = F-1 LIVE 修正 diff + F-2 守卫 diff（冻结 expecteds 字节复验）+ F-3 断言/勘误 + F-4 Decision + lesson 晋级 + 九键 RAW；复审 `accepted`（回执行**无 `findings=` 字面 token**——ruling 9）→ 收口；复审 findings → 回本计划修复循环，**直至复审 pass**；需人类裁决项转 `docs/issues/` 或显式阻塞。
- [x] Proof: `plan-check` exit 0 + `node tools/check-plan-receipt-format.mjs` exit 0（每次回执编辑后复跑）；收口日志条目落位。

Exit Criteria:

- [x] 九键全绿不回退（RAW 按实际计数对账）；复审审计者 accepted 回执在案（同 id 配对、互异 actor、身份排除全 WI1–WI12）；coordinator 勾选 roadmap WI13 checkbox。
- [x] findings-without-carrier = 0（4/4 闭合 + lesson 晋级项落地）；payload 卫生复核。

## Execution

- Executor: dsl-wi13-executor
- （executor-of-record：dsl-wi13-executor，冷启动独立子代理——裸行后附注沿 WI6 先例。）

### Phase 1 — 探针 RAW 产物与 Decision（2026-12-30）

**P1-a F-1 真值探针（可重放）**：worktree 内临时测试 `modules/nop-record/src/convert/wi13_probe_wbtest.mbt`（实跑后删除）逐行复现判别行，RAW 输出原样：

```
PROBE-OK convert_file_type 6 rows all pass
Total tests: 53, passed: 53, failed: 0.
```

判别行全部通过：`convert_file_type("x.a.b.xml")=="b.xml"`、`"a.orm.xml"=="orm.xml"`、`"d.x/f"==""`、`".xdef"=="xdef"`（真两段 dot 语义）；巧合行 `demo.record-mappings.xml`→`record-mappings.xml`、`out.yaml`→`yaml`。`git log --follow modules/nop-record/src/convert/convert.mbt` 实跑：仅 `911ff8e feat(compat): cli.convert channel compat…（dsl-compat WI9）` 一个 commit——WI9 起零改动，实现在案。

**虚假面分类清单（ruling 3）**：

| 面 | 通道 |
| --- | --- |
| `convert.mbt:18-20` docstring「FIRST dot」 | fix-live |
| `convert_wbtest.mbt` 测试名「first-dot」 | fix-live |
| `check_wi3_test.mbt:600/:606` 「convert 首 dot 语义」「首 dot 边界」注释 | fix-live |
| `docs/bugs/2026-12-30-wi11-model-file-type-two-dot.md:8` 假声明句（:16 计数） | fix-live（bug note = 可更正 LIVE 记录） |
| WI12 计划 Baseline「首 dot」表述 + 「13 回归向量」 | frozen-erratum（delivered 计划体不编辑） |
| WI11 计划 :125 residual risk（虚假前提） | frozen-erratum + 显式关闭（不 reopen，ruling 12） |
| WI12 审计报告本体 | frozen（零触碰） |

**P1-b F-2 oracle 直读**：oracle checkout `nop-kernel/nop-record-mapping/src/main/resources/_vfs/nop/record/xlib/record-mapping-gen.xlib` :31-39 逐行实读——`split('_to_')` 后 `parts.length == 2` 才返回 `parts[1] + '_to_' + parts[0]`，否则 null；JS split 空**侧计入**。生成循环（:22-29）`name.contains('_to_')` 门 + `reverseName && !explicitNames.contains(reverseName)` 去重。真语义边界表（oracle 字节值）：

| 输入 | parts | oracle 产物 |
| --- | --- | --- |
| `x_to_y` | `["x","y"]` | `"y_to_x"` |
| `a_to_b_to_c` | `["a","b","c"]`（length 3） | `null`（不生成） |
| `_to_a` | `["","a"]` | `"a_to_"`（退化名**生成**） |
| `a_to_` | `["a",""]` | `"_to_a"`（退化名**生成**） |
| `_to_` | `["",""]` | `"_to_"`（退化名**生成**） |
| `""`（ falsy） | — | `null` |
| `plain_to` / `to` | length 1 | `null` |

MoonBit 现实现（`record_model.mbt:320-341`）以 `idx<=0 || idx+4>=len` 拒绝——对 `_to_a`/`a_to_`/`_to_` 与 oracle **分歧**（现实现 None，oracle 生成退化名）。调用面穷举：本文件仅两处（:140 生成循环 mapping 名、:356/:365 field mapping/itemMapping），均 private 同文件。

**Decision F-2（分支选择）：真 `split==2` 语义**（字节对齐 oracle，退化名按 oracle 生成）。Rationale：本 port 的 parity 纪律 = oracle 语义忠实（convert IS oracle 语义面同族）；现冻结 4 case 与全部既有向量均单分隔符名（零现交付触发），修正后单分隔符面零漂移（`x_to_y`→`Some("y_to_x")` 不变、`a_to_b_to_c` 两分支同为 None——两侧非空守卫恰在多分隔符上与 oracle 同值）。实现 = 首个 `_to_` 切分 + 切分点后无第二次出现（等价 parts.length==2），空名 None（oracle falsy 门）。按 ruling 14 改名 `xlib_reverse_mapping_name` + doc 区分两 oracle 锚（本函数 = xlib inline JS split 语义；`mapping/mapping_config.mbt:155` 同名 = `StringHelper.reverseMappingName` 包前缀语义，不动）。Alternatives：(a) 保留两侧非空 + deliberate divergence 登记——被「oracle 忠实优先、现零触发、无成本」否决。Residual risk：退化反向名进入生成循环后经 `contains_str(names, …)` 去重与 expected bytes 面可见——生成级判别向量（双分隔符名模型）钉定无追加。

**Decision F-4（分支选择）：documented-acceptance**（不改类型化）。消费者面穷举（全仓 grep `PEval`，RAW）：`nop-xpl/src/parse/error.mbt:11` 定义 `PEval(String)`（suberror 携带消息串）+ :22/:33 Display 归一；构造面 `nop-xpl/src/exec/exec.mbt` 15 处 raise（求值/循环/插值/scalar 门消息）；消费面 `nop-xpl/src/exec/exec_test.mbt:17/:220`、`nop-xpl/src/gen/gen_test.mbt:69/:77`；同型异域 `nop-xpath/src/path/path.mbt:18/:99/:131/:258` + `path_test.mbt:81/:83/:238-249` + `xt/rule.mbt:347` + `xt_test.mbt:304`；runner 消费 `nop-compat/runner/driver_xpl.mbt:80-85`（D-6b `msg.contains("EBadCallTarget")` 键）+ `driver_xpl_tests.mbt:139`（D-6d EDivZero 负例门控）。Rationale：类型化分类需改 `XplError`/`XPathError` 两个跨 6 包公共 suberror 携带 enum 原因 + 全部上述 match 臂迁移（约 30+ 臂），而冻结 case 可观察值（消息串、错误码、exitCode）在两分支下**零改变**——类型化无现交付可观察收益，且 Deferred 节已裁决 D-6a/c/D-6d 其余映射行 watch-only。键策略 `msg.contains("EBadCallTarget")` 的失败模式 = 上游消息文本漂移——已由 D-6d 负例（非 EBadCallTarget PEval 无码）+ 冻结 case 双向断言门控；owner doc §11.4 已披露。Residual risk：上游消息措辞改变会静默改变分类键——reopening event = evaluator 消息形态收敛改造（与 Deferred 同锚）。Alternatives：(a) 类型化迁移——被「零可观察收益 + 跨 6 包膨胀 + 冻结面零改变」否决。

**Decision lesson 晋级落点**：lesson **12 增补**（同一手实测族——「证据取一手实测」的第三类扩展：证伪/探针型结论冻结前必须附可执行可重放探针产物；不另立新 lesson，一事实一面）；prompt 落点 = `open-ended-audit-prompt.md` weak-proof 子条款（探针声明冻结须附可重放产物）**不含** `plan-audit-prompt.md`（plan 审查已由三实审轮次实证覆盖 oracle 直读证伪路径——round-1 P2-1 即此路径成功案例，无新复发证据支持第二 prompt 面）。三振复发链在案：ISS-0013 → ISS-0045 → WI12 F-1。

**P1-e erratum 通道确认（ruling 3/12 探针）**：WI11 计划 :125 位于其 `## Execution` receipt region（已 delivered 计划体）；WI12 计划 Baseline :16 同句转写「13 回归向量」（实计 12）。结论 = 两计划体均不编辑；WI11 :125 显式关闭（虚假前提——convert 语义假声明所致 residual risk 不存在）+ WI12 Baseline 勘误登记落本计划 `## Execution` 本节 + WI13 日志 erratum；WI12 审计报告本体零触碰。

### Phase 2 — 修复落地记录（2026-12-30）

- F-1 LIVE：`convert.mbt` docstring 两段 dot 真相 + StringHelper.fileType 归属保留 + validate face 同语义注记；`convert_wbtest.mbt` 测试名去 first-dot；`check_wi3_test.mbt` 注释勘误 + F-3 对齐断言补齐。函数体零改动。
- F-2：`record_model.mbt` 本地函数改名 `xlib_reverse_mapping_name` + 真 split==2 守卫（退化名生成）+ 判别向量（单测级 + 生成级计数断言）。冻结 4 `cli:convert` case 字节复验绿。

## Independence Record

- Plan author: dsl-wi13-planner · Plan review: dsl-wi13-plan-reviewer（三轮：needs-changes→needs-fixes→pass）· Executor: dsl-wi13-executor · 复审审计者: dsl-wi13-fix-auditor（冷启动，排除 WI1–WI13 全部 actor；复审即收口审计——修复循环 WI 惯例）· Closure audit: dsl-wi13-fix-auditor

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-10500-wi13-open-audit-findings-fix-plan-1-1afe2be1 to dsl-wi13-plan-reviewer
- 2026-12-30：iteration 1，共识 needs-changes #review-20261230-2026-12-30-10500-wi13-open-audit-findings-fix-plan-1-1afe2be1
  （needs-changes：P2-1 F-2「两侧非空 ⇔ parts.length==2」等价声明与 oracle xlib 实读相反（空侧输入 oracle 仍生成退化反向名，xlib :31-40 直读）——Phase 1 Decision/Phase 2 向量须改为真 split 语义或显式登记 deliberate divergence；3 minor 同轮可折叠。其余全维核实忠实。P2-1/minor-1/2/3 已全部折叠：ruling 14 与 Baseline/Phase 1/Phase 2/Exit 均改真 split 边界语义勘误 + deliberate-divergence 双分支；Baseline F-3 措辞改「同句转写同样 13（实计 12）」；「两侧非空」在 Decision 显式勘误。）
- dispatch review #review-20261230-2026-12-30-10500-wi13-open-audit-findings-fix-plan-2-1afe2be1 to dsl-wi13-plan-reviewer
- 2026-12-30：iteration 2，共识 needs-fixes #review-20261230-2026-12-30-10500-wi13-open-audit-findings-fix-plan-2-1afe2be1
  （needs-fixes：P2-1 主体已忠实折叠，唯 :26/:70/:86 三行残留旧「两侧非空=oracle 等价」措辞且 :86 预钉 None 分支会覆盖 Phase 1 双分支裁定——按评审给出的精确替换语义改毕即可通过，无需第三轮全审。）
- dispatch review #review-20261230-2026-12-30-10500-wi13-open-audit-findings-fix-plan-3-1afe2be1 to dsl-wi13-plan-reviewer
- 2026-12-30：iteration 3，共识 pass #review-20261230-2026-12-30-10500-wi13-open-audit-findings-fix-plan-3-1afe2be1
  （delta pass：:26/:70/:86 三行按评审替换语义改毕——Goals 双分支裁定、Phase 1 oracle 读法勘误、Phase 2 不预钉分支；残留「两侧非空」命中均为 divergence 分支/勘误注记/receipt prose 合法用途；P2-1 全链闭合，全计划可执行。评审方按 guide 于接受时翻 status → active。）

## Verification

- pass moon-check wi13-fix-g1 exit=0 payload=a88ee6da27f233e236f1078f6d46818a5eec8812f0d2a4feecf29478726caa15
- pass moon-check-all wi13-fix-g2 exit=0 payload=a88ee6da27f233e236f1078f6d46818a5eec8812f0d2a4feecf29478726caa15
- pass moon-fmt wi13-fix-g3 exit=0 payload=a88ee6da27f233e236f1078f6d46818a5eec8812f0d2a4feecf29478726caa15
- pass moon-test-all wi13-fix-g4 exit=0 payload=a88ee6da27f233e236f1078f6d46818a5eec8812f0d2a4feecf29478726caa15
- pass digest-consistency wi13-fix-g5 exit=0 payload=a88ee6da27f233e236f1078f6d46818a5eec8812f0d2a4feecf29478726caa15
- pass report-cli wi13-fix-g6 exit=0 payload=a88ee6da27f233e236f1078f6d46818a5eec8812f0d2a4feecf29478726caa15
- pass check-support-matrix wi13-fix-g7 exit=0 payload=a88ee6da27f233e236f1078f6d46818a5eec8812f0d2a4feecf29478726caa15
- pass age-docs wi13-fix-g8 exit=0 payload=a88ee6da27f233e236f1078f6d46818a5eec8812f0d2a4feecf29478726caa15
- pass plan-check wi13-fix-g9 exit=0 payload=a88ee6da27f233e236f1078f6d46818a5eec8812f0d2a4feecf29478726caa15
- payload a88ee6da27f233e236f1078f6d46818a5eec8812f0d2a4feecf29478726caa15 base=609b3e335ccb086b63525be684d5729635866654 paths=["docs/bugs/2026-12-30-wi11-model-file-type-two-dot.md","docs/issues/ISS-0044-test-count-transcription-recurrence.md","docs/lessons/12-evidence-must-be-probed-primary-source.md","docs/logs/2026/12-30-nop-dsl-compat.md","docs/plans/nop-dsl-compat/2026-12-30-10500-wi13-open-audit-findings-fix-plan.md","docs/skills/common/open-ended-audit-prompt.md","modules/nop-datav/src/dict/dict.mbt","modules/nop-record/src/convert/convert.mbt","modules/nop-record/src/convert/convert_wbtest.mbt","modules/nop-record/src/convert/record_model.mbt","modules/nop-record/src/convert/record_model_wbtest.mbt","modules/nop-xdefs/src/check/check_wi3_test.mbt"]
- NOTE: 九键 RAW 尾行原样（lesson 09 规则 1）：`moon test --target all` wasm `Total tests: 2476, passed: 2476, failed: 0.` · wasm-gc `Total tests: 2419, passed: 2415, failed: 0, unsupported: 4.` · js `Total tests: 2421, passed: 2421, failed: 0.` · native `Total tests: 2481, passed: 2479, failed: 0, unsupported: 2.`（基线 f42cd6f 2474/2413+4/2419/2477+2 → 均匀 +2 测试块 = record_model_wbtest 两个新判别测试，ruling 13 预期漂移；`check-test-counts.mjs 2476,2419,2421,2481` exit 0）；report-cli 再生后 `git status nop-compat/reports/` 零改动（latest.json 字节恒等）；check-support-matrix（3 参形 + --report）exit 0；digest-consistency / age-docs 三检 / check-log-order / plan-check / check-plan-receipt-format 全 exit 0。

## Closure

- dispatch audit #audit-20261230-2026-12-30-10500-wi13-open-audit-findings-fix-plan-1-71c94e08 to dsl-wi13-fix-auditor
- accepted #audit-20261230-2026-12-30-10500-wi13-open-audit-findings-fix-plan-1-71c94e08: 复审 FIX AUDIT VERDICT pass（4 项审核发现全闭合；九键门禁复审者本机原始结果（RAW）实跑逐位一致 wasm 2476/2476·2415+4·2421/2421·2479+2；F-2 oracle xlib 直读逐行对齐 + 退化边界三行按真 split 语义钉定；冻结 4 cli:convert bytes-exact 零漂移字节级实证；错误修正族零触碰（WI12 报告/WI9–WI12 计划体 diff 为空）；经验教训 12 增补 + 开放式审核提示词弱证明子条款落位；payload 3afdb0ec…（时点）12 路径双跑复现；身份排除零匹配）payload=a88ee6da27f233e236f1078f6d46818a5eec8812f0d2a4feecf29478726caa15 ownership=whole-files
- （复审小问题 2 项移交 WI14 复盘清理：套件检查 README 两处同族「第一点」声明（套件镜像冻结面，错误修正分类注记或随下次套件变更轮修正）；convert/README.mbt.md 旧函数名残留。）

## Deferred But Adjudicated

### F-4 类型化分类残余面（D-6a/c/D-6d 其余映射行）

- 分类：`watch-only residual`
- 未阻塞结项的原因：F-4 裁定只覆盖 D-6b 分类键；其余映射行的类型化改造在冻结 case 门控在案的前提下无现交付触发。
- 需要后续计划：`no`（reopening event：evaluator 消息形态收敛改造时同轮演进）
