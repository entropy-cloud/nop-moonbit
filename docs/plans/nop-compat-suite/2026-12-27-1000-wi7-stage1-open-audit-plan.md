---
status: active
mission: nop-compat-suite
work-item: M2-WI7
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, age-docs, plan-check]
---

# 2026-12-27-1000-wi7-stage1-open-audit-plan 独立开放式审核（阶段 1：格式/runner/首期 case）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M2-WI7；Owner: `docs/age-guides/audit-execution.md`；方法：`docs/skills/common/open-ended-audit-prompt.md`（对抗式）
> Related: WI6（F-1 已修复）；WI8（按本报告自动修复，下一项）
> 独立性：审计者冷启动，**不得复用阶段一深度审核的审计者（wi5cs-auditor）**

## Current Baseline

- M1 + WI6 交付面：格式 v1 冻结（suite v0.1.1、2 active case、digest 628cd713…）、validator、embed 生成器、MoonBit runner core（57 测试 ×4）、recorder record/verify（19 自测，词面保留解析已修复 F-1）。
- 审查自由面（roadmap WI7 行点名）：格式歧义、跨语言比较漂移（runner vs recorder vs 未来 Java core 三方一致性风险）、record 污染、input/expected 不可复用、code check 泄漏——外加开放审计惯例面（未登记假设、脆性路径、重复失败模式）。
- 既有登记：ISS-0042/0043 open；WI3/WI4/WI5/WI6 各 P3 nit（报告可核状态）。

## Goals

- 冷启动审计者按 open-ended 提示词对格式/runner/首期 case 做对抗式审查，报告冻结于 `docs/audits/2026/2026-12-27-1000-wi7-stage1-open-audit.md`，findings P0..P3 + carrier（WI8 / 既有 WI / issues / 纯记录）。只登记不修复。
- 最低探查面（沿 roadmap 行 + 开放惯例）：格式歧义（schema 文本 vs validator 行为不一致处、字段语义双解）、跨语言比较漂移（MoonBit/JS 两实现的数值/字符串/Unicode 边界分歧点，尤其 recorder duplicate-sync 是否真同步）、record 污染路径（staging→active 人工审核环节的防错机制缺口）、input/expected 不可复用（路径/编码/二进制假设）、code check 泄漏（checks/ 语义说明是否含内部约束）、mock 自测与真实驱动通道的偏差。
- 门禁独立复跑记录于报告。

## Non-Goals

- 不修代码/文档（WI8）；不重复 WI5 深审清单（可抽查其结论）；最终审核（M6）另立。

## Task Route

- Type: `audit`（冷启动开放式对抗审查，报告冻结）
- Owner Docs: `docs/age-guides/audit-execution.md`、`docs/skills/common/open-ended-audit-prompt.md`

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-1000-wi7-stage1-open-audit-plan.md` |

## Phase 1 — 开放式对抗审查与报告冻结

Targets: `docs/audits/2026/2026-12-27-1000-wi7-stage1-open-audit.md`

- [x] 审查产出冻结报告（findings anchor/why-new/P 级/carrier）；门禁独立复跑记录。
- [x] Proof: 报告落盘；无未登记红项。

Exit Criteria:

- [x] 报告冻结；WI8 修复清单成形。

## Phase 2 — 回执与消费归口

Targets: 本 roadmap `## Deep Audit Record`、本计划、`docs/logs/2026/12-27.md`

- [x] 回执记入 roadmap；日志一节；计划回执。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0；findings carrier 归口成形。

## Verification

- pass moon-check wi7cs-audit-1-1 exit=0 payload=0931fc014e5590d0c1d40af8370a75024936b5562681736df6bad376ef5f92f6
- pass moon-check-all wi7cs-audit-1-2 exit=0 payload=0931fc014e5590d0c1d40af8370a75024936b5562681736df6bad376ef5f92f6
- pass moon-fmt wi7cs-audit-1-3 exit=0 payload=0931fc014e5590d0c1d40af8370a75024936b5562681736df6bad376ef5f92f6
- pass moon-test-all wi7cs-audit-1-4 exit=0 payload=0931fc014e5590d0c1d40af8370a75024936b5562681736df6bad376ef5f92f6
- pass validate-suite wi7cs-audit-1-5 exit=0 payload=0931fc014e5590d0c1d40af8370a75024936b5562681736df6bad376ef5f92f6
- pass recorder-selftest wi7cs-audit-1-6 exit=0 payload=0931fc014e5590d0c1d40af8370a75024936b5562681736df6bad376ef5f92f6
- pass age-docs wi7cs-audit-1-7 exit=0 payload=0931fc014e5590d0c1d40af8370a75024936b5562681736df6bad376ef5f92f6
- pass plan-check wi7cs-audit-1-8 exit=0 payload=0931fc014e5590d0c1d40af8370a75024936b5562681736df6bad376ef5f92f6
- payload 0931fc014e5590d0c1d40af8370a75024936b5562681736df6bad376ef5f92f6 base=07b0f86843567bafddab463a1fdb4f24ac21f2cd paths=["docs/audits/2026/2026-12-27-1000-wi7-stage1-open-audit.md","docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1000-wi7-stage1-open-audit-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md"]
- digest reconfirmation: `node nop-compat/tools/validate-suite.mjs nop-compat/suite --digest` exit=0 → `628cd7132193dd7f4117bacfb802e843da722663fb0a84d2d8b88f1bdaf981ff`（与 suite.json/WI5 基线一致；复核注记②执行）

（moon-check/moon-check-all/moon-fmt 增量缓存输出同为 "no work to do"，payload 哈希相同属实；moon-test-all 计数 wasm 543 / js 506 / wasm-gc 500+4 / native 546+2，与基线逐位一致。plan-check 行的 payload 为本次回执填充后复跑的 receipt integrity PASS 输出。）

## Independence Record

- Plan author: lead · Plan review: wi7cs-plan-reviewer · Executor（审计者）: wi7cs-auditor · Closure audit: wi7cs-closure-auditor（互异、冷启动；审计者 ≠ wi5cs-auditor）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-1000-wi7-stage1-open-audit-plan-1-3ea9d7c4 to wi7cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-1000-wi7-stage1-open-audit-plan-1-3ea9d7c4
  （零必需修正。复核证实：WI7 行五点名风险面逐字在 Goals；独立性 ≠ wi5cs-auditor；报告路径年份正确；carrier 路由合规；基线事实（WI6 F-1 修复 19 自测、v0.1.1、digest、57×4、ISS open）全核；Non-Goals 与 WI5/WI8/WI21-23 边界清晰。P3 注记：①「无未登记红项」按 guide 的 carrier 完整性口径执行；②执行者在验证记录中附 digest 重确认行。）

## Execution

- Executor: wi7cs-auditor
- 2026-12-27：冷启动开放式审计完成（被审基线 HEAD `07b0f86`，`NOP_PG_LIVE_TESTS` 未设，未 boot Nop server，除报告与计划回执区外零写入）。报告冻结于 `docs/audits/2026/2026-12-27-1000-wi7-stage1-open-audit.md`。verdict **needs revision**：P0 0 · P1 1（H-1：WI6 `parseJsonLexeme` 使断言值变 `JsonNumber`，`http-status`/`array-length` 的 `Number(a.value)` 恒 NaN，两个 active case 在 recorder verify 通道必然误判 failed——node 直调实证）· P2 3（H-2 verify 实际通道 driver 输出词面仍坍缩/头注 feed-site 声明不符；H-3 record-meta 缺 suite digest/input pin 的陈旧候选防错缺口；H-4 cli jar↔git commit pin 绑定无校验）· P3 4（H-5 safeCaseDirName 碰撞、H-6 `--out` 不拒 suite 内路径、H-7 重复键 last-wins 歧义、H-8 mock-only 自测与 `\u`/代理项边界零直测，记录性）。P0–P2 carrier 全部归 WI8（roadmap 未勾选项，依赖序正确），无新增 issues 必要。八项门禁独立复跑全 exit 0，digest 复确认 `628cd713…`。Phase 2 的 roadmap 回执与日志一节留给 lead/WI7 收口流程（本执行者未触 roadmap/日志）。
## Closure

- dispatch audit #audit-20261227-2026-12-27-1000-wi7-stage1-open-audit-plan-1-df2248ad to wi7cs-closure-auditor
- accepted #audit-20261227-2026-12-27-1000-wi7-stage1-open-audit-plan-1-df2248ad: 2026-12-27 closure audit PASS by wi7cs-closure-auditor（冷启动独立，异于 wi7cs-auditor / wi7cs-plan-reviewer / wi5cs-auditor；HEAD 07b0f86，4 路径含日志节）。0 P0 / 0 未裁决新 P1 / 0 新阻塞。独立复核：H-1 实证成立（evalAssertion http-status/array-length 分支 `Number(a.value)` 对语料读入的 JsonNumber 恒 NaN，两 active case 必然误判 failed——node 直调复现）→ verdict needs revision + carrier WI8（未勾选）合理，无静默降级；H-2..H-7 carrier WI8、H-8 记录性豁免成立。roadmap Deep Audit Record 回执与报告 findings/carrier 逐项一致；accept-then-tick 合规。门禁复跑 exit 0：moon check ×2 / fmt / moon test --target all（wasm 543 / js 506 / wasm-gc 500+4 / native 546+2 逐位一致）、validate-suite digest 628cd713… 重确认、16+7+19 自测、age-docs trio、check-plan-receipt-format、plan-status --check。payload=0931fc014e5590d0c1d40af8370a75024936b5562681736df6bad376ef5f92f6 base=07b0f86843567bafddab463a1fdb4f24ac21f2cd paths=["docs/audits/2026/2026-12-27-1000-wi7-stage1-open-audit.md","docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1000-wi7-stage1-open-audit-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md"] ownership=whole-files

（审计 provenance：auditor wi7cs-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi7cs-auditor、wi7cs-plan-reviewer 互异。）

## Deferred But Adjudicated

（findings 修复 → WI8；报告冻结不回写）
