// 动态实体校验投影（闭裁决 (c)）+ 真/虚表读写投影形状（闭裁决 (d)）。
// 契约来源（path@commit 钉定，ISS-0045）：
// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 下
// nop-dyn/nop-dyn-dao/src/main/java/io/nop/dyn/dao/model/
// DynEntityMetaToOrmModel.java（校验六条源点 :190-194/:381-385/:415-418/
// :429/:441-490/:492-514/:553-558；transformEntityModel :185-212；
// addStdColumns :226-255；normalizePropIds :218-223；buildVirtualEntityModel
// :359-419；逆向 OrmModelToDynEntityMeta.java :52-99 mappingTable→m2m 回填）
// + nop-kernel/nop-commons/.../type/StdSqlType.java（allowPrecision/allowScale
// 矩阵与 fromStdName 别名集：INT→INTEGER / TEXT→CLOB / NUMBER→DECIMAL /
// BOOL→BOOLEAN）。
// 闭裁决 (c)：上游无字段级枚举校验——dictName 仅作列标注投影
// （:435 ret.setStdDomain 同层），枚举值运行时校验=宿主 dict 层。

///|
/// INV-DV1 StdSqlType 自建小闭集投影（闭裁决 (e)：类型名投影，不带
/// nop-commons）。成员集=jdbcType/stdDataType 声明序（StdSqlType.java
/// 枚举梯全量，含 WI9a UUID / WI9b 时区两成员）。
#derive(Eq, Debug)
pub(all) enum StdSqlType {
  Boolean
  Tinyint
  Smallint
  Integer
  Bigint
  Decimal
  Float
  Real
  Double
  Numeric
  Date
  Time
  Datetime
  TimeWithLocalTimeZone
  Timestamp
  TimestampWithLocalTimeZone
  Char
  Varchar
  Binary
  Varbinary
  Array
  Other
  Json
  Clob
  Blob
  Any
  Geometry
  Uuid
}

///|
/// allowPrecision 矩阵（StdSqlType.java 构造参 1）：仅 DECIMAL/CHAR/VARCHAR/
/// BINARY/VARBINARY 为 true。
pub fn StdSqlType::allow_precision(self : StdSqlType) -> Bool {
  match self {
    Decimal | Char | Varchar | Binary | Varbinary => true
    _ => false
  }
}

///|
/// allowScale 矩阵（构造参 2）：仅 DECIMAL 为 true。
pub fn StdSqlType::allow_scale(self : StdSqlType) -> Bool {
  self is Decimal
}

///|
/// stdDataType 投影（构造参 4；STRING 家族=BOOLEAN/CHAR/VARCHAR/JSON/CLOB/UUID
/// →"STRING"，BYTES 家族=BINARY/VARBINARY/BLOB→"BYTES"，ETC 逐成员）。
pub fn StdSqlType::std_data_type(self : StdSqlType) -> String {
  match self {
    Boolean => "BOOLEAN"
    Tinyint => "BYTE"
    Smallint => "SHORT"
    Integer => "INT"
    Bigint => "LONG"
    Decimal | Numeric => "DECIMAL"
    Float | Double => "DOUBLE"
    Real => "FLOAT"
    Date => "DATE"
    Time | TimeWithLocalTimeZone => "TIME"
    Datetime | Timestamp | TimestampWithLocalTimeZone => "DATETIME"
    Char | Varchar | Json | Clob | Uuid => "STRING"
    Binary | Varbinary | Blob => "BYTES"
    Array => "LIST"
    Other | Any => "ANY"
    Geometry => "GEOMETRY"
  }
}

///|
/// INV-DV1 fromStdName 投影（StdSqlType.java static 块：全名精确匹配
/// + 四别名 INT/TEXT/NUMBER/BOOL；大小写敏感，未知名返回 None）。
pub fn from_std_name(name : String) -> StdSqlType? {
  match name {
    "INT" => Some(Integer)
    "TEXT" => Some(Clob)
    "NUMBER" => Some(Decimal)
    "BOOL" => Some(Boolean)
    "BOOLEAN" => Some(Boolean)
    "TINYINT" => Some(Tinyint)
    "SMALLINT" => Some(Smallint)
    "INTEGER" => Some(Integer)
    "BIGINT" => Some(Bigint)
    "DECIMAL" => Some(Decimal)
    "FLOAT" => Some(Float)
    "REAL" => Some(Real)
    "DOUBLE" => Some(Double)
    "NUMERIC" => Some(Numeric)
    "DATE" => Some(Date)
    "TIME" => Some(Time)
    "DATETIME" => Some(Datetime)
    "TIME_WITH_LOCAL_TIME_ZONE" => Some(TimeWithLocalTimeZone)
    "TIMESTAMP" => Some(Timestamp)
    "TIMESTAMP_WITH_LOCAL_TIME_ZONE" => Some(TimestampWithLocalTimeZone)
    "CHAR" => Some(Char)
    "VARCHAR" => Some(Varchar)
    "BINARY" => Some(Binary)
    "VARBINARY" => Some(Varbinary)
    "ARRAY" => Some(Array)
    "OTHER" => Some(Other)
    "JSON" => Some(Json)
    "CLOB" => Some(Clob)
    "BLOB" => Some(Blob)
    "ANY" => Some(Any)
    "GEOMETRY" => Some(Geometry)
    "UUID" => Some(Uuid)
    _ => None
  }
}

///|
/// INV-DV1 toStdSqlType 投影（DynEntityMetaToOrmModel.java:553-558）：
/// 未知名显式抛 ERR_DYN_UNKNOWN_STD_SQL_TYPE。
pub fn resolve_std_sql_type(name : String) -> StdSqlType raise @model.DynError {
  match from_std_name(name) {
    Some(t) => t
    None => raise @model.mk_unknown_std_sql_type(name)
  }
}

///|
/// INV-DV1 精度缺省（DynEntityMetaToOrmModel.java:486-490，源注释「避免生成
/// VARCHAR(1) 这类必然截断数据的 DDL」）：DECIMAL=38，其余=100。
pub fn default_precision(sql_type : StdSqlType) -> Int32 {
  if sql_type is Decimal {
    38
  } else {
    100
  }
}

///|
/// INV-DV1 isValidSqlName 白名单投影（:492-502）：非空；首位 [a-zA-Z]；
/// 后续 [a-zA-Z0-9_]（数字/下标仅 i>0）。
pub fn is_valid_sql_name(name : String) -> Bool {
  if name.length() == 0 {
    return false
  }
  let mut i = 0
  for c in name {
    let valid = (c >= 'a' && c <= 'z') ||
      (c >= 'A' && c <= 'Z') ||
      (i > 0 && c >= '0' && c <= '9') ||
      (i > 0 && c == '_')
    if !valid {
      return false
    }
    i += 1
  }
  true
}

///|
/// INV-DV1 checkDefaultValue 五禁符投影（:504-514，源注释「缺省值会被下游
/// 按原文拼入 DEFAULT 子句，禁止语句分隔符与注释」）：\n、\r、`;`、`--`、
/// `/*` 任一即抛 ERR_DYN_INVALID_DEFAULT_VALUE；空值放行。
pub fn check_default_value(
  entity_name : String,
  prop_name : String,
  default_value : String?,
) -> Unit raise @model.DynError {
  match default_value {
    None => ()
    Some(v) =>
      if v.length() > 0 {
        if v.contains("\n") ||
          v.contains("\r") ||
          v.contains(";") ||
          v.contains("--") ||
          v.contains("/*") {
          raise @model.mk_invalid_default_value(entity_name, prop_name, v)
        }
      }
  }
}

///|
/// INV-DV2 列投影形状（toColumnModel :415-480 纯 struct 形，闭裁决 (d)）。
#derive(Eq, Debug)
pub(all) struct ColumnProjection {
  name : String
  /// StringHelper.camelCaseToUnderscore(propName, false) 投影。
  code : String
  display_name : String?
  /// Boolean.TRUE.equals(isMandatory)（:429）。
  mandatory : Bool
  default_value : String?
  std_domain : String?
  prop_id : Int32?
  std_sql_type : StdSqlType
  precision : Int32?
  scale : Int32?
}

///|
/// camelCaseToUnderscore 投影（nop-commons StringHelper；本面仅需小写驼峰
/// →下划线小写：camelCaseToUnderscore(name,false)）。
pub fn camel_to_underscore(name : String) -> String {
  let buf = StringBuilder()
  let mut prev_lower = false
  for c in name {
    if c >= 'A' && c <= 'Z' {
      if prev_lower {
        buf.write_char('_')
      }
      buf.write_char((c.to_int() + 32).unsafe_to_char())
      prev_lower = false
    } else {
      buf.write_char(c)
      prev_lower = c >= 'a' && c <= 'z'
    }
  }
  buf.to_string()
}

///|
/// INV-DV2 单属性 → 列投影（toColumnModel :415-480 逐句同构）：
/// 命名白名单（:415-418）→ 默认值五禁符（:504-514）→ 类型解析（:553-558）
/// → precision 缺省（:486-490）/scale 缺省 0（:441-447）→ domain 覆盖
/// （:456-480：domain 有值时以 domain.stdSqlType 重置类型+精度，
/// stdDomainName 覆盖 stdDomain）。
pub fn project_column(
  prop : @model.DynPropMeta,
  domain : @model.DynDomain?,
) -> ColumnProjection raise @model.DynError {
  if !is_valid_sql_name(prop.prop_name) {
    raise @model.mk_invalid_prop_name(prop.entity_meta_id, prop.prop_name)
  }
  check_default_value(prop.entity_meta_id, prop.prop_name, prop.default_value)
  let mut sql_type = resolve_std_sql_type(prop.std_sql_type)
  let mut precision = if sql_type.allow_precision() {
    match prop.precision {
      Some(p) => Some(p)
      None => Some(default_precision(sql_type))
    }
  } else {
    None
  }
  let mut scale = if sql_type.allow_scale() {
    Some(
      match prop.scale {
        Some(s) => s
        None => 0
      },
    )
  } else {
    None
  }
  let mut std_domain = prop.std_domain_name
  match domain {
    Some(d) => {
      sql_type = resolve_std_sql_type(d.std_sql_type)
      precision = if sql_type.allow_precision() {
        Some(
          match d.precision {
            Some(p) => p
            None => default_precision(sql_type)
          },
        )
      } else {
        None
      }
      scale = if sql_type.allow_scale() {
        Some(
          match d.scale {
            Some(s) => s
            None => 0
          },
        )
      } else {
        None
      }
      match d.std_domain_name {
        Some(name) => std_domain = Some(name)
        None => ()
      }
    }
    None => ()
  }
  {
    name: prop.prop_name,
    code: camel_to_underscore(prop.prop_name),
    display_name: prop.display_name,
    mandatory: prop.mandatory(),
    default_value: prop.default_value,
    std_domain,
    prop_id: prop.prop_id,
    std_sql_type: sql_type,
    precision,
    scale,
  }
}

///|
/// INV-DV3 别名投影形状（toAliasModel :417-427 + 虚表分支 :377-419 纯 struct
/// 形）：sysTag=别名映射后 baseCol 加 TAG_SYS（:388-392，源注释「列声明为
/// 内部字段，对外暴露只有 alias」）；eagerEditTags=虚表无映射别名加
/// TAG_EDIT+TAG_EAGER（:404-407 投影）。
#derive(Eq, Debug)
pub(all) struct AliasProjection {
  name : String
  /// 真别名=共享表列名；EAV 别名=`extFields.<name>.<stdDataType>`（:412-419）。
  prop_path : String
  sys_tag : Bool
  eager_edit_tags : Bool
}

///|
/// INV-DV3 实体读写投影形状（transformEntityModel :185-212 纯 struct 形，
/// 闭裁决 (d)）：真表=列集 + 六标准列 + propId 顺序重排（normalizePropIds
/// :218-223）；虚表=共享表 + nopObjType 过滤（:359-365）+ dynPropMapping
/// 列克隆/别名 + extFields EAV 别名 + STD_PROPS 跳过（:394-396）。
/// ORM 持久化/租户缓存/DCL 装载=宿主或 ISS-0009 域（闭裁决 (f)）。
#derive(Eq, Debug)
pub(all) struct EntityProjection {
  entity_name : String
  table_name : String
  /// isVirtualTable（:214-216）。
  is_virtual : Bool
  /// 强制 sid 主键 + EXT_UI_SHOW=X（:199-201）。
  id_column : String
  /// addStdColumns 六标准列闭面（:226-255）。
  std_columns : Array[String]
  columns : Array[ColumnProjection]
  aliases : Array[AliasProjection]
  /// 虚表=Some(实体名)（nopObjType 过滤投影 :359-365）；真表=None。
  nop_obj_type_filter : String?
  /// 虚表 addExtFields 关系克隆（:398-402）；真表=false。
  eav_ext_fields : Bool
}

///|
/// INV-DV3 实体投影（transformEntityModel :185-212 + buildVirtualEntityModel
/// :359-419 逐句同构）。shared_columns=共享 `NopDynEntity` 表列名集（虚表
/// dynPropMapping 校验源 :381-385）；domains 按 domainId 索引
/// （propMeta.getDomain() 装载面投影）。
pub fn project_entity(
  entity : @model.DynEntityMeta,
  props : Array[@model.DynPropMeta],
  domains : Map[String, @model.DynDomain],
  shared_columns : Map[String, Bool],
) -> EntityProjection raise @model.DynError {
  // 表名直接进入 DDL 生成链（:190-194）
  if !is_valid_sql_name(entity.table_name) {
    raise @model.mk_invalid_table_name(entity.entity_name, entity.table_name)
  }
  let is_virtual = entity.is_virtual()
  let columns : Array[ColumnProjection] = []
  let aliases : Array[AliasProjection] = []
  let mut next_prop_id = 1
  for prop in props {
    match prop.dyn_prop_mapping {
      Some(mapping) =>
        // 虚表映射分支（:377-392）
        if is_virtual {
          if !shared_columns.contains(mapping) {
            raise @model.mk_virtual_prop_mapping_not_valid(
              entity.entity_name,
              prop.prop_name,
              mapping,
            )
          }
          if prop.prop_name != mapping {
            // 列本身声明为内部字段，对外暴露只有 alias（:388-392）
            aliases.push({
              name: prop.prop_name,
              prop_path: mapping,
              sys_tag: true,
              eager_edit_tags: false,
            })
          }
        } else {
          let col = project_column(prop, domain_of(prop, domains))
          columns.push({ ..col, prop_id: Some(next_prop_id), })
          next_prop_id += 1
        }
      None => {
        // 无映射：STD_PROPS 跳过（:394-396）
        if @model.std_columns().contains(prop.prop_name) {
          continue
        }
        if is_virtual {
          // EAV 别名（:404-419）
          let dt = resolve_std_sql_type(prop.std_sql_type).std_data_type()
          let path = "extFields."
          aliases.push({
            name: prop.prop_name,
            prop_path: path + prop.prop_name + "." + dt,
            sys_tag: false,
            eager_edit_tags: true,
          })
        } else {
          let col = project_column(prop, domain_of(prop, domains))
          columns.push({ ..col, prop_id: Some(next_prop_id), })
          next_prop_id += 1
        }
      }
    }
  }
  {
    entity_name: entity.entity_name,
    table_name: entity.table_name,
    is_virtual,
    id_column: "sid",
    std_columns: @model.std_columns(),
    columns,
    aliases,
    nop_obj_type_filter: if is_virtual {
      Some(entity.entity_name)
    } else {
      None
    },
    eav_ext_fields: is_virtual,
  }
}

///|
/// propMeta.getDomain() 装载投影（domainId → @model.DynDomain）。
fn domain_of(
  prop : @model.DynPropMeta,
  domains : Map[String, @model.DynDomain],
) -> @model.DynDomain? {
  match prop.domain_id {
    Some(id) => domains.get(id)
    None => None
  }
}

///|
/// INV-DV4 逆向回填投影（OrmModelToDynEntityMeta.transformModule :52-99，
/// mappingTable→m2m 关系对回填 :70-97 纯 struct 形）：中间表两槽位按
/// 实体名字典序回填为关系对。
pub fn backfill_m2m_relations(
  slots : @model.MiddleTableSlots,
) -> Array[@model.DynEntityRelationMeta] {
  slots.sort_slots()
  let out : Array[@model.DynEntityRelationMeta] = []
  match slots.relation_a {
    Some(rel) => out.push(rel)
    None => ()
  }
  match slots.relation_b {
    Some(rel) => out.push(rel)
    None => ()
  }
  out
}
