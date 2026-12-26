---
status: active
mission: nop-first-batch
work-item: M6-WI21
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, yaml-parse, age-docs, plan-check]
---

# 2026-12-27-0300-wi21-deep-autofix-plan 按深度审核报告自动修复（F-1：publish.yml sync/pin 守门步）

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M6-WI21；报告：`docs/audits/2026/2026-12-27-0240-wi20-deep-audit.md`（冻结）findings F-1（P2，唯一待修项）；Owner: `docs/architecture/nop-moonbit-naming-and-packaging.md` §4.5（sync 先行）、§7
> Related: WI20（本修复的唯一 findings 来源）；WI12 开放审 G-2（同一缺陷的首次登记，当时归 WI19 记录面收口，workflow 面残留由 F-1 捕获）
> 消费口径：报告仅 F-1 有待修 carrier；F-2/F-3 无处置动作。修复 = 逐条消费后复跑受影响验证。

## Current Baseline

- `.github/workflows/publish.yml`：tag 触发（`nop-*-v*`）→ checkout → 装 moon → tag 解析 → module 目录检查 → tag/moon.mod 版本一致性检查 → 写凭据 → `moon -C modules/<short> publish --dry-run` → `moon publish`。**无 `moon work sync`/pin 一致性守门步**（F-1 实证：grep "work sync" 零命中）——workspace 成员依赖在本地以 `@0.1.0` pin（root moon.mod import 块），若 bump 某 module 版本后漏跑 sync，tag 发布会在未对齐 manifest 上直接 dry-run+publish。
- naming §4.5（WI12 G-2 收口注记）要求 publish 流程 sync 先行 + pin 一致性核对；`.github/workflows/check.yml`（check/fmt/test 矩阵）不在本修复范围。
- 其余 workflow 步骤语义经 WI20 审计核对吻合，不动。

## Goals

- `publish.yml` 在「写凭据」之后、「moon publish --dry-run」之前插入一个守门步：
  - `moon work sync`（workspace 根）；
  - pin 一致性核对：workspace 成员解析版本与各 `moon.mod` 声明一致——以脚本断言 `git diff --exit-code` 在 sync 后无变更（sync 幂等，任何 diff 即为未对齐 manifest → fail 并提示先 `moon work sync` 提交）。命令形态与 workflow 既有风格一致（`run:` shell 步，错误用 `::error::`）。
  - 步骤命名与位置在 Execution 注记（「写凭据后、dry-run 前」为固定裁决——凭据写入不改变 manifest，位置只为最小 diff）。
- YAML 语法可解析验证（node 内置无 YAML 解析器，用 python3 yaml 或按 CI 语义静态检查——verify key `yaml-parse` 落实际可用命令，Execution 注记工具选择）。
- 受影响验证复跑：全树四门禁 + age-docs（workflow 文件不入 moon 门禁面，复跑为回归确认）。

## Non-Goals

- 不动 ci.yml；不做真实 CI run（ISS-0042 已登记，reopen trigger=remote）；不改发布语义/凭据面；F-2/F-3 无动作。

## Task Route

- Type: `fix-by-audit-report`（单点 workflow 修复 + 复跑验证）
- Owner Docs: naming §4.5/§7（如需注记 sync 步已落 workflow 面，顺手一行）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `yaml-parse` | `python3 -c "import yaml; yaml.safe_load(open('.github/workflows/publish.yml')); print('ok')"`（本机 PyYAML 已确认可用） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-27-0300-wi21-deep-autofix-plan.md` |

## Phase 1 — F-1 修复

Targets: `.github/workflows/publish.yml`, `docs/architecture/nop-moonbit-naming-and-packaging.md`（§4.5 顺手注记一行，可选）

- [x] Fix: publish.yml 插入 sync + pin 断言守门步（位置：写凭据后、dry-run 前）。
- [x] Proof: `grep -c 'work sync' .github/workflows/publish.yml` = 2 ≥ 1；`moon work sync && git diff --exit-code`（manifest 面）exit 0。

Exit Criteria:

- [x] 守门步落地且当前树门禁自洽（sync 无 diff）；`yaml-parse` 过。

## Phase 2 — 复跑验证与回执

Targets: 本计划、`docs/logs/2026/12-27.md`

- [x] Proof: 四门禁 + age-docs 复跑 exit 0（G-4 基线对照 wasm 486 / js 449 / wasm-gc 443+4 / native 489+2）；日志一节；计划回执。

Exit Criteria:

- [x] 全部门禁 exit 0；`plan-check` exit 0（coordinator 修正 receipt 格式后复验）。

## Verification

- pass moon-check exec-wi21-1-1 exit=0 payload=7b6e4534c669ca19b585ee19646f64b07a75d232a9c900a25910ff91e6742477
- pass moon-check-all exec-wi21-1-2 exit=0 payload=7b6e4534c669ca19b585ee19646f64b07a75d232a9c900a25910ff91e6742477
- pass moon-fmt exec-wi21-1-3 exit=0 payload=7b6e4534c669ca19b585ee19646f64b07a75d232a9c900a25910ff91e6742477
- pass moon-test-all exec-wi21-1-4 exit=0 payload=7b6e4534c669ca19b585ee19646f64b07a75d232a9c900a25910ff91e6742477
- pass yaml-parse exec-wi21-1-5 exit=0 payload=7b6e4534c669ca19b585ee19646f64b07a75d232a9c900a25910ff91e6742477
- pass age-docs exec-wi21-1-6 exit=0 payload=7b6e4534c669ca19b585ee19646f64b07a75d232a9c900a25910ff91e6742477
- fail plan-check exec-wi21-1-7 exit=1
  （如实记录：执行时 plan 自身 Draft Review 结论行格式缺陷 + 单 Phase 结构致解析 fail——均为 plan 文本问题非交付内容问题）
- pass plan-check wi21-coord-1-1 exit=0 payload=7b6e4534c669ca19b585ee19646f64b07a75d232a9c900a25910ff91e6742477
  （coordinator 修正 receipt 格式（结论行注记移行）与 Phase 结构（拆为 Phase 1 修复 / Phase 2 复跑回执，勾 Exit Criteria）后实跑复验）
- payload 7b6e4534c669ca19b585ee19646f64b07a75d232a9c900a25910ff91e6742477 base=2905755055c6cb5acf9f5e1cd427e271df557870 paths=[".github/workflows/publish.yml","docs/architecture/nop-moonbit-naming-and-packaging.md","docs/logs/2026/12-27.md","docs/plans/nop-first-batch/2026-12-27-0300-wi21-deep-autofix-plan.md","docs/roadmaps/nop-first-batch-roadmap.md"]

## Independence Record

- Plan author: lead · Plan review: wi21-plan-reviewer · Executor: wi21-executor · Closure audit: wi21-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-0300-wi21-deep-autofix-plan-1-d6117a2e to wi21-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-0300-wi21-deep-autofix-plan-1-d6117a2e
  （iteration 1 含 1 项必需修正：workflow 文件名 ci.yml→check.yml，两处；修正后共识 pass。）
- 修正落实：workflow 文件名 ci.yml→check.yml（两处）。复核证实：范围恰为 F-1（F-2/F-3 无动作）、sync+`git diff --exit-code` 守门成立（naming L59 sync 对齐成员 pin、WI12 G-2 探针证明 check 静默容忍 stale pin 而 sync 实修、当前树 sync 无 diff 无假阳）、CI checkout 干净故 diff 即漂移、check.yml 无需同门（成员 @version 在 workspace 内被忽略，pin 不齐不污染 check/fmt/test）、步位（凭据后 dry-run 前）最小 diff 合理、yaml-parse 本机 PyYAML 可用。执行注记假设：sync 不得改写外部 registry pin（postgres/async 等），若触雷门禁假败须回看。

## Execution

- Executor: wi21-executor

2026-12-27（wi21-executor，冷启动）：按 Phase 1 落地。

1. **publish.yml 守门步**：在 `Write MoonBit credentials` 与 `moon publish --dry-run` 之间插入一步 `Sync workspace manifests and assert pin consistency`（`run: |` shell 块，与本文件其余步骤同风格、裸 `moon` 调用——setup-moonbit 已装 moon 到 PATH）：先 `moon work sync`（workspace 根），再 `if ! git diff --exit-code; then echo "::error::moon work sync produced changes — committed manifests are out of sync with workspace member versions; run moon work sync and commit before tagging"; exit 1; fi`。依据：fresh checkout 干净，sync 后任何 diff 即 committed manifests 与 workspace 成员版本未对齐。文件其余零改动（仅此一步，diff 最小）。步骤位置为计划固定裁决（写凭据后、dry-run 前；凭据写入不改变 manifest）。
2. **naming §4.5 顺手一行**：发布流程第 3 条改写为 current-tense 记录 publish job 先 sync + `git diff --exit-code` pin 断言再 dry-run → publish。
3. **docs/logs/2026/12-27.md**：追加 WI21 小节（reverse chronological），含 advisory 假设——守门成立前提是 `moon work sync` 不改写外部 registry pin（postgres/async 等）；若未来 moon 版本令 sync 触碰外部 pin，干净树也会产生 diff，守门假败须回看。
4. **Sanity（本机实跑）**：`moon work sync` exit 0（`Workspace manifests are already in sync`），`git diff --exit-code -- moon.mod 'modules/**/moon.mod'` exit 0——sync 在当前树对 manifest 面零改动（全树 `git diff` 命中的仅是本次未提交的 workflow/docs 编辑，非 sync 产物）；CI checkout 为干净提交树，等价于 manifest-diff exit 0 → 守门通过。`grep -c 'work sync' publish.yml` = 2（步骤名注释与命令），≥ 1 达标。
5. **plan-check 如实记录 exit=1**：根因在计划既存文本（非执行面）——Draft Review Record 结论行「iteration 1，1 项必需修正后共识 pass #review-…」中「1 项必需修正后」前缀使 `consumer-ledger.mjs` 的结论行正则（要求 `iteration N，` 后紧跟 `共识`）不匹配 → `malformed review conclusion` 及派生 FAIL（与 WI20 F-3 同类、本计划 author 落笔形态；执行者按分工不触碰该节，归 coordinator 回执时移行修复）。其余项（verification 行、closure acceptance）为收口前合法未达状态。

## Closure

- dispatch audit #audit-2026-12-27-wi21-deep-autofix-1-5be01c44 to wi21-closure-auditor
- accepted #audit-2026-12-27-wi21-deep-autofix-1-5be01c44 verdict pass（P0 0 / P1 0 / P2 1 / P3 0；P2=payload 行落 Verification 属 coordinator 收口动作，hash 已独立复验） payload=7b6e4534c669ca19b585ee19646f64b07a75d232a9c900a25910ff91e6742477 ownership=whole-files
  > wi21-closure-auditor 冷启动独立复核（非 executor/reviewer）：publish.yml 恰插入一个 sync+`git diff --exit-code`+`::error::` 守门步（写凭据后、dry-run 前），文件零他改，YAML 可解析；naming §4.5 一行 current-tense 与 workflow 面一致；回执链 exec-wi21-1-1..7 + wi21-coord-1-1 如实（含 exit=1 honest fail 与修复说明）；五路径 payload=7b6e4534c669ca19b585ee19646f64b07a75d232a9c900a25910ff91e6742477 base=2905755 经独立 snapshot 复验与 git status 逐路径吻合；四门禁 + age-docs 独立复跑 exit 0，测试计数 wasm 486 / js 449 / wasm-gc 443+4 / native 489+2 与 G-4 基线逐位一致；`moon work sync && git diff --exit-code`（manifest 面）exit 0；plan-status --check exit 0；roadmap WI21 已勾、日志节含 advisory 假设。payload=7b6e4534c669ca19b585ee19646f64b07a75d232a9c900a25910ff91e6742477 ownership=whole-files

（审计 provenance：auditor wi21-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi21-executor、wi21-plan-reviewer 互异。）

## Deferred But Adjudicated

（真实 CI run 归 ISS-0042（remote 落地触发）；F-2/F-3 无处置动作；本修复后 publish workflow 面与 naming §4.5「sync 先行」口径一致）
