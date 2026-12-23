---
status: active
mission: porting-difficulties
work-item: M6-WI27
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-2330-wi27-eql-subset-prototype-plan 原型：EQL 子集（lexer/parser/SQL emit）（examples/prototypes/eql_subset/）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M6-WI27（用户 2026-12-23 目标；deps WI10 已满足）
> Related: 已交付方案 `docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`（§6 W-1～W-4 为本 WI 输入契约）、`nop-platform/06-language-frontend.md`（EQL 选型结论=手写 RD，本 WI 输入契约）、已交付原型 `examples/prototypes/value_and_errors/`（Value 表示复用）

## Current Baseline

- WI26 已交付（HEAD `6faf291`）：value_and_errors 原型包（Value 七变体 + Dec 定点 + 错误模型）——EQL 解码产物与绑定值直接复用其 `Value`。
- 输入契约（两份已交付方案写死）：W-1 查询描述输出参数化 SqlDesc；W-2 方言表分派；W-3 Driver 执行底座；W-4 WI8 Value 统一值表示；EQL 前端=手写 RD（WI11：语料 EQL grammar 2490 行、语义谓词 0 处，moonyacc 可行但为工具链统一选 RD）。
- `examples/prototypes/eql_subset/` 尚不存在。
- MoonBit 基线全绿；EQL 语料参考 `/Users/abc/app/nop-app-erp`（只读，样例查询语义取证）与 r8base `nop-persistence/nop-orm-eql/model/antlr/*.g4`（9 文件文法证据，只读；r8base 副本共 2428 行，与 WI11 在 nop-entropy 上实测的 2490 行相差 62 行——两口径均为真，取证时注明来源检出）。
- 语料证据禁取：`_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、构建副本。

## Goals

- 交付 `examples/prototypes/eql_subset/` 原型库包：EQL 子集端到端——手写 lexer → RD parser → enum AST → SqlDesc 生成器（参数化，绑定值经 Value）→ 方言分派（分页两族 Limit/Offset 与 Offset/Fetch）。子集范围：`SELECT [distinct] cols FROM Entity [WHERE and/or 条件（比较/逻辑/IN/IS NULL/LIKE）] [ORDER BY col [asc|desc],…] [LIMIT n OFFSET m]`；INSERT/UPDATE/DELETE/JOIN 显式超出（roadmap 子集定位 + 差异清单登记）。
- 包内测试满足 W-1～W-4 契约 + WI11 选型结论的可执行化（Phase 2 逐条列出）。
- 四后端全通过无 unsupported（纯同步逻辑）。
- 同步更新：`07-porting-difficulties/index.md`（原型索引节登记 + WI27 行「验收中」措辞）、`docs/logs/2026/12-23-porting-difficulties.md` 追加一条。

## Non-Goals

- 不实现完整 EQL 文法（9 个 .g4 的全量归后续）。
- 不实现真实数据库执行（W-3 以 mock Driver 骨架满足）。
- 不处理 WI28+ 难点。
- 不创建 `examples/prototypes/` 之外的新目录。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `implementation-only change`（原型代码）
- Owner Docs: `docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`（§6 W-1～W-4）、`06-language-frontend.md`（EQL 选型结论）、`docs/roadmaps/porting-difficulties-roadmap.md`
- Skill Selection Basis: Skill: none（原型实现）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`。
- 包布局随 `examples/prototypes/value_and_errors/` 先例。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 原型包实现（lexer/parser/AST/SqlDesc/方言）

Targets: `examples/prototypes/eql_subset/`
Skill: none

- [x] Add: 创建包 `examples/prototypes/eql_subset/`（moon.pkg + lexer + parser + AST + sql 生成 + 方言 + mock driver + 内联测试）：子集文法如 Goals 所列；AST enum 节点（Select/Column/Cond/OrderBy/Limit）；SqlDesc{sql, values: Array[Value]} 全参数化（值不进 SQL 文本，WI10 INV-S6）；方言 enum（LIMIT_OFFSET / OFFSET_FETCH 两族分页 + 标识符引用差异至少一项）；mock Driver 记录收到的 SqlDesc 以供断言（W-3 骨架）。
- [x] Proof: 根 `moon check --deny-warn` exit 0；包编译通过。

Exit Criteria:

- [x] 原型包落盘且通过根级 moon check。
- [x] No owner-doc update required（索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 契约验收测试与状态同步

Targets: `examples/prototypes/eql_subset/`（测试补全）, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: 补全契约验收测试（W-1～W-4 + WI11 结论可执行化，逐条对应）：① W-1——典型查询（WHERE and/or + IN + IS NULL + LIKE + ORDER BY + LIMIT/OFFSET）解析后 SqlDesc 文本与绑定值分离断言（值永不出现在 sql 字符串）；② W-2——同一 AST 经两方言生成两种分页尾缀；③ W-3——mock Driver 收到 SqlDesc 且往返（AST→SqlDesc→断言）确定，并断言 **with_tx 作用域内的执行序列**（begin→executes→commit 顺序由 mock Driver 记录）；④ W-4——绑定值全部为 Value（含 VInt/VDec/VStr/VNull/**VBool**）；⑤ 错误路径——非法 token/不完整表达式/未知函数名的解析错误可区分，且 **RD 错误恢复一例**（单条语法错误后解析继续收集并报告，INV-L4 可执行化）；⑥ 注入防护——字符串字面量含引号/分号的值经参数化不破坏 SQL。
- [x] Proof: `moon test --target all` 四后端全通过无 unsupported；测试计数与清单条目数对照记录。
- [x] Fix: `07-porting-difficulties/index.md`：原型索引节登记 `examples/prototypes/eql_subset/`（路径/WI27 映射到 `05-persistence-boundary.md` + `06-language-frontend.md`/「验收中」措辞）；WI27 行状态同步（「验收中」，不声称 roadmap tick）。
- [x] Proof: 全部 verify 命令 exit 0；引用无悬空。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI27 记录（子集范围、测试数、四后端结果、超出子集差异清单）。

Exit Criteria:

- [x] 契约验收清单全部条目有对应测试且通过；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi27-executor

## Draft Review Record

- dispatch review #review-20261223-wi27-eql-subset-prototype-1-5c72a9e1 to wi27-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi27-eql-subset-prototype-1-5c72a9e1
  - 无 blocking。P2 ×4 已采纳：③ 补 with_tx 作用域内执行序列断言（begin→executes→commit 由 mock Driver 记录）；⑤ 补 RD 错误恢复一例（单语法错误后继续收集，INV-L4 可执行化）；④ 补 VBool 绑定；行数口径注记（r8base 2428 vs nop-entropy 2490，差 62 行，来源检出）。Nit ×2 备案：子集无具名查询参数语法（记入超出子集清单，reopen trigger WI19/WI21）；无 Test Strategy 节（家族一致，内联逐项测试替代）。

## Verification

- pass moon-check 20261223-2343 exit=0 payload=dc93405151cb254775cf3545d0e451bbd7bda0f2d90276101fdea2c6aa004ff5
- pass moon-test 20261223-2343 exit=0 payload=dc93405151cb254775cf3545d0e451bbd7bda0f2d90276101fdea2c6aa004ff5
- pass age-docs 20261223-2343 exit=0 payload=dc93405151cb254775cf3545d0e451bbd7bda0f2d90276101fdea2c6aa004ff5
- payload dc93405151cb254775cf3545d0e451bbd7bda0f2d90276101fdea2c6aa004ff5 base=6faf291d8fcf0cbd3ef3deb3be4d70527cccfa22 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/plans/porting-difficulties/2026-12-23-2330-wi27-eql-subset-prototype-plan.md","docs/roadmaps/porting-difficulties-roadmap.md","examples/prototypes/eql_subset/ast.mbt","examples/prototypes/eql_subset/contract.mbt","examples/prototypes/eql_subset/driver.mbt","examples/prototypes/eql_subset/lexer.mbt","examples/prototypes/eql_subset/moon.pkg","examples/prototypes/eql_subset/parser.mbt","examples/prototypes/eql_subset/sqlgen.mbt"]

## Closure

- dispatch audit #audit-20261223-wi27-eql-subset-prototype-1-6d3a72e4 to wi27-auditor
- accepted #audit-20261223-wi27-eql-subset-prototype-1-6d3a72e4 payload=dc93405151cb254775cf3545d0e451bbd7bda0f2d90276101fdea2c6aa004ff5 ownership=whole-files
  - 结论：八节计划全项落地；原型包 examples/prototypes/eql_subset/ 落盘（1281 行：lexer/parser/AST/SqlDesc/两方言/Driver trait + MockDriver 事件日志 + with_tx）；13 测试四后端独立复跑全通过（67/66+1/69/66+2，unsupported 为包外基线）；合并验收清单 ①–⑥ 逐项覆盖（值不进 SQL 文本、方言尾缀对、with_tx begin→exec→exec→commit 序列断言 + rollback 反例、VBool 绑定、三类错误可区分 + RD 错误恢复 ≥2 收集、注入防护）；W-1～W-4 契约 + WI11 选型结论（INV-L4）可执行化；索引原型节登记 + WI27 行「验收中」；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI27 tick（digest 归一化收敛）；nit（既有 garbled Σ 债务）维持登记不动；Deferred 记录子集半径（无具名参数语法、非 SELECT 文法）。

## Deferred But Adjudicated

- 半径裁定（评审采纳项）：① 子集无查询参数语法（`:` 具名参数）——W-4「参数映射」仅经字面量绑定可行使，记入超出子集差异清单（reopen trigger：WI19/WI21 SqlDesc 扩展需要具名参数时）。② 非 SELECT 文法（INSERT/UPDATE/DELETE/JOIN）超出子集，登记差异清单。
