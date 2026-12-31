# entropy-cloud/nop-dbtool

数据库元信息探测、表结构比较/同步、迁移 SQL 文本生成（M1-WI4，nop-data-service）
+ diff/useless-diff/type-change 外部输出契约投影、reverse-db 边界（oracle-reverse
词表单项 + 不支持项显式拒绝）与 dbtool CLI 命令面投影（WI4，nop-db-schema-compat）。
JDBC 连接/驱动与迁移 CLI 执行 = 宿主面，不在本 module。

## 来源与保真（上游探针钉，ISS-0045 形）

上游 READ-ONLY：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（实测为 HEAD `05964ca2` 祖先），`nop-persistence/nop-dbtool/`（pin 树 23 文件；
core main 10 java 2124 行 + 6 test java + pom/resources；nop-dbtool-web = 宿主 CLI/Web
排除）。

**关键事实修正（Closed Adjudication ①）**：上游 pin 树**无** InMemoryDbMeta/IDbMeta
（全仓 grep 零——计划初稿探针名系误记，已订正）；真面 = DataBaseMeta.java:141L +
TableSchemaMeta.java:32L + JdbcMetaDiscovery.java:664L + OrmModelDiffer.java:151L +
OrmDbDiffer.java:665L。

## 包布局（source = "src"）

| 包 | 职责 | 上游逐文件锚 |
| --- | --- | --- |
| `meta` | DataBaseMeta 封闭容器 + 私有 DbProbe trait + 名字归一 | DataBaseMeta.java / TableSchemaMeta.java / JdbcMetaDiscovery.java（宿主） |
| `sync` | compare（复用 WI3 diff_models）+ sync_ddl（OrmDbDiffer 档序覆写） | OrmModelDiffer.java / OrmDbDiffer.java |
| `migration` | WI3 迁移面：gen-migration 差分 / migration.xml 模型+serializer / version comparator / migrate-plan-validate 三命令语义 / `nop.db.migration.*` 15 键（复用 nop-config 拒绝面）/ 历史表投影 / 失败码映射 / §b.2 `cli.migrate.h2` 通道契约决策面 | MigrationChangeGenerator.java / ColumnRenamePairing.java / MigrationVersionComparator.java / DbMigrationModel.java / CliDbMigration{Migrate,Plan,Validate}Command.java / AbstractDbMigrationCommand.java / DbMigrationOptions.java / DbMigrationExitCodes.java / MigrationEntryConfig.java L52–L65 / MigrationLedgerModel.java / NopDbMigrationHistory.java / drivers/cli/db-migration.md §b.2（详见 `src/migration/README.mbt.md`） |
| `contract` | WI4 外部契约面：diff/useless-diff/type-change 外部输出形 + sync-DDL 外部形 + 探测外部形/unknown-type 降级 + reverse-db 词表单项拒绝面 + dbtool CLI 命令词/退出码 wire | JdbcMetaDiscovery.java L343–L358（降级投影）/ OrmDbDiffer.isUselessDiff L342 / oracle-reverse.dialect.xml（DATE→DATETIME、alterColumnRequiresFullDefinition、supportDdlTransaction）/ CliReverseDbCommand.java / CliGenMigrationCommand.java / CliDbMigration{Migrate,Plan,Validate,Generate}Command.java @Command name 位（详见 `src/contract/README.mbt.md`） |
| `contract`（WI5 矩阵面） | real-db 兼容矩阵 12 方言 × 7 维 = 84 格逐格显式登记（77 not-run(host-unavailable) + H2 5 可验证维 + pool/tls 2 宿主边界行）+ 逐方言 live-schema 对照证据形（WI2 DDL faces 声明面投影，零 I/O）+ 选择链投影 + H2 离线形链延展（纯逻辑） | `nop-dao/.../dao/dialect/` 13 实名 `.dialect.xml`（h2/postgresql/mysql/mariadb/oracle/mssql/db2/duckdb/tdengine/postgis/h2gis/mysql5.7；mysql5.7 双登记按 WI1 并入 mysql 行）+ `dialect.register-model.xml` + `DialectManager.java` L90–114（详见 `src/contract/README.mbt.md`） |
| `contract`（WI6 证据链面） | 162 个内置 orm 族 × 方言三层 schema/DDL 证据链：层 1 对象集闭合（162 项全枚举 × 13 real-db = 2106 闭合格 + 8 非 DDL 注册对象行注记 + check-orm-closure 162/82/80/278/64/98 口径对账）；层 2 规范化 schema 语义 11 维投影（`DdlDialect` faces 逐方言 ≥1 实体全维）+ 每方言实名逐位锚（GENERATED 向量 `orm_ddl_vectors.mbt`，`_tmp/wi6-gen-orm-ddl-vectors.mjs` 自固定 pin inventory 再生）；层 3 DDL 顺序/幂等位矩阵 12 方言 × 2 维 = 24 格（22 `not-run(host-unavailable)` 词面同源 `MATRIX_NOT_RUN` + H2 2 格离线形纯逻辑链） | 固定 pin inventory `nop-compat/suite/inventories/nop-builtin-models.json`（162 orm 族 + 21 项 dialectRegistry，只读）+ `nop-orm/src/test/java/io/nop/orm/ddl/TestDdlSqlCreator.java`（`DdlSqlCreator.forDialect().createTables(topo, dropFirst)` 代码路径，oracle=代码路径）+ pin `cc59fa9a` 逐方言实名 `.dialect.xml` 字节 sha256 锚（详见 `src/contract/README.mbt.md`） |

依赖：`nop-core`（value_eq/Value——defaultValue 比较）、`nop-config`（source 包
拒绝面复用——WI3 配置键接线，additive import）、`nop-eql`（Dialect/quote_ident）、
`nop-orm-model`（struct 复用 + diff/emit 面）。`nop-dao` **不 import**
（Driver trait 不承载元数据探测——声明未消费，预留边，WI13 对账实测登记；
WI8/WI3⑤ 先例）。`nop-orm-model` **不反向依赖** dbtool（WI3 落位裁决，closed）。

## 复用摘要（Closed Adjudication ①③）

- 元信息模型 = 复用 WI3 `OrmModel`/`OrmEntityModel`/`OrmColumnModel`/
  `OrmUniqueKeyModel`/`OrmIndexModel`；本 module 只新增封闭 `DataBaseMeta` 容器
  （productName/productVersion/driverName/driverVersion、schemas、四能力旗、
  tables 按 tableName 键控、`to_orm_model` 聚合）。
- 比较核 = WI3 `diff_models`（封闭八操作）；`sync_ddl` 档序覆写镜像上游
  OrmDbDiffer：表 add → update → remove；update 表内 = add 列 → drop 索引 →
  drop 唯一键 → drop 列 →（列 modify 响亮）→ add 唯一键 → add 索引；语句发射
  复用 WI3 `apply_diff` 单操作面，唯一私有发射 = `ALTER TABLE … DROP CONSTRAINT`。
- 外部输出契约（WI4，Closed Adjudication ⑤ wire 裁决）：diff/过滤/响亮 =
  WI2 `nop-orm-model/ddl` `diff_models_checked`（含 filter_useless_ops +
  check_column_changes_loud）零复制消费；sync-DDL 外部形 = 本 module sync
  包 `sync_ddl` 零重做；退出码 = WI3 migration 包三投影函数零重做；type-change
  = 响亮语义投影（上游 grep `typeChange|type-change` 零字面）；reverse-db
  拒绝面 = fail-closed DELTA 投影（上游无对应命令面），词表 = WI1 单项
  `oracle-reverse`，DDL 拒绝 wire `DdlDialect::require_ddl_face`（INV-DD2）。

## 保真 / 降级表（逐文件）

| 上游（pin 5b0e96ca） | 处置 | 登记说明 |
| --- | --- | --- |
| DataBaseMeta.java（141L） | 移植 | 封闭 wrapper；tables 复用 WI3 structs；add_table 覆盖 = 上游 put 语义 |
| TableSchemaMeta.java（32L） | 移植 | catalog/schema 逐字段 |
| JdbcMetaDiscovery.java（664L） | 降级=宿主 | JDBC DatabaseMetaData 反向发现 → 私有 `DbProbe` trait（probe → DataBaseMeta），宿主按 JDBC 适配实现；测试用固定 catalog stub 同形 |
| OrmModelDiffer.java（151L） | 投影 | BeanDiffer+FieldSelection 反射面不可移植；字段选择/键位/无用差过滤逐句投影进 sync 包（列键 name = 上游 code 角色）；方言大小写归一 → meta normalize_*（**固定小写投影**，上游 per-dialect tableNameCase/columnNameCase 配置面降级） |
| OrmDbDiffer.java（665L） | 投影 | DdlSqlCreator（ISS-0009 范围外）不可移植 → WI3 apply_diff 单操作面 + 私有 DROP CONSTRAINT；档序覆写逐句投影；**索引删除显式忽略**（上游 keyed 只取 add/update）同形；UK/索引 update = drop+add |
| ColumnRenamePairing/RenamePair/ColumnPairingResult（fork 增强，3 文件） | 不移植 | propId 密集重编号门属 fork 特有启发面；rename 沿 WI3 ④ 响亮语义 |
| 分片展开（plan 2320：IShardSelector/ShardDdlHelper/N 表 diff） | 不移植 | nop-dao 无分片面 |
| DataBaseUpgrader/DataBaseUpgradeInitializer | 降级=宿主 | IJdbcTemplate/IOrmSessionFactory session 绑定 = 宿主 |
| nop-dbtool-web（CLI/Web） | 降级=宿主 | 迁移工具 CLI = 宿主 |
| defaultValue 字面量转义（OrmModelDiffer.convertPropValue） | 投影降级 | 结构化 @vae.Value 载荷经 value_eq 键比较；VStr 命中封闭函数名清单按名归一（上游自认无法区分字符串与函数名——注记保留）；引号字面量转义由宿主发现侧承担 |
| 列 modify（上游 modifyColumn/DdlSqlCreator） | 响亮降级 | 超 WI3 八操作封闭集 → DbToolError::EUnsupportedOp（列类型变更同响亮）；不扩 nop-orm-model pub face |
| oracle-reverse.dialect.xml（逆向 helper 方言） | 投影 | 三语义位逐字（DATE→DATETIME remap / alterColumnRequiresFullDefinition=true / supportDdlTransaction=false）；逆向内省接受面 + DDL 发射显式拒绝（上游无对应命令面——fail-closed DELTA 投影，Closed Adjudication ④） |
| `nop-dao` 13 real-db `.dialect.xml` + `dialect.register-model.xml`（WI5） | 投影 | 12 矩阵方言行（mysql5.7 双登记并入 mysql 行；postgis/h2gis geo-support mixin 组合事实标注）；注册面/`DialectModelLoader` = 声明锚，矩阵为宿主可用性登记非引擎冒充 |
| `DialectManager.getDialectName`（L90–114，WI5） | 投影 | productName → 方言行单射 + 无匹配 `ERR_DAO_NO_DIALECT_FOR_DATASOURCE` 响亮（fail-loud 逐位）；version/driver selector 细化位 = 上游 selector 面宿主 |
| TLS / 连接池 / OAuth 形（WI5 宿主边界行） | 降级=宿主 | 上游无兼容契约声明（owner §4.3 连接/线程/池不在兼容范围）；pool/tls 维全 12 方言 = `not-run(host-unavailable)` 宿主边界登记；OAuth 形 = credential `jdbc-datasource` username/password、jdbcUrl/driverClassName 留 connectionConfig |
| JdbcMetaDiscovery unknown-type 分支（L343–358） | 投影（降级非拒绝） | 回退 OTHER/ARRAY/空 + ignoreUnknownType=true → VARCHAR 降级；false → OTHER 告警继续；JDBC 类型映射本体 = 宿主 |
| CliDiffCommand / CliExportDbCommand / CliImportDbCommand | 不移植 | 通用 JsonDiffer 面 / batch 面（Closed Adjudication ⑦ 排除）；宿主 CLI 封装 |

## 发布要件

- INV ×4：meta INV-B1~B4（`meta.mbt` 头注）、sync INV-SY1~SY8（`sync.mbt` 头注）、migration INV-MV1~3/MG1~5/MM1~3/MC1~4/MD1~6/ML1~3/MH1~3（各文件头注）、contract INV-CO1~CO6/RV1~RV4/CC1~CC4 + CM1~CM6 + OD1~OD5（`contract.mbt`/`reverse.mbt`/`command.mbt`/`matrix.mbt`/`orm_ddl_evidence.mbt` 头注）。
- README ×4：`src/meta/README.mbt.md`、`src/sync/README.mbt.md`、`src/migration/README.mbt.md`、`src/contract/README.mbt.md`。
- `moon info` mbti ×4（pkg.generated.mbti）。
- moon.work 第 37 member；四后端全绿；Nop 侧零触碰。
