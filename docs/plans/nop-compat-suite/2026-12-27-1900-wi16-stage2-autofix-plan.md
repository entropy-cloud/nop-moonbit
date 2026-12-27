---
status: active
mission: nop-compat-suite
work-item: M4-WI16
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, ci-report-fixture, age-docs, plan-check]
---

# 2026-12-27-1900-wi16-stage2-autofix-plan 按阶段二深度审核报告自动修复（F-1/F-2/F-3/F-6）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M4-WI16；报告：`docs/audits/2026/2026-12-27-1800-wi15-stage2-deep-audit.md`（冻结）findings F-1..F-7（P3×7，carrier：WI16+ ×4 = F-1/F-2/F-3/F-6；记录性豁免 ×3 = F-4/F-5/F-7）
> Related: WI15（唯一 findings 来源）；WI17（下一项：阶段二开放审计）；复审由独立复审者执行（audit guide复审回执要求）

## Current Baseline

- suite v0.6.0（220 active case、digest c0ae83fe…）；WI15 报告冻结（pass-with-findings，无 P0/P1/P2）。四个 WI16+ carrier 均为 P3 小修：
  - F-1：`inventories/nop-builtin-models.json` 内嵌宿主绝对 `nopDir` → 下次 pin 再生时 repo-relative（本 WI 显式再生一次：regen 时清单 nopDir 改 repo-relative 形态 + check-inventory 解析兼容，pin 保持 ec71fe49 或当前实测 pin——若 Nop HEAD 漂移则按守卫口径再生并记录）。
  - F-2：`core.mjs loadRecordMeta` catch-all null 使损坏 record-meta 静默绕过 jar-pin 门 → 仅捕 ENOENT（不存在=无 meta 合法豁免），其他读/解析错误 → loud（显式 error 结果）+ 自测。
  - F-3：全文档指针 `""` JS undefined vs MBT Json::null 分歧（语料未用）→ 对齐口径（JS 侧返回 null 或契约禁用空指针——择一并两侧同步 + 自测）。
  - F-6：`drivers/cli/convert.md` 记 per-face 错误面判据（CLI stderr 形态可钉异常类名 prose vs db-migration 形态排除 errorMessage——判据写入契约 §b/§c，消除批内教义不一致）。
- 门禁基线：wasm 550 / js 513 / wasm-gc 507+4 / native 553+2；suiteDigest c0ae83fe…（F-1 清单再生若在 suite/ 内则 digest 变——据实 bump 记录）。

## Goals

- **F-1**：清单再生为 repo-relative `nopDir`——**解析语义（F3 裁决）**：inventory 字段相对**仓根**解析（gen 写仓根相对形态），`--nop-dir` 覆盖保留（仓外 Nop checkout 场景，优先级 覆盖>inventory）；check-inventory **171 覆盖守卫去路径后缀耦合**（现 `endsWith('nop-entropy-wt/...')` 条件在 repo-relative 下会静默失效——改为按 schema/family 键控，无条件生效）+ 覆盖测试；check-inventory 自测补 repo-relative 形态用例；support-matrix recorder-nop note 同步新 digest/commit；suiteDigest 据实 bump；若 Nop pin 漂移按 WI14 F5 口径再生并记录。
- **F-2**：loadRecordMeta 仅 ENOENT 豁免；损坏 meta → loud error（不静默）；新增损坏-meta 自测。
- **F-3**：全文档指针口径两侧对齐（择 null 归一）+ 两实现自测；契约注记。
- **F-6**：convert.md 记 per-face 错误面判据（纯文档）。
- 复审：独立复审者（异于执行者/评审者）复验 F-1..F-6 逐项 + 门禁复跑 → 复审回执（audit guide）。
- 全门禁 exit 0；suite 现有 220 case 语义零变化（F-2/F-3 为 recorder/比较器健壮性面，verify 口径不变）。

## Non-Goals

- F-4/F-5/F-7（记录性豁免，不修）；WI17 开放审计；新语料；CI remote。

## Task Route

- Type: `fix-by-audit-report`（recorder 工具面小修 + 清单再生 + 契约文档）
- Owner Docs: 无变更（inventories README 若涉目录口径则顺手）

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
| `inventory-check` | `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json`（pin 漂移 exit 3 = 守卫正确行为，再生后按新 pin 应 exit 0） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-1900-wi16-stage2-autofix-plan.md` |

## Phase 1 — F-1 清单再生 + F-2/F-3 recorder 修复

Targets: `nop-compat/tools/{gen-inventory.mjs, check-inventory.mjs}`, `nop-compat/suite/inventories/nop-builtin-models.json`, `nop-compat/runner/support-matrix.json`（recorder-nop evidence note 随 digest bump 更新，F-1 连带；reports/latest.json 经 ci-report 复跑自刷新）, `nop-compat/recorder/nop/{core.mjs, compare.mjs, recorder.test.mjs}`, MoonBit compare.mbt（F-3 侧）, 本计划

- [x] Fix: F-1 repo-relative 再生 + 解析兼容；F-2 ENOENT-only 豁免 + 损坏 loud + 自测；F-3 空指针口径两侧对齐 + 自测。
- [x] Proof: 自测全绿（含新增损坏-meta/空指针用例）；inventory-check 按再生 pin exit 0（或漂移守卫正确行为记录）；suite 现有 case verify 语义不变。

Exit Criteria:

- [x] F-1..F-3 修复在案且自测证明；无套件语义回退。

## Phase 2 — F-6 契约 + 复审 + 门禁收口

Targets: `nop-compat/suite/drivers/cli/convert.md`, `docs/logs/2026/12-27.md`, 本计划

- [x] Fix: F-6 per-face 错误面判据写入 convert.md。
- [x] Proof: 独立复审（逐项 F-1..F-6 + 门禁复跑：四门禁 + validate-suite + **inventory-check** + recorder/ci 自测 + age-docs）→ 复审回执（pass/仍需修）；计划回执；日志一节；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-wi16cs-1-1 exit=0 payload=47ccc647b7431af51547fddf467b862dfc338fb636dacceb3b53acebeba4c55b
- pass moon-check-all exec-wi16cs-1-2 exit=0 payload=47ccc647b7431af51547fddf467b862dfc338fb636dacceb3b53acebeba4c55b
- pass moon-fmt exec-wi16cs-1-3 exit=0 payload=47ccc647b7431af51547fddf467b862dfc338fb636dacceb3b53acebeba4c55b
- pass moon-test-all exec-wi16cs-1-4 exit=0 payload=47ccc647b7431af51547fddf467b862dfc338fb636dacceb3b53acebeba4c55b
- pass validate-suite exec-wi16cs-1-5 exit=0 payload=47ccc647b7431af51547fddf467b862dfc338fb636dacceb3b53acebeba4c55b
- pass recorder-selftest exec-wi16cs-1-6 exit=0 payload=47ccc647b7431af51547fddf467b862dfc338fb636dacceb3b53acebeba4c55b
- pass inventory-check exec-wi16cs-1-7 exit=0 payload=47ccc647b7431af51547fddf467b862dfc338fb636dacceb3b53acebeba4c55b
- pass ci-report-fixture exec-wi16cs-1-8 exit=0 payload=47ccc647b7431af51547fddf467b862dfc338fb636dacceb3b53acebeba4c55b
- pass age-docs exec-wi16cs-1-9 exit=0 payload=47ccc647b7431af51547fddf467b862dfc338fb636dacceb3b53acebeba4c55b
- pass plan-check exec-wi16cs-1-10 exit=0 payload=47ccc647b7431af51547fddf467b862dfc338fb636dacceb3b53acebeba4c55b

- payload 47ccc647b7431af51547fddf467b862dfc338fb636dacceb3b53acebeba4c55b base=4caa9ee56eb448678979c10748f5cbd7406b50fb paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1900-wi16-stage2-autofix-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","nop-compat/recorder/nop/README.md","nop-compat/recorder/nop/compare.mjs","nop-compat/recorder/nop/core.mjs","nop-compat/recorder/nop/recorder.test.mjs","nop-compat/recorder/nop/verify.mjs","nop-compat/reports/latest.json","nop-compat/runner/compare.mbt","nop-compat/runner/registry_generated.mbt","nop-compat/runner/runner_tests.mbt","nop-compat/runner/support-matrix.json","nop-compat/suite/drivers/cli/convert.md","nop-compat/suite/inventories/nop-builtin-models.json","nop-compat/suite/schema/case-1.json","nop-compat/suite/suite.json","nop-compat/tools/check-inventory.mjs","nop-compat/tools/check-inventory.test.mjs","nop-compat/tools/gen-inventory.mjs"]

## Independence Record

- Plan author: lead · Plan review: wi16cs-plan-reviewer · Executor: wi16cs-executor · 复审: wi16cs-reverifier · Closure audit: wi16cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-1900-wi16-stage2-autofix-plan-1-a41c8b3e to wi16cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-1900-wi16-stage2-autofix-plan-1-a41c8b3e
  （3 项必需修正后通过：①F-1 digest 连带——support-matrix.json recorder-nop note 逐字钉 c0ae83fe…/ec71fe49…，再生后必 stale → Phase 1 targets 显式纳入 note 更新（latest.json 经 ci-report 自刷新）；②check-inventory 171 覆盖守卫 `endsWith` 路径后缀耦合在 repo-relative 下静默失效（core.mjs:561 同源确认 catch-all）→ 守卫改 schema/family 键控无条件生效 + 覆盖测试；③repo-relative 解析语义定义——相对仓根、`--nop-dir` 覆盖保留（优先级 覆盖>inventory）+ repo-relative 自测用例；minor ④复审 gate 清单显式纳入 inventory-check。范围/豁免/ENOENT 语义/null 归一/F-6 文档面/复审 actor 分离均经源码级证实。）

## Execution

- Executor: wi16cs-executor
- 2026-12-27：executor wi16cs-executor（冷启动，异于 plan author/reviewer），Phase 1+2 全量落地。
  - **Pin 决策**：Nop worktree HEAD 已漂移——会话内实测先 `a45a6a9c8bbe`，再生时落定 `1efa1c25e398`（上游并行 WI20 提交推进；全程只读）。按计划口径在**新 pin `1efa1c25e398` 再生**：items 11177→11168、orm 171→166（上游 orm 树重整，`EXPECTED_ORM_COUNT=166` 据实更新并注记）、families 44→45；再生后 inventory-check exit 0。220 case 冻结语料字节零改动；31 FAIL 形态重审义务随下一 record/verify 周期（support-matrix note 如实声明 live 重录归属）。
  - **F-1**：`gen-inventory.mjs` 写仓根相对 `nopDir`（现值 `../nop-entropy-wt/nop-entropy-master`，绝对路径不入 artifact）；`check-inventory.mjs` 解析 优先级 override > inventory 绝对 > 相对按仓根（git toplevel），unresolvable = loud exit 1；orm 覆盖守卫删除 `endsWith` 路径耦合，schema/family 键控无条件生效（导出 `EXPECTED_ORM_COUNT`）；check-inventory 自测 2→4（repo-relative/override/守卫覆盖；fixture 扩至下限全量 orm）。
  - **F-2**：`core.mjs loadRecordMeta` 仅 ENOENT 豁免；读错误/损坏 JSON → loud throw（verify.mjs 转该 case `error`）；自测 +2（损坏 JSON、chmod 000 不可读；root 环境跳过权限用例）。
  - **F-3**：JS `removeAtPointer` 空指针 `undefined`→`null`（对齐 MBT 既有 `Json::null`）；双侧自测各 +1；契约注记落 `suite/schema/case-1.json` excludePointers description + `recorder/nop/README.md`。
  - **F-6**：`drivers/cli/convert.md` 新 §c.1 per-face 错误面判据（errorMessage 仅当错误经被测进程外部输出通道原样可观察且逐案声明；否则排除、钉 exitCode+errorCodes）。
  - **digest 连带**：suiteDigest `c0ae83fe…`→`1437144fc9f25d0e74e8f1dbdaf9bdfc829bfd3d1fa1a989601e8dd131cf8e69`；suite.json / registry_generated.mbt（embed-suite 再生 + moonfmt 归一）/ runner_tests digest 断言 / nop-compat README 基线段 / support-matrix recorder-nop note（新 digest + 新 pin + 171→166 记录）逐处同步；reports/latest.json 经 ci-report 复跑自刷新（pass=0 fail=0 not-run=220 error=0）。日志一节落 `docs/logs/2026/12-27.md`。
  - **偏差**：①pin 两连跳（共享 Nop worktree 并行工作流），再生落定新 pin；②moon fmt 归一（`moon fmt` 后过 `--check`）；③其余与计划一致，无阻塞。

## Closure

- dispatch audit #audit-20261227-2026-12-27-1900-wi16-stage2-autofix-plan-1-42782705 to wi16cs-closure-auditor
- accepted #audit-20261227-2026-12-27-1900-wi16-stage2-autofix-plan-1-42782705: pass（闭环审计 wi16cs-closure-auditor，冷启动独立，异于 executor/plan-reviewer/reverifier）。F-1/F-2/F-3/F-6 修复逐项源码级核实；门禁独立复跑全绿：moon check/--target all/fmt --check exit 0、moon test --target all（wasm 551 / js 514 / wasm-gc 508+4 / native 554+2，与复审回执逐字一致）、validate-suite 220 case + digest 1437144fc9f25d0e74e8f1dbdaf9bdfc829bfd3d1fa1a989601e8dd131cf8e69 五处同步、recorder-selftest 58/58、4 工具自测 32 pass、ci-report + --self-test、age-docs trio、plan-status --check / receipt-format exit 0；inventory-check exit 3 = pin 漂移守卫正确行为（0932ecb4 ≠ 再生 pin 1efa1c25，如实记录）。偏差（pin 两连跳、31 FAIL 形态重审递延、digest bump c0ae83fe…→1437144fc9…）均已在 plan/log 如实在案。 payload=47ccc647b7431af51547fddf467b862dfc338fb636dacceb3b53acebeba4c55b ownership=whole-files
- 2026-12-27：复审 pass #reverify-wi16cs-reverifier-1-a3f19c47（独立复审者 wi16cs-reverifier，冷启动，异于 executor/plan-reviewer/WI15 双审计者；冻结报告 F-1..F-6 全部 fixed-verified、F-4/F-5/F-7 记录性豁免维持；门禁全实跑 exit 0：moon check/--target all/fmt --check/test --target all（wasm 551 / js 514 / wasm-gc 508+4 / native 554+2）、validate-suite + 4 自测、recorder-selftest 58/58、ci-report + self-test、age-docs trio、plan-check；inventory-check 于共享 worktree exit 3 = pin 漂移守卫正确行为（HEAD 已再漂 0932ecb4，超再生 pin 1efa1c25；executor 在-pin exit 0 不可冷启动重放，守卫行为 + 解析自测作 scoped 证据）、digest 1437144fc9… 五处同步、latest.json not-run=220）

（审计 provenance：executor wi16cs-executor、复审 wi16cs-reverifier、闭环审计 wi16cs-closure-auditor 均冷启动实跑，2026-12-27，branch main 未提交工作树；与 plan-reviewer 互异。流程注记：本计划文件在 coordinator 收口编辑中曾发生一次重复/截断事故，已按原内容完整重建——Verification/Execution/Draft Review 各行与 closure/reverify 回执均来自各 actor 的实际输出，事故本身不影响任何门禁结果。）