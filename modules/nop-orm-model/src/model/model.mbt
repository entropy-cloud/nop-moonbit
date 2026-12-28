/// nop-orm-model/model：ORM 模型 struct 封闭面——上游探针钉（path@commit 存在且为
/// HEAD 祖先形，ISS-0045）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master
/// @5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下
/// `nop-persistence/nop-orm-model/src/main/java/io/nop/orm/model/`（_gen 字段集为
/// 逐字段上位源，裁决①封闭清单；View 族/Component/Compute/Domain/Alias/Filter/
/// ExprOrmDataType 排除——module README 保真/降级表逐行登记）。
///
/// INV-M6（struct 封闭清单，裁决①）：Column=23 字段、Entity=30 core 字段
///   （43 _gen 项的 core 子集；13 项运行时面降 xmeta-only 移除——useGlobalCache/
///   useShard/useTenant/useWorkflow/useRevision/entityModeEnabled/kvTable/
///   maxBatchLoadSize/persistDriver/filters/components/computes/stateProp/
///   querySpace/readonly/dimensionalType/tableView 家族，ISS-0009 投影层无
///   session/缓存/字节码增强消费者）、UniqueKey=6、Index=6（tagSet 收敛）、
///   IndexColumn=2、Relation 共有 13 项 + ToOne 专有 2（oneToOne/constraint；
///   refSet 降级）+ ToMany 专有 3（keyProp/maxSize/sort）、JoinOn=4、
///   OrmModel 容器=entities+relations 面。
/// INV-M7（重复检测）：实体/列/索引按 name 唯一——`add_*` 重复名响亮
///   EDuplicate*，绝不静默覆盖（上游 KeyedList 唯一键语义投影）。
/// INV-M8（列类型绑定）：`OrmColumnModel::new` 经 INV-M1/M3 映射同步落
///   stdSqlType（规范名）与 stdDataType 两字段；未知名响亮 EUnknownType。
/// INV-M9（纯计算边界，裁决⑦）：本包零 I/O/连接/CLI；模型以 struct 直接构建
///   （xmeta/xdef 解析 = 宿主或后续，Non-Goal）。

///|
/// 模型面错误（有限枚举 suberror；含迁移 diff 的 EUnsupportedOp 单谱系——上游
/// ERR_DB_MIGRATION_SCHEMA_DIFF_* 响亮语义投影，绝不 drop+create 静默化）
pub suberror OrmModelError {
  EDuplicateEntity(String)
  EDuplicateColumn(String)
  EDuplicateIndex(String)
  EUnknownType(String)
  EUnknownEntity(String)
  EUnsupportedOp(String)
  // —— WI1 语义扩展兼容面（compat.mbt INV-C1~C7；上游 OrmModelErrors.java
  //    nop.err.orm.* 位投影，错误名对读上游 define 首参）——
  /// nop.err.orm.model.unknown-prop（别名 propPath 首段未知名）
  EUnknownProp(String)
  /// nop.err.orm.alias-must-ref-to-column-or-reference
  EAliasMustRef(String)
  /// nop.err.orm.model.enc-assisted-not-enc
  EEncAssistedNotEnc(String)
  /// nop.err.orm.model.enc-helper-unknown-column
  EEncHelperUnknownColumn(String)
  /// nop.err.orm.model.enc-helper-tag-mismatch（列名，缺角色标签名）
  EEncHelperTagMismatch(String, String)
  /// nop.err.orm.model.enc-helper-primary-key
  EEncHelperPrimaryKey(String)
  /// nop.err.orm.model.enc-helper-not-varchar
  EEncHelperNotVarchar(String)
  /// nop.err.orm.model.enc-helper-chained
  EEncHelperChained(String)
  /// nop.err.orm.model.enc-helper-tag-orphan（列名，孤儿角色标签名）
  EEncHelperTagOrphan(String, String)
  /// nop.err.orm.model.enc-helper-duplicate
  EEncHelperDuplicate(String)
  /// nop.err.orm.model.invalid-column-domain（列名，未注册 domain 名）
  EUnknownDomain(String, String)
  /// nop.err.orm.model.col-data-type-not-match-domain-definition（列名，domain 名）
  EDataTypeNotMatchDomain(String, String)
  /// nop.err.orm.model.col-no-std-sql-type（列名）
  EColNoStdSqlType(String)
}

///|
/// 列模型（裁决①封闭 23 字段；_gen/_OrmColumnModel 对读；类型位 = 规范名字符串，
/// 经 INV-M8 绑定；defaultValue/fixedValue = @vae.Value 载体，nop-core 真消费）
#derive(Eq, Debug)
pub(all) struct OrmColumnModel {
  code : String
  name : String
  std_sql_type : String
  std_data_type : String
  std_domain : String
  native_sql_type : String
  mut precision : Int32?
  mut scale : Int32?
  mut mandatory : Bool
  mut primary : Bool
  insertable : Bool
  updatable : Bool
  lazy_load : Bool
  not_gen_code : Bool
  sql_text : String
  domain : String
  default_value : @vae.Value?
  fixed_value : @vae.Value?
  comment : String
  display_name : String
  tag_set : Array[String]
  json_path : String
  prop_id : Int32?
}

///|
/// 列构造（INV-M8）：stdSqlType 规范化 + stdDataType 映射同步；别名集接受
/// （WI9a）。其余字段按上游默认位落初值（字符串位 ""、集合位空、数值位 None）。
pub fn OrmColumnModel::new(
  name : String,
  sql_type : String,
) -> OrmColumnModel raise OrmModelError {
  let canonical = resolve_sql_type(sql_type)
  {
    code: "",
    name,
    std_sql_type: canonical,
    std_data_type: default_data_type_name(canonical),
    std_domain: "",
    native_sql_type: "",
    precision: None,
    scale: None,
    mandatory: false,
    primary: false,
    insertable: true,
    updatable: true,
    lazy_load: false,
    not_gen_code: false,
    sql_text: "",
    domain: "",
    default_value: None,
    fixed_value: None,
    comment: "",
    display_name: "",
    tag_set: [],
    json_path: "",
    prop_id: None,
  }
}

///|
/// 唯一键模型（裁决①封闭 6 字段；_gen/_OrmUniqueKeyModel 对读）
#derive(Eq, Debug)
pub(all) struct OrmUniqueKeyModel {
  name : String
  columns : Array[String]
  constraint : String
  comment : String
  display_name : String
  tag_set : Array[String]
}

///|
/// 索引列模型（裁决①封闭 2 字段；_gen/_OrmIndexColumnModel 对读）
#derive(Eq, Debug)
pub(all) struct OrmIndexColumnModel {
  name : String
  desc : Bool
}

///|
/// 索引模型（裁决①封闭 6 字段；_gen/_OrmIndexModel 对读；tagSet 收敛去除）
#derive(Eq, Debug)
pub(all) struct OrmIndexModel {
  name : String
  columns : Array[OrmIndexColumnModel]
  unique : Bool
  index_type : String
  comment : String
  display_name : String
}

///|
/// 关系连接模型（裁决①封闭 4 字段；_gen/_OrmJoinOnModel 对读）
#derive(Eq, Debug)
pub(all) struct OrmJoinOnModel {
  left_prop : String
  left_value : String
  right_prop : String
  right_value : String
}

///|
/// ToOne 关系模型：共有 13 项 + 专有 one_to_one/constraint（refSet 降级名面，
/// 裁决①；_gen/_OrmReferenceModel + _OrmToOneReferenceModel 对读）
#derive(Eq, Debug)
pub(all) struct OrmToOneRelationModel {
  name : String
  ref_entity_name : String
  ref_prop_name : String
  join : OrmJoinOnModel?
  embedded : Bool
  cascade_delete : Bool
  auto_cascade_delete : Bool
  queryable : Bool
  max_batch_load_size : Int32?
  comment : String
  display_name : String
  tag_set : Array[String]
  not_gen_code : Bool
  one_to_one : Bool
  constraint : String
}

///|
/// ToMany 关系模型：共有 13 项 + 专有 key_prop/max_size/sort（裁决①；
/// _gen/_OrmToManyReferenceModel 对读）
#derive(Eq, Debug)
pub(all) struct OrmToManyRelationModel {
  name : String
  ref_entity_name : String
  ref_prop_name : String
  join : OrmJoinOnModel?
  embedded : Bool
  cascade_delete : Bool
  auto_cascade_delete : Bool
  queryable : Bool
  max_batch_load_size : Int32?
  comment : String
  display_name : String
  tag_set : Array[String]
  not_gen_code : Bool
  key_prop : String
  max_size : Int32?
  sort : String
}

///|
/// 关系族两变体（裁决①：RelationModel = ToOne + ToMany；上游抽象基类
/// OrmReferenceModel 的 MoonBit 形态 = enum 求和）
#derive(Eq, Debug)
pub(all) enum OrmRelation {
  ToOne(OrmToOneRelationModel)
  ToMany(OrmToManyRelationModel)
}

///|
/// 关系名投影（共有 name 位）
pub fn OrmRelation::name(self : OrmRelation) -> String {
  match self {
    ToOne(rel) => rel.name
    ToMany(rel) => rel.name
  }
}

///|
/// 实体模型（裁决①封闭 30 core 字段；_gen/_OrmEntityModel 对读；运行时面降级
/// 家族不入清单——INV-M6）
#derive(Eq, Debug)
pub(all) struct OrmEntityModel {
  name : String
  table_name : String
  db_schema : String
  db_catalog : String
  db_pk_name : String
  no_primary_key : Bool
  columns : Array[OrmColumnModel]
  unique_keys : Array[OrmUniqueKeyModel]
  indexes : Array[OrmIndexModel]
  relations : Array[OrmRelation]
  comment : String
  display_name : String
  tag_set : Array[String]
  sql_text : String
  aliases : Array[String]
  register_short_name : String
  not_gen_code : Bool
  use_logical_delete : Bool
  delete_flag_prop : String
  delete_version_prop : String
  version_prop : String
  tenant_prop : String
  create_time_prop : String
  update_time_prop : String
  creater_prop : String
  updater_prop : String
  shard_prop : String
  class_name : String
  label_prop : String
}

///|
/// 实体构造：name 与 tableName 落位，其余字段按上游默认位落初值（INV-M6）
pub fn OrmEntityModel::new(
  name : String,
  table_name : String,
) -> OrmEntityModel {
  {
    name,
    table_name,
    db_schema: "",
    db_catalog: "",
    db_pk_name: "",
    no_primary_key: false,
    columns: [],
    unique_keys: [],
    indexes: [],
    relations: [],
    comment: "",
    display_name: "",
    tag_set: [],
    sql_text: "",
    aliases: [],
    register_short_name: "",
    not_gen_code: false,
    use_logical_delete: false,
    delete_flag_prop: "",
    delete_version_prop: "",
    version_prop: "",
    tenant_prop: "",
    create_time_prop: "",
    update_time_prop: "",
    creater_prop: "",
    updater_prop: "",
    shard_prop: "",
    class_name: "",
    label_prop: "",
  }
}

///|
/// 按名查列（INV-M7 唯一性保证至多一个）
pub fn OrmEntityModel::find_column(
  self : OrmEntityModel,
  name : String,
) -> OrmColumnModel? {
  loop_find_column(self.columns, name)
}

///|
fn loop_find_column(
  cols : Array[OrmColumnModel],
  name : String,
) -> OrmColumnModel? {
  for col in cols {
    if col.name == name {
      return Some(col)
    }
  }
  None
}

///|
/// 追加列（INV-M7/INV-M8）：重复名响亮 EDuplicateColumn
pub fn OrmEntityModel::add_column(
  self : OrmEntityModel,
  col : OrmColumnModel,
) -> Unit raise OrmModelError {
  for existing in self.columns {
    if existing.name == col.name {
      raise OrmModelError::EDuplicateColumn(col.name)
    }
  }
  self.columns.push(col)
}

///|
/// 按名查索引
pub fn OrmEntityModel::find_index(
  self : OrmEntityModel,
  name : String,
) -> OrmIndexModel? {
  for idx in self.indexes {
    if idx.name == name {
      return Some(idx)
    }
  }
  None
}

///|
/// 追加索引（INV-M7）：重复名响亮 EDuplicateIndex
pub fn OrmEntityModel::add_index(
  self : OrmEntityModel,
  idx : OrmIndexModel,
) -> Unit raise OrmModelError {
  for existing in self.indexes {
    if existing.name == idx.name {
      raise OrmModelError::EDuplicateIndex(idx.name)
    }
  }
  self.indexes.push(idx)
}

///|
/// 追加唯一键（INV-M7）：重复名响亮 EDuplicateIndex（键/索引同名唯一面共用谱系）
pub fn OrmEntityModel::add_unique_key(
  self : OrmEntityModel,
  uk : OrmUniqueKeyModel,
) -> Unit raise OrmModelError {
  for existing in self.unique_keys {
    if existing.name == uk.name {
      raise OrmModelError::EDuplicateIndex(uk.name)
    }
  }
  self.unique_keys.push(uk)
}

///|
/// 追加关系（INV-M7）：重复名响亮 EDuplicateColumn（关系名列属性面同名唯一）
pub fn OrmEntityModel::add_relation(
  self : OrmEntityModel,
  rel : OrmRelation,
) -> Unit raise OrmModelError {
  for existing in self.relations {
    if existing.name() == rel.name() {
      raise OrmModelError::EDuplicateColumn(rel.name())
    }
  }
  self.relations.push(rel)
}

///|
/// 模型容器（裁决①：entities + relations 面；上游 OrmModel 容器位的投影——
/// 顶级 relations 为跨实体共享关系面，description/displayName/version 落容器位）
#derive(Eq, Debug)
pub(all) struct OrmModel {
  version : String
  display_name : String
  description : String
  entities : Array[OrmEntityModel]
  relations : Array[OrmRelation]
}

///|
pub fn OrmModel::new() -> OrmModel {
  {
    version: "",
    display_name: "",
    description: "",
    entities: [],
    relations: [],
  }
}

///|
/// 按名查实体
pub fn OrmModel::find_entity(self : OrmModel, name : String) -> OrmEntityModel? {
  for entity in self.entities {
    if entity.name == name {
      return Some(entity)
    }
  }
  None
}

///|
/// 按名取实体（窄化）：未知名响亮 EUnknownEntity（DDL 外键引用查找等消费位）
pub fn OrmModel::require_entity(
  self : OrmModel,
  name : String,
) -> OrmEntityModel raise OrmModelError {
  match self.find_entity(name) {
    Some(entity) => entity
    None => raise OrmModelError::EUnknownEntity(name)
  }
}

///|
/// 追加实体（INV-M7）：重复名响亮 EDuplicateEntity
pub fn OrmModel::add_entity(
  self : OrmModel,
  entity : OrmEntityModel,
) -> Unit raise OrmModelError {
  for existing in self.entities {
    if existing.name == entity.name {
      raise OrmModelError::EDuplicateEntity(entity.name)
    }
  }
  self.entities.push(entity)
}
