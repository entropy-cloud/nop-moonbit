/// nop-dbtool/meta：数据库元信息封闭容器面——上游探针钉（path@commit 存在且为
/// HEAD 祖先形，ISS-0045）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master
/// @5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下
/// `nop-persistence/nop-dbtool/nop-dbtool-core/src/main/java/io/nop/dbtool/core/`
/// DataBaseMeta.java（141 行）+ TableSchemaMeta.java（32 行）+
/// discovery/jdbc/JdbcMetaDiscovery.java（664 行，JDBC 反向发现=宿主）。
///
/// INV-B1（Closed Adjudication ①，关键事实修正）：上游 dbtool 无独立元信息
///   struct 族，亦无 InMemoryDbMeta/IDbMeta（pin 树全仓 grep 零——计划初稿探针名
///   系误记，已订正）。元信息模型复用 WI3 nop-orm-model OrmModel/OrmEntityModel/
///   OrmColumnModel/OrmUniqueKeyModel/OrmIndexModel；本包只新增封闭 DataBaseMeta
///   容器（productName/productVersion/driverName/driverVersion、schemas=
///   TableSchemaMeta{catalog,schema} 列表、四能力旗、tables 按 tableName 键控、
///   to_orm_model 聚合投影）。内存构造即 DataBaseMeta 直接装配（探测 stub 测试
///   同形），JDBC 反向发现=宿主。
/// INV-B2（探测边界，Closed Adjudication ⑤）：本包只定义私有 `DbProbe` trait
///   （probe → DataBaseMeta raise DbToolError），宿主后续按 JDBC 适配实现；
///   nop-dao Driver trait 不承载元数据探测——零消费，moon.pkg 不 import
///   （§6.3 deps cell「声明未消费」注记）。
/// INV-B3（名字归一）：normalize_table_name/normalize_col_name 按方言做大小写
///   归一；上游 per-dialect tableNameCase/columnNameCase 配置面降级为固定小写
///   投影（module README 保真表登记行）。
/// INV-B4（纯计算边界）：本包零 I/O/连接/CLI；add_table 沿上游 put 语义
///   （同名表静默覆盖——上游 `tables.put` 直落，不仿 WI3 响亮位）。

///|
/// 包错误谱系（有限枚举 suberror；探测失败与不支持操作单谱系。pub(all)：
/// 同 module 跨包 sync 需构造/raise——BootError/AiError 先例形）
pub(all) suberror DbToolError {
  EUnsupportedOp(String)
  EProbe(String)
  EModelFailed(cause~ : @mdl.OrmModelError)
}

///|
/// catalog/schema 条目（上游 TableSchemaMeta.java 逐字段）
#derive(Eq, Debug)
pub(all) struct TableSchemaMeta {
  catalog : String
  schema : String
}

///|
/// TableSchemaMeta 构造
pub fn TableSchemaMeta::new(
  catalog : String,
  schema : String,
) -> TableSchemaMeta {
  { catalog, schema, }
}

///|
/// 数据库元信息封闭容器（Closed Adjudication ①；上游 DataBaseMeta.java 逐字段，
/// tables 复用 WI3 OrmEntityModel；字段可变 = 上游 @DataBean setter 面）
pub(all) struct DataBaseMeta {
  mut product_name : String
  mut product_version : String
  mut driver_name : String
  mut driver_version : String
  mut schemas : Array[TableSchemaMeta]
  mut supports_full_outer_joins : Bool
  mut supports_store_procedures : Bool
  mut supports_transactions : Bool
  mut supports_batch_updates : Bool
  mut tables : Map[String, @mdl.OrmEntityModel]
}

///|
/// 空容器构造（上游字段默认位：字符串 ""、集合空、能力旗 false）
pub fn DataBaseMeta::new() -> DataBaseMeta {
  {
    product_name: "",
    product_version: "",
    driver_name: "",
    driver_version: "",
    schemas: [],
    supports_full_outer_joins: false,
    supports_store_procedures: false,
    supports_transactions: false,
    supports_batch_updates: false,
    tables: {},
  }
}

///|
/// 加表（上游 addTable：按 tableName 键控 put；同名表覆盖 = 上游 put 语义）
pub fn DataBaseMeta::add_table(
  self : DataBaseMeta,
  entity : @mdl.OrmEntityModel,
) -> Unit {
  self.tables[entity.table_name] = entity
}

///|
/// 按表名取表（上游 getTable；键为原始表名，不做归一）
pub fn DataBaseMeta::get_table(
  self : DataBaseMeta,
  table_name : String,
) -> @mdl.OrmEntityModel? {
  self.tables.get(table_name)
}

///|
/// 聚合投影（上游 init()：tables 值集 → OrmModel entities；插入序；重复实体名
/// 沿 WI3 add_entity 响亮位）
pub fn DataBaseMeta::to_orm_model(
  self : DataBaseMeta,
) -> @mdl.OrmModel raise @mdl.OrmModelError {
  let model = @mdl.OrmModel::new()
  for _key, entity in self.tables {
    model.add_entity(entity)
  }
  model
}

///|
/// 表名大小写归一（上游 normalizeTableName；方言配置面降级为固定小写投影，
/// INV-B3）
pub fn normalize_table_name(
  _dialect : @eql.Dialect,
  table_name : String,
) -> String {
  table_name.to_lower()
}

///|
/// 列名大小写归一（上游 normalizeColName；同 INV-B3）
pub fn normalize_col_name(_dialect : @eql.Dialect, col_name : String) -> String {
  col_name.to_lower()
}
