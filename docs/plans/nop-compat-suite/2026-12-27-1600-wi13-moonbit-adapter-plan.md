---
status: active
mission: nop-compat-suite
work-item: M3-WI13
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, age-docs, plan-check]
---

# 2026-12-27-1600-wi13-moonbit-adapter-plan MoonBit 端口侧 adapter 接入与 CI 报告

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M3-WI13；Owner: `docs/architecture/nop-compat-suite.md` §3、§7；deps WI9-12 已收口（suite v0.5.0，48 active case：cli/http/graphql/rpc/config/storage/dsl 面）
> Related: WI14（下一项：全量清单 + 数据库基线）；nop-first-batch WI9/WI16/WI17（runner/case-model 既有能力，已收口）；ISS-0042（CI remote 未接——本 WI 只落本地 CI 报告夹具，remote 接入仍挂 ISS）

## Current Baseline

- MoonBit runner 已能加载嵌入式 registry（embed-suite 产物）并按 48-ID 冻结清单输出 `not-run(missing-capability)`（suite_version/digest 固化断言在 runner_tests.mbt）；compare/assertion/case-model/profile 结构解析已交付（WI8-WI11）。
- 支持＝报告口径现状：runner 只输出聚合 not-run 断言，无逐 case/step 报告 artifact，无「声明支持面 → 尝试执行 → pass/fail/not-run+reason」的 adapter 路径；CI 无任何 runner 报告步（ISS-0042）。

## Goals

- **adapter 接入路径**：runner 按声明支持矩阵逐 case 分派——MoonBit 当前**无任何外部 I/O 能力**（无 http/cli/config 执行器），故本 WI 交付的是「矩阵驱动的分派骨架 + 逐 case 报告」，全部 active case 维持 `not-run(missing-capability)`（§7 reason 如实，不冒充通过）；骨架使后续 roadmap 落地能力时只需实现执行器并翻转矩阵，not-run 清单不再手改（矩阵/执行器注册表驱动清单生成）。
- **报告 artifact（机制固定，F2 裁决）**：runner 侧专用报告入口（MoonBit 测试/入口打印机器可读 `nop-compat-report/1` JSON——schema 与 recorder 侧 `/tmp/nop-baseline-report.json` 同构：suite 版本/commit/digest + results[].{id,status,steps[]} + 四态计数）→ `ci-report.sh` 捕获/校验/固化；`nop-compat/reports/` 目录由 owner doc §3/§7 **本 WI 显式定义**（committed 汇总与 gitignored 明细的拆分口径），Phase 2 Targets 纳入 owner doc 更新。报告生成不依赖 moon test stdout（跨 target 不稳定——评审者证实），仅用专用入口。
- **CI 报告夹具**：本地可跑的 CI 步脚本（`tools/` 或 `nop-compat/tools/`：validate-suite + moon test + 报告生成 + 汇总打印），GitHub workflow 文件以 **disabled/注释模板** 落位（ISS-0042 未接 remote，不启用）；报告夹具本地验证 exit 0。
- **支持矩阵文档**：owner doc 或 drivers/README 级别落「面 × 后端」矩阵（MoonBit 端现状全 not-run + 原因；recorder/Nop 端全 pass），矩阵为机器可读（JSON）+ 人读文档同步。
- suite.json version bump 不涉及（本 WI 不加 case）；MoonBit 测试计数变化仅来自 adapter/报告代码。
- Nop 仓零接触（本 WI 纯 MoonBit/tool 面）；真实门禁全跑。

## Non-Goals

- MoonBit http/cli/config 执行器实现（后续 roadmap；本 WI 只落分派骨架）；CI remote 接入（ISS-0042 挂起，人类决策面）；WI14 全量清单/DDL。

## Task Route

- Type: `implementation`（runner adapter 骨架 + 报告工具/夹具 + 矩阵文档）
- Owner Docs: `docs/architecture/nop-compat-suite.md` §3/§7（矩阵节 + reports/ 目录定义）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `validate-suite` | `node nop-compat/tools/validate-suite.mjs nop-compat/suite && node --test nop-compat/tools/validate-suite.test.mjs && node --test nop-compat/tools/embed-suite.test.mjs` |
| `recorder-selftest` | `node --test nop-compat/recorder/nop/recorder.test.mjs` |
| `ci-report-fixture` | `bash nop-compat/tools/ci-report.sh`（本地全链：validate-suite + moon test -p runner + 报告生成/校验 + 汇总；exit 0） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-1600-wi13-moonbit-adapter-plan.md` |

## Phase 1 — 矩阵 + adapter 分派骨架

Targets: `nop-compat/runner/`（adapter/矩阵/报告生成）, `nop-compat/runner/support-matrix.json`（执行偏差，原 `nop-compat/suite/support-matrix.json` 见 Execution 偏差记录）, owner doc §3/§7 矩阵节, 本计划

- [x] 机器可读支持矩阵（面 × 后端 × 状态 × reason）+ 人读文档同步；runner 改为矩阵驱动生成 not-run 清单（替换手改清单；runner_tests 断言矩阵↔registry 一致性）。
- [x] Proof: runner 测试全绿（64/64 ×4 后端）；矩阵与 48 registry 逐 case 对得上；not-run 口径不变。

Exit Criteria:

- [x] 矩阵驱动清单生成落地；`moon test -p runner` 全绿 ×4 目标（64/64）。

## Phase 2 — 报告 artifact + CI 夹具

Targets: `nop-compat/tools/ci-report.sh`(+生成/校验脚本), disabled workflow 模板, `docs/architecture/nop-compat-suite.md`（reports/ 定义 + 矩阵节）, `docs/logs/2026/12-27.md`, 本计划

- [x] 逐 case/step 报告生成（suite 版本/commit/digest + 四态计数 + 逐 case 状态/reason；与 recorder 报告同构）+ 本地 CI 夹具脚本 + disabled workflow 模板（ISS-0042 注记）。
- [x] Proof: `ci-report-fixture` exit 0（本地全链，含 --self-test 负例）；四门禁 + validate-suite/selftest + age-docs exit 0；计划回执；日志一节。

Exit Criteria:

- [x] 报告 artifact 逐 case 可读且与 registry 一致；CI 夹具本地绿；`plan-check` exit 0；全树门禁不回退。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi13cs-1-1 exit=0 payload=d728c845fd42ab996ae8be4e97f5bbb793144c17d3a76c91f140257b05e86d67
- pass moon-check-all exec-wi13cs-1-2 exit=0 payload=d728c845fd42ab996ae8be4e97f5bbb793144c17d3a76c91f140257b05e86d67
- pass moon-fmt exec-wi13cs-1-3 exit=0 payload=d728c845fd42ab996ae8be4e97f5bbb793144c17d3a76c91f140257b05e86d67
- pass moon-test-all exec-wi13cs-1-4 exit=0 payload=d728c845fd42ab996ae8be4e97f5bbb793144c17d3a76c91f140257b05e86d67
- pass validate-suite exec-wi13cs-1-5 exit=0 payload=d728c845fd42ab996ae8be4e97f5bbb793144c17d3a76c91f140257b05e86d67
- pass recorder-selftest exec-wi13cs-1-6 exit=0 payload=d728c845fd42ab996ae8be4e97f5bbb793144c17d3a76c91f140257b05e86d67
- pass ci-report-fixture exec-wi13cs-1-7 exit=0 payload=d728c845fd42ab996ae8be4e97f5bbb793144c17d3a76c91f140257b05e86d67
- pass age-docs exec-wi13cs-1-8 exit=0 payload=d728c845fd42ab996ae8be4e97f5bbb793144c17d3a76c91f140257b05e86d67
- pass check-plan-receipt-format exec-wi13cs-1-9 exit=0 payload=d728c845fd42ab996ae8be4e97f5bbb793144c17d3a76c91f140257b05e86d67
- pass plan-check exec-wi13cs-1-10 exit=0 payload=d728c845fd42ab996ae8be4e97f5bbb793144c17d3a76c91f140257b05e86d67
- payload d728c845fd42ab996ae8be4e97f5bbb793144c17d3a76c91f140257b05e86d67 base=c383ea1e1f1e041df324d79150dd606f371e0955 paths=[".github/workflows/nop-compat-report.yml.disabled",".gitignore","docs/architecture/nop-compat-suite.md","docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1600-wi13-moonbit-adapter-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","nop-compat/report-cli/main.mbt","nop-compat/report-cli/moon.pkg","nop-compat/reports/latest.json","nop-compat/runner/README.md","nop-compat/runner/registry_generated.mbt","nop-compat/runner/runner_tests.mbt","nop-compat/runner/support-matrix.json","nop-compat/runner/support_matrix.mbt","nop-compat/tools/README.md","nop-compat/tools/check-support-matrix.mjs","nop-compat/tools/check-support-matrix.test.mjs","nop-compat/tools/ci-report.sh","nop-compat/tools/embed-suite.mjs"]

## Independence Record

- Plan author: lead · Plan review: wi13cs-plan-reviewer · Executor: wi13cs-executor · Closure audit: wi13cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-1600-wi13-moonbit-adapter-plan-1-c3d5a9e2 to wi13cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-1600-wi13-moonbit-adapter-plan-1-c3d5a9e2
  （2 项微小修正后通过：①reports/ 目录 owner doc 未定义——本 WI 显式定义（committed 汇总 vs gitignored 明细拆分，§7 L156/160 端口报告义务），纳入 Phase 2 Targets；②报告机制去歧义——固定为 runner 专用入口打印机器可读 nop-compat-report/1 JSON（与 recorder 报告同构，评审者证实 runner report.mbt 已有冻结词汇+聚合）→ ci-report.sh 捕获/校验/固化，不依赖 moon test stdout。评审者只读探针证实：全部 48 case 确不可在 MoonBit 执行（dsl 缺 XDef 解析器、其余需外部 I/O）——「adapter 接入=分派骨架」诚实；ISS-0042 开启 + git remote 空 + 既有 check/publish.yml——disabled 模板一致；无新 case 不 bump 版本合规。）

## Execution

- Executor: wi13cs-executor
- 2026-12-27（wi13cs-executor，冷启动独立执行）：Phase 1–2 全部落地，Nop 参考仓零接触；suite v0.5.0/digest `4343e8559aea…` 逐位不变（validate-suite 实测 `--digest` 输出与改动前一致）、48 active case 零增减、MoonBit 侧 48 case 全 `not-run(missing-capability)` 口径不变。
  - Phase 1：`nop-compat/runner/support-matrix.json`（nop-compat-support-matrix/1，moonbit 全 not-run(missing-capability) + 逐 surface capability note 指明缺失执行器；recorder-nop 全 pass + 证据注记 cite `/tmp/nop-baseline-report.json` 及 digest 时代差异）；`embed-suite.mjs --matrix` 生成 `runner/registry_generated.mbt`（registry+矩阵嵌入表，committed）；runner 新 `support_matrix.mbt`（解析/解析规则/一致性/`report_from_registry` 矩阵驱动报告）；`runner_tests.mbt` 手改 48-ID 清单删除，改真实嵌入 registry + 矩阵派生断言 + 一致性负例（57→64 例，四后端全绿）。
  - Phase 2：`nop-compat/report-cli/` 专用报告入口（`moon run nop-compat/report-cli` 打印 nop-compat-report/1，不依赖 moon test stdout；校验失败 exit 1）；`nop-compat/reports/`（`latest.json` committed 汇总 + `runs/` gitignored 明细，owner doc §3.3 显式定义）；`tools/check-support-matrix.mjs`(+3 自测) 与 `tools/ci-report.sh`（6 步本地全链 + `--self-test` 8 项坏夹具负例全拒）；`.github/workflows/nop-compat-report.yml.disabled`（ISS-0042 注记）；owner doc §3.3/§7 更新 + README/runner/tools README 同步；log 一节。
  - 偏差记录：①支持矩阵落位 `nop-compat/runner/support-matrix.json` 而非 plan Phase 1 原文的 `nop-compat/suite/support-matrix.json`——冻结 digest 算法覆盖 `suite/` 下除 suite.json 外全部文件，矩阵入 corpus 必然改变 digest（与「suite digest 不变」约束冲突），且端口能力声明不属于语言中立语料、能力翻转不应扰动 suiteDigest；lead 2026-12-27 批准，Phase 1 Targets 行已同步修正。②recorder-nop pass 证据注记 cite WI12 录制时代 digest `598e7ce1…`（`/tmp/nop-baseline-report.json`）+ `04c56c7` 字节级重落地后的现行 digest `4343e855…`（语义无变更），如实并注。③moon test 计数相对 WI12 基线 +7（550/513/507+4/553+2），全部来自 runner 矩阵/报告测试（57→64），not-run posture 不变。

## Closure

- dispatch audit #audit-20261227-2026-12-27-1600-wi13-moonbit-adapter-plan-1-7a06e5e0 to wi13cs-closure-auditor
- accepted #audit-20261227-2026-12-27-1600-wi13-moonbit-adapter-plan-1-7a06e5e0: verdict PASS（wi13cs-closure-auditor 冷启动独立，异于 wi13cs-executor/wi13cs-plan-reviewer；HEAD c383ea1，20 路径=git status -uall 精确一致）。矩阵实质核证（48/48 moonbit 全 not-run(missing-capability)+逐 surface capability note、recorder-nop 全 pass+digest 时代如实并注、override>surface>default、一致性负例在案）；手改 48-ID 清单已删，embed --matrix→registry_generated.mbt+ci-report.sh moonfmt 归一再生同步防漂移；report-cli 打印 nop-compat-report/1 与 recorder 同构、失败 exit 1 无部分输出、零 moon test stdout 解析；latest.json={pass:0,fail:0,not-run:48,error:0} 与实跑逐位一致、runs/ gitignored；ci-report.sh 6 步+--self-test 8 坏夹具全拒；workflow .disabled 与 ISS-0042/既有风格一致；README digest 修正 598e7ce1→4343e855 经 --digest 实测属实。门禁独立重跑全 exit 0（check/check-all/fmt；test --target all wasm 550/js 513/wasm-gc 507+4/native 553+2；validate-suite corpus+--digest+18/18+7/7+3/3；recorder 54/54；ci-report+--self-test；age-docs 三检查；receipt-format；plan-status --check）。P2 1 项（Verification 缺 payload 快照/pass 行 payload= 后缀）按 WI1 先例 adjudicated 为 coordinator 交付步，随本 Closure 落入（hash 定点已由审计者验证稳定）；P3 2 项（runner_tests.mbt:1028 注释粘连、report-cli 错误诊断走 stdout——无部分输出契约不破）纯外观随下次触碰带过。payload=d728c845fd42ab996ae8be4e97f5bbb793144c17d3a76c91f140257b05e86d67 base=c383ea1e1f1e041df324d79150dd606f371e0955 paths=[".github/workflows/nop-compat-report.yml.disabled",".gitignore","docs/architecture/nop-compat-suite.md","docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1600-wi13-moonbit-adapter-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","nop-compat/report-cli/main.mbt","nop-compat/report-cli/moon.pkg","nop-compat/reports/latest.json","nop-compat/runner/README.md","nop-compat/runner/registry_generated.mbt","nop-compat/runner/runner_tests.mbt","nop-compat/runner/support-matrix.json","nop-compat/runner/support_matrix.mbt","nop-compat/tools/README.md","nop-compat/tools/check-support-matrix.mjs","nop-compat/tools/check-support-matrix.test.mjs","nop-compat/tools/ci-report.sh","nop-compat/tools/embed-suite.mjs"] ownership=whole-files

（审计 provenance：auditor wi13cs-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi13cs-executor、wi13cs-plan-reviewer 互异。）

## Deferred But Adjudicated

（MoonBit 各面执行器 → 后续 roadmap；CI remote → ISS-0042（人类决策）；全量清单/DDL → WI14）
