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
| DDL 生成真源（`DdlSqlCreator.java` + `ddl_*.xlib` 方言模板） | **ISS-0009 范围外**（nop-orm module）→ 本包私有发射（WI2 先例）；方言矩阵 = MySql/Postgres 先行，按需扩展（Deferred） |
| nop-eql 复用 | `Dialect::quote_ident` 真消费；`SqlDesc{sql, values}` 零参载体可选面**本版不落**（DDL 无绑定参数）；`gen_sql` pub face 不扩 |
| 无方言 DDL 形态类型（WI9b 两 LOCAL_TIME_ZONE、ARRAY/OTHER/ANY） | **响亮 EUnsupportedOp，绝不渲染猜测 SQL**（上游 D2「无静默跳过」同构） |
| 迁移 diff | 封闭八操作（ADD/DROP_TABLE、ADD/DROP_COLUMN、ADD/DROP_INDEX、ADD_UNIQUE_KEY、ADD_FOREIGN_KEY）；表 rename/列类型变更/PK 变更/删唯一键/删外键 = 响亮 EUnsupportedOp（上游 `ERR_DB_MIGRATION_SCHEMA_DIFF_TABLE_RENAME` 同构） |
| 上游 `MigrationDiffError` 命名位 | 投影登记：并入 `OrmModelError::EUnsupportedOp` 单谱系（model 包错误面；单一错误谱系语义不变） |
| ORM 运行时（session/状态机/事务/字节码增强） | **不含**（ISS-0009 投影层范围；WI9 nop-orm 域） |
| xmeta/xdef 模型文件解析 | 宿主或后续（模型以 struct 直接构建；INV-M9） |
| 迁移 CLI/数据库连接/执行 | 宿主/WI4 域（INV-D5 零 I/O） |
| nop-dao 依赖 | **零消费不 import**（WI8 nop-codec 先例登记「声明未消费——预留边，WI13 对账实测登记」，裁决⑤） |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-orm-model && moon test --target all  # 成员级四后端
```

包级 20 test 块（model 9 + ddl 11）：映射 28 对双向矩阵 + WI9a 别名 + 未知类型
响亮路径 + 精度/标度位 + struct 构造/重复检测 + DDL 双方言形状断言 + 方言类型
点位矩阵 + 无猜测发射响亮路径 + diff 封闭操作矩阵 + 五响亮不支持位 + apply 档序
+ FK 未知实体路径，四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随
workspace 门禁执行。
