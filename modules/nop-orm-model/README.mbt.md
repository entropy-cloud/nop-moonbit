# nop-orm-model

`entropy-cloud/nop-orm-model` 是 nop 平台 MoonBit 移植的 ORM 模型面 module（roadmap
M1-WI3，ISS-0009 投影层范围）：封闭 Entity/Column/Relation/UniqueKey/Index struct
族 + `stdSqlType`↔`stdDataType` 双向映射 + 私有发射 CREATE TABLE/ALTER DDL +
封闭八操作迁移 diff——**纯计算，无运行时 ORM**。

## Derivation

- 上游探针钉（path@commit 存在且为 HEAD 祖先，ISS-0045 形；
  `merge-base --is-ancestor` 已验）：
  `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`。
- 模型结构（`src/model/`）：逐字段上位源 = 钉 commit 下
  `nop-persistence/nop-orm-model/src/main/java/io/nop/orm/model/_gen/` 各 `_gen`
  基类 xml 字段集：`_OrmColumnModel`（23 字段封闭清单）、`_OrmEntityModel`
  （47 xml 项 = 30 core + 17 运行时降级，裁决①）、`_OrmUniqueKeyModel`（6）、
  `_OrmIndexModel`/`_OrmIndexColumnModel`（6/2；tagSet 收敛）、
  `_OrmReferenceModel`/`_OrmToOneReferenceModel`/`_OrmToManyReferenceModel`/
  `_OrmJoinOnModel`（共有 13 + 专有 2/3、JoinOn 4）、`_OrmModel`（容器投影为
  entities+relations 面）。钉 commit 实测 `git ls-tree -r` 116 文件
  （26 接口 / 36 实现 / 26 _gen，含 pom.xml 与 precompile 面生成物）。
- 类型映射（`src/model/sqltype.mbt`）：28 对 verbatim 逐字自
  `nop-kernel/nop-commons/src/main/java/io/nop/commons/type/StdSqlType.java`
  构造参数 stdDataType 位（含 GEOMETRY/UUID/TIME_WITH_LOCAL_TIME_ZONE/
  TIMESTAMP_WITH_LOCAL_TIME_ZONE）；精度/标度位（allowPrecision/allowScale）
  随构造参数逐字；WI9a 别名集（INT/TEXT/BOOL/NUMBER）入名解析接受集不改映射
  条目；WI9b 两 LOCAL_TIME_ZONE 成员保留。两枚举（`SqlType`/`DataType`）为本
  包私有（nop-core 无 StdDataType face，grep 零——裁决②）。
- DDL/迁移（`src/ddl/`）：**私有发射**（裁决③，WI2 先例）。上游真源
  `nop-persistence/nop-orm/src/main/java/io/nop/orm/ddl/DdlSqlCreator.java` +
  每方言 `_vfs/nop/orm/xlib/ddl/ddl_*.xlib` 模板不可移植复用也不属本计划；
  nop-eql `gen_sql` 仅 SELECT 形态，不扩其 pub face。复用 = `@eql.Dialect::
  quote_ident`（MySql 反引号/Postgres 双引号）；可选 `SqlDesc{sql, values}` 零参
  载体本版不落（DDL 无绑定参数，登记见降级表）。迁移 diff 对照
  `nop-persistence/nop-db-migration/src/main/java/io/nop/db/migration/diff/
  DefaultSchemaDiffProvider.java`（table rename = 响亮
  `ERR_DB_MIGRATION_SCHEMA_DIFF_TABLE_RENAME`，绝不 drop+create 静默化）。

## 包布局（`source = "src"`）

- `model/`（INV-M1~M9 见 `sqltype.mbt`/`model.mbt` 头注）：封闭 struct 族 +
  私有枚举双向映射 + 重复检测（`add_*` 响亮 EDuplicate*）+ 错误面
  `OrmModelError`（suberror，含 `EUnsupportedOp` 单谱系构造位
  `OrmModelError::unsupported`）。
- `ddl/`（INV-D1~D5 见 `ddl.mbt`/`diff.mbt` 头注）：`create_table(model, entity,
  dialect)` → CREATE TABLE + CREATE [UNIQUE] INDEX 语句数组；
  `diff_models(before, after)` → 封闭八操作 `DiffOp` 数组；
  `apply_diff(ops, dialect)` → 稳定档序 ALTER/DDL 文本数组（drop table <
  create table < 列 < unique/FK 约束 < 索引）；`drop_table`/`drop_index` 辅助。
  WI2 方言面（INV-DD1~DD3/DE1~DE6/DF1~DF3 见 `dialect.mbt`/`ddl_dialect.mbt`/
  `diff_ext.mbt` 头注）：`DdlDialect` 本地能力输入参数面（21 名封闭词表 ↔
  WI1 `wi2-ddl-face:` carrier 词表，零 nop-compat/runner 依赖）+
  `create_table_dialect`/`create_table_identity_pk`/`create_table_sharded`/
  `create_tables_dialect`/`drop_table_dialect`/`drop_table_if_exists`/
  `drop_index_dialect`/`apply_diff_dialect`/sequence-identity 策略/
  `filter_useless_ops`/`diff_models_checked`（详见包 README WI2 节与差异
  登记；期望 DDL 向量有界集 7 方言，其余 real-db+default=not-run
  (host-unavailable)）。

## 保真/降级表（裁决①②③④ 全量登记）

| 面 | 形态 |
| --- | --- |
| Column 23 字段 | 封闭清单保真（`_OrmColumnModel` xml 位；`uiHint` 降级见下行） |
| Column `uiHint` | **降级去除**（UI 提示位，无本投影消费者） |
| Entity 30 core 字段 | 封闭清单保真（43+4 项的 core 子集；裁决①） |
| Entity 运行时面家族（useGlobalCache/useShard/useTenant/useWorkflow/useRevision/entityModeEnabled/kvTable/maxBatchLoadSize/persistDriver/filters/components/computes/stateProp/querySpace/readonly/dimensionalType/tableView/checkVersionWhenLazyLoad） | **xmeta-only 降级去除**（ISS-0009 投影层无 session/缓存/字节码增强消费者；实体以 struct 直接构建） |
| Relation = ToOne/ToMany 两变体 + JoinOn 4 字段 | 保真（上游抽象基类 = MoonBit enum 求和；`refSet` 降级名面去除） |
| UniqueKey 6 / Index 6 / IndexColumn 2 | 保真（Index `tagSet` 收敛去除） |
| View 家族（OrmViewEntityModel/ViewField/ViewJoinOn/ViewLink/ViewMemberEntity） | **范围外不入清单**（ISS-0009/xmeta 降级，README 登记） |
| Component/ComputeProp（OrmComponentModel/OrmComputePropModel 及参数面） | **降级去除**（运行时组件面） |
| Domain/PackageModel（OrmDomainModel/OrmPackageModel/dicts） | **降级去除**（xmeta 组织面） |
| AliasModel/EntityFilterModel（OrmAliasModel/OrmEntityFilterModel） | **降级去除**（别名/过滤面；Entity.aliases 保留为名字数组投影） |
| ExprOrmDataType/PdmModel/CompositePKModel/lazy/interceptor/schema/utils/init 子包 | **降级去除**（表达式类型/PDM 逆向/校验器注册面） |
| stdSqlType↔stdDataType 28 对 | verbatim 保真（`StdSqlType.java` 构造位；正向全 28 对 + 反向回退首对——FLOAT/REAL 非对称：sql FLOAT→data DOUBLE、data FLOAT→sql REAL） |
| `SqlType`/`DataType` 枚举 | **本包私有**（nop-core 无 StdDataType face，grep 零；pub 面为字符串名 API） |
| WI9a 别名（INT/TEXT/BOOL/NUMBER） | 名解析接受集保真（不改映射条目，G-3 裁决） |
| DDL 生成真源（`DdlSqlCreator.java` + `ddl_*.xlib` 方言模板） | **ISS-0009 范围外**（nop-orm module）→ 本包私有发射（WI2 先例）；方言矩阵 MySql/Postgres 既有面保留，WI2 以本地能力输入参数面（`DdlDialect` 21 名 ↔ WI1 carrier 词表）加法扩展，零 runner 依赖 |
| WI2 期望 DDL 向量 | 有界集 7（mysql/mysql5.7/postgresql/oracle/h2/postgis/h2gis，规范化投影对照上游 `ddl_*.xlib`）；mariadb/mssql/duckdb/db2/dm/tdengine/default = not-run(host-unavailable)；es=out-of-ddl-scope、oracle-reverse/5 mixin 非 DDL face 响亮 |
| nop-eql 复用 | `Dialect::quote_ident` 真消费；`SqlDesc{sql, values}` 零参载体可选面**本版不落**（DDL 无绑定参数）；`gen_sql` pub face 不扩 |
| 无方言 DDL 形态类型（WI9b 两 LOCAL_TIME_ZONE、ARRAY/OTHER/ANY） | **响亮 EUnsupportedOp，绝不渲染猜测 SQL**（上游 D2「无静默跳过」同构） |
| 迁移 diff | 封闭八操作（ADD/DROP_TABLE、ADD/DROP_COLUMN、ADD/DROP_INDEX、ADD_UNIQUE_KEY、ADD_FOREIGN_KEY）；表 rename/列类型变更/PK 变更/删唯一键/删外键 = 响亮 EUnsupportedOp（上游 `ERR_DB_MIGRATION_SCHEMA_DIFF_TABLE_RENAME` 同构） |
| 上游 `MigrationDiffError` 命名位 | 投影登记：并入 `OrmModelError::EUnsupportedOp` 单谱系（model 包错误面；单一错误谱系语义不变） |
| ORM 运行时（session/状态机/事务/字节码增强） | **不含**（ISS-0009 投影层范围；运行时归宿=moonorm） |
| xmeta/xdef 模型文件解析 | 宿主或后续（模型以 struct 直接构建；INV-M9） |
| 迁移 CLI/数据库连接/执行 | 宿主/WI4 域（INV-D5 零 I/O） |
| nop-dao 依赖 | **零消费不 import**（WI8 nop-codec 先例登记「声明未消费——预留边，WI13 对账实测登记」，裁决⑤） |

### WI1 ORM 模型语义扩展兼容（nop-orm-compat WI1；INV-C1~C8，`src/model/compat.mbt`）

加法扩展面：既有封闭 struct 字段清单不动（INV-M6 面），扩展位以独立 ext struct
（`OrmEntityExtModel`/`OrmModelExt`/`OrmColumnExtModel`）装载。

| 面 | 形态（WI1 增量） |
| --- | --- |
| Alias propPath 语义（上游 `OrmEntityModelInitializer#checkPropNames` + `nop.err.orm.alias-must-ref-to-column-or-reference`） | **保真投影**（`OrmAliasModel{name,prop_path,…}`；首段须解析列/关联/组件，未知名 = `EUnknownProp`、命中别名类别 = `EAliasMustRef`，fail-closed；既有 `Entity.aliases` 名字数组面保留） |
| enc 加密辅助列（上游 `OrmEncAssistedModelValidator` 全规则 + TAG_ENC/TAG_ENC_ASSISTED/TAG_ENC_LIKE/EXT_ENC_* 位） | **逐规则保真投影**（not-enc/unknown-column/tag-mismatch/primary-key/not-varchar/chained/duplicate/tag-orphan 八响亮位 `EEnc*`；ext:enc-assisted/ext:enc-like 经列名外挂） |
| masked / ext:dict（上游 `OrmModelConstants` TAG_MASKED/EXT_DICT） | **保真投影**（`OrmColumnModel::is_masked/has_tag` 名标签位 + `col_dict` ext 名投影） |
| JSON 组件字段位（上游 `OrmComponentModel`/`_gen/_OrmComponentPropModel`） | **字段位钉定 + 语义面降级登记**（name/props + prop name/column 封闭 struct + 重复检测；运行时组件语义仍范围外） |
| 主键策略（上游 idProp 装配/buildPkNames/`OrmCompositePKModel`） | **保真投影**（`OrmPkStrategy` 三态 PkNone/PkSingle/PkComposite（`OrmCompositePkModel` 列名封闭清单），声明序派生） |
| domain 同步（上游 `OrmModelInitializer#syncDomains` + `_OrmDomainModel` 字段位） | **保真投影**（`OrmDomainModel` + `sync_entity_domains`：未知名 `EUnknownDomain` throw；stdDomain/stdSqlType 冲突 = warn 名集合；stdDataType 冲突 = `EDataTypeNotMatchDomain` throw；precision/scale 空位回填；末尾无 stdSqlType = `EColNoStdSqlType` throw、无 stdDataType 按正向映射回填） |
| 继承/多租户/分表边界（上游 `_OrmEntityModel` useShard/useTenant/View 族模型位） | **fail-closed 边界登记**（`view_entity`/`use_tenant`/`use_shard` 模型位存在即响亮 `EUnsupportedOp`：`nop.orm.model.boundary-unsupported: view-entity-inheritance / use-tenant-runtime-filter / use-shard-routing`；绝不静默忽略） |
| 上游 `OrmModelErrors` 错误码名位（WI1 新增 13 位） | **命名位投影**入 `OrmModelError` suberror（`EUnknownProp`/`EAliasMustRef`/`EEnc*` 八位/`EUnknownDomain`/`EDataTypeNotMatchDomain`/`EColNoStdSqlType`；错误名对读上游 define 首参） |
| WI1 证据形式 | **仅模型级契约测试**（构造模型对象→断言语义结果/错误投影；禁 DDL 生成/真实 DB——DDL/建库对照等 db-schema WI1 矩阵后的后续 WI） |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-orm-model && moon test --target all  # 成员级四后端
```

包级 51 test 块（model 10 + compat 17 + ddl 24）：映射 28 对双向矩阵 + WI9a 别名
+ 未知类型响亮路径 + 精度/标度位 + struct 构造/重复检测 + WI1 语义扩展契约族
（alias propPath fail-closed / enc 八响亮位 / masked+dict 投影 / JSON 组件字段位
+ 重复检测 / 主键策略三态 / domain 同步 warn-vs-throw / fail-closed 三边界 /
ext 注册表唯一键）+ DDL 双方言形状断言 + 方言类型点位矩阵 + 无猜测发射响亮路径
+ diff 封闭操作矩阵 + 五响亮不支持位 + apply 档序 + FK 未知实体路径，四后端绿。
WI2 增量：21 名方言词表/种类/carrier 守卫 + 7 方言期望 DDL 向量（mysql/
mysql5.7/postgresql/oracle/h2/postgis/h2gis）+ not-run 边界 + sequence/identity
策略 + 约束命名/租户 PK 展开 + 分表展开回退/fail-closed + 顺序/幂等 + es 守卫 +
默认值字面量 + useless-diff 过滤 + type-change 响亮扩展，四后端绿。
`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
