/// nop-service-example/slice/query.mbt — 查询链组装面（裁决①c）。
///
/// 组装契约（Draft Review Record ①）：
/// - `ModelResolver` 实现 = `OrmResolver`：nop-orm-model `OrmEntityModel` 投影
///   （primary_entity_name = table_name；pk_columns = db_pk_name）（INV-Q1）。
/// - `QueryRunner` 实现（fn query(SqlDesc)）两形：
///   离线 `RecordingRunner`（SqlDesc 记录 + 预置行回，四后端可跑）；
///   live 桥 = `gen_sql(Select, Postgres)` → `rewrite_placeholders` →
///   `query_sqldesc` 链，落在 src/pg（nop-postgres 面，仅 native+wasm）——
///   nop-query `QueryRunner` trait 为同步面而 nop-postgres 客户端 I/O 为
///   async 面，故 live 桥以异步函数承载（README 降级表登记）（INV-Q2）。
/// - `execute(bean, resolver, runner)`（nop-query exec）驱动整链，本文件零
///   SQL 文本自合成（全部经 nop-query/nop-eql 已交付面）。

/// INV-Q1：解析面只读 OrmEntityModel 已交付字段（table_name/db_pk_name）。
/// INV-Q2：离线 runner 记录 SqlDesc 并回预置行；live 桥三步链在 src/pg。

///|
/// OrmEntityModel 投影解析器（INV-Q1）。单表切片：relation 恒 None（join
/// 子查询面 = 宿主/后续 WI，Non-Goal 降级表登记）。
pub(all) struct OrmResolver {
  primary : @mdl.OrmEntityModel
}

///|
pub fn OrmResolver::new(primary~ : @mdl.OrmEntityModel) -> OrmResolver {
  { primary, }
}

///|
pub impl @qexec.ModelResolver for OrmResolver with fn primary_entity_name(self) -> String {
  self.primary.table_name
}

///|
pub impl @qexec.ModelResolver for OrmResolver with fn pk_columns(
  self,
  source_name : String,
) -> Array[String] {
  if source_name == self.primary.table_name {
    [self.primary.db_pk_name]
  } else {
    []
  }
}

///|
pub impl @qexec.ModelResolver for OrmResolver with fn relation(
  self,
  owner_alias : String,
) -> @qexec.EntityRelation? {
  let _ = self
  let _ = owner_alias
  None
}

///|
/// 离线 QueryRunner：记录每次收到的 SqlDesc，按调用序回预置行集（INV-Q2）。
pub(all) struct RecordingRunner {
  sqls : Array[String]
  mut queue : Array[Array[Array[@value.Value]]]
}

///|
pub fn RecordingRunner::new(
  rows~ : Array[Array[Array[@value.Value]]],
) -> RecordingRunner {
  { sqls: [], queue: rows, }
}

///|
pub impl @qexec.QueryRunner for RecordingRunner with fn query(
  self,
  desc : @eql.SqlDesc,
) -> Array[Array[@value.Value]] {
  self.sqls.push(desc.sql)
  if self.queue.length() == 0 {
    return []
  }
  let first = self.queue[0]
  let rest : Array[Array[Array[@value.Value]]] = []
  for i in 1..<self.queue.length() {
    rest.push(self.queue[i])
  }
  self.queue = rest
  first
}

///|
/// 组装面：OrmResolver + RecordingRunner 注入 run_query（主代码内消费
/// ModelResolver/QueryRunner 两 impl；离线整链 = split → SqlDesc → 行回）。
pub fn assemble_query(
  bean : @qmdl.QueryBean,
  resolver : OrmResolver,
  runner : RecordingRunner,
) -> Array[Map[String, @value.Value]] raise @qmdl.QueryModelError {
  run_query(bean, resolver, runner)
}

///|
/// 查询链组装入口：QueryBean → nop-query `execute`（split → SqlDesc → runner）
/// → 标签化结果行（INV-Q2 离线整链；live 桥面在 src/pg）。
pub fn run_query(
  bean : @qmdl.QueryBean,
  resolver : &@qexec.ModelResolver,
  runner : &@qexec.QueryRunner,
) -> Array[Map[String, @value.Value]] raise @qmdl.QueryModelError {
  @qexec.execute(bean, resolver, runner, dialect=@eql.Dialect::Postgres)
}
