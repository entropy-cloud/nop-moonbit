---
status: active
mission: nop-first-batch
work-item: M6-WI19
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-publish-dry, age-docs, plan-check]
---

# 2026-12-27-0230-wi19-release-readiness-review-plan 跨模块一致性与发布就绪复核

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M6-WI19；Owner: `docs/architecture/nop-moonbit-module-map.md` §7、`docs/architecture/nop-moonbit-naming-and-packaging.md` §7（发布门禁）；承接 carrier：WI10 深审 F-1（nop-core 逐 module 验证须包级 `-p` 口径）、WI12 开放审 G-2（dry-run 前 `moon work sync` + pin 一致性核对）、G-4（四后端基线计数钉死）、WI18 闭环审计 P3×2（naming doc pub-impl 惯例注记；module map §2 注「示例调用处转为 PgAdapterError」措辞校正）
> Related: WI18（已交付，切换后现状）；WI20（独立深度审核，下一项）

## Current Baseline

- 10 个发布 module 全部就位（`modules/nop-{core,eql,delta,state-machine,mqtt-codec,graphql-schema,xlang,timeseries-query,graphql-exec,postgres}`），示例/原型已切换发布面（WI18）；全树门禁 wasm 486 / js 449 / wasm-gc 443+4 / native 489+2；live gate-off 计数 12。
- 后端矩阵口径（module map §2）：core/eql/delta/state-machine/mqtt-codec/graphql-schema/xlang/timeseries-query 四后端；graphql-exec/postgres `supported_targets = "native+wasm"`（该键可落 `src/moon.pkg`；naming §4.4 亦示 moon.mod 字面貌——核对时两面都查）。
- 遗留口径项（本 plan 必须钉死）：F-1 逐 module 验证命令形态（包级 `-p entropy-cloud/nop-core/value|error`，module 前缀 `-p entropy-cloud/nop-core` 因包 id 不含 `src/` 退化为全 workspace 选择）；G-2 dry-run 前置 `moon work sync`；G-4 基线计数以本 plan 实跑为准钉死记录。
- WI18 闭环审计注记两项文档校正未落：①`docs/architecture/nop-moonbit-naming-and-packaging.md` 缺「非 pub trait impl 包外不可见、消费者需 pub impl」惯例一行；②module map §2 注「示例调用处转为 PgAdapterError」与只读 suberror 不可外部 raise 的现实不符。
- `docs/architecture/system-baseline.md` 为 workspace/构建基线 owner（WI18 曾引用）；naming §8 有「本仓库现状」节（WI13 曾修复滞后）。

## Goals

- 产出《发布就绪复核记录》（`docs/analysis/2026-12-27-nop-first-batch-release-readiness.md`）：
  - 逐 module（10 个）`moon work sync` 后 `moon publish --dry-run` 实跑结果（exit code、逐 module 表）。**预期口径**：本机无 `~/.moon/credentials.json`，dry-run 预期逐 module 失败（`Registry login is required; run moon login`，exit 255，naming §4.5 CI 认证节与 WI12 探针实证）——如实记录 10 个 exit code，把「本机无凭据、真 dry-run 由凭据化 CI（tag 触发 publish.yml）承载」登记为遗留项（受保护区动作，需人工批准凭据，不在本 plan 内解决）；不得为凑 exit 0 触发任何登录/凭据动作。
  - 逐 module 包级 `-p` 四后端测试计数表（沿 F-1 口径；graphql-exec/postgres 仅 native+wasm）。
  - pin 一致性核对：各 `moon.mod` import 版本 vs root `moon.mod` vs `moon work sync` 输出。
  - 后端矩阵与 §2 声明逐项核对；测试可迁移性口径复核（§7 基线表 vs WI18 切换后现状）。
  - 遗留项登记：dry-run 或核对中发现的任何红项按 carrier 规则落位（新红项立 issue/修复，不静默）。
- 文档校正落地：naming doc 增 pub-impl 惯例注记一行（§4/§6 合适小节，current-tense）；module map §2 注 PgAdapterError 措辞改为「示例调用点保留示例自有错误类型（`PgAdapterError` 为只读 suberror、外部不可 raise）」口径。
- WI12 G-4 四后端基线计数在本记录中钉死（复核后实际值），供后续门禁对照。

## Non-Goals

- 不修代码行为（除非 dry-run/核对暴露的新红项，按 carrier 最小修复并复跑验证）；不做实际发布（受保护区）；不做 WI20 深度审核。

## Task Route

- Type: `verification-and-doc-sync`（复核记录 + owner 文档校正）
- Owner Docs: module map §7；naming §7/§8
- Protected-Area Evidence: 无受保护区动作；`moon publish --dry-run` 属凭据化门禁（naming §4.5），本 plan 只实跑并记录其无凭据失败口径，不做任何登录/凭据动作

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-publish-dry` | `export PATH="$HOME/.moon/bin:$PATH" && moon work sync && for m in modules/nop-*/; do (cd "$m" && moon publish --dry-run) || exit 1; done` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-27-0230-wi19-release-readiness-review-plan.md` |

## Phase 1 — 逐 module 复核实跑与记录产出

Targets: `docs/analysis/2026-12-27-nop-first-batch-release-readiness.md`

- [x] `moon work sync` + pin 一致性核对（逐 module import vs root moon.mod），结果入记录。
- [x] 逐 module `moon publish --dry-run`（10 个，exit code 表）；逐 module 包级 `-p` 四后端测试计数（F-1 口径）。
- [x] 后端矩阵 §2 声明 vs `supported_targets` 实际逐项核对；§7 可迁移性口径 vs WI18 后现状复核；G-4 基线计数钉死。
- [x] Proof: 10 个 dry-run exit code 全部实跑记录（预期 255/login-required，如实落表）；计数表完整；红项（如有）逐条 carrier 落位。

Exit Criteria:

- [x] 记录文档完整覆盖 10 module × (dry-run, 包级计数, pin, 后端矩阵)；无未登记红项。

## Phase 2 — 文档校正与回执

Targets: `docs/architecture/nop-moonbit-naming-and-packaging.md`（pub-impl 注记）、`docs/architecture/nop-moonbit-module-map.md`（§2 注措辞）、`docs/logs/2026/12-27.md`、本计划

- [x] naming doc 增 pub-impl 惯例注记；module map §2 注措辞校正；naming §8「本仓库现状」节刷新至 10 module/11 member 现状（ISS-0005 同型滞后复发，WI12 G-1 曾修 7 成员版，属于新红项必须同变更内修复，不得只登记不修）。
- [x] 日志一节 + 计划回执（Executor/Verification pass 行；Closure 留独立审计）。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0；全树门禁不回退。

## Verification

- pass moon-check exec-wi19-1-1 exit=0 payload=9688d8e9b0cf3424954f257b5b0bc5b822e45796fb98f994c4ebc5b09c5bd31e
- pass moon-check-all exec-wi19-1-2 exit=0 payload=9688d8e9b0cf3424954f257b5b0bc5b822e45796fb98f994c4ebc5b09c5bd31e
- pass moon-fmt exec-wi19-1-3 exit=0 payload=9688d8e9b0cf3424954f257b5b0bc5b822e45796fb98f994c4ebc5b09c5bd31e
- pass moon-test-all exec-wi19-1-4 exit=0 payload=9688d8e9b0cf3424954f257b5b0bc5b822e45796fb98f994c4ebc5b09c5bd31e
- pass moon-publish-dry exec-wi19-1-5 exit=0 payload=9688d8e9b0cf3424954f257b5b0bc5b822e45796fb98f994c4ebc5b09c5bd31e
- pass age-docs exec-wi19-1-6 exit=0 payload=9688d8e9b0cf3424954f257b5b0bc5b822e45796fb98f994c4ebc5b09c5bd31e
- pass plan-check exec-wi19-1-7 exit=0 payload=9688d8e9b0cf3424954f257b5b0bc5b822e45796fb98f994c4ebc5b09c5bd31e
- payload 9688d8e9b0cf3424954f257b5b0bc5b822e45796fb98f994c4ebc5b09c5bd31e base=d7c7217f215bc74dbd2c7762ea20dfb670b54186 paths=["docs/analysis/2026-12-27-nop-first-batch-release-readiness.md","docs/architecture/nop-moonbit-module-map.md","docs/architecture/nop-moonbit-naming-and-packaging.md","docs/logs/2026/12-27.md","docs/plans/nop-first-batch/2026-12-27-0230-wi19-release-readiness-review-plan.md","docs/roadmaps/nop-first-batch-roadmap.md"]

注（非回执行）：moon-check 实跑 114 tasks；moon-test-all 计数 wasm 486 / js 449 / wasm-gc 443+4 unsupported / native 489+2 unsupported；moon-publish-dry 的 gate 是 10 个 dry-run 结果如实落表（本机全部预期 login-required exit 255，见 Phase-1 Proof 口径），composite 本身 exit 0；age-docs = references + timeliness + garbled --blocking 三项各 exit 0。

## Independence Record

- Plan author: lead · Plan review: wi19-plan-reviewer · Executor: wi19-executor · Closure audit: wi19-closure-auditor（互异、冷启动）

## Execution

- Executor: wi19-executor

2026-12-27（`moon 0.1.20261207`，`NOP_PG_LIVE_TESTS` 未设）：

- `moon work sync` exit 0（"Workspace manifests are already in sync"）。pin 一致：根 `moon.mod` 5 个成员 import `@0.1.0` 与成员版本一致；成员间依赖（eql/xlang/state-machine→core；ts-query→core+eql；postgres→core+eql；graphql-exec→core+graphql-schema）全部 `@0.1.0`；外部 `postgres@0.1.4`/`async@0.22.5` 与根一致；4 个纯算法 module 无 import 块。结果入记录 §pin 一致性。
- 逐 module dry-run 10/10 实跑，全部 exit 255、`Registry login is required; run \`moon login\``（本机 `~/.moon/credentials.json` 不存在），未做任何登录/凭据动作；真 dry-run 由凭据化 tag 触发 CI（publish.yml）承载，登记为遗留项。注意口径：失败在 registry 认证处，不证明打包/元数据就绪。
- 包级计数命令形态：`moon test --target <t> -p entropy-cloud/nop-core/value` 与 `-p entropy-cloud/nop-core/error`（nop-core 无 `src/moon.pkg` 根包，仅两子包）；其余单包 module 用 `-p entropy-cloud/nop-<component>`，实测全部精确选中、无退化。计数（每后端全绿）：core value 10 / error 7、eql 13、delta 8、state-machine 11、mqtt-codec 10、graphql-schema 20、xlang 10、ts-query 9、graphql-exec 7、postgres 14；后两者仅 native+wasm（js/wasm-gc 报 `Selected package(s) do not support target backend`，与声明一致）。四后端各合计 129。
- 后端矩阵：`supported_targets` 仅 `nop-graphql-exec`/`nop-postgres`（落各自 `src/moon.pkg`；全部 `moon.mod` 无该键），其余 8 个四后端实测绿——与 module map §2 声明逐项一致。§7 可迁移性口径 vs WI18 后现状（graphql_schema 示例已删、graphql_exec 3 live、pg_crud 9 live，`async test "` 计数实测）无残留漂移。
- G-4 钉死（`moon test --target all` exit 0 实跑）：wasm 486 / js 449 / wasm-gc 443+4 unsupported（total 447）/ native 489+2 unsupported（total 491），与 WI18 交付一致。
- 记录产出：`docs/analysis/2026-12-27-nop-first-batch-release-readiness.md`（结论摘要 / dry-run 实跑表 / 包级计数表 / pin / 后端矩阵 / 可迁移性 / 遗留项 / G-4 基线）。
- 新红项及 carrier：naming §8「本仓库现状」6 module/7 member 滞后（实际 10/11，ISS-0005 同型复发）——Phase 2 同变更内修复。WI18 审计两项文档校正落地：naming §6 增 pub-impl 惯例注记一行（非 `pub` trait impl 包外不可见）；module map §2 注 PgAdapterError 措辞改为只读 suberror、示例调用点保留 `GqlExecError`/`PgCrudError`。无其他新红项。

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-0230-wi19-release-readiness-review-plan-1-77b1e09a to wi19-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-0230-wi19-release-readiness-review-plan-1-77b1e09a
- 上述共识 pass 为 2 项必需修正落实后达成（修正落实见下一行）。
- 修正落实：①F-1 dry-run 预期口径改为「本机无凭据，逐 module 预期 exit 255/login-required，如实记录并把真 dry-run 登记为凭据化 CI 遗留项」，Proof 不再承诺 exit 0（阻塞项——原口径与 naming §4.5 CI 认证节及 WI12 探针矛盾）；②F-2 naming §8「本仓库现状」滞后（6 module/7 member vs 实际 10/11）纳入 Phase 2 同变更修复（新红项同变更内修复，AGENTS 规则 9）。复核证实：WI19 行覆盖完整、F-1/G-2/G-4 carrier 与审计报告逐条吻合、10 module/11 member 属实、命令形态与 naming §4.5 publish.yml 先例等价（`moon -C` vs `cd` 等义）、docs/analysis 落位符合 doc-organization 路由、基线计数与 WI18 交付记录一致、后端矩阵（仅 graphql-exec/postgres 声明 native+wasm）属实、Non-Goals 适当。

## Closure

- dispatch audit #audit-20261227-2026-12-27-0230-wi19-release-readiness-review-plan-1-4a6d9e11 to wi19-closure-auditor
- accepted #audit-20261227-2026-12-27-0230-wi19-release-readiness-review-plan-1-4a6d9e11: 冷启动独立闭环审计（wi19-closure-auditor，非 author/reviewer/executor）于 base d7c7217 复核通过：8 节记录完整、dry-run（core/postgres exit 255 login-required）与包级计数（eql wasm 13、ts-query native 9、supported_targets 仅两 src/moon.pkg）抽样复跑全部吻合；四项门禁复跑 exit 0（moon test --target all 计数 wasm 486 / js 449 / wasm-gc 443+4 / native 489+2 与 G-4 基线一致）；age-docs 三检查与 plan-status --check exit 0；回执 7 行 exec-wi19-1-1..7 与 payload 6 路径同 git status 逐字一致；无凭据动作（credentials.json 不存在）。三项文档校正（naming §6 pub-impl 注记、naming §8 本仓库现状 10 module/11 member、module map §2 PgAdapterError 只读 suberror 措辞）落地且与实况一致。payload=9688d8e9b0cf3424954f257b5b0bc5b822e45796fb98f994c4ebc5b09c5bd31e，ownership=whole-files。唯一 finding 为 1×P3（记录表注已自释，无需 carrier）。

（审计 provenance：auditor wi19-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 exec-wi19-1、wi19-plan-reviewer 互异。）

## Deferred But Adjudicated

（实际发布/tag/凭据=受保护区，需人工批准；新红项修复如超出文档校正范围则按 carrier 另立记录并在本 plan 注记边界）
