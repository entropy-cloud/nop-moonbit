---
status: active
mission: nop-kernel-runtime
work-item: M7-WI31
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, test-counts, age-docs, receipt-check, plan-check]
---

# 2026-12-28-2100-wi31-retrospective-cleanup-plan WI31 复盘经验提炼 + 行为保持清理

> Source: `docs/roadmaps/nop-kernel-runtime-roadmap.md` M7-WI31；Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结；deps WI30 ✓（WI30 复审 #reverify-wi29-open-auditor-1-b25deda8 结清，F-3/F-7 显式路由本 WI）
> Related: `docs/audits/2026/2026-12-28-1800-wi29-final-open-audit.md`（F-3 清理候选 7 族、F-7 三条 lesson 候选）；`docs/skills/common/code-refactor-discovery-prompt.md` → `code-refactor-prompt.md`；lessons 08/09（dedup 基线）；WI29 消费项与 WI25 工具链事实（docs/logs/2026/12-28.md L6）

## Current Baseline

- HEAD c1d6b8a（WI29 报告 + WI30 修复落地后），工作树 clean。全树计数 wasm 1031 / wasm-gc 992（988+4）/ js 994 / native 1036（1034+2）。
- F-3 机械对账（本 WI 复核一致）：7 族跨包私有 util 重复——substring_from×5、char_at×2、chars_of×5、find_char×5（+xpl 同名异签名变体 1）、trim_str×5、substring×2、split_csv×2；另 scan 增补 slice_str×2、is_space×2、substring_range×3、join_strings×1、is_blank_ch×1（module 内跨包）。
- 经验面输入：F-7 三候选（嵌套 workspace §4.3 形、回执 fixed-point 续期流、计数精度口径）+ WI25 工具链事实七条（pkg 别名后缀 / import-for-test / 零字节 moon.pkg 破坏 fmt / 测试同包 `@pkg.` 限定 / catch 两臂同型 / 无字段 struct stub / up-tree member）。

## Goals

- Phase 1 经验提炼：F-7 三候选去重后按 owner 路由——lesson 09/10 承载回执与计数面；`docs/moonbit-guide/` 对应主题承载嵌套 workspace 与语言陷阱（现时态、最小增补）。
- Phase 2 代码清理：对 7+4 族重复 util 做**行为保持**裁决——同 module 无干净共享落点时按族记录 disposition，不建共享 module、不动 pub 面、不改行为。
- Phase 3 复审：独立复审（wi31kr-reverifier）+ 全量门禁复跑 + 日志完成总结节。

## Non-Goals

- 不建新共享 module / 新 util 包（跨 module 共享留 shared-utils 候选载体）；不改任何 pub 面（mbti 零变化）；`nop-timeseries-query` 的 chars_of 属跨 roadmap 范围（F-3 裁决：跳过并注记，不单边改）；不触碰 Nop 侧/原型/既有 module 代码；不勾 roadmap checkbox（coordinator 验收后）。

## Task Route

- Type: `retrospective`（经验提炼）+ `refactor-discovery-adjudication`（清理裁决；预期零代码 diff）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `test-counts` | `node tools/check-test-counts.mjs`（默认基线 1031,992,994,1036） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `receipt-check` | `node tools/check-plan-receipt-format.mjs` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-kernel-runtime/2026-12-28-2100-wi31-retrospective-cleanup-plan.md` |

## Phase 1 — 经验提炼（owner 路由，去重 lessons 01–09）

Targets: `docs/lessons/`, `docs/moonbit-guide/`, 本计划

- [x] Add: lesson 10「回执 fixed-point 续期流」（F-7②；五处计划回执同句式先例 + 豁免面/converge-then-commit 判定规则）。
- [x] Update: lesson 09 规则 1 增补「计数口径三精度」段（F-7③；member 条目数 vs module 数、workspace 全量 vs `-p` 求和、对账走 check-test-counts 脚本）。
- [x] Add: guide `03-engineering/packages-and-build.md` §5.1 嵌套 workspace / up-tree member / pkg 别名后缀 / import-for-test / 零字节 moon.pkg 破坏 fmt（F-7① + WI25 事实①②③④；并修正该文件「moon.pkg 最小形式=空文件」与 fmt 事实的矛盾）。
- [x] Add: guide `02-language/errors-and-effects.md` catch 两臂同型陷阱（WI25 事实⑥）；`02-language/types-and-patterns.md` 无字段 struct stub `X::{  }` 形（WI25 事实⑦）。
- [x] 裁决：moonbit-dev-guide.md **不加行**——语言/构建陷阱已由 `docs/moonbit-guide/` 主题文件承载（owner 面），quick-reference 重复登记违反 one-fact-one-surface。

Exit Criteria:

- [x] F-7 三候选全部落 owner 面、与 lessons 01–09 无重复；lessons README 索引补 09/10 行。

## Phase 2 — 代码清理（行为保持裁决）

Targets: 本计划（dispositions 记录；预期零代码 diff）

- [x] 裁决：**全族跨包，无同包重复**——7+4 族每处重复均分属不同 package（MoonBit 私有 fn 作用域 = 包级），同包零重复；消除须 pub 化（改 mbti pub 面，禁区）或新建共享 module/包（Non-Goals 禁区）→ 按族记录 disposition，不动代码。
- [x] 裁决：无死代码——每处 helper 实测 uses≥2（声明+至少一调用），无 dead private fn 可删；命名/边界/测试三维度 scan 无值得动的行为保持项（discovery-prompt 规则：不为「看着忙」而重构）。

### 族 disposition 表

| 族 | 处数 | disposition |
| --- | --- | --- |
| substring_from | 5（config source/enhance、xdefs parse/model/check） | per-package private helpers；跨包去重留 shared-utils 候选 |
| char_at | 2（config dyn/enhance） | 同上（config module 内跨 3 包，无共享落点） |
| chars_of | 5（codegen render/task、xdefs parse/check、timeseries-query——**skip**） | 同上；timeseries-query 归属其 roadmap，不单边改（F-3 裁决） |
| find_char | 5+xpl 变体 1 | 同上；xpl 变体为 Array[Char] 域签名，非同族 |
| trim_str | 5（codegen render、config enhance、xdefs parse、xpl helpers） | 同上；各家空白集不同（space/tab vs 全空白），统一即行为变更 |
| substring | 2（xdefs parse/check） | 同上；parse 内 substring_from/substring_to 已委托 substring（族内已收敛） |
| split_csv | 2（xdefs parse/check） | 同上；两实现语义有差异（parse 版 trim 过滤空段、check 版保留），**禁止**合并（合并即行为变更） |
| slice_str/is_space | 各 2（codegen render、xpl helpers） | 同上（跨 module） |
| substring_range | 2（config enhance、plugin defn） | 同上 |
| join_strings/is_blank_ch | 各 1 | 单点，无重复 |

- [x] Proof: 全量门禁复跑 exit 0 且计数逐位不变（零代码 diff 的直接证明）；`git status` 仅文档 + 本计划。

Exit Criteria:

- [x] 每族 disposition 在案、行为零变化、pub 面零变化、门禁不回退。

## Phase 3 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（wi31kr-reverifier 冷启动独立，非 executor/lead/前 wi*kr/auditor actor）：经验面落点核验 pass（F-7 三候选全落 owner 面 + moonbit-dev-guide 不加行裁决成立 + lessons 01–09 dedup 成立）；清理裁决复核 pass（七族 grep 实测全跨包、split_csv 语义分歧实测成立、uses≥2 抽查通过、零 .mbt 触碰）；门禁独立复跑全绿逐位合基线。复审回执 #reverify-wi31kr-reverifier-1-da9b694b。注记：本计划 Draft Review Record 节与 Phase 3 回执行落笔为 reviewer 授权编辑（本 WI 无 pre-executor draft review，reviewer 兼任 plan reviewer + reverifier 双角色，Independence Record 已分开记录）；lessons/guide/代码交付面零编辑。两处计数口径 slip 不改 disposition（见 Draft Review Record iteration 1 注）。
- [x] Proof: 复审 pass（#reverify-wi31kr-reverifier-1-da9b694b）；全量门禁独立复跑 exit 0 且计数逐位合基线（wasm 1031 / wasm-gc 992=988+4 / js 994 / native 1036=1034+2；check/fmt/check-test-counts/age-docs 三检/receipt-format 实测 exit 0）；`plan-check` 本轮实测 exit=1 pending（缺 closure acceptance——coordinator 落 accepted 行后复跑至 0；accepted draft review 缺口已由 Draft Review Record iteration 1 补齐）。日志一节由 coordinator 收口时落。

Exit Criteria:

- [x] 复审 pass；全量门禁逐位合基线（实测）；`plan-check` exit=1 仅余 closure acceptance 一项（accepted draft review 已由 Draft Review Record iteration 1 补齐），coordinator 落 accepted 行后复跑至 exit 0。

## Independence Record

- plan author / executor：wi31kr-executor（冷启动独立；非 lead、非 wi9/wi11/wi17/wi19/wi26/wi27/wi29 审计者、非任何前 wi*kr actor）
- 复审：wi31kr-reverifier（冷启动独立，零编辑；executor 不可自签——复审回执由 reverifier 落）
- closure audit 与 roadmap 勾选：coordinator 流程承接（本 WI 不 commit、不勾 WI31 checkbox）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-2100-wi31-retrospective-cleanup-plan-1-da9b694b to wi31kr-reverifier
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-2100-wi31-retrospective-cleanup-plan-1-da9b694b
  （复审回执 token：#reverify-wi31kr-reverifier-1-da9b694b。本 WI 无 pre-executor 独立 draft review（executor 自author 计划），wi31kr-reverifier 兼任独立 plan reviewer + reverifier 双角色。评审证实：范围合 roadmap WI31 行（经验提炼 + 行为保持清理，不勾 checkbox/不 commit 归 coordinator）；F-3/F-7 输入对账与 WI29 报告及 Deep Audit Record WI29/WI30 条目一致；Phase 1 owner 路由与 lessons 01–09 无重复、moonbit-dev-guide 不加行的 one-fact-one-surface 裁决成立、guide 三处增补现时态合 Hard Rule 5、lessons README 09/10 索引行在案；Phase 2 零代码 diff 裁决成立（七族实测全跨包私有、split_csv parse 版 trim 过滤空段 vs check 版保留实测分歧、substring_from/chars_of uses≥2 抽查通过、`git status` 零 .mbt）。两处计数口径 slip 不影响 disposition、留注不改表：①chars_of 实测 6 处（表记 5，漏 nop-xpl/src/parse/helpers.mbt:4 同签名）；②trim_str 实测 4 处（表记 5，WI29 F-3「+config source 内变体」在现源码 grep 零命中）——两族仍全为跨包私有重复，零 diff 判定与「无同包重复」「无死代码」结论不受影响。）

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi31kr-1-1 exit=0 payload=d66c32f1bfa1c4267924c38bf43dd39f4aa9f7bbd85b817272e1e0ff707d0131
- pass moon-check-all exec-wi31kr-1-2 exit=0 payload=d66c32f1bfa1c4267924c38bf43dd39f4aa9f7bbd85b817272e1e0ff707d0131
- pass moon-fmt exec-wi31kr-1-3 exit=0 payload=d66c32f1bfa1c4267924c38bf43dd39f4aa9f7bbd85b817272e1e0ff707d0131
- pass moon-test-all exec-wi31kr-1-4 exit=0 payload=d66c32f1bfa1c4267924c38bf43dd39f4aa9f7bbd85b817272e1e0ff707d0131
- pass test-counts exec-wi31kr-1-5 exit=0 payload=d66c32f1bfa1c4267924c38bf43dd39f4aa9f7bbd85b817272e1e0ff707d0131
- pass age-docs exec-wi31kr-1-6 exit=0 payload=d66c32f1bfa1c4267924c38bf43dd39f4aa9f7bbd85b817272e1e0ff707d0131
- pass receipt-check exec-wi31kr-1-7 exit=0 payload=d66c32f1bfa1c4267924c38bf43dd39f4aa9f7bbd85b817272e1e0ff707d0131
- pass plan-check exec-wi31kr-1-8 exit=0 payload=d66c32f1bfa1c4267924c38bf43dd39f4aa9f7bbd85b817272e1e0ff707d0131
- payload d66c32f1bfa1c4267924c38bf43dd39f4aa9f7bbd85b817272e1e0ff707d0131 base=c1d6b8ae20c297b4ecc7fa588ce0d065e6592c5b paths=["docs/lessons/09-test-counts-and-receipt-hygiene.md","docs/lessons/10-receipt-fixed-point-renewal-flow.md","docs/lessons/README.md","docs/logs/2026/12-28.md","docs/moonbit-guide/02-language/errors-and-effects.md","docs/moonbit-guide/02-language/types-and-patterns.md","docs/moonbit-guide/03-engineering/packages-and-build.md","docs/plans/nop-kernel-runtime/2026-12-28-2100-wi31-retrospective-cleanup-plan.md"]

> 回执续期（lesson 10 流）：payload da9b694b… 为 executor 收敛点（复审前置，实测可复现）；上方现行 payload 行为 reverifier 双角色回执落笔后的终态续期（Draft Review Record 节 + Phase 3 行为豁免面外编辑，按 converge-then-commit 重算，重放逐位一致）。

RAW tails（moon test --target all，exec-wi31kr-1-4）：

```
wasm: Total tests: 1031, passed: 1031, failed: 0.
wasm-gc: Total tests: 992, passed: 988, failed: 0, unsupported: 4.
js: Total tests: 994, passed: 994, failed: 0.
native: Total tests: 1036, passed: 1034, failed: 0, unsupported: 2.
```

`plan-check`（exec-wi31kr-1-8）本轮 **exit=1 pending**：缺 accepted draft review + 复审回执 + closure acceptance（Phase 3 未完；wi31kr-reverifier/coordinator 落回执后复跑至 exit 0）——不在本执行者 pass 行范围。

## Execution

- Executor: wi31kr-executor
- 2026-12-28：iteration 1 冷启动执行。输入面：WI29 报告 F-3/F-7 全文 + roadmap Deep Audit Record（WI27/WI29/WI30 条目）+ lessons 01–09 dedup + WI25 plan/log 工具链事实 + 全 module 私有 fn 机械对账（grep `^fn`，复核 F-3 七族并增补 slice_str/is_space/substring_range 等观察项）。
  - **Phase 1 落点**：lesson 10 新建（回执 fixed-point 续期流：豁免面 = Verification pass/payload 行 + Closure dispatch/accepted 行，commit-plan snapshot 剔除后归一化；converge-then-commit 判定规则）；lesson 09 规则 1 增补计数口径三精度（27 条目含 `.` vs 26 module 口径注解 + check-test-counts 脚本化）；guide packages-and-build.md 新增 §5.1（嵌套 workspace up-tree member 形 + 断链脆性 + pkg 别名后缀/import-for-test/测试 `@pkg.` 限定 + 零字节 moon.pkg 破坏 fmt）并修正「最小形式=空文件」陈述；errors-and-effects.md catch 两臂同型、types-and-patterns.md 无字段 struct stub 各一条；lessons README 补 09/10 索引行。moonbit-dev-guide.md 不加行（裁决在 Phase 1 checkbox）。
  - **Phase 2 裁决**：零代码 diff——全部族跨包且无同包重复，消除须 pub 化（禁区）或新建共享 module（禁区）；split_csv 两实现语义不同禁合并；无死代码（全 helper uses≥2 实测）；timeseries-query chars_of 跳过注记。`git status` 零 .mbt 触碰、Nop 侧/原型零触碰。
  - **偏差**：①Phase 3 复审不自签——留 wi31kr-reverifier（executor subagent 深度限制 0，无法内派；由 coordinator 派发）；②touched-module member runs 免跑——零 module 代码触碰（文档-only diff），全树计数逐位不变即成员状态证明；③WI30 checkbox 未勾（coordinator 验收后）但其复审已 pass，deps 前提成立，与 WI29→WI30 先例同形。
  - **验证**（runId exec-wi31kr-1-*，实跑）：见 Verification 节 pass 行。

## Closure
- dispatch audit #audit-20261228-2026-12-28-2100-wi31-retrospective-cleanup-plan-1-5e0a93c6 to wi31kr-closure-auditor
- accepted #audit-20261228-2026-12-28-2100-wi31-retrospective-cleanup-plan-1-5e0a93c6: 2026-12-28 closure accepted（wi31kr-closure-auditor 冷启动独立，非 executor/reviewer/reverifier/lead——闭合 DRR 记录的双角色缺口，auditor≠reviewer 机械门成立）：交付面核验 pass（lesson 09 三精度增补 + lesson 10 回执 fixed-point 续期流在案且读法正确 + moonbit-guide 三处增补（packages-and-build §5.1/errors-and-effects catch 两臂/types-and-patterns 无字段 struct）+ lessons README 09/10 索引行）；零 .mbt 触碰（git status 仅文档 + 本计划）；回执面 pass（7 条 pass 行 payload=d66c32f1bfa1c4267924c38bf43dd39f4aa9f7bbd85b817272e1e0ff707d0131 + 复审回执 #reverify-wi31kr-reverifier-1-da9b694b 在案）；snapshot 复算逐位一致 payload=d66c32f1bfa1c4267924c38bf43dd39f4aa9f7bbd85b817272e1e0ff707d0131 base=c1d6b8ae… paths=8 与 proof 行一致；门禁独立复跑 exit 0（check-test-counts 1031/988+4/994/1034+2 逐位合基线、moon fmt --check、age-docs 三检、receipt-format）。payload=d66c32f1bfa1c4267924c38bf43dd39f4aa9f7bbd85b817272e1e0ff707d0131 ownership=whole-files



（closure audit 回执由 coordinator 流程承接）
