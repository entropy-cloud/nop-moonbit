---
status: active
mission: nop-db-schema-compat
work-item: WI4
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-8900-wi4-dbtool-contract-plan nop-dbtool 外部契约与 reverse-db 边界

> Source: `docs/roadmaps/nop-db-schema-compat-roadmap.md` WI4；Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`
> Related: deps WI2 ✓（方言感知 DDL/diff 面）+ nop-data-service WI4 ✓（nop-dbtool WI1 元信息探测/比较/同步 DDL 面）；Deliverable：`nop-dbtool` 外部契约扩展 + 证据。评审须对账已交付 modules/nop-dbtool（data-service WI1 面 + db-schema WI2 方言 DDL/WI3 migration 包）并锚上游 CliDbTool* / reverse-db 实名文件。

## Current Baseline

- moon.work 64 members；db-schema WI1 ✓/WI2 ✓/WI3 ✓（21 方言矩阵/DDL 2→21/gen-migration+migrate 三命令）；data-service WI4 ✓（nop-dbtool 元信息探测/表结构比较/同步 DDL/迁移 SQL 文本生成）；runner adapter ✓。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验——实测为 HEAD `7ade1ff65c` 祖先）：dbtool 外部输出契约（元信息探测/表结构比较/同步 DDL/diff/`useless-diff`/type-change 外部输出）与 reverse-db 工具边界（`oracle-reverse` reverse-helper 方言不支持项显式拒绝）。**计划初稿「CliDbTool* 命令族」系误记已订正**（Closed Adjudication ①）：pin 树无该名，真实 CLI 面见 ① 逐文件实名锚定。

## Goals

- 增量落位（评审对账后定 DELTA——dbtool 既有命令面零重做）：
  - diff/`useless-diff`/type-change 外部输出契约投影（与 WI2 方言 diff 面消费关系对账——wire or extend）。
  - reverse-db 边界：`oracle-reverse` reverse-helper 方言不支持项**显式拒绝**（fail-closed，对齐 lesson-15 分支登记）。
  - 证据：契约测试向量（外部输出形+拒绝形）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实 JDBC/元数据（宿主；WI5 live 载体）；迁移执行（WI3 已交付）；其它 surface driver。

## Task Route

- Type: `implementation`（dbtool 外部契约扩展）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-dbtool && moon test --target all` |
| `moon-info` | `cd modules/nop-dbtool && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-db-schema-compat/2026-12-29-8900-wi4-dbtool-contract-plan.md` |

## Closed Adjudication

（路径根 = pin 树 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，以下相对该根；grep 实测 2026-12-29。）

① **CLI 实名面订正**：pin 树全树 grep `CliDbTool` **零命中**——不存在该命令族。真实 dbtool 相关 CLI 命令（`nop-runner/nop-cli-core/src/main/java/io/nop/cli/commands/`）：`CliReverseDbCommand.java`（reverse-db，L28–L84：JDBC driverClass/jdbcUrl/`--ignoreUnknownType`/`--ignoreKey`/catalog/schema/table 参数面）、`CliDbMigrationGenerateCommand.java`（gen-migration，L11–L12/L58/L196 消费 `dbtool.core.DataBaseMeta` + `JdbcMetaDiscovery`）、`CliGenMigrationCommand.java`、迁移族 `CliDbMigration{Migrate,Plan,Validate,...}Command.java` + `DbMigrationExitCodes.java`（WI3 已锚已交付）。`CliDiffCommand.java` 为通用 `JsonDiffer` 面（L15/L69），**非** dbtool diff 面，不入本 WI。

② **逐输出族上游锚（per-file）**：
   - 元信息探测 = `nop-persistence/nop-dbtool/nop-dbtool-core/src/main/java/io/nop/dbtool/core/DataBaseMeta.java` + `TableSchemaMeta.java` + `discovery/jdbc/JdbcMetaDiscovery.java`（unknown-type 分支 L343–L358：`dialect.getNativeType(typeName, ignoreUnknownType)` 为空时 `StdSqlType.fromJdbcType` 回退、`ignoreUnknownType=false` 时 `nop.warn.jdbc.unknown-sql-type` 告警继续——上游为**降级投影**非拒绝）。
   - 表结构比较/同步 DDL = `core/diff/OrmModelDiffer.java` + `core/diff/OrmDbDiffer.java`（表 add→update→remove 档序；update 内 add 列→drop 索引序）+ `core/diff/ColumnRenamePairing.java`/`RenamePair.java`。
   - `useless-diff` = `OrmDbDiffer.isUselessDiff`（定义 L342，调点 L220/L262/L299）；**type-change**：pin 树 grep `typeChange|type-change` **零命中**——非上游字面输出族，语义源 = isUselessDiff 剔除位（name/stdDataType/comment/displayName）+ DDL 构造位变更的响亮语义（WI2 已按此投影）。

③ **DELIVERED vs DELTA**：DELIVERED `modules/nop-dbtool`：`src/meta`（`probe_fixed`/`normalize_col_name`/`normalize_table_name`/`DbToolError{EUnsupportedOp,EProbe,EModelFailed}`/`DataBaseMeta` 容器，pkg.generated.mbti 实测）；`src/sync`（`compare`→`Array[@ddl.DiffOp]` + `sync_ddl`→`Array[String]`，复用 WI2/WI3 面）；`src/migration`（`generate_migration`/`to_migration_xml`/`compare_versions`/`MigrationCommand{Migrate,Plan,Validate}`/`run_migration_command`/`nop.db.migration.*` 15 键/退出码面）。DELIVERED WI2 `modules/nop-orm-model/src/ddl`：`diff_models`/`diff_models_checked`/`filter_useless_ops`/`apply_diff(_dialect)`（21 方言含 oracle-reverse reverse-helper kind，INV-DD2 非 DDL 守卫 L361）。**DELTA residue** = ①diff/`useless-diff`/type-change **外部输出契约投影 face**；②reverse-db `oracle-reverse` 不支持项**显式拒绝 face**；③证据测试族 + README/INV 更新。既有命令/面零重做。

④ **reverse-db 边界裁决**：上游锚 = `nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/oracle-reverse.dialect.xml`（`x:extends="oracle.dialect.xml"`；`alterColumnRequiresFullDefinition=true`、`supportDdlTransaction=false`、DATE→DATETIME remap）+ ② `CliReverseDbCommand.java`。**上游无 `oracle-reverse` reverse-helper 显式拒绝命令面**（pin 树 grep `oracle-reverse` 在 dbtool/cli java 零命中）——拒绝面为本 WI fail-closed DELTA 投影：方言词表取 WI1 21 项登记中 `oracle-reverse` 单项（special-store es 与 5 capability-mixin 不入本面；oracle proper = 接受面，非本拒绝对象）；拒绝语义对接已交付 `nop-orm-model/ddl/dialect.mbt` reverse-helper kind（L264–L268）与 INV-DD2。lesson-15 分支登记形 = 逐分支枚举（oracle 接受 / oracle-reverse 显式拒绝 / es·mixin 不入面），不写全称句。

⑤ **wire vs extend（diff faces vs WI2）**：WI2 已交付 diff_models/filter_useless_ops/diff_models_checked 且 `diff_ext.mbt` 头注明文「外部输出/CLI 归 WI4，本文件只做投影过滤与响亮语义」→ 裁决 **wire**：本 WI 在 `modules/nop-dbtool` 新增外部输出 face 消费 WI2 面（含既有 `sync.compare`），零复制、零重做，既有 pub face 行零变化。

⑥ **证据形态**：`modules/nop-dbtool` 各包 wbtest 契约向量族——逐输出族（探测外部形/比较·同步 DDL 外部形/diff·useless-diff·type-change 外部形）快照断言 + 拒绝形向量（oracle-reverse fail-closed），全绿 RAW 尾行 + `check-test-counts` 新基线；不做真实 JDBC（宿主 WI5）。

⑦ **排除**：真实 JDBC/驱动连接与 `CliExportDbCommand`/`CliImportDbCommand`（batch 面）、`CliDiffCommand` 通用 JsonDiffer 面、宿主 CLI 封装、迁移执行（WI3 已交付）、WI5 live 载体、其它 surface driver。

⑧ **effort bound**：单工作项两阶段（Phase 1 契约扩展+证据、Phase 2 复审收口）、单结果面（`modules/nop-dbtool` 外部契约）、单 module 落位——成立。

## Phase 1 — 契约扩展 + 证据 + 全树验证

Targets: `modules/nop-dbtool/**`, owner doc 状态同步, 本计划

- [x] Add: 输出契约投影 + reverse-db 拒绝面 + 证据测试族 + README/INV 更新。
- [x] Add: 输出契约投影 + reverse-db 拒绝面 + 证据测试族 + README/INV 更新（新增包 `src/contract`：contract.mbt/reverse.mbt/command.mbt + 11 test 证据族 + moon.pkg + 包 README；module README/moon.mod additive；owner doc 交付对照行同步）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行 wasm 2287/wasm-gc 2248=2244+4/js 2250/native 2292=2290+2）；`node tools/check-test-counts.mjs 2287,2248,2250,2292` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 契约扩展就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-ndb4-1-1 exit=0 payload=d30eb11449860c0adba477e194017ed8f2fe0875e02155986b5c1bff0d996ebe
- pass moon-check-all exec-ndb4-1-2 exit=0 payload=d30eb11449860c0adba477e194017ed8f2fe0875e02155986b5c1bff0d996ebe
- pass moon-fmt exec-ndb4-1-3 exit=0 payload=d30eb11449860c0adba477e194017ed8f2fe0875e02155986b5c1bff0d996ebe
- pass moon-test-all exec-ndb4-1-4 exit=0 payload=d30eb11449860c0adba477e194017ed8f2fe0875e02155986b5c1bff0d996ebe
- pass moon-test-member exec-ndb4-1-5 exit=0 payload=d30eb11449860c0adba477e194017ed8f2fe0875e02155986b5c1bff0d996ebe
- pass moon-info exec-ndb4-1-6 exit=0 payload=d30eb11449860c0adba477e194017ed8f2fe0875e02155986b5c1bff0d996ebe
- pass age-docs exec-ndb4-1-7 exit=0 payload=d30eb11449860c0adba477e194017ed8f2fe0875e02155986b5c1bff0d996ebe
- pass plan-check exec-ndb4-1-8 exit=0 payload=d30eb11449860c0adba477e194017ed8f2fe0875e02155986b5c1bff0d996ebe

- payload d30eb11449860c0adba477e194017ed8f2fe0875e02155986b5c1bff0d996ebe base=3282ba65da172e2726ce953a8deb456ad8360c7d paths=["docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/persistence-and-orm.md","docs/plans/nop-db-schema-compat/2026-12-29-8900-wi4-dbtool-contract-plan.md","modules/nop-dbtool/README.mbt.md","modules/nop-dbtool/moon.mod","modules/nop-dbtool/src/contract/README.mbt.md","modules/nop-dbtool/src/contract/command.mbt","modules/nop-dbtool/src/contract/contract.mbt","modules/nop-dbtool/src/contract/contract_wbtest.mbt","modules/nop-dbtool/src/contract/moon.pkg","modules/nop-dbtool/src/contract/reverse.mbt"]

## Independence Record

- Plan author: lead · Plan review: ndb4-plan-reviewer · Executor: ndb4-executor · 复审: ndb4-reverifier · Closure audit: ndb4-closure-auditor（互异、冷启动；与 ndb3/ndb2/ndsl3/norm5/norm4/nmod4/nmod3/nmod2/nmod1/ndsl5/ndsl4/neng4/neng3/npar3/neng2/norm2/ndsl3/norm1/nsr1/npar2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-8900-wi4-dbtool-contract-plan-1-c81f04a2 to ndb4-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-8900-wi4-dbtool-contract-plan-1-c81f04a2
    - 冷启动独立评审，实测 pin `5b0e96ca` 为 HEAD `7ade1ff65c` 祖先（merge-base --is-ancestor 亲测 OK）。①「CliDbTool* 命令族」全树 grep 零——误记已订正，真实 CLI 面逐文件实名锚定（CliReverseDbCommand/CliDbMigrationGenerateCommand/CliGenMigrationCommand/迁移族；CliDiffCommand=通用 JsonDiffer 面显式排除）；②逐输出族 per-file 锚定（DataBaseMeta/TableSchemaMeta/JdbcMetaDiscovery L343–L358 降级投影形、OrmDbDiffer.isUselessDiff L342 调点 L220/L262/L299、type-change 上游零字面=响亮语义投影）；③DELIVERED 对账亲测（nop-dbtool meta/sync/migration 三包 pkg.generated.mbti + WI2 ddl diff_ext/dialect.mbt INV-DD2），residue=外部输出契约投影 face + reverse-db 拒绝 face + 证据族；④oracle-reverse 上游锚=oracle-reverse.dialect.xml（DATE→DATETIME remap、alterColumnRequiresFullDefinition、supportDdlTransaction=false），上游无显式拒绝命令面→拒绝面=fail-closed DELTA 投影、词表=WI1 单项、lesson-15 逐分支登记形钉死；⑤wire-vs-extend 裁决=wire（消费 WI2 面、零重做，diff_ext 头注明文递延 WI4）；⑥⑦⑧证据形态/排除/单 WI 两阶段单结果面 bound 闭合；键 `ndb4-*` 与 ndb3/norm5/nmod4/nmod3/nmod2/nmod1/norm4/norm3/ndsl5/ndsl4/neng4/neng3/npar3/neng2/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异已核（仓内 grep 无 ndb4 撞名）；`## Verification` 占位注记保留原位；frontmatter `moon-test-member`/`moon-info` 键与 prereqs 表同锚 `modules/nop-dbtool` 无占位。评审就地修正：Baseline 误记订正注 + 新增 `## Closed Adjudication` ①–⑧ + 本回执。

## Execution

- Executor: ndb4-executor

- 2026-12-29：Phase 1 执行（冷启动独立）。DELTA ONLY 于 `modules/nop-dbtool` 新包 `src/contract`（wire 裁决 Closed Adjudication ⑤：零复制零重做）——①外部输出契约投影 `contract.mbt`（INV-CO1~CO6：`diff_ops_external`=WI2 `diff_models_checked` wire（useless 过滤 + type-change 响亮）；`diff_ddl_external`=过滤操作经 WI3 `apply_diff` 发射、受检错误折入 DbToolError::EModelFailed；`sync_ddl_external`=sync 包 `sync_ddl` 零重做 wire；`meta_summary`=DataBaseMeta 确定性四行外部形；`unknown_type_std`=JdbcMetaDiscovery L343-358 降级投影——OTHER/ARRAY/空 + ignoreUnknownType=true → VARCHAR 降级、false 告警继续，永不 raise 非拒绝）；②reverse-db 边界 `reverse.mbt`（INV-RV1~RV4：词表单项 `reverse_db_vocabulary()`=["oracle-reverse"]（WI1 单项，es/mixin 不入面，oracle proper=接受面非拒绝对象）；语义三位逐字锚 oracle-reverse.dialect.xml——alterColumnRequiresFullDefinition=true/supportDdlTransaction=false/DATE→DATETIME remap；kind 钉 reverse-helper（wire nop-orm-model ddl/dialect.mbt L264-268）；`reverse_ddl_reject`=fail-closed 显式拒绝（wire `DdlDialect::require_ddl_face`，上游无对应命令面=DELTA 投影，lesson-15 逐分支登记形））；③CLI 命令面 `command.mbt`（INV-CC1~CC4：`reverse-db`/`gen-migration`/`db-migration`+子命令 migrate/plan/validate/generate 逐字（picocli name 位亲验）；--ignoreUnknownType/--ignoreKey 参数词；退出码三函数 wire WI3 migration 包零重做；CliDiffCommand/export/import batch 面排除不入表=Closed Adjudication ⑦）；④证据 `contract_wbtest.mbt` 11 test（输出形快照/useless 过滤零输出/type-change 精度+空必响亮/unknown-type 降级族/sync wire+响亮承接/探测四行形/reverse 词表五拒绝向量/remap 逐字+大小写敏感/DDL 拒绝+oracle 接受/命令词表/退出码 wire；受检错误捕获=attempt 助手，`try?` 已移除先例形）；发布要件：包 README、module README additive（首段/包布局 contract 行/复用摘要 WI4 wire 行/保真降级表 3 行/INV×3→×4/README×3→×4/mbti ×3→×4）、`moon.mod` description additive、owner doc `persistence-and-orm.md` MoonBit 交付对照行同步、`moon info` contract mbti 再生（gitignore 生成物零 tracked diff）。门禁实测：`moon check --deny-warn`/`--target all`/`moon fmt --check` exit 0；`moon test --target all` exit 0——wasm 2287/2287 · wasm-gc 2248=2244+4 · js 2250/2250 · native 2292=2290+2（对基线 2262/2223=2219+4/2225/2267=2265+2 全树均匀 +25 = 本执行者 11 块 ×4 后端折算 + 并行 nsr2（nop-biz bizsem）在途块，零回退零失败）；`check-test-counts 2287,2248,2250,2292` exit 0；成员级 `cd modules/nop-dbtool && moon test --target all` 四后端 2287/2248/2250/2292 全绿（contract 11×4）；age-docs 三检 / `check-plan-receipt-format` / `plan-status --check`（pending-reverify 预期，receipt integrity PASS）/ `check-log-order` exit 0；payload = commit-plan --snapshot 固定点（占位→回填，Verification 回执行豁免面）。Nop 侧零触碰、未 commit（交付归 coordinator）。偏差：①首轮 scoped check 8 红（comment 不可变位→struct update、受检错误 match→attempt 助手、Array const 非法→词表函数化）当轮修复归零；②workspace `moon check` 曾观测并行 nsr2 nop-biz/bizsem 中间态红（`method` 保留字等）——非本 touch surface，最终复跑全绿 exit 0；③Phase 2 复审未自签——归 ndb4-reverifier。

- 2026-12-29：复审 pass #reverify-ndb4-reverifier-1-1ced41b2（ndb4-reverifier 冷启动独立，零编辑）：裁决①-⑧逐项亲验（全树 grep CliDbTool 零命中亲测；picocli name/参数词逐字亲验；oracle-reverse.dialect.xml 三语义位逐字；JdbcMetaDiscovery L343-358 降级投影逐分支一致永不 raise；nop-orm-model dialect.mbt reverse-helper kind 分支亲验；WI2 diff_models_checked/WI3 apply_diff/sync_ddl/退出码 wire 零复制零重做；既有 meta/sync/migration 零触碰；CliDiffCommand/export/import 排除有测试位）；偏差①-③成立；实质 11 测试块逐一 read 验过（useless-diff 零输出/type-change 双响亮/五拒绝向量/"date" 大小写敏感不 remap/降级族）；门禁复跑全 exit 0（245 tasks/check-all/fmt/test-all RAW 2287/2248=2244+4/2250/2292=2290+2 归因 ndb4+11+nsr2+14/info 零 tracked diff/counts/log-order）；snapshot payload=1ced41b2d692487d8d5505439c1c637df6a1236a1f388842ff508ab1d232607f base=3282ba6——对回执 a251d7d7 漂移=共享 docs/logs nsr2 并发追加所致非面漂移，fixed-point 由收口时刻快照裁定
## Closure
- dispatch audit #audit-ndb4-closure-auditor-1-d30eb114 to ndb4-closure-auditor
- accepted #audit-ndb4-closure-auditor-1-d30eb114: 2026-12-29 WI4 nop-dbtool 外部契约与 reverse-db 边界 冷启动独立收口审计 pass（ndb4-closure-auditor 冷启动零编辑，五方互异，HEAD 3282ba6）：snapshot 11 声明路径逐位复现 payload=d30eb11449860c0adba477e194017ed8f2fe0875e02155986b5c1bff0d996ebe base=3282ba6（与 coordinator 快照 bit-identical；a251d7d7/1ced41b2 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行随之重锚=本编辑）；实质抽检全 pass（wire-not-rebuild——contract.mbt 消费 @ddl.diff_models_checked/@ddl.apply_diff/@sync.sync_ddl + reverse.mbt wire DdlDialect::require_ddl_face 零复制；unknown_type_std 降级投影 INV-CO4 ignore=true→VARCHAR/ignore=false 告警继续永不 raise 对 JdbcMetaDiscovery L343-358；reverse-db fail-closed require_ddl_face→EUnsupportedOp+oracle accept face 测试位 contract_wbtest:234-237+词表单项 ["oracle-reverse"]；命令名逐字 reverse-db/gen-migration/db-migration+子命令+--ignoreUnknownType/--ignoreKey；既有 meta/sync/migration 零触碰 git diff 空）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-ndb4-reverifier-1-1ced41b2 含漂移归因、Draft pair c81f04a2 canonical、Executor 行、Independence 五方、log WI4 节、plan-check exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn/scoped fmt(nop-dbtool)/age-docs 三检 exit 0、nop-dbtool js 2250/2250（含 contract 11）。roadmap WI4 勾选 post-commit（payload 外）。 payload=d30eb11449860c0adba477e194017ed8f2fe0875e02155986b5c1bff0d996ebe ownership=whole-files



## Deferred But Adjudicated

（真实 JDBC → 宿主 WI5 live；迁移执行 → WI3；其它 surface driver → 各自 WI）
