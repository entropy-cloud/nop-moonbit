/// INV-QE1：execute 驱动 = split → 主查询（先分页）→ dimIndex → 子查询（可选过滤）→ 内存合并。
/// INV-QE2：dimValue 字符串归一（toString；NULL 保留为 VNull 不转空串——④裁决）。
/// INV-QE3：单维度 IN 分片 1000 + isNull 分支；多维度 OR-of-AND(eq/isNull)，不走 IN 分片。
/// INV-QE4：空主表跳过全部子查询；正确性 = dimIndex 精确匹配，子表过滤仅优化。
/// INV-QS1：SQL 生成——非聚合查询/子查询维度过滤走 nop-eql Select/Cond 面（⑥裁决）；
/// 聚合主查询 SQL 在本包内合成（不扩 nop-eql pub face）。

///|
/// 行集注入面（上游 IOrmTemplate.findAll/findPage 投影降级；测试以 stub 承载）。
/// 非 raising 签名：真实 JDBC 执行=宿主，失败信号由宿主适配层履约（nop-dao Driver 先例）。
pub(open) trait QueryRunner {
  fn query(Self, @eql.SqlDesc) -> Array[Array[@vae.Value]]
}

///|
/// 单维度 IN 列表硬上限（上游 CFG_CORE_SQL_IN_LIST_MAX_SIZE 默认 1000；单维度分片唯一适用）。
pub const IN_CHUNK_MAX : Int32 = 1000

///|
/// 值 → 维度字符串（ConvertHelper.toString(value,"") 投影）；VNull 不经此面（INV-QE2 保留）。
fn value_to_dim_string(v : @vae.Value) -> String {
  match v {
    @vae.VStr(s) => s
    @vae.VBool(b) => if b { "true" } else { "false" }
    @vae.VInt(i) => i.to_string()
    @vae.VDec(d) => @vae.dec_to_string(d)
    // 复合值不作维度载体：归一为空串（面注记，不抛错——宁宽勿窄的键面）
    @vae.VNull => ""
    @vae.VList(_) => ""
    @vae.VMap(_) => ""
  }
}

///|
/// 行按维度下标取值并归一（INV-QE2）：toString；NULL → VNull（保留，不转空串）。
fn dim_parts(
  row : Array[@vae.Value],
  indexes : Array[Int32],
) -> Array[@vae.Value] {
  let parts : Array[@vae.Value] = []
  for idx in indexes {
    match row[idx] {
      @vae.VNull => parts.push(@vae.VNull)
      v => parts.push(@vae.VStr(value_to_dim_string(v)))
    }
  }
  parts
}

///|
/// 维度键编码（无歧义长度前缀；NULL 独立标记——键面 NULL≠空串，INV-QE2）。
/// 单维度 → 单元素键；多维度 → 各部拼接（上游复合 List 键的字符串编码投影）。
fn encode_dim_key(parts : Array[@vae.Value]) -> String {
  let sb = StringBuilder()
  for p in parts {
    match p {
      @vae.VNull => sb.write_string("n")
      v => {
        let s = value_to_dim_string(v)
        sb.write_string("\{s.length()}:")
        sb.write_string(s)
      }
    }
  }
  sb.to_string()
}

///|
/// IN 分片（上游 chunk 同形——分片常量 IN_CHUNK_MAX）。
fn chunk_values(values : Array[@vae.Value]) -> Array[Array[@vae.Value]] {
  let ret : Array[Array[@vae.Value]] = []
  let mut i = 0
  while i < values.length() {
    let part : Array[@vae.Value] = []
    let end = if i + IN_CHUNK_MAX < values.length() {
      i + IN_CHUNK_MAX
    } else {
      values.length()
    }
    for j in i..<end {
      part.push(values[j])
    }
    ret.push(part)
    i = i + IN_CHUNK_MAX
  }
  ret
}

///|
/// 子查询维度过滤构造（INV-QE3；上游 buildDimFilter 同形）。
/// 只用于缩小子表扫描范围，不参与正确性判断（INV-QE4 宁宽勿窄）。
fn build_dim_filter(
  dim_fields : Array[String],
  dim_values : Map[String, Array[@vae.Value]],
) -> @eql.Cond? {
  let parts_list : Array[Array[@vae.Value]] = []
  for _, parts in dim_values {
    parts_list.push(parts)
  }
  let or_arms : Array[@eql.Cond] = []
  if dim_fields.length() == 1 {
    let non_null : Array[@vae.Value] = []
    let mut has_null = false
    for parts in parts_list {
      match parts[0] {
        @vae.VNull => has_null = true
        v => non_null.push(v)
      }
    }
    for part in chunk_values(non_null) {
      or_arms.push(@eql.Cond::In(@eql.Expr::Col(dim_fields[0]), part))
    }
    if has_null {
      or_arms.push(@eql.Cond::IsNull(@eql.Expr::Col(dim_fields[0])))
    }
  } else {
    // 多维度：OR-of-AND(eq/isNull)，不走 IN 分片（④裁决）
    for parts in parts_list {
      let and_arms : Array[@eql.Cond] = []
      for i, p in parts {
        let col = @eql.Expr::Col(dim_fields[i])
        match p {
          @vae.VNull => and_arms.push(@eql.Cond::IsNull(col))
          _ =>
            and_arms.push(
              @eql.Cond::Compare(col, @eql.CmpOp::CmpEq, @eql.Expr::Lit(p)),
            )
        }
      }
      match and_all(and_arms) {
        Some(c) => or_arms.push(c)
        None => ()
      }
    }
  }
  or_all(or_arms)
}

///|
fn and_opt(a : @eql.Cond?, b : @eql.Cond?) -> @eql.Cond? {
  match (a, b) {
    (Some(x), Some(y)) => Some(@eql.Cond::And(x, y))
    (Some(x), None) => Some(x)
    (None, Some(y)) => Some(y)
    (None, None) => None
  }
}

///|
/// 查询是否含聚合字段。
fn has_agg(fields : Array[@mdl.QueryFieldBean]) -> Bool {
  for f in fields {
    match f.agg_func {
      Some(_) => return true
      None => ()
    }
  }
  false
}

///|
/// 非聚合查询/子查询 SQL 文本生成——nop-eql Select 面（INV-QS1）。
/// 主查询 limit>0 时附分页（上游 findPage 语义）；子查询不分页（findAll 语义）。
fn sql_via_select(
  q : SplitQuery,
  d : @eql.Dialect,
  where_cond : @eql.Cond?,
  paginate : Bool,
) -> @eql.SqlDesc {
  let columns : Array[String] = []
  for f in q.fields {
    columns.push(f.name)
  }
  let order_by : Array[@eql.OrderItem] = []
  match q.order_by {
    Some(obs) =>
      for o in obs {
        order_by.push({ col: o.name, desc: o.desc, })
      }
    None => ()
  }
  let limit : @eql.Limit? = if paginate && q.limit > 0 {
    Some({ limit: q.limit, offset: q.offset.to_int(), })
  } else {
    None
  }
  let sel : @eql.Select = {
    distinct: q.distinct,
    columns,
    entity: q.source_name,
    where_cond,
    order_by,
    limit,
  }
  @eql.gen_sql(sel, d)
}

///|
/// 条件文本合成（聚合主查询路径专用，INV-QS1：不扩 nop-eql pub face 的本包私有发射面；
/// Cond/quote_ident 复用 nop-eql）。值永不进文本，仅 `?` 占位符（values 有序承载）。
fn emit_cond(
  sb : StringBuilder,
  values : Array[@vae.Value],
  d : @eql.Dialect,
  c : @eql.Cond,
) -> Unit {
  match c {
    @eql.Cond::Compare(lhs, op, rhs) => {
      emit_expr(sb, values, d, lhs)
      let op_text = match op {
        @eql.CmpOp::CmpEq => "="
        @eql.CmpOp::CmpNe => "<>"
        @eql.CmpOp::CmpLt => "<"
        @eql.CmpOp::CmpLe => "<="
        @eql.CmpOp::CmpGt => ">"
        @eql.CmpOp::CmpGe => ">="
      }
      sb.write_string(" ")
      sb.write_string(op_text)
      sb.write_string(" ")
      emit_expr(sb, values, d, rhs)
    }
    @eql.Cond::And(l, r) => {
      emit_cond(sb, values, d, l)
      sb.write_string(" AND ")
      emit_cond(sb, values, d, r)
    }
    @eql.Cond::Or(l, r) => {
      sb.write_string("(")
      emit_cond(sb, values, d, l)
      sb.write_string(" OR ")
      emit_cond(sb, values, d, r)
      sb.write_string(")")
    }
    @eql.Cond::In(e, items) => {
      emit_expr(sb, values, d, e)
      sb.write_string(" IN (")
      for i, _ in items {
        if i > 0 {
          sb.write_string(", ")
        }
        values.push(items[i])
        sb.write_string("?")
      }
      sb.write_string(")")
    }
    @eql.Cond::IsNull(e) => {
      emit_expr(sb, values, d, e)
      sb.write_string(" IS NULL")
    }
    @eql.Cond::IsNotNull(e) => {
      emit_expr(sb, values, d, e)
      sb.write_string(" IS NOT NULL")
    }
    @eql.Cond::Like(e, p) => {
      emit_expr(sb, values, d, e)
      sb.write_string(" LIKE ")
      emit_expr(sb, values, d, p)
    }
  }
}

///|
fn emit_expr(
  sb : StringBuilder,
  values : Array[@vae.Value],
  d : @eql.Dialect,
  e : @eql.Expr,
) -> Unit {
  match e {
    @eql.Expr::Col(name) => sb.write_string(@eql.Dialect::quote_ident(d, name))
    @eql.Expr::Lit(v) => {
      values.push(v)
      sb.write_string("?")
    }
  }
}

///|
/// 聚合主查询 SQL 合成（INV-QS1 ⑥裁决：nop-query 内合成，聚合列 `agg(col)` 文本直出，
/// 不经 Select 列引用面）。形态：SELECT cols FROM entity [WHERE] GROUP BY dims [ORDER BY] [LIMIT]。
fn synth_agg_sql(
  q : SplitQuery,
  d : @eql.Dialect,
  where_cond : @eql.Cond?,
) -> @eql.SqlDesc {
  let sb = StringBuilder()
  let values : Array[@vae.Value] = []
  sb.write_string("SELECT ")
  for i, f in q.fields {
    if i > 0 {
      sb.write_string(", ")
    }
    match f.agg_func {
      Some(agg) =>
        sb.write_string("\{agg}(\{@eql.Dialect::quote_ident(d, f.name)})")
      None => sb.write_string(@eql.Dialect::quote_ident(d, f.name))
    }
  }
  sb.write_string(" FROM ")
  sb.write_string(@eql.Dialect::quote_ident(d, q.source_name))
  match where_cond {
    Some(c) => {
      sb.write_string(" WHERE ")
      emit_cond(sb, values, d, c)
    }
    None => ()
  }
  if q.group_by.length() > 0 {
    sb.write_string(" GROUP BY ")
    for i, g in q.group_by {
      if i > 0 {
        sb.write_string(", ")
      }
      sb.write_string(@eql.Dialect::quote_ident(d, g.name))
    }
  }
  match q.order_by {
    Some(obs) =>
      if obs.length() > 0 {
        sb.write_string(" ORDER BY ")
        for i, o in obs {
          if i > 0 {
            sb.write_string(", ")
          }
          sb.write_string(@eql.Dialect::quote_ident(d, o.name))
          if o.desc {
            sb.write_string(" DESC")
          } else {
            sb.write_string(" ASC")
          }
        }
      }
    None => ()
  }
  if q.limit > 0 {
    sb.write_string(" LIMIT ")
    sb.write_string(q.limit.to_string())
    if q.offset > 0L {
      sb.write_string(" OFFSET ")
      sb.write_string(q.offset.to_string())
    }
  }
  { sql: sb.to_string(), values, }
}

///|
/// SplitQuery → SqlDesc（INV-QS1 分派：聚合=本包合成；非聚合=nop-eql Select 面）。
fn sql_for_query(
  q : SplitQuery,
  d : @eql.Dialect,
  extra : @eql.Cond?,
  paginate : Bool,
) -> @eql.SqlDesc {
  let where_cond = and_opt(q.filter, extra)
  if has_agg(q.fields) {
    synth_agg_sql(q, d, where_cond)
  } else {
    sql_via_select(q, d, where_cond, paginate)
  }
}

///|
/// INV-QE1：execute 驱动。split（INV-QX1）→ 主查询先分页 → dimIndex 索引 → 子查询逐个
/// 执行并按归一维度键精确匹配回填（INV-QE2/QE4）；空主表跳过全部子查询；
/// filterSub = 主查询分页或带过滤 → 子查询附维度过滤（仅优化）。
pub fn execute(
  query : @mdl.QueryBean,
  resolver : &ModelResolver,
  runner : &QueryRunner,
  dialect~ : @eql.Dialect = @eql.Dialect::Postgres,
) -> Array[Map[String, @vae.Value]] raise @mdl.QueryModelError {
  let queries = split(query, resolver)
  let main = queries[0]
  let main_sql = sql_for_query(main, dialect, None, true)
  let rows = QueryRunner::query(runner, main_sql)
  let results : Array[Map[String, @vae.Value]] = []
  let dim_index : Map[String, Array[Int32]] = Map::from_array([])
  let dim_values : Map[String, Array[@vae.Value]] = Map::from_array([])
  let multi = queries.length() > 1
  for i, row in rows {
    let map : Map[String, @vae.Value] = Map::from_array([])
    if multi {
      let parts = dim_parts(row, main.dim_field_indexes)
      let key = encode_dim_key(parts)
      match dim_index.get(key) {
        Some(list) => list.push(i)
        None => {
          dim_index.set(key, [i])
          dim_values.set(key, parts)
        }
      }
    }
    for j, field in main.fields {
      if !field.internal {
        map.set(field.label(), row[j])
      }
    }
    results.push(map)
  }
  if dim_index.length() > 0 {
    let filter_sub = main.limit > 0 || main.filter is Some(_)
    for i in 1..<queries.length() {
      let sub = queries[i]
      let extra : @eql.Cond? = if filter_sub {
        build_dim_filter(sub.dim_fields, dim_values)
      } else {
        None
      }
      let sub_sql = sql_for_query(sub, dialect, extra, false)
      let sub_rows = QueryRunner::query(runner, sub_sql)
      for srow in sub_rows {
        let parts = dim_parts(srow, sub.dim_field_indexes)
        let key = encode_dim_key(parts)
        match dim_index.get(key) {
          Some(target_rows) =>
            for tri in target_rows {
              let target = results[tri]
              for j, field in sub.fields {
                if !field.internal {
                  target.set(field.label(), srow[j])
                }
              }
            }
          // 精确匹配未命中：上游 LOG error 后忽略（不并入任何主表行）
          None => ()
        }
      }
    }
  }
  results
}
