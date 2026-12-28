/// INV-QX1：split = 主查询 + N 子查询（上游 MdxQuerySplitter.java @5b0e96ca 算法同形移植）。
/// INV-QX2：透传复制面——11 项逐字（INV-QM2）；groupBy 深复制（复制列表，不透传调用方集合）；
/// timeout 明确不透传（②裁决）。
/// INV-QX3：子查询维度解析三源（③裁决）：source.dimFields → conditions 位置对应 → 非聚合回退
/// → 全聚合无维度 ENoDimFields；关系推导子查询按主表维度下标定位。
/// INV-QX4：正确性 = dimIndex 精确匹配；子表过滤仅优化（宁宽勿窄）。

///|
/// ORM 关联解析注入面（上游 IEntityModel 投影降级：主键列 + 一对多关联）。
pub(open) trait ModelResolver {
  /// 主实体名（上游 entityModel.getName()——sourceName 缺省回退源）。
  fn primary_entity_name(Self) -> String
  /// 实体主键列名序列（规则三回退源；上游 entityModel.getPkColumnNames()）。
  fn pk_columns(Self, source_name : String) -> Array[String]
  /// 一对多关联（上游 entityModel.getRelation(owner_alias, false)）；None=无此关联。
  fn relation(Self, owner_alias : String) -> EntityRelation?
}

///|
/// 关联投影（上游 IEntityRelationModel 同形：目标实体名 + 关联集合名 + 反向引用属性 + join 条件）。
pub(all) struct EntityRelation {
  ref_entity_name : String
  collection_name : String
  ref_prop_name : String
  joins : Array[RelJoin]
}

///|
/// 单条关联条件（上游 IEntityJoinConditionModel）：leftProp 有值=属性对位；
/// leftProp 空=固定值条件（rightProp = leftValue 相等过滤）。
pub(all) struct RelJoin {
  left_prop : String?
  right_prop : String?
  left_value : @vae.Value?
}

///|
/// split 产物（上游 MdxQueryBean 同形投影）。timeout 无字段位（INV-QX2 排除钉定）。
pub(all) struct SplitQuery {
  name : String?
  source_name : String
  filter : @eql.Cond?
  cursor : String?
  group_by : Array[@mdl.GroupFieldBean]
  order_by : Array[@mdl.OrderFieldBean]?
  limit : Int32
  offset : Int64
  distinct : Bool
  left_join_props : Array[String]?
  disable_logical_delete : Bool
  dim_fields : Array[String]
  dim_field_indexes : Array[Int32]
  fields : Array[@mdl.QueryFieldBean]
}

///|
fn clone_field_except_owner(f : @mdl.QueryFieldBean) -> @mdl.QueryFieldBean {
  { ..f, owner: None, }
}

///|
fn copy_fields(
  fields : Array[@mdl.QueryFieldBean],
) -> Array[@mdl.QueryFieldBean] {
  let ret : Array[@mdl.QueryFieldBean] = []
  for f in fields {
    ret.push(f)
  }
  ret
}

///|
fn find_field(fields : Array[@mdl.QueryFieldBean], name : String) -> Int32 {
  for i, f in fields {
    if f.name == name {
      return i
    }
  }
  -1
}

///|
/// 上游 addDimFields：dimFields 并入字段表并记录下标（已有同名字段=复用其下标；
/// 缺失=追加 internal 字段，下标记追加位）。
fn add_dim_fields(
  fields : Array[@mdl.QueryFieldBean],
  dim_fields : Array[String],
) -> (Array[@mdl.QueryFieldBean], Array[Int32]) {
  let ret = copy_fields(fields)
  let indexes : Array[Int32] = []
  for dim in dim_fields {
    let index = find_field(fields, dim)
    if index < 0 {
      let field : @mdl.QueryFieldBean = {
        owner: None,
        name: dim,
        alias_name: None,
        agg_func: None,
        has_expression: false,
        formula: None,
        internal: true,
      }
      indexes.push(ret.length())
      ret.push(field)
    } else {
      indexes.push(index)
    }
  }
  (ret, indexes)
}

///|
/// 主查询构造（上游 getMainQuery）：透传 11 项（INV-QX2）+ 聚合预 groupBy + INV-QM5 推断 +
/// 显式维度入 groupBy（聚合查询 SQL 合法性）+ addDimFields。
fn build_main_query(
  query : @mdl.QueryBean,
  resolver : &ModelResolver,
  main_fields : Array[@mdl.QueryFieldBean],
) -> SplitQuery {
  let source_name = match query.source_name {
    Some(s) => s
    None => ModelResolver::primary_entity_name(resolver)
  }
  let group_by : Array[@mdl.GroupFieldBean] = []
  match query.group_by {
    Some(gs) =>
      for g in gs {
        // groupBy 复制语义：复制条目，不透传调用方集合（上游显式注释同判）
        group_by.push({ owner: g.owner, name: g.name, })
      }
    None => ()
  }
  let agg = @mdl.has_agg_func(main_fields)
  if agg {
    for name in @mdl.non_agg_field_names(main_fields) {
      if !@mdl.contains_group_field(group_by, name) {
        group_by.push({ owner: None, name, })
      }
    }
  }
  let plan = @mdl.infer_main_dims(
    main_fields,
    query.dim_fields,
    Some(group_by),
    ModelResolver::pk_columns(resolver, source_name),
  )
  // 聚合查询：显式/推断出的维度列必须同时在 GROUP BY 中（上游 else if (agg) 分支）
  if agg {
    for dim in plan.dim_fields {
      if !@mdl.contains_group_field(group_by, dim) {
        group_by.push({ owner: None, name: dim, })
      }
    }
  }
  let (fields, indexes) = add_dim_fields(main_fields, plan.dim_fields)
  {
    name: query.name,
    source_name,
    filter: query.filter,
    cursor: query.cursor,
    group_by,
    order_by: query.order_by,
    limit: query.limit,
    offset: query.offset,
    distinct: query.distinct,
    left_join_props: query.left_join_props,
    disable_logical_delete: query.disable_logical_delete,
    dim_fields: plan.dim_fields,
    dim_field_indexes: indexes,
    fields,
  }
}

///|
/// 显式 join 子表维度解析（③裁决三源；上游 resolveSubDimFields 同形）。
/// conditions 路径：按主表维度字段顺序取配对右列（位置一一对应）；未覆盖全部维度 → None
/// （上游返回 null → dimFieldsMatch 计数不等 → EDimFieldsMismatch）。
fn resolve_sub_dim_fields(
  source : @mdl.QuerySourceBean,
  fields : Array[@mdl.QueryFieldBean],
  main_dims : Array[String],
) -> Array[String]? raise @mdl.QueryModelError {
  if source.dim_fields is Some(ds) {
    if ds.length() > 0 {
      return Some(ds)
    }
  }
  if source.conditions is Some(conds) {
    if conds.length() > 0 {
      let right_by_left : Map[String, String] = Map::from_array([])
      for c in conds {
        if c.left_field is Some(l) {
          if c.right_field is Some(r) {
            right_by_left.set(l, r)
          }
        }
      }
      let ret : Array[String] = []
      for dim in main_dims {
        match right_by_left.get(dim) {
          Some(r) => ret.push(r)
          None => return None
        }
      }
      return Some(ret)
    }
  }
  let non_agg = @mdl.non_agg_field_names(fields)
  if non_agg.length() > 0 {
    return Some(non_agg)
  }
  raise @mdl.QueryModelError::ENoDimFields(source_name=source.source_name)
}

///|
/// 显式 join 子查询构造（上游 getSubQuery(QuerySourceBean)）。
fn build_join_sub_query(
  source : @mdl.QuerySourceBean,
  fields : Array[@mdl.QueryFieldBean],
  main_dims : Array[String],
) -> SplitQuery raise @mdl.QueryModelError {
  let cloned : Array[@mdl.QueryFieldBean] = []
  for f in fields {
    cloned.push(clone_field_except_owner(f))
  }
  let dims = match resolve_sub_dim_fields(source, cloned, main_dims) {
    Some(d) => d
    None => []
  }
  let (out_fields, indexes) = add_dim_fields(cloned, dims)
  let group_by : Array[@mdl.GroupFieldBean] = []
  for name in @mdl.non_agg_field_names(out_fields) {
    group_by.push({ owner: None, name, })
  }
  {
    name: None,
    source_name: source.source_name,
    filter: source.filter,
    cursor: None,
    group_by,
    order_by: None,
    limit: 0,
    offset: 0L,
    distinct: false,
    left_join_props: None,
    disable_logical_delete: false,
    dim_fields: dims,
    dim_field_indexes: indexes,
    fields: out_fields,
  }
}

///|
/// 关联推导子查询构造（上游 getSubQuery(owner_alias, fields, entityModel)）。
/// 维度按主表维度下标定位（上游注释：不以 rel.getJoin() 声明序追加）；固定值 join 条件
/// 转等值过滤；未覆盖维度退化为 refPropName.<mainDim> 反向引用路径。
fn build_relation_sub_query(
  fields : Array[@mdl.QueryFieldBean],
  rel : EntityRelation,
  main_dims : Array[String],
) -> SplitQuery raise @mdl.QueryModelError {
  let dim_slots : Array[String?] = []
  for _ in 0..<main_dims.length() {
    dim_slots.push(None)
  }
  let conds : Array[@eql.Cond] = []
  for join in rel.joins {
    match join.left_prop {
      Some(lp) => {
        let idx = index_of_str(main_dims, lp)
        // 不在关联字段范围内的维度字段视为被汇总掉
        if idx >= 0 {
          match join.right_prop {
            Some(rp) => dim_slots[idx] = Some(rp)
            None =>
              raise @mdl.QueryModelError::EInvalidJoin(
                collection_name=rel.collection_name,
              )
          }
        }
      }
      None =>
        match (join.right_prop, join.left_value) {
          (Some(rp), Some(v)) =>
            conds.push(
              @eql.Cond::Compare(
                @eql.Expr::Col(rp),
                @eql.CmpOp::CmpEq,
                @eql.Expr::Lit(v),
              ),
            )
          _ => ()
        }
    }
  }
  let dims : Array[String] = []
  for i in 0..<dim_slots.length() {
    match dim_slots[i] {
      Some(d) => dims.push(d)
      None => dims.push("\{rel.ref_prop_name}.\{main_dims[i]}")
    }
  }
  if dims.length() != main_dims.length() {
    raise @mdl.QueryModelError::EDimFieldsMismatch(
      source_name=rel.ref_entity_name,
      sub_source_name=rel.ref_entity_name,
    )
  }
  let sub_fields : Array[@mdl.QueryFieldBean] = []
  for f in fields {
    sub_fields.push(clone_field_except_owner(f))
  }
  let (out_fields, indexes) = add_dim_fields(sub_fields, dims)
  let group_by : Array[@mdl.GroupFieldBean] = []
  for name in @mdl.non_agg_field_names(out_fields) {
    group_by.push({ owner: None, name, })
  }
  let filter = and_all(conds)
  {
    name: None,
    source_name: rel.ref_entity_name,
    filter,
    cursor: None,
    group_by,
    order_by: None,
    limit: 0,
    offset: 0L,
    distinct: false,
    left_join_props: None,
    disable_logical_delete: false,
    dim_fields: dims,
    dim_field_indexes: indexes,
    fields: out_fields,
  }
}

///|
fn index_of_str(arr : Array[String], v : String) -> Int32 {
  for i, x in arr {
    if x == v {
      return i
    }
  }
  -1
}

///|
/// split(query) → 主查询 + N 子查询（INV-QX1）。校验（INV-QM3）先行；
/// 声明了子表字段而主查询无维度 → ENoDimFields（上游同判）。
pub fn split(
  query : @mdl.QueryBean,
  resolver : &ModelResolver,
) -> Array[SplitQuery] raise @mdl.QueryModelError {
  @mdl.validate_query(query)
  let ret : Array[SplitQuery] = []
  let sub_fields_map : Map[String, Array[@mdl.QueryFieldBean]] = Map::from_array([],
  )
  let owners : Array[String] = []
  let main_fields : Array[@mdl.QueryFieldBean] = []
  match query.fields {
    Some(fields) =>
      for field in fields {
        match field.owner {
          Some(owner) =>
            match sub_fields_map.get(owner) {
              Some(list) => list.push(field)
              None => {
                sub_fields_map.set(owner, [field])
                owners.push(owner)
              }
            }
          None => main_fields.push(field)
        }
      }
    None => ()
  }
  let main = build_main_query(query, resolver, main_fields)
  ret.push(main)
  if sub_fields_map.length() > 0 {
    if main.dim_fields.length() == 0 {
      raise @mdl.QueryModelError::ENoDimFields(source_name=main.source_name)
    }
  }
  match query.joins {
    Some(joins) =>
      for source in joins {
        match sub_fields_map.get(source.join_alias) {
          Some(fields) => {
            let _ = sub_fields_map.remove(source.join_alias)
            let sub = build_join_sub_query(source, fields, main.dim_fields)
            ret.push(sub)
            // dimFieldsMatch：仅计数（上游 safeGetSize 等值判断）
            if sub.dim_fields.length() != main.dim_fields.length() {
              raise @mdl.QueryModelError::EDimFieldsMismatch(
                source_name=main.source_name,
                sub_source_name=sub.source_name,
              )
            }
          }
          // 别名未被任何字段消费：上游 LOG error 后跳过（不产出子查询）
          None => ()
        }
      }
    None => ()
  }
  // 具 owner 但无显式 source 配置的字段：经关联解析接口推导（注入面）
  for owner_alias in owners {
    match sub_fields_map.get(owner_alias) {
      Some(fields) => {
        let _ = sub_fields_map.remove(owner_alias)
        match ModelResolver::relation(resolver, owner_alias) {
          Some(rel) =>
            ret.push(build_relation_sub_query(fields, rel, main.dim_fields))
          None => raise @mdl.QueryModelError::EUnknownRelation(owner_alias~)
        }
      }
      None => ()
    }
  }
  ret
}

///|
/// Cond 组合：AND 链（嵌套左折叠）。
fn and_all(conds : Array[@eql.Cond]) -> @eql.Cond? {
  if conds.length() == 0 {
    return None
  }
  let mut acc = conds[0]
  for i in 1..<conds.length() {
    acc = @eql.Cond::And(acc, conds[i])
  }
  Some(acc)
}

///|
/// Cond 组合：OR 链。
fn or_all(conds : Array[@eql.Cond]) -> @eql.Cond? {
  if conds.length() == 0 {
    return None
  }
  let mut acc = conds[0]
  for i in 1..<conds.length() {
    acc = @eql.Cond::Or(acc, conds[i])
  }
  Some(acc)
}
