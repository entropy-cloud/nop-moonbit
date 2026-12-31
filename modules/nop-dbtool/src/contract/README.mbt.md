# nop-dbtool/contract

外部输出契约投影 + reverse-db 边界 + CLI 命令面投影（WI4，INV-CO1~CO6 /
INV-RV1~RV4 / INV-CC1~CC4 见各文件头注）。

上游锚（pin `5b0e96ca`）：`nop-dbtool-core` DataBaseMeta/JdbcMetaDiscovery
（探测外部形；unknown-type L343-358 = 降级投影非拒绝）、`OrmDbDiffer.
isUselessDiff` L342（useless 过滤）、type-change 上游零字面（响亮语义投影）、
`nop-dao` oracle-reverse.dialect.xml（DATE→DATETIME、
alterColumnRequiresFullDefinition=true、supportDdlTransaction=false）、
nop-cli-core 实名命令（reverse-db / gen-migration / db-migration
migrate·plan·validate·generate）。

## wire 裁决（Closed Adjudication ⑤）

本包零复制零重做：diff/过滤/响亮 = WI2 `nop-orm-model/ddl`
diff_models_checked / filter_useless_ops / check_column_changes_loud；
sync-DDL = 本 module `sync` 包 sync_ddl；退出码 = WI3 `migration` 包
exit_code_for / merge_exit / validate_exit_code。

## 投影面

- `diff_ops_external` / `diff_ddl_external`：diff/useless-diff/type-change
  外部输出形（type-change = 响亮投影，上游无字面输出族）。
- `sync_ddl_external`：同步 DDL 外部输出形（零重做 wire）。
- `meta_summary` / `unknown_type_std`：探测外部形 + unknown-type 降级投影
  （永不 raise——与 reverse-db 拒绝面互斥分立）。
- `reverse_db_dialect` / `remap_reverse_native` / `reverse_ddl_reject`：
  reverse-db 词表单项（oracle-reverse）+ 语义三位锚 + DDL 显式拒绝
  （fail-closed DELTA 投影——上游无对应命令面；oracle proper = 接受面）。
- `cli_dbtool_commands` / `cli_db_migration_subcommands` / `cli_exit_code_for`
  等：CLI 命令词逐字投影 + 退出码 wire（排除 CliDiffCommand/export/import）。
- `matrix.mbt`（WI5，INV-CM1~CM6）：real-db 兼容矩阵 + 逐方言 live-schema
  对照证据形——12 方言行（WI5 清单；`mysql5.7` 双登记按 WI1 并入 mysql 行；
  postgis/h2gis 标注 geo-support mixin 组合事实）× 7 维
  （connection/transaction/pool/tls/schema/ddl/migration）= 84 格逐格显式
  登记；11 非 H2 方言全 7 维 = 77 格 `not-run(host-unavailable)`（词面与
  WI3 INV-MH3 `migrate_channel_status` 一致），H2 = 5 可验证维
  `run(h2-channel)` + pool/tls 2 宿主边界行；方言/维越界 = fail-closed
  响亮 DbToolError。上游锚（pin `5b0e96ca`）：
  `nop-dao/.../dao/dialect/{h2,postgresql,mysql,mariadb,oracle,mssql,db2,
  duckdb,tdengine,postgis,h2gis}.dialect.xml` 逐文件实名 + `dialect.register-model.xml`
  + `DialectManager.java` L90–114 selector 链（productName → 方言；
  无匹配 `ERR_DAO_NO_DIALECT_FOR_DATASOURCE` 响亮 = `dialect_for_product`）。
  `live_schema_evidence_shape` = 已交付 WI2 DDL faces（`@ddl.ddl_dialect_names`
  封闭词表成员判定）声明面投影 + WI3 迁移 carrier wire——零 I/O；
  `h2_offline_evidence_chain` = `migration/channel.mbt` `migrate_h2_chain_steps`
  决策面纯逻辑延展（不新增真实连接、不冒充 H2 引擎；真实 H2 执行 =
  parity WI7 live CI 载体）；`host_boundary_rows` = TLS/连接池/OAuth 形
  宿主行（上游无兼容契约声明，owner §4.3）。
- `orm_ddl_vectors.mbt`（WI6，GENERATED 单载体）+ `orm_ddl_evidence.mbt`
  （WI6，INV-OD1~OD5）：162 个内置 orm 族 × 方言三层 schema/DDL 证据链
  ——层 1 对象集闭合：162 项（relPath|sha256 全枚举，76 relPaths/81
  (relPath|sha) 配对按 WI2 ① 口径）× 13 real-db 注册方言 = 2106 闭合格
  逐格显式登记 + 8 非 DDL 注册对象行（default-base/special-store/
  reverse-helper/capability-mixin×4）显式注记 + check-orm-closure 冻结
  常量 162/82/80/278/64/98 口径对账（偏差响亮 DbToolError）；层 2 规范化
  schema 语义投影：11 维（table/column/type-mapping/length-precision/
  default/inheritance-order/delta/constraint/index/autoincrement/naming）
  以 WI2 `nop-orm-model/ddl` faces 为基线逐方言 ≥1 实体全维投影 + 每方言
  实名逐位锚（pin `cc59fa9a` `.dialect.xml` 字节 sha256，GENERATED 向量；
  全量逐位文本对照归 parity WI7 live，OQ3 边界）；层 3 DDL 顺序/幂等位
  矩阵：12 矩阵方言行 × 2 维 = 24 格，非 H2 22 格 `not-run(host-unavailable)`
  词面同源 wire `MATRIX_NOT_RUN`（byte-identity 断言面），H2 2 格离线形
  纯逻辑链投影（零驱动 I/O，不冒充引擎）。向量数据由
  `_tmp/wi6-gen-orm-ddl-vectors.mjs` 自固定 pin inventory
  `nop-compat/suite/inventories/nop-builtin-models.json` 再生（--emit-mbt
  形，禁手写转写；执行期落 `_tmp/`，仅输出向量入库；脚本路径+sha256 记
  WI6 计划 Verification prose）。上游 oracle = 代码路径：
  `nop-persistence/nop-orm/src/test/java/io/nop/orm/ddl/TestDdlSqlCreator.java`
  `DdlSqlCreator.forDialect().createTables(topo, dropFirst)`（上游无
  per-ORM 静态 expected-DDL 存档）。

测试：27 test 块（契约向量族：输出形快照/过滤形/响亮形/降级形/拒绝形/remap/
命令词/退出码 wire；WI5 矩阵族：计数冻结 12/7/84/77/5+2、84 格显式登记、
not-run 词面一致性、越界 fail-closed、方言行注记、证据形投影、选择链
fail-loud、宿主边界行、H2 离线形链；WI6 证据链族：计数冻结
162/2106/13/8/24/22/11/2、闭包口径对账一致/偏差响亮、162×13 全枚举恒等
（76/81 配对不抽样）、not-run 词面同源一致性 + 越界 fail-closed、13
real-db 逐方言实名锚 + 11 维全维投影、投影语义点位抽查、H2 离线形链）。
