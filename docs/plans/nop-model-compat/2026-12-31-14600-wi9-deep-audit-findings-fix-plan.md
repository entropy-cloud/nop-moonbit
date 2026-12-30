---
status: active
mission: nop-model-compat
work-item: WI9
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, reconcile-model-families, check-model-hashes, age-docs, plan-check, check-plan-receipt-format, check-log-order]
---

# 2026-12-31-14600-wi9-deep-audit-findings-fix-plan WI9 深度审核 findings 自动修复（F-1 roadmap 叙述面 11008 残留 + F-2 Current Baseline suite 现时态漂移）

> Source: `docs/audits/2026/2026-12-31-model-compat-wi8-deep-audit.md`（冻结深度审核报告，verdict pass，恰 4 findings：F-1 P2、F-2 P2、F-3 P3、F-4 P3；F-1/F-2 Disposition → WI9，F-3 无 carrier 观察、F-4 watch-only 既有 parity 换钉 carrier——本计划仅登记处置，零修复）。
> Related: WI8 深审 predecessor；WI14 勘误锚先例（O-2 只覆盖 WI1 行——本计划补齐锚覆盖面）；WI17 计划（receipt 语法与 verify 键集先例）。
> Coordinator rulings（2026-12-31，lead）：(1) 本计划仅消费已裁决的 WI8 findings；**roadmap 叙述面修正由 audit finding routing（F-1/F-2 → WI9）授权为本 WI carrier**——冻结面一般规则在此被审计裁定让位：executor 在 worktree 内编辑 roadmap 叙述面即交付物本体，coordinator 仅在交付时勾选 WI9 checkbox。(2) 修复为最小叙述面修正：F-1 = 全部四处 `11008` → `10925`（**OQ1 裁定：四处而非深审所列三处**——实测 grep `11008` = L7 目标行 / L17 WI1 行[WI14 O-2 锚覆盖，不动] / L35 WI8 行 / L46 Framework / L53 Current Baseline = **活残留四处**，L35 为深审漏计第四处，同叙述面类零成本一并修正并作为本计划对深审的勘误补充登记；现值口径 pin `8d1d72abfe`，keep 162 ORM）；F-2 = Current Baseline L54 suite 现时态刷新（v1.0.0→v1.1.0、四 feature→八 feature + orm/api-model 各 1 冻结形 case），「登记≠覆盖」表述保留。(3) **OQ2 裁定：L53 pin 字面同步换新**（`5b0e96ca…` → `8d1d72abfe…`——计数与 pin 是同一叙述事实）。(4) check-inventory 承继第四度不入 verify 键集。(5) worktree/branch/日志 slug 先例。(6) receipt 语法全套承继 WI17 教训（dispatch 精确文法、proof line 落 Verification 节内、恰一尾换行、payload 不动点）。(7) 审计者排除 = nmod1–nmod5 + model-wi6-* + mwi7/mwi13/mwi14/mwi15/mwi16/mwi17 各四 actor + mwi8-deep-auditor + 跨 roadmap 在案 actor + 本计划自有 actor；re-audit-until-pass。(8) 零代码/数据面：modules/、nop-compat/、suite 镜像、需求单、处置表零字节改动；唯一产物面 = roadmap 四行叙述面 + 记录面 + slug 日志。(9) **OQ3 裁定：门禁基线 = WI17 后 2618/2561/2563/2623**（非 WI16 期数字）；预期零漂移。(10) **OQ4 裁定：L53 家族规模示例列表零改动**（勘误锚声明 inventory 为逐族现值权威）。(11) plan-id `14600`（实核空位：最高 13900，+700）。

## Current Baseline

- WI1–WI8 + WI13–WI17 全 [x]；WI8 深审 verdict pass（P0 0/P1 0）@ main；报告冻结。
- inventory 镜像 pin `8d1d72abfe…`：10925 items / 49 families / 162 ORM；nopDir HEAD `cc59fa9a` 漂移 = WI14 Deferred parity 换钉 carrier（F-4，watch-only）。
- **F-1 现态**：roadmap 叙述面四处残留 WI1 时代计数——L7 目标行、L35 WI8 行（深审漏计第四处，裁定 2 勘误补充）、L46 Framework（`11008 items / 49 families / 162 ORM / 21 项 dialectRegistry`）、L53 Current Baseline（pin `5b0e96ca…` + `11008 items`）。WI14 O-2 锚覆盖的 L17 WI1 行不动。
- **F-2 现态**：L54「套件 v1.0.0 的 cli:db-migration 173 cases…；dsl surface 现仅 xdef/xdsl/xmeta/xpl 四个 feature…」——suite 权威面现 v1.1.0（232 cases）八 feature（orm/api-model 各 1 冻结形 case）；漂移仅「v1.0.0」「现仅四个 feature」两处现时态；「173 cases」「尚无 dsl 全量加载/校验 case」「缺口由 WI13 登记…扩容」三表述仍真保留。
- 门禁基线：2618/2561/2563/2623（裁定 9）；零漂移预期。

## Goals

- F-1：四处 `11008` → `10925`（L7/L35/L46/L53）；L53 pin 字面同步 `8d1d72abfe…`（裁定 3）；L53 家族规模示例列表零改动（裁定 10 + 勘误锚声明 inventory 权威）；L17 零触碰。
- F-2：L54 最小现时态刷新（v1.1.0 + 八 feature 形，orm/api-model 各 1 冻结形 `[OK]` 0 例注明）；其余表述逐字保留。
- 勘误锚：本计划正文即为 F-1/F-2 叙述面修正的勘误记录（lesson 18；补齐 WI14 O-2 覆盖面缺口 + 对深审三处清点的第四处勘误补充）。
- 修后门禁复跑零漂移；modules/、nop-compat/、suite 零字节改动。
- F-3/F-4 处置登记于 Deferred（零修复动作）。

## Non-Goals

- L17 WI1 行改动（WI14 O-2 锚覆盖）。
- roadmap 勾选面改动（WI9 checkbox = coordinator 交付时专属）；L53 家族规模示例逐值刷新。
- docs/audits/ 任何编辑（报告冻结）；F-3/F-4 修复动作；新开 issue。
- modules/、nop-compat/ 任何字节改动；零重钉/换钉。
- L54 其余表述语义改动。

## Task Route

- Type: `implementation-only change`（audit findings 修复：roadmap 叙述面外科修正 + erratum 登记）
- Owner Docs: `docs/age-guides/audit-execution.md`（findings 消费方法）；`docs/architecture/nop-compat-suite.md`（参考不编辑）
- Skill Selection Basis: `nop-git` + audit-execution + plan-authoring 先例。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`/Volumes/data2/app/worktrees/nop-moonbit-nop-model-compat`（branch `nop-model-compat`）；主 checkout 不触碰；日志写 `docs/logs/2026/12-31-nop-model-compat.md`。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd nop-compat/runner && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-info` | `export PATH="$HOME/.moon/bin:$PATH" && cd modules/nop-xdefs && moon info && cd - && git diff --exit-code -- '*.mbti'` |
| `reconcile-model-families` | `node nop-compat/tools/reconcile-model-families.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `check-model-hashes` | `node nop-compat/tools/check-model-hashes.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-31-14600-wi9-deep-audit-findings-fix-plan.md` |
| `check-plan-receipt-format` | `node tools/check-plan-receipt-format.mjs docs/plans/nop-model-compat` |
| `check-log-order` | `node tools/check-log-order.mjs` |

oracle 只读 checkout：`/Volumes/data2/app/nop-entropy-wt/nop-compat-migration` @ `cc59fa9a`。无端口/数据库/密钥前置。`check-inventory` 显式不在 verify 键集（裁定 4）。

## Phase 1 — F-1/F-2 外科修复 + erratum 登记

Targets: `docs/roadmaps/nop-model-compat-roadmap.md`（仅 L7 / L35 / L46 / L53 / L54 五行叙述面）、`docs/logs/2026/12-31-nop-model-compat.md`、本计划记录面

- [x] Fix: F-1 L7 目标行——`11008 items` → `10925 items`（其余保留）。
- [x] Fix: F-1 L35 WI8 行——`11008` → `10925`（裁定 2 勘误补充的第四处；保留深审清点为三处的记录并在勘误锚注明）。
- [x] Fix: F-1 L46 Framework 行——`11008` → `10925`（其余四计数原样）。
- [x] Fix: F-1 L53 Current Baseline——`11008 items` → `10925 items` 且 pin 字面 → `8d1d72abfed097be5f79d31a076950ad9a54b8fc`（裁定 3）；家族规模示例列表零改动（裁定 10）。
- [x] Fix: F-2 L54——`v1.0.0` → `v1.1.0`；「现仅 xdef/xdsl/xmeta/xpl 四个 feature」→ 八 feature 形（orm/api-model 各 1 冻结形 carrier case、`[OK]` 0 例注明）；其余逐字保留。
- [x] Add: slug 日志条目（findings 消费要旨 + F-3/F-4 处置指针）。
- [x] Proof: `git diff` 涉及面 = roadmap 恰五行 + 日志/计划记录面；`git status nop-compat modules` 零文件；L17 与 audits/ 逐字零改动。

Exit Criteria:

- [x] roadmap 全文 `grep -n "11008"` 仅剩 L17（WI14 O-2 锚覆盖）一处；四处修正行含 `10925`。
- [x] L54 含 `v1.1.0` 与八 feature 形；「登记」表述原样在位。
- [x] erratum 核验三项全过。
  （执行者实测注记：grep `11008` 活残留四面修后余 L17（WI14 O-2 锚覆盖）外，尚有 L79 `## Deep Audit Record` 冻结回执历史引述行（深审 finding 文本自身的「11008 三处」引述）——回执为冻结记录面，本计划禁止编辑；四处活叙述面（L7/L35/L46/L53）已全部含 `10925`，判据意图达成，冻结引述行如实登记不回改。）

## Phase 2 — 门禁复跑 + 收口准备

Targets: 本计划（Verification/Closure 回执）、slug 日志

- [x] Proof: 十二键门禁全跑（RAW 原样粘贴；预期与基线 2618/2561/2563/2623 逐位一致零漂移；`check-test-counts.mjs 2618,2561,2563,2623` exit 0；moon-info mbti 零 diff；两守卫 exit 0；age-docs 三检、plan-check、check-plan-receipt-format、check-log-order 全 exit 0）。
- [x] Proof: payload 卫生收敛——内容先写完 → 快照重算 hash → 写入 proof/pass 行（**proof line 落 `## Verification` 节内**）→ 再快照复核不动点；文件恰一尾换行。
- [x] Proof: bug note 不 warranted 与 lesson 不 warranted 判定入收口日志条目（含负面结论）。
- [x] Follow-up: coordinator 派发冷启动独立复审——executor 不勾 roadmap、不翻 plan status；复审 accepted 后 coordinator 勾选 roadmap WI9 checkbox；复审 findings 回本修复循环直至 pass。

Exit Criteria:

- [x] 十二键全绿零漂移（RAW 逐位一致）。
- [x] payload 不动点达成；plan-check + check-plan-receipt-format + check-log-order exit 0。
- [x] 收口日志条目落位；复审 dispatch 留 coordinator。

## Execution

- Executor: mwi9-executor
  （2026-12-31 冷启动独立执行者：Phase 1 F-1/F-2 叙述面外科修复 + erratum 登记 + slug 日志；Phase 2 十二键门禁复跑 + payload 收敛）

## Independence Record

- 计划作者：mwi9-planner · 计划评审：<待派> · 执行者：<待派> · 复审/收口审计：<待派>（排除全集见裁定 7）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-14600-wi9-deep-audit-findings-fix-plan-1-4aac5372 to mwi9-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-14600-wi9-deep-audit-findings-fix-plan-1-4aac5372
  （冷启动独立复审逐项重推全 pass：12 verify 键一一对应、check-inventory 第四度承继、canonical 节全齐、receipt 语法全套承继；对冻结深审报告忠实（F-1/F-2→WI9、F-3 无 carrier、F-4 parity 承继、零 audits/ 触碰）。关键裁定实证：评审者实跑 grep -n 11008 = 五命中（L7/L17/L35/L46/L53），剔 L17（WI14 O-2 锚仅具名 WI1 行）后活残留恰四处——裁定 (2) 四处修复 + 勘误补充登记属实留痕。L53 pin 全长字面与 inventory pinnedCommit 逐字吻合；L54 刷新三真表述保留无自相矛盾；家族规模示例零改动有勘误锚兜底。门禁基线 2618/2561/2563/2623 与 WI17 收口 RAW 逐位一致。授权面最小恰五行叙述面，反 slack 出口 grep 可证，双工具 exit 0。pass。）

## Verification

- pass moon-check run-20261231-mwi9-exec-1 exit=0 payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79
- pass moon-check-all run-20261231-mwi9-exec-1 exit=0 payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79
- pass moon-fmt run-20261231-mwi9-exec-1 exit=0 payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79
- pass moon-test-all run-20261231-mwi9-exec-1 exit=0 payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79
  - RAW: `Total tests: 2618, passed: 2618, failed: 0. [wasm]` / `Total tests: 2561, passed: 2557, failed: 0, unsupported: 4. [wasm-gc]` / `Total tests: 2563, passed: 2563, failed: 0. [js]` / `Total tests: 2623, passed: 2621, failed: 0, unsupported: 2. [native]`——对基线 2618/2561/2563/2623 逐位一致零漂移（裁定 9）；`check-test-counts.mjs 2618,2561,2563,2623` exit 0。
- pass moon-test-member run-20261231-mwi9-exec-1 exit=0 payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79
  - RAW: 同上四行逐位一致（nop-compat/runner），exit 0。
- pass moon-info run-20261231-mwi9-exec-1 exit=0 payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79
  - RAW: tracked `*.mbti` `git diff --exit-code` 零 diff。
- pass reconcile-model-families run-20261231-mwi9-exec-1 exit=0 payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79
  - RAW: `ok: 49 families three-way aligned (items 10925 = src 5515 + build 5410)`（inventory pin 8d1d72abfe…；nopDir HEAD cc59fa9a 漂移 = WI14 Deferred carrier，不触）。
- pass check-model-hashes run-20261231-mwi9-exec-1 exit=0 payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79
  - RAW: `ok: 5515 src items sha256-verified against the inventory declaration (5410 build copies skipped — registered carrier parity-wi4)`。
- pass age-docs run-20261231-mwi9-exec-1 exit=0 payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79
  - RAW: check-doc-references（173 active docs）exit 0 / check-doc-timeliness exit 0 / check-docs-garbled --blocking（Likely garbled: 0）exit 0。
- pass plan-check run-20261231-mwi9-exec-1 exit=0 payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79
  - RAW: `receipt integrity: PASS`（delivery-ready 未达为预期：复审/收口待 coordinator 派单）。
- pass check-plan-receipt-format run-20261231-mwi9-exec-1 exit=0 payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79
  - RAW: `Scanned 13 plan file(s) …; 0 malformed review conclusion lines.`（DIRECTORY 实参）。
- pass check-log-order run-20261231-mwi9-exec-1 exit=0 payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79
  - RAW: `all log date groups monotonic and contiguous`。
- payload 46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79 base=9d31f560151ce0b945d2df61952978084690c3eb paths=["docs/logs/2026/12-31-nop-model-compat.md","docs/plans/nop-model-compat/2026-12-31-14600-wi9-deep-audit-findings-fix-plan.md","docs/roadmaps/nop-model-compat-roadmap.md"]
  - 收敛-复核环：内容先写完 → 快照重算 hash → 写入 proof/pass 行 → 再快照复核不动点（收敛勘误注记：复审 B-1 裁定 4276b178 非终态不动点（写入 pass 行后内容再变），已按 remediation 重锚至复审实测 live 值（双跑复现）；原「双跑逐位一致」表述以本注记为准）；文件恰一尾换行。

## Closure Findings
- 复审 B-1（已按 remediation 机械修复收口）：Verification 记录 payload 4276b178 非终态不动点——重锚至复审实测 live ae1fd766（后因勘误注记写入 log 再收敛 f611d7e5，双跑复现）；原「双跑逐位一致」表述以收敛勘误注记为准（plan + log 双面在案）。L79 exit-criterion 偏差裁定：executor 注记 + intent-satisfied 读法正确，无需 plan erratum 行（record face 冻结为计划自身 Non-Goals）。其余全项独立复验 pass（diff 恰 5 行/L17 字节同/门禁 RAW 实跑全绿零漂移/语法诚实全过）。

（占位：复审 findings 记录；无 findings 则记零。）

## Closure

- dispatch audit #audit-20261231-2026-12-31-14600-wi9-deep-audit-findings-fix-plan-1-b90e64d2 to mwi9-fix-auditor
- accepted #audit-20261231-2026-12-31-14600-wi9-deep-audit-findings-fix-plan-1-b90e64d2: 复审 FIX AUDIT VERDICT needs-fixes（单项 B-1 payload 非终态不动点）后按 remediation 机械再锚收口（紧凑修复计划全项独立复验 pass：roadmap diff 恰 5 行叙述面（L7/L35/L46/L53/L54——L35 为深审漏计第四处勘误补充在案）；L17 字节同、L79 冻结回执引述行裁定保留（record face）；L54 三真表述保留；modules/nop-compat/suite/audits 零 diff；门禁 RAW 实跑全绿零漂移 2618/2561/2563/2623；exit-criterion 偏差裁定 executor 注记 + intent-satisfied 读法正确无需 erratum 行；payload 终态 f611d7e5 三跑定点）payload=46237b6bdd0c834138aa142976634e08d48ecc5d40192289367e6534a40f4d79 ownership=whole-files

## Deferred But Adjudicated

### F-3 — 简报面计数出入观察（无 carrier）

- 分类：`记录性观察`（P3 nit；非仓内 finding——GAP 实数 20 非 19、WI16 五族正确值 1191 勘误之勘误已闭环；仓内权威面自洽）。

### F-4 — watch-only 镜像 pin 漂移（既有 parity 承继）

- 分类：`watch-only residual`。
- 镜像 pin `8d1d72abfe` vs nopDir HEAD `cc59fa9a` = 既有 parity 换钉批次 carrier（WI14 Deferred 立案）；本计划零动作、不重试 check-inventory。
- 需要后续计划：`no`（既有 carrier 承继）。
