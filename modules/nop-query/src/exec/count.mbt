/// INV-QC1：count 优化面（上游 nop-persistence/nop-orm/dao/DaoQueryHelper.java
/// queryToCountSql @5b0e96ca:274 同形投影）：`select count(1) from <entity>` +
/// left_join_props（` left join o.<prop>`，prop path 合法性校验）+ where filter——
/// fields/orderBy/groupBy/limit/offset/distinct/cursor/timeout 全部不进入 count 形
/// （count 派生可观测：同一 query 的 count 形与列表形解耦）。

///|
/// prop path 合法性（上游 Guard.checkArgument(isValidPropPath) 投影：点分段、
/// 每段非空且仅 [A-Za-z0-9_]）。
fn valid_prop_path(p : String) -> Bool {
  if p.length() == 0 {
    return false
  }
  for seg in p.split(".") {
    if seg.length() == 0 {
      return false
    }
    for ch in seg {
      let c = ch.to_int()
      let ok = (c >= 97 && c <= 122) ||
        (c >= 65 && c <= 90) ||
        (c >= 48 && c <= 57) ||
        c == 95
      if !ok {
        return false
      }
    }
  }
  true
}

///|
/// INV-QC1：QueryBean → count SqlDesc（上游 queryToCountSql 同形）。实体名缺省回退
/// resolver 主实体（上游调用方直传 entityName 的投影降级）。filter 值永不进文本，
/// 仅 `?` 占位符（values 有序承载）。
pub fn query_to_count_sql(
  query : @mdl.QueryBean,
  resolver : &ModelResolver,
  dialect~ : @eql.Dialect = @eql.Dialect::Postgres,
) -> @eql.SqlDesc raise @mdl.QueryModelError {
  let source = match query.source_name {
    Some(s) => s
    None => ModelResolver::primary_entity_name(resolver)
  }
  let sb = StringBuilder()
  let values : Array[@vae.Value] = []
  sb.write_string("select count(1) from ")
  sb.write_string(@eql.Dialect::quote_ident(dialect, source))
  match query.left_join_props {
    Some(props) =>
      for p in props {
        if !valid_prop_path(p) {
          raise @mdl.QueryModelError::EInvalidPropPath(path=p)
        }
        sb.write_string(" left join o.")
        sb.write_string(p)
      }
    None => ()
  }
  match query.filter {
    Some(c) => {
      sb.write_string(" where ")
      emit_cond(sb, values, dialect, c)
    }
    None => ()
  }
  { sql: sb.to_string(), values, }
}

///|
/// SQL 生成分派暴露面（sqllib 包路由消费：聚合=本包合成/非聚合=Select 面的分派包装）。
pub fn main_sql(
  q : SplitQuery,
  d : @eql.Dialect,
  paginate~ : Bool = false,
) -> @eql.SqlDesc {
  sql_for_query(q, d, None, paginate)
}

///|
/// INV-QX5：existsByQuery 只判主查询边界（上游 nop-persistence/nop-orm/dao/
/// OrmEntityDao.java existsByQuery @5b0e96ca:591——queryToSelectSql(query) 后 orm.exists，
/// 子表字段是投影不是行过滤）：split 产物仅消费主查询——子查询不构造执行、子表条件
/// 不进 exists 形、不产生第二次 runner 调用（可观测边界）。
pub fn exists_by_query(
  query : @mdl.QueryBean,
  resolver : &ModelResolver,
  runner : &QueryRunner,
  dialect~ : @eql.Dialect = @eql.Dialect::Postgres,
) -> Bool raise @mdl.QueryModelError {
  let queries = split(query, resolver)
  let sql = sql_for_query(queries[0], dialect, None, false)
  let rows = QueryRunner::query(runner, sql)
  rows.length() > 0
}
