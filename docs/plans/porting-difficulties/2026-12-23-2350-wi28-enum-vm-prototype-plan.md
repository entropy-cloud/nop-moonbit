---
status: active
mission: porting-difficulties
work-item: M6-WI28
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-2350-wi28-enum-vm-prototype-plan 原型：AST → enum VM（examples/prototypes/enum_vm/）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M6-WI28（用户 2026-12-23 目标；deps WI11 已满足）
> Related: 已交付方案 `docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md`（§6 W-1～W-4 为本 WI 输入契约：AST 构造/遍历/求值契约）、已交付 WI16（差分向量 + 求值规则 R1–R15）、已交付原型 `examples/prototypes/eql_subset/`（RD + enum AST 先例）、`value_and_errors/`（Value 表示）

## Current Baseline

- WI26、WI27 已交付（HEAD `7aa0490`）：两个原型包落盘；value_and_errors 的 Value/Dec 可复用。
- 输入契约（已交付方案写死）：W-1～W-4 = AST 构造/遍历/求值契约（WI28 交付 enum VM 形态的对应实现）；WI16 scratch `_tmp/expression-compiler-scratch/` 已含 AST 直解释求值器 + 30 条差分向量（26 正向 + 4 错误）——本 WI 将树遍历求值升级为编译到 enum 指令 + VM 解释循环，并与树遍历差分对拍。
- `examples/prototypes/enum_vm/` 尚不存在。
- MoonBit 基线全绿。
- 语料证据（只读）：flux `evaluator.ts:278` 求值分派锚点在 `nop-chaos-flux/04-expression-and-compiler.md` §8（证据第 3 条，第 224 行）；平台 `nop-platform/06-language-frontend.md` §3 选型（树遍历 vs 操作码裁决=操作码推迟归 WI28）。

## Goals

- 交付 `examples/prototypes/enum_vm/` 原型库包：表达式子集（**承袭 WI16 文法子集全集**：四则/比较/逻辑 and·or·not 短路（值返回语义，非布尔化）/一元负号/变量/字符串拼接/`??` 空合并/三元/成员访问 `a.b` 与 `a?.b`/内置函数 IF·SUM·LEN/值域 VNum·VStr·VBool·VNull·VUndef）三形态——(1) enum AST（树遍历求值，参考实现，AST 表示承袭 WI16 scratch 的节点集不自行再发明）；(2) 编译到 enum 指令序列（`Instr` enum：Push 常量/Load 变量/Add/Sub/Mul/Div（除零按 WI16 语义=值而非错误）/Eq/Lt/Not/JumpIfFalse·JumpIfTrue（or 短路）/Concat/NullCoalesce/Ternary 跳转组/LoadMember·LoadMemberSafe/Call 内置表/Pop/Halt 类指令）；(3) VM 解释循环（pc + 栈 + 作用域变量表）。以 WI16 的 30 条差分向量做树遍历 vs VM 的双向对拍（同一输入 → 同一结果/同一错误分类——错误类为 EUndefinedVar/EUnpopulatedAccess，除零为值 Infinity 非错误，JS 语义承袭）。
- 包内测试满足 W-1～W-4 契约可执行化 + WI16 向量对拍（Phase 2 逐条列出）。
- 四后端全通过无 unsupported（纯同步逻辑）。
- 同步更新：`07-porting-difficulties/index.md`（原型索引节登记 + WI28 行「验收中」措辞）、`docs/logs/2026/12-23-porting-difficulties.md` 追加一条。

## Non-Goals

- 不实现完整操作码集/跳转优化/常量池压缩（最小指令集覆盖子集文法即可）。
- 不复刻 flux evaluator 全部 R1–R15 规则（承袭 WI16 scratch 子集语义；全量归后续）。
- 不处理 WI29+ 难点。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `implementation-only change`（原型代码）
- Owner Docs: `docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md`（§6 W-1～W-4）、`docs/roadmaps/porting-difficulties-roadmap.md`
- Skill Selection Basis: Skill: none（原型实现）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`。
- 包布局随 `examples/prototypes/eql_subset/`、`value_and_errors/` 先例；Value/Dec 可经同模块 import 复用 value_and_errors。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 原型包实现（AST/编译器/VM/对拍）

Targets: `examples/prototypes/enum_vm/`
Skill: none

- [x] Add: 创建包 `examples/prototypes/enum_vm/`（moon.pkg + AST + 树遍历求值器 + 编译器（AST→Instr[]）+ VM 解释循环 + 内联测试）：表达式子集文法与 WI16 scratch 全集一致（见 Goals 列表）；`Instr` enum 指令集覆盖该文法（含 Concat/NullCoalesce/Ternary 跳转组/LoadMember·LoadMemberSafe/Call 内置表/Not/JumpIfTrue）；VM 循环 pc/栈/作用域表；逻辑短路在 VM 指令层用条件跳转实现（JumpIfFalse/JumpIfTrue，值返回语义与 WI16 一致）；运行时错误（未知变量 EUndefinedVar/null 成员 EUnpopulatedAccess）以错误枚举与树遍历形态对齐；成员访问求值含 pos 位置字段保留（W-3 要求）。
- [x] Proof: 根 `moon check --deny-warn` exit 0；包编译通过。

Exit Criteria:

- [x] 原型包落盘且通过根级 moon check。
- [x] No owner-doc update required（索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 契约验收测试与状态同步

Targets: `examples/prototypes/enum_vm/`（测试补全）, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: 补全契约验收测试（W-1～W-4 + WI16 对拍，逐条对应；≥30 条向量全量满足 W-4「≥20 条全等」）：① W-1（AST 构造契约）——子集文法全部 AST 变体可构造且穷尽 match（AST 表示承袭 WI16 节点集）；② W-2（遍历契约）——同一 AST 树遍历求值与 VM 求值对 WI16 的 30 条向量（26 正向 + 4 错误）逐一相同（结果值与错误分类：EUndefinedVar/EUnpopulatedAccess）；③ W-3（求值契约）——短路语义（and/or 短路不评估右支、值返回非布尔化）在 VM 指令层有断言（含 JumpIfTrue or 路径），成员访问错误保留 pos 位置字段；④ W-4（作用域契约）——未知变量/空成员错误分类与树遍历一致（除零=Infinity 值非错误，JS 语义承袭）；⑤ VM 附加——编译产物（指令序列）对样例表达式有结构断言（指令数/形状）；⑥ 压力样例——深嵌套表达式（≥10 层）树遍历与 VM 结果一致。
- [x] Proof: `moon test --target all` 四后端全通过无 unsupported；测试计数与清单条目数对照记录。
- [x] Fix: `07-porting-difficulties/index.md`：原型索引节登记 `examples/prototypes/enum_vm/`（路径/WI28 映射到 `06-language-frontend.md`/「验收中」措辞）；WI28 行状态同步（「验收中」，不声称 roadmap tick）。
- [x] Proof: 全部 verify 命令 exit 0；引用无悬空。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI28 记录（指令集/测试数/对拍结果/四后端结果）。

Exit Criteria:

- [x] 契约验收清单全部条目有对应测试且通过；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi28-executor

## Draft Review Record

- dispatch review #review-20261223-wi28-enum-vm-prototype-1-93a4c8f6 to wi28-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 rejected #review-20261223-wi28-enum-vm-prototype-1-93a4c8f6
  - blocking ×2：① Phase 1 文法/指令集无法执行 Phase 2 承诺的 30 条 WI16 向量（缺成员访问/三元/`??`/拼接/Call/Not/Or 指令）——已修复：文法与指令集扩为 WI16 全集（Goals/Phase 1 列全），对拍承诺可达；② 除零错误类与承袭语义矛盾（WI16=JS 语义 1/0=Infinity 为值，错误类实为 EUndefinedVar/EUnpopulatedAccess）——已修复并显式登记；W-1 AST 节点承袭 WI16 节点集不自行再发明、W-3 pos 保留已写入清单。
  - P2 ×1 已采纳：语料锚点归属更正（evaluator.ts:278 在 `nop-chaos-flux/04-expression-and-compiler.md` §8，非 06-language-frontend §8）。
  - Nit ×3 已采纳：Executor 行 dispatch 时以真实子代理名落笔；短路值返回语义 + JumpIfTrue or 路径写入；W-4「≥20 条全等」以 30 条显式映射。
- dispatch review #review-20261223-wi28-enum-vm-prototype-2-d71b0e28 to wi28-reviewer
- 2026-12-23：iteration 2，共识 pass #review-20261223-wi28-enum-vm-prototype-2-d71b0e28
  - blocking ×2 修复经复审确认（指令集/文法扩为 WI16 全集，30 向量可对拍；错误类/AST 出处/pos 保留落位）；P2 修复确认；30 向量无一超出指令集（`**`/`%` 在 lexer 但零向量）。

## Verification

- pass moon-check 20261223-2358 exit=0 payload=8f3112fce8648d63c281b41e156860efb2d8af244b081dcdfa9cedb08c957500
- pass moon-test 20261223-2358 exit=0 payload=8f3112fce8648d63c281b41e156860efb2d8af244b081dcdfa9cedb08c957500
- pass age-docs 20261223-2358 exit=0 payload=8f3112fce8648d63c281b41e156860efb2d8af244b081dcdfa9cedb08c957500
- payload 8f3112fce8648d63c281b41e156860efb2d8af244b081dcdfa9cedb08c957500 base=7aa04906ac7b6486bf11b25e390989f0f8078612 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/plans/porting-difficulties/2026-12-23-2350-wi28-enum-vm-prototype-plan.md","docs/roadmaps/porting-difficulties-roadmap.md","examples/prototypes/enum_vm/compiler.mbt","examples/prototypes/enum_vm/contract.mbt","examples/prototypes/enum_vm/expr.mbt","examples/prototypes/enum_vm/instr.mbt","examples/prototypes/enum_vm/moon.pkg","examples/prototypes/enum_vm/vectors.mbt","examples/prototypes/enum_vm/vm.mbt"]

## Closure

- dispatch audit #audit-20261223-wi28-enum-vm-prototype-1-4bb2e3f8 to wi28-auditor
- accepted #audit-20261223-wi28-enum-vm-prototype-1-4bb2e3f8 payload=8f3112fce8648d63c281b41e156860efb2d8af244b081dcdfa9cedb08c957500 ownership=whole-files
  - 结论：八节计划全项落地；原型包 examples/prototypes/enum_vm/ 落盘（7 文件：Expr 13 变体承袭 WI16 节点集 + Value 含 VUndef + EvalError 4 变体 + 树遍历求值器 + Instr 27 变体 + 编译器跳转回填 + VM 循环 + 30 向量 + 10 测试）；10 测试四后端独立复跑全通过（77/76+1/79/76+2 = WI27 基线 +10，unsupported 为既有基线）；契约清单 ①–⑥ 逐项覆盖（30/30 双引擎对拍含 4 错误类带 pos；短路指令形状 Dup·JumpIfFalse·Pop/JumpIfTrue/JumpIfNotNullish + 值返回惰性；除零=Infinity 值；结构断言含绝对跳转地址；12 层拼接/10 层三元深嵌套）；向量忠实性抽查与 scratch 逐字节一致；索引原型节登记 + WI28 行「验收中」；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI28 tick（digest 归一化收敛）；nit ×2（日志 Record-note 行由本闭环条目补足；@vae 未复用偏差已在日志 moon.pkg 零依赖行披露——原因：value_and_errors 的 Value 无 VUndef/数值为 Int64 与 WI16 JS 语义向量不兼容）不处置；Record-note 评估：无产品缺陷，不写 docs/bugs/；无新 lesson（流程稳定）。

## Deferred But Adjudicated
