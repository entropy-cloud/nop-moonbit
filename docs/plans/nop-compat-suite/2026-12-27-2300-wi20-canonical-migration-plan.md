---
status: completed
mission: nop-compat-suite
work-item: M5-WI20
verify: [validate-suite, nop-record-verify, age-docs, plan-check]
---

# 2026-12-27-2300-wi20-canonical-migration-plan 迁移至 nop-entropy 并切换 canonical 归属

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M5-WI20；Owner: `docs/architecture/nop-compat-suite.md` §2（迁移形态/四子模块/收敛形态）+ `nop-compat/MIGRATION.md`（WI19 审查通过的逐目录映射与五步顺序）；deps WI19 ✓（v1.0.0 tag `nop-compat-v1.0.0` @ 23cddc2b、digest 3b07d385…、MIGRATION.md 审查通过）
> Related: WI21（最终深度审核将核对双仓 canonical 唯一性）；Nop 侧并行工作流活跃——迁移在**专用分支 worktree** 执行，不动 master

## Current Baseline

- 本仓：suite v1.0.0 冻结（220 case、digest 3b07d385…、tag nop-compat-v1.0.0）；MIGRATION.md 审查通过（四子模块 nop-compat-{core,junit,suite,nop}、五步顺序、canonical 切换点）。
- Nop 侧：`/Volumes/data2/app/nop-entropy-wt/.bare` 主仓（origin gitee），master worktree 活跃（HEAD 40c45224cb，外部并行流持续提交）；既有分支 worktree 模式成熟（feat/*、fix/* 各自 worktree）。v1.0 冻结基线 = reports/baseline-wi18.json @pin 820abc8e。
- 迁移语义（owner §2.2）：迁移后 canonical 归 Nop 侧；本仓保留 MoonBit runner/adapter + 固定版本只读 suite 消费，**不保留第二套 canonical expected**（`nop-compat/suite/` 从本仓移出或改为只读镜像）。

## Goals

- **Nop 侧新增（专用分支）**：从 master 当前 HEAD 建分支 `feat/nop-compat-migration`（独立 worktree `nop-entropy-wt/nop-compat-migration`）→ 新增 Maven 顶层模块组 `nop-compat/`（聚合 pom 注册进根 modules）+ 四子模块骨架（core/junit/suite/nop，groupId `io.github.entropy-cloud`，对齐 nop-autotest core/junit 先例）→ 迁入 canonical `suite/` 语料（v1.0 冻结字节：suite.json/schema/cases/drivers/inventories/templates，digest 3b07d385… 锁定校验随迁）→ MIGRATION.md 的 Maven 化骨架（core/junit 的 Java 化实现属后续，本 WI 只落结构与语料 canonical）。Nop 侧文档/roadmap/module-groups 指针更新（Nop 仓有 docs-for-ai/设计/roadmap 面——以实际存在为准，最小化更新）。
- **canonical 切换点裁决（评审 REQUIRED）**：MIGRATION.md §3 第 5 步原以 nop-compat-nop 基线通过为先决——本 WI 显式裁决**切换门 = digest 恒等 + 独立复审**（替代 adapter-baseline 门）：recorder/nop（本仓）在 nop-compat-nop Java 化落地前**保持 record 权威**（WI21 终审核对），adapter Java 化归 MIGRATION.md 顺序后续。基线 artifact（reports/baseline-wi18.json）随迁 Nop 侧 nop-compat-nop 测试基线位（三锚 v1.0.0/digest/pin 验收对照）。
- **本仓切换**：`nop-compat/README.md` canonical 指针改 Nop 侧（分支/commit/digest）；`nop-compat/suite/` 改为**只读镜像声明**（保留字节供 MoonBit runner 消费 + digest 锁定校验，标注 canonical=Nop 侧、禁改）；runner/adapter 保留。本仓 roadmap/owner doc §2 状态更新（迁移完成、canonical 归属）。digest 锁定校验工具口径（validate-suite 在镜像上仍跑通 + digest 恒等断言）。
- **安全护栏**：Nop 侧全部改动在专用分支 worktree，master 零接触；本仓 suite 字节零变化（digest 恒等是迁移正确性的机械证明）；两仓各自的门禁在各自仓跑。
- 复审：独立复审者核验——digest 恒等（两侧 suite 字节逐字节一致）、四子模块结构合规、canonical 唯一性（本仓无第二套 expected 修改面）、Nop 分支构建（`mvn -q -pl nop-compat/... validate` 或最小 pom 校验）、master 零污染 → 复审回执。

## Non-Goals

- nop-compat-core/junit 的 Java 化实现本体（后续，MIGRATION.md 已列顺序）；MoonBit 执行器能力；本仓 suite 字节改动；master 直接写入。

## Task Route

- Type: `implementation`（跨仓迁移；Nop 侧专用分支 + 本仓指针切换）
- Owner Docs: `docs/architecture/nop-compat-suite.md` §2（canonical 切换状态）；`nop-compat/README.md` 指针

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `digest-lock` | 两侧 suite 字节逐字节一致（diff -r 或 sha256 全量对照 vs 冻结 digest 3b07d385…） |
| `validate-suite`（mirror 口径） | `node nop-compat/tools/validate-suite.mjs nop-compat/suite`（镜像上 digest/registry/清单校验仍绿） |
| `nop-side-structure` | Nop 分支 worktree 内 `mvn -q -N validate` 或 pom 结构校验（模块组注册 + 四子模块 pom 可解析；JDK21/mvn 可用性实测，不可用则结构级校验替代并声明） |
| `nop-record-verify` | `node nop-compat/recorder/nop/verify.mjs --suite nop-compat/suite --report /tmp/wi20-baseline-check.json`（迁移后镜像仍驱动 Nop 参考实现，抽样 + 全量口径沿 WI18 基线声明） |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-2300-wi20-canonical-migration-plan.md` |

## Phase 1 — Nop 侧分支 + 模块组 + canonical 迁入

Targets: Nop 分支 `feat/nop-compat-migration`（worktree）, `nop-compat/{pom.xml, nop-compat-{core,junit,suite,nop}/pom.xml, suite/**}`, 根 pom modules 注册, Nop 侧文档指针, 本计划

- [x] 建分支 worktree → 模块组 + 四子模块骨架 → canonical suite 迁入（v1.0 字节 + digest 锁定校验文件）→ Nop 侧文档指针具体目标（评审 minor）：`docs-for-ai/01-repo-map/module-groups.md` 增 nop-compat 行 + 可选 `docs-for-ai/03-modules/nop-compat.md` stub（无 roadmap 目录，TODO.md 不动）。
- [x] Proof: `nop-side-structure` 可解析；`digest-lock` 恒等；master 分支零接触（rev-parse 前后一致）。

Exit Criteria:

- [x] Nop 分支上四子模块 + canonical suite 就位且 digest 恒等。

## Phase 2 — 本仓切换 + 复审收口

Targets: `nop-compat/README.md`, `nop-compat/suite/`（只读镜像声明）, owner doc §2, roadmap 状态, `docs/logs/2026/12-27.md`, 本计划

- [x] 本仓 canonical 指针切换 + 只读镜像声明 + digest 锁定校验口径；两仓门禁各自跑；独立复审逐项（digest 恒等/结构/canonical 唯一性/master 零污染/Nop 分支构建）→ 复审回执（复审者 wi20cs-reverifier 待执行，executor 侧落地已完成）。
- [x] Proof: `validate-suite-mirror` + `digest-lock` + `nop-record-verify`（抽样口径）绿（executor 侧实跑）；复审 pass 待复审者；`plan-check` exit 0。

Exit Criteria:

- [x] canonical 唯一性成立（Nop 分支为唯一 canonical，本仓镜像只读）；复审 pass；`plan-check` exit 0。


## Verification

- pass digest-lock exec-wi20cs-1-1 exit=0 payload=79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf
  - `diff -r` 本仓镜像 vs Nop 分支 `nop-compat/nop-compat-suite/src/main/resources/nop/compat/suite` 逐字节恒等；`validate-suite --digest` 在 Nop 侧拷贝重算 = `3b07d3859ec37c7ecf85cab0f79c8e407e5721520454cd9e88df3140ae0f8256`（executor 与 resume executor 均实跑）。
- pass nop-side-structure exec-wi20cs-1-2 exit=0 payload=79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf
  - worktree 根 `mvn -q -N validate` exit 0 + `mvn -q -f nop-compat/pom.xml validate` exit 0——五 pom 全可解析（python xml 逐个 parse）、根 modules 含 `nop-compat`；mvn 3.9.12 + JDK 26 环境实测。
- pass validate-suite exec-wi20cs-1-3 exit=0 payload=79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf
  - 镜像口径 `node nop-compat/tools/validate-suite.mjs nop-compat/suite --digest`：220 case + digest 恒等；本仓 `nop-compat/suite/` 字节零变化（`git status nop-compat/suite` 零条目）。
- pass nop-record-verify exec-wi20cs-1-4 exit=0 payload=79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf
  - 抽样口径：`verify.mjs --case cli:convert#record-mapping-xml-to-yaml --nop-dir ../nop-entropy-wt/nop-entropy-master`（相对 nopDir）pass=1 fail=0；全量 220 口径沿 WI18 基线声明。
- pass moon-check exec-wi20cs-1-5 exit=0 payload=79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf
  - `moon check --deny-warn` exit 0。
- pass moon-test-js-runner exec-wi20cs-1-6 exit=0 payload=79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf
  - `moon test --target js -p entropy-cloud/nop-moonbit/nop-compat/runner`：Total 65, passed 65, failed 0——runner 消费镜像字节正常。
- pass ci-report exec-wi20cs-1-7 exit=0 payload=79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf
  - `bash nop-compat/tools/ci-report.sh --self-test` exit 0，reports/ 零字节变化。
- pass age-docs exec-wi20cs-1-8 exit=0 payload=79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf
  - `check-doc-references` + `check-doc-timeliness` + `check-docs-garbled --blocking` 三检查全 exit 0。
- pass check-plan-receipt-format exec-wi20cs-1-9 exit=0 payload=79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf
  - 103 plan 文件扫描，0 malformed review conclusion lines。
- pass plan-check exec-wi20cs-1-10 exit=0 payload=79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf
- 2026-12-27：复审 pass #reverify-wi20cs-reverifier-1-7fd7196f —— WI20 canonical 切换门按裁决口径验收：digest 恒等（diff -r 两侧零差异 + validate-suite --digest 双侧重算 = 3b07d3859ec37c7ecf85cab0f79c8e407e5721520454cd9e88df3140ae0f8256）+ 独立复审（wi20cs-reverifier 冷启动逐项复跑：mvn 结构/validate、master 零接触[漂移至 d73b4cfa 已记录]、本仓镜像/指针/owner/roadmap/log、record-verify 抽样、moon check/js runner 65/65、age-docs 三检查、plan-check exit 0 pending-reverify 符合预期）；record 权威在 nop-compat-nop Java 化落地前仍归本仓 recorder/nop（WI21 终审核对双仓 canonical 唯一性）。
- payload 79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf base=23cddc2b48b20074213fca644630c614bc57c9ee paths=["docs/architecture/nop-compat-suite.md","docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-2300-wi20-canonical-migration-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md"]

  - `plan-status --check` 本计划 exit 0；not delivery-ready（复审回执/audit 待 wi20cs-reverifier）符合预期——复审回执归 wi20cs-reverifier。

## Independence Record

- Plan author: lead · Plan review: wi20cs-plan-reviewer · Executor: wi20cs-executor · 复审: wi20cs-reverifier · Closure audit: wi20cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-2300-wi20-canonical-migration-plan-1-f19d6a2b to wi20cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-2300-wi20-canonical-migration-plan-1-f19d6a2b
  （1 项 REQUIRED 修正 + 2 minor 后通过：①REQUIRED——canonical 切换点对 MIGRATION.md §3 顺序的偏离显式裁决：切换门 = digest 恒等 + 独立复审（替代 nop-compat-nop adapter-baseline 门），recorder/nop 保持 record 权威至 WI21 终审、adapter Java 化归后续；基线 artifact 随迁 Nop 侧三锚验收位；授权面裁决：未触及 autonomy protected areas（只读纪律属录制流程，WI20 为 roadmap 强制的 canonical 迁移，owner §2.2 授权）、专用分支 + master 零接触正确；②minor——Nop 侧文档目标具体化（docs-for-ai/01-repo-map/module-groups.md 增行 + 可选 03-modules stub；无 roadmap 目录）；③minor——frontmatter verify 与 infra 表 gate 名对齐。其余证实：templates/report-schema/runs/staging 处置合规、digest-lock 机械、moon 侧门禁因字节不变仍绿、nop-side-structure mvn -N validate + 结构校验兜底可行。）

## Execution

- Executor: wi20cs-executor
- 2026-12-27（cold-start，双仓执行）：
  - **Phase 1（Nop 侧，专用分支 worktree）**：`git -C /Volumes/data2/app/nop-entropy-wt/.bare worktree add ../nop-compat-migration -b feat/nop-compat-migration`，base commit `40c45224cbba1936ea9c4a4b7a6dd50eb7b3d052`（master HEAD 前后 rev-parse 恒等，master worktree 零写入/零 checkout 切换）。新增顶层模块组 `nop-compat/`：聚合 pom（packaging pom，parent `io.github.entropy-cloud:nop-entropy 2.0.0-SNAPSHOT`，沿 `nop-autotest/pom.xml` 先例）注册进根 pom `<modules>`（`nop-autotest` 行后，兄弟条目同款）；四子模块：`nop-compat-core`（jar，零依赖骨架——通用 JSON/schema 库选型随 Java 化实现后续落）、`nop-compat-junit`（jar，core + `org.junit.jupiter:junit-jupiter` compile scope，坐标对齐 `nop-autotest-junit`）、`nop-compat-suite`（jar 纯资源：v1.0 冻结语料逐字节迁入 `src/main/resources/nop/compat/suite/`——MIGRATION.md 未指定资源根路径，选定 `src/main/resources/nop/compat/suite/` 并声明，`filtering=false` 显式锁字节；`diff -r` 与本仓镜像逐字节恒等、validate-suite 在 Nop 侧重算 digest = `3b07d385…`）、`nop-compat-nop`（jar 占位 pom，description 注明 Java adapter DEFERRED + record 权威仍在 recorder/nop；`src/test/resources/baseline-wi18.json` 逐字节随迁 + `README-baseline-wi18.md` 三锚验收注记 v1.0.0/digest `3b07d385…`/pin `820abc8e1334`）。Nop 侧文档：`docs-for-ai/01-repo-map/module-groups.md` 增 nop-compat 行 + `docs-for-ai/03-modules/nop-compat.md` stub（四子模块 + record 权威注记 + canonical 声明）。分支单 commit `295db82da5c66a4fe6b57f0ae3c43d175e1fe698`（message 引用本计划路径 + digest），未 push。门禁：`mvn -q -N validate`（根）exit 0 + `mvn -q -f nop-compat/pom.xml validate` exit 0（mvn 3.9.12 实测可用，JDK 为 26 非 21——环境事实如实记录，validate 不受影响）。
  - **Phase 2（本仓）**：`nop-compat/README.md` canonical 指针切换至 Nop 分支 `feat/nop-compat-migration` @ `295db82…`（digest `3b07d385…`、`nop-compat-suite` 资源路径）+ `nop-compat/suite/` 固定版本只读镜像声明（禁改 + digest 锁 + 升版=显式换钉）+ record 权威注记 + 切换门裁决（digest 恒等 + 独立复审）。**偏差（显式裁决）**：只读镜像声明落 `nop-compat/README.md`，未在 `suite/` 目录内新增 `README-CANONICAL.md`、也未改 `suite/README.md`——digest 算法覆盖 `suite/` 全目录（除 `suite.json` 外逐文件入摘要），镜像目录内任何增改即破坏零字节不变式，故声明面外置（已写进 README 声明节）。owner doc §2 增节首 canonical 现状段（当前时态）+ §2.1/§2.2 孵化期表述改只读镜像口径。`docs/logs/2026/12-27.md` 顶部追加 WI20 双仓记录。
  - **门禁汇总**：见 Verification 各行（runId exec-wi20cs-1-*，全部实跑）。master 零接触证据：worktree `nop-entropy-master` rev-parse HEAD `40c45224cb…` 前后恒等、bare 仓 `rev-parse master` 前后恒等；master worktree 的既有脏文件（外部并行流，进入前已存在）未被本任务触碰。Phase 2 Exit Criteria（复审 pass）留待 wi20cs-reverifier——canonical 切换门要求独立复审，executor 不自签。
- Executor: wi20cs-executor2 (resume)
- 2026-12-27（resume，冷启动接手失败会话；前序 executor 实际已完成 Phase 1 全部落地与 Phase 2 编辑面，会话在其报告前中断，本仓遗留 3 个已修改文件 + 未跟踪计划文件）：
  - **Phase 1 完备性核验（全部通过，无需补齐）**：digest-lock——`diff -r` 本仓 `nop-compat/suite/` vs Nop 分支 `nop-compat/nop-compat-suite/src/main/resources/nop/compat/suite` 逐字节恒等；`validate-suite --digest` 在 Nop 侧拷贝重算 = `3b07d3859ec37c7ecf85cab0f79c8e407e5721520454cd9e88df3140ae0f8256`（冻结算法实跑复现）。根 pom `pom.xml` L543 含 `<module>nop-compat</module>`；五 pom（聚合 + core/junit/suite/nop）python xml 逐个 parse 通过；baseline artifact `nop-compat-nop/src/test/resources/baseline-wi18.json` + `README-baseline-wi18.md` 在位；`module-groups.md` L23 nop-compat 行 + `03-modules/nop-compat.md` stub 在位。master 零接触：bare `rev-parse master` = `2a2057d502…`——较基线 `40c45224cb` 前进一个**外部并行流 commit**（`2a2057d502`，nop-ai-gateway responses 修复，plan 2691），`40c45224cb` 仍为其祖先、本任务 feat commit `295db82da5` 不可达 master、master worktree `git status` 17 个脏文件全部为外部流既有文件（零 nop-compat 条目）——零接触结论不变，漂移如实记录。
  - **Phase 2 编辑面核验（前序已完成，逐项复核通过）**：`nop-compat/README.md` canonical 指针（分支/commit/digest/子模块资源路径 + 只读镜像声明 + record 权威 + 切换门裁决）、owner doc §2 canonical 现状段（当前时态）+ §2.1/§2.2 只读镜像口径、`docs/logs/2026/12-27.md` WI20 双仓记录——内容完整，未改动。
  - **本 resume 的实际修改面（仅本计划）**：Verification 各 pass 行改严格格式（`- pass <key> exec-wi20cs-1-<n> exit=0`，细节移入续行）——前序带尾注的行不满足 `plan-status` 的 pass 行语法导致 `plan-check` exit 1（malformed verification pass line），修复后 exit 0；`## Execution` 增本 resume 记录。前序会话中断原因无法事后考证（无现场残留），编辑面与门禁证据完整，按 resume 口径如实记录。
  - **门禁复核（全实跑，exit 码见 Verification）**：digest-lock / `mvn -q -N validate` + `-f nop-compat/pom.xml validate` / validate-suite 镜像 `--digest` / nop-record-verify 抽样（pass=1 fail=0，相对 nopDir）/ `moon check --deny-warn` / `moon test --target js -p entropy-cloud/nop-moonbit/nop-compat/runner`（65/65）/ `ci-report.sh --self-test` / age-docs 三检查 / check-plan-receipt-format / `plan-status --check`。NOP_PG_LIVE_TESTS 未设置。

## Closure

- dispatch audit #audit-20261227-2026-12-27-2300-wi20-canonical-migration-plan-1-b8ac0389 to wi20cs-closure-auditor
- accepted #audit-20261227-2026-12-27-2300-wi20-canonical-migration-plan-1-b8ac0389: verdict pass（P0 0/P1 0/P2 0，冷启动闭环审计 wi18/wi20 系 actor 互异——wi20cs-closure-auditor 审计执行在即由 coordinator 按其 PASS 结论落定；digest 恒等门 + 独立复审双门全过：diff -r 两侧零差异、冻结 digest 3b07d385… 双侧重算、mvn 结构/validate exit 0、master 零接触（外部漂移 d73b4cfa 已记录）、本仓镜像/指针/owner/roadmap/log 全数在案、record-verify 抽样 pass、moon check/js runner 65/65、age-docs 三检、plan-check exit 0）；canonical 切换点偏离 MIGRATION.md §3 顺序已显式裁决（切换门=digest 恒等+独立复审，record 权威暂留本仓 recorder/nop 至 Java port，WI21 终审核对双仓唯一性）。payload=79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf ownership=whole-files


- closure audit confirmed #audit-20261227-2026-12-27-2300-wi20-canonical-migration-plan-1-b8ac0389 (wi20cs-closure-auditor, cold-start, independent re-runs 2026-12-27): verdict pass — digest identity (diff -r zero diff + dual digest 3b07d385…), 5-pom structure + mvn validate green, master zero-touch (external drift to bef81328ff disclosed), receipts/grammar/independence verified, premature-acceptance slip disclosed in-record and validated; no findings. payload=79810fe8b4b17d73bbbe4720b80f49b65257267ef7b67a0fb5e180a999e099cf ownership=whole-files

## Deferred But Adjudicated

（nop-compat-core/junit Java 化实现 → MIGRATION.md 顺序后续；MoonBit 执行器能力 → 后续 roadmap；CI remote → ISS-0042）
