---
status: active
mission: nop-dsl-compat
work-item: WI6
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-xlang, moon-test-xpl, moon-info, digest-consistency, report-cli, age-docs, plan-check]
---

# 2026-12-30-9100-wi6-xlang-expression-compat-plan XLang 表达式与语句兼容执行契约

> Source: `docs/roadmaps/nop-dsl-compat-roadmap.md` M2-WI6；Owner: `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`
> Related: deps nop-first-batch WI14 ✓（`modules/nop-xlang/`）、nop-parity-acceptance WI1 ✓（adapter 执行框架）、WI4 ✓（suite v1.1.0 换钉 + xlang channel-gap 冻结 case 族）；前置 WI1–WI5 全部 ✓。Deliverable：XLang 兼容执行契约 + `dsl:xlang` 证据（reject face 可执行化；求值面维持 channel-gap，ISS-0054 item 1 未批准）。
> Coordinator rulings（2026-12-30，lead）：(1) `work-item` 沿用本 roadmap 既有 5 份先例的裸 `WI6` 形（roadmap tick 走主 checkout 显式 pathspec 提交，不经 commit-plan tick 豁免）；(2) plan-id `9100` 确认（既有 6200–8300 顺延）；(3) reject face 落位优先在 `nop-compat/runner/` adapter 层（`xlang.validate` 是 parity WI1 adapter 分发的 driver action），若执行探针发现 module 内更自然落位则如实记录改道理由；(4) Phase 2 把 2 个冻结 channel-gap case 在 MoonBit 端翻转为可执行判定 **在范围内**——「显式拒绝面」即 WI6 交付物原文，reject face 是纯 MoonBit 装载能力、非 Nop 侧变更；(5) 执行者 Phase 1 必须逐个读两份冻结 case 的 checks/README.md。

## Current Baseline

- **MoonBit 侧已交付 xlang 面**（`modules/nop-xlang/`，nop-first-batch WI14 ✓，四后端绿）：根包 `src/` 单包 6 文件——`Expr` AST（ENum/EStr/EBool/ENull/EUndefLit/EVar/EUn/…）、`compile(Expr) -> Array[Instr]`、`exec(Instr, Env)` 栈式 VM、`eval(Expr, Env) -> @value.Value` 树遍历求值器、`run_pair` 对拍、10 test 块契约面。**lexer/parser 不在本 module**（module map §2 表行 3「待补」）；文本→`Expr` 的表达式子集解析已由 `modules/nop-xpl/src/parse`（`parse_attr_expr`/`parse_text_segments`，INV-P1~P4 `${'$'}` 决策表）承载，求值经注入 `ExprEvaluator` 缺省 `nop-xlang::eval`（INV-E1/E2）。值谱系按 module map §4 方案①（INV-L6）收敛 `nop-core/value`：undefined/null 合一 `VNull`、JS double → `VInt(Int64)`/`VDec(Dec)` 精确算术、非数值操作数 → `EBadOperand`、除零 → `EDivZero`、JS truthiness 原样保留；错误族 `EUndefinedVar/EUnpopulatedAccess/EBadCallTarget/EBadOperand/EDivZero`。
- **消费面已交付**：`nop-xpl`（c:unit/c:for/c:if/c:choose/c:var/c:out/c:print/c:break/c:continue，未知标签显式 `XplError`；c:script/macro:*/c:import/include/try/return/throw 显式不支持）、`nop-xpath`（谓词 `[expr]` 委托 nop-xlang::Expr）、`nop-record`/`nop-rule`/`nop-wf` 等以注入闭包消费求值面。
- **冻结 driver 契约**（`nop-compat/suite/drivers/dsl/xlang.md`，suite v1.1.0，digest `65e812b8…`，tag `nop-compat-v1.1.0` @ `cc59fa9ab0`，232 active case）：`dsl:xlang` 求值面无可用外部通道（kernel-cli 仅 gen/convert/validate；quarkus `nop-cli run` exit 0、stdout 0 字节、`-o` 不落产物）；**唯一 active case 族 = 2 个 channel-gap 冻结 reject case**（`xrun-unknown-root-tag-cli-gap`、`xrun-unknown-tag-attr-cli-gap`：`.xrun` 经 xpl 装载通道 kernel-cli validate，action `xlang.validate`，expected `{exitCode:1, files:[{file,status:"FAIL"}], summary}`，确定性错误码 `nop.err.xlang.xpl.not-allow-unknown-tag`）；`xlang.evaluate` 可执行 action 词汇（契约 §c）**不生效**——其落地是 Nop 参考实现代码变更，ISS-0054 item 1 OPEN，人类批准未获。
- **MoonBit 端现状**：driver §d 口径——xlang/xrun 装载与求值能力缺失 → 2 个冻结 case 在 `nop-compat/runner/support-matrix.json` 为 `not-run(missing-capability)`；模板内嵌表达式求值已由 `xpl.render` 通道覆盖（WI7 范围）。
- **套件纪律**：`nop-compat/suite/` 为只读镜像，本 WI 禁止直接改 suite/expected；任何 active case 扩容只能经 nop-parity-acceptance carrier 在 Nop 侧走 record/审核/SemVer 流程。

## Goals

- XLang 表达式与语句**兼容执行契约**落盘：以已交付 `nop-xlang`（+`nop-xpl` 解析面）为实态，逐项钉定 词法/语法/优先级与结合性/作用域/空值与类型转换/转义、`c:*` 标签、动态标签、模板字面量、控制流与求值错误、值谱系 §4 收敛投影 的「支持 / 显式拒绝 / channel-gap / Deferred」四态裁决表，写入 owner doc `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`（新 §，evidence-based，Nop 侧只读探针锚定，不发明规则）。
- **`.xrun` reject face 可执行化**：MoonBit 侧实现 xpl 装载通道的 `.xrun` 校验拒绝形态（未知根标签/未知标签属性 → FAIL + 确定性错误码 + `{exitCode, files, summary}` 信封），对齐冻结 driver 契约，使 2 个冻结 channel-gap case 在 MoonBit 端从 `not-run(missing-capability)` 翻转为可执行判定（矩阵翻转按 parity WI1 adapter/矩阵派生机制，不手改 report）。
- **显式拒绝面完整一致**：已交付子集之外、Nop 可接受的构造（XScript 完整语句面、c:script/try/throw、宏标签、宿主函数调用等）fail-loud，绝不静默降级；求值成功形态无确定性外部通道的 channel-gap 事实如实保持，不以内部单测冒充兼容证据，不以无 case 视为通过。
- 证据：`dsl:xlang` 契约形镜像测试（suite 冻结 case 形内联回归基线）+ 矩阵翻转证据 + 全树门禁不回退。

## Non-Goals

- `xlang.evaluate` 可执行通道与求值成功 case（gate = ISS-0054 item 1 人类批准；扩容走 nop-parity-acceptance carrier，本计划零触碰）。
- Nop 参考实现任何代码变更（ISS-0054 item 1/2 均未批准；Nop 侧全程只读）。
- `nop-compat/suite/` 只读镜像的任何直接修改（expected/断言/case/digest）。
- XPL 模板渲染通道（`xpl.render`，WI7）、XRun/XT/XPath 通道契约与缺口登记（WI8）、lexer/parser 独立前端（module map §2 表行 3「待补」，本计划仅如实声明解析归属 nop-xpl 子集面，不新建完整 lexer/parser）。
- XScript 完整 JS 语义（宿主降级，如实声明）。

## Task Route

- Type: `implementation`（XLang 外部契约投影 + 拒绝面）
- Owner Docs: `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`（WI6 owner）、`docs/architecture/nop-compat-suite.md`（suite 契约）、`nop-compat/suite/drivers/dsl/xlang.md`（driver 冻结契约）
- Skill Selection Basis: `nop-git`（worktree/commit 纪律）；评审期可选用 `nop-grillme` 澄清四态裁决表边界；其余无专属 skill。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-nop-dsl-compat`（branch `nop-dsl-compat`），主 checkout 不触碰；日志写 `docs/logs/{year}/{month}-{day}-nop-dsl-compat.md`（slug 后缀，并行 worktree 规则）。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-xlang` | `cd modules/nop-xlang && moon test --target all` |
| `moon-test-xpl` | `cd modules/nop-xpl && moon test --target all` |
| `moon-info` | `cd modules/nop-xlang && moon info` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-30-9100-wi6-xlang-expression-compat-plan.md` |

Nop 侧 oracle（全程只读）：固定 checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（branch `feat/nop-compat-migration` @ `cc59fa9ab0`）与既有 master checkout；oracle jar（`nop-kernel-cli-2.0.0-SNAPSHOT.jar` / quarkus `nop-cli-2.0.0-BETA.1.jar`）仅作只读探针，不得重建/修改 Nop 源。无端口/数据库/密钥前置。

## Phase 1 — 语义契约裁决：Nop 侧只读探针 + 四态裁决表落 owner doc

Targets: `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`（owner doc 新 §），`docs/logs/{year}/{month}-{day}-nop-dsl-compat.md`
Skill: none

- [ ] Add: Nop 侧只读语义探针（pin `cc59fa9ab0` checkout / oracle jar），逐项取证并钉实名锚：XLang 词法/语法/优先级与结合性（`LangConfig`/运算符表实名文件）、作用域与变量解析（scope chain、`scope-var-is-undefined` 形）、空值与类型转换（`null` 传播、`String`/数值转换边界）、`c:*` 标签词汇与动态标签（`xpl:is`）、模板字面量 `` xpl`...` ``、控制流与求值错误码族（`nop.err.xlang.*`）。**证据规则：每个裁决行必须锚 Nop 实名文件/实测 record；探针无法确证的项如实标 `unverified`，不得推断补齐。**
- [ ] Decision: 四态裁决表（支持 / 显式拒绝 / channel-gap / Deferred）逐构造落 owner doc 新 §——以 `modules/nop-xlang` 实态（AST 子集 + §4 收敛语义）为「支持」基线：已覆盖（算术/比较/逻辑/成员/三元/内置 BIf/BSum/BLen、truthiness、精确算术、EBadOperand/EDivZero）、未覆盖即「显式拒绝」或「Deferred」（如位运算/正则字面量/函数定义/`new`/完整 XScript 语句面——按探针证据逐项归类并写 residual risk）；转义/`${'$'}` 决策表引 nop-xpl INV-P1~P4 已钉面，不重述。裁决表含「与 Nop 参考语义的已知偏差清单」（如 JS double vs `VInt/VDec` 精确算术），每条偏差给出处依据与登记位置。
- [ ] Proof: 裁决表每行可溯源（实名锚/实测命令/退出码）；`age-docs` exit 0；`plan-check` exit 0。

Exit Criteria:

- [ ] owner doc 新 § 就位：四态裁决表 + 偏差清单 + 探针证据锚，冷启动读者可据此执行 Phase 2/3。
- [ ] 「Owner-doc update required」已由本 Phase 本体满足；裁决涉及新风险项时按 `docs/age-guides/issue-writing.md` 登记（不新开 issue 则显式声明无需）。
- [ ] `docs/logs/` 更新（裁决记录一节；slug 后缀日志文件）。

## Phase 2 — `.xrun` reject face 实现 + XLang 显式拒绝面

Targets: `modules/nop-xlang/`（或评审裁决的落位 module，预期 wire `nop-xpl/src/parse` 装载面 + `nop-xdefs` validate 通道信封形；Coordinator ruling 3：优先 `nop-compat/runner/` adapter 层）、`nop-compat/runner/support-matrix.json`（矩阵翻转），module README/INV
Skill: nop-git

Phase 首日显式动作：创建 roadmap 专属 worktree `../worktrees/nop-moonbit-nop-dsl-compat`（branch `nop-dsl-compat`，自当期 main HEAD 分叉）——评审 P2-3。

- [ ] Decision: 矩阵翻转粒度裁决（评审 round-1 P1-1，执行首日定案写入 Execution 记录）：`support-matrix.json` 的 `backends.moonbit.surfaces.dsl` 是**单条 per-surface** 条目（无 per-feature 分解），翻转「2 个 xlang case」不可能逐 case 改矩阵——须按 parity WI1 派生机制经 dsl surface 条目整体裁决，并解决与 xdef/xdsl/xmeta/xpl/xt/orm/api-model 各 case 的联动口径；report/registry 逐 case 判定以 adapter registry `<surface>:<feature>` 键位为准。
- [ ] Add: `.xrun` 经 xpl 装载通道的 validate reject face——输入 `.xrun` XML → xpl 解析（未知根标签 / 未知标签属性 → 确定性 FAIL），输出对齐冻结契约信封 `{exitCode, files:[{file,status}], summary}` 与错误码双形——unknown-root-tag → `nop.err.xlang.xpl.not-allow-unknown-tag`、unknown-tag-attr → `nop.err.xlang.xpl.unknown-tag-attr`（allowedNames=[lang,args,returnType]，见第二份 case checks/README.md）——逐 case 对号，不得混用；落位与复用裁决在执行首日定案并写入计划 Execution 记录（预期 wire 复用：`nop-xpl` parse 的未知标签 `XplError` 分类 + WI1/WI3 已交付 validate 信封形；不重建比较/信封语义）。文件类型注册词、fileType `xrun` 归属按 driver 契约逐字对齐。
- [ ] Add: XLang 求值面显式拒绝/能力声明——已交付子集外的表达式构造 fail-loud（`EvalError`/`XplError` 显式分类，不静默忽略）；`xlang.evaluate` action 在 MoonBit adapter 侧维持 `not-run(missing-capability)`（矩阵 reason=`missing-capability` + capability note 指明求值执行器缺失 + gate=ISS-0054），2 个冻结 reject case 矩阵翻转为按 adapter 执行判定。
- [ ] Proof: `moon-test-xlang`/`moon-test-xpl` 新增契约向量全绿（若 reject face 落位 runner adapter 层，则在 runner module 内补契约向量测试并在 moon-test-all RAW 外加注 runner 覆盖说明——评审 caveat）（含 2 冻结 case 形内联镜像：bad-root/bad-attr 输入 → exit 1 + FAIL 逐文件 + 错误码断言；正例对照：合法 `<c:script>` 形装载接受）；`moon-check`/`moon-check-all`/`moon-fmt`/`moon-info` exit 0。

Exit Criteria:

- [ ] reject face 行为落地：未知根标签/未知属性两种冻结形态确定性 FAIL，合法形态通过；不支持构造 fail-loud 零静默。
- [ ] 矩阵条目翻转有 machine-derived 证据（`report-cli` 输出含逐 case 判定，`digest-consistency` exit 0——镜像零改动实证）。
- [ ] module README/INV 更新（保真/降级表登记新增面与宿主排除项）。
- [ ] `docs/logs/` 更新（实现一节）。

## Phase 3 — `dsl:xlang` 证据固化 + 全树验证

Targets: 契约测试向量（Phase 2 已落 module 内），`nop-compat/reports/latest.json`（由 `ci-report.sh` 再生，如矩阵变化则入库）
Skill: none

- [ ] Proof: `moon-test-all` 全树四后端不回退（RAW 尾行计数记录 + `node tools/check-test-counts.mjs <counts>` exit 0）；`report-cli` 报告 `suiteVersion=1.1.0`/digest `65e812b8…` 一致（`E-REPORT-SUITE-VERSION` 守卫）；`digest-consistency` exit 0。
- [ ] Proof: 证据等级 `[V]/[S]/[U]` 逐条标注于契约测试注释与 owner doc 裁决表；channel-gap 事实与「无 active 求值 case 期间不宣称兼容」的声明写入 owner doc §与执行记录。
- [ ] Follow-up（promotion trigger：ISS-0054 item 1 获人类批准并经 nop-parity-acceptance 落 `xlang.evaluate` 可执行 case）：届时另立计划扩容求值面验收；本计划内仅登记触发条件，不动 suite。

Exit Criteria:

- [ ] 全部门禁 key（frontmatter `verify` 全清单）实跑 exit 0 并落 `## Verification` pass 行；scoped 面如实标注。
- [ ] `nop-compat/suite/` 只读镜像零字节改动（`digest-consistency` + git 状态实证）。
- [ ] `docs/logs/` 更新（验证收口一节，slug 后缀文件）。

## Phase 4 — 独立复审 + 收口

Targets: `docs/logs/{year}/{month}-{day}-nop-dsl-compat.md`，本计划
Skill: none

- [ ] 独立复审（冷启动子代理，≠ 起草者/执行者）：对照 driver 冻结契约与 owner doc 裁决表逐项复核 reject face 行为、矩阵翻转、channel-gap 声明与门禁复跑 → 复审回执。
- [ ] Proof: 复审 pass；`plan-check` exit 0；`node tools/check-plan-receipt-format.mjs` 0 malformed。

Exit Criteria:

- [ ] 复审 pass；closure audit 由独立第三方（≠ 执行者、≠ 起草者、≠ 复审者）出具 accepted 回执。
- [ ] record-note 评估完成：bug note / lesson 是否 warranted 有 considered 结论（含否定），记入 closure 日志节。

## Execution

- Executor: `<coordinator-dispatched-executor-session-id>`

## Independence Record

- Plan author: `<drafter-session-id>`（本次为 dsl-wi6-planner 冷启动起草占位，coordinator 回填实名）· Plan review: `<reviewer-session-id>` · Executor: `<executor-session-id>` · 复审: `<reverifier-session-id>` · Closure audit: `<closure-auditor-session-id>`（五方互异；执行者、复审者、closure auditor 与起草者互不相同，回执以实际 dispatch sessionId 为准）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-9100-wi6-xlang-expression-compat-plan-1-7d20c9ae to dsl-wi6-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-9100-wi6-xlang-expression-compat-plan-1-7d20c9ae
  （冷启动独立评审：deps 三项 [x] 复证；两份冻结 case 的 case.json/expected/checks-README 全读（含起草者跳过的第二份：unknown-attr → `nop.err.xlang.xpl.unknown-tag-attr`）；driver 契约 §a–§d 与计划叙事一致；ISS-0054 items 1/2 open；suite 1.1.0/65e812b8/232；nop-xlang 六文件无 lexer/parser、nop-xpl parse 面 INV-P1~P4 实证；verify key 全部映射到真实工件；WI7/WI8/WI9 无静默吸收；4 phase 实质分解。findings：P1-1 矩阵翻转粒度=per-surface 单条目（非逐 case），须执行首日按 WI1 派生机制整体裁决（已折叠入 Phase 2 Decision）；P2-1 attr case 错误码 `unknown-tag-attr` 须双码并列（已折叠）；P2-2 roadmap WI6 子弹「0 active case」已过时，勾选同提交修正（carrier=roadmap tick commit）；P2-3 worktree 未实例化（已折叠为 Phase 首日显式动作）；minor 裸 WI6 形=先例一致（coordinator ruling 1）。裁决 5a-c：in-scope YES、runner 层优先 SOUND（附 runner 测试覆盖 caveat，已折叠）、四态表低重复风险（须交叉引用 §2/§3/§6 不重述）。评审方按 guide 于接受时翻 status → active。）

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内；本节起始为空，append-only。）

## Closure

（独立 closure auditor 追加 `- dispatch audit …` / `- accepted #<id>: conclusion and evidence payload=<hash> ownership=whole-files`；本节起始为空，append-only。）

## Deferred But Adjudicated

### XLang 求值面验收扩容（`xlang.evaluate` active cases）

- Classification: `out-of-scope improvement`（本 WI 边界外，gate 未满足）
- Why Not Blocking Closure: 求值成功形态无确定性外部产物通道；Nop 参考通道扩展 = 人类批准项（ISS-0054 item 1 OPEN）；契约 §c caliber 已备，批准后经 nop-parity-acceptance carrier 走 record/审核/SemVer 流程。
- Successor Required: `yes`（Next plan: nop-parity-acceptance 扩容计划 + 本 roadmap 后续批次；moonbit 侧求值执行器落地随后）

### nop-xlang 独立 lexer/parser 前端

- Classification: `watch-only residual`
- Why Not Blocking Closure: module map §2 表行 3「待补」为独立后续 WI；现解析归属 nop-xpl 表达式子集面，本 WI 仅如实声明归属，不新建前端。
- Successor Required: `no`（reopening event：module map 表行 3 立项或下游 module 需要独立文本→Expr 前端时）
