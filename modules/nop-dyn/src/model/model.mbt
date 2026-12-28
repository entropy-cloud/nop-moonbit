///|
/// 动态实体模型三层闭面投影包。
/// 契约来源（path@commit 钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
/// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 下
/// nop-dyn/nop-dyn-dao/src/main/java/io/nop/dyn/dao/：
/// entity/_gen/_NopDynEntityMeta.java（17 字段闭集 :25-109）、
/// entity/_gen/_NopDynPropMeta.java（标量闭面 :25-121）、
/// entity/_gen/_NopDynDomain.java（8 字段闭集 :25-77）、
/// entity/_gen/_NopDynPage.java（7 字段 :25-84）、
/// entity/_gen/_NopDynEntityRelationMeta.java、
/// model/DynEntityMetaToOrmModel.java（m2m 两槽位冲突 :100-107）。
///
/// 闭裁决 (b)：上游 nop-dyn 零独立表单模型——form 模型在 nop-form/nop-xui
/// （独立上游模块，不在本 WI 面），不移植；本包仅携带 NopDynPage 7 字段
/// （pageContent JSON 原样携带、不解析）+ DynPropMeta.uiShow/uiControl
/// 字段级 UI 提示两字段。

///|
/// DynError suberror 面（NopDynDaoErrors.java:31-57 投影）。
#derive(Eq, Debug)
pub(all) suberror DynError {
  /// ERR_DYN_MIDDLE_ENTITY_CONFLICT（DynEntityMetaToOrmModel.java:100-107，
  /// 源注释：中间表只有两个关联槽位，第三个关系静默覆盖 relationB 会导致
  /// 该关系在生成的 ORM 模型中丢失）。参数=中间表实体名、关系名。
  EMiddleEntityConflict(String, String)
  /// ERR_DYN_UNKNOWN_STD_SQL_TYPE（toStdSqlType :553-558：StdSqlType.fromStdName
  /// 未知名显式抛）。参数=类型名。
  EUnknownStdSqlType(String)
  /// ERR_DYN_INVALID_TABLE_NAME（:190-194，源注释「表名直接进入 DDL 生成链，
  /// 必须是合法的 SQL 标识符」）。参数=实体名、表名。
  EInvalidTableName(String, String)
  /// ERR_DYN_INVALID_PROP_NAME（:415-418，源注释「属性名转换得到列 code 后
  /// 直接进入 DDL 生成链」）。参数=实体名、属性名。
  EInvalidPropName(String, String)
  /// ERR_DYN_INVALID_DEFAULT_VALUE（:504-514，源注释「缺省值会被下游按原文
  /// 拼入 DEFAULT 子句，禁止语句分隔符与注释」）。参数=实体名、属性名、默认值。
  EInvalidDefaultValue(String, String, String)
  /// ERR_DYN_VIRTUAL_ENTITY_PROP_MAPPING_NOT_VALID（:381-385：虚表
  /// dynPropMapping 指向共享表不存在列）。参数=实体名、属性名、映射列名。
  EVirtualPropMappingNotValid(String, String, String)
}

///|
/// 错误构造助手（跨包只读面——nop-tcc model/exec 先例形：变体构造子仅
/// 本包可用，跨包经 mk_ 助手构造）。
pub fn mk_unknown_std_sql_type(name : String) -> DynError {
  EUnknownStdSqlType(name)
}

///|
pub fn mk_invalid_table_name(
  entity_name : String,
  table_name : String,
) -> DynError {
  EInvalidTableName(entity_name, table_name)
}

///|
pub fn mk_invalid_prop_name(
  entity_name : String,
  prop_name : String,
) -> DynError {
  EInvalidPropName(entity_name, prop_name)
}

///|
pub fn mk_invalid_default_value(
  entity_name : String,
  prop_name : String,
  value : String,
) -> DynError {
  EInvalidDefaultValue(entity_name, prop_name, value)
}

///|
pub fn mk_virtual_prop_mapping_not_valid(
  entity_name : String,
  prop_name : String,
  mapping : String,
) -> DynError {
  EVirtualPropMappingNotValid(entity_name, prop_name, mapping)
}

///|
pub fn mk_middle_entity_conflict(
  entity_name : String,
  relation_name : String,
) -> DynError {
  EMiddleEntityConflict(entity_name, relation_name)
}

///|
/// storeType 二值闭集（_NopDynEntityMeta.java PROP_NAME_storeType；
/// DynEntityMetaToOrmModel.java:214-216 isVirtualTable）。
pub const STORE_TYPE_VIRTUAL : String = "VIRTUAL"

///|
/// 六标准列闭面（DynEntityMetaToOrmModel.java addStdColumns :226-255）。
/// 数组常量集以零参函数承载（WI11 工具链事实：pub const 仅接受不可变原始类型）。
pub fn std_columns() -> Array[String] {
  ["version", "tenantId", "createTime", "updateTime", "createdBy", "updatedBy"]
}

///|
/// INV-DY1 DynEntityMeta 17 字段闭集（_NopDynEntityMeta.java :25-109 实测 17 个
/// 标量 PROP_ID）：entityMetaId(PK)/moduleId/entityName/displayName/
/// tableName/querySpace/storeType/tagsText/isExternal/status/extConfig
/// + version + 审计四列 + remark。聚合面 module/propMetas/relationMetas/
/// functionMetas=宿主装载面，不落（闭裁决 (f)）。status 上游为裸 int。
#derive(Eq, Debug)
pub(all) struct DynEntityMeta {
  entity_meta_id : String
  module_id : String
  entity_name : String
  display_name : String
  table_name : String
  query_space : String?
  store_type : String
  tags_text : String?
  is_external : Bool?
  status : Int32?
  ext_config : String?
  version : Int32?
  created_by : String?
  create_time : String?
  updated_by : String?
  update_time : String?
  remark : String?
}

///|
pub fn DynEntityMeta::is_virtual(self : DynEntityMeta) -> Bool {
  self.store_type == STORE_TYPE_VIRTUAL
}

///|
/// INV-DY2 DynPropMeta 上游标量闭面（_NopDynPropMeta.java :25-121）：19 个业务字段
/// （propMetaId(PK)/entityMetaId/isMandatory/propName/displayName/stdSqlType/
/// precision/scale/propId/uiShow/uiControl/domainId/stdDomainName/dictName/
/// dynPropMapping/tagsText/defaultValue/extConfig/status）+ version + 审计
/// 四列 + remark。字段定义+类型+约束的源闭集：必填=isMandatory、
/// 类型=stdSqlType（StdSqlType 枚举名字符串）、长度/精度=precision/scale、
/// 域约束=domainId/stdDomainName、枚举=dictName（仅标注投影——上游无
/// 字段级枚举校验，枚举运行时=宿主 dict 层）、UI=uiShow/uiControl、
/// 虚表列映射=dynPropMapping、默认值=defaultValue。
/// 实测订正：闭裁决计「22 字段」为区间计数偏差——上游 _gen 标量 PROP_ID
/// 实测 25 个（19 业务 + version + 审计 4 + remark），本投影按上游闭面
/// 全量携带，偏差入 README/Execution 登记。
#derive(Eq, Debug)
pub(all) struct DynPropMeta {
  prop_meta_id : String
  entity_meta_id : String
  is_mandatory : Bool?
  prop_name : String
  display_name : String?
  std_sql_type : String
  precision : Int32?
  scale : Int32?
  prop_id : Int32?
  ui_show : String?
  ui_control : String?
  domain_id : String?
  std_domain_name : String?
  dict_name : String?
  dyn_prop_mapping : String?
  tags_text : String?
  default_value : String?
  ext_config : String?
  status : Int32?
  version : Int32?
  created_by : String?
  create_time : String?
  updated_by : String?
  update_time : String?
  remark : String?
}

///|
/// 必填投影谓词（DynEntityMetaToOrmModel.java:429
/// `Boolean.TRUE.equals(propMeta.getIsMandatory())`——仅投影为 ORM 列
/// mandatory 标记，运行时必填校验=宿主 ORM/validate 层）。
pub fn DynPropMeta::mandatory(self : DynPropMeta) -> Bool {
  self.is_mandatory is Some(true)
}

///|
/// INV-DY3 DynDomain 8 字段闭集（_NopDynDomain.java :25-77）：domainId(PK)/moduleId/
/// domainName/displayName/stdDomainName/stdSqlType/precision/scale
/// + version + 审计四列 + remark。
#derive(Eq, Debug)
pub(all) struct DynDomain {
  domain_id : String
  module_id : String
  domain_name : String
  display_name : String?
  std_domain_name : String?
  std_sql_type : String
  precision : Int32?
  scale : Int32?
  version : Int32?
  created_by : String?
  create_time : String?
  updated_by : String?
  update_time : String?
  remark : String?
}

///|
/// INV-DY4 关系四型（DynEntityMetaToOrmModel.java:292-330 handleRelationMeta/
/// toRelationModel：o2o/o2m/m2o/m2m）。
#derive(Eq, Debug)
pub(all) enum RelationType {
  O2O
  O2M
  M2O
  M2M
}

///|
/// 关系元闭面（_NopDynEntityRelationMeta.java 标量 PROP 闭面）：joinOn=
/// leftPropName+rightPropName 单条件；m2m 另携带 middleTableName/
/// middleEntityName 两槽位面。
#derive(Eq, Debug)
pub(all) struct DynEntityRelationMeta {
  rel_meta_id : String
  entity_meta_id : String
  ref_entity_meta_id : String
  relation_name : String
  relation_display_name : String?
  relation_type : RelationType
  middle_table_name : String?
  middle_entity_name : String?
  left_prop_name : String
  right_prop_name : String
  ref_set_key_prop : String?
  ref_set_sort : String?
  status : Int32?
  tags_text : String?
  ext_config : String?
  version : Int32?
  created_by : String?
  create_time : String?
  updated_by : String?
  update_time : String?
  remark : String?
}

///|
/// INV-DY4b m2m 中间表两槽位（DynEntityMetaToOrmModel.java MiddleTableHolder
/// :86-121 投影）：左/右表各一槽位，第三关系显式抛
/// EMiddleEntityConflict；sort 按实体名字典序（:110-121）。
#derive(Eq, Debug)
pub(all) struct MiddleTableSlots {
  mut entity_model_a : String
  mut relation_a : DynEntityRelationMeta?
  mut entity_model_b : String?
  mut relation_b : DynEntityRelationMeta?
}

///|
pub fn MiddleTableSlots::new(entity_model_a : String) -> MiddleTableSlots {
  { entity_model_a, relation_a: None, entity_model_b: None, relation_b: None, }
}

///|
/// 第三关系显式抛（DynEntityMetaToOrmModel.java:100-107 源注释投影）。
pub fn MiddleTableSlots::add_relation(
  self : MiddleTableSlots,
  entity_model : String,
  rel : DynEntityRelationMeta,
) -> Unit raise DynError {
  if self.relation_a is None {
    self.entity_model_a = entity_model
    self.relation_a = Some(rel)
  } else if self.relation_b is None {
    self.entity_model_b = Some(entity_model)
    self.relation_b = Some(rel)
  } else {
    raise EMiddleEntityConflict(self.entity_model_a, rel.relation_name)
  }
}

///|
/// 槽位排序：按实体名字典序（DynEntityMetaToOrmModel.java sort :110-121）。
pub fn MiddleTableSlots::sort_slots(self : MiddleTableSlots) -> Unit {
  match self.entity_model_b {
    Some(b) =>
      if self.entity_model_a.compare(b) > 0 {
        let tmp_name = self.entity_model_a
        let tmp_rel = self.relation_a
        self.entity_model_a = b
        self.relation_a = self.relation_b
        self.entity_model_b = Some(tmp_name)
        self.relation_b = tmp_rel
      }
    None => ()
  }
}

///|
/// INV-DY5 NopDynPage 7 字段闭面（_NopDynPage.java :25-84）：pageId(PK)/moduleId/
/// pageName/pageGroup/pageSchemaType/pageContent/status + version + 审计
/// 四列 + remark。pageContent 为 JSON 组件存储的页面 schema 原样携带
/// （闭裁决 (b)：非结构化表单模型，不解析；页面/表单渲染=宿主）。
#derive(Eq, Debug)
pub(all) struct DynPage {
  page_id : String
  module_id : String
  page_name : String
  page_group : String?
  page_schema_type : String?
  page_content : String?
  status : Int32?
  version : Int32?
  created_by : String?
  create_time : String?
  updated_by : String?
  update_time : String?
  remark : String?
}
