---
status: active
mission: nop-first-batch
work-item: M2-WI5
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-26-2010-wi5-nop-eql-promotion-plan nop-eql 正式 module 提升（EQL 子集 + SqlDesc + gen_sql）

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M2-WI5；Owner: `docs/architecture/nop-moonbit-module-map.md` §2 表行 2；`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6
> Related: WI4（`entropy-cloud/nop-core` value 包已提升；eql 的值绑定改挂正式包）；WI18（示例 import 切换，不在本期）

## Current Baseline

- 来源原型 `examples/prototypes/eql_subset/`：单包 6 文件 1370 行（ast 71 / contract 242 / driver 96 / lexer 268 / parser 515 / sqlgen 178），13 个 test 块；`moon.pkg` import `entropy-cloud/nop-moonbit/examples/prototypes/value_and_errors`（别名 `@vae`）；ast.mbt 的 `Lit(@vae.Value)` / `In(Expr, Array[@vae.Value])` / `SqlDesc.values` 即值绑定面（W-4：不私定第二套值表示）。
- `modules/nop-core/` 已提升（value/error 两包，WI4 交付）；workspace `moon.work` members `[".", "modules/nop-core"]`；全树基线 wasm 369/369、js 349/349、wasm-gc 343+4、native 372+2。
- 模块图 §2 表行 2：`entropy-cloud/nop-eql` 根包 `src/` 单包，nop 依赖 `nop-core`（`Value`），无外部依赖，四后端。

## Goals

- 新建 `modules/nop-eql/`（`moon.mod` 按 §4.4 全量元数据 + `source = "src"` + `license = "MIT"`；`repository = ""` 沿 WI2 Decision，carrier WI3）+ `README.mbt.md` + 根包 `src/`（单包，lower_snake_case 包名不适用——根包即 `src/`）。
- 原型 6 文件内容搬运进 `src/`（可按 lexer/parser/ast/sqlgen/driver/contract 拆文件，遵循现有文件边界）；`@vae` → `entropy-cloud/nop-core/value`（import 别名沿用 `@vae` 或改 `@value`，机械改写，二选一在 Execution 注记）；INV 注释头沿用原型（W-1..W-4 契约）。
- 测试 13 块随迁；`pkg.generated.mbti` 重生成；四后端绿 + workspace 全树门禁不回退。

## Non-Goals

- 不动原型与示例（WI18）；不做 CI（WI3）；不扩展 EQL 语法或方言。

## Task Route

- Type: `implementation-only change`（module 提升 + owner 文档同步）
- Owner Docs: `docs/architecture/nop-moonbit-module-map.md` §2 表行 2
- Skill Selection Basis: 同 WI4 模式

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-eql && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-26-2010-wi5-nop-eql-promotion-plan.md` |

## Phase 1 — module 脚手架 + 内容搬运

Targets: `modules/nop-eql/{moon.mod, README.mbt.md, src/*.mbt, src/moon.pkg, src/pkg.generated.mbti}`

- [x] Add: `modules/nop-eql/moon.mod`（§4.4 全量；不写 `homepage`）+ `README.mbt.md`（current-tense：职责/包布局/契约来源/测试入口）。
- [x] Add: `src/` 单包：6 文件内容搬运 + `@vae` import 改为 `entropy-cloud/nop-core/value`；`moon.pkg` import 相应更新；INV/W-1..W-4 注释沿用。
- [x] Proof: 成员级 `moon test --target all` 13 test 四后端绿；`moon fmt` 归一后 `moon fmt --check` 过。

Exit Criteria:

- [x] 成员级四后端绿；与原型的行为 diff 仅 import/限定/fmt。

## Phase 2 — owner 文档同步与回执

Targets: `docs/architecture/nop-moonbit-module-map.md` §2 表行 2、本计划、`docs/logs/2026/12-26.md`

- [x] Fix: 表行 2 来源列同步「已提升」口径（示例切换仍归 WI18）。
- [x] Add: 日志一节 + 计划回执（Executor/Verification pass 行；Closure 留独立审计）。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0；全树门禁不回退。

## Verification

- pass moon-check exec-wi5-1-1 exit=0
- pass moon-check-all exec-wi5-1-2 exit=0
- pass moon-fmt exec-wi5-1-3 exit=0
- pass moon-test-all exec-wi5-1-4 exit=0
- pass moon-test-member exec-wi5-1-5 exit=0
- pass age-docs exec-wi5-1-6 exit=0
- pass plan-check exec-wi5-1-7 exit=0

（执行者按 gate key 落 `- pass <key> <runId> exit=<code>` 行）

## Independence Record

- Plan author: lead · Plan review: wi5-plan-reviewer · Executor: wi5-executor · Closure audit: wi5-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261226-2026-12-26-2010-wi5-nop-eql-promotion-plan-1-7eebb11e to wi5-plan-reviewer
- 2026-12-26：iteration 1，共识 pass #review-20261226-2026-12-26-2010-wi5-nop-eql-promotion-plan-1-7eebb11e
  （独立冷启动复核通过：范围恰为 WI5——`modules/nop-eql/` 提升 + owner 文档同步，原型/示例不动（WI18）、CI（WI3）、SqlDesc 统一（WI15）均已显式 Non-Goal/Deferred，与 roadmap WI5 行（Deliverable `modules/nop-eql/`，deps WI4）一致；原型事实逐项实测——`examples/prototypes/eql_subset/` 6 文件 1370 行（ast 71 / contract 242 / driver 96 / lexer 268 / parser 515 / sqlgen 178）、13 test 块（contract 9 + driver 1 + parser 3）、`moon.pkg` import `value_and_errors` 别名 `@vae`、`ast.mbt` 的 `Lit(@vae.Value)`/`In(Expr, Array[@vae.Value])`/`SqlDesc.values` 与 map §2 行 2 一致（`@vae` 另见于 lexer/parser/contract/sqlgen，Phase 1 全文件搬运 + import 改写已覆盖，非仅 ast 三处）；前置属实——WI4 已交付 `modules/nop-core/src/{value,error}`、`moon.work` members `[".", "modules/nop-core"]`、`nop-core/src/value` 包在位即 `entropy-cloud/nop-core/value`；依赖方向与 naming §4.1 L1 及 map §3 边清单 `nop-eql → nop-core` 一致，`moon.mod` 须按 §4.3 手写 `import { "entropy-cloud/nop-core@0.1.0", }`（计划已含 §4.4 元数据要求）；verify keys 7 项与 `docs/context/project-context.md` 实命令一致；receipt 语法按 `tools/consumer-ledger.mjs` 校验 draft `plan-status --check` PASS。非阻塞备注一项：计划称「repository = \"\" 沿 WI2 Decision」——WI4 交付版 `modules/nop-core/moon.mod` 实际也是 `repository = \"\"`，与 naming §4.4/§6 示例（填仓库 URL）存在口径差，沿用现状即可，Carrier 留 WI3 复核。）

## Execution

- Executor: exec-wi5-1
- 2026-12-26：Phase 1 落地——`modules/nop-eql/{moon.mod, README.mbt.md}` + `src/` 单包 6 文件（ast/contract/driver/lexer/parser/sqlgen）原边界搬运；`moon.pkg` import 由 `entropy-cloud/nop-moonbit/examples/prototypes/value_and_errors` 改为 `entropy-cloud/nop-core/value`，别名沿用 `@vae`（29 处引用零改写，行为 diff 最小）；`moon.mod` 按 §4.4 全量（`repository = ""` 沿 WI4 现状，Carrier WI3）并按 §4.3 手写 `import { "entropy-cloud/nop-core@0.1.0", }`；INV/W-1..W-4 注释逐字沿用；`moon fmt` 归一（仅空白）+ `moon info` 重生成 `pkg.generated.mbti`。原型未动；原型 `.mbt` 6 文件与 `src/` 对应文件经 diff 确认零差异（含测试块），无警告抑制属性。成员级包级计数（`moon test -p entropy-cloud/nop-eql --target <t>`）：wasm/js/wasm-gc/native 各 13/13。
- 偏差（最小、已裁决理由）：根 `moon.work` members 增 `modules/nop-eql`（计划 targets 未列）——新 module 不入 members 则 workspace 全树门禁（moon-check-all/moon-test-all）不覆盖它，Goal「全树门禁不回退 + 13 test 计入全树计数」无法达成；沿 WI4 既有模式。其余偏差无。Phase 2 落地——module-map §2 行 2 来源列改「已提升为正式 module」口径（示例切换仍归 WI18）；日志 `docs/logs/2026/12-26.md` 增一节；`NOP_PG_LIVE_TESTS` 未设；moon-test-all 全树实跑计数 wasm 382/382、js 362/362、wasm-gc 356 pass + 4 unsupported、native 385 pass + 2 unsupported（相对 WI4 基线各 +13）。

## Closure

- dispatch audit #audit-20261226-2026-12-26-2010-wi5-nop-eql-promotion-plan-1-9c41d02e to wi5-closure-auditor
- pairing-gap note: closure audit 由 wi5-closure-auditor 冷启动实跑，本计划 Closure 段未发现对应 audit dispatch 行（仅 draft review dispatch #review-...-1-7eebb11e 在案）； coordinator 补 dispatch 行。
- accepted #audit-20261226-2026-12-26-2010-wi5-nop-eql-promotion-plan-1-9c41d02e: cold-start audit PASS — 7/7 verify keys 实跑 exit 0（moon clean 后冷跑 check 209 tasks / check-all 370 tasks；moon test --target all：wasm 382/382、js 362/362、wasm-gc 356+4 unsupported、native 385+2 unsupported；NOP_PG_LIVE_TESTS 未设；成员包级 wasm/js/wasm-gc/native 各 13/13；age-docs 三检查 exit 0；plan-status --check PASS）。Substance 全实：moon.mod §4.4 全量（无 homepage、repository=""、license MIT、source="src"、手写 import nop-core@0.1.0）；moon.work members=[".","modules/nop-core","modules/nop-eql"]；git status examples/ 干净；6 个 .mbt 文件与原型逐字节 diff 零差异（ast/sqlgen/contract/driver/lexer/parser），moon.pkg 仅 import 路径一处差异，pkg.generated.mbti 仅包名/别名限定差异；13 test 块在案；INV/W-1..W-4 头逐字沿用；README current-tense；module-map §2 行 2 已同步；日志节在案；无 `#warnings` 抑制属性。偏差裁决：①moon.work 增 members 沿 §5.4 目标布局与 WI4 先例，接受；②moon.mod 手写 import 块正是 §5.4 step 5 明文（未发布成员不能 moon add），接受。receipt 语法核对：7 条 `- pass <key> <runId> exit=<code>` 行齐整，Executor exec-wi5-1，别名 @vae 选择已注记。

（审计 provenance：auditor wi5-closure-auditor / actor audit-wi5-1，2026-12-26，branch main 未提交工作树冷实跑；执行者与审计者、与 plan reviewer 互异。）

## Deferred But Adjudicated

（示例 import 切换 → WI18；CI → WI3；nop-timeseries-query 的 SqlDesc 统一 → WI15）
