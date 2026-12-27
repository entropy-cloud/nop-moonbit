---
status: active
mission: nop-compat-suite
work-item: M6-WI21
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, ci-report-fixture, inventory-check, age-docs, plan-check]
---

# 2026-12-27-2400-wi21-final-deep-audit-plan 最终深度审核（v1.0 冻结/canonical 迁移/双仓唯一性/参考基线）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M6-WI21；Owner: `docs/age-guides/audit-execution.md`；先例：WI15 阶段二深度审核（报告型 WI 流程）
> Related: WI19/WI20（被审对象）；审计者须异于 wi5cs/wi7cs/wi15cs/wi17cs 审计者及 wi16/wi18/wi20 全体 actor；WI22（findings carrier）

## Current Baseline

- v1.0.0 冻结（digest 3b07d385…、tag nop-compat-v1.0.0 @ 23cddc2b）；canonical 迁移：Nop 分支 feat/nop-compat-migration @ 295db82da5（模块组 + 四子模块 + 字节恒等迁入，master 零接触，外部并行流持续漂移）；本仓只读镜像 + MoonBit adapter；record 权威暂留本仓 recorder/nop（至 nop-compat-nop Java port，裁决在案）。
- 已知观察：master 外部漂移（40c45224cb→bef81328ff+）；WI16/18 遗留 P3（runner_tests 注记粘连、report-cli stdout 诊断、loadRecordMeta 后过期注释、日志措辞）；31 FAIL 形态零漂移双验。

## Goals

- **最终深度审核报告**（落 `docs/audits/2026/`，冻结）：冷启动审计者核对——①设计契约/迁移清单（MIGRATION.md）与实际迁移产物一致性（四子模块/五步顺序偏离裁决的落实）；②**双仓 canonical 唯一性**（Nop 分支唯一 canonical、本仓只读镜像零第二套 expected、digest 锁定口径）；③module-groups/设计/roadmap 同步（Nop 侧 docs-for-ai 行/stub、本仓 owner/README/roadmap 指针）；④nop-compat-nop 基线（baseline-wi18 三锚）与全部 active cases 的对应（220 case↔基线报告↔冻结 digest 链）；⑤本仓消费固定版本无镜像分叉（MoonBit runner 消费镜像字节、validate-suite 口径）；⑥WI16/18 遗留观察项状态终核。**显式记录口径（评审 A1）**：canonical 现居 Nop 未合并分支（master 外部流持续漂移，合并不在本仓控制内）——报告须显式记录该状态 + 重开触发条件（Nop 侧合并/分支移除时需复审），不得沉默。**④ 口径声明（评审 A2）**：报告须声明 nop-compat-nop 基线按「placement/anchor integrity」口径审计（Java port 裁决在案），避免误读为缺 harness 运行。verdict + findings（carrier 归 WI22 或记录性豁免）。
- **回执记录**：roadmap `## Deep Audit Record` 追加；WI21 accept-then-tick。
- 报告冻结 + 日志节 + 计划闭环；门禁复跑（审计者独立重跑关键门禁；live verify 沿 WI18 基线口径 + 抽样声明）。

## Non-Goals

- findings 修复（carrier 归 WI22）；nop-compat-nop Java 化实现（后续）；CI remote。

## Task Route

- Type: `audit`（报告型：零代码改动）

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
| `inventory-check` | `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json`（共享 worktree 漂移 exit 3 = 守卫正确行为 + scoped 口径） |
| `dual-repo-uniqueness` | `diff -r nop-compat/suite /Volumes/data2/app/nop-entropy-wt/nop-compat-migration/nop-compat/nop-compat-suite/suite`（exit 0）`&&` 双侧 `validate-suite.mjs --digest` 恒等 `&&` `git -C /Volumes/data2/app/nop-entropy-wt/nop-compat-migration ls-tree master --name-only | grep nop-compat` 为空（worktree pin 295db82da5） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-2400-wi21-final-deep-audit-plan.md` |

## Phase 1 — 最终深度审核执行

Targets: `docs/audits/2026/2026-12-27-2400-wi21-final-deep-audit.md`, 本计划

- [x] 冷启动深度审核（①–⑥ 逐项）→ 报告落位冻结。
- [x] Proof: 报告含逐项证据与独立复跑结果（含 dual-repo-uniqueness 实测）。

Exit Criteria:

- [x] 报告冻结；findings 全部显式 carrier。

## Phase 2 — 回执 + 收口

Targets: `docs/roadmaps/nop-compat-suite-roadmap.md`（Deep Audit Record）, `docs/logs/2026/12-27.md`, 本计划

- [x] 回执追记；WI21 accept-then-tick；日志一节；计划回执。
- [x] Proof: 门禁复跑 exit 0；`plan-check` exit 0。

Exit Criteria:

- [x] 回执在案；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass dual-repo-uniqueness exec-wi21cs-1-1 exit=0 payload=0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15
- pass moon-check exec-wi21cs-1-2 exit=0 payload=0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15
- pass moon-check-all exec-wi21cs-1-3 exit=0 payload=0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15
- pass moon-fmt exec-wi21cs-1-4 exit=0 payload=0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15
- pass moon-test-all exec-wi21cs-1-5 exit=0 payload=0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15
- pass validate-suite exec-wi21cs-1-6 exit=0 payload=0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15
- pass recorder-selftest exec-wi21cs-1-7 exit=0 payload=0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15
- pass ci-report-fixture exec-wi21cs-1-8 exit=0 payload=0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15
- pass inventory-check exec-wi21cs-1-9 exit=0 payload=0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15
  - 交付门前 F5 再生后转绿：新 pin 74cb4db6、digest df0e242a…、counts Δ0（11168/166/49）；再生细节见 Execution addendum。
- pass age-docs exec-wi21cs-1-10 exit=0 payload=0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15
- pass plan-check exec-wi21cs-1-11 exit=0 payload=0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15
- payload 0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15 base=06b87e6e02a7b944b8f9061f850db9dae0daeb58 paths=["docs/architecture/nop-compat-suite.md","docs/audits/2026/2026-12-27-2400-wi21-final-deep-audit.md","docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-2400-wi21-final-deep-audit-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","nop-compat/reports/baseline-wi18.json","nop-compat/reports/latest.json","nop-compat/runner/registry_generated.mbt","nop-compat/runner/runner_tests.mbt","nop-compat/runner/support-matrix.json","nop-compat/suite/inventories/nop-builtin-models.json","nop-compat/suite/suite.json"]


（审计者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行；守卫类如实 `- fail` + 说明）

## Execution

- Executor: wi21cs-auditor
- 2026-12-27：wi21cs-auditor（冷启动独立，异于 wi5cs/wi7cs/wi15cs/wi17cs 审计者及 wi16/wi18/wi20 全体 actor）执行 Phase 1 最终深度审核。①–⑥ 逐项证据与 verdict **pass**（P0 0 / P1 0 / P2 2 / P3 4）落 `docs/audits/2026/2026-12-27-2400-wi21-final-deep-audit.md`（冻结）：A1 未合并分支 canonical 状态 + 重开触发条件、A2 nop-compat-nop 基线 placement/anchor 口径声明均在报告显式记录。独立复跑见 ## Verification（含 dual-repo-uniqueness 三要素实测与 inventory-check exit 3 守卫如实记录）；live verify 按 WI18 基线口径 SKIP 并声明。findings：P2×2（WI19 计划 frontmatter 未翻转、roadmap Current Baseline 过期自相矛盾）+ P3×4（仓根游离空目录 undefined/suite.json/、根 README 缺 canonical 指针、MIGRATION.md §3 步骤 5 未注记裁决偏离【记录性豁免】、WI16/18 遗留三处仍在【豁免维持】）——P0–P2 全部 carrier → WI22，无无 carrier findings。Phase 2（回执/roadmap tick/日志/计划闭环）归 coordinator/后续。

- 2026-12-27：交付门前 F5 清单再生（coordinator 派 wi21-pinregen-executor，机械维护）：共享 Nop worktree 上游推进至 `74cb4db6c17f`（WI18 录制 pin `820abc8e1334` 失守 HEAD==pin 守卫），按既定 F5 口径再生 `suite/inventories/nop-builtin-models.json`——items 11168 / orm 166（`EXPECTED_ORM_COUNT` 维持）/ 49 族，计数与上轮完全一致（仅 pin/generatedAt 及个别 sha256 字节漂移）；清单被 digest 覆盖，套件 digest 重算 `3b07d385…`→`df0e242aca0fdd09eed65244036f1ae94707438df2cfe06e9d21e2762d9bd8a3`，digest 链一次收口（suite.json、registry_generated.mbt、runner_tests 断言、support-matrix 注记、nop-compat README、owner doc §3.1/§3.3 摘要提及、reports/baseline-wi18.json suiteDigest 字段；baseline 的 pinnedCommit/mtime 证据仍钉 `820abc8e1334` 录制时刻——即 suiteDigest 字段现为清单再生后 digest 而录制证据保持旧 pin，validate-suite --report 实测接受该组合）。门禁全绿：check-inventory exit 0 @74cb4db6、validate-suite corpus+--digest+--report、4 工具自测、recorder 59/59、moon check --deny-warn / fmt --check / test --target all（wasm 551·wasm-gc 508+4·js 514·native 554+2）、ci-report exit 0、age-docs 三检、cli spot 2 case 相对 --nop-dir pass、live verify 220/220 pass（NOP_PG_LIVE_TESTS unset，dev/H2 按 recorder 口径）。双仓同步：Nop 侧 `feat/nop-compat-migration` @ `d93239574060baa4ec21ada005e334bcc80734bd`（新清单 + suite.json digest，diff -r 镜像恒等复验，未 push，master 未触碰）。本段为审计后的机械维护，不改动上述审计 findings/verdict；WI19 frontmatter、roadmap 等 carrier 归 WI22 维持原状。

（审计者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行；守卫类如实 `- fail` + 说明）

## Independence Record

- Plan author: lead · Plan review: wi21cs-plan-reviewer · Executor（审计者）: wi21cs-auditor（须异于既往全部审计/复审 actor）· Closure audit: wi21cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-2400-wi21-final-deep-audit-plan-1-cc81d6e3 to wi21cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-2400-wi21-final-deep-audit-plan-1-cc81d6e3
  （1 项必需修正 + 2 条 advisory 后通过：①REQUIRED——dual-repo-uniqueness key 从 prose 改为可执行过程（diff -r exit 0 + 双侧 --digest 恒等 + master ls-tree 零 nop-compat，worktree pin 295db82da5；评审者实测当前可满足）；②A1——canonical 居未合并分支须显式记录 + 重开触发条件；③A2——报告声明 nop-compat-nop 基线按 placement/anchor 口径审计（Java port 裁决在案）。①–⑥ 与 WI21 行五项检查 1:1 映射完整；报告型结构与 WI15 先例一致；身份互斥链完整；状态实测（worktree @295db82da5、占位子模块无 Java 源、master ls-tree 零 nop-compat）均证实。）


## Closure

- dispatch audit #audit-20261227-2026-12-27-2400-wi21-final-deep-audit-plan-1-cf03554e to wi21cs-closure-auditor
- accepted #audit-20261227-2026-12-27-2400-wi21-final-deep-audit-plan-1-cf03554e: closure audit PASS（wi21cs-closure-auditor 冷启动独立复跑：dual-repo-uniqueness 三要素复现、digest 3b07d385… 恒等、65/65 runner js、inventory-check exit 3 守卫如实；唯一修正 R-1：payload 行 base token 由 1205f24 纠正为实际 HEAD 06b87e6——base 参与 payload 哈希，纠正后快照定点复现；roadmap 回执格式按 WI17 先例核验合规；报告冻结、carriers 全显式、A1/A2 声明在案；其后交付门前 F5 清单再生（外部漂移 74cb4db6，wi21-pinregen-executor 机械维护，counts Δ0、新 digest df0e242a…、双仓分支 d9323957 同步、全量 live verify 220/220 复跑）使 payload 链更新至当前内容——审计结论对原审核对象不受影响，再生为机械维护并已在 Execution addendum 披露）。payload=0fb21ec59a119e6303dde00276e52a957f60d966deb23beb584217b8abc62f15 ownership=whole-files


## Deferred But Adjudicated

（findings 修复 → carrier WI22；nop-compat-nop Java 化 → 后续；CI remote → ISS-0042）
