---
status: active
mission: porting-difficulties
work-item: M2-WI11
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-1240-wi11-language-frontend-plan 语言前端：ANTLR → moonyacc / 手写 RD；AST/VM 设计

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M2-WI11（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D6）、`docs/moonbit-guide/01-parsing/`（parser-landscape / parser-walkthrough / vm-and-interpreter，worktree 内实存）、已交付 WI8（Value 表示）

## Current Baseline

- WI6–WI10 已交付（HEAD `b72b61b`）：方案文档流水线稳定。
- 平台盘点 D6「language frontend」严重度=中（P1 级）：XLang/EQL 的 ANTLR grammar（`nop-kernel/nop-xlang/model/antlr/*.g4` 等 4 个 + EQL 9 个）→ MoonBit 无 ANTLR 运行时的前端重建；AST 层次（Java 类层次）→ enum AST；解释执行（`exec/`）→ enum VM。
- `07-porting-difficulties/nop-platform/06-language-frontend.md` 尚不存在。
- MoonBit 基线全绿；解析器生态参考 worktree 内实存的 `docs/moonbit-guide/01-parsing/parser-landscape.md`、`parser-walkthrough.md`、`parser-generators.md`、`vm-and-interpreter.md`、`cst-and-incremental.md`。
- 语料：`/Users/abc/app/nop-entropy`（只读；证据禁取 `_tmp/`、`target/`、构建副本）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 前端技术选型：ANTLR grammar → moonlex/moonyacc（生成器能力边界、语义谓词/action 处理）vs 手写 RD（递归下降 + 错误恢复）——按 XLang/EQL 各自 grammar 特征给出选型表；(b) AST 表示：Java 类层次（XLangASTVisitor 体系）→ enum AST + 模式匹配遍历（替代 visitor 的可行性论证）；(c) 解释执行：`exec/` 解释器循环 → enum VM（操作码/直接树遍历解释的取舍）；(d) 错误恢复与增量：ANTLR error strategy → RD 错误恢复策略；与 WI16（表达式编译器差分测试）的测试基线衔接。
- P0/P1 原型要求衔接：分级标准要求 P1 难点有原型或说明理由；**WI28（AST → enum VM 原型）依赖本 WI**（roadmap deps 明示）——§6 必须给出 WI28 可执行的前置验收项；§5 scratch 样例为最小可运行验证（[V]，小表达式文法端到端：lex → parse → AST → 树遍历求值）。
- 同步更新：`nop-platform/README.md`、`07-porting-difficulties/index.md`（WI11 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不完整移植 XLang/EQL 全文法（仅小样例文法 + 选型与映射规则；全文法重建属 WI16/后续）。
- 不创建 `examples/prototypes/` 目录（WI28）。
- 不处理 WI12+ 难点。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D6 行）、`docs/moonbit-guide/01-parsing/parser-landscape.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/lang-frontend-scratch/`（gitignore、独立包、不并入根 workspace）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 文法/AST/解释器取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的解释器分派或 AST visitor 调用点，如 `exec/` 解释循环或 XLangASTVisitor 实现处。）

- [x] Add: 取证：`.g4` 文件清单与规模（规则数、左递归、语义谓词、`#{action}` 嵌入代码统计——决定 moonyacc 可行性）、AST 类层次（`XLangAST` 节点体系与 visitor 数量）、解释器（`exec/` 的解释循环、操作分派方式、求值栈/直接遍历）、错误恢复（`DefaultErrorStrategy` 类似物的使用点）。引用前 `ls`/`grep`/`wc` 核验；禁取副本目录；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（XLang/EQL 语法语义等价：谓词与 action 语义不可丢、错误恢复质量不回退、AST 遍历覆盖完整）、§3 候选方案 ≥3 个含否决理由（按 (a)–(c) 分别展开：moonyacc vs 手写 RD；enum AST + match vs 保留 visitor 模式接口；树遍历解释 vs 编译到操作码 VM；选型表按 grammar 特征给结论）、§4 推荐方案（分语言 XLang/EQL 的组合式结论）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的解释器/visitor 调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D6 一致；候选方案有否决理由；选型表完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `06-language-frontend.md`（§5、§6）, `_tmp/lang-frontend-scratch/`, `nop-platform/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（小表达式文法：手写 lexer + RD parser（含错误恢复一例）→ enum AST → 树遍历求值 VM + 内联测试，展示 AST 构造/遍历/求值全链路）。在 `_tmp/lang-frontend-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「样例文法非法输入触发错误恢复并有测试」「AST match 穷尽性由编译器保证」），并给出 **WI28（AST → enum VM 原型）前置验收项**（本 WI 的 AST/求值契约即 WI28 的输入契约，P0/P1 规则满足路径）；同时标注与 WI16 差分测试基线的衔接。
- [x] Fix: `nop-platform/README.md` WI11 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI11 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI11 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi11-executor

## Draft Review Record

- dispatch review #review-20261223-wi11-language-frontend-1-e94b7d28 to wi11-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi11-language-frontend-1-e94b7d28
  - 无 blocking。P2 ×1 已采纳：§6 补 WI27 衔接注记（EQL 选型结论即 WI27 lexer/parser 的输入契约）。Nit ×2 备案：moon-test 绑定的 unsupported 如实登记由 Phase 2 §5 条款覆盖；`## Closure Findings` 可选节缺席不处理。评审实证：XLangParser.g4 存在语义谓词（:166/:179/:202），(a) 的谓词/action 子问题承重。

## Verification

- pass moon-check 20261223-1244 exit=0 payload=20b07559e3f6cdad82b5d4ff4cd64245472f2cc7dffb4d1ced97a5f71697ff8e
- pass moon-test 20261223-1244 exit=0 payload=20b07559e3f6cdad82b5d4ff4cd64245472f2cc7dffb4d1ced97a5f71697ff8e
- pass age-docs 20261223-1244 exit=0 payload=20b07559e3f6cdad82b5d4ff4cd64245472f2cc7dffb4d1ced97a5f71697ff8e
- payload 20b07559e3f6cdad82b5d4ff4cd64245472f2cc7dffb4d1ced97a5f71697ff8e base=b72b61b7b986466da02a02f1fa94179cedd833e8 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md","docs/plans/porting-difficulties/2026-12-23-1240-wi11-language-frontend-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi11-language-frontend-1-f57a91c4 to wi11-auditor
- accepted #audit-20261223-wi11-language-frontend-1-f57a91c4 payload=20b07559e3f6cdad82b5d4ff4cd64245472f2cc7dffb4d1ced97a5f71697ff8e ownership=whole-files
  - 结论：八节结构合规；谓词/动作计数（XLang 13 vs EQL 0）实质支撑选型表；[V] 独立复跑成立（scratch 四后端 7/7 全链路 lex→parse→AST→eval + 错误恢复测试）；12 条证据路径与行级引用复核（XLangParser.g4 :166/:179/:202 等、XLangParserBase :64/:68、AbstractExecutable :76/:139）；§6 WI28 前置项 + WI27 输入契约 + WI16 差分基线衔接齐备；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI11 tick（digest 归一化收敛）；nit ×2（生成文件计数口径隐含排除手写 Base 类、既有 garbled Σ 债务）不处置。

## Deferred But Adjudicated
