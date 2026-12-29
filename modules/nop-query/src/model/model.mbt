/// INV-QM1：QueryBean/QueryFieldBean/QuerySourceBean/OrderFieldBean/GroupFieldBean 结构逐字投影
/// （上游 nop-kernel/nop-api-core/src/main/java/io/nop/api/core/beans/query/*.java @5b0e96ca，
/// ISS-0045 形 path@commit 钉定于 plan Current Baseline）。
/// INV-QM2：透传清单封闭常量（11 项，逐字 = MdxQuerySplitter.getMainQuery）。
/// INV-QM3：校验序封闭——aggregates → expression → formula → label 唯一（⑤裁决钉定）。
/// INV-QM4：label 派生 = alias ?? aggFunc(name) ?? name（上游 QueryFieldBean.getLabel 逐字）。
/// INV-QM5：维度推断三规则（③裁决：显式 → groupBy → 非聚合回退主键 → 全聚合全局聚合）。

///|
/// QueryBean 逐字投影。偏差声明：`filter` 以 nop-eql `Cond` 承载（上游 TreeBean=宿主面，
/// 子查询维度过滤构造直接复用 Cond/Expr 面，⑥裁决）；`aggregates` 以存在性 Bool 承载
/// （上游 List<QueryAggregateFieldBean>，本面即不支持属性，validate 报错，无字段级载荷）；
/// `timeout` 保留（透传清单明确排除，见 INV-QM2）。
#derive(Eq, Debug)
pub(all) struct QueryBean {
  name : String?
  offset : Int64
  limit : Int32
  cursor : String?
  find_prev : Bool
  distinct : Bool
  fields : Array[QueryFieldBean]?
  aggregates : Bool
  source_name : String?
  dim_fields : Array[String]?
  joins : Array[QuerySourceBean]?
  left_join_props : Array[String]?
  filter : @eql.Cond?
  order_by : Array[OrderFieldBean]?
  group_by : Array[GroupFieldBean]?
  timeout : Int32?
  disable_logical_delete : Bool
}

///|
/// QueryFieldBean 逐字投影。偏差声明：`expression`（上游 TreeBean）以存在性 Bool 承载
/// （`has_expression`）——validate 阶段即报 query-unsupported-field-attr，无消费方、无载荷语义
/// （上游 checkFieldAttr 同判）；`formula` 逐字 String?。
#derive(Eq, Debug)
pub(all) struct QueryFieldBean {
  owner : String?
  name : String
  alias_name : String?
  agg_func : String?
  has_expression : Bool
  formula : String?
  internal : Bool
}

///|
/// OrderFieldBean 逐字投影（缺省升序；nullsFirst 三态）。
#derive(Eq, Debug)
pub(all) struct OrderFieldBean {
  owner : String?
  name : String
  desc : Bool
  nulls_first : Bool?
}

///|
/// GroupFieldBean 逐字投影。
#derive(Eq, Debug)
pub(all) struct GroupFieldBean {
  owner : String?
  name : String
}

///|
/// QueryJoinConditionBean 逐字投影（leftField/rightField 可空位）。
#derive(Eq, Debug)
pub(all) struct JoinConditionBean {
  left_field : String?
  right_field : String?
}

///|
/// QuerySourceBean 逐字投影（显式 join 子表；alias/source_name 上游按非空约定使用，
/// 编码为必填 String——偏差声明）。
#derive(Eq, Debug)
pub(all) struct QuerySourceBean {
  source_name : String
  join_alias : String
  filter : @eql.Cond?
  dim_fields : Array[String]?
  join_type : String?
  conditions : Array[JoinConditionBean]?
}

///|
/// INV-QM4：label 派生（alias ?? aggFunc(name) ?? name）。
pub fn QueryFieldBean::label(self : QueryFieldBean) -> String {
  match self.alias_name {
    Some(a) => a
    None =>
      match self.agg_func {
        Some(f) => "\{f}(\{self.name})"
        None => self.name
      }
  }
}

///|
/// INV-QM2：主查询透传清单封闭常量（11 项，逐字；groupBy=复制语义、timeout=明确排除）。
/// 函数承载（工具链事实：Array 类型非法 const，WI8 先例）。
pub fn pass_through_fields() -> Array[String] {
  [
    "name", "sourceName", "filter", "cursor", "groupBy", "orderBy", "limit", "offset",
    "distinct", "leftJoinProps", "disableLogicalDelete",
  ]
}

///|
/// 结构化查询模型错误面（suberror；上游 OrmErrors 同形投影：unsupported-field-attr /
/// duplicate-field-label / no-dim-fields / dim-fields-mismatch / invalid-join）。
#derive(Eq, Debug)
pub(all) suberror QueryModelError {
  EUnsupportedFieldAttr(attr~ : String)
  EDuplicateFieldLabel(label~ : String)
  ENoDimFields(source_name~ : String)
  EDimFieldsMismatch(source_name~ : String, sub_source_name~ : String)
  EInvalidJoin(collection_name~ : String)
  EUnknownRelation(owner_alias~ : String)
  EUnsupportedFilterOp(op~ : String)
  EInvalidPropPath(path~ : String)
  EKindMismatch(sql_name~ : String, kind~ : String)
}

///|
/// INV-QM3：校验序封闭（⑤裁决钉定）——
/// ①query 级 aggregates（上游 split() 首检）；②逐字段按 fields 声明序：
/// expression → formula（上游 checkFieldAttr）→ label 唯一（上游 splitFields labels 集合）。
pub fn validate_query(query : QueryBean) -> Unit raise QueryModelError {
  if query.aggregates {
    raise QueryModelError::EUnsupportedFieldAttr(attr="aggregates")
  }
  match query.fields {
    Some(fields) => {
      let labels : Map[String, Bool] = Map::from_array([])
      for field in fields {
        if field.has_expression {
          raise QueryModelError::EUnsupportedFieldAttr(attr="expression")
        }
        match field.formula {
          Some(_) =>
            raise QueryModelError::EUnsupportedFieldAttr(attr="formula")
          None => ()
        }
        let label = field.label()
        match labels.get(label) {
          Some(_) => raise QueryModelError::EDuplicateFieldLabel(label~)
          None => labels.set(label, true)
        }
      }
    }
    None => ()
  }
}

///|
/// 主查询字段集是否含聚合字段（上游 containsAggFunc）。
pub fn has_agg_func(fields : Array[QueryFieldBean]) -> Bool {
  for f in fields {
    match f.agg_func {
      Some(_) => return true
      None => ()
    }
  }
  false
}

///|
/// 非聚合字段名序列（上游 getNonAggFields——按 fields 声明序）。
pub fn non_agg_field_names(fields : Array[QueryFieldBean]) -> Array[String] {
  let ret : Array[String] = []
  for field in fields {
    match field.agg_func {
      None => ret.push(field.name)
      Some(_) => ()
    }
  }
  ret
}

///|
/// 维度推断结果：dim_fields（可空序）+ global_agg（全聚合无维度=全局聚合，只产一行）。
#derive(Eq, Debug)
pub(all) struct MainDimPlan {
  dim_fields : Array[String]
  global_agg : Bool
}

///|
/// INV-QM5：主查询维度推断三规则（③裁决；上游 MdxQuerySplitter.getMainQuery 同形）。
/// 前置：调用方已将聚合查询的非聚合字段追加进 group_by（上游 addGroupField 先于推断）。
/// 规则一：显式 dimFields 非空 → 逐字采用；
/// 规则二：groupBy 非空 → groupBy 字段名序列（复制不透传）；
/// 规则三：无聚合 → 回退主键列（resolver 注入）；有聚合且无 groupBy → 全局聚合（空维度，
/// 子表字段声明显式报错由 split 面承载 ENoDimFields）。
pub fn infer_main_dims(
  main_fields : Array[QueryFieldBean],
  dim_fields : Array[String]?,
  group_by : Array[GroupFieldBean]?,
  pk_columns : Array[String],
) -> MainDimPlan {
  if dim_fields is Some(ds) {
    if ds.length() > 0 {
      return { dim_fields: ds, global_agg: false, }
    }
  }
  if group_by is Some(gs) {
    if gs.length() > 0 {
      let names : Array[String] = []
      for g in gs {
        names.push(g.name)
      }
      return { dim_fields: names, global_agg: false, }
    }
  }
  if !has_agg_func(main_fields) {
    return { dim_fields: pk_columns, global_agg: false, }
  }
  { dim_fields: [], global_agg: true, }
}

///|
/// groupBy 字段名命中（上游 containsGroupField）。
pub fn contains_group_field(
  group_by : Array[GroupFieldBean],
  name : String,
) -> Bool {
  for g in group_by {
    if g.name == name {
      return true
    }
  }
  false
}
