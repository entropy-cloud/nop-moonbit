/// nop-service-example/slice/store.mbt — SQL-backed BizStore 适配（裁决①a）。
///
/// 组装契约（Draft Review Record ①）：
/// - `PgStore : BizStore`（nop-biz pub(open) trait），实现挂 nop-dao `Driver`：
///   写路径（insert/update/delete）经 `Driver::execute(SqlDesc)` 下发（INV-S1）；
///   事务经 `CrudBiz::new(driver~)` 注入同一 Driver，由 nop-biz 既有
///   `with_tx` 面包裹（INV-S2）——store 永不自管事务（无 begin/commit/rollback 调用）。
/// - 读路径（get/query）：Select 形构造 → `SelectRunner` 注入面出行为
///   （INV-S3）；离线实现 `MemoryRunner` 内存行 + gen_sql(SqlDesc) 记录，
///   live 桥在 src/pg（nop-postgres 面，supported_targets=native+wasm）。
/// - postgres client 仅在 live 驱动实现内触碰；本文件零 import postgres。

/// INV-S1：写路径 SQL 形——值永不进文本，`?` 占位符 + 有序绑定值（SqlDesc 面）。
/// INV-S2：store 零事务自管——Driver::begin/commit/rollback 不在本包任何路径出现。
/// INV-S3：读路径经注入 `SelectRunner`；SQL 形由 nop-eql `gen_sql(Select, Postgres)` 产出。

///|
/// 读路径行集注入面：Select → 行（离线=内存；live=nop-postgres 桥，异步面在 pg 包）。
pub(open) trait SelectRunner {
  fn run(Self, @eql.Select) -> Array[Array[@value.Value]]
}

///|
/// SQL-backed BizStore：注入 driver（写 + tx 面）、runner（读行集面）与表形。
pub(all) struct PgStore {
  driver : &@drv.Driver
  runner : &SelectRunner
  table : String
  pk : String
  columns : Array[String]
}

///|
pub fn PgStore::new(
  driver~ : &@drv.Driver,
  runner~ : &SelectRunner,
  table~ : String,
  pk~ : String,
  columns~ : Array[String],
) -> PgStore {
  { driver, runner, table, pk, columns, }
}

///|
/// 数据 map → 按 columns 序的绑定值（缺列 → VNull，宁宽勿窄的键面）。
fn bind_row(
  store : PgStore,
  data : Map[String, @value.Value],
) -> Array[@value.Value] {
  let values : Array[@value.Value] = []
  for col in store.columns {
    values.push(data.get(col).unwrap_or(@value.VNull))
  }
  values
}

///|
/// 按 pk 值过滤的 Select 形（读路径单形：WHERE pk = ?，Postgres 方言）。
fn select_by_pk(store : PgStore, id : String, limit : Int32) -> @eql.Select {
  {
    distinct: false,
    columns: store.columns,
    entity: store.table,
    where_cond: Some(
      @eql.Cond::Compare(
        @eql.Expr::Col(store.pk),
        @eql.CmpOp::CmpEq,
        @eql.Expr::Lit(@value.VStr(id)),
      ),
    ),
    order_by: [],
    limit: Some({ limit, offset: 0, }),
  }
}

///|
/// 行数组 → 属性名 map（列序 zip；INV-S3 出行面）。
fn row_to_map(
  store : PgStore,
  row : Array[@value.Value],
) -> Map[String, @value.Value] {
  let m : Map[String, @value.Value] = Map([])
  for i, col in store.columns {
    if i < row.length() {
      m[col] = row[i]
    } else {
      m[col] = @value.VNull
    }
  }
  m
}

///|
impl @core.BizStore for PgStore with fn get(self, entity : String, id : String) -> Map[
  String,
  @value.Value,
]? raise Error {
  let _ = entity
  let sel = select_by_pk(self, id, 1)
  let rows = SelectRunner::run(self.runner, sel)
  if rows.length() == 0 {
    None
  } else {
    Some(row_to_map(self, rows[0]))
  }
}

///|
impl @core.BizStore for PgStore with fn insert(
  self,
  entity : String,
  data : Map[String, @value.Value],
) -> Unit raise Error {
  let _ = entity
  let sb = StringBuilder()
  sb.write_string("INSERT INTO ")
  sb.write_string(@eql.Dialect::quote_ident(@eql.Dialect::Postgres, self.table))
  sb.write_string(" (")
  for i, col in self.columns {
    if i > 0 {
      sb.write_string(", ")
    }
    sb.write_string(@eql.Dialect::quote_ident(@eql.Dialect::Postgres, col))
  }
  sb.write_string(") VALUES (")
  for i, _ in self.columns {
    if i > 0 {
      sb.write_string(", ")
    }
    sb.write_string("?")
  }
  sb.write_string(")")
  let _ = self.driver.execute({
    sql: sb.to_string(),
    values: bind_row(self, data),
  })
  ()
}

///|
impl @core.BizStore for PgStore with fn update(
  self,
  entity : String,
  data : Map[String, @value.Value],
) -> Unit raise Error {
  let _ = entity
  let sb = StringBuilder()
  sb.write_string("UPDATE ")
  sb.write_string(@eql.Dialect::quote_ident(@eql.Dialect::Postgres, self.table))
  sb.write_string(" SET ")
  for i, col in self.columns {
    if i > 0 {
      sb.write_string(", ")
    }
    sb.write_string(@eql.Dialect::quote_ident(@eql.Dialect::Postgres, col))
    sb.write_string(" = ?")
  }
  sb.write_string(" WHERE ")
  sb.write_string(@eql.Dialect::quote_ident(@eql.Dialect::Postgres, self.pk))
  sb.write_string(" = ?")
  let values = bind_row(self, data)
  values.push(data.get(self.pk).unwrap_or(@value.VNull))
  let _ = self.driver.execute({ sql: sb.to_string(), values, })
  ()
}

///|
impl @core.BizStore for PgStore with fn delete(
  self,
  entity : String,
  id : String,
) -> Bool raise Error {
  let _ = entity
  let sb = StringBuilder()
  sb.write_string("DELETE FROM ")
  sb.write_string(@eql.Dialect::quote_ident(@eql.Dialect::Postgres, self.table))
  sb.write_string(" WHERE ")
  sb.write_string(@eql.Dialect::quote_ident(@eql.Dialect::Postgres, self.pk))
  sb.write_string(" = ?")
  guard self.table.length() > 0 else {
    raise SliceError::StoreFailed("empty table name")
  }
  let affected = self.driver.execute({
    sql: sb.to_string(),
    values: [@value.VStr(id)],
  })
  affected > 0
}

///|
impl @core.BizStore for PgStore with fn query(
  self,
  entity : String,
  offset : Int32,
  limit : Int32,
) -> (Array[Map[String, @value.Value]], Int32) raise Error {
  let _ = entity
  let sel : @eql.Select = {
    distinct: false,
    columns: self.columns,
    entity: self.table,
    where_cond: None,
    order_by: [],
    limit: Some({ limit, offset, }),
  }
  let rows = SelectRunner::run(self.runner, sel)
  let items : Array[Map[String, @value.Value]] = []
  for row in rows {
    items.push(row_to_map(self, row))
  }
  // total 面：SelectRunner 单形只回当页行；全量计数 = 宿主面（README 降级表）。
  (items, items.length())
}

///|
/// 组装面：PgStore + Driver + 实体模型 → CrudBiz（写路径经 store→Driver，
/// tx 经 CrudBiz 注入 with_tx——store 零自管；主代码内消费 BizStore impl）。
pub fn assemble_crud(
  store : PgStore,
  driver : &@drv.Driver,
  entity : @mdl.OrmEntityModel,
) -> @core.CrudBiz {
  @core.CrudBiz::new(entity~, store~, driver~)
}

///|
/// 离线内存行集：按表名存行，run 时记录 gen_sql(SqlDesc)（读路径 SQL 形断言面）
/// 并按 pk-eq 过滤 + limit/offset 截取。四后端可跑，零 I/O。
/// 离线内存行集 runner（pub：组装面跨测试/宿主注入）。
pub struct MemoryRunner {
  rows : Map[String, Array[Map[String, @value.Value]]]
  descs : Array[@eql.SqlDesc]
}

///|
pub fn MemoryRunner::new() -> MemoryRunner {
  { rows: Map([]), descs: [], }
}

///|
/// pk-eq 条件抽取（仅识别读路径单形 Compare(Col(pk), CmpEq, Lit(VStr(id)))）。
fn pk_eq_of(sel : @eql.Select) -> String? {
  match sel.where_cond {
    Some(
      @eql.Cond::Compare(
        @eql.Expr::Col(_),
        @eql.CmpOp::CmpEq,
        @eql.Expr::Lit(@value.VStr(id)),
      ),
    ) => Some(id)
    _ => None
  }
}

///|
pub impl SelectRunner for MemoryRunner with fn run(self, sel : @eql.Select) -> Array[
  Array[@value.Value],
] {
  self.descs.push(@eql.gen_sql(sel, @eql.Dialect::Postgres))
  let all = self.rows.get(sel.entity).unwrap_or([])
  let mut matched : Array[Map[String, @value.Value]] = []
  match pk_eq_of(sel) {
    Some(id) =>
      for row in all {
        match row.get(sel.columns[0]) {
          Some(@value.VStr(s)) => if s == id { matched.push(row) }
          _ =>
            // pk 列非首列/非字符串：逐列探测（宁宽勿窄的键面）
            for col in sel.columns {
              match row.get(col) {
                Some(@value.VStr(s)) =>
                  if s == id {
                    matched.push(row)
                    break
                  }
                _ => ()
              }
            }
        }
      }
    None => matched = all
  }
  let out : Array[Array[@value.Value]] = []
  let mut skipped = 0
  match sel.limit {
    Some(l) =>
      for row in matched {
        if skipped < l.offset {
          skipped = skipped + 1
          continue
        }
        if out.length() >= l.limit {
          break
        }
        let arr : Array[@value.Value] = []
        for col in sel.columns {
          arr.push(row.get(col).unwrap_or(@value.VNull))
        }
        out.push(arr)
      }
    None =>
      for row in matched {
        let arr : Array[@value.Value] = []
        for col in sel.columns {
          arr.push(row.get(col).unwrap_or(@value.VNull))
        }
        out.push(arr)
      }
  }
  out
}
