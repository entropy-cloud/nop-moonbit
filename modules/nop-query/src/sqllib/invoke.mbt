/// INV-SL2：invoke 路由（QuerySqlItemModel.java:83 同形投影）：<query> 闭包出 QueryBean →
/// method 路由（缺省 range 有值=findPage 否则 findAll）→ findPage offset/limit 回写 →
/// split 主查询执行 → SqlFiledRowMapper 行映射 → shape 结果构建；exists 分支 =
/// exists_by_query 主查询边界（INV-QX5）。`<sql>`/`<eql>` 文本闭包直执行同一映射面。

///|
/// invoke 结果（上游 findListByQuery 返回 List / findFirst 单值 / exists 布尔投影）。
pub(all) enum SqlOutcome {
  OList(Array[@vae.Value])
  OFirst(@vae.Value?)
  OExists(Bool)
}

///|
/// 复杂属性写入（SqlFiledRowMapper mapRow 中 key.indexOf('.')>0 →
/// BeanTool.setComplexProperty 投影：点分段逐级嵌套 Map，已存在 VMap 复用）。
fn set_complex(
  map : Map[String, @vae.Value],
  key : String,
  v : @vae.Value,
) -> Unit {
  let segs : Array[String] = []
  for seg in key.split(".") {
    segs.push(seg.to_owned())
  }
  let mut cur : Map[String, @vae.Value] = map
  for i in 0..<segs.length() {
    if i == segs.length() - 1 {
      cur.set(segs[i], v)
    } else {
      match cur.get(segs[i]) {
        Some(@vae.VMap(m)) => cur = m
        _ => {
          let nested : Map[String, @vae.Value] = Map::from_array([])
          cur.set(segs[i], @vae.VMap(nested))
          cur = nested
        }
      }
    }
  }
}

///|
/// 行映射（SqlFiledRowMapper.mapRow 同形）：①列名带 '.' → 复杂属性嵌套，否则平铺；
/// ②compute 字段后置求值（闭包(行 map)），as 缺省 = name，键面同嵌套规则。
pub fn map_row(
  columns : Array[String],
  row : Array[@vae.Value],
  fields : Array[SqlFieldModel],
) -> Map[String, @vae.Value] {
  let map : Map[String, @vae.Value] = Map::from_array([])
  for i, col in columns {
    if i < row.length() {
      if col.contains(".") {
        set_complex(map, col, row[i])
      } else {
        map.set(col, row[i])
      }
    }
  }
  for f in fields {
    match f.compute {
      Some(expr) => {
        let v = expr(map)
        let as_name = match f.as_name {
          Some(a) => a
          None => f.name
        }
        if as_name.contains(".") {
          set_complex(map, as_name, v)
        } else {
          map.set(as_name, v)
        }
      }
      None => ()
    }
  }
  map
}

///|
/// shape 投影（上游 returnType 路由）：RMap=VMap 行；RColumn=取列（缺失=VNull）；
/// REntity=注入实体映射闭包（宿主 ORM 实例化投影降级）。
fn shape_row(shape : ResultShape, map : Map[String, @vae.Value]) -> @vae.Value {
  match shape {
    RMap => @vae.VMap(map)
    RColumn(name) =>
      match map.get(name) {
        Some(v) => v
        None => @vae.VNull
      }
    REntity(f) => f(map)
  }
}

///|
/// INV-SL2：sql-lib invoke（QuerySqlItemModel.java:83 路由同形）。
/// - `<query>`：query_source(scope) 出 QueryBean（SqlLibManager.java:87 buildQueryBean 面）；
///   MExists → exists_by_query（INV-QX5 主查询边界）；MFindPage → offset/limit 回写
/// （range 缺省 offset=0/limit=10，上游 range==null 分支）；MFindAll/MFindFirst 不分页。
///   执行 = split 主查询（列名序 = field label 序投影，上游 JDBC meta 投影降级）。
/// - `<sql>`/`<eql>`：text_source(scope) 出 TextTemplate 直执行（kind 保留面；执行器
///   选择 = 宿主适配）。
pub fn invoke(
  item : SqlItem,
  range_offset : Int64?,
  range_limit : Int32?,
  scope : Map[String, @vae.Value],
  runner : &@exec.QueryRunner,
  resolver : &@exec.ModelResolver,
  dialect~ : @eql.Dialect = @eql.Dialect::Postgres,
) -> SqlOutcome raise @mdl.QueryModelError {
  let m = resolve_method(item.sql_method, range_offset is Some(_))
  match item.kind {
    KQuery => {
      let bean = match item.query_source {
        Some(f) => f(scope)
        None => raise @mdl.EKindMismatch(sql_name=item.name, kind="query")
      }
      match m {
        MExists => {
          let exists = @exec.exists_by_query(bean, resolver, runner, dialect~)
          OExists(exists)
        }
        MFindPage => {
          let offset = match range_offset {
            Some(o) => o
            None => 0L
          }
          let limit = match range_limit {
            Some(l) => l
            None => 10
          }
          run_list(
            { ..bean, offset, limit, },
            item,
            runner,
            resolver,
            dialect,
            true,
          )
        }
        MFindAll => run_list(bean, item, runner, resolver, dialect, false)
        MFindFirst => {
          let queries = @exec.split(bean, resolver)
          let sql = @exec.main_sql(queries[0], dialect)
          let rows = @exec.QueryRunner::query(runner, sql)
          if rows.length() == 0 {
            OFirst(None)
          } else {
            let map = map_row(columns_of(queries[0]), rows[0], item.fields)
            OFirst(Some(shape_row(item.result_shape, map)))
          }
        }
      }
    }
    KSql | KEql => {
      let tpl = match item.text_source {
        Some(f) => f(scope)
        None => raise @mdl.EKindMismatch(sql_name=item.name, kind="text")
      }
      let rows = @exec.QueryRunner::query(runner, tpl.desc)
      let out : Array[@vae.Value] = []
      for row in rows {
        let map = map_row(tpl.columns, row, item.fields)
        out.push(shape_row(item.result_shape, map))
      }
      OList(out)
    }
  }
}

///|
/// 列名序投影：主查询字段 label 序（internal 维度字段同序在 SQL 中，label 一致承载）。
fn columns_of(main : @exec.SplitQuery) -> Array[String] {
  let cols : Array[String] = []
  for f in main.fields {
    cols.push(f.label())
  }
  cols
}

///|
/// findAll/findPage 共用执行（行映射 + shape 构建，不分页=findAll 语义）。
fn run_list(
  bean : @mdl.QueryBean,
  item : SqlItem,
  runner : &@exec.QueryRunner,
  resolver : &@exec.ModelResolver,
  dialect : @eql.Dialect,
  paginate : Bool,
) -> SqlOutcome raise @mdl.QueryModelError {
  let queries = @exec.split(bean, resolver)
  let main = queries[0]
  let sql = @exec.main_sql(main, dialect, paginate~)
  let rows = @exec.QueryRunner::query(runner, sql)
  let cols = columns_of(main)
  let out : Array[@vae.Value] = []
  for row in rows {
    let map = map_row(cols, row, item.fields)
    out.push(shape_row(item.result_shape, map))
  }
  OList(out)
}
