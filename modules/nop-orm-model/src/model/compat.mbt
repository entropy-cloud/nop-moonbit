/// nop-orm-model/model：WI1 ORM 模型语义扩展兼容面（nop-orm-compat WI1 DELTA
/// ①~⑦；上游探针钉 path@commit 存在且为 HEAD 祖先，ISS-0045）：
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master
/// @5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下
/// `nop-persistence/nop-orm-model/src/main/java/io/nop/orm/model/`。
///
/// 本文件为**加法扩展**：不改动既有封闭 struct 字段清单（INV-M6 不动面），扩展位
/// 以独立 ext struct 装载（README 保真/降级表 WI1 行登记）。
///
/// INV-C1（alias propPath 语义，上游 `init/OrmEntityModelInitializer.java`
///   checkPropNames（alias 段 ~L577-589）+ `OrmAliasModel.java` propPath 位 +
///   `OrmModelErrors.java` `nop.err.orm.alias-must-ref-to-column-or-reference`/
///   `nop.err.orm.model.unknown-prop`）：别名 propPath 首段必须解析到本实体
///   列/关联/组件；未知名响亮 EUnknownProp，命中别名类别响亮 EAliasMustRef——
///   fail-closed，绝不静默忽略。
/// INV-C2（enc 加密辅助列契约，上游 `init/OrmEncAssistedModelValidator.java`
///   逐规则 + `OrmModelConstants.java` TAG_ENC/TAG_ENC_ASSISTED/TAG_ENC_LIKE +
///   EXT_ENC_ASSISTED/EXT_ENC_LIKE 位）：主列（tagSet 含 enc）经 ext:enc-assisted /
///   ext:enc-like 指向同实体辅助列；辅助列须带对应角色标签、非主键、VARCHAR、
///   不得链式声明、不得被多个主列引用、孤儿角色标签响亮——全部 fail-closed。
/// INV-C3（masked/dict 投影，上游 `OrmModelConstants.java` TAG_MASKED/EXT_DICT +
///   `loader/OrmModelLoader.java` ext dict 合入 baseModel 位）：masked = 列
///   tagSet 名标签投影；dict = ext struct 的 `ext:dict` 名投影（纯模型位）。
/// INV-C4（JSON 组件字段位，上游 `OrmComponentModel.java`/
///   `_gen/_OrmComponentPropModel.java` 字段集）：组件在既有降级清单内，本版仅钉
///   字段位（name/props + prop name/column）+ 重复检测，语义面降级登记（README）。
/// INV-C5（主键策略面，上游 `OrmEntityModel.java` idProp 装配 +
///   `init/OrmEntityModelInitializer.java` buildPkNames + `OrmCompositePKModel.java`）：
///   无主键/单键/复合键三态由 primary 列集合派生（声明序），单键名=buildPkNames
///   投影；`OrmCompositePKModel` = 复合键列名封闭清单。
/// INV-C6（domain 同步，上游 `init/OrmModelInitializer.java#syncDomains` +
///   `_gen/_OrmDomainModel.java` 字段位）：domain 未知名响亮 EUnknownDomain；
///   stdDomain/stdSqlType 冲突 = warn（返回警告名集合，不中断）；
///   stdDataType 冲突响亮 EDataTypeNotMatchDomain（上游 throw 位）；precision/scale
///   仅在列为空位时回填；末尾列无 stdSqlType 响亮 EColNoStdSqlType，无 stdDataType
///   时按 INV-M1 映射回填（上游回退同构）。
/// INV-C7（fail-closed 边界登记，计划 Closed Adjudication (d)）：view-entity 派生 /
///   useTenant 运行时过滤 / useShard 路由在 WI1 仅登记模型位存在；`OrmEntityExtModel`
///   校验遇到即响亮 EUnsupportedOp（错误名入 README 降级表），绝不静默忽略。
/// INV-C8（纯计算边界，INV-M9 同构）：本面零 I/O/连接/DDL；证据=模型级契约测试
///   （构造模型对象→断言语义结果/错误投影），DDL/真实 DB = 后续 WI（db-schema
///   WI1 矩阵后的 DDL/建库对照）。

///|
/// 别名模型（INV-C1；上游 OrmAliasModel 的 propPath 语义投影——既有
/// `OrmEntityModel.aliases` 名字数组面保留不动，显式路径面落本 struct）
#derive(Eq, Debug)
pub(all) struct OrmAliasModel {
  name : String
  prop_path : String
  display_name : String
  comment : String
}

///|
/// 列扩展位模型（INV-C2/C3；上游 IColumnModel prop_get("ext:*") 的封闭投影——
/// 列本体封闭清单不动，ext 位按列名外挂）
#derive(Eq, Debug)
pub(all) struct OrmColumnExtModel {
  col_name : String
  /// `ext:dict` 名位（INV-C3）
  ext_dict : String
  /// `ext:enc-assisted` 指向的同实体辅助列名（INV-C2）
  ext_enc_assisted : String
  /// `ext:enc-like` 指向的同实体辅助列名（INV-C2）
  ext_enc_like : String
}

///|
/// JSON 组件属性字段位（INV-C4；上游 _gen/_OrmComponentPropModel 的 name/column
/// 字段位投影）
#derive(Eq, Debug)
pub(all) struct OrmComponentPropModel {
  name : String
  column : String
}

///|
/// JSON 组件字段位（INV-C4；上游 OrmComponentModel 字段位投影；语义面降级登记）
#derive(Eq, Debug)
pub(all) struct OrmComponentModel {
  name : String
  display_name : String
  props : Array[OrmComponentPropModel]
}

///|
/// 追加组件属性（INV-M7 同构）：重复名响亮 EDuplicateColumn
pub fn OrmComponentModel::add_prop(
  self : OrmComponentModel,
  prop : OrmComponentPropModel,
) -> Unit raise OrmModelError {
  for existing in self.props {
    if existing.name == prop.name {
      raise OrmModelError::EDuplicateColumn(prop.name)
    }
  }
  self.props.push(prop)
}

///|
/// 复合主键模型（INV-C5；上游 OrmCompositePKModel 的列名封闭清单投影）
#derive(Eq, Debug)
pub(all) struct OrmCompositePkModel {
  columns : Array[String]
}

///|
/// 主键策略三态（INV-C5：无主键 / 单键 / 复合键）
#derive(Eq, Debug)
pub(all) enum OrmPkStrategy {
  PkNone
  PkSingle(String)
  PkComposite(OrmCompositePkModel)
}

///|
/// 主键策略派生（INV-C5）：primary 列集合（声明序）→ PkNone/PkSingle/PkComposite；
/// 复合键列名序 = buildPkNames 投影（pkColumns 声明序）
pub fn OrmEntityModel::pk_strategy(self : OrmEntityModel) -> OrmPkStrategy {
  let pk : Array[String] = []
  for col in self.columns {
    if col.primary {
      pk.push(col.name)
    }
  }
  match pk.length() {
    0 => PkNone
    1 => PkSingle(pk[0])
    _ => PkComposite({ columns: pk, })
  }
}

///|
/// domain 模型（INV-C6；_gen/_OrmDomainModel 字段位投影：displayName/name/
/// precision/scale/stdDataType/stdDomain + stdSqlType 位；空串/None = 上游 null）
#derive(Eq, Debug)
pub(all) struct OrmDomainModel {
  name : String
  display_name : String
  std_domain : String
  std_sql_type : String
  std_data_type : String
  precision : Int32?
  scale : Int32?
}

///|
/// 实体扩展位模型（INV-C1/C2/C7；ext struct 面不触既有封闭清单——README WI1 行）
#derive(Eq, Debug)
pub(all) struct OrmEntityExtModel {
  entity_name : String
  /// 别名显式路径面（INV-C1）
  aliases : Array[OrmAliasModel]
  /// 列 ext 位（dict/enc 引用），按列名挂载（INV-C2/C3）
  col_ext : Array[OrmColumnExtModel]
  /// JSON 组件字段位（INV-C4）
  components : Array[OrmComponentModel]
  /// 分表模型位存在性（INV-C7 fail-closed 边界）
  use_shard : Bool
  /// 多租户模型位存在性（INV-C7 fail-closed 边界）
  use_tenant : Bool
  /// view-entity 派生模型位存在性（INV-C7 fail-closed 边界）
  view_entity : Bool
}

///|
pub fn OrmEntityExtModel::new(entity_name : String) -> OrmEntityExtModel {
  {
    entity_name,
    aliases: [],
    col_ext: [],
    components: [],
    use_shard: false,
    use_tenant: false,
    view_entity: false,
  }
}

///|
/// 追加别名（INV-C1 语义在此落）：propPath 首段必须解析到本实体列/关联/组件名；
/// 未知名响亮 EUnknownProp（上游 ERR_ORM_UNKNOWN_PROP 位）；命中别名类别响亮
/// EAliasMustRef（上游 ERR_ORM_ALIAS_MUST_REF_TO_COLUMN_OR_REFERENCE 位）
pub fn OrmEntityExtModel::add_alias(
  self : OrmEntityExtModel,
  entity : OrmEntityModel,
  alias_model : OrmAliasModel,
) -> Unit raise OrmModelError {
  validate_alias_path(entity, self, alias_model)
  self.aliases.push(alias_model)
}

///|
/// 追加列 ext 位（INV-C2/C3）：重复列名响亮 EDuplicateColumn
pub fn OrmEntityExtModel::add_col_ext(
  self : OrmEntityExtModel,
  ext : OrmColumnExtModel,
) -> Unit raise OrmModelError {
  for existing in self.col_ext {
    if existing.col_name == ext.col_name {
      raise OrmModelError::EDuplicateColumn(ext.col_name)
    }
  }
  self.col_ext.push(ext)
}

///|
/// 按列名取 ext 位（至多一个，INV-M7 同构去重保证）
pub fn OrmEntityExtModel::find_col_ext(
  self : OrmEntityExtModel,
  col_name : String,
) -> OrmColumnExtModel? {
  for ext in self.col_ext {
    if ext.col_name == col_name {
      return Some(ext)
    }
  }
  None
}

///|
/// 模型扩展容器（INV-C6/C7：domain 注册表 + 各实体 ext 位）
#derive(Eq, Debug)
pub(all) struct OrmModelExt {
  domains : Array[OrmDomainModel]
  entity_ext : Array[OrmEntityExtModel]
}

///|
pub fn OrmModelExt::new() -> OrmModelExt {
  { domains: [], entity_ext: [], }
}

///|
/// 注册 domain（INV-M7 同构）：重复名响亮 EDuplicateEntity（注册表唯一键面）
pub fn OrmModelExt::add_domain(
  self : OrmModelExt,
  domain : OrmDomainModel,
) -> Unit raise OrmModelError {
  for existing in self.domains {
    if existing.name == domain.name {
      raise OrmModelError::EDuplicateEntity(domain.name)
    }
  }
  self.domains.push(domain)
}

///|
/// 按名查 domain
pub fn OrmModelExt::find_domain(
  self : OrmModelExt,
  name : String,
) -> OrmDomainModel? {
  for domain in self.domains {
    if domain.name == name {
      return Some(domain)
    }
  }
  None
}

///|
/// 挂载实体 ext 位（INV-M7 同构）：重复实体名响亮 EDuplicateEntity
pub fn OrmModelExt::add_entity_ext(
  self : OrmModelExt,
  ext : OrmEntityExtModel,
) -> Unit raise OrmModelError {
  for existing in self.entity_ext {
    if existing.entity_name == ext.entity_name {
      raise OrmModelError::EDuplicateEntity(ext.entity_name)
    }
  }
  self.entity_ext.push(ext)
}

///|
/// 按实体名取 ext 位
pub fn OrmModelExt::find_entity_ext(
  self : OrmModelExt,
  entity_name : String,
) -> OrmEntityExtModel? {
  for ext in self.entity_ext {
    if ext.entity_name == entity_name {
      return Some(ext)
    }
  }
  None
}

///|
/// masked 投影（INV-C3）：列 tagSet 含 `masked` 名标签（上游 TAG_MASKED 位）
pub fn OrmColumnModel::is_masked(self : OrmColumnModel) -> Bool {
  self.has_tag("masked")
}

///|
/// 列 tagSet 名标签包含判定（上游 ITagSetSupport.containsTag 位投影）
pub fn OrmColumnModel::has_tag(self : OrmColumnModel, tag : String) -> Bool {
  for existing in self.tag_set {
    if existing == tag {
      return true
    }
  }
  false
}

///|
/// dict 名投影（INV-C3）：列的 `ext:dict` 名位（未挂载 ext 位 = 无 dict）
pub fn OrmEntityExtModel::col_dict(
  self : OrmEntityExtModel,
  col_name : String,
) -> String {
  match self.find_col_ext(col_name) {
    Some(ext) => ext.ext_dict
    None => ""
  }
}

///|
/// 别名路径校验（INV-C1）：首段解析列/关联/组件名；未知名但命中别名类别 →
/// EAliasMustRef（上游类别校验位）；完全不知名 → EUnknownProp（上游
/// ERR_ORM_UNKNOWN_PROP 位）
fn validate_alias_path(
  entity : OrmEntityModel,
  ext : OrmEntityExtModel,
  alias_model : OrmAliasModel,
) -> Unit raise OrmModelError {
  let first = first_part(alias_model.prop_path)
  let is_column = entity.find_column(first) is Some(_)
  let is_relation = loop_relation_named(entity.relations, first)
  let is_component = loop_component_named(ext.components, first)
  if is_column || is_relation || is_component {
    return
  }
  // 上游两段式投影：名存在于别名类别（含别名自引用）= alias-must-ref 位；
  // 完全不知名 = unknown-prop 位
  if loop_alias_named(ext.aliases, first) || entity.aliases.contains(first) {
    raise OrmModelError::EAliasMustRef(first)
  }
  raise OrmModelError::EUnknownProp(first)
}

///|
/// propPath 首段截取（上游 StringHelper.firstPart(propPath, '.') 位投影）
fn first_part(path : String) -> String {
  let mut end = path.length()
  for i in 0..<path.length() {
    match path.get_char(i) {
      Some('.') => {
        end = i
        break
      }
      _ => ()
    }
  }
  path[:end].to_owned()
}

///|
fn loop_relation_named(rels : Array[OrmRelation], name : String) -> Bool {
  for rel in rels {
    if rel.name() == name {
      return true
    }
  }
  false
}

///|
fn loop_component_named(
  comps : Array[OrmComponentModel],
  name : String,
) -> Bool {
  for comp in comps {
    if comp.name == name {
      return true
    }
  }
  false
}

///|
fn loop_alias_named(aliases : Array[OrmAliasModel], name : String) -> Bool {
  for alias_model in aliases {
    if alias_model.name == name {
      return true
    }
  }
  false
}

///|
/// enc 加密辅助列契约校验（INV-C2；上游 OrmEncAssistedModelValidator.validate
/// 逐规则投影；两段式：先主列→辅助列引用校验，再孤儿角色标签校验）
pub fn OrmEntityExtModel::validate_enc_assisted(
  self : OrmEntityExtModel,
  entity : OrmEntityModel,
) -> Unit raise OrmModelError {
  // 上游 referencedHelpers（entity 级去重表）
  let referenced : Array[String] = []
  for col in entity.columns {
    let assisted = match self.find_col_ext(col.name) {
      Some(ext) => ext.ext_enc_assisted
      None => ""
    }
    let like = match self.find_col_ext(col.name) {
      Some(ext) => ext.ext_enc_like
      None => ""
    }
    if assisted == "" && like == "" {
      continue
    }
    // ERR_ORM_ENC_ASSISTED_NOT_ENC：声明了引用但主列无 enc 标签
    if !col.has_tag("enc") {
      raise OrmModelError::EEncAssistedNotEnc(col.name)
    }
    check_enc_helper_ref(
      self, entity, col, assisted, "enc-assisted", referenced,
    )
    check_enc_helper_ref(self, entity, col, like, "enc-like", referenced)
  }
  for col in entity.columns {
    check_enc_helper_tag_referenced(col, "enc-assisted", referenced)
    check_enc_helper_tag_referenced(col, "enc-like", referenced)
  }
}

///|
/// 单条主列→辅助列引用校验（上游 checkEncHelperRef 逐规则投影）
fn check_enc_helper_ref(
  ext : OrmEntityExtModel,
  entity : OrmEntityModel,
  master : OrmColumnModel,
  helper_name : String,
  expected_tag : String,
  referenced : Array[String],
) -> Unit raise OrmModelError {
  if helper_name == "" {
    return
  }
  let _ = entity
  let helper = match entity.find_column(helper_name) {
    Some(h) => h
    None => raise OrmModelError::EEncHelperUnknownColumn(helper_name)
  }
  // ERR_ORM_ENC_HELPER_CHAINED：自引用
  if helper.name == master.name {
    raise OrmModelError::EEncHelperChained(helper_name)
  }
  // ERR_ORM_ENC_HELPER_TAG_MISMATCH：缺角色标签
  if !helper.has_tag(expected_tag) {
    raise OrmModelError::EEncHelperTagMismatch(helper_name, expected_tag)
  }
  // ERR_ORM_ENC_HELPER_PRIMARY_KEY
  if helper.primary {
    raise OrmModelError::EEncHelperPrimaryKey(helper_name)
  }
  // ERR_ORM_ENC_HELPER_NOT_VARCHAR（规范名面比较，INV-M5 解析失败则响亮）
  if resolve_sql_type(helper.std_sql_type) != "VARCHAR" {
    raise OrmModelError::EEncHelperNotVarchar(helper_name)
  }
  // ERR_ORM_ENC_HELPER_CHAINED：辅助列自身不得再声明引用
  if ext.find_col_ext(helper_name) is Some(helper_ext) {
    if helper_ext.ext_enc_assisted != "" || helper_ext.ext_enc_like != "" {
      raise OrmModelError::EEncHelperChained(helper_name)
    }
  }
  // ERR_ORM_ENC_HELPER_DUPLICATE：被多个主列引用
  for existing in referenced {
    if existing == helper_name {
      raise OrmModelError::EEncHelperDuplicate(helper_name)
    }
  }
  referenced.push(helper_name)
}

///|
/// 孤儿角色标签校验（上游 checkEncHelperTagReferenced 位投影）
fn check_enc_helper_tag_referenced(
  col : OrmColumnModel,
  tag : String,
  referenced : Array[String],
) -> Unit raise OrmModelError {
  if !col.has_tag(tag) {
    return
  }
  for existing in referenced {
    if existing == col.name {
      return
    }
  }
  // ERR_ORM_ENC_HELPER_TAG_ORPHAN：角色标签未被任何主列引用
  raise OrmModelError::EEncHelperTagOrphan(col.name, tag)
}

///|
/// domain 同步（INV-C6；上游 syncDomains 逐规则投影）：warn 名集合仅供
/// `sync_entity_domains` 收集，本入口单列投影不返回警告
pub fn sync_column_domain(
  col : OrmColumnModel,
  domain : OrmDomainModel,
) -> OrmColumnModel raise OrmModelError {
  sync_column_domain_warn(col, domain, [])
}

///|
/// domain 同步 + warn 收集（sync_entity_domains 消费；列按同步结果新建返回，
/// struct 不可变位投影上游 setter 序）
fn sync_column_domain_warn(
  col : OrmColumnModel,
  domain : OrmDomainModel,
  warnings : Array[String],
) -> OrmColumnModel raise OrmModelError {
  let mut std_domain = col.std_domain
  let mut std_sql_type = col.std_sql_type
  let mut std_data_type = col.std_data_type
  if domain.std_domain != "" {
    if std_domain != "" && std_domain != domain.std_domain {
      warnings.push("nop.orm.col-std-domain-not-sync-with-domain-definition")
    }
    std_domain = domain.std_domain
  }
  if domain.std_sql_type != "" {
    let canonical = resolve_sql_type(domain.std_sql_type)
    if std_sql_type != "" && resolve_sql_type(std_sql_type) != canonical {
      warnings.push("nop.orm.col-std-sql-type-not-sync-with-domain-definition")
    }
    std_sql_type = canonical
  }
  if domain.std_data_type != "" {
    if std_data_type != "" && std_data_type != domain.std_data_type {
      // 上游 throw 位：ERR_ORM_MODEL_COL_DATA_TYPE_NOT_MATCH_DOMAIN_DEFINITION
      raise OrmModelError::EDataTypeNotMatchDomain(col.name, domain.name)
    }
    std_data_type = domain.std_data_type
  }
  let precision = match col.precision {
    Some(_) => col.precision
    None => domain.precision
  }
  let scale = match col.scale {
    Some(_) => col.scale
    None => domain.scale
  }
  // 末尾位（上游 syncDomains 尾段）：无 stdSqlType 响亮 EColNoStdSqlType；
  // 无 stdDataType 按正向映射回填
  if std_sql_type == "" {
    raise OrmModelError::EColNoStdSqlType(col.name)
  }
  if std_data_type == "" {
    std_data_type = default_data_type_name(std_sql_type)
  }
  { ..col, std_domain, std_sql_type, std_data_type, precision, scale, }
}

///|
/// 实体级 domain 同步（INV-C6）：逐列应用已注册 domain（col.domain 名位）；
/// 未注册名响亮 EUnknownDomain（上游 ERR_ORM_MODEL_INVALID_COLUMN_DOMAIN 位）；
/// 返回 warn 名集合（warn-vs-throw 契约的 warn 半面），列同步结果回填实体
pub fn OrmModelExt::sync_entity_domains(
  self : OrmModelExt,
  entity : OrmEntityModel,
) -> Array[String] raise OrmModelError {
  let warnings : Array[String] = []
  for i, col in entity.columns {
    if col.domain == "" {
      // 无 domain 列仍走上游末尾位：无 stdSqlType 响亮 / 无 stdDataType 回填
      if col.std_sql_type == "" {
        raise OrmModelError::EColNoStdSqlType(col.name)
      }
      if col.std_data_type == "" {
        entity.columns[i] = {
          ..col,
          std_data_type: default_data_type_name(col.std_sql_type),
        }
      }
      continue
    }
    let domain = match self.find_domain(col.domain) {
      Some(d) => d
      None => raise OrmModelError::EUnknownDomain(col.name, col.domain)
    }
    entity.columns[i] = sync_column_domain_warn(col, domain, warnings)
  }
  warnings
}

///|
/// fail-closed 边界校验（INV-C7）：view-entity 派生 / useTenant 运行时过滤 /
/// useShard 路由模型位存在即响亮 EUnsupportedOp（错误名入 README 降级表；
/// 上游 `_gen/_OrmEntityModel` useShard/useTenant/View 族模型位的 WI1 未支持面）
pub fn OrmEntityExtModel::validate_boundaries(
  self : OrmEntityExtModel,
) -> Unit raise OrmModelError {
  if self.view_entity {
    raise OrmModelError::unsupported(
      "nop.orm.model.boundary-unsupported: view-entity-inheritance",
    )
  }
  if self.use_tenant {
    raise OrmModelError::unsupported(
      "nop.orm.model.boundary-unsupported: use-tenant-runtime-filter",
    )
  }
  if self.use_shard {
    raise OrmModelError::unsupported(
      "nop.orm.model.boundary-unsupported: use-shard-routing",
    )
  }
}

///|
/// 模型级初始化校验入口（上游 OrmModelInitializer/注册校验器的模型面投影）：
/// 逐实体跑 fail-closed 边界（INV-C7）+ 别名路径（INV-C1）+ enc 契约（INV-C2）；
/// domain 同步为独立显式步（sync_entity_domains，上游 syncDomains 同构分离）
pub fn OrmModelExt::validate(
  self : OrmModelExt,
  model : OrmModel,
) -> Unit raise OrmModelError {
  for entity in model.entities {
    match self.find_entity_ext(entity.name) {
      Some(ext) => {
        ext.validate_boundaries()
        for alias_model in ext.aliases {
          validate_alias_path(entity, ext, alias_model)
        }
        ext.validate_enc_assisted(entity)
      }
      None => ()
    }
  }
}
