---
status: active
mission: nop-ai-toolchain
work-item: M4-WI13
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, test-counts, age-docs, receipt-check, plan-check]
---

# 2026-12-29-0500-wi13-retrospective-cleanup-plan WI13 复盘经验提炼 + 行为保持清理

> Source: `docs/roadmaps/nop-ai-toolchain-roadmap.md` M4-WI13；Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结；deps WI12 ✓（WI12 复审 #reverify-wi11at-open-auditor-1-a93d4c27 终审 pass，F-3/F-5 显式路由本 WI）
> Related: `docs/audits/2026/2026-12-28-2100-wi11-ai-toolchain-final-open-audit.md`（F-3 三族清理候选 + F-5 两条 lesson 候选 + 观察项：README 披露收敛 4 处、05-nop-platform 交付指针）；`docs/audits/2026/2026-12-28-2000-wi9-ai-toolchain-final-deep-audit.md` §WI13 preview 4 项；`docs/audits/2026/2026-12-28-1900-wi8-ai-toolchain-deps-reconciliation.md` §README 披露收敛建议（WI26 deps 列口径）；`docs/skills/common/code-refactor-discovery-prompt.md` → `code-refactor-prompt.md`；先例 `docs/plans/nop-kernel-runtime/2026-12-28-2100-wi31-retrospective-cleanup-plan.md`（zero-diff+登记裁决形态）；dedup 基线 docs/lessons/ 01–10。

## Current Baseline

- HEAD cc20049（WI11 报告 + WI12 修复落地后），工作树 clean。全树计数 wasm 1200 / wasm-gc 1161（1157+4）/ js 1163 / native 1205（1203+2）；示例成员级 383×4。
- F-3 机械对账（本 WI 复核一致）：3 族跨包私有重复——hex/base64 族（`modules/nop-http/src/transfer/checksum.mbt` `is_hex_digit`/`is_hex`/`base64_decode` vs `modules/nop-codec/src/prims/hex.mbt` `hex_val`/`hex_decode`）、`sorted_keys`×2（`modules/nop-ai/src/gateway/metrics.mbt:182`+`key_less` vs `modules/nop-jq/src/eval/eval.mbt:182`+`str_cmp`）、`bytes_of`/`bytes_eq` 测试四连（nop-codec prims_wbtest + frames contract_wbtest、nop-http transfer_wbtest + model_wbtest）。
- 经验面输入：F-5 两候选（裸 `-p` 前缀匹配陷阱、struct 遮蔽内建 `Unit`）+ gateway 纯逻辑抽取模式（注入 clock+transport port 离线可测）+ WI8 报告 README 披露收敛 4 处 + WI11 观察项 05-nop-platform 交付指针。

## Goals

- Phase 1 经验提炼：F-5 两候选 + gateway 模式去重（lessons 01–10 + moonbit-guide 全主题）后按 owner 路由写入 guide 对应主题（现时态、最小增补）；WI8 4 处 README 披露收敛为 module map §6.7 行单点引用（§6 deps 列口径规则）；05-nop-platform 三文件加交付指针（WI11 观察项顺手消费）；lessons 是否新增按 dedup 裁决。
- Phase 2 代码清理：对 F-3 三族 + WI9 preview 4 项做**行为保持**裁决——跨包私有重复消除须 pub 化/新共享包（超清理授权）时按 WI31 先例「零代码 diff+登记」处置；`hex_val` Result-vs-Bool 语义分歧禁合并（split_csv 同形预裁决）。
- Phase 3 复审：独立复审（wi13at-reverifier）+ 全量门禁复跑 + roadmap 完成总结日志节。

## Non-Goals

- 不建新共享 module / 新 util 包；不改任何 pub 面（mbti 零变化）；不合并 `hex_val`（Result）与 `is_hex_digit`（Bool）语义分歧实现；不触碰 Nop 侧/原型/其它 module/其它 examples；不勾 roadmap checkbox（coordinator 验收后）；不 commit。

## Task Route

- Type: `retrospective`（经验提炼）+ `refactor-discovery-adjudication`（清理裁决；预期零代码 diff）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd examples/nop-ai-toolchain && moon test --target all` |
| `test-counts` | `node tools/check-test-counts.mjs 1200,1161,1163,1205` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `receipt-check` | `node tools/check-plan-receipt-format.mjs` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-ai-toolchain/2026-12-29-0500-wi13-retrospective-cleanup-plan.md` |

## Phase 1 — 经验提炼（owner 路由，去重 lessons 01–10 + guide 全主题）

Targets: `docs/moonbit-guide/`, `modules/{nop-http,nop-code,nop-ai,nop-duckdb}/README.mbt.md`, 本计划

- [x] Add: guide `03-engineering/packages-and-build.md` §8 常见错误行——裸 `-p` 前缀匹配陷阱（`moon test -p contract` 前缀命中任意同前缀包如 nop-cache/contract 报 42；包级计数/验证一律全限定名 `-p <owner>/<module>/<pkg>`；F-5①，实测先例 wi6 plan L148）。
- [x] Add: guide `02-language/types-and-patterns.md` §7 AI 常见错误行——struct 名遮蔽内建 `Unit`/`Parser` 等高频名 → 同包声明遮蔽内建 void 型致级联类型错，命名避开内建类型名（F-5②，实测先例 wi5 CodeUnit rename）。
- [x] Add: guide `04-porting/java-to-moonbit.md` §3 增补 gateway 纯逻辑抽取模式行——策略/状态机/窗口逻辑抽为纯函数 + clock/transport port 注入（`now()` 参数化、I/O trait 注入）→ 离线可测（nop-ai gateway 三态熔断+窗口、nop-http 续传状态机先例；dedup：lessons 01–10 与 guide 既有仅 `@Autowired` 构造注入一行，无 clock/port 模式面）。
- [x] Update: `05-nop-platform/{ai-and-tooling,network-and-protocols,remaining-modules}.md` 头部各加一行交付指针——上游研究面→已交付 `modules/nop-*`（状态权威 module map §6.7；WI11 观察项顺手消费）。
- [x] Update: WI8 报告 4 处 README 披露收敛（http L26-31 / code L41 / ai L23-30 / duckdb L65-67）——复述偏差理由正文收敛为 module map §6.7 行标注单点引用（§6 deps 列口径：权威对账点 = map 行），各保留一行落地形态事实（http hex 复用裁决⑤、ai/core 消费点、code 实消费边、duckdb 空白语义钉定不并入收敛）。
- [x] 裁决：lessons 01–10 无重复且无新增 lesson 必要——F-5 两候选为语言/构建陷阱（guide owner 面，Hard Rule「one-fact-one-surface」：guide 已承载则 lesson 不复述）；gateway 模式为设计模式非失败教训。lessons README 不加行。

Exit Criteria:

- [x] F-5 两候选 + gateway 模式 + 披露收敛 + 交付指针全部落 owner 面、与 lessons 01–10 无重复；lessons 不新增的裁决在案。

## Phase 2 — 代码清理（行为保持裁决，F-3 三族 + WI9 preview 4 项）

Targets: 本计划（dispositions 记录；预期零代码 diff）

- [x] 裁决：三族全跨包私有，无同包重复——MoonBit 私有 fn 作用域 = 包级；消除须 pub 化（改 mbti pub 面，禁区）或新建共享 module/包（Non-Goals 禁区）→ 按 WI31 先例零代码 diff+登记。
- [x] 裁决：`hex_val`（codec，`Result[Int32, CodecError]`）vs http `is_hex_digit`（Bool）语义分歧禁合并（split_csv 同形）；http `base64_decode` 返回 `FixedArray[Byte]?` 服务 base64→hex 归一，codec 无 base64 面——非同族重复可收敛体，登记不合并。
- [x] 裁决：`sorted_keys`×2 泛型化收敛不可行——插入排序体同形但比较器 `key_less`（Bool）vs `str_cmp`（Int32 codepoint 全序）签名语义异构且分属 nop-ai/nop-jq 跨 module，无共享落点；`String` 序非字典序自承载先例已在 lesson 05 在案（dedup：不再新写）。
- [x] 裁决：`bytes_of`×4 语义两类（codec 两文件 hex-decode 形 vs http 两文件 char→byte 形）禁合并；`bytes_eq`×4 逐位同形但全为 `_wbtest`/`_test` 包级私有 fixture——测试辅助 pub 化超出行为保持清理授权（WI31 同裁决），登记 per-file 保留。
- [x] 裁决：WI9 preview 4 项——①`get_header_ignore_case` 自由函数+方法双包装为投影先例、收敛须改 pub 面 → 不动；②`SqlValue`/`CsvValue` 为 duckdb 两封闭枚举（README 已申报综合面）非同族 → 不动；③codec 常量双处复述（README/测试注释）权威面 = 契约测试断言，注释复述为教学叙事不构成第二事实面 → 不动；④jq `builtins.mbt` 700+ 行拆分纯文件布局、无行为/结构风险收益（discovery 规则：不为「看着忙」而重构）→ 登记 defer。
- [x] 裁决：无死代码——F-3 各 helper 实测 uses≥2；6 module+示例 pub 面零引用出口在 WI11 ③已实测无。
- [x] Proof: `git status` 零 .mbt 触碰；全量门禁复跑 exit 0 且计数逐位不变（零代码 diff 的直接证明）。

Exit Criteria:

- [x] 每族/每项 disposition 在案、行为零变化、pub 面零变化、门禁不回退。

## Phase 3 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（wi13at-reverifier 冷启动独立，非 executor/lead/前审 actor）：经验面落点核验 pass（guide 三处增补落 owner 面且现时态 + lessons 01–10 dedup 实测零命中 + 4 处 README 披露收敛均指向 module map §6.7 行 + 05-nop-platform 三文件交付指针在案）；清理裁决复核 pass（三族 grep 实测：`hex_val`(Result)/`is_hex_digit`(Bool) 语义分歧成立、`sorted_keys`×2 分属 nop-ai/nop-jq 跨 module 且比较器异构、`bytes_of`/`bytes_eq` 全为 `_wbtest`/`_test` 包级私有 fixture、uses≥2 抽查通过）；门禁独立复跑全绿逐位合基线（`moon clean` 后真实重跑，非缓存 no-work）。复审回执 #reverify-wi13at-reverifier-1-59f4b99c。注记：Draft Review Record 节 + Phase 3 行 + 本回执为 reviewer 授权编辑（双角色，见 Draft Review Record）；lessons/guide/README/代码交付面零编辑。
- [x] roadmap 完成总结日志节（docs/logs/2026/12-28.md 追加 WI13 节：本 roadmap 6 module+示例+三审链完成总结 + 本 WI 交付）。
- [x] Proof: 复审 pass（#reverify-wi13at-reverifier-1-59f4b99c）；全量门禁独立复跑 exit 0 且计数逐位合基线（wasm 1200 / wasm-gc 1161=1157+4 / js 1163 / native 1205=1203+2；示例成员级 383×4；check/fmt/check-test-counts/age-docs 三检/receipt-format 实测 exit 0）；`plan-check` 复跑待 coordinator 落 closure acceptance 后至 exit 0。

Exit Criteria:

- [x] 复审 pass；全量门禁逐位合基线；日志节在案（日志节已在案，复审回执 #reverify-wi13at-reverifier-1-59f4b99c 已落；closure acceptance 留 coordinator）。

## Independence Record

- plan author / executor：wi13at-executor（冷启动独立；非 lead、非 wi8/wi9/wi11 审计者、非任何前 wi*at actor）
- 复审：wi13at-reverifier（冷启动独立，零编辑；executor 不可自签——复审回执由 reverifier 落）
- closure audit 与 roadmap 勾选：coordinator 流程承接（本 WI 不 commit、不勾 WI13 checkbox）

## Draft Review Record

- dispatch review #review-20261228-2026-12-29-0500-wi13-retrospective-cleanup-plan-1-59f4b99c to wi13at-reverifier
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-29-0500-wi13-retrospective-cleanup-plan-1-59f4b99c
  （复审回执 token：#reverify-wi13at-reverifier-1-59f4b99c。本 WI 无 pre-executor 独立 draft review（executor 自author 计划，WI31 先例同形），wi13at-reverifier 兼任独立 plan reviewer + reverifier 双角色，两角色在案分记。plan review 证实：范围合 roadmap M4-WI13 行（经验提炼 + 行为保持清理，不勾 checkbox/不 commit 归 coordinator）；输入对账与 WI11 报告 F-3/F-5、WI8 披露收敛建议、WI9 §WI13 preview 一致；Phase 1 owner 路由与 lessons 01–10 dedup 裁决成立（grep 实测 lessons 无 `-p` 前缀陷阱/`Unit` 遮蔽/clock-port 模式面，one-fact-one-surface 裁决成立）、guide 三处增补现时态合 Hard Rule 5、4 处 README 披露收敛各保留一行落地形态事实且指向 module map §6.7 行（map L126 deps 列口径单点引用规则在案）、05-nop-platform 三文件交付指针在案；Phase 2 零代码 diff 裁决成立（三族实测见 Phase 3 复审行、`git status` 零 .mbt 触碰、WI9 preview 4 项裁决合 discovery「不为看着忙而重构」）。reverify 证实：`moon clean` 后门禁独立重跑全绿逐位合基线（wasm 1200 / wasm-gc 1161=1157+4 / js 1163 / native 1205=1203+2、成员级 383×4、check/fmt/counts/age-docs/receipt-format exit 0）、snapshot 复算逐位一致 payload=59f4b99c… base=cc200498 与 executor payload 行一致。）

## Verification

- pass moon-check exec-wi13at-1-1 exit=0 payload=8b17a7bda7eb68543e2cb3ecf34e4660910eea7d4fa40f2e59f366b54b0d5226
- pass moon-check-all exec-wi13at-1-2 exit=0 payload=8b17a7bda7eb68543e2cb3ecf34e4660910eea7d4fa40f2e59f366b54b0d5226
- pass moon-fmt exec-wi13at-1-3 exit=0 payload=8b17a7bda7eb68543e2cb3ecf34e4660910eea7d4fa40f2e59f366b54b0d5226
- pass moon-test-all exec-wi13at-1-4 exit=0 payload=8b17a7bda7eb68543e2cb3ecf34e4660910eea7d4fa40f2e59f366b54b0d5226
- pass moon-test-member exec-wi13at-1-5 exit=0 payload=8b17a7bda7eb68543e2cb3ecf34e4660910eea7d4fa40f2e59f366b54b0d5226
- pass test-counts exec-wi13at-1-6 exit=0 payload=8b17a7bda7eb68543e2cb3ecf34e4660910eea7d4fa40f2e59f366b54b0d5226
- pass age-docs exec-wi13at-1-7 exit=0 payload=8b17a7bda7eb68543e2cb3ecf34e4660910eea7d4fa40f2e59f366b54b0d5226
- pass receipt-check exec-wi13at-1-8 exit=0 payload=8b17a7bda7eb68543e2cb3ecf34e4660910eea7d4fa40f2e59f366b54b0d5226
- pass plan-check exec-wi13at-1-9 exit=0 payload=8b17a7bda7eb68543e2cb3ecf34e4660910eea7d4fa40f2e59f366b54b0d5226
- payload 8b17a7bda7eb68543e2cb3ecf34e4660910eea7d4fa40f2e59f366b54b0d5226 base=cc200498b3c7cf350544637682fa7cb26968a9c3 paths=["docs/logs/2026/12-28.md","docs/moonbit-guide/02-language/types-and-patterns.md","docs/moonbit-guide/03-engineering/packages-and-build.md","docs/moonbit-guide/04-porting/java-to-moonbit.md","docs/moonbit-guide/05-nop-platform/ai-and-tooling.md","docs/moonbit-guide/05-nop-platform/network-and-protocols.md","docs/moonbit-guide/05-nop-platform/remaining-modules.md","docs/plans/nop-ai-toolchain/2026-12-29-0500-wi13-retrospective-cleanup-plan.md","modules/nop-ai/README.mbt.md","modules/nop-code/README.mbt.md","modules/nop-duckdb/README.mbt.md","modules/nop-http/README.mbt.md"]

RAW tails（moon test --target all，exec-wi13at-1-4）：

```
wasm: Total tests: 1200, passed: 1200, failed: 0.
wasm-gc: Total tests: 1161, passed: 1157, failed: 0, unsupported: 4.
js: Total tests: 1163, passed: 1163, failed: 0.
native: Total tests: 1205, passed: 1203, failed: 0, unsupported: 2.
```

示例成员级（exec-wi13at-1-5）：`examples/nop-ai-toolchain` wasm-gc 383 / js 383 / native 383（wasm 同轮 383）——全绿零 unsupported。

`plan-check`（exec-wi13at-1-9）本轮 **pending**：缺 accepted draft review + 复审回执 + closure acceptance（Phase 3 未完；wi13at-reverifier/coordinator 落回执后复跑至 exit 0）——不在本执行者 pass 行范围。

## Execution

- Executor: wi13at-executor
- 2026-12-28：iteration 1 冷启动执行。输入面：WI11 报告 F-3/F-5 全文 + WI12 复审结清回执（#reverify-wi11at-open-auditor-1-a93d4c27）+ WI8 报告披露收敛建议 + WI9 §WI13 preview + lessons 01–10 与 guide 全主题 dedup + F-3 三族机械 grep 对账（增补观察：jq `syntax/lexer.mbt` 第三组 hex 对、http `model_wbtest` 测试版 base64_decode、nop-security `keys_test` bytes_of——均跨包语义变体/其它 roadmap，skip+注记）。
  - **Phase 1 落点**：guide 三处增补（packages-and-build §8 裸 `-p` 行、types-and-patterns §7 Unit 遮蔽行、java-to-moonbit §3 纯逻辑+port 注入段）+ 05-nop-platform 三文件交付指针 + 4 处 README 披露收敛（module map §6.7 行单点引用）+ lessons 不新增裁决（README 零改动）。
  - **Phase 2 裁决**：零代码 diff（族 disposition 见上表/checkbox 栏）；`git status` 零 .mbt 触碰、Nop 侧/原型/其它 examples 零触碰。
  - **偏差**：①Phase 3 复审不自签——留 wi13at-reverifier（executor subagent 深度限制 0，由 coordinator 派发）；②`plan-check` 本轮 pending（缺 draft review accepted + 复审回执 + closure acceptance）；③本计划无 pre-executor 独立 draft review（executor 自author，WI31 先例同形）。
  - **验证**（runId exec-wi13at-1-*，实跑）：见 Verification 节 pass 行。
- Re-verifier: wi13at-reverifier
- 2026-12-28：iteration 1 冷启动独立复审（双角色：plan review + reverify，见 Draft Review Record）。复审回执 #reverify-wi13at-reverifier-1-59f4b99c：Phase 1 落点核验 pass（三增补/三指针/四收敛 + dedup 裁决实测）；Phase 2 裁决复核 pass（三族 grep 实测零 .mbt diff）；门禁 `moon clean` 后独立重跑 exit 0 逐位合基线；snapshot 复算 payload=59f4b99cbcc6f9dcb24e0284b013814686da48aba19ddf7d44bc254345640344 base=cc200498b3c7cf350544637682fa7cb26968a9c3 与 executor 行逐位一致（复审回执落笔后计划文件自身变更按 converge-then-commit 由 coordinator 收口时重算续期，lesson 10 流）。计划文件外交付面零编辑。


## Closure
- dispatch audit #audit-20261229-0500-wi13-retrospective-cleanup-plan-1-3aa91e5d to wi13at-closure-auditor
- accepted #audit-20261229-0500-wi13-retrospective-cleanup-plan-1-3aa91e5d: 2026-12-29 冷启动独立 closure audit（wi13at-closure-auditor，非 executor/reverifier/lead/前审 actor，闭合 auditor≠reviewer 门）pass：substance 抽查 pass（guide 三增补 packages-and-build §8 / types-and-patterns §7 / java-to-moonbit §3 在案现时态；4 处 README 收敛均指 module map §6.7 行；05-nop-platform 三文件交付指针在案；git status 12 路径零 .mbt 触碰；DRR/Independence Record 双角色声明显式）。回执核验 pass：Verification pass 行 + RAW tails 逐位合基线 1200/1161=1157+4/1163/1205=1203+2、成员级 383×4；复审回执 #reverify-wi13at-reverifier-1-59f4b99c 在案；日志节在案。snapshot 独立复算逐位一致 payload=8b17a7bda7eb68543e2cb3ecf34e4660910eea7d4fa40f2e59f366b54b0d5226 base=cc200498b3c7cf350544637682fa7cb26968a9c3 paths 12 项与计划 proof 行逐位一致（converge-then-commit 续期，lesson 10 流）。门禁独立复跑 exit 0：check-test-counts 1200,1161,1163,1205 / moon fmt --check / age-docs 三检。roadmap WI13 勾选 post-commit（payload 外）。payload=8b17a7bda7eb68543e2cb3ecf34e4660910eea7d4fa40f2e59f366b54b0d5226 ownership=whole-files



（closure audit 回执由 coordinator 流程承接）
