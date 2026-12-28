---
status: active
mission: nop-db-schema-compat
work-item: WI3
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-7300-wi3-db-migration-compat-plan 迁移生成与执行语义兼容

> Source: `docs/roadmaps/nop-db-schema-compat-roadmap.md` WI3；Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`
> Related: deps WI2 ✓ + nop-data-service WI4 ✓；Deliverable：按 `drivers/cli/db-migration.md` §b.2 `cli.migrate.h2` 通道契约扩展（gen-migration 差分/migration.xml/migrate-plan-validate 语义/公开配置键/迁移历史表/失败错误行为）。**H2 以外真实方言 migrate=WI5/WI7 live carrier；真实建库=宿主。**

## Current Baseline

- moon.work 62 members；WI1 ✓（方言矩阵）/WI2 ✓（方言感知 DDL 投影）；已交付 `modules/nop-dbtool/`（module map 数据库面）——评审者盘点既有迁移面并对账上游 nop-dbtool migration 语义（gen-migration old→new 差分/migration.xml schema/changeset 顺序/version comparator/migrate-plan-validate/--locations/query-space 参数/`nop.db.migration.*` 公开键 §4.4 第 2 层/迁移历史表/失败错误行为）逐文件锚。

## Goals

- 增量落位（评审定：扩展既有 module + 证据面）：
  - `gen-migration` old→new 差分投影（消费 WI2 DDL diff 面）；`migration.xml` schema/内容与 changeset 顺序/version comparator。
  - `migrate/plan/validate` 三命令语义投影（`--locations`/query-space 参数；`nop.db.migration.*` 公开配置键默认/覆盖/非法值拒绝——复用 nop-config 拒绝面）；迁移历史表投影；失败错误行为。
  - 证据：`cli.migrate.h2` 通道契约测试族（真实建库后规范化 schema 对照=宿主注入闭包承载规范化输出；H2 以外=WI5/WI7 live carrier）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实建库/连接（宿主）；H2 以外真实方言 migrate（WI5/WI7 live carrier）；其它 surface driver。

## Task Route

- Type: `implementation`（迁移生成/执行语义契约）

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-db-schema-compat/2026-12-29-7300-wi3-db-migration-compat-plan.md` |

## Closed Adjudication（评审裁决，closed）

上游 pin：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（`git merge-base --is-ancestor` 验证为 HEAD `4d7034d038ee6128c73d8f8fe5bb6219f391b57a` 祖先）。以下上游路径均相对该 checkout。

**逐语义族上游锚点（per-file cites）**：

1. **gen-migration old→new 差分**：`nop-runner/nop-cli-core/src/main/java/io/nop/cli/commands/CliGenMigrationCommand.java`（`--old/--new/--out/--version`，默认 version `1.0.0`，永不连库、输出待人工 review）+ `nop-persistence/nop-db-migration/src/main/java/io/nop/db/migration/gen/MigrationChangeGenerator.java`（`generate`/`toMigrationXml`：column add/alter/drop + 确定性 propId-identity renameColumn + report 行）。消费面（DELIVERED，WI2）：`modules/nop-orm-model/src/ddl/diff.mbt` `diff_models`/`DiffOp`/`filter_useless_ops`、`diff_ext.mbt`、`pkg.generated.mbti` pub face。
2. **migration.xml schema/内容 + changeset 顺序 + version comparator**：`nop-persistence/nop-db-migration/src/main/java/io/nop/db/migration/core/MigrationVersionComparator.java`（versioned `V{maj}.{min}.{patch}__{desc}` 语义版本升序在前，repeatable `R__{desc}` 按 description 在后，null 最小——§b.2 依赖「前缀版本 < 扩展版本」的严格小于保证顺序）+ `model/DbMigrationModel.java` 及 `model/_gen/_DbMigrationModel.java`（migration.xml schema 载体）+ `core/MigrationFileScanner.java`（扫描/parse/顺序）。
3. **migrate/plan/validate 三命令**：`nop-runner/nop-cli-core/src/main/java/io/nop/cli/commands/CliDbMigrationMigrateCommand.java`、`CliDbMigrationPlanCommand.java`、`CliDbMigrationValidateCommand.java`、共享 `AbstractDbMigrationCommand.java`（`--locations`/query-space 参数；逐 querySpace 循环、fail-fast 决定是否短路、失败 JSON doc `querySpace/exitCode/errorCode/errorMessage`）+ `DbMigrationOptions.java`。
4. **`nop.db.migration.*` 公开配置键（§4.4 第 2 层）**：`core/MigrationEntryConfig.java` L52–L65——`enabled/startup.enabled/locations/query-spaces/fail-fast/startup-fail-policy/allow-destructive-rollback/sql-escape-hatch/parse-mode/location-modes/capture-before-image/before-image.max-rows/before-image.max-bytes/out-of-order/baseline-version`（同名同语义，不得静默改名）。MoonBit 侧接线**复用** `modules/nop-config/src/source` 既有拒绝面：`boot_rejections`/`runtime_rejection`/`ERR_CONFIG_VALUE_TYPE_NOT_SAME_AS_DEFINED`/`ERR_CONFIG_VALUE_NOT_ALLOW_LIST`——不重实现校验器。
5. **迁移历史表**：`ledger/MigrationLedgerModel.java`（`HISTORY_TABLE_NAME=nop_db_migration_history`、`CHANGE_TABLE_NAME=nop_db_migration_change`、`MARKER_TABLE_NAME=nop_db_migration_ledger_upgrade`）+ `entity/NopDbMigrationHistory.java`、`core/MigrationHistoryManager.java`。
6. **失败错误行为**：`nop-runner/nop-cli-core/src/main/java/io/nop/cli/commands/DbMigrationExitCodes.java`（SUCCESS=0/FAILURE=1/USAGE/REPAIR_REQUIRED=3、`exitCodeFor`/`merge` 优先级）+ `nop-persistence/nop-db-migration/src/main/java/io/nop/db/migration/DbMigrationErrors.java`（错误码族）。

**DELIVERED vs DELTA（nop-dbtool 对账）**：既有 `modules/nop-dbtool/src/meta`（DataBaseMeta 封闭 wrapper + 私有 DbProbe trait=宿主）与 `src/sync`（sync_ddl + OrmDbDiffer 档序覆写 + useless-diff 过滤 + type-change 响亮）覆盖 WI4 侧探测/diff/sync 面；**真实 residue = 全部迁移面缺失**：无 gen-migration 投影、无 migration.xml 模型/serializer、无 version comparator/changeset 排序、无 migrate/plan/validate 语义投影、无 `nop.db.migration.*` 键接线、无历史表投影、无失败码映射。本计划只补 residue，不重做 meta/sync。

**落位裁决（landing module，closed）**：扩展既有 `modules/nop-dbtool`，新增包 `src/migration`（不新建 module、不落入 `nop-orm-model`）。理由：module map 数据库面 owner 即 `nop-dbtool` 且已声明对 `nop-orm-model` 的依赖边（gen-migration 直接消费 WI2 `diff_models`/`DiffOp`）；上游 `nop-db-migration` 引擎 + `nop-cli-core` 命令层在 MoonBit 侧收拢为同一数据库投影面。`nop-orm-model` 不得反向依赖 dbtool（与 WI2 裁决同构）。

**`cli.migrate.h2` 通道契约形状（closed）**：按 `nop-compat/suite/drivers/cli/db-migration.md` §b.2——单 step 确定性链条（gen-migration empty→baseline、baseline→model 两份 migration.xml；`migrate --locations /migrations --query-space default`；归一化 schema 投影 = INFORMATION_SCHEMA columns/table_constraints 两段查询、剥页脚、排除 `NOP_DB_MIGRATION%` 台账表；oracle = 双 migration 文件 + `schema.txt` 的 sha256/text）。**H2-only**：其余真实方言 migrate/plan/validate 可观察 case = WI5/WI7 live carrier（`not-run(host-unavailable)`），本计划不落。**规范化 schema 对照 = 宿主注入闭包**（真实建库与 INFORMATION_SCHEMA 投影由套件 runner/宿主承载，MoonBit 侧不冒充数据库、不重造 H2）。

**排除（adjudicated exclusions）**：上游 before-image 捕获/补偿（`api/BeforeImage*`、`core/*Compensat*`）、batch job（`core/BatchJob*`）、锁族（`core/*Lock*`）、ledger upgrade/residue repair、baseline/rollback/repair/info/upgrade-ledger 命令族、startup initializer（`initialize/DbMigrationStartupInitializer.java`）、`nop-orm-migration` 编排（WI7 裁决）、precondition 执行器族（依赖真实连接，宿主裁决）——均不在本计划投影范围；仅投影上述 6 族的可观察纯逻辑面。

**工作量裁决（closed）**：单一 work item WI3、单一计划、两阶段（Phase 1 契约+证据+全树验证；Phase 2 复审收口），符合 plan 纪律，不再拆分。

## Phase 1 — 迁移契约 + 证据 + 全树验证

Targets: `modules/nop-dbtool/src/migration/**`, owner doc 状态同步, 本计划

- [x] Add: 在 `modules/nop-dbtool/src/migration` 落 gen-migration 差分（消费 WI2 `diff_models`/`DiffOp`）/migration.xml schema 与 serializer/version comparator 与 changeset 排序/migrate-plan-validate 三命令语义投影（`--locations`/query-space）/`nop.db.migration.*` 键接线（复用 nop-config 拒绝面）/历史表投影/失败码映射 + `cli.migrate.h2` 通道契约证据测试族（宿主注入闭包承载规范化对照）+ README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行：wasm `Total tests: 2042, passed: 2042, failed: 0.` / wasm-gc `Total tests: 2003, passed: 1999, failed: 0, unsupported: 4.` / js `Total tests: 2005, passed: 2005, failed: 0.` / native `Total tests: 2047, passed: 2045, failed: 0, unsupported: 2.`）；`node tools/check-test-counts.mjs 2042,2003,2005,2047` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 迁移契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-ndb3-1-1 exit=0 payload=aa78424640844d3d55e1461cf4d4d42060282e4ef49bb21c797cbc1846f99fc6
- pass moon-check-all exec-ndb3-1-2 exit=0 payload=aa78424640844d3d55e1461cf4d4d42060282e4ef49bb21c797cbc1846f99fc6
- pass moon-fmt exec-ndb3-1-3 exit=0 payload=aa78424640844d3d55e1461cf4d4d42060282e4ef49bb21c797cbc1846f99fc6
- pass moon-test-all exec-ndb3-1-4 exit=0 payload=aa78424640844d3d55e1461cf4d4d42060282e4ef49bb21c797cbc1846f99fc6
- pass moon-test-member exec-ndb3-1-5 exit=0 payload=aa78424640844d3d55e1461cf4d4d42060282e4ef49bb21c797cbc1846f99fc6
- pass moon-info exec-ndb3-1-6 exit=0 payload=aa78424640844d3d55e1461cf4d4d42060282e4ef49bb21c797cbc1846f99fc6
- pass age-docs exec-ndb3-1-7 exit=0 payload=aa78424640844d3d55e1461cf4d4d42060282e4ef49bb21c797cbc1846f99fc6
- pass plan-check exec-ndb3-1-8 exit=0 payload=aa78424640844d3d55e1461cf4d4d42060282e4ef49bb21c797cbc1846f99fc6

## Independence Record

- Plan author: lead · Plan review: ndb3-plan-reviewer · Executor: ndb3-executor · 复审: ndb3-reverifier · Closure audit: ndb3-closure-auditor（互异、冷启动；与 ndb2/ndsl3/norm2/norm1/nsr1/neng1/ndsl2/ndb1/ndsl1/npar 全部互异）

## Draft Review Record

- dispatch review #review-20261229-7300-wi3-db-migration-compat-plan-1-3d9c17ab to ndb3-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-7300-wi3-db-migration-compat-plan-1-3d9c17ab
    - 冷启动复核：上游 pin `5b0e96c` 验证为 HEAD 祖先；六语义族逐文件锚定（gen-migration=MigrationChangeGenerator/CliGenMigrationCommand、migration.xml/version comparator=MigrationVersionComparator/DbMigrationModel/MigrationFileScanner、三命令=CliDbMigration{Migrate,Plan,Validate}+AbstractDbMigrationCommand/DbMigrationOptions、配置键=MigrationEntryConfig L52–L65 复用 nop-config `boot_rejections`/`runtime_rejection` 拒绝面、历史表=MigrationLedgerModel/`nop_db_migration_history`、失败行为=DbMigrationExitCodes/DbMigrationErrors）；DELIVERED(meta+sync)=WI4 面不重做，真实 residue=全迁移面缺省；落位=扩展 `modules/nop-dbtool` 新包 `src/migration`（`<评审定模块>` 占位已替换）；`cli.migrate.h2` §b.2 H2-only、其余方言=WI5/WI7 live carrier、规范化对照=宿主注入闭包；排除族与单 WI 两阶段边界 closed；键 ndb3-* 与 ndb2/ndsl3/norm2/norm1/nsr1/neng1/ndsl2/ndb1/ndsl1/npar 五向互异（Independence Record 在案）。

## Execution

- Executor: ndb3-executor

- 2026-12-29：Phase 1 执行（冷启动独立）。DELTA ONLY：`modules/nop-dbtool` 新增包 `src/migration`（7 生产文件 + 证据测试族 `migration_wbtest.mbt` 22 test 块 + moon.pkg + 包 README），既有 `src/meta`/`src/sync`（WI4 侧面）零触碰；`moon.mod` additive 一行 `entropy-cloud/nop-config@0.1.0`（15 键接线复用 nop-config/source 拒绝面所需——`TypedConfigVar::check`/`boot_rejections`/`runtime_rejection` + `ERR_CONFIG_VALUE_NOT_ALLOW_LIST`/`ERR_CONFIG_VALUE_TYPE_NOT_SAME_AS_DEFINED` 常量，零校验器重实现）；module README 包布局行/INV×3/README×3/依赖行（nop-dao 不 import 维持、nop-orm-model 不反向依赖裁决行）同步。六语义族逐文件锚（pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 亲验在 checkout `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`）：①gen-migration=`generate_migration`（表 create/drop 由 `@ddl.diff_models` AddTable/DropTable 驱动 + 列族 ColumnRenamePairing 逐句投影：propId 唯一索引/类型兼容不收缩/propId 集相等门/mass-rename 阈值 ceil(min/2)、旗标行逐字、rename 从 add/drop 集移除后发布终集、alter 五差位逐位置位，永不连库）；②version comparator=`compare_versions`/`sort_migration_versions`（语义版本逐段数值比较绕开平台 String 长度优先序、versioned 前 repeatable 后 null 最小、包内插入排序 lesson-14）；③migration.xml=`DbMigrationModel` 封闭六 change 族 + `to_migration_xml` 确定性 serializer（x:schema/author/description 逐字）；④三命令=`run_migration_command`（prepare exact-string 门/逐 querySpace 注入引擎闭包/fail-fast 短路/merge 保最烈/`failure_doc_json` M6 固定键序 schemaVersion=1 + validate exit 0/1/3 语义）；⑤15 键=MigrationEntryConfig L52–65 逐字常量+默认值+exact-string 使能门+归一 querySpaces/locations+严格枚举白名单拒绝；⑥历史表=三表名/实体名/必需属性 14+15+9 校验响亮 + `NopDbMigrationHistory` 行投影 + `MigrationHistoryManager` version 键查询/幂等覆盖；失败码=0/1/USAGE=2/REPAIR_REQUIRED=3 + repair 集 {migration-dirty, compensation-failed} + `exit_code_for`/`merge_exit`；`cli.migrate.h2` §b.2=base 前缀（wi14-0.6.0→wi14）/四段链条 step 计划/`project_normalized_schema` 台账行剔除闭包投影/`not-run(host-unavailable)` carrier 词面——真实建库/INFORMATION_SCHEMA/H2 = 宿主注入闭包，零冒充。偏差：①`moon.mod` additive nop-config import（超初步 touch surface 一项，nsr1/ndsl3 先例同形）；②`docs/architecture/nop-moonbit-module-map.md` 未同步（lead touch surface 钉定为 modules/nop-dbtool/** + plan + log，归收口轮）；③ColumnRenamePairing 属 pin 树 nop-dbtool-core（非 nop-db-migration），按裁决第 1 族同窗投影并在包 README 登记。门禁实测：`moon check --deny-warn`/`--target all` exit 0；`moon fmt --check` 首轮红（新文件未格式化）→ `moon fmt` 后复跑 exit 0；`moon test --target all`——wasm 2042/2042 · wasm-gc 2003=1999+4 · js 2005/2005 · native 2047=2045+2（对计划基线 1999/1960=1956+4/1962/2004=2002+2 均匀 +43，零回退零失败）；`check-test-counts 2042,2003,2005,2047` exit 0；成员级 nop-dbtool `moon test --target all` 四后端绿；`moon info` 再生 migration 包 mbti（gitignore 生成物）幂等零 tracked diff；age-docs 三检 exit 0；Phase 2 复审未自签——归 ndb3-reverifier。未 commit（交付归 coordinator）。


- 2026-12-29：复审 pass #reverify-ndb3-reverifier-1-66e0e712（ndb3-reverifier 冷启动独立，零编辑）：六族逐文件对账上游 pin 亲验全 pass（version comparator 语义等价+2>10 向量；gen-migration 消费 WI2 diff_models+ColumnRenamePairing 投影逐句吻合+旗标行词面逐字+纯函数零 I/O；migration.xml 封闭六族+确定性 id 前缀逐字；三命令 prepare 门/逐 querySpace/fail-fast/merge 保最烈/failure_doc M6 键序；exit 码+repair 集逐字；15 键逐字+零重实现亲验——四拒绝面全委托 nop-config mbti 在案 grep 零自写校验器；ledger 三表+14+15+9 属性清单逐字+历史行幂等；channel §b.2 逐项）；偏差①-③成立（module-map 未同步归收口轮承载=已裁决项）；substance 22 块真实断言；门禁全复跑 exit 0（2042/2003=1999+4/2005/2047=2045+2 含 neng2 +21、member、info 零 diff、counts、receipt-format、log-order）；snapshot 复现 payload=66e0e7120332e4ce8432bfc08f81ab8bb3a66886307a1fd0a58128ffbaeacd38 base=c636f44（分歧=base 移动+plan 回执自引/log neng2+10 行，12 payload 文件与 c636f44 逐字节一致——**交付内容已随 c636f44 落盘（tick commit 扫入，形态偏差登记）**）
## Closure
- dispatch audit #audit-ndb3-closure-auditor-1-aa784246 to ndb3-closure-auditor
- accepted #audit-ndb3-closure-auditor-1-aa784246: 2026-12-29 WI3 迁移生成与执行语义兼容 冷启动独立收口审计 pass（ndb3-closure-auditor 冷启动零编辑，五方互异，HEAD c636f44）：snapshot 14 声明路径复现 payload=aa78424640844d3d55e1461cf4d4d42060282e4ef49bb21c797cbc1846f99fc6 base=c636f44b767539f8d6190b3b4dda541a4c878f6b（审计者在内存定点验证 stamp 后 digest 不变=收口规范化提交的稳定定点；30cb1ac8 为执行时值、66e0e712 为复审时值——base 移动+共享文档面漂移链在案，lesson-10 renewal）；实质抽检全 pass（version.mbt 数值分段 semver 2>10 向量冻结 wbtest:57-58+null 最小/versioned 先于 repeatable+插入排序 lesson-14；gen.mbt 消费 WI2 diff_models AddTable/DropTable+ColumnRenamePairing propId 唯一/集合相等门/mass-rename ceil(min/2)/发布前移除 rename+零 I/O；config.mbt 15 键逐字+拒绝全委托 nop-config（TypedConfigVar/boot_rejections/runtime_rejection+ERR_CONFIG_VALUE_NOT_ALLOW_LIST/ERR_CONFIG_VALUE_TYPE_NOT_SAME_AS_DEFINED）grep 零自写校验器；ledger.mbt 三表逐字+14+15+9 必需属性响亮+幂等 version 键覆盖；channel.mbt §b.2 h2-only+not-run(host-unavailable) 词面+NOP_DB_MIGRATION% 剔除+宿主闭包）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-ndb3-reverifier-1-66e0e712 含漂移归因+形态偏差登记、Executor 行、Independence 五方、log WI3 节、check-plan-receipt-format exit 0）；复跑 moon check --deny-warn/scoped fmt/age-docs 三检 exit 0、nop-dbtool js 2005/2005（含 migration 22 块）；**形态偏差登记**：交付内容已随 c636f44 落盘（tick 扫入），本规范化提交承载收口回执（commit-plan --commit 因内容已提交不可用）。roadmap WI3 勾选 post-normalization（payload 外）。 payload=aa78424640844d3d55e1461cf4d4d42060282e4ef49bb21c797cbc1846f99fc6 ownership=whole-files



## Deferred But Adjudicated

（真实建库 → 宿主；H2 以外 live migrate → WI5/WI7 live carrier；其它 surface driver → 各自 WI）
