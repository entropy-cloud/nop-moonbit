---
status: active
mission: nop-compat-suite
work-item: M2-WI5
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, age-docs, plan-check]
---

# 2026-12-27-0800-wi5-stage1-deep-audit-plan 独立深度审核（阶段 1：M1 格式/schema、runner、首期 case 与 Nop record 口径）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M2-WI5；Owner: `docs/age-guides/audit-execution.md`；方法：`docs/skills/common/` 审计提示词
> Related: WI1–WI4（M1 全部交付）；WI6（按报告自动修复，下一项）
> 独立性：审核者冷启动（未参与本 roadmap 任何 plan 的四角；非其他 roadmap 执行者）

## Current Baseline

- M1 交付面：`nop-compat/` 骨架 + 格式 v1 冻结（schema 三件 + suite.json v0.1.1、2 active case、digest 628cd713…）+ node validator（validate-suite 16 自测）+ embed 生成器（7 自测）+ MoonBit runner core（57 测试 ×4 后端，词面精确比较）+ recorder record/verify（14 自测，http/cli 双驱动）+ 首期 2 case（dsl 经 nop-kernel-cli、graphql 经 dev/H2 boot 的 8080 匿名信封；Nop HEAD 7154bbd951 钉死）。
- 已知登记项：ISS-0042（CI remote）、ISS-0043（原型快照残留）；WI3/WI4 的 P3 nit（numeric-close 多容差取首、NaN/signed-zero 分支未直测、>9 位指数词面、断言短名 vs owner 全名、record/verify exit-code 约定差异）——审核核对状态真实即可，不要求关闭。

## Goals

- 冷启动审计者产出报告 `docs/audits/2026/2026-12-27-0800-wi5-stage1-deep-audit.md`（冻结，P0..P3 findings + carrier 建议），审核最低清单：
  ①外部边界合规：2 case 只测外部可见行为（无 XNode/内部 API 断言泄漏进 expected/assertions/checks）；
  ②输入/期望可复用性：input 原格式原字节（xdef 与 Nop 上游一致）、expected 严格 JSON、无语言特有特性；
  ③comparator/断言语义：runner/verify 两实现与 owner §5 逐条一致（词面精确、键序、类型严格、8 类词汇、聚合优先级），自测非 tautology 抽样；
  ④record/verify 单向性：staging 隔离、verify 只读、port 无 record 路径、expected 未被 runner 改写的机制性证据；
  ⑤Nop order 事实：record 所用 Nop commit/命令/通道真实性（manifest 记录 vs 实际 jar/server 行为）、graphql 匿名信封确定性（无时间戳/随机字段泄漏）；
  ⑥格式冻结一致性：suite.json/schema/validator/README 四面同一口径（v0.1.1、断言词汇、digest 算法）；embed 生成器与 digest 同源；
  ⑦验证真实性：全门禁复跑（moon 四门禁、validate-suite、recorder/embed 自测、not-run 测试），MoonBit not-run(missing-capability) 裁决与 cross-cutting 一致。
- findings 只登记不修复；修复归 WI6。

## Non-Goals

- 不修代码/文档（WI6）；不重复 nop-first-batch 已收口审核面；不做开放式审查（WI7）。

## Task Route

- Type: `audit`（冷启动独立深度审核，报告冻结）
- Owner Docs: `docs/age-guides/audit-execution.md`
- Protected-Area Evidence: 无受保护区动作（审核者不 boot server 亦可依赖 receipts + recorder 自测；如需 boot 按 WI4 记录的 dev/H2 通道）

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-0800-wi5-stage1-deep-audit-plan.md` |

## Phase 1 — 冷启动深度审核与报告冻结

Targets: `docs/audits/2026/2026-12-27-0800-wi5-stage1-deep-audit.md`

- [x] 审核 ①–⑦ 实查/实跑并产出冻结报告（findings P0..P3 + carrier 建议）。
- [x] Proof: 报告落盘；门禁由审核者独立复跑记录。

Exit Criteria:

- [x] 报告冻结；findings 每条有 anchor/why-new/carrier；无未登记红项。

## Phase 2 — 回执与消费归口

Targets: 本 roadmap `## Deep Audit Record`（新建节）、本计划、`docs/logs/2026/12-27.md`

- [x] 回执（dispatch/accepted/Provenance）记入 roadmap；日志一节；计划回执。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0；WI6 修复清单成形。

## Verification

- pass moon-check wi5cs-audit-1-1 exit=0 payload=21e12bc5c1b9a168d879486be6067b48a40d76c96d7f2fb1bf3df0ec653e1bee
- pass moon-check-all wi5cs-audit-1-2 exit=0 payload=21e12bc5c1b9a168d879486be6067b48a40d76c96d7f2fb1bf3df0ec653e1bee
- pass moon-fmt wi5cs-audit-1-3 exit=0 payload=21e12bc5c1b9a168d879486be6067b48a40d76c96d7f2fb1bf3df0ec653e1bee
- pass moon-test-all wi5cs-audit-1-4 exit=0 payload=21e12bc5c1b9a168d879486be6067b48a40d76c96d7f2fb1bf3df0ec653e1bee
- pass validate-suite wi5cs-audit-1-5 exit=0 payload=21e12bc5c1b9a168d879486be6067b48a40d76c96d7f2fb1bf3df0ec653e1bee
- pass recorder-selftest wi5cs-audit-1-6 exit=0 payload=21e12bc5c1b9a168d879486be6067b48a40d76c96d7f2fb1bf3df0ec653e1bee
- pass age-docs wi5cs-audit-1-7 exit=0 payload=21e12bc5c1b9a168d879486be6067b48a40d76c96d7f2fb1bf3df0ec653e1bee
- pass plan-check wi5cs-audit-1-8 exit=0 payload=21e12bc5c1b9a168d879486be6067b48a40d76c96d7f2fb1bf3df0ec653e1bee
- payload 21e12bc5c1b9a168d879486be6067b48a40d76c96d7f2fb1bf3df0ec653e1bee base=ccbd4e39be389427d634dda4dddec9d5fe4eb1d6 paths=["docs/audits/2026/2026-12-27-0800-wi5-stage1-deep-audit.md","docs/plans/nop-compat-suite/2026-12-27-0800-wi5-stage1-deep-audit-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md"]

## Independence Record

- Plan author: lead · Plan review: wi5cs-plan-reviewer · Executor（审计者）: wi5cs-auditor · Closure audit: wi5cs-closure-auditor（互异、冷启动；不得复用 nop-first-batch 各审核 actor）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-0800-wi5-stage1-deep-audit-plan-1-7c2f61b3 to wi5cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-0800-wi5-stage1-deep-audit-plan-1-7c2f61b3
  （零必需修正。复核证实：清单①–⑦与 WI5 五审查面一一对应 +⑥⑦ 合理补充；Deep Audit Record 填充空节口径一致；基线事实全核（v0.1.1、2 case、digest、57×4、14/16/7 自测、Nop HEAD、ISS 状态）；P3 nit 清单与记录吻合（「断言短名」实源 WI2 收口回执——归属偏差仅表面，执行者核对即可）；报告命名/key/阶段/Non-Goals/独立性（不复用 nop-first-batch actor）合规。）

## Execution

- Executor: wi5cs-auditor

2026-12-27：冷启动深度审核完成，报告冻结于 `docs/audits/2026/2026-12-27-0800-wi5-stage1-deep-audit.md`。
结论 **pass**（P0 0 · P1 0 · P2 1 · P3 4），FIX NOTHING（除报告与本计划回执区外零写入，被审基线 HEAD `ccbd4e3`）。

清单 ①–⑦ 全部实查/实跑：
① 两 case 外部边界合规——cases 内 grep 零 XNode/AST/内部类引用（XNode 仅在 driver 契约禁止性声明），graphql 401 信封无内部语义泄漏，断言只钉外部可观察字段；
② input xdef 与 Nop 上游 `cmp` 逐字节一致（SHA-256 `8acbb808…`），元数据/expected 严格 JSON（validator strict tokenizer 实测 + 16 自测），无语言特有结构；
③ runner `{compare,assert}.mbt` 与 recorder `compare.mjs` 逐行对照：词面规范化/json-normalized/8 类断言子集（fail-loudly 拒绝 2 容差类）/聚合 fail>error>not-run>pass/not-run reason 强制全一致；唯一实质分歧 = recorder 经 `JSON.parse`→Number 丢词面（实测 `9007199254740993` 与 `9007199254740992` 在 recorder 判相等而 runner 判不等）→ **F-1（P2，carrier WI6）**；recorder/runner 自测各抽 5 例均为具体正反例、非 tautology；
④ record 只写 `staging/`（`.gitignore:11` 命中、自测字节级验证 active expected 未动）、verify 全程只读 + 出口 digest 校验、runner 零文件写路径（grep 仅 StringBuilder）——单向性机制证据完整；
⑤ Nop worktree 实测 HEAD `7154bbd9516a…` 与 record-meta/checks/README 三方一致，`nop-kernel-cli-2.0.0-SNAPSHOT.jar` 在位，`/tmp/nop-baseline-report.json` pass=2 且 digest 与 suite.json 一致；graphql expected 无 timestamp/jwt/随机字段，`nop-msg` 被 `exists` 而非值断言钉住（WI4 裁决）；
⑥ 四面一口径（v0.1.1、8 类封闭词汇、digest `628cd713…`），digest 算法 validate-suite/embed-suite/recorder 三处同构且实测同值，embed-suite 自测 7 例含 digest 同步；
⑦ 全门禁本审计独立复跑 exit 0（moon 四门禁计数 wasm 543 / js 506 / wasm-gc 500+4 / native 546+2 与基线逐位一致；validate-suite 16、embed 7、recorder 14 自测；age-docs 三门；plan-check receipt integrity PASS、无格式缺陷）；not-run(missing-capability) 裁决测试在 `runner_tests.mbt:882` 且与 cross-cutting 吻合；runner 自测抽 5 例非 tautology；ISS-0042/ISS-0043 保持 open（正确）；WI2–WI4 已登记 P3 nit（F-2–F-5）逐条核实为真、未漂移、未被静默修复。

无未登记红项：F-1 归 WI6；F-2–F-5 为既有登记延续，无需新 `docs/issues/` 记录。
## Closure

- dispatch audit #audit-20261227-2026-12-27-0800-wi5-stage1-deep-audit-plan-1-c461886b to wi5cs-closure-auditor
- accepted #audit-20261227-2026-12-27-0800-wi5-stage1-deep-audit-plan-1-c461886b: 2026-12-27 closure audit PASS by wi5cs-closure-auditor（冷启动独立，异于 wi5cs-auditor / wi5cs-plan-reviewer；HEAD ccbd4e3，3 路径）。0 P0 / 0 P1 / 0 新阻塞。独立复核：F-1 实证成立（recorder compare.mjs 经 JSON.parse→Double 丢词面，jsonNormalized(9007199254740993, 9007199254740992)=true；runner preserve_number_repr 判不等）→ P2 carrier WI6 合理；F-2–F-5 既有登记现实确认，无需新 carrier。/tmp/nop-baseline-report.json pass=2 + digest 628cd713… 一致；Nop HEAD 7154bbd9516a 不变。门禁复跑 exit 0：moon check ×2 / fmt / moon test --target all（wasm 543、js 506、wasm-gc 500+4、native 546+2）、validate-suite 16 + digest、embed 7、recorder 14、age-docs trio、check-plan-receipt-format、plan-status --check。payload=21e12bc5c1b9a168d879486be6067b48a40d76c96d7f2fb1bf3df0ec653e1bee base=ccbd4e39be389427d634dda4dddec9d5fe4eb1d6 paths=["docs/audits/2026/2026-12-27-0800-wi5-stage1-deep-audit.md","docs/plans/nop-compat-suite/2026-12-27-0800-wi5-stage1-deep-audit-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md"] ownership=whole-files

（审计 provenance：auditor wi5cs-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi5cs-auditor、wi5cs-plan-reviewer 互异。）

## Deferred But Adjudicated

（findings 修复 → WI6；开放式审核 → WI7）
