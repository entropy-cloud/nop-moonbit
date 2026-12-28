---
status: active
mission: nop-engine-compat
work-item: WI1
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-6400-wi1-engine-rule-compat-plan nop-rule 外部契约扩展（rule 模型/决策树矩阵 DSL/谓词三层降级兼容）

> Source: `docs/roadmaps/nop-engine-compat-roadmap.md` WI1；Owner: `docs/moonbit-guide/05-nop-platform/rule-engine.md`
> Related: deps nop-engines-formats WI1 ✓ + parity-acceptance WI1 ✓；Deliverable：rule 兼容证据 + **扩展已交付 `modules/nop-rule/`** 模型加载/求值契约 + `dsl` surface `rule` driver 落位。评审须逐文件锚上游（rule 模型/求值语义）。

## Current Baseline

- moon.work 62 members；runner adapter 循环 WI1 ✓（Driver trait/registry/闭包槽）；dsl-compat WI1 先例形（契约扩展+driver 测试落 runner+宿主注入闭包）。
- 契约锚（探针 path@commit，ISS-0045 形 40 字符 pin）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/` @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（nop-rule 源——评审者探明 rule 模型/决策树/矩阵/谓词降级/聚合权重/钩子/复合键逐文件引用）。
- 已交付 `modules/nop-rule/`（src/tree 12 + src/matrix 13 = **25 test 块**，原记"25/28"为笔误）：评审者对账既有面 vs 增量（见下三条）。
  - 探针祖先已验：`git merge-base --is-ancestor 5b0e96ca2489… HEAD` = true（checkout HEAD `4d7034d038`）。
  - **closed adjudication (a) 上游逐文件锚**（全部 path @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，前缀 `nop-rule/nop-rule-core/src/main/java/io/nop/rule/core/`）：
    - 谓词三层降级 + `-`/空=ALWAYS_TRUE：`expr/RuleExprParser.java:41-53`（empty/`-`→Literal true；裸值自动比较 `varName == value`；运算符简写 ruleExpr/restRuleAndExpr/restRuleOrExpr；兜底 `super.parseExpr`=完整 XLang）；`<expr>` 包装/ALWAYS_TRUE 回退 = `model/compile/FilterBeanToPredicateTransformer.java:69,134,151` + `model/compile/RuleModelCompiler.java:97`。
    - 树/矩阵求值与缺格：`model/RuleDecisionTreeModel.java:21,31`、`model/RuleDecisionMatrixModel.java`、`model/compile/RuleModelCompiler.java:123-129`（空值表达式→`IEvalAction.NULL_ACTION`）、`:137`（multiMatch 推导）、`:150`（缺格 cell→`outputs[i][j]=NULL_ACTION`）、`:157`（ExecutableMatrixRule 装配）。
    - first-match/multi-match：`execute/RuleDecider.java:31-121`、`execute/ExecutableRule.java:32-88`（!multiMatch 首中即返）、`execute/ExecutableMatrixRule.java:18-36`（multiMatch 笛卡尔积）。
    - 聚合/权重/NULL_ACTION：`model/RuleAggregateMethod.java`（8 值含 `weighted_avg`:29）、`execute/NormalizeOutputExecutableRule.java:84-158`（weightName 取权重、weighted_avg 权重和、缺权重默认 1.0）。
    - 钩子：`execute/DecoratedExecutableRule.java:16-36`（beforeExecute 前置；afterExecute 无论是否命中都执行——rule.xdef 契约）。
    - 复合键与执行日志：`nop-rule-dao/.../entity/_gen/_NopRuleDefinition.java:29-34`（`ruleName`+`ruleVersion`）；trace/日志面 = `execute/TraceVarsExecutableRule.java:11-23`（`isCollectLogMessage`+traceVars）+ `execute/RuleManager.java:21`（`IRuleManager`）。
    - Excel 规则源：`excel/RuleTableModelParser.java:286,388,422`（`-`/blank 单元格语义）+ `excel/RuleModelHelper.java`；DSL 装载 = `model/compile/RuleDslModelLoader.java`。
  - **closed adjudication (b) 已交付 vs 增量**：不重做——`Predicate` 三层（含 `OExpr` 经 nop-xlang 兜底，tree/pkg.generated.mbti:47,61）、`execute_tree`/`match_leaves`(multi)、`execute_matrix`、`AggregateMethod` 8 值含 AggWeightedAvg、`normalize` 权重聚合（matrix/pkg.generated.mbti）。纯增量：①Excel 结构化行列投影语义（`-`/blank 缺格映射）；②缺格→NULL_ACTION 显式面；③`beforeExecute`/`afterExecute` 钩子面（注入闭包；afterExecute 恒执行语义）；④`ruleName`+`ruleVersion` 复合键 + 执行日志/trace 可观察面（交付源 grep `ruleName|ruleVersion` 零命中——全为增量）；⑤dsl `rule` driver + 兼容证据。
  - **closed adjudication (c) dsl-surface rule 契约现实**：`nop-compat/suite/suite.json:24-56` 声明 dsl 契约仅 xdef/xdsl/xmeta/xlang/xpl/orm/api-model——**无 `rule` 契约**（无 `drivers/dsl/rule.md`、无 `cases/dsl/rule`；异于 ndsl1 时 `config:bootstrap` 已声明）。故本 WI 不修改 suite manifest（不扩 suite.json/不加 rule.md/不加 case 目录——共享面最小化）；兼容证据落位 = runner Driver trait 注册 + `nop-compat/runner` driver 测试（对照上游语义断言）+ `modules/nop-rule` 契约测试；manifest 声明缺口记入 `## Deferred But Adjudicated`，执行者不得在本 WI 私自补齐。
  - **closed adjudication (d)**：Excel 规则源 = MoonBit 侧只接结构化行列投影（行/列维度标签 + 单元格文本，`-`/blank 语义按 RuleTableModelParser:286,388,422）；真实 xlsx 解析 = 宿主注入。

## Goals

- 扩展 `modules/nop-rule/`（不新建 module）：
  - 内置 rule 模型加载契约（决策树/矩阵 DSL 键控面）；Excel 规则源投影（结构化行列语义，真实 Excel=宿主注入）。
  - 谓词三层降级（自动比较/运算符简写/完整 XLang 注入闭包）与输出表达式；first-match/multi-match/`ALWAYS_TRUE`/`-` 空条件兜底；聚合/权重/缺格/NULL_ACTION 语义。
  - `beforeExecute`/`afterExecute` 钩子面（XPL=注入闭包投影）；`ruleName`+`ruleVersion` 复合键与执行日志可观察面。
  - `dsl` surface `rule` driver（runner Driver trait 注册）+ 兼容证据 case。
- 发布要件：INV、README 更新（保真/降级表：Excel 解析/XPL 引擎=宿主注入）、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实 Excel 解析/XPL 求值引擎（宿主）；其它 surface driver；UI。
- suite manifest `dsl:rule` 契约声明（suite.json/`drivers/dsl/rule.md`/case 目录）——见 Current Baseline (c)。

## Task Route

- Type: `implementation`（扩展既有 module：rule 契约 + adapter driver）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-rule && moon test --target all` |
| `moon-info` | `cd modules/nop-rule && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-29-6400-wi1-engine-rule-compat-plan.md` |

## Phase 1 — 契约扩展 + driver + 全树验证

Targets: `modules/nop-rule/**`, `nop-compat/runner/**`（rule driver 新文件）, owner doc 状态同步, 本计划

- [x] Add: 模型加载/求值契约扩展 + driver 注册 + 测试 + README/INV 更新。
- [x] Add: 增量按对账节①-⑤落位（Excel 投影/NULL_ACTION 缺格/双钩子/复合键+日志面/dsl rule driver），不重做已交付 tree/matrix 面；driver 仅经 runner Driver trait 注册（不触碰 suite.json）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 契约面就位、driver 注册、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- payload f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8 base=56e1b65095c8fcc4d156764457b6d756f5e53f66 paths=["docs/logs/2026/12-29.md","docs/plans/nop-engine-compat/2026-12-29-6400-wi1-engine-rule-compat-plan.md","modules/nop-rule/README.mbt.md","modules/nop-rule/src/model/README.mbt.md","modules/nop-rule/src/model/model.mbt","modules/nop-rule/src/model/model_cases.mbt","modules/nop-rule/src/model/moon.pkg","moon.mod","nop-compat/runner/driver_rule.mbt","nop-compat/runner/driver_rule_tests.mbt","nop-compat/runner/moon.pkg"]
- pass moon-check exec-neng1-1-1 exit=0 payload=f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8
- pass moon-check-all exec-neng1-1-2 exit=0 payload=f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8
- pass moon-fmt exec-neng1-1-3 exit=0 payload=f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8
- pass moon-test-all exec-neng1-1-4 exit=0 payload=f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8
- pass moon-test-member exec-neng1-1-5 exit=0 payload=f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8
- pass moon-info exec-neng1-1-6 exit=0 payload=f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8
- pass age-docs exec-neng1-1-7 exit=0 payload=f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8
- pass plan-check exec-neng1-1-8 exit=0 payload=f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8
- pass check-log-order exec-neng1-1-9 exit=0 payload=f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8
- pass check-test-counts exec-neng1-1-10 exit=0 payload=f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8

（RAW 尾行：wasm 1898 passed 1898 failed 0 · wasm-gc 1859 passed 1855 failed 0 unsupported 4 · js 1861 passed 1861 failed 0 · native 1903 passed 1901 failed 0 unsupported 2——对 WI1 基线 1872/1833=1829+4/1835/1877=1875+2 均匀 +26 = 本执行者 +17（nop-rule/model 11 + runner driver_rule 6）+ 并行执行者 ndb1 dialect-matrix +9，零回退；check-test-counts 新基线 1898,1859,1861,1903 exit 0。并行漂移注意：ndb1 在 `nop-compat/runner` 同期落 dialect_matrix*.mbt 三文件，门禁运行期间其文件在途短暂红一次（dialect fixture pinnedCommit），终态全绿——与本执行者文件零交集。）

## Independence Record

- Plan author: lead · Plan review: neng1-plan-reviewer · Executor: neng1-executor · 复审: neng1-reverifier · Closure audit: neng1-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261229-6400-wi1-engine-rule-compat-plan-1-8f21c6e4 to neng1-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-6400-wi1-engine-rule-compat-plan-1-8f21c6e4
  （冷启动独立评审者亲写封闭裁决 (a)-(f) 入计划并就地修正：(a) 上游逐文件锚钉定于 Current Baseline（RuleExprParser.java:41-53 三层降级+`-`/空 ALWAYS_TRUE、FilterBeanToPredicateTransformer.java:69/134/151、RuleModelCompiler.java:97/123-129/137/150/157、RuleDecisionTreeModel.java:21/31、RuleAggregateMethod 8 值、NormalizeOutputExecutableRule.java:84-158 权重、RuleDecider.java:31-121/ExecutableRule.java:32-88/ExecutableMatrixRule.java:18-36 首中/笛卡尔、DecoratedExecutableRule.java:16-36 afterExecute 恒执行、_NopRuleDefinition.java:29-34 复合键、TraceVarsExecutableRule.java:11-23+RuleManager.java:21 日志面、RuleTableModelParser.java:286/388/422+RuleModelHelper.java Excel、RuleDslModelLoader.java）；(b) 已交付 vs 增量对账钉定——tree 12+matrix 13=25 test 块（修正"25/28"笔误），Predicate 三层/execute_tree/match_leaves/execute_matrix/AggregateMethod/normalize 不重做，纯增量=Excel 投影+NULL_ACTION 缺格+双钩子+复合键/日志面+driver；(c) suite.json 无 `dsl:rule` 契约（异于 ndsl1 时 config:bootstrap 已声明）→ 本 WI 不触碰 suite manifest，证据形改为 runner driver 测试+module 契约测试，manifest 声明入 Deferred；(d) Excel=结构化行列投影、真实 xlsx=宿主；(e) 排除面确认（宿主 Excel/XPL、其它 surface driver、UI、manifest 声明）；(f) 工作量裁决=单一 work item 不拆分：增量集中于 nop-rule 一模块+runner driver 一包，与 ndsl1 同量级，phases 1-2 两相就序。keys/Non-Goals/Independence（neng1-* 五方互异，全树无冲突命名）/probe pin（祖先已验 `merge-base --is-ancestor`=true）/Verification placement note（执行者 pass 行置 ## Verification 内）均就序。）

## Execution

- Executor: neng1-executor

2026-12-29（iteration 1，cold-start 执行）：按封闭裁决 (a)-(f) 落位增量①-⑤，不重做已交付 tree/matrix 面。

- 增量①②④：新包 `modules/nop-rule/src/model/`（INV-R3，11 test 块）——`RuleKey{rule_name,rule_version}` 复合键（`_NopRuleDefinition.java:29-34`）+ `RuleManager` 复合键注册/装载（重复/缺失 = 类型化 Err）+ `project_cell`/`project_rule_table` 结构化行列投影（`-`/空白/缺失 → `CellMissing`，`RuleTableModelParser.java:286,388,422`）+ `null_action_outputs` 缺格显式面（空输出列表 = NULL_ACTION 跳过，`RuleModelCompiler.java:150`）+ `matrix_cells_from_projection`（宿主注入闭包把文本编译为矩阵单元表）+ `execute_decorated` 双钩子（before 前置、after **恒执行**——未命中路径测试钉定，`DecoratedExecutableRule.java:16-36`）+ `RuleExecContext`（collect_log 门控 log + record trace，`TraceVarsExecutableRule.java:11-23`）。真实 xlsx/DSL 装载/XPL = 宿主注入（闭裁决 (c)/(d)）。
- 增量⑤：`nop-compat/runner/driver_rule.mbt`——`RuleDriver` 实现 runner `pub trait Driver`（supports 闭集 `rule.execute-tree`/`rule.execute-matrix`/`rule.hooks`/`rule.rule-key`；语义 = 构造期注入四路闭包，本包零重实现）。`driver_rule_tests.mbt`（6 test 块）：supports 门（错 surface/feature/action 全 Err）、树 first-match 投影、矩阵缺格 NULL_ACTION（命中无输出）、双钩子恒执行（after_on_miss）、复合键+日志门控、**INV-WI1-R1 负例钉定**——suite fixture 无 `dsl:rule` 契约时 `DriverRegistry::register` 拒绝（闭裁决 (c)：dsl:rule 非 suite manifest 声明契约，driver 测试直接驱动 Driver trait + dispatch 合成 case；不改 suite.json/registry_generated/embed，manifest 声明留 Deferred）。
- moon.pkg additive：runner 加 `nop-core/value` + `nop-rule/{tree,matrix,model}` 三包 import；根 `moon.mod` 加 `entropy-cloud/nop-rule@0.1.0`（nop-config 先例必需面——共享文件最小 additive 编辑，超初步 touch surface 一项，无语义冲突）。
- README/INV：nop-rule 根 README 包布局/保真降级表/测试计数（36 = 12+13+11）+ `src/model/README.mbt.md` 新增；`moon info` 出 model 包 `pkg.generated.mbti`（gitignored）。

Deviations: （1）根 `moon.mod` 一行 additive import（上述必需）；（2）runner driver 测试不含 suite case/registry 注册成功路径——闭裁决 (c) 钉定 dsl:rule 未声明，证据形 = Driver 直驱 + 注册拒绝负例；（3）门禁期间并行执行者 ndb1 dialect-matrix 在途短暂红，与本执行者文件零交集，终态四后端全绿。


- 2026-12-29：复审 pass #reverify-neng1-reverifier-1-f41532e9（neng1-reverifier 冷启动独立，零编辑）：上游锚 5b0e96ca 逐文件亲验全对上（DecoratedExecutableRule 原注释「无论是否匹配都执行 afterExecute」/RuleModelCompiler:150 缺格→NULL_ACTION/RuleTableModelParser:286,388,422 `-`·blank 语义/_NopRuleDefinition 实际路径 nop-rule-dao 下——计划缩写不误）；交付面零触碰（tree/matrix 零 diff，增量全在 src/model/+driver_rule 两文件）；manifest 边界成立（suite.json 无 dsl:rule、suite/registry/embed 零改动、INV-WI1-R1 拒绝负例钉定，Driver 直驱证据成立）；偏差①-③成立；抽查 substance 全过（NULL_ACTION hit-but-no-output 端到端/钩子 miss-path events==["before","after:false"]/复合键 dup·missing Err）；门禁全实跑 exit 0（1898/1859=1855+4/1861/1903=1901+2 含 ndb1 +9，本 WI +17 零回退、moon info、age-docs、receipt-format、plan-status pending-reverify 预期、counts、log-order）；snapshot=f41532e992aa3c4d80713dc2ff03892c9d7d759ce51911df1878a3576cc9aa6a base=56e1b65 ≠计划 d7a5fb13——主因=ndb1 并发追加共享 docs/logs（其节更晚落盘）+收口期文字微调，判定漂移真实无害（base 不变、零代码漂移），fixed-point 由收口时刻快照裁定
## Closure
- dispatch audit #audit-20261229-6400-wi1-engine-rule-compat-plan-1-2599ae7f to neng1-closure-auditor
- accepted #audit-20261229-6400-wi1-engine-rule-compat-plan-1-2599ae7f: 2026-12-29 WI1 nop-rule 外部契约扩展+rule driver 冷启动独立收口审计 pass（neng1-closure-auditor，异于 plan author/reviewer/executor/reverifier，零编辑，HEAD 56e1b65）：snapshot 11 声明路径逐位复现 payload=f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8 base=56e1b65（复审回执后 coordinator 勾 Phase-2 框+回执散文 lesson-10 renewal，d7a5fb13 为执行者时点历史值——复审 f41532e9 漂移披露在案，收口时点逐位闭合）；实质抽检全 pass（model 包 CellMissing `-`/blank/None·NULL_ACTION 命中无输出端到端·双钩子未命中路径 events==["before","after:false"]·RuleKey 复合键+Manager dup/missing Err·log 门控；driver_rule 四 action 闭集+INV-WI1-R1 dsl:rule 注册拒绝负例 driver_rule_tests.mbt:203；suite.json/tree/matrix 零 diff、无 dsl:rule 声明加入）；回执面 pass（10 pass 行 grammar 置 ## Verification 内、复审回执 #reverify-neng1-reverifier-1-f41532e9 含漂移披露、Independence 五方互异、log WI1 节、plan-check exit 0、receipt-format exit 0）；复跑 moon check --deny-warn/scoped fmt（runner+nop-rule）/age-docs 三检 exit 0、member js 1861 全绿（全树四后端以 reverifier 实跑 1898/1859=1855+4/1861/1903=1901+2 为准）；roadmap WI1 勾选 post-commit（payload 外）。 payload=f8d16b913457292aba4636163e20b858c15da3f4072892a1e7625cb53af091b8 ownership=whole-files



## Deferred But Adjudicated

（真实 Excel/XPL → 宿主注入；其它 surface driver → 各自 WI）
（suite manifest `dsl:rule` 契约声明 → 后续自身 carrier；本 WI 兼容证据 = runner driver 测试 + module 契约测试）
