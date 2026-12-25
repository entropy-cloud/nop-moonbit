---
status: active
mission: web-frameworks
work-item: M3-WI9
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-24-1600-w9-graphql-schema-plan GraphQL schema 子集 parser（手写 RD → enum AST）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` M3-WI9（deps: W5 已交付 @5264eb0；W4 范围裁决为输入）
> Related: `docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md`（§2 白名单/排除清单）、`05-recommended-architecture.md` §3、`docs/age-guides/plan-authoring-and-execution.md`

## Current Baseline

- W4 §2 裁决定稿的自研 schema 子集白名单：type/field/argument（含默认值 `= 字面量`）/非空（`!`）/列表（`[T]`）（+ enum 建议）；排除 union/interface/subscription/federation/自定义 directive 等（逐项排除理由与重开条件已登记）。默认值字面量面 = Int/Float/String/enum 值/布尔/null（随 W4 白名单；description 字符串与块字符串 `"""` 不入文法面——W4 未列 descriptions，若解析遇到即按意外 token 拒绝并登记）。
- 本仓库 parser 基建先例：`examples/prototypes/eql_subset`（手写 RD + enum AST + INV 契约注释 + 四后端全绿）、`enum_vm`（parser/AST/求值先例）。复用其测试组织模式（golden 用例 + 边界 + 错误路径）。
- 参照语法：GraphQL SDL 官方子集（type/object/field/argument/非空/列表/enum 定义），不含 query/mutation 关键字外的 schema{} 包装也可（最小面：`type Name { field(arg: T!): [R] }` + `enum E { A B }`）。
- W6/W7 先例：包级 `moon test -p` 圈定；module 级并跑口径。
- moongql 存在但已裁决自研（W4/W5）——本文法实现不得照抄 moongql 代码（语料只读，且许可证/原创性边界；仅可对照行为语义）。

## Goals

- 交付 `examples/web/graphql_schema/`：手写递归下降 parser → enum AST——
  1. lexer：标点/名称/Int/Float/String/块字符串最小面；
  2. parser：document = type 定义 + enum 定义（interface/implements 在排除清单，遇 implements 关键字按解析错误拒绝）；field = name(args?):type，arg = name:type（= 默认值字面量），type = Named | NonNull | List（可嵌套，如 `[ [ T! ]! ]!`）；默认值 = Int/Float/String/布尔/null/enum 值；
  3. AST：enum 表示（Document/TypeDef/FieldDef/Arg/GqlType/EnumDef），带 source span（可选，若成本高则省略并登记）；
  4. 错误模型：带位置的错误（Unexpected/Unterminated 等），错误路径测试覆盖；
  5. round-trip：AST → 打印回 SDL 文本 → 重新 parse 得等价 AST（printer 最小实现；等价性忽略 span——与 span 可选裁决一致，span 不实现则无此问题）。
- 四后端验证：native/wasm/js/wasm-gc 全部 `moon test -p` 实测（纯算法无 I/O，预期全绿——与 W6/W7 的 I/O 切分线不同，本包应全后端可跑；若有后端失败须原文登记）。
- 交付 `docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md`：文法表、AST 形状、错误模型、与 W4 白名单逐条对应、测试矩阵。

## Non-Goals

- 不做 executor/resolver（W10）；不做 query 语言解析（仅 schema SDL 子集）；不做 union/interface/directive/schema{} 扩展语法（W4 排除清单，重开条件已登记）。
- 不修改 roadmap 勾选。

## Task Route

- Type: `implementation-only change`（新增 parser 包 + 说明文档）
- Owner Docs: `docs/moonbit-guide/08-web-frameworks/04-graphql-orm-status.md`、`docs/roadmaps/moonbit-web-framework-roadmap.md`
- Skill Selection Basis: Skill: none（parser 模式承袭 eql_subset/enum_vm 先例）。

## Infrastructure And Config Prereqs

- 纯算法包，无 I/O/外部依赖（moonbitlang/core 内置即可）；不新增 mooncakes 依赖。
- `verify` key → 真实命令绑定（四后端逐个实测）：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && cd examples/web/graphql_schema && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && cd examples/web/graphql_schema && moon test --target native -p nop/nop-moonbit/examples/web/graphql_schema && moon test --target wasm -p nop/nop-moonbit/examples/web/graphql_schema && moon test --target js -p nop/nop-moonbit/examples/web/graphql_schema && moon test --target wasm-gc -p nop/nop-moonbit/examples/web/graphql_schema` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Test Strategy

- Must automate — parser 是后续 executor（W10）的契约基座：文法每条产生式 ≥2 正例 + 错误路径（意外 token/未终止字符串/嵌套列表畸形）≥1；round-trip 用例 ≥3（含嵌套非空列表）；白名单排除项（union/interface/directive/implements/schema{}/description）各 ≥1 反例（解析拒绝）。

## Phase 1 — parser 包与测试

Targets: `examples/web/graphql_schema/`

- [x] Add: lexer + parser + enum AST + printer（round-trip）+ 错误模型，承袭 eql_subset 包结构与 INV 契约注释风格。
- [x] Add: 测试集：文法产生式正例/边界/错误路径/白名单排除反例（union/interface/implements/directive/schema{}/description 各 ≥1）/默认值正例与错误用例/round-trip，覆盖 Test Strategy 全部条目。
- [x] Proof: `moon check --deny-warn` exit 0；四后端 `moon test -p` 逐个实测全绿（任一失败原文登记）。

Exit Criteria:

- [x] 文法面 = W4 白名单，无越界语法被接受；排除项被拒绝。
- [x] round-trip 成立；错误信息带位置。
- [x] No owner-doc update required（说明文档在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 说明文档、索引与验证

Targets: `docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md`, `docs/moonbit-guide/08-web-frameworks/00-index.md`, `docs/logs/2026/12-24-web-frameworks.md`

- [x] Add: `09-graphql-schema.md`：文法表（EBNF）/AST 形状/错误模型/与 W4 白名单逐条对应表/四后端测试矩阵/W10 executor 对接面（AST 公开 API 清单）。
- [x] Add: `00-index.md` W9 行状态 ⏳ 计划中 → ✅ 已交付；日志追加 W9 小节。
- [x] Proof: age-docs 三门禁 exit 0；`plan-status --check` receipt integrity PASS。（执行注记：plan-status 原 FAIL 根因 = iteration-2 review id nonce 9 位 hex（ee48b2c60），超 8 位文法；coordinator 已修正为 ee48b2c6 并将 verdict 记法对齐 W7「共识 pass」先例，receipt integrity PASS；age-docs 三门禁 exit 0 已实测）

Exit Criteria:

- [x] 说明文档与实际实现一致（文法表与代码可互核）。
- [x] age-docs 三门禁 exit 0。
- [x] 日志落 W9 小节。

## Execution

- Executor: w9-executor

## Draft Review Record

- dispatch review #review-20261224-w9-graphql-schema-plan-1-3d7a91e5 to w9-reviewer
- 2026-12-24：iteration 1，共识 rejected #review-20261224-w9-graphql-schema-plan-1-3d7a91e5
  - blocking ×2：argument 默认值缺位（W4 §2.2 白名单含默认值，计划文法面与之矛盾——已补默认值文法/测试/block-string 与 description 显式裁决出面）；moon-test 绑定含 `...` 占位符（四命令已写全）。已修复。
- dispatch review #review-20261224-w9-graphql-schema-plan-2-ee48b2c6 to w9-reviewer2
- 2026-12-24：iteration 2，共识 pass #review-20261224-w9-graphql-schema-plan-2-ee48b2c6
  - blocking 0。非 blocking 已吸收：Test Strategy 排除反例对齐六项；Phase 2 文档「与 W4 白名单逐条对应表」须标注默认值字面量枚举为计划派生（非 W4 原文）。

## Verification

- pass moon-check 20261224-1600 exit=0 payload=2990fb127605f71d1c6dd1b391447c7d47f250b5d8145c180623656f1dc4d466
- pass moon-test 20261224-1600 exit=0 payload=2990fb127605f71d1c6dd1b391447c7d47f250b5d8145c180623656f1dc4d466
- pass age-docs 20261224-1600 exit=0 payload=2990fb127605f71d1c6dd1b391447c7d47f250b5d8145c180623656f1dc4d466
- payload 2990fb127605f71d1c6dd1b391447c7d47f250b5d8145c180623656f1dc4d466 base=4703e6a09fb199af555c17947a4053abc29530e5 paths=["docs/logs/2026/12-24-web-frameworks.md","docs/moonbit-guide/08-web-frameworks/00-index.md","docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md","docs/plans/web-frameworks/2026-12-24-1600-w9-graphql-schema-plan.md","docs/roadmaps/moonbit-web-framework-roadmap.md","examples/web/graphql_schema/ast.mbt","examples/web/graphql_schema/contract.mbt","examples/web/graphql_schema/errors.mbt","examples/web/graphql_schema/lexer.mbt","examples/web/graphql_schema/moon.pkg","examples/web/graphql_schema/parser.mbt","examples/web/graphql_schema/printer.mbt","examples/web/graphql_schema/roundtrip.mbt"]

## Closure

- dispatch audit #audit-20261224-w9-graphql-schema-plan-1-5c19d0ab to w9-auditor
  - round 1 rejected：blocking B1（printer VString 未转义 `" \ \n \t`，转义字符串默认值 round-trip 断裂，已勾 Exit Criteria「round-trip 成立」不成立）+ 非 blocking（负数默认值拒绝无显式测试；dispatch 笔误 14→13 路径）；已修复（escape_string 四转义 + roundtrip 2 用例 + errors 1 用例，17→20）。
- dispatch audit #audit-20261224-w9-graphql-schema-plan-2-c7e06b43 to w9-auditor2
- accepted #audit-20261224-w9-graphql-schema-plan-2-c7e06b43 payload=2990fb127605f71d1c6dd1b391447c7d47f250b5d8145c180623656f1dc4d466 ownership=whole-files
  - 结论：B1 修复实证（escape_string 四转义正确路由；审计者以 _tmp 探针复现 round-1 blocking 输入，parse→print→re-parse Eq 成立，负对照探针失败证明探针有效）；四后端 20/20 各自独立重跑；文法面 accept/reject 集与文档一致性维持；payload 复算匹配；ownership 全文件。非 blocking：无实质项（unscoped moon-test 拉入兄弟包为已知口径，验证绑定已用 -p）。

## Deferred But Adjudicated
