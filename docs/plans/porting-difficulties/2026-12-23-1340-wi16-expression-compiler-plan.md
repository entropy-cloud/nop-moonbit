---
status: active
mission: porting-difficulties
work-item: M3-WI16
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-1340-wi16-expression-compiler-plan 表达式/公式编译器移植与差分测试

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M3-WI16（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md`（D4）、`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/03-ts-types.md`（映射规则表，已交付）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md`（前端选型，已交付）

## Current Baseline

- WI13–WI15 已交付（HEAD `99558f7`）：flux kernel 分层、状态模型、类型映射规则表均已确立。
- flux 盘点 D4「表达式编译器与差分测试」严重度=高：已知锚点 `packages/flux-formula/src/lexer.ts`（`tokenizeFormula`）、`parser.ts`（`parseFormula`）、`evaluator.ts`（`evaluateAst:496`）；16 个 formula 测试文件为差分基线来源。
- `07-porting-difficulties/nop-chaos-flux/04-expression-and-compiler.md` 尚不存在（README WI16 行占位）。
- MoonBit 基线全绿；解析/求值参考 worktree 实存 `docs/moonbit-guide/01-parsing/parser-walkthrough.md`、`vm-and-interpreter.md` 与平台盘点 `nop-platform/06-language-frontend.md`（RD + enum AST 选型已确立）。
- flux 源码语料：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读；证据禁取 `_tmp/`、`tests/e2e/artifacts/`、`dist/`、`node_modules/`）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/04-expression-and-compiler.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 前端移植：`tokenizeFormula`/`parseFormula` 的文法特征盘点（运算符优先级/结合性、字符串模板、内置函数面）→ 按 WI11 选型落 MoonBit RD + enum AST 的具体映射；(b) 求值语义：`evaluateAst` 的求值规则（短路、类型提升、null 语义、内置函数表、作用域变量解析）→ MoonBit 求值器映射与语义差异清单；(c) 编译层：TS 侧是否有 compile/缓存层 → MoonBit 对应（AST 直解释 vs 预编译形态）；(d) 差分测试设计：以 flux 既有 16 个 formula 测试文件 + 新增向量（覆盖每条求值规则）为双向基线，定义「同一输入 → 同一输出」的机械对照方法（向量格式、执行方式、偏差裁决规则）。
- P0/P1 原型要求衔接：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单无公式原型 WI——本 WI 以 §5 scratch 样例（[V]，子集文法端到端 lex→parse→eval + 差分向量样例）为最小可运行验证，§6 双分支写死原型归置（建议 roadmap 增补公式差分原型 WI，或论证推迟至 WI17 golden 基线合流）。
- 同步更新：`nop-chaos-flux/README.md`（WI16 行实链 + 状态）、`07-porting-difficulties/index.md`（WI16 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不移植全部内置函数与全部语法特性（建立规则 + 子集样例 + 差分方法；全量归后续/原型）。
- 不修改 flux 仓库任何文件（差分基线只读取证）。
- 不处理 WI17+ 难点（WI17 是测试迁移整体，本 WI 只定表达式差分方法）。
- 不创建 `examples/prototypes/` 目录。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md`（D4 行）、`docs/moonbit-guide/01-parsing/parser-walkthrough.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/expression-compiler-scratch/`（gitignore、独立包、不并入根 workspace）。
- flux 语料只读取证；MoonBit 侧验证不依赖 flux 仓库构建（TS 侧执行差分样例属可选取证，如需运行 TS 侧用例须在 flux 语料目录只读执行既有测试命令，不落任何新文件）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 公式管线取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/04-expression-and-compiler.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的求值分派调用点，如 `evaluator.ts` 的 `evaluateAst` 或内置函数分派处。）

- [x] Add: 取证：`lexer.ts` 的 token 集（字面量/运算符/字符串模板/标识符规则）、`parser.ts` 的文法结构（优先级/结合性层次）、`evaluator.ts` 的求值规则（二元运算短路/提升、比较与相等语义、null/undefined 处理、内置函数清单与数量、变量作用域解析入口）、compile/缓存层是否存在、16 个 formula 测试文件的组织形式（向量格式取样）。引用前 `ls`/`grep`/`wc` 核验；禁取副本目录；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（同一表达式+同一作用域 → 同一结果与副作用；数值语义对齐平台 WI8 Value/定点方案；错误路径（解析失败/运行时错误）可区分）、§3 候选方案 ≥3 个含否决理由（按 (a)–(d) 展开：手写 RD vs moonyacc（WI11 结论承袭）；AST 直解释 vs 预编译指令；差分基线格式：TS 测试向量抽取 vs 双实现并跑 vs golden 快照；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含求值规则映射表：每条 TS 求值规则 → MoonBit 行为 + 差异标注；差分方法定稿：向量格式 + 对照流程 + 偏差裁决规则）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的求值分派调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D4 一致；候选方案有否决理由；求值规则映射表 + 差分方法完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `04-expression-and-compiler.md`（§5、§6）, `_tmp/expression-compiler-scratch/`, `nop-chaos-flux/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（子集文法端到端：lexer → RD parser（含优先级/结合性）→ enum AST → 求值器（短路/提升/null/内置函数小表/作用域变量）+ 差分向量样例（至少 10 条，含错误路径）+ 内联测试）。在 `_tmp/expression-compiler-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「差分向量集 ≥N 条且含每条求值规则至少 1 例」「偏差裁决规则覆盖三类偏差（数值表示/字符串语义/错误分类）」），并显式处理原型归置（双分支写死：建议 roadmap 增补公式差分原型 WI（依赖 WI11/WI16 产出）或论证推迟至 WI17 golden 基线合流）。
- [x] Fix: `nop-chaos-flux/README.md` WI16 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI16 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI16 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi16-executor

## Draft Review Record

- dispatch review #review-20261223-wi16-expression-compiler-1-6e31f8a2 to wi16-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi16-expression-compiler-1-6e31f8a2
  - 无 blocking。P2 ×2 已采纳：内置函数表实际在 `builtins.ts`（经 `installBuiltins` 安装，`evaluator.ts:3` 引入）——取证锚点以 `builtins.ts` 为准；compile 层确认存在（`compile.ts` + `compile/`（formula-compiler/static-eval/pipe-syntax/dependency-projection/compile-node）+ `expression-compiler.ts`），(c) 按「已存在的编译层如何映射」展开，且 `evaluate.ts`（第二求值入口）纳入差分面。Nit ×2 备案：TS 侧样例执行保持 scope 外（向量抽取为静态取证）；Executor 行 dispatch 时以真实子代理名落笔。

## Verification

- pass moon-check 20261223-1357 exit=0 payload=858c92d36da917b2e4d18f63c2f071c122327a6987efcf76a940b8999a73c599
- pass moon-test 20261223-1357 exit=0 payload=858c92d36da917b2e4d18f63c2f071c122327a6987efcf76a940b8999a73c599
- pass age-docs 20261223-1357 exit=0 payload=858c92d36da917b2e4d18f63c2f071c122327a6987efcf76a940b8999a73c599
- payload 858c92d36da917b2e4d18f63c2f071c122327a6987efcf76a940b8999a73c599 base=99558f7fd61399d1ec822610a5cf306301c08b3c paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/04-expression-and-compiler.md","docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/README.md","docs/plans/porting-difficulties/2026-12-23-1340-wi16-expression-compiler-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi16-expression-compiler-1-51f8a0d9 to wi16-auditor
- accepted #audit-20261223-wi16-expression-compiler-1-51f8a0d9 payload=858c92d36da917b2e4d18f63c2f071c122327a6987efcf76a940b8999a73c599 ownership=whole-files
  - 结论：八节结构合规；R1–R15 求值规则映射表逐条含差异标注（bigint/>>>/R10 注册表缺口/R11 降级/R12 错误形态）；差分方法三类偏差裁决明确；[V] 独立复跑成立（scratch 四后端 11/11；30 条差分向量 = 26 正向 + 4 错误，≥10 要求超额；移入解析错误测试的向量已在 §5/§6 如实标注）；10 条证据路径行级复核（lexer.ts:132、parser.ts:592、evaluator.ts:278/:292-301/:496、builtins.ts:56 installBuiltins=33 registerFunction、evaluate.ts:56/:97、formula-compiler.ts:135）；§6 双分支裁决写死；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI16 tick（digest 归一化收敛）；nit（§1「33 源文件」非承重计数）不处置。

## Deferred But Adjudicated
