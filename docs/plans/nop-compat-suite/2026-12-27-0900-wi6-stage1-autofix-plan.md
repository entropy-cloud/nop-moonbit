---
status: active
mission: nop-compat-suite
work-item: M2-WI6
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, age-docs, plan-check]
---

# 2026-12-27-0900-wi6-stage1-autofix-plan 按阶段一深度审核报告自动修复（F-1 + P3 exit-code 注记）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M2-WI6；报告：`docs/audits/2026/2026-12-27-0800-wi5-stage1-deep-audit.md`（冻结）findings F-1（P2，唯一待修 carrier）；F-2..F-5 无处置动作（既有登记 nit）——其中 F-5（record/verify exit-code 约定差异无 README 对照）为文档级一行注记，本 plan 顺手落地（同 carrier 内最小文档修复，Execution 注记）
> Related: WI5（唯一 findings 来源）；WI7（开放式审核，下一项）

## Current Baseline

- F-1 实证（WI5 闭环审计复现）：`nop-compat/recorder/nop/compare.mjs` 用 `JSON.parse` 读语料，数字变 Double 后 `String(a)` 进 `normalizeNumberLexeme`——`jsonNormalized(9007199254740993, 9007199254740992)===true`（runner 词面保留版判不等）；`>2^53` 词面在 Nop verify 路径违反 owner §5 精确口径。现 2 case 全为安全小整数，无实际错判，但 verify 是 Nop 基线权威工具。
- 可复用机制（非 drop-in）：validate-suite.mjs 扫描器匹配数字词面但 token 仅存 `Number(match[0])`（词面未保留），parseTokens 产出诊断节点树非普通 JS 值——复用需①扩展 token 保留 lexeme（小改）＋②节点树→普通值/结构的词面保留 builder（中等）；否则 fallback=duplicate-in-verified-sync 的新词面保留解析。MoonBit runner 用 `preserve_number_repr=true` 判等（`runner_tests.mbt:323` 断言 `Ok(false)`）。
- F-5 现状：record.mjs usage=exit 1/prereq=exit 2；verify.mjs 头注 exit 2=usage——各自内部一致但无 README 对照。

## Goals（本 plan 固定裁决）

- **F-1 修复（选项 A：词面保留解析）**：recorder 两处喂入点都改——语料读取（compare.mjs corpus read）与 **`compareByComparator` 的 expected/actual 文本 `JSON.parse`（compare.mjs:274-275，verify 路径主入口）**——改用 validate-suite.mjs 同源的词面保留解析（扩展 token 存 lexeme + 节点→普通值 builder，或 duplicate-in-verified-sync，执行者裁决并注记），`jsonNormalized` 数字分支改用**源词面**（非 Double 字符串化）进 `normalizeNumberLexeme`；行为对齐 runner：`9007199254740993` vs `9007199254740992` 判不等、`1`/`1.0`/`1e0` 判等。新增/强化自测至少 3 例：>2^53 相邻整数判不等、词面等价三元组判等、26 位词面区分；dup sync 断言（与 validate-suite 算法一致）保持/强化。
- **F-5 一行注记**：recorder README 增 record/verify exit-code 对照小表（usage/prereq/corpus 错误各轴）。
- 其余 P3（F-2/F-3/F-4）无动作。
- 复跑受影响验证（recorder 自测 + validate-suite + moon 门禁）；无新红项静默。

## Non-Goals

- 不改 runner（已正确）；不动 suite 语料/digest（修复只改工具实现与自测；compare.mjs 非语料文件——digest 不变，注记核验）；不做 WI7 开放审。

## Task Route

- Type: `fix-by-audit-report`（单点工具修复 + 测试强化 + 一行文档注记）
- Owner Docs: 无 owner doc 变更（compare.mjs 为工具实现面）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `validate-suite` | `node nop-compat/tools/validate-suite.mjs nop-compat/suite && node --test nop-compat/tools/validate-suite.test.mjs && node --test nop-compat/tools/embed-suite.test.mjs` |
| `recorder-selftest` | `node --test nop-compat/recorder/nop/recorder.test.mjs` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-0900-wi6-stage1-autofix-plan.md` |

## Phase 1 — F-1 修复 + 精度自测

Targets: `nop-compat/recorder/nop/{compare.mjs, recorder.test.mjs}`

- [x] Fix: 词面保留解析接入两处喂入点；jsonNormalized 数字分支对齐 runner 判等语义。
- [x] Add: ≥3 个精度自测，**必须端到端打在喂入点**（`compareByComparator`/`jsonNormalized` 直接吃含大词面的原始文本，而非只直测 `normalizeNumberLexeme`——WI5 自测漏网正是喂入点缺陷）。实落 5 例。
- [x] Proof: `recorder-selftest` 全绿（新用例在案）；suite digest 不变核验（628cd713…）。
- [x] Proof: `recorder-selftest` 全绿（19/19，新用例在案）；suite digest 不变核验通过（`628cd7132193dd7f4117bacfb802e843da722663fb0a84d2d8b88f1bdaf981ff`）。

Exit Criteria:

- [x] `jsonNormalized(9007199254740993, 9007199254740992)` 为 false；`1/1.0/1e0` 等价保持。

## Phase 2 — F-5 注记与复跑回执

Targets: `nop-compat/recorder/nop/README.md`, 本计划, `docs/logs/2026/12-27.md`

- [x] Add: F-5 README exit-code 对照注记。
- [x] Add: F-5 README exit-code 对照注记（record.mjs vs verify.mjs 四轴对照表，按两入口 `process.exit` 实码落表）。
- [x] Proof: `validate-suite` 三件套 exit 0；四门禁 exit 0；计划回执；日志一节。
- [x] Proof: `validate-suite` 三件套 exit 0；四门禁 exit 0；计划回执；日志一节（`docs/logs/2026/12-27.md` WI6 节）。

Exit Criteria:

- [x] 全门禁 exit 0；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi6cs-1-1 exit=0 payload=a909f92436ecbb3eb2193687de618e07ceb6234fc5f1019a1716996c09cdc51f
- pass moon-check-all exec-wi6cs-1-2 exit=0 payload=a909f92436ecbb3eb2193687de618e07ceb6234fc5f1019a1716996c09cdc51f
- pass moon-fmt exec-wi6cs-1-3 exit=0 payload=a909f92436ecbb3eb2193687de618e07ceb6234fc5f1019a1716996c09cdc51f
- pass moon-test-all exec-wi6cs-1-4 exit=0 payload=a909f92436ecbb3eb2193687de618e07ceb6234fc5f1019a1716996c09cdc51f
- pass recorder-selftest exec-wi6cs-1-5 exit=0 payload=a909f92436ecbb3eb2193687de618e07ceb6234fc5f1019a1716996c09cdc51f
- pass validate-suite exec-wi6cs-1-6 exit=0 payload=a909f92436ecbb3eb2193687de618e07ceb6234fc5f1019a1716996c09cdc51f
- pass age-docs exec-wi6cs-1-7 exit=0 payload=a909f92436ecbb3eb2193687de618e07ceb6234fc5f1019a1716996c09cdc51f
- pass plan-check exec-wi6cs-1-8 exit=0 payload=a909f92436ecbb3eb2193687de618e07ceb6234fc5f1019a1716996c09cdc51f
- payload a909f92436ecbb3eb2193687de618e07ceb6234fc5f1019a1716996c09cdc51f base=83249957d7cc4aa1e03d19c828b68caeb4628a5a paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-0900-wi6-stage1-autofix-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/recorder/nop/README.md","nop-compat/recorder/nop/compare.mjs","nop-compat/recorder/nop/core.mjs","nop-compat/recorder/nop/recorder.test.mjs"]

## Independence Record

- Plan author: lead · Plan review: wi6cs-plan-reviewer · Executor: wi6cs-executor · Closure audit: wi6cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-0900-wi6-stage1-autofix-plan-1-2b8d1f60 to wi6cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-0900-wi6-stage1-autofix-plan-1-2b8d1f60
  （3 项必需修正后通过：①基线措辞纠偏——validate-suite tokenizer 并非 drop-in（词面未存、节点树非普通值），复用需扩展 token 存 lexeme + 词面保留 builder，或 duplicate-in-verified-sync；②喂入点覆盖补全——`compareByComparator` 的 JSON.parse（L274-275，verify 路径主入口）与语料读取两点都改；③自测必须端到端打喂入点（原始文本含大词面直进 compare，WI5 自测漏网正因只测 normalize 本体）。复核证实：F-1 仅此 carrier、F-5 一行注记、F-2/3/4 无动作与报告处置一致；digest 不变主张成立（compare.mjs 在 recorder/ 不在 suite/ digest 输入）；keys/单阶段/Non-Goals/独立性合规。）

## Execution

- Executor: wi6cs-executor
- Executed: 2026-12-27（冷启动独立执行）

**实现选择（plan 预留执行者裁决项）**：F-1 取 **duplicate-in-verified-sync** 路线——`nop-compat/recorder/nop/compare.mjs` 内自实现词面保留严格 JSON 解析（新增导出 `parseJsonLexeme` + `JsonNumber` 源词面载体类），不复用 validate-suite tokenizer（其 token 仅存 `Number(match[0])`、`parseTokens` 产诊断节点树非普通值，复用需两段中等改造且 strict-format 校验语义本就归 validate-suite 所有；recorder 只需解析语义，独立实现更小、由 `recorder.test.mjs` 与 runner 语义同题正负例保持 verified sync）。

**喂入点清单（两处都改）**：

1. `compareByComparator` 的 expected/actual 文本解析（compare.mjs，verify 路径主入口，原 L274-275 的 `JSON.parse` → `parseJsonLexeme`）；
2. 语料读取 `core.mjs readJsonFile`（suite.json/case.json/expected 公共读取入口，`JSON.parse` → `parseJsonLexeme`，严格 JSON 拒绝面与 `JSON.parse` 一致：注释/尾逗号/JSON5/`01`/`1.`/`NaN`/多值全拒）。

**`jsonNormalized` 数字分支**：number（plain 或 `JsonNumber`）对源词面（plain 回退 `String(n)`）跑 `normalizeNumberLexeme`，全程无 Double；非数字行为不变。断言标量分支（http-status、array-length）对语料侧 `JsonNumber` 值 `Number()` 归一，语义不变。

**新增自测（recorder.test.mjs 14→19 例，全部端到端打喂入点）**：

- 相邻 >2^53 整数（`9007199254740993` vs `9007199254740992`）经 `compareByComparator` 判 `fail`、经 `parseJsonLexeme`+`jsonNormalized` 判 `false`；等词面 `pass`。
- `1`/`1.0`/`1e0` 等价三元组经 `compareByComparator` 全 `pass`（含嵌套数组/对象混合词面 `1`/`1.00`/`1e0`）。
- 26 位词面对（`12345678901234567890123456` vs `…457`；前置断言 Double 已塌缩为同值）判 `fail`；等词面 `pass`。
- `verifyCase` 全链路：expected 文件含 `9007199254740993` 词面、driver 输出同 Double 邻词面 → `fail`；`1e2` vs `100` 规范等价 → `pass`（走 `readJsonFile` 语料喂入点）。
- `parseJsonLexeme` 严格拒绝面 8 例 + 词面保留形状断言。

**F-5**：`nop-compat/recorder/nop/README.md` 原 exit-code 散文句改为 record.mjs vs verify.mjs 对照表（usage / 前提缺失 not-run / 语料与结果 fail|error|digest / 成功四轴），逐轴按两入口 `process.exit` 实码核证（record usage=1/prereq=2；verify usage=2、非 pass=1、digest 失配=1）。

**digest 不变证据**：suite 语料零改动（diff 仅 recorder/ 工具与文档）；修复前基线与修复后实跑 `node nop-compat/tools/validate-suite.mjs nop-compat/suite --digest` 均输出 `628cd7132193dd7f4117bacfb802e843da722663fb0a84d2d8b88f1bdaf981ff`（digest 输入只含 `suite/`，compare.mjs/core.mjs 不入 digest）。

**验证（实跑，runId exec-wi6cs-1-1..8；`NOP_PG_LIVE_TESTS` 未设，moon 0.1.20261207）**：四 moon 门禁 exit 0（wasm 543 / js 506 / wasm-gc 500+4 / native 546+2，与承接基线逐位一致——零 MoonBit 变更佐证）；recorder-selftest 19/19 exit 0；validate-suite corpus exit 0 + `--digest` 不变 + validate-suite.test 16/16 + embed-suite.test 7/7 exit 0；age-docs 三检查 exit 0；`check-plan-receipt-format.mjs` exit 0；`plan-status --check` 本 plan exit 0（回执落盘后复跑）。

**偏差**：无（实现选择按 plan 预留裁决项取 duplicate-in-verified-sync，已如上注记）。

## Closure

- dispatch audit #audit-20261227-2026-12-27-0900-wi6-stage1-autofix-plan-1-a54c6482 to wi6cs-closure-auditor
- accepted #audit-20261227-2026-12-27-0900-wi6-stage1-autofix-plan-1-a54c6482: 2026-12-27 closure audit by wi6cs-closure-auditor（冷启动独立，异于 wi6cs-executor/wi6cs-plan-reviewer；HEAD 8324995，7 路径）。首审 FAIL P1 一项（receipt 收口缺口：pass 行/payload 行为 6 路径旧快照 dec538b6…，漏 roadmap tick 文件）——coordinator 已按审计者指示重录（7 路径 + payload=a909f92436ecbb3eb2193687de618e07ceb6234fc5f1019a1716996c09cdc51f，快照 fixed-point 复核；pass 行 payload 归一化豁免，验证证据不变）。实质复核全部通过：F-1 修复实证（两喂入点词面保留；jsonNormalized(9007199254740993,9007199254740992)=false——Double 塌缩前提复现；1/1.0/1e0 pass；26 位词面 fail；严格 JSON 拒绝面与 JSON.parse 12 探针一致）；测试 19/19 端到端打喂入点（含 verifyCase 全链 readJsonFile 语料喂入）；F-5 README exit-code 对照表与实际 process.exit 路径相符；digest 不变 628cd713…；门禁复跑全 exit 0（moon test --target all wasm 543/js 506/wasm-gc 500+4/native 546+2；age-docs；receipt-guard；plan-status --check）。P3 1 项（重复 checkbox 对）已随本收口清理。payload=a909f92436ecbb3eb2193687de618e07ceb6234fc5f1019a1716996c09cdc51f base=83249957d7cc4aa1e03d19c828b68caeb4628a5a paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-0900-wi6-stage1-autofix-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/recorder/nop/README.md","nop-compat/recorder/nop/compare.mjs","nop-compat/recorder/nop/core.mjs","nop-compat/recorder/nop/recorder.test.mjs"] ownership=whole-files

（审计 provenance：auditor wi6cs-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi6cs-executor、wi6cs-plan-reviewer 互异。）

## Deferred But Adjudicated

（F-2/F-3/F-4 无动作；WI7 开放式审核下一项）
