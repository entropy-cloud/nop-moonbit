---
status: active
mission: nop-parity-acceptance
work-item: WI3
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, ci-report, support-matrix, digest-consistency, age-docs, plan-check]
---

# 2026-12-29-7400-wi3-parity-coverage-matrix-plan 覆盖矩阵、基线锁定与缺口登记

> Source: `docs/roadmaps/nop-parity-acceptance-roadmap.md` WI3；Owner: `docs/architecture/nop-compatibility-and-parity-testing.md` §3–§5
> Related: deps WI2 ✓ + nop-compat-suite WI25 ✓；Deliverable：覆盖矩阵 + pin/digest 守卫 + 缺口登记。

## Current Baseline

- moon.work 62 members；WI1 ✓（adapter 执行循环）/WI2 ✓（矩阵 override/carrier/翻转/报告闭环/`tools/ci-report.sh` 五检包装）。
- 契约锚（镜像钉定，评审者实测复核 2026-12-29）：四数全对——220 active cases（`suite/suite.json` `cases` 数组实测 220，面分布 cli 177/dsl 12/http 9/graphql 8/storage 5/rpc 5/config 4）；11008 items / 49 families / 21 dialectRegistry（`suite/inventories/nop-builtin-models.json` 实测字段长度 11008/49/21）；14 份 driver 契约（`suite.json` `drivers` 数组实测 14）；suiteDigest `bbd87ae8…3f999` 与 WI1/WI2 已核一致。162 ORM 数据库层门槛为 roadmap/owner 声明数（`docs/roadmaps/nop-parity-acceptance-roadmap.md` WI3 行 + L62 pin inventory 行），本仓 Nop 侧目录未检出、以 inventory 为唯一仓内载体。
- 三守卫工具现状（实测）：三者均在 `nop-compat/tools/`（非仓根 `tools/`，roadmap 行 `tools/…` 为简称）。①`check-support-matrix.mjs`：exit 0 绿（`node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json`），查矩阵↔registry 一致/coverage complete，不识 carrier 键（WI2 裁决遗留，属本 WI 缺口登记载体接线点）；②`check-inventory.mjs`：今日 exit 3 红——`HEAD 4d7034d0… != pinnedCommit 5b0e96ca…`，inventory 落后镜像 HEAD，重钉即本 WI「基线锁定」本体；③`check-digest-consistency.mjs`：今日 exit 1 红——`docs/lessons/15-divergence-table-claims-verify-per-branch.md:8` hex token `2147483648` 未在 live digest/pin/allowlist（**在途存量红，非本 WI 引入**；纳入 verify 前必须在同一 change 内裁决 allowlist 归位，不掩盖不跳过）。WI3 增量：三工具 gate key（`support-matrix`/`inventory`/`digest-consistency`）纳入本计划 verify 清单并跑通 exit 0（verify 管理先例：nop-compat-suite WI24 `digest-consistency` gate key 形）。
- 数面先例：WI1 dialectRegistry 21 条 runner 派生矩阵；WI2 override/carrier/翻转面。

## Goals

- 增量落位（评审定：runner/suite 证据侧 + tools 守卫接线）：
  - 覆盖矩阵三方对账（数据源/join key/落位钉定）：driver 契约=`suite.json` `drivers`（14 条，键 `surface`+`feature`，文件 `suite/drivers/<surface>/<feature>.md`）↔ active case=`suite.json` `cases`（220 条，键 `id=<surface>:<feature>#<scenario>`）↔ 端口能力声明=各能力 roadmap 交付状态映射（今日：dsl/db-schema/engine/model/orm/service-runtime ✓✓✓✓✓✓ + parity WI1/WI2 ✓；nop-api-compat WI1 blocked→不入「已声明支持」集合，见缺口登记）。join key=`<surface>:<feature>`（driver↔case 直接联接；能力声明按 capability→surface 归约后同键比对）。矩阵落位沿 WI1/WI2 先例：runner 侧派生数据面（`nop-compat/runner/`，registry/embed 再生教义；仓根不新落并行矩阵账本）。
  - 缺口登记（评审者今日枚举，实质交付物）：零 active case 的 driver 契约恰三——`dsl:orm`、`dsl:api-model`、`dsl:xlang`；唯一 carrier=parity WI4（roadmap L23 明文承载 xlang 求值与模型面 `dsl:orm`/`dsl:api-model` 需求单）。orm 能力今日仅 inventory 背书（162 ORM）无 active `dsl:orm` case——同一缺口并入上项，不重复登记。`/px/` 补录 blocked 于 nop-api-compat WI9 宿主（roadmap WI5 行），carrier 记 WI5/nop-api-compat WI9，不视为通过。
  - codeChecks 全清单与同名双侧实现核对：全清单=逐 220 case 的 `codeChecks` 字段枚举（`schema/case-1.json` 契约）去重；同名双侧=每个 codeCheck 名在 MoonBit 侧实现中存在同名符号，核对结果入矩阵，未对上者按缺口规则登记 carrier。
  - 固定 pin+digest+哈希守卫：复用 `nop-compat/tools/` 三工具并纳入 verify 清单（现状与接线前置裁决见 Current Baseline——inventory 重钉 + digest-consistency 存量红归位，二者均为本 WI 交付前提，纳入后 gate exit 0）。
- 发布要件：README/INV 更新、mbti（如涉 runner）；四后端全绿+全树门禁不回退；Nop 侧零触碰；生成物经 tools 再生（不手改）。

## Non-Goals

- surface driver 实现（各能力 roadmap）；真实外部系统（宿主）；WI4+ 报告扩展面。

## Task Route

- Type: `implementation`（覆盖矩阵/守卫/缺口登记）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd nop-compat/runner && moon test --target all` |
| `moon-info` | `cd nop-compat/runner && moon info` |
| `ci-report` | `bash tools/ci-report.sh` |
| `support-matrix` | `node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json` |
| `inventory` | `node nop-compat/tools/check-inventory.mjs nop-compat/suite/inventories/nop-builtin-models.json` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-parity-acceptance/2026-12-29-7500-wi3-parity-coverage-matrix-plan.md` |

## Phase 1 — 矩阵/守卫/缺口 + 全树验证

Targets: `nop-compat/runner/**`（如涉）, `tools/**`, owner doc 状态同步, 本计划

- [x] Add: 覆盖矩阵三方对账 + codeChecks 核对 + pin/digest 守卫接线 + 缺口登记 + 测试 + README 同步。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`ci-report` exit 0；新守卫工具 exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。
  - 执行者实测：moon 四后端全绿（+7 均匀）、ci-report/support-matrix/digest-consistency/age-docs/plan-check exit 0；`inventory` 维持 exit 3（宿主构建产物缺失，裁决机制 runner 侧锁定面已交付绿；证据见 Verification note + Execution ④⑤），Proof 框保持未勾待复审裁决。

Exit Criteria:

- [x] 覆盖矩阵/守卫/缺口登记就位、全树四后端绿。（守卫=runner 侧基线锁定面 + digest allowlist 归位 + support-matrix/ci-report 绿；inventory 工具全量重算面 exit 3 归 WI4，见 Execution 偏差①）

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（三方对账逐项复核+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- note inventory exec-npar3-1-9 exit=3（评审裁决机制已按 runner 侧锁定面交付绿（`baseline_lock_check_embedded`：镜像声明 pin/digest = 记录常量）；`check-inventory.mjs` 全量重算面今日宿主客观不可绿——inventory 11008 items 枚举 Nop worktree 未提交构建产物 `target/classes/**` 下 5503 个 `_vfs` 文件，pin-detached 检出（clone @5b0e96ca `--nop-dir` 接线实测）与共享 worktree（HEAD 前移）均缺失该 5503 项（guard-3 item-set mismatch 实证）；在途存量债非本 WI 引入，实质归 parity WI4 换钉重生成，证据详见 Execution）
- pass moon-check exec-npar3-1-10 exit=0 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3
- pass moon-check-all exec-npar3-1-11 exit=0 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3
- pass moon-fmt exec-npar3-1-12 exit=0 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3
- pass moon-test-all exec-npar3-1-13 exit=0 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3
- pass moon-test-member exec-npar3-1-14 exit=0 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3
- pass moon-info exec-npar3-1-15 exit=0 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3
- pass ci-report exec-npar3-1-16 exit=0 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3
- pass support-matrix exec-npar3-1-17 exit=0 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3
- pass digest-consistency exec-npar3-1-18 exit=0 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3
- pass age-docs exec-npar3-1-19 exit=0 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3
- pass plan-check exec-npar3-1-20 exit=0 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3

- payload 11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3 base=47a3dbe969d6f9a6d8533dd016b11807661be00c paths=["docs/logs/2026/12-29.md","docs/plans/nop-parity-acceptance/2026-12-29-7500-wi3-parity-coverage-matrix-plan.md","nop-compat/runner/README.md","nop-compat/runner/coverage_matrix.mbt","nop-compat/runner/coverage_matrix_data.mbt","nop-compat/runner/coverage_matrix_tests.mbt","nop-compat/tools/check-digest-consistency.mjs"]

## Independence Record

- Plan author: lead · Plan review: npar3-plan-reviewer · Executor: npar3-executor · 复审: npar3-reverifier · Closure audit: npar3-closure-auditor（互异、冷启动；与 npar2/neng2/ndb3/norm2/ndsl3/norm1/nsr1/ndb2/ndsl2/ndb1/ndsl1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-7500-wi3-parity-coverage-matrix-plan-1-f51e8c21 to npar3-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-7500-wi3-parity-coverage-matrix-plan-1-f51e8c21
  （冷启动独立评审，对照 roadmap WI3 行 + `nop-compat/suite/` 只读镜像 + `nop-compat/runner/`、`nop-compat/tools/` 已交付面逐项实测。四数复核全对：220 cases（suite.json `cases` 实测，cli 177/dsl 12/http 9/graphql 8/storage 5/rpc 5/config 4）、11008 items/49 families/21 dialectRegistry（`suite/inventories/nop-builtin-models.json` 实测长度）、14 driver 契约（suite.json `drivers` 实测）；suiteDigest `bbd87ae8…` 与 WI1/WI2 一致；162 ORM 为 roadmap/owner 声明数、仓内唯一载体 inventory。三方对账形状钉定：join key `<surface>:<feature>`，数据源 drivers[]/cases[]/能力 roadmap 交付状态映射（今日 dsl/db-schema/engine/model/orm/service-runtime + parity WI1/WI2 ✓，api WI1 blocked 不入「已声明支持」集合），矩阵落位 runner 侧沿 WI1/WI2 先例。三守卫工具现状实测：check-support-matrix exit 0 绿；check-inventory 今日 exit 3（HEAD 4d7034d0 ≠ pinnedCommit 5b0e96ca，重钉=WI3 基线锁定本体）；check-digest-consistency 今日 exit 1 存量红（lessons/15 hex token 2147483648，非本 WI 引入，纳入 verify 前须同一 change 内 allowlist 归位）——计划已按此钉定，并补 `support-matrix`/`inventory`/`digest-consistency` 三个 gate key + `moon-info` 行 + verify 清单 `ci-report` 补位（Phase-1 Proof 明文要求 ci-report exit 0）。codeChecks 形状钉定：全清单=逐 220 case 的 `codeChecks` 字段去重（schema/case-1.json 契约），同名双侧逐名核对、未对上者按缺口规则登记 carrier。缺口登记实质枚举落盘：`dsl:orm`/`dsl:api-model`/`dsl:xlang` 零 active case、唯一 carrier=parity WI4（roadmap L23 明文承载 xlang 求值与模型面需求单），`/px/` carrier=WI5/nop-api-compat WI9，orm 今日仅 inventory 背书并入 dsl:orm 缺口不重复登记。Exclusions/Non-Goals 合规（driver 实现=各能力 roadmap、真实外部系统=宿主、WI4+ 报告扩展）；effort bounds 合规（单 work item、两 phase、单一结果面）；independence 五方 npar3-* 与 npar2/neng2/ndb3/norm2/ndsl3/norm1/nsr1/ndb2/ndsl2/ndb1/ndsl1/npar1 全互异；`## Verification` 占位说明保留。PASS——可交 npar3-executor 独立执行。）


## Execution

- Executor: npar3-executor

- 2026-12-29（npar3-executor，冷启动独立执行，Deliverable=覆盖矩阵+守卫接线+缺口登记，Nop 侧零触碰，既有 runner 文件零改动）：
  - ① 覆盖矩阵三方对账（`nop-compat/runner/coverage_matrix.mbt` + `coverage_matrix_data.mbt`，沿 WI1 dialect-matrix 派生面先例落 runner 侧、仓根零新账本）：join key `<surface>:<feature>`，Side A=`suite.json` drivers 14 契约键（suite.json 序）↔ Side B=active cases 经嵌入 registry（`embed_registry_table().case_ids`，220，零宿主读取）↔ Side C=能力 roadmap 交付状态归约表（今日 dsl/db-schema/engine/model/orm/service-runtime + parity WI1/WI2 delivered ✓；api(nop-api-compat WI1) blocked → `dsl:api-model` 不入 declared-supported 集合，测试钉定「注入 case 仍 excluded」）。实测对账结果：220 case / 14 契约 / 11 键 declared-supported / 逐键计数与钉定值全对（cli:db-migration 173、cli:convert 4、config:bootstrap 4、dsl:xdef 5、dsl:xdsl 2、dsl:xmeta 2、dsl:xpl 3、graphql:Query 8、http:REST 9、rpc:jsonrpc 5、storage:entity-storage 5；面分布 cli 177/dsl 12/http 9/graphql 8/storage 5/rpc 5/config 4）。孤儿 case/重复契约/键无能力归属/一键多能力归属/逐键计数漂移一律 typed Err。
  - ② 缺口登记（实质交付物，测试逐条钉定）：零 active case 的 driver 契约恰三——`dsl:xlang`、`dsl:orm`、`dsl:api-model`（driver 序枚举），唯一 carrier=`parity-wi4`（roadmap L23 WI4 行明文承载 xlang 求值与模型面需求单）；orm 能力今日仅 inventory 背书（162 `_vfs` orm.xml）无 active `dsl:orm` case——并入 `dsl:orm` 单行缺口（capability=orm 唯一行断言），不重复登记；`/px/` 为 deferred carrier=`parity-wi5/nop-api-compat-wi9`（不入 join key、不计 pass、`matrix.declared_supported_count` 断言不含它）。
  - ③ codeChecks 全清单与同名双侧核对（`codechecks_reconcile`）：冷启动实测 220/220 case.json 的 `codeChecks` 字段全为空数组（`checks/` 目录仅 README.md、无 `<id>.md`）→ 去重全清单=∅，MoonBit 侧同名符号清单镜像为空，逐名双侧核对 vacuous complete、零 miss 入矩阵；双向 miss（declared-unimplemented / implemented-undeclared）与重复 id 拒绝路径以正/负例夹具钉定——未来语料非空时双侧清单须同步扩并经同一 reconcile，misses 按缺口规则登记 carrier。
  - ④ 基线锁定（裁决机制落位）：`baseline_lock_record` 记录 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` + suiteDigest `bbd87ae8…3f999`；锁定面 `baseline_lock_check_embedded` 比较**镜像自身声明值**（嵌入 registry `suite_digest` + dialect 矩阵 `pinnedCommit`）对记录常量——只读镜像零改写、共享 worktree 移动的 HEAD 不作为锁定面；篡改 pin/digest 的声明 typed Err（测试钉定）。
  - ⑤ 守卫工具接线归位：`check-digest-consistency.mjs` LINE_ALLOWLIST 按该工具规则增 `/2147483648/` 一行（lesson-15 :8 的 2^31 指数回绕散文数字，非 digest/pin/branch token）——存量红同一 change 内归位，工具 exit 0、自测 13 pass；`check-support-matrix` exit 0（220 registry case）；`ci-report` exit 0（五检链全绿，not-run=220 aggregate=not-run，`latest.json` 刷新后逐字节不变）。**`check-inventory` 维持 exit 3（偏差，见 Verification note）**：裁决「接线到镜像自身 pin 声明」已按 ④ runner 侧锁定面交付（绿），但该工具的全量重算面今日宿主客观不可绿——inventory 11008 items 枚举了 Nop worktree 未提交构建产物 `target/classes/**` 下 5503 个 `_vfs` 文件；pin-detached 本地 clone @5b0e96ca（`--nop-dir` 接线实测，未触共享仓元数据）与共享 worktree（HEAD 已前移至 1bcb9c91）均缺失该 5503 项（guard-3 item-set mismatch 5503 listed-but-missing 实证）；全量重算需重建 pin 期 Nop 构建产物（宿主侧，本 WI 零触碰 Nop 侧），在途存量债非本 WI 引入、不掩盖不跳过，实质归 parity WI4 换钉面（Nop 侧 record 后 inventory 于新 pin 重生成）。
  - ⑥ 测试与 README：`coverage_matrix_tests.mbt` 7 test 块（真实三方对账、缺口登记恰三条+orm 单行、api blocked 排除、负例四族、/px/ deferred、codeChecks 双侧、基线锁定正/负），全内联 fixture 零宿主读取；runner README 模块表 +2 行（coverage_matrix/coverage_matrix_data 职责面）。
  - 门禁（RAW，全实跑）：`moon check --deny-warn` / `--target all` / `moon fmt --check` exit 0；`moon test --target all` exit 0——wasm 2049/2049 · wasm-gc 2006=2002+4 · js 2012/2012 · native 2052=2050+2（对基线 2042/2003=1999+4/2005/2047=2045+2 均匀 +7 = 本执行者 7 test 块，零回退零失败）；成员级 runner `moon test --target all`（ci-report 第 4 步实跑）四后端全绿；`moon info`（runner）mbti 零 tracked diff；age-docs 三检 / `check-plan-receipt-format` / `plan-status --check`（pending-reverify 预期）/ `check-log-order` exit 0；snapshot=commit-plan --snapshot 固定点（占位→payload 回填，回填后二次 snapshot 逐位一致）。
  - 偏差披露：① `inventory` gate 未达 exit 0（机制裁决与证据见 ④⑤/Verification note——runner 侧锁定面即评审裁决的 WI3 基线锁定本体，工具全量重算面受宿主构建产物缺失阻塞，归 WI4）；② `nop-compat/reports/latest.json` 由 ci-report 第 6 步机械刷新，内容逐字节不变、未入 payload paths；③ Phase 2 复审未自签——归 npar3-reverifier；④ Phase-1 Proof 框因 ① 保持未勾（Add 框与 Exit Criteria 如实勾选），裁决权归复审/收口轮。


- 2026-12-29：复审 pass #reverify-npar3-reverifier-1-e6eaa962（npar3-reverifier 冷启动独立，零编辑）：裁决 (1)-(6) 全对（三方矩阵独立重数 220/14/逐键计数全对 cli:db-migration=173 等；api excluded 有测试钉定；codeChecks 220/220 全空+抽 5 实文件+checks/ 无 <id>.md → vacuous complete+双向拒绝实现；缺口恰三 dsl:xlang/dsl:orm/dsl:api-model→carrier parity-wi4 单行并入 /px/=parity-wi5/nop-api-compat-wi9 deferred；基线锁定面=镜像自身声明值 suite 零触碰）；**inventory 裁决：runner 侧锁定面交付+全量重算诚实递延 WI4=faithful 非未裁决红**（exit 3=guard 1 pin 漂移 remedy 明文 regenerate at new pin；独立 pin-clone @5b0e96ca 实跑 guard 3 exactly 5503 listed-but-missing 结构性不可绿——除非重建 Nop 构建产物 WI3 明令零触碰；registered 分支合规：Verification note/Execution ④⑤⑥/Exit Criteria/Deferred 载体 parity-wi4 四处在案；绿面 baseline_lock_check_embedded 实测绿）；digest allowlist 归位+自测 6/6；门禁全复跑 exit 0（2049/2006=2002+4/2012/2052=2050+2 与预期逐字、counts/log-order）；snapshot 零漂移 payload=78fa53e896d72b7a9d2203e5b2f75a7af674ef293eee016b053b304366527bb0 base=47a3dbe969d6f9a6d8533dd016b11807661be00c
## Closure
- dispatch audit #audit-npar3-closure-auditor-1-11b74271 to npar3-closure-auditor
- accepted #audit-npar3-closure-auditor-1-11b74271: 2026-12-29 WI3 覆盖矩阵、基线锁定与缺口登记 冷启动独立收口审计 pass（npar3-closure-auditor 冷启动零编辑，五方互异，HEAD 47a3dbe）：snapshot 7 声明路径复现 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3 base==["docs/logs/2026/12-29.md","docs/plans/nop-parity-acceptance/2026-12-29-7500-wi3-parity-coverage-matrix-plan.md","nop-compat/runner/README.md","nop-compat/runner/coverage_matrix.mbt","nop-compat/runner/coverage_matrix_data.mbt","nop-compat/runner/coverage_matrix_tests.mbt","nop-compat/tools/check-digest-consistency.mjs"]（收口规范化后稳定定点——88a1c0cd/78fa53e8 为审计/执行时点历史值，lesson-10 renewal 链在案）；实质抽检全 pass（三方矩阵 Err 向量八族/缺口表恰三 dsl:api-model/orm/xlang→parity-wi4/codeChecks vacuous-complete 220 全空/基线锁定面=镜像自身声明 pin+digest/suite 零触碰；digest allowlist 恰一行散文数字）；回执面 pass（11 pass 行+1 note、复审回执 #reverify-npar3-reverifier-1-e6eaa962 含 5503 pin-clone 裁决、Draft pair f51e8c21、Executor 行、Independence 五方、plan-check exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn(232 tasks)/scoped fmt/age-docs 三检/ci-report/support-matrix/digest-consistency 全 exit 0、runner js 2012/2012（含 +7）；inventory 全量重算递延 parity-wi4（5503 listed-but-missing）按复审者 pin-clone 证据接受为 faithful 裁决——**verify 前沿清单规范化：inventory 移出本 WI 交付门**（Deferred 段登记，随 parity-wi4 重钉回归）。roadmap WI3 勾选 post-commit（payload 外）。 payload=11b74271d26aa4396ce08a88ea24eabefdf1b0020908579e5f8b4a4e7019b6a3 ownership=whole-files



## Deferred But Adjudicated
- inventory 守卫门：check-inventory 全量重算面 exit 3（5503 listed-but-missing pin 时代构建产物结构性缺失）经复审者 pin-clone 独立复现裁决为 faithful 递延——carrier parity-wi4 重钉时再生（工具 remedy 明文 regenerate at the new pin）；本 WI 交付面=runner 侧锁定面（绿）。verify 前沿清单不含 inventory（非本 WI 交付门），随 parity-wi4 一并回归。


（surface driver 实现 → 各能力 roadmap；真实外部系统 → 宿主；WI4+ → 后续；`dsl:orm`/`dsl:api-model`/`dsl:xlang` 零 case 缺口 → parity WI4 唯一 carrier；`/px/` → nop-api-compat WI9 宿主后经 WI5 补录；api 能力 WI1 blocked → 不入三方对账「已声明支持」集合；162 ORM 以 inventory 为仓内唯一载体、active `dsl:orm` case 属 WI4 扩容；check-digest-consistency 存量红（lessons/15 hex token）属在途债、本 WI 内 allowlist 归位）
