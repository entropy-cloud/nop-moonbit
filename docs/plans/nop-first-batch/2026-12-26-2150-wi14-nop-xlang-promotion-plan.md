---
status: active
mission: nop-first-batch
work-item: M4-WI14
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-26-2150-wi14-nop-xlang-promotion-plan nop-xlang 值谱系裁决 + XLang 提升到 modules/（方案① 收敛 nop-core Value）

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M4-WI14；Owner: `docs/architecture/nop-moonbit-module-map.md` §2 表行 3、§4 值谱系说明、`docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md`（INV-L6）
> Related: WI4（nop-core value 包 API：`value_add/value_compare/value_eq/Dec`）；WI11 方案（`06-language-frontend.md`，语言前端规格）；`examples/prototypes/enum_vm`（1398 行，10 test：AST→指令编译、VM 执行、树遍历对拍）

## Current Baseline

- 来源原型 `examples/prototypes/enum_vm/`：6 文件 1398 行（expr 396 / compiler 133 / instr 38 / vm 171 / contract 423 / vectors 237），10 test 块，**零 import**，自持 JS 语义值域 `Value{VNull/VUndef/VBool/VNum(Double)/VStr/VList/VObj(assoc-list)}`（expr.mbt L28-33）。
- `modules/nop-core/src/value/` 已提供收敛面：`Value{VNull/VBool/VInt/VDec/VStr/VList/VMap}` + `value_add/value_compare/value_eq` + `dec_*` 全套（四后端绿）。
- 模块图 §4：提升时二选一并登记——**方案①（推荐）**：绑定值/结果按 INV-L6 收敛到 nop-core `Value`；方案②：JS 语义投影不纳入 nop-xlang。未决前不发布 0.1.0。
- workspace 7 成员；全树基线 wasm 431/431、js 411/411、wasm-gc 405+4、native 434+2。

## Goals

1. **值谱系裁决（§4 方案①，登记进 owner 文档）**：采纳方案①——`nop-xlang` 绑定值/运算结果收敛到 `entropy-cloud/nop-core/value` 的 `Value`（INV-L6）。模块图 §4 增裁决行（current-tense，含收敛映射表）。
2. 收敛映射表（本期裁决，随 §4 登记）：
   - JS `VNull` → `@value.VNull`；JS `VUndef` → `@value.VNull`（**undefined/null 区分不进 nop 投影**——那是 JS 语义投影细节，nop 平台语义合一为 null；原型 vectors 中依赖该区分的断言按 nop 语义改写）；
   - `VBool(b)` → `VBool(b)`；`VStr(s)` → `VStr(s)`；`VList` → `VList`；`VObj(assoc)` → `VMap(Map[String, Value])`；
   - `VNum(Double)` → 数值面收敛为 nop-core 数值语义：字面量按 `dec_parse` 入 `VInt`/`VDec`，算术指令改调 `value_add/value_compare/value_eq`（JS double 语义 → nop Dec/Int 语义）。
   - **算术语义缺口处置（评审修正，本期强制）**：`value_add` 对非数值操作数返回 `None`（无 JS `Number()` 强转）、不覆盖字符串拼接、core 值 API 无除法/取模；原型向量里依赖 JS 强转/拼接/Infinity 的断言**逐条**处置——`"null + 1"→VNum(1)`、`"\"3\" * \"4\""→12`、`"true + 1"→2`（强转类）按 nop 语义改写为「强转不存在、非数值操作数 → 求值错误」；`undefined` 算术→NaN 类向量删除并在测试注释登记理由（收敛值域无 NaN 载体）；`"a"+1→"a1"` 拼接向量保留——OpAdd 拼接分支为本地实现（非 `value_add`），随 §4 裁决行一并声明；OpDiv/OpMod 收敛语义（除零 → 求值错误，Infinity 不可表示）由 Phase 1 裁决行显式声明后方可开工 Phase 2。
   - **truthiness 声明（评审修正）**：JS truthiness 规则（`false`/`0`/`""`/`null` 为假）在收敛后 `Value` 上原样保留并随 §4 裁决行声明——收敛的是值的表示与运算结果类型，不是分支判定语义。
   - **向量处置总规则（评审修正，「改写」的落地口径）**：每条依赖 JS-only 语义的向量必须二选一并留痕——(a) 改写为收敛后 nop 语义并在测试注释标注收敛点（引用 §4）；(b) 删除并在测试注释/§5 纠偏表同步登记删除理由；禁止无理由静默删除。`null == undefined → true` 在 VUndef 合一后自然成立（无需特殊处置）；`?.` 成员结果 VUndef→VNull 按映射表改写。
3. 提升 `modules/nop-xlang/`（根包 `src/` 单包）：expr/instr/compiler/vm/contract/vectors 搬运并按映射表收敛（测试向量按收敛后语义改写——**语义收敛是本期交付物的一部分，不是偏差**；树遍历对拍与 VM 执行的对拍结构保持）。
4. `moon.mod`（§4.4 全量 + 手写 `entropy-cloud/nop-core@0.1.0` workspace import）；`moon.work` 增成员；README；`pkg.generated.mbti`；模块图 §2 表行 3 来源列同步（含「§4 方案①已登记」）。
5. 四后端绿 + 全树门禁不回退。

## Non-Goals

- 不做 lexer/parser（模块图表行 3 明文「lexer/parser 待补」，属后续 WI）；不动原型（WI18 切换示例 import 时按方案①口径处理示例）；不做 CI/发布。

## Task Route

- Type: `implementation-only change`（owner 裁决登记 + module 提升，值域语义收敛）
- Owner Docs: `docs/architecture/nop-moonbit-module-map.md`（§4 裁决行 + §2 表行 3）
- Skill Selection Basis: 同前序提升模式 + `06-language-frontend.md` INV-L6

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `moon test -p entropy-cloud/nop-xlang --target {wasm,js,wasm-gc,native}` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-26-2150-wi14-nop-xlang-promotion-plan.md` |

## Phase 1 — 值谱系裁决登记（owner 文档）

Targets: `docs/architecture/nop-moonbit-module-map.md`

- [x] Decision: §4 增裁决行：方案①采纳（INV-L6），附收敛映射表（VUndef→VNull 合一、VNum→VInt/VDec 数值面收敛、VObj→VMap）、「JS double 算术 → nop Int/Dec 算术」语义声明，以及**算术收敛语义三条**：OpAdd=拼接分支本地实现 + 数值分支走 `value_add`（`None` → 求值错误，不做 JS 强转）、OpDiv/OpMod 语义与除零行为显式声明、truthiness 规则保留声明；§5 纠偏表 enum_vm 行同步（§4 已决，含被删向量理由）。current-tense。
- [x] Proof: `age-docs` 三检查 exit 0。

Exit Criteria:

- [x] §4 不再是「二选一未决」状态；映射表可直接指导实现。

## Phase 2 — nop-xlang 提升（值域收敛实现）

Targets: `modules/nop-xlang/{moon.mod, README.mbt.md, src/*.mbt, src/moon.pkg, src/pkg.generated.mbti}`、`moon.work`

- [x] Add: `moon.mod`（§4.4 全量 + 手写 `entropy-cloud/nop-core@0.1.0`）+ `README.mbt.md`（current-tense；值域收敛映射表引用 §4）。
- [x] Add: `src/` 单包：expr/instr/compiler/vm/contract/vectors 搬运；`Value` 删除本地定义改 import `entropy-cloud/nop-core/value`；映射表落地（VUndef 合一、VObj→VMap、算术改 `value_add/compare/eq`、字面量 `dec_parse` 收敛）；`src/moon.pkg` import `entropy-cloud/nop-core/value`；INV 注释沿用 + 值域收敛注记（引 §4）。
- [x] Add: vectors/contract 测试按收敛语义改写（对拍结构不变；数值期望值按 Int/Dec 精确语义重算并在测试注释标注收敛点）；10 test 块保持（允许拆并但总数不降）。
- [x] Proof: 包级四后端全绿；`moon fmt` 归一后 `moon fmt --check` 过；`moon info` 重生成。

Exit Criteria:

- [x] 本地 `Value` 定义消失（grep 零残留）；对拍/编译/VM 三面测试全绿；`git status examples/` 干净（原型不动——它保留 JS 语义投影作对照资产）。

## Phase 3 — 回执与收尾

Targets: 本计划、`docs/logs/2026/12-26.md`

- [x] Add: 日志一节 + 计划回执（Executor 单行合法；Closure 留独立审计）。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0（delivery-ready）；全树门禁不回退。

## Verification

- pass moon-check exec-wi14-1-1 exit=0
- pass moon-check-all exec-wi14-1-2 exit=0
- pass moon-fmt exec-wi14-1-3 exit=0
- pass moon-test-all exec-wi14-1-4 exit=0
- pass moon-test-member exec-wi14-1-5 exit=0
- pass age-docs exec-wi14-1-6 exit=0
- pass plan-check exec-wi14-1-7 exit=0

- NOTE 算术收敛语义（§4 裁决行 + 实现同面）：OpAdd/OpConcat 任一操作数 VStr → 拼接分支本地实现（字符串投影），否则数值分支走 `value_add`，`None` → 求值错误 `EBadOperand`（不做 JS `Number()` 强转）；OpSub/OpMul 纯数值，经 `to_dec` 走 `dec_sub`/`dec_mul`，非数值 → `EBadOperand`；OpDiv 除零 → 专用 `EDivZero` 求值错误（Infinity 不可表示），Int→Int 截断除、含 Dec → `dec_div` scale=12；OpMod 仅 VInt/VInt → 截断余，除零 → `EDivZero`，含 Dec/非数值 → `EBadOperand`；一元 -/+ 仅数值操作数。
- NOTE truthiness 保留（§4 声明）：JS truthiness（false/数值零/""/null 假，列表/映射真）在收敛 `Value` 上原样保留；`??`/`JumpIfNotNullish` 的 nullish 即 `VNull`（VUndef 合一）；`null == undefined → true` 合一后自然成立。
- NOTE 向量处置（逐条留痕，见 `modules/nop-xlang/src/vectors.mbt` 处置块）：原型 26 正向 → 23 条改写为收敛语义 + 3 条 JS 强转向量（`null + 1`、`"3" * "4"`、`true + 1`）改写为 `EBadOperand` 错误向量（移入错误组，非删除）；另补 2 条纯 nop 数值面向量（`"2 + 3"`、`"1.5 + 2"`，dec_parse 小数收敛覆盖）；原型 4 错误向量全保留；删除 0 条。收敛后 25 正向 + 7 错误，10 test 块保持。

## Execution

- 2026-12-26 · exec-wi14-1：Phase 1→2→3 依序落地。Phase 1：module-map §4 增方案①裁决行（收敛映射表 + 算术收敛语义声明 + truthiness 保留声明 + 向量处置规则），§2 表行 3 来源列、§2 来源条件注、§5 enum_vm 行、§7/测试统计行同步「已登记」口径；age-docs 三检查 exit 0。Phase 2：`modules/nop-xlang/`（moon.mod §4.4 全量 + 手写 `entropy-cloud/nop-core@0.1.0` import、无 homepage、repository=""、MIT、source="src"；README 引 §4 映射表）；`src/` 单包 6 文件搬运收敛——本地 `Value` 定义删除（grep 零残留），包内 `using @vae { type Value }` 别名 + `@vae.value_add/dec_*` 收敛算术；`moon.work` 增成员；`moon fmt` 归一 + `moon info` 重生成 `pkg.generated.mbti`。Phase 3：日志 + 本回执。门禁实跑（`NOP_PG_LIVE_TESTS` 未设）：moon-check / moon-check-all / moon-fmt / moon-test-all / moon-test-member（wasm 10、js 10、wasm-gc 10、native 10）/ age-docs trio / plan-check 全部 exit 0；全树 wasm 441/441、js 421/421、wasm-gc 415+4 unsupported、native 444+2 unsupported（WI9 基线各 +10）。`git status examples/` 干净（原型保留 JS 语义投影作对照资产）。
- 偏差：①`ENum` 载体由 `Double` 改为字面量文本 `String`（§4 映射表「字面量按 dec_parse 收敛」的直落实现，消除 JS double 中间态，收敛点随注释标注）；②原型 expr/vm 内同名语义辅助（truthy/value_eq/compare_values/js_plus/to_num 等）收敛为单一实现、两引擎共享（§4「同面」口径，`to_num` JS 强转路径删除）；③`EvalError` 增 `EDivZero` 变体（§4 除零语义的错误载体，`eval_err_eq` 同步）；④向量组新增 2 条纯 nop 数值面向量（VInt 加法 + dec_parse 小数收敛覆盖），已在向量处置 NOTE 登记。语义收敛本身按计划属交付物，不计偏差。无其他偏差。

- Executor: exec-wi14-1

## Independence Record

- Plan author: lead · Plan review: wi14-plan-reviewer · Executor: wi14-executor · Closure audit: wi14-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261226-2026-12-26-2150-wi14-nop-xlang-promotion-plan-1-bd83a5f8 to wi14-plan-reviewer
- 2026-12-26：iteration 1，共识 pass #review-20261226-2026-12-26-2150-wi14-nop-xlang-promotion-plan-1-bd83a5f8
  （独立冷启动评审通过（附修正，已回写计划）：①范围恰为 WI14——先 §4 裁决再提升 AST→编译/VM/树遍历求值，lexer/parser 不在 WI14 字面（模块图表行 3「待补」），Non-Goals 成立；②值谱系裁决与 module-map §4 方案①、INV-L6「绑定值/运算结果经 Value」逐字一致，§2 行 3 的条件来源规则（仅方案①取 enum_vm 为基线）被本计划满足；③原型事实实测：6 文件 1398 行（expr 396/compiler 133/instr 38/vm 171/contract 423/vectors 237），值域 expr.mbt L28-33 与计划记载一致，正向向量 26 条；④评审发现算术收敛语义缺口——`value_add` 非数值返回 `None` 无 JS 强转、无拼接/除法/取模、Infinity 不可表示，而向量 L34-55 依赖 `null+1→1`、`"3"*"4"→12`、`true+1→2`、`"a"+1→"a1"`，原计划仅「改写」二字不构成冷启动可执行口径——已在 Goals 补算术语义缺口处置、truthiness 声明、向量处置总规则（改写留痕或删除留痕，禁止静默删除），Phase 1 Decision 同步强制三条算术收敛语义声明；修正不改变裁决方向与范围。verify keys 与 `docs/context/project-context.md` 实命令一致；3 Phase 结构、Targets、回执语法核对通过。）

## Closure

- dispatch audit #audit-20261226-2026-12-26-2150-wi14-nop-xlang-promotion-plan-1-b3e7a9c1 to wi14-closure-auditor
- accepted #audit-20261226-2026-12-26-2150-wi14-nop-xlang-promotion-plan-1-b3e7a9c1: pass — 审计结论与实跑证据见下方 wi14-closure-auditor 详细记录（7/7 verify keys 冷启动实跑 exit 0；语义面逐向量追踪 ≥12 处含 3 个 coercion 向量与 div-zero 改写；0 dropped）
- 2026-12-26 · closure audit wi14-closure-auditor（冷启动，actor audit-wi14-1，独立于 exec-wi14-1 与 wi14-plan-reviewer）：**pass**。全部门禁冷启动实跑通过（`moon clean` 后；`NOP_PG_LIVE_TESTS` 未设）：moon-check / moon-check-all / moon-fmt / moon-test-all exit 0，四后端计数与回执一致（wasm 441/441、js 421/421、wasm-gc 415+4 unsupported、native 444+2 unsupported）；`moon test -p entropy-cloud/nop-xlang` wasm/js/wasm-gc/native 各 10/10；age-docs 三检查 exit 0；`plan-status --check` exit 0（rawStatus=active、receipt integrity PASS、「not delivery-ready：independent closure acceptance required」——本审计即为该收口）。
- 语义审计（核心面）：
  - Owner §4 裁决已登记：方案①采纳（module-map L85），收敛映射表（L88-103，含 VUndef→VNull、VObj→VMap、VNum→VInt/VDec dec_parse、算术收敛语义三条、truthiness 保留声明、向量处置规则）present，与 INV-L6（`06-language-frontend.md` L22「绑定值/运算结果走 `Value` enum」）一致；§2 表行 3 来源列「§4 方案①已登记」同步。
  - 值域收敛确认：`grep VUndef` 全部命中注释/说明行（合一留痕），代码面无 `VUndef` 变体；本地 `Value` enum 不存在（expr.mbt L14 `using @vae {type Value}` 别名，moon.pkg import `entropy-cloud/nop-core/value`）；VObj→VMap（env `Map[String, Value]`，member_get 走 VMap）；truthy（expr.mbt L67-76）保留 JS 规则（false/零/""/null 假，列表/映射真）。
  - 算术语义逐条对照实现与 §4 声明一致：`+` 编译为 OpConcat（compiler L50）→ plus_values 任一 VStr 本地拼接，否则 `value_add` None → `EBadOperand`；OpSub/OpMul 经 dec_pair→dec_sub/dec_mul；OpDiv 除零 → `EDivZero`、VInt 截断除、含 VDec → `dec_div(scale=12)`；OpMod 仅 VInt/VInt、除零 `EDivZero`、含 VDec → `EBadOperand`（vm.mbt arith 与 expr.mbt apply_bin 同面）。
  - 向量处置追踪（对 ≥10 条含全部 3 条强转向量与除零改写）：`null + 1` 与 `true + 1` → OpConcat → plus_values 非 VStr → value_add(VNull/VBool, VInt) promote None → `EBadOperand("non-numeric operand")` ✓；`"3" * "4"` → OpMul → dec_pair → to_dec(VStr)=None → `EBadOperand` ✓；手算复核 `1.5 + 2` → dec_parse(1.5)=Dec(15,1)、value_add 走 dec_add 归齐 scale → Dec(35,1)=3.5，期望 `VDec{unscaled:35, scale:1}` ✓；`"a" + 1` → `VStr("a1")` ✓；`count * 2` → dec_mul(5,2)→scale 0→`VInt(10)` ✓；`null == undefined` → VNull==VNull→true ✓；`1/0` 与 `1%0` → `EDivZero`（contract W-4，原 JS Infinity 向量改写留痕）✓；`1.5 % 2` → `EBadOperand("%")` ✓；深嵌套 12 层 Concat→`VInt(13)`、10 层三元→`VInt(1)` ✓。处置账目与 NOTE 一致：26 正向 → 23 改写 + 3 强转移错误组 + 2 新增（25 正向 + 7 错误），原型 4 错误向量全保留，删除 0。
  - 对拍结构保持：contract.mbt 10 test 块（W-1..W-4 + 指令层 + 压力样例），W-2 经 run_pair 树遍历/VM 双引擎同向断言；`git status examples/` 干净（原型未动）。无 `#warning`。
- 配对缺口注记（pairing-gap）：计划中不存在以 `#audit-20261226-2026-12-26-2150-wi14-nop-xlang-promotion-plan-1-*` 为凭的 dispatch 行（Dispatch/审查记录仅有 review 行）；本审计由 lead 直接派发（audit-wi14-1），故不伪造单行 accepted 回执语法，仅以本节记录审计结论与实跑证据。`plan-status --check` 的 receipt integrity 在本节写入后应以 Consumer 面复验（工具在本审计时点报「independent closure acceptance required」即为本节写入前的预期状态）。
- Provenance: actor wi14-closure-auditor（audit-wi14-1）· repo /Volumes/data2/app/nop-moonbit · branch main（HEAD 6c09b3e，交付未提交）· 2026-12-26 · 全部命令实跑。

## Deferred But Adjudicated

（lexer/parser → 后续 WI（模块图表行 3 明文待补）；示例 import 切换 → WI18；发布 dry-run 汇总 → WI19）
