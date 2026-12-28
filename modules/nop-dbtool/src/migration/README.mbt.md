// entropy-cloud/nop-dbtool/migration — WI3 迁移生成与执行语义兼容投影面

上游探针钉（ISS-0045 形，READ-ONLY）：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（`git merge-base --is-ancestor` 验证为 HEAD `4d7034d038` 祖先），六个语义族逐文件锚：

| 投影文件 | 上游锚（pin 5b0e96ca） |
| --- | --- |
| `version.mbt` | `nop-db-migration/.../core/MigrationVersionComparator.java`（versioned 语义升序在前 / repeatable 按 description 在后 / null 最小 + sort 包内插入排序，lesson-14） |
| `gen.mbt` | `gen/MigrationChangeGenerator.java` + `nop-dbtool-core/.../diff/ColumnRenamePairing.java`（表 create/drop 由 WI2 `diff_models` AddTable/DropTable 驱动；列 add/alter/drop + 确定性 propId-identity renameColumn + report 旗标行；永不连库） |
| `model.mbt` | `model/DbMigrationModel.java` + `gen/MigrationChangeGenerator.toMigrationXml`（x:schema=/nop/schema/db-migration/migration.xdef、author=gen-migration、description 逐字；封闭六 change 族 + 确定性 id 前缀） |
| `commands.mbt` | `nop-cli-core/.../CliDbMigration{Migrate,Plan,Validate}Command.java` + `AbstractDbMigrationCommand.java` + `DbMigrationOptions.java` + `DbMigrationExitCodes.java`（prepare 门 / 逐 querySpace 循环 + fail-fast 短路 + merge 保最烈 / 失败 JSON doc M6 固定键序 / 0/1/USAGE/3 退出码表） |
| `config.mbt` | `core/MigrationEntryConfig.java` L52–L65（`nop.db.migration.*` 15 键同名同语义 + 默认值逐键 + BeforeImageLimits 默认 10000/1048576）；拒绝面**零重实现**——复用 `nop-config/source` `TypedConfigVar::check`/`boot_rejections`/`runtime_rejection` + `ERR_CONFIG_VALUE_NOT_ALLOW_LIST`/`ERR_CONFIG_VALUE_TYPE_NOT_SAME_AS_DEFINED` 常量 |
| `ledger.mbt` | `ledger/MigrationLedgerModel.java`（三表名/实体名/必需属性 14+15+9 校验面）+ `entity/NopDbMigrationHistory.java` + `core/MigrationHistoryManager.java`（行构造 + version 键查询 + 幂等覆盖位；SQL/事务 = 宿主） |
| `channel.mbt` | `nop-compat/suite/drivers/cli/db-migration.md` §b.2（`cli.migrate.h2` 确定性链条 / base 版本前缀 wi14-0.6.0→wi14 / 归一化 schema 对照剔除 `NOP_DB_MIGRATION%` / 其余方言 `not-run(host-unavailable)`） |

## 闭包边界（宿主面）

真实建库、JDBC/ledger 写入、INFORMATION_SCHEMA 投影、H2 驱动、XNode/migration.xdef
解析装载 = 宿主注入闭包；本包零 I/O、零真实数据库，只承载可观察纯逻辑决策面。

## 保真 / 降级表（逐文件）

| 上游（pin 5b0e96ca） | 处置 | 登记说明 |
| --- | --- | --- |
| CliGenMigrationCommand.java | 投影 | --old/--new/--out/--version 参数面 + 默认 version 1.0.0 + 永不连库/待人工 review，落 `generate_migration`/`to_migration_xml` 纯逻辑位；文件 IO = 宿主 |
| ColumnRenamePairing.java（fork 增强） | 投影 | propId 唯一索引/类型兼容（precision/scale 不收缩）/propId 集相等门/mass-rename 阈值 ceil(min/2) 逐句；旗标行英文前缀逐字，中文诊断句按 pin 原文投影 |
| MigrationVersionComparator.java | 移植 | 语义版本数值逐段（平台 String 内建序长度优先 → 手工 lex_cmp，ndb2 先例） |
| DbMigrationModel/_gen/_DbMigrationModel.java | 投影 | XNode serializer → 确定性文本 serializer（固定属性序/缩进）；xdef 装载校验 = 宿主 |
| MigrationFileScanner.java | 降级=宿主 | 目录扫描/XML 装载 = 宿主；version 排序语义由本包承载 |
| 三命令 + AbstractDbMigrationCommand + DbMigrationOptions | 投影 | 引擎/lock/jdbc = 注入闭包；`--fake/--dry-run/--sql` 使用错面 = USAGE 词汇在 README 登记并由测试钉定三命令 json/mode 词面；其余 CLI option（--context/--label/--installed-by/lock-* 等）逐字登记于此，由宿主装配承载 |
| DbMigrationExitCodes.java | 移植 | 0/1/2/3 + REPAIR_REQUIRED_ERRORS={migration-dirty, compensation-failed} + merge 保最烈 |
| DbMigrationErrors.java | 投影 | 投影面内引用错误码字符串逐字（execution-failed/migration-dirty/compensation-failed/checksum-mismatch/file-not-found/duplicate-change-id/entry-config-invalid）；i18n 文本渲染 = 宿主 |
| MigrationEntryConfig.java L52–L65 | 投影 | 15 键 + 默认值逐字；exact-string 使能门（TRUE/1/y 不使能）；严格枚举键白名单（parse-mode/sql-escape-hatch/out-of-order/startup-fail-policy/capture-before-image） |
| MigrationLedgerModel.java | 投影 | 名称/必需属性校验面（响亮）；ledger upgrade/repair、before-image 列族 = Closed Adjudication 排除族，不投影 |
| db-migration.md §b.2 | 通道契约投影 | 链条/前缀/台账排除/carrier 词面 = 本包；真实 H2 链执行与 schema.txt sha256 钉定 = 套件 runner/宿主 |

## 测试

`migration_wbtest.mbt` 22 test 块：版本序/排序、gen 差分（create/drop/rename/旗标/
alter 档位）、migration.xml serializer、15 键 + 拒绝面复用 + exact-string 门 +
归一列表、退出码表/merge/validate exit、prepare 门、逐 querySpace 循环 + fail-fast
+ merge 保最烈 + --json 失败 doc、台账三面 + 校验响亮、历史行投影、§b.2 链条 +
归一化闭包剔除 + carrier 判定。全内联 fixture，零宿主读取、零真实 DB。
