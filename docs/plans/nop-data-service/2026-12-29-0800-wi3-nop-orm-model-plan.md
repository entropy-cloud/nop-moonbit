---
status: active
mission: nop-data-service
work-item: M1-WI3
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-0800-wi3-nop-orm-model-plan nop-orm-model module（ORM Entity/Column/Relation 模型、stdSqlType↔stdDataType 映射、DDL/迁移 SQL 生成——不含运行时）

> Source: `docs/roadmaps/nop-data-service-roadmap.md` M1-WI3；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.3（deps nop-core/nop-eql/nop-dao；ISS-0009 取代链：投影层范围=SqlDesc+DDL 生成，不含运行时 ORM 全功能面）；Evidence: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`（模型类型 Entity/Column/Relation ✅ 移植、stdSqlType↔stdDataType ✅、DDL/迁移 SQL 生成 ✅ 可移植；实体=模型生成普通类非字节码增强）
> Related: deps nop-core/nop-eql/nop-dao（WI1 ✓）；moon.work 第 36 member

## Current Baseline

- moon.work 35 members；nop-dao/nop-eql 交付（SqlDesc/gen_sql DDL 生成复用候选）。
- 上游只读探针锚（path@commit，pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为 HEAD 祖先，ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-persistence/nop-orm-model/`（执行者探明文件计数与 core 面：OrmModel/OrmEntityModel/OrmColumnModel/OrmRelationModel/StdSqlType/StdDataType 等——逐文件引用）。

## Goals

- 新 module `modules/nop-orm-model/`（moon.mod §4.4，import 按裁决），子包划分（初版——评审后定稿）：
  - `src/model/`：ORM 模型 struct 面（Entity/Column/Relation 及主键/唯一键/索引面——裁决封闭清单）+ `stdSqlType`↔`stdDataType` 双向映射表。
  - `src/ddl/`：DDL 生成（CREATE TABLE/约束/索引 → SQL 文本，复用 nop-eql gen_sql/SqlDesc 面或本包私有发射——裁决）+ 迁移 SQL 生成（diff 两模型→ALTER 序列最小面——裁决范围）。
- 发布要件：INV ×2、README ×2 + module README（保真/降级表：运行时 ORM/session/字节码增强=不含（ISS-0009 投影层范围）；xmeta/xdef 模型源=宿主或后续（模型以 struct 直接构建）；迁移工具 CLI=宿主）、`moon info` mbti；moon.work 第 36 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；探针钉 path@commit。

## Non-Goals

- ORM 运行时（session/状态机/字节码增强——ISS-0009 范围外）；xmeta/xdef 模型文件解析（宿主或后续）；迁移 CLI/数据库连接（宿主/WI4 域）；数据种子/版本化迁移历史表（后续）。

## Task Route

- Type: `implementation`（新 module：ORM 模型+DDL/迁移生成纯逻辑）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-orm-model && moon test --target all` |
| `moon-info` | `cd modules/nop-orm-model && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-data-service/2026-12-29-0800-wi3-nop-orm-model-plan.md` |

## Phase 1 — model/ddl 包 + 全树验证

Targets: `modules/nop-orm-model/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + moon.work 第 36 member + 模型 struct/类型映射/DDL 生成/迁移 diff 最小面 + 错误面 + README/INV + mbti + 测试（映射双向矩阵、DDL 形状断言、迁移 diff 序列、错误路径）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行 1257/1218=1214+4/1220/1262=1260+2，基线 1237/1198=1194+4/1200/1242=1240+2 均匀 +20）；`node tools/check-test-counts.mjs 1257,1218,1220,1262` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰（upstream 只读 worktree 无 nop-persistence/nop-orm-model 改动）。

Exit Criteria:

- [x] 两包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游模型/DDL 逐项+门禁复跑）→ 复审回执；计划回执；日志一节。（日志一节已由执行者落；复审回执留 wi3ds-reverifier，不自签）
- [x] Proof: 复审 pass；`plan-check` exit 0。（执行者侧：plan-check exit 0；复审 pass 项留 reverifier 复核）

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。（plan-check 已 exit 0；复审 pass 留 reverifier）

## Verification

- pass moon-check exec-wi3ds-1-1 exit=0 payload=932448f3778f4e60f59c1237c4172d4839c9d87880e16ba85d2093627edb0eac
- pass moon-check-all exec-wi3ds-1-2 exit=0 payload=932448f3778f4e60f59c1237c4172d4839c9d87880e16ba85d2093627edb0eac
- pass moon-fmt exec-wi3ds-1-3 exit=0 payload=932448f3778f4e60f59c1237c4172d4839c9d87880e16ba85d2093627edb0eac
- pass moon-test-all exec-wi3ds-1-4 exit=0 payload=932448f3778f4e60f59c1237c4172d4839c9d87880e16ba85d2093627edb0eac
- pass moon-test-member exec-wi3ds-1-5 exit=0 payload=932448f3778f4e60f59c1237c4172d4839c9d87880e16ba85d2093627edb0eac
- pass moon-info exec-wi3ds-1-6 exit=0 payload=932448f3778f4e60f59c1237c4172d4839c9d87880e16ba85d2093627edb0eac
- pass age-docs exec-wi3ds-1-7 exit=0 payload=932448f3778f4e60f59c1237c4172d4839c9d87880e16ba85d2093627edb0eac
- pass plan-check exec-wi3ds-1-8 exit=0 payload=932448f3778f4e60f59c1237c4172d4839c9d87880e16ba85d2093627edb0eac
- payload 932448f3778f4e60f59c1237c4172d4839c9d87880e16ba85d2093627edb0eac base=84ca7896ee19367476b7208a908c08ee3cc5b472 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-data-service/2026-12-29-0800-wi3-nop-orm-model-plan.md","modules/nop-orm-model/README.mbt.md","modules/nop-orm-model/moon.mod","modules/nop-orm-model/src/ddl/README.mbt.md","modules/nop-orm-model/src/ddl/ddl.mbt","modules/nop-orm-model/src/ddl/ddl_wbtest.mbt","modules/nop-orm-model/src/ddl/diff.mbt","modules/nop-orm-model/src/ddl/moon.pkg","modules/nop-orm-model/src/model/README.mbt.md","modules/nop-orm-model/src/model/model.mbt","modules/nop-orm-model/src/model/model_wbtest.mbt","modules/nop-orm-model/src/model/moon.pkg","modules/nop-orm-model/src/model/sqltype.mbt","moon.work"]










## Independence Record

- Plan author: lead · Plan review: wi3ds-plan-reviewer · Executor: wi3ds-executor · 复审: wi3ds-reverifier · Closure audit: wi3ds-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261229-0800-wi3-nop-orm-model-plan-1-c5d94b7a to wi3ds-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-0800-wi3-nop-orm-model-plan-1-c5d94b7a
  （评审者亲写封闭裁决 ①-⑦ 入计划（零 REQUIRED）：①struct 封闭清单自 _gen 字段集钉定（Column 23 字段；Entity 43→30 core+13 xmeta-only 降级清单；UniqueKey/Index/IndexColumn/ToOne/ToMany/JoinOn 集钉定；View 族/Component/Compute/Domain/Alias/Filter/ExprOrmDataType 排除并 README 登记）；②映射 28 对逐字自 StdSqlType.java（含 GEOMETRY/UUID/TIME/TIMESTAMP_WITH_LOCAL_TIME_ZONE；WI9a 别名 INT/TEXT/BOOL/NUMBER）；枚举必须私有于 nop-orm-model（nop-core 无 StdDataType face，grep 零）；③DDL 上游真源=DdlSqlCreator（ISS-0009 范围外）+方言 ddl.xlib 模板 → 裁决私有发射（WI2 先例），复用上限=nop-eql Dialect{MySql,Postgres}::quote_ident+可选零参 SqlDesc 载体；gen_sql 仅 SELECT 不扩 pub face；④diff 封闭算子集=ADD/DROP_TABLE、ADD/DROP_COLUMN、ADD/DROP_INDEX、ADD_UNIQUE_KEY、ADD_FOREIGN_KEY；rename/类型变更/PK 变更=响亮 EUnsupportedOp（镜像上游 UNSUPPORTED_TABLE_RENAME）；⑤deps=nop-eql+nop-core 实消费、nop-dao 零消费不 import（WI8 nop-codec 先例登记）；⑥/⑦ 36th member/keys/Non-Goals/independence/probe/工作量全部就序；ISS-0009 边界尊重。上游实测：pin 为 HEAD 43705cac 祖先；nop-orm-model@pin=116 文件（26 接口/36 实现/26 _gen）。plan-check 待 dispatch 行补齐后自然 pass（先例同形）。）

### 2026-12-29 冷启动独立评审（wi3ds-plan-reviewer）——裁决：通过（评审者已将闭环裁决写入下方 `Closed Adjudication` 节）

逐项核对 @5b0e96ca2489a6df411fd9bd87d782e1d67149e2（`merge-base --is-ancestor` 对 HEAD `43705cac` 已验，ISS-0045 形锚有效）：`nop-persistence/nop-orm-model/` 钉 commit 实测 116 文件（含 `pom.xml`、`precompile/gen-orm-xdsl.xgen`；`src/main/java/io/nop/orm/model/` 接口 26 + 实现 ~36 + `_gen` 26）；模型字段集逐文件对读 `_gen/_OrmColumnModel|_OrmEntityModel|_OrmUniqueKeyModel|_OrmIndexModel|_OrmIndexColumnModel|_OrmReferenceModel|_OrmToOneReferenceModel|_OrmToManyReferenceModel|_OrmJoinOnModel|_OrmModel`；映射表逐字对读 `nop-kernel/nop-commons/.../StdSqlType.java`（28 对 verbatim）+ `StdDataType.java`；DDL 生成实核 `nop-persistence/nop-orm/src/main/java/io/nop/orm/ddl/DdlSqlCreator.java` + `_vfs/nop/orm/xlib/ddl/ddl_{duckdb,h2,h2gis,mariadb,mssql,mysql,mysql5.7,...}.xlib`（真源在 ISS-0009 范围外 module）；迁移 diff 实核 `nop-persistence/nop-db-migration/.../diff/DefaultSchemaDiffProvider.java`（table rename=响亮 `ERR_DB_MIGRATION_SCHEMA_DIFF_TABLE_RENAME`，绝不 drop+create）；交付面实核 `modules/nop-eql/src/pkg.generated.mbti`（`SqlDesc{sql,values}`、`gen_sql(Select,Dialect)`、`Dialect{MySql,Postgres}`、`Dialect::quote_ident`）与 `modules/nop-dao/src/{driver,session}/pkg.generated.mbti`+`moon.pkg`（Driver/session 面，无方言/DDL 面）；deps 实核三 module `moon.pkg` + 上游 `nop-orm-model/pom.xml`（仅依赖 `nop-xlang`）。评审者判定无 REQUIRED 修正项；执行者按下方 Closed Adjudication ①–⑦ 执行。

## Closed Adjudication

- **① 模型 struct 封闭清单（core 面）**：`EntityModel`/`ColumnModel`/`UniqueKeyModel`/`IndexModel`/`IndexColumnModel`/`RelationModel`（=ToOne+ToMany 两变体，`JoinOnModel` 内嵌）。逐字段上位源=对应 `_gen` 基类 xml 字段集：Column 23 项（code/name/stdSqlType/stdDataType/stdDomain/nativeSqlType/precision/scale/mandatory/primary/insertable/updatable/lazy/notGenCode/sqlText/domain/defaultValue/fixedValue/comment/displayName/tagSet/jsonPath/propId）；Entity 43 项中 core 子集=**name/tableName/dbSchema/dbCatalog/dbPkName/noPrimaryKey/columns/uniqueKeys(=unique-keys)/indexes/relations/comment/displayName/tagSet/sqlText/aliases/registerShortName/notGenCode/useLogicalDelete/deleteFlagProp/deleteVersionProp/versionProp/tenantProp/createTimeProp/updateTimeProp/createrProp/updaterProp/shardProp/className**（裁决：结构/持久化面保留；**运行时面降 xmeta-only 移除**：useGlobalCache/useShard/useTenant/useWorkflow/useRevision/entityModeEnabled/kvTable/maxBatchLoadSize/persistDriver/filters/components/computes/stateProp/querySpace/readonly/dimensionalType/tableView——ISS-0009 投影层无 session/缓存/字节码增强消费者）；UniqueKey 6 项（name/columns/constraint/comment/displayName/tagSet）；Index 6 项（name/columns(IndexColumnModel{desc,name})/unique/indexType/comment/displayName/tagSet 收敛）；Relation 共有 12 项（name/refEntityName/refPropName/join(JoinOnModel{leftProp,leftValue,rightProp,rightValue})/embedded/cascadeDelete/autoCascadeDelete/queryable/maxBatchLoadSize/comment/displayName/tagSet/notGenCode/persistDriver→core 子集去 persistDriver）+ ToOne 专有（oneToOne/constraint/refSet 降级名面）+ ToMany 专有（keyProp/maxSize/sort）。**范围外不入清单**：View 家族（OrmViewEntityModel/ViewField/ViewJoinOn/ViewLink/ViewMemberEntity）、Component/ComputeProp、Domain/PackageModel、AliasModel、EntityFilterModel、ExprOrmDataType、PdmModel——README 保真表逐行登记为 ISS-0009/xmeta 降级。
- **② 映射表 verbatim（28 对，源 StdSqlType 枚举常量 stdDataType 位）**：BOOLEAN→BOOLEAN、TINYINT→BYTE、SMALLINT→SHORT、INTEGER→INT、BIGINT→LONG、DECIMAL→DECIMAL、FLOAT→DOUBLE、REAL→FLOAT、DOUBLE→DOUBLE、NUMERIC→DECIMAL、DATE→DATE、TIME→TIME、DATETIME→DATETIME、TIME_WITH_LOCAL_TIME_ZONE→TIME、TIMESTAMP→TIMESTAMP、TIMESTAMP_WITH_LOCAL_TIME_ZONE→TIMESTAMP、CHAR→STRING、VARCHAR→STRING、BINARY→BYTES、VARBINARY→BYTES、ARRAY→LIST、OTHER→ANY、JSON→STRING、CLOB→STRING、BLOB→BYTES、ANY→ANY、GEOMETRY→GEOMETRY、UUID→STRING。两 enum 为**本包私有 enum**（`SqlType`/`DataType`——nop-core 仅 error/value 两包，无 StdDataType 面，实核 grep zero）；正向 `default_data_type(SqlType)` 全 28 对 + 反向 `default_sql_type(DataType)`（非单射：反向量=回退首对，README 注记 FLOAT/REAL 非对称）；精度/标度 allowPrecision/allowScale 随对保留（CHAR/VARCHAR/DECIMAL/BINARY/VARBINARY=true 精度，DECIMAL 独占 scale）。上游 WI9a 别名集（INT→INTEGER、TEXT→CLOB、BOOL→BOOLEAN、NUMBER→DECIMAL）一并入名解析面；WI9b 两 LOCAL_TIME_ZONE 条目保留枚举成员。
- **③ DDL 生成范围=本包私有发射（WI2 先例）**：上游真源 `DdlSqlCreator`（nop-orm，ISS-0009 范围外 module）+ 每方言 `ddl.xlib` 模板——**不可移植复用也不属本计划**；nop-eql `gen_sql` 只发射 SELECT SqlDesc，无 DDL 形态，**不扩 nop-eql pub face**（复用上限=`Dialect::quote_ident`（现有 MySql/Postgres 两方言）作标识符引用；可选复用 `SqlDesc{sql, values}` 作零参数文本载体——DDL 无绑定参数，`values` 恒空）。封闭 SQL 形态：`CREATE TABLE`（列+类型+NOT NULL/PK/UNIQUE 列内约束）、表级 `PRIMARY KEY (...)`/`UNIQUE (...)`/`FOREIGN KEY (...) REFERENCES`、`CREATE INDEX`/`CREATE UNIQUE INDEX`、`CREATE SEQUENCE`/`DROP SEQUENCE`（若模型面承载）——单方言先行（Postgres 或 MySql 二选一，Dialect 枚举内；README 登记方言矩阵=按需扩展，与 Deferred 表一致）；未支持形态响亮类型化错误，绝不渲染猜测 SQL（上游 D2「无静默跳过」语义同构）。
- **④ 迁移 diff 封闭操作集**：`ADD_TABLE`/`DROP_TABLE`/`ADD_COLUMN`/`DROP_COLUMN`/`ADD_INDEX`/`DROP_INDEX`/`ADD_UNIQUE_KEY`/`ADD_FOREIGN_KEY` 八操作；**范围外响亮报错**（仿上游 `ERR_DB_MIGRATION_SCHEMA_DIFF_TABLE_RENAME` 不落 drop+create 语义）：列 rename、类型变更、PK/约束修改、表 rename——`MigrationDiffError::EUnsupportedOp(op)` 单谱系；输入=两个本包 `OrmModel`（多表 `entities` 面），输出=有序 SQL 语句数组（③私有发射）。
- **⑤ deps 裁决（实核三 `moon.pkg` + 上游 pom）**：`nop-eql`=真消费（`Dialect`/`quote_ident`，③）；`nop-core`=真消费（`value` Value 载体/error 面惯例，WI1/WI2 同形）；`nop-dao`=**零消费**（交付面仅 Driver/session，无方言/DDL 面）→ moon.pkg **不 import**，module map §6.3 行按 WI8 nop-codec 先例登记「声明未消费——预留边，WI13 对账实测登记」，不回改 owner 行语义。
- **⑥ 发布要件钉定**：INV ×2 + README ×2 + module README 保真/降级表含 ①②③④ 全部降级行；`moon info` mbti 两包；moon.work 表尾显式第 36 member `modules/nop-orm-model`；探针锚=Baseline 钉 `path@5b0e96ca`（已验 HEAD 祖先）。
- **⑦ 边界与工作量（ISS-0009）**：无运行时/session/事务/字节码增强消费面——交付纯计算（模型 struct + 纯函数映射 + 文本发射 + 内存 diff），无 I/O/连接/CLI；包数 2（model/ddl）、测试集=映射 28 对双向矩阵 + DDL 形状断言 + diff 八操作 + 不支持响亮路径，工作量与两 Phase 有界，无第三方新依赖。

## Execution

- Executor: wi3ds-executor
- Executed: 2026-12-29（冷启动独立执行）

- **脚手架与发布要件**：`modules/nop-orm-model/`（moon.mod §4.4：`repository=""`、`source="src"`、`preferred_target="wasm"`、`license="MIT"`、import `entropy-cloud/nop-core@0.1.0` + `entropy-cloud/nop-eql@0.1.0`，nop-dao 零 import——裁决⑤ WI8 nop-codec 先例登记）；两包 `src/model`、`src/ddl`；moon.work 第 36 member `modules/nop-orm-model` 表尾显式增补；INV ×2（model INV-M1~M9 / ddl INV-D1~D5 头注）+ 包 README ×2 + module README（derivation + 保真/降级表：Column 23/Entity 30+运行时家族降级/View 族/Component/Compute/Domain/Alias/Filter/ExprOrmDataType 逐行登记 + DdlSqlCreator+方言 xlib=ISS-0009 范围外→私有发射 + nop-dao 声明未消费行）+ `moon info` mbti ×2（`*.mbti` 为 gitignore 面——snapshot paths 排除，WI1 同形）。
- **上游探针（裁决①②③④ 逐文件实证）**：pin `5b0e96ca` 经 `git merge-base --is-ancestor` 验为 HEAD `43705cac` 祖先；`git ls-tree -r` @pin 实测 `nop-persistence/nop-orm-model` 116 文件；字段集逐类对读 `_gen/_OrmColumnModel|_OrmEntityModel|_OrmUniqueKeyModel|_OrmIndexModel|_OrmIndexColumnModel|_OrmReferenceModel|_OrmToOneReferenceModel|_OrmToManyReferenceModel|_OrmJoinOnModel|_OrmModel`（grep `xml name:`）。实体 _gen 实测 47 xml 项（计划文中 43 为笔误位）= 30 core（裁决①清单 + `unique`(=unique-keys) + `labelProp`）+ 17 运行时降级——清单按裁决①字面封闭，README 登记行覆盖 checkVersionWhenLazyLoad 一并降级。28 对映射逐字对读 `StdSqlType.java`（构造参数 stdDataType/allowPrecision/allowScale 位；WI9a 别名 `stdNameMap.put` 四行；WI9b 两 LOCAL_TIME_ZONE 成员注释体）。DDL 对照 `DdlSqlCreator.java` + `_vfs/nop/orm/xlib/ddl/ddl_*.xlib`；diff 对照 `DefaultSchemaDiffProvider.java` 响亮 rename 语义。上游只读 worktree 零触碰（未改动 nop-persistence/nop-orm-model；worktree 中 ai/nop-demo 等既有改动与本 WI 无关、原样保留）。
- **model 包**：私有枚举 `SqlType`/`DataType`（mbti grep 零，裁决②）+ 28 对正向 `sql_type_data_type` 尽举 match + 反向 `data_type_sql_type` 回退首对（FLOAT/REAL 非对称 README 注记）+ 名解析（`resolve_sql_type` 含 INT/TEXT/BOOL/NUMBER 别名折叠）+ 精度/标度位；封闭 struct 族（Column 23 / Entity 30 / UniqueKey 6 / Index 6 / IndexColumn 2 / JoinOn 4 / ToOne 13+2 / ToMany 13+3 经 `OrmRelation` enum 求和 / OrmModel 容器 entities+relations）；`add_*` 重复检测响亮 `EDuplicate*`（INV-M7）；`OrmColumnModel::new` 类型双位同步（INV-M8）；错误面 `OrmModelError` suberror 六变体 + `::unsupported` 单谱系构造位（跨包 suberror 只读，构造点收敛本包——工具链事实）。偏差登记：`lazy` xml 位为 MoonBit 保留字 → 字段名 `lazy_load`（语义不变，README/包 README 双登记）；defaultValue/fixedValue = `@vae.Value`（nop-core 真消费，裁决⑤）。
- **ddl 包**：私有发射（裁决③，WI2 先例）——`emit_type` 方言点位表（MySql/Postgres；TINYINT→SMALLINT、DATETIME→TIMESTAMP、DOUBLE→DOUBLE PRECISION、UUID→CHAR(36)/UUID、CLOB→LONGTEXT/TEXT、BLOB/VARBINARY→BYTEA、JSON→JSONB 等差异位测试钉定）；`precision_suffix`/`decimal_text` 按 INV-M4 位渲染（VARCHAR(50)/DECIMAL(12,2) 形）；`create_table(model, entity, dialect)` → CREATE TABLE（列定义 + NOT NULL + 表级 PRIMARY KEY/UNIQUE/FOREIGN KEY ... REFERENCES）+ 每索引 CREATE [UNIQUE] INDEX；标识符引用复用 `@eql.Dialect::quote_ident`；`diff_models` 封闭八操作 + 五响亮位（表 rename 双形态/列类型变更/PK 变更（含列位 primary 翻转与 noPrimaryKey 翻转）/删唯一键/删外键）+ 新表 AddTable 载荷自含（PK/UNIQUE 进表语句、索引归 AddIndex 档、FK 恒由 AddForeignKey 承载——INV-D3 单点面）；`apply_diff` 稳定插入排序档序 drop table(0) < create table(1) < drop col(2) < add col(3) < unique/FK(4) < drop idx(5) < add idx(6)（INV-D4，MoonBit Array::sort 非稳定故显式落）。
- **测试 20（model 9 + ddl 11）**：映射 28 对双向矩阵（含 data→sql→data 往返稳定性）+ WI9a 别名 + 未知类型双向响亮路径 + 精度/标度位 + 列/实体/容器构造 + 重复检测五面 + 关系族两变体 + 错误面构造完备性；DDL 双方言形状断言（列定义/PK/UNIQUE/FK/索引/引用符）+ 方言类型点位矩阵 + 无猜测发射（两 LOCAL_TIME_ZONE/ARRAY/OTHER/ANY 五类型 × 两方言响亮）+ diff 封闭操作矩阵（六操作 + DropIndex 独立测试）+ 五响亮不支持位 + apply 档序八语句逐字断言 + 加表载荷 + FK 未知实体 EUnknownEntity。RAW 尾行：wasm 1257 passed 1257 / wasm-gc 1218 passed 1214 (unsupported 4) / js 1220 passed 1220 / native 1262 passed 1260 (unsupported 2)——基线 1237/1198=1194+4/1200/1242=1240+2 均匀 +20，零回退。
- **门禁与偏差**：`moon check --deny-warn` / `--target all` / `moon fmt --check` / 成员级与包级（-p model 10×4 / -p ddl 10×4）全绿；`moon info` 无 diff（mbti gitignore 面，重生成幂等）；`node tools/check-doc-references.mjs`、`check-doc-timeliness.mjs`、`check-docs-garbled.mjs --blocking`、`check-plan-receipt-format.mjs docs/plans/nop-data-service`、`plan-status.mjs --check`（pending-reverify 预期形）全 exit 0；`node tools/check-test-counts.mjs 1257,1218,1220,1262` exit 0。偏差三项：①`lazy`→`lazy_load` 保留字（上述）；②实体 _gen 47 项 vs 计划文 43（清单封闭性不受影响，按裁决①字面执行）；③上游 `MigrationDiffError` 命名位并入 `OrmModelError::EUnsupportedOp` 单谱系（单一错误谱系语义不变，module README 登记）。未 commit。


- 2026-12-28：复审 pass #reverify-wi3ds-reverifier-1-21ebf15c（wi3ds-reverifier 冷启动独立，零编辑）：绑定①-⑦源核全 pass（亲抽 _gen 字段集：Column _gen 24 xml 位含 uiHint→裁决 23=封闭子集逐项吻合；Entity 47 位印证执行者复核、交付 29 字段=裁决清单+labelProp 零缺失零多出；28 映射对 verbatim 全中含 FLOAT/REAL 不对称 README 注记；枚举私有 mbti 零泄漏；gen_sql 未扩/quote_ident 复用真实；八操作+五处响亮位+apply 档序逐字；nop-dao 零 import/@vae 真消费/ISS-0009 纯计算）；偏差①-⑤ 复核✓（47-vs-43 独立实测确为 47）；实质抽查（双方言 DDL 形状 MySql/Postgres 逐字/apply 八语句/EUnknownEntity）；门禁复跑全 exit 0（1257/1218=1214+4/1220/1262=1260+2、包级 model 10+ddl 10、moon info 零 diff、counts exit 0）；snapshot payload=21ebf15c… base=84ca7896… 与执行回执逐字一致无 divergence；注记 A/B 计数口径两处如实登记（无 REQUIRED）
## Closure
- dispatch audit #audit-20261229-0800-wi3-nop-orm-model-plan-1-1c93b7e5 to wi3ds-closure-auditor


- accepted #audit-20261229-0800-wi3-nop-orm-model-plan-1-1c93b7e5: 2026-12-29 closure audit（wi3ds-closure-auditor 冷启动独立）初判 FAIL 两项 REQUIRED——①§6.3 nop-orm-model 行未随交付同步（盘点态）②proof payload 过期（reverifier 散文回执非豁免面移位，lesson 10 形）——均由 coordinator 落地：行提升段+deps cell nop-dao 声明未消费标注（裁决⑤）+16 路径集重锚 payload=932448f3778f4e60f59c1237c4172d4839c9d87880e16ba85d2093627edb0eac base=84ca7896…（与闭口审计复算 bf746c17 同一豁免面收敛流，行同步后 payload 重算）；其余全 pass（实质抽检/回执 grammar/复审回执/Independence/log/plan-check/receipt-format/复跑 check/fmt/age-docs/js model+ddl 10+10）。注记 A/B 计数口径（Entity 47-vs-43/Column 24-vs-23）如实带出。roadmap WI3 勾选 post-commit。payload=932448f3778f4e60f59c1237c4172d4839c9d87880e16ba85d2093627edb0eac ownership=whole-files

## Deferred But Adjudicated

（ORM 运行时/session/状态机 → ISS-0009 范围外；xmeta/xdef 解析 → 宿主或后续；迁移 CLI/连接 → 宿主/WI4；迁移历史表 → 后续；方言差异矩阵 → 按需扩展）
