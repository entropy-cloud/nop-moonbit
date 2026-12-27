---
status: active
mission: nop-compat-suite
work-item: M6-WI22
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, ci-report-fixture, inventory-check, age-docs, plan-check]
---

# 2026-12-27-2500-wi22-final-deep-autofix-plan 按最终深度审核报告自动修复

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M6-WI22；消费冻结报告 `docs/audits/2026/2026-12-27-2400-wi21-final-deep-audit.md`（WI21 pass：P2 F-1/F-2、P3 F-3/F-4 修复；F-5/F-6 豁免维持）；先例：WI16/WI18 修复型 WI 流程
> Related: WI23（开放审核将复查修复面）

## Current Baseline

- WI21 已冻结报告四项待修：F-1 WI19 计划 frontmatter 仍 `status: active` 且缺 `## Closure` 节（boxes 全勾、roadmap [x]——状态面不一致）；F-2 roadmap `Current Baseline` 仍述 v0.4.0/38 case 与「nop-entropy 平台侧暂未修改…按 WI20 迁移」，与 WI20 [x] 自相矛盾；F-3 仓根游离空目录 `undefined/suite.json/`（工具路径拼接副作用，untracked）；F-4 根 `README.mbt.md` 缺 canonical 指针而 `nop-compat/README.md` 引其为权威。
- 现状锚：suite digest `df0e242a…` @ pin 74cb4db6（F5 再生后）、canonical 在 Nop 分支 d9323957、本仓镜像只读、220/220 live pass。

## Goals

- **F-1（评审修正后口径）**：WI19 计划 frontmatter `status: active` → `completed` **仅此一项**——其 `## Closure` 节已在交付 commit 23cddc2b 落地且合规（评审者实测 plan-status exit 0），WI21 报告「缺 Closure」子主张与仓内事实不符，在 Draft Review Record 注记该偏差，不重开 payload 账本、不改 Verification/Closure 回执区（WI20 06b87e6 先例：交付后仅动 frontmatter 状态面）。
- **F-2**：roadmap `Current Baseline` 段更新为现行事实（v1.0.0/220 case/digest `df0e242a…`/canonical Nop 分支 d9323957/本仓只读镜像），消除与 WI20 [x] 的矛盾（现行时态，一段落）。
- **F-3**：删除仓根游离空目录 `undefined/suite.json/`（rmdir 级清理；查成因在案则注记，不追新代码改动）。
- **F-4**：根 `README.mbt.md` 补 nop-compat canonical 指针（一小节或一句：canonical 归属 Nop 分支 + digest 锁定 + 本仓镜像口径，现行时态）。
- 复审回执（独立 reverifier 逐项核验四修 + 门禁复跑）→ 闭环审计 → 交付；`plan-check` exit 0；零行为变化（纯文档/清理）。

## Non-Goals

- F-5/F-6 豁免项不修；nop-compat-nop Java 化；CI remote；Nop 侧任何改动。

## Task Route

- Type: `implementation`（文档/清理面修复）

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
| `inventory-check` | `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json`（漂移 exit 3 = 守卫正确行为，scoped 如实记录） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-2500-wi22-final-deep-autofix-plan.md` |

## Phase 1 — 四项修复落地

Targets: `docs/plans/nop-compat-suite/2026-12-27-2200-wi19-v1-freeze-plan.md`, `docs/roadmaps/nop-compat-suite-roadmap.md`, 仓根 `undefined/`（删除）, `README.mbt.md`, 本计划

- [x] Fix: F-1 frontmatter/Closure；F-2 roadmap Current Baseline 现行化；F-3 游离目录删除；F-4 根 README canonical 指针。
- [x] Proof: WI19 plan frontmatter completed + Closure 节回执语法合规（plan-status --check 该计划 exit 0）；roadmap 无 v0.4.0/38 case 残留矛盾表述；`undefined/` 不存在；README.mbt.md 指针与 nop-compat/README 口径一致。

Exit Criteria:

- [x] 四修落地且 F-1 修复后 WI19 计划 `plan-status --check` exit 0。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-27.md`, 本计划

- [x] 独立复审逐项（四修 + 门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 门禁全绿（moon ×2/fmt/test-all/validate-suite+自测/recorder/ci-report/inventory-check scoped）；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-wi22cs-1-1 exit=0 payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65
  - `moon check --deny-warn` exit 0。
- pass moon-check-all exec-wi22cs-1-2 exit=0 payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65
  - `moon check --deny-warn --target all` exit 0。
- pass moon-fmt exec-wi22cs-1-3 exit=0 payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65
  - `moon fmt --check` exit 0。
- pass moon-test-all exec-wi22cs-1-4 exit=0 payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65
  - `moon test --target all` exit 0：wasm 551/551、js 514/514、wasm-gc 508+4 unsupported、native 554+2 unsupported——与 WI21 基线逐项吻合（零行为变化）。
- pass validate-suite exec-wi22cs-1-5 exit=0 payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65
  - `validate-suite.mjs nop-compat/suite` exit 0（220 case）+ `--digest` = `df0e242a…`（不变，语料零字节触碰）；validate-suite/embed-suite/check-inventory/check-support-matrix 四个 `node --test` 自测全 exit 0（18/7/4/3 pass）。
- pass recorder-selftest exec-wi22cs-1-6 exit=0 payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65
  - `node --test nop-compat/recorder/nop/recorder.test.mjs` exit 0（59/59）。
- pass ci-report-fixture exec-wi22cs-1-7 exit=0 payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65
  - `bash nop-compat/tools/ci-report.sh` exit 0 + `--self-test` exit 0。
- pass inventory-check exec-wi22cs-1-8 exit=0 payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65
  - exit 0：HEAD==pin `74cb4db6`（items 11168 / orm 166，scanned paths clean）；canonical 分支 HEAD 实测 `d93239574060baa4ec21ada005e334bcc80734bd`。
- pass age-docs exec-wi22cs-1-9 exit=0 payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65
  - `check-doc-references` + `check-doc-timeliness` + `check-docs-garbled --blocking` 三检查全 exit 0。
- pass check-plan-receipt-format exec-wi22cs-1-10 exit=0 payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65
  - 105 plan 文件扫描，0 malformed review conclusion lines。
- pass plan-check exec-wi22cs-1-11 exit=0 payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65
- 2026-12-27：复审 pass #reverify-wi22cs-reverifier-1-e0ccfd4f（wi22cs-reverifier 冷启动独立，异于 executor/plan-reviewer/既往 wi15-wi21 actor）：F-1/F-2/F-3/F-4 逐项 fixed-verified（WI19 frontmatter 单点 flip、Closure 未触碰且 mis-claim 已注记；roadmap Current Baseline 现行化零残留；undefined/ 不存在；README.mbt.md 指针与 nop-compat/README.md 一致含 bonus d9323957 更新）；门禁复跑全实跑 exit 0：moon check ×2 / fmt / test --target all（wasm 551、js 514、wasm-gc 508+4、native 554+2）/ validate-suite 220+digest df0e242a… 不变+4 自测 32 pass / recorder 59/59 / ci-report+--self-test / inventory-check exit 0 @ pin 74cb4db6（非 drift）/ age-docs 三检 / receipt-format 105 plans / plan-status --check WI22(active pending-reverify)+WI19(completed) 双 exit 0 / 离线 cli spot verify 2 case pass（相对 --nop-dir）；零文件编辑。
- payload 22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65 base=fed38767783dfd49a61b4d3c58b5f3b3583935b7 paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-2500-wi22-final-deep-autofix-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","README.mbt.md"]

  - `plan-status --check` 本计划（WI22）与 WI19 计划（frontmatter 翻转后 rawStatus=completed，receipt integrity PASS）各 exit 0。

## Independence Record

- Plan author: lead · Plan review: wi22cs-plan-reviewer · Executor: wi22cs-executor · 复审: wi22cs-reverifier · Closure audit: wi22cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-2500-wi22-final-deep-autofix-plan-1-91b4e02d to wi22cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-2500-wi22-final-deep-autofix-plan-1-91b4e02d
  （1 项必需修正后通过：①REQUIRED——F-1 口径纠正：WI19 计划 `## Closure` 节已在交付 commit 23cddc2b 落地且合规（评审者实测 plan-status exit 0），WI21 报告「缺 Closure」子主张与仓内事实不符；修复范围收敛为 frontmatter `status: active→completed` 单点 flip（WI20 06b87e6 先例：交付后仅动状态面），并在本节注记报告偏差。②F-2 裁决 pass——roadmap `## Current Baseline` 为「what exists」现行时态面（roadmap-authoring §5），v0.4.0/38-case 与「平台侧暂未修改」两条现时假断言（L70/L73）最小重写，锚点与仓内实测一致；③F-3 裁决 pass——`undefined/suite.json/` 空、untracked、无门禁读取、现行代码无复现路径（WI17 F-1 后 nopDir 响亮校验），删除安全、代码修复正确出界。非阻塞观察：nop-compat/README.md L7 canonical commit 295db82da5 落后于分支现 HEAD d9323957（WI21 F5 再生 rebase 所致，A1 重开触发类观察，出 WI22 范围，浮出给 coordinator。）

## Execution

- Executor: wi22cs-executor
- 2026-12-27（cold-start，docs/cleanup-surface，零行为变化；Nop 侧零改动——只读探测 `git -C nop-compat-migration worktree rev-parse HEAD` = `d93239574060baa4ec21ada005e334bcc80734bd`）：
  - **F-1**：WI19 计划 frontmatter `status: active` → `completed` 单点 flip（Closure 节已在交付 commit 23cddc2b 在位且合规——按 Draft Review Record ① 口径不触碰；WI21 报告「缺 Closure」子主张与仓内事实不符，偏差在 Draft Review Record 注记）。修复后 `plan-status --check` WI19 计划 exit 0（rawStatus=completed，receipt integrity PASS）。
  - **F-2**：roadmap `## Current Baseline` 现行化——「套件 v0.4.0/38 case」bullet 重写为 v1.0.0/220 case 现行段落（digest `df0e242a…` @ pin `74cb4db6`、canonical 在 Nop 分支 `feat/nop-compat-migration` @ `d9323957` 未合并、WI21 A1 重开触发条件、本仓只读镜像 + MoonBit adapter、live 基线 `reports/baseline-wi18.json`），并删除「`nop-entropy` 平台侧暂未修改…按 WI20 迁移」过期行；一段落、无历史叙述（per-WI 行承载历史）。
  - **F-3**：仓根游离空目录 `undefined/suite.json/`（及父 `undefined/`）`rmdir` 删除，复查不存在。成因无新证据（WI21 审计已注记工具路径拼接副作用推断、现行代码无复现路径），不做代码改动。
  - **F-4**：根 `README.mbt.md` Layout 后增「nop-compat suite canonical pointer」小节（canonical 归属 Nop 分支 `feat/nop-compat-migration` @ `d9323957`、digest `df0e242a…` 锁定、本仓 `nop-compat/suite/` = v1.0.0 只读镜像被 MoonBit adapter 消费；链 `docs/architecture/nop-compat-suite.md` §2 与 `nop-compat/README.md`）。
  - **Bonus**：`nop-compat/README.md` canonical commit `295db82da5c6…` → `d93239574060baa4ec21ada005e334bcc80734bd`（一行更新；WI21 F5 再生 rebase 后的分支现 HEAD；digest/pin/base 不变）。
  - **日志**：`docs/logs/2026/12-27.md` 顶部追加 WI22 一节。
  - **门禁汇总**：见 Verification 各行（runId exec-wi22cs-1-*，全部实跑；`NOP_PG_LIVE_TESTS` 未设置；inventory-check exit 0 如实记录——HEAD 仍为 pin `74cb4db6`，非 drift 形态）。

## Closure

- dispatch audit #audit-20261227-2026-12-27-2500-wi22-final-deep-autofix-plan-1-53105f41 to wi22cs-closure-auditor
- accepted #audit-20261227-2026-12-27-2500-wi22-final-deep-autofix-plan-1-53105f41: verdict pass（P0 0 / P1 0 / P2 0 / P3 0，冷启动闭环审计 wi22cs-closure-auditor，异于 executor/plan-reviewer/reverifier）——F-1..F-4 逐项 fixed-verified（WI19 frontmatter completed + plan-status exit 0；roadmap Current Baseline 现行时态零残留、锚点 df0e242a…@74cb4db6/d9323957 相符；undefined/ 不存在；README.mbt.md 指针与 nop-compat/README.md d9323957 一致）；闭环审计独立实跑 exit 0：validate-suite 220 case + digest df0e242a… 不变 + 4 自测、moon check --deny-warn、age-docs 三检、inventory-check exit 0（HEAD==pin 74cb4db6，非 drift，如实记录）、moon test --target js -p runner 65/65；其余门禁由 reverifier #reverify-wi22cs-reverifier-1-e0ccfd4f 全实跑覆盖、抽查相符；snapshot 复现 payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65 base=fed38767783dfd49a61b4d3c58b5f3b3583935b7 与 proof 行逐项恒等；零文件编辑；payload=22f701a50b44692ad6515f35a85917f97db3b3207b258fad5979312240b2ae65 ownership=whole-files


## Deferred But Adjudicated

（F-5/F-6 豁免维持；nop-compat-nop Java 化 → 后续；CI remote → ISS-0042）
