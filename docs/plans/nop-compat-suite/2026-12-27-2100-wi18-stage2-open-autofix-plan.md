---
status: active
mission: nop-compat-suite
work-item: M4-WI18
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, nop-record-verify, ci-report-fixture, age-docs, plan-check]
---

# 2026-12-27-2100-wi18-stage2-open-autofix-plan 按阶段二开放审核报告自动修复（F-1/F-4/F-2 + 31 FAIL 重审）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M4-WI18；报告：`docs/audits/2026/2026-12-27-2000-wi17-stage2-open-audit.md`（冻结）findings F-1/F-4（P2 → 本 WI）、F-2（P3 → 本 WI 顺手）、F-3/F-5（记录性豁免不修）
> Related: WI17（唯一 findings 来源）；复审由独立复审者执行；WI19 起 M5（成熟/版本化/迁移）

## Current Baseline

- suite v0.6.0（220 active case、digest 1437144fc9…）；WI17 报告冻结（pass-with-findings）。
- F-1（P2）：`driver-cli.mjs` workRoot 按 caller-cwd 拼接而 CLI 子进程以 `cwd: nopDir` 执行并按自身 cwd 解析 `-o` → 相对 `--nop-dir` 时产物落错目录（177 cli case 假 fail 风险；实跑复现相对 fail/绝对 pass）。inventory nopDir 现为相对形态 `../nop-entropy-wt/nop-entropy-master`——本 WI 修复后相对形态必须可用。
- F-4（P2）：`/tmp/nop-baseline-report.json`（WI14 时代替代证据）suiteDigest=759a596a… 与 WI15 终态 c0ae83fe…/现冻结 1437144fc9… 双失配未披露 → 全量重录/重验 + 重钉一致基线归本 WI；31 FAIL 形态 oracle 重审义务同轮（对照当前 pinned jars 逐形态复核，仍成立的维持、漂移的重录）。
- F-2（P3）：inventory `yaml-config` 族异质混合桶（.page.yaml×1054 + .prompt.yaml×148 + .i18n.yaml×254 + .flux.yaml）→ 按后缀语义拆桶重生成（无需改已落 case；清单口径改进）。
- Nop worktree HEAD 持续漂移——执行时 rev-parse 重确认；若超过 inventory pin 1efa1c25 则按 F5 口径再生清单（digest 据实 bump）。

## Goals

- **F-1**：driver-cli workRoot/产物路径以**绝对路径**解析（`path.resolve(nopDir, …)` 或以 nopDir 为基准归一），CLI 子进程 `-o` 传绝对路径 → caller-cwd 无关；自测覆盖相对 `--nop-dir` 形态（此前复现的相对 fail 场景转 pass）；177 cli case 的 record/verify 语义零变化。
- **F-4**：boot dev/H2 → **全量 220 case 重验**（recorder verify 当前冻结语料）→ 新基线报告（suiteDigest=1437144fc9… 或再生后新值，报告落 `nop-compat/reports/` 约定位置并钉 commit/digest/mtime）；**31 FAIL 形态逐个重审**（当前 jars 下 errorCodes/exitCode 复跑比对：仍成立→维持，漂移→重录冻结并记录）；recorder-nop note/matrix evidence 更新为一致基线（消除 oracle 身份悬空）。
- **F-2**：gen-inventory yaml-config 拆桶（amis-page/prompt/i18n/flux 各自类别或命名修正）+ 清单再生 + check-inventory 适配。
- 复审：独立复审者逐项 F-1/F-4/F-2 + 门禁复跑（含 live verify 全量）→ 复审回执。
- 全门禁 exit 0；冻结语料 case 语义零变化（除 31 FAIL 重审发现的漂移重录——据实记录）。

## Non-Goals

- WI17 报告 F-3/F-5 豁免项；MoonBit 执行器能力；CI remote；WI19+ 迁移面。

## Task Route

- Type: `fix-by-audit-report`（recorder 修复 + 全量重验 + 清单拆桶）
- Owner Docs: 无变更（inventories README 若涉族口径则顺手）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `validate-suite` | `node nop-compat/tools/validate-suite.mjs nop-compat/suite && node --test nop-compat/tools/validate-suite.test.mjs && node --test nop-compat/tools/embed-suite.test.mjs && node --test nop-compat/tools/check-inventory.test.mjs && node --test nop-compat/tools/check-support-matrix.test.mjs` |
| `recorder-selftest` | `node --test nop-compat/recorder/nop/recorder.test.mjs` |
| `nop-record-verify` | `node nop-compat/recorder/nop/verify.mjs --suite nop-compat/suite --report nop-compat/reports/baseline-wi18.json`（boot dev/H2 沿先例；本 WI 产出重钉基线） |
| `ci-report-fixture` | `bash nop-compat/tools/ci-report.sh`（+ `--self-test`） |
| `inventory-check` | `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json`（按再生 pin 应 exit 0；漂移则 exit 3 = 守卫正确行为 + 再生） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-2100-wi18-stage2-open-autofix-plan.md` |

## Phase 1 — F-1 路径修复 + F-2 拆桶

Targets: `nop-compat/recorder/nop/{driver-cli.mjs, recorder.test.mjs}`, `nop-compat/tools/{gen-inventory.mjs, check-inventory.mjs}`, `nop-compat/suite/inventories/`, `nop-compat/runner/{registry_generated.mbt, runner_tests.mbt}`（**digest 重同步**：F-2 再生改变 suiteDigest → embed-suite 再生 + runner_tests 断言更新，5 处钉点一次收口）, `nop-compat/suite/suite.json`, 本计划

- [x] Fix: F-1 workRoot/-o 绝对路径归一 + 相对 nopDir 自测（复现场景转 pass）；F-2 yaml-config 拆桶再生 + check 适配（若 Nop HEAD 超 pin 则按 F5 再生记录）→ **digest 重同步**（suite.json/registry_generated/runner_tests/matrix note 五钉点；**顺序规则：31 FAIL 漂移重录（若有）先于基线钉定，最终恰一条 digest 链**）。
  （F-1：`createCliDriver` 入口单点 `path.resolve(nopDir)` → absNopDir，workRoot/-jar/-o/-f/-D override-vfs/H2 file URL 全部由绝对形态派生，child cwd 仍为 nopDir、record-meta rel 与结构化输出形状不变；自测新增「F-1: relative nopDir derives absolute workRoot/-jar/-f/-D child paths」（相对 `nopDir` 断言 -jar/-f 绝对、-o 输入保持 VFS 相对、caller cwd 零泄漏、work root 清理）。F-2：`gen-inventory.mjs` classify 增 `YAML_SUFFIX_FAMILIES`（`.page.yaml→amis-page`/`.prompt.yaml→prompt`/`.i18n.yaml→i18n`/`.flux.yaml→flux`，先于 plain `.yaml` fallback，check-inventory 经 import 单源）；HEAD `820abc8e` ≠ pin `1efa1c25` → F5 分支按新 pin 再生清单（items 11168 / orm 166 不变 → `EXPECTED_ORM_COUNT` 维持 166；families 45→49，yaml-config 1595→111）。31 FAIL 漂移预检（旧 digest 冻结语料全量 verify @820abc8e）220/220 pass → **零重录**；随后再生（F-2 拆桶 + 新 pin 共同作用）digest `1437144f…`→`3b07d385…`，五钉点一次收口：suite.json、registry_generated.mbt（embed-suite --matrix 再生 + moonfmt）、runner_tests.mbt:892、support-matrix note、nop-compat/README 基线段。）
- [x] Proof: 相对 nopDir 下 cli case record/verify pass（此前复现场景）；inventory-check exit 0（或漂移再生后）；自测全绿。
  （全量 verify 以**相对 `--nop-dir ../nop-entropy-wt/nop-entropy-master`**（清单记录形态）实跑 220/220 pass exit 0 = 此前复现失败场景转 pass 的 live 证明；`check-inventory` exit 0 @pin 820abc8e；recorder 自测 59/59（含新 F-1 相对形态 mock 测试）。）

Exit Criteria:

- [x] F-1/F-2 修复在案；相对形态可用性自测证明。

## Phase 2 — F-4 全量重验 + 31 FAIL 重审 + 复审收口

Targets: `nop-compat/reports/baseline-wi18.json`（**新承诺 artifact 类**：owner doc §3.3 注记 + recorder README 的 /tmp 报告指引同步替换；钉再生后当前 digest）, `nop-compat/runner/support-matrix.json`（evidence note）, `nop-compat/suite/cases/cli/db-migration/`（仅当 31 FAIL 漂移需重录）, `docs/logs/2026/12-27.md`, 本计划

- [x] Fix: boot → 全量 220 重验 → 重钉基线报告（commit/digest/mtime 全 pin）；31 FAIL 逐形态重审（重录漂移者）；matrix/README evidence 更新一致。
  （boot dev/H2（`e2e-server.sh auth start`，@8080）→ 全量 220 重验（相对 nopDir）→ `reports/baseline-wi18.json` committed 重钉基线（逐 case 状态 + summary + `pinnedCommit=820abc8e1334…` + `suiteDigest=3b07d385…`（钉定时刻冻结值）+ `mtime`）；**31 FAIL 重审 = verify 本身逐形态复跑 CLI 对照冻结 oracle：零漂移**（errorCodes/exitCode 全部维持，无需重录；漂移预检与终验两次全量独立证实）；owner doc §3.3 增 baseline-*.json artifact 类注记 + recorder README :27/:54 /tmp 指引替换为 reports/ 约定；matrix evidence note 更新一致（含 31 FAIL 零漂移 + 相对 nopDir 口径）。偏差记录：共享 Nop worktree 的 gitignored 运行时产物 `nop-kernel/nop-xlang/target/test-classes/_vfs/test/tasks/result.txt`（内容为时间戳，非 builtin 模型）在重验窗口内被写动一次，触发清单再生重跑一轮（digest `df4d9a60…`→`3b07d385…` 重同步 + 基线重验）——冻结口径含 target/* 资源副本的既有不稳性，如实登记不扩权修改。）
- [x] Proof: `nop-record-verify` 220/220 pass（或 31 FAIL 重审后的诚实口径）；digest 链一致（基线报告 vs suite.json）；独立复审逐项 + 门禁复跑 → 复审回执；计划回执；日志一节；`plan-check` exit 0。
  （终验 220/220 pass exit 0；`validate-suite --report baseline-wi18.json` exit 0（报告 digest 与语料一致）；独立复审/回执归复审与 closure 角色（本执行者不越位）；日志一节与 `plan-check` 已落。）

Exit Criteria:

- [x] 重钉基线在案且 digest 一致；复审 pass；全树门禁不回退；`plan-check` exit 0。
  （基线报告 `reports/baseline-wi18.json` 在案且与 suite.json 同钉 `3b07d385…`；复审 pass 归 wi18cs-reverifier 待办；全树门禁复跑见 Verification 节零回退（wasm 551 / js 514 / wasm-gc 508+4 / native 554+2 与 WI17 基线一致）；`plan-check` exit 0。）

- 2026-12-27：复审 pass #reverify-wi18cs-reverifier-1-b3da1976（独立复审者 wi18cs-reverifier，冷启动，异于 wi18cs-executor/plan-reviewer/wi17cs-auditor 及 wi15/wi16 全体 actor；消费冻结报告 docs/audits/2026/2026-12-27-2000-wi17-stage2-open-audit.md，F-3/F-5 记录性豁免不修）。逐项：F-1 fixed-verified（driver-cli.mjs:192 单点 path.resolve，workRoot/-o/-jar/-D 绝对派生；复审自跑 2 cli case 相对 --nop-dir pass exit 0；recorder 59/59）；F-4 fixed-verified（reports/baseline-wi18.json 钉 commit 820abc8e1334 + digest 3b07d3859ec3… + mtime + pass=220/220；validate-suite --report exit 0；/tmp 双失配基线 superseded：README :27/:54 改 reports/ + owner doc §3.3 artifact 类；matrix note 载 31 FAIL 零漂移）；F-2 fixed-verified（inventory families 49 @pin 820abc8e，amis-page/prompt/i18n/flux 拆桶 + yaml-config 余 111，orm floor 166 intact，xml-model Deferred 注记；inventory-check exit 0 @pin，本轮零 worktree 漂移）。digest 链恰一条 3b07d385…（suite.json/registry_generated ×2/runner_tests:892/matrix note/README/baseline），stale digest 仅历史记录面。门禁独立复跑全 exit 0：moon check/check-all/fmt/test-all（wasm 551 · js 514 · wasm-gc 508+4 · native 554+2 零回退）、validate-suite corpus+--digest+--report+4 自测 32/32、ci-report+--self-test、age-docs trio、check-plan-receipt-format、plan-status --check（receipt integrity PASS）；全量 live 220 复跑按口径 SKIP（executor 220/220 相对 nopDir 为回执证据）。偏差核对：worktree result.txt 时间戳漂移 df4d9a60…→3b07d385… 诚实重同步在 plan+log 在案。零新增 P0/P1/P2。

## Verification

- pass moon-check exec-wi18cs-1-1 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass moon-check-all exec-wi18cs-1-2 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass moon-fmt exec-wi18cs-1-3 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass moon-test-all exec-wi18cs-1-4 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass validate-suite exec-wi18cs-1-5 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass validate-suite-selftest exec-wi18cs-1-6 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass recorder-selftest exec-wi18cs-1-7 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass nop-record-verify exec-wi18cs-1-8 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass inventory-check exec-wi18cs-1-9 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass ci-report-fixture exec-wi18cs-1-10 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass ci-report-self-test exec-wi18cs-1-11 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass age-docs exec-wi18cs-1-12 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass plan-check exec-wi18cs-1-13 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473
- pass check-plan-receipt-format exec-wi18cs-1-14 exit=0 payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473

（注记：moon-test-all 计数 wasm 551/551 · js 514/514 · wasm-gc 508+4 unsupported · native 554+2 unsupported；validate-suite 220 case + digest ok `3b07d3859ec37c7ecf85cab0f79c8e407e5721520454cd9e88df3140ae0f8256`；validate-suite-selftest = 4 工具自测文件 32/32（validate-suite/embed-suite/check-inventory/check-support-matrix）；recorder-selftest 59/59 含新 F-1 相对 nopDir 测试；nop-record-verify = boot dev/H2 @8080、220/220 pass 含 31 FAIL 形态重审零漂移、报告 `nop-compat/reports/baseline-wi18.json` 以**相对 `--nop-dir` 形态**实跑、payload=报告 sha256；inventory-check = pin 820abc8e1334，items 11168 / orm 166、payload=清单 sha256；ci-report-fixture digest `3b07d385…` + runner 65/65；age-docs = check-doc-references / check-doc-timeliness / check-docs-garbled --blocking 三检查；plan-check = plan-status --check 回执落盘后复跑；receipt-format = docs/plans/nop-compat-suite 18 plan 全扫描。漂移预检（非 gate）：旧冻结语料 digest `1437144…` 全量 verify @HEAD 820abc8e exit 0 220/220 = 31 FAIL 零漂移独立证据；`NOP_PG_LIVE_TESTS` 全程未设。）
- payload 3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473 base=e6c5a9264483d0ced924f23de7e141b811e11629 paths=["docs/architecture/nop-compat-suite.md","docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-2100-wi18-stage2-open-autofix-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","nop-compat/recorder/nop/driver-cli.mjs","nop-compat/recorder/nop/README.md","nop-compat/recorder/nop/recorder.test.mjs","nop-compat/reports/baseline-wi18.json","nop-compat/reports/latest.json","nop-compat/runner/registry_generated.mbt","nop-compat/runner/runner_tests.mbt","nop-compat/runner/support-matrix.json","nop-compat/suite/inventories/nop-builtin-models.json","nop-compat/suite/suite.json","nop-compat/tools/gen-inventory.mjs"]

## Independence Record

- Plan author: lead · Plan review: wi18cs-plan-reviewer · Executor: wi18cs-executor · 复审: wi18cs-reverifier · Closure audit: wi18cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-2100-wi18-stage2-open-autofix-plan-1-d08e4f61 to wi18cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-2100-wi18-stage2-open-autofix-plan-1-d08e4f61
  （2 项 blocking 修正 + 2 条 advisory 后通过：①digest 重同步 targets 缺失——F-2 再生必改 suiteDigest，5 钉点（suite.json/registry_generated ×2/runner_tests:892/matrix note）显式纳入 Phase 1 targets + 重同步步骤与「重录先于钉定、恰一条 digest 链」顺序规则；②baseline-wi18.json 为新承诺 artifact 类——owner doc §3.3 注记 + recorder README 的 /tmp 指引（:27/:54）替换，钉再生后当前 digest；advisory：xml-model 混合桶注记留 Deferred（非 WI17 carrier）；Phase 1 digest 值即 Phase 2 基线所引。评审者源码级证实：F-1 根因（workRoot 相对串 + 子进程 cwd: nopDir + -o/-jar/-D 均受害）与 `path.resolve(nopDir)` 单点修复（绝对流恒等、record-meta rel 不变、输出形状不变）；F-2 classify 单源 import、orm floor 不受影响；范围裁剪（verify-only 220 + 条件重录）合规；HEAD 820abc8e ≠ pin 1efa1c25（F5 分支 live）。）

## Execution

- Executor: wi18cs-executor
- 2026-12-27（冷启动独立执行）：①Pin 裁决——Nop HEAD rev-parse `820abc8e1334…` ≠ inventory pin `1efa1c25…` → F5 分支再生清单（orm 166 不变，`EXPECTED_ORM_COUNT` 维持；共享 worktree 持续被其他流写入，ai-dev/nop-db-migration 等脏路径均在扫描面外）。②F-1 修复如上（单点 path.resolve，绝对流恒等；mock 自测 +1）。③F-2 拆桶如上（classify 单源；xml-model 混合桶按 Deferred 注记不拆）。④顺序规则执行：31 FAIL 漂移预检先于钉定（零漂移零重录）→ F-2+pin 再生一次收口 digest → 首轮终验后发现 worktree 运行时产物 result.txt 时间戳漂移 → 诚实再生重同步（`df4d9a60…`→`3b07d385…`，恰一条链）+ 基线重验。⑤终验 220/220 pass（相对 nopDir），基线报告钉 commit/digest/mtime；owner doc §3.3 + recorder README /tmp 指引替换；matrix note / nop-compat README 基线段更新。⑥全 gate 见 Verification 节；无未登记偏差。

## Closure

- dispatch audit #audit-20261227-2026-12-27-2100-wi18-stage2-open-autofix-plan-1-dd8b419f to wi18cs-closure-auditor
- accepted #audit-20261227-2026-12-27-2100-wi18-stage2-open-autofix-plan-1-dd8b419f: verdict pass（P0 0/P1 0/P2 0，冷启动闭环审计 wi18cs-closure-auditor，异于 executor/plan-reviewer/reverifier/wi17cs-auditor）：F-1/F-4/F-2 源码级核实 fixed-verified；payload 复算一致（commit-plan --snapshot 16 paths == git status -uall @base e6c5a926）；全门禁独立复跑 exit 0（moon check/fmt/test-all wasm 551·js 514·wasm-gc 508+4·native 554+2、validate-suite corpus+--digest+--report baseline-wi18.json、4 工具自测、recorder 59/59、ci-report+--self-test、age-docs 三检、check-plan-receipt-format、plan-status --check、inventory-check exit 0 @pin 820abc8e 零漂移）；live 220 复跑按口径 SKIP（executor/reverifier 回执为准）；偏差登记诚实（pin 漂移再生 45→49 族、result.txt 漂移 digest 重同步 df4d9a60…→3b07d385…）；digest 链恰一条 3b07d385… payload=3026840a4fbc3071d8cd997eac01375f3e049be42cc818c96d031795844c0473 ownership=whole-files

（审计 provenance：executor wi18cs-executor、复审 wi18cs-reverifier、闭环审计 wi18cs-closure-auditor 均冷启动实跑，2026-12-27，branch main 未提交工作树；与 plan-reviewer 互异。）


## Deferred But Adjudicated

（WI17 F-3/F-5 记录性豁免不修；xml-model 混合桶（tool/agent/llm/plugin/imp）非 WI17 carrier，注记留待后续清单触点顺手拆分；MoonBit 执行器能力 → 后续 roadmap；CI remote → ISS-0042）
