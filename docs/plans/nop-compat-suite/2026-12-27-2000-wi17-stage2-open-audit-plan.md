---
status: active
mission: nop-compat-suite
work-item: M4-WI17
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, ci-report-fixture, age-docs, plan-check]
---

# 2026-12-27-2000-wi17-stage2-open-audit-plan 阶段二独立开放式审核（对抗式审查全量语料/adapter/报告/清单）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M4-WI17；方法：`docs/skills/common/open-ended-audit-prompt.md`；先例：WI7 阶段一开放审计（报告型 WI）
> Related: WI16（修复收口）；WI18（findings carrier，下一项）；审计者须异于 wi7cs-auditor/wi15cs-auditor/wi16cs 全体 actor

## Current Baseline

- suite v0.6.0（220 active case、digest 1437144fc9…）：WI9-14 五面语料 + 全量清单（新 pin 1efa1c25，orm 166 物理文件）+ WI16 修复（repo-relative 清单/ENOENT-only meta/空指针对齐/per-face 错误面判据）；待决记录：31 FAIL 形态 oracle 重审义务（随下一 record/verify 周期）、inventory-check exit 3（共享 worktree 漂移守卫，scoped 证据）、WI13 P3 两条（runner_tests 注记粘连、report-cli stdout 诊断）。
- Nop 参考 worktree HEAD 持续漂移（外部并行）——审计以 record-meta jar/commit pin + inventory pin 为 oracle 身份锚。

## Goals

- **开放式对抗审计报告**（落 `docs/audits/2026/`，冻结）：冷启动审计者（异于既往全部审计 actor）按 open-ended-audit-prompt 对全量语料/adapter/报告/内置模型清单做对抗式审查——重点：①隐藏语义漂移（220 case 中 expected 与真实 Nop 行为的静默偏移，尤其 31 FAIL 形态与 WI16 digest 再生后的矩阵/报告链）；②未覆盖的外部边界（五面 vs 声明支持面、清单 45 族 vs 实际漏项）；③不稳定比较器/数据（跨 boot 确定性、排除口径滥用）；④伪造通过路径（not-run 口径、登录绑定/组 boot 是否掩盖失败、runner not-run 不冒充）；⑤WI16 修复的回归面；⑥此前各轮遗留观察项状态核查；**对抗式复核 WI15 报告 findings 处置（fixed-verified vs 记录性豁免）对照 WI16 实际交付证据**（先前审计/修复记录中的假闭环即 ④伪造通过路径的一类）。verdict + findings（P0-P3 + carrier，不静默降级）。
- **回执记录**：roadmap `## Deep Audit Record` 追加 dispatch/accepted；WI17 accept-then-tick（无 P0/P1 即 accept 规则；有则 findings 全 carrier 归 WI18）。
- 报告冻结 + 日志节 + 计划闭环；门禁复跑（审计者独立重跑关键门禁；live verify 以 /tmp 基线报告 + 自测替代并声明）。

## Non-Goals

- findings 修复本身（carrier 归 WI18，本 WI 只审不改——报告型 WI，代码面零改动）；新语料；CI remote。

## Task Route

- Type: `audit`（报告型：零代码改动，产出冻结报告 + 回执记录）
- Owner Docs: 无（audit guide + open-ended-audit-prompt + suite owner doc 为审计依据）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `validate-suite` | `node nop-compat/tools/validate-suite.mjs nop-compat/suite && node --test nop-compat/tools/validate-suite.test.mjs && node --test nop-compat/tools/embed-suite.test.mjs && node --test nop-compat/tools/check-inventory.test.mjs && node --test nop-compat/tools/check-support-matrix.test.mjs` |
| `recorder-selftest` | `node --test nop-compat/recorder/nop/recorder.test.mjs` |
| `ci-report-fixture` | `bash nop-compat/tools/ci-report.sh`（+ `--self-test`） |
| `inventory-check` | `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json`（共享 worktree 漂移 exit 3 = 守卫正确行为，报告据实记录并给 scoped 证据口径） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-2000-wi17-stage2-open-audit-plan.md` |

## Phase 1 — 开放审计执行

Targets: `docs/audits/2026/2026-12-27-2000-wi17-stage2-open-audit.md`, 本计划

- [x] 冷启动对抗审计（①–⑥ 逐项）→ 报告落位冻结（verdict + findings + carrier + provenance）。
- [x] Proof: 报告含逐项证据与独立复跑结果。

Exit Criteria:

- [x] 报告冻结；findings 全部显式 carrier。

## Phase 2 — 回执 + 收口

Targets: `docs/roadmaps/nop-compat-suite-roadmap.md`（Deep Audit Record）, `docs/logs/2026/12-27.md`, 本计划

- [x] 回执追记 `## Deep Audit Record`（audit-guide 语法）；WI17 accept-then-tick；日志一节；计划回执。
- [x] Proof: 门禁复跑 exit 0；`plan-check` exit 0。

Exit Criteria:

- [x] 回执在案；全树门禁不回退；`plan-check` exit 0。

## Verification

（审计者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行；守卫类如实落 `- fail` + 说明）

- pass moon-check exec-wi17cs-1-1 exit=0 payload=04c9ab11d497cc35d7a52ebe48bf9c9d684b9ddf0e685dc0edeac78ee2e4b2a2
- pass moon-check-all exec-wi17cs-1-2 exit=0 payload=04c9ab11d497cc35d7a52ebe48bf9c9d684b9ddf0e685dc0edeac78ee2e4b2a2
- pass moon-fmt exec-wi17cs-1-3 exit=0 payload=04c9ab11d497cc35d7a52ebe48bf9c9d684b9ddf0e685dc0edeac78ee2e4b2a2
- pass moon-test-all exec-wi17cs-1-4 exit=0 payload=04c9ab11d497cc35d7a52ebe48bf9c9d684b9ddf0e685dc0edeac78ee2e4b2a2
- pass validate-suite exec-wi17cs-1-5 exit=0 payload=04c9ab11d497cc35d7a52ebe48bf9c9d684b9ddf0e685dc0edeac78ee2e4b2a2
- pass recorder-selftest exec-wi17cs-1-6 exit=0 payload=04c9ab11d497cc35d7a52ebe48bf9c9d684b9ddf0e685dc0edeac78ee2e4b2a2
- fail inventory-check exec-wi17cs-1-7 exit=3
- pass ci-report-fixture exec-wi17cs-1-8 exit=0 payload=04c9ab11d497cc35d7a52ebe48bf9c9d684b9ddf0e685dc0edeac78ee2e4b2a2
- pass age-docs exec-wi17cs-1-9 exit=0 payload=04c9ab11d497cc35d7a52ebe48bf9c9d684b9ddf0e685dc0edeac78ee2e4b2a2
- pass plan-check exec-wi17cs-1-10 exit=0 payload=04c9ab11d497cc35d7a52ebe48bf9c9d684b9ddf0e685dc0edeac78ee2e4b2a2
- payload 04c9ab11d497cc35d7a52ebe48bf9c9d684b9ddf0e685dc0edeac78ee2e4b2a2 base=88ee44c8ffe60d6fddb4061ddae55dbe8bb74baa paths=["docs/audits/2026/2026-12-27-2000-wi17-stage2-open-audit.md","docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-2000-wi17-stage2-open-audit-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md"]

- inventory-check exec-wi17cs-1-7：`HEAD 820abc8e != pinnedCommit 1efa1c25…` exit 3 = 共享 worktree 漂移守卫正确行为（`--nop-dir` override 形态同样先断言 pin、不绕过，exit 3 再现）；scoped 证据口径 = check-inventory 自测 4/4 + WI16 再生时在-pin exit 0 记录 + 本审「守卫先断言 pin、绝不静默重算」源码级复核（报告 §Provenance）。

## Independence Record

- Plan author: lead · Plan review: wi17cs-plan-reviewer · Executor（审计者）: wi17cs-auditor（须异于 wi7cs-auditor/wi15cs-auditor/wi16cs-reverifier）· Closure audit: wi17cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-2000-wi17-stage2-open-audit-plan-1-72be9c30 to wi17cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-2000-wi17-stage2-open-audit-plan-1-72be9c30
  （2 项必需修正后通过：①Independence Record 身份栏收窄——扩展为异于 wi16cs 全体 actor（executor/plan-reviewer/reverifier/closure-auditor），对齐 Goals 与 AGENTS 规则 4；②审计对象显式纳入 WI15 报告本身与 WI16 交付声明——findings 处置（fixed-verified/记录性豁免）对照实际交付证据对抗复核（假闭环=④伪造通过路径一类）， Goals ⑥ 增补。其余：①–⑥ 为 roadmap 四目标超集；报告型结构/accept-then-tick/keys/状态事实（digest/pin/220 case/orm 166/45 族/31 FAIL）全部经探针证实。）

## Execution

- Executor: wi17cs-auditor
- 2026-12-27：executor wi17cs-auditor（冷启动，异于 wi7cs/wi15cs 审计者与 wi16cs 全体 actor），Phase 1 开放审计全量落地。
  - **verdict**: pass-with-findings（零 P0/P1；P2×2 = F-1/F-4、P3×3 = F-2/F-3/F-5，carrier：WI18×3 + 记录性豁免×2）→ 报告冻结 `docs/audits/2026/2026-12-27-2000-wi17-stage2-open-audit.md`。
  - **新发现（前轮审计未覆盖）**：①F-1 recorder verify 相对 `--nop-dir` 产生错误 fail 判定（driver-cli workRoot 按调用方 cwd 拼接 vs CLI 以 nopDir 为 cwd 解析 `-o`，本审相对/绝对对照实跑复现——inventory nopDir 记录的正是相对形态）；②F-4 WI15/WI14 引用的 /tmp live-verify 替代基线 digest `759a596a…` 与任何冻结语料态（c0ae83fe…/1437144fc9…）失配且未披露，recorder-nop `pass` note 的 oracle 身份悬空，WI16 递延声明兜底；③F-2 inventory `yaml-config` 族为 page/prompt/i18n/flux 异质混合桶（`_vfs` 后缀级对账首次进行，无整族漏项）；④F-3 WI15「59 case excludePointers」不可复现（实测 41 case/71 指针）；⑤F-5 runner_tests 注释粘连/report-cli stdout/core.mjs:560 过期注释状态复核。
  - **WI15 处置对抗复核**：F-1/F-2/F-3/F-6 fixed-verified 逐项源码级核实（含目录同名 meta/空文件 loud 对抗推演）；F-4/F-5/F-7 记录性豁免维持；WI16 reverify 的 inventory-check scoped 声明以 `--nop-dir` override 实跑再现 exit 3 证实诚实。
  - **scoped 实跑**：pinned jars 下 4 case live verify pass（dict convert、error-unsupported-target-format、orm-diff-add-column、h2-migrate-observable 含真实 JDBC）+ H-4 jar pin 相符；全量 220 live verify 超窗未完成，WI18 载体承接（F-4）。
  - **门禁复跑**：全绿（wasm 551 / js 514 / wasm-gc 508+4 / native 554+2；validate-suite + digest 1437144fc9…；recorder 58/58；4 工具自测 32；ci-report + self-test；age-docs trio；receipt-format；plan-status）；inventory-check exit 3 = 守卫正确行为据实落 fail 行。偏差：无（live verify scoped 口径已在报告 §Provenance 声明）。

## Closure

- dispatch audit #audit-20261227-2026-12-27-2000-wi17-stage2-open-audit-plan-2-c5d94e7f to wi17cs-closure-auditor
- accepted #audit-20261227-2026-12-27-2000-wi17-stage2-open-audit-plan-2-c5d94e7f by wi17cs-closure-auditor（互异、冷启动）：4 路径全读 + 抽查复核（driver-cli.mjs workRoot/-o/cwd 源码级证实 F-1；/tmp/nop-baseline-report.json suiteDigest=759a596a… mtime 01:44Z 双失配证实 F-4）+ 轻量复跑（moon check exit 0、validate-suite --digest 1437144fc9… exit 0、age-docs 三检查 exit 0、plan-status --check exit 0、check-plan-receipt-format exit 0、inventory-check exit 3 = 守卫正确行为）；报告 verdict pass-with-findings 成立（零 P0/P1，accept-then-tick）；新观察 1 条（记录性豁免）：报告 §Verdict 句「P2 ×1、P3 ×5」与自身 findings（P2×2/P3×3）不符——冻结报告不改，以 plan/log/Deep Audit Record 的 P2 2 + P3 3 口径为准。payload=04c9ab11d497cc35d7a52ebe48bf9c9d684b9ddf0e685dc0edeac78ee2e4b2a2 ownership=whole-files

（审计 provenance：深度审计 wi17cs-auditor、闭环审计 wi17cs-closure-auditor 均冷启动实跑，2026-12-27，branch main 未提交工作树；与 plan-reviewer 互异。）

## Deferred But Adjudicated

（findings 修复 → carrier WI18；实机方言宿主 → requires 挂起；CI remote → ISS-0042）
