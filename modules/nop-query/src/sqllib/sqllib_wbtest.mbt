/// sqllib 包白盒测试矩阵：注册表路由（INV-SL1）、缺省方法路由（QuerySqlItemModel:83）、
/// 行映射（SqlFiledRowMapper）、<query>/<sql>/<eql> invoke 路由 + shape 投影、
/// exists 主查询边界（INV-QX5）。

///|
fn fld(name : String) -> @mdl.QueryFieldBean {
  {
    owner: None,
    name,
    alias_name: None,
    agg_func: None,
    has_expression: false,
    formula: None,
    internal: false,
  }
}

///|
fn query_item(
  name : String,
  item_method : SqlMethod?,
  f : (Map[String, @vae.Value]) -> @mdl.QueryBean,
) -> SqlItem {
  {
    name,
    kind: KQuery,
    query_source: Some(f),
    text_source: None,
    sql_method: item_method,
    result_shape: RMap,
    fields: [],
    query_space: None,
  }
}

///|
fn text_item(name : String, kind : SqlItemKind) -> SqlItem {
  {
    name,
    kind,
    query_source: None,
    text_source: Some(_ => {
      desc: { sql: "select 1", values: [], },
      columns: ["v"],
    }),
    sql_method: None,
    result_shape: RMap,
    fields: [],
    query_space: None,
  }
}

///|
priv struct MapStore {
  items : Map[String, SqlItem]
}

///|
impl SqlLibStore for MapStore with fn item(
  self,
  lib_path : String,
  item_name : String,
) -> SqlItem? {
  self.items.get("\{lib_path}#\{item_name}")
}

///|
fn owned(owner : String, name : String) -> @mdl.QueryFieldBean {
  { ..fld(name), owner: Some(owner), }
}

///|
priv struct StubResolver {
  primary : String
  pk : Array[String]
  rels : Map[String, @exec.EntityRelation]
}

///|
impl @exec.ModelResolver for StubResolver with fn primary_entity_name(self) -> String {
  self.primary
}

///|
impl @exec.ModelResolver for StubResolver with fn pk_columns(
  self,
  source_name : String,
) -> Array[String] {
  let _ = source_name
  self.pk
}

///|
impl @exec.ModelResolver for StubResolver with fn relation(
  self,
  owner_alias : String,
) -> @exec.EntityRelation? {
  self.rels.get(owner_alias)
}

///|
/// 行集 stub：记录 SQL 文本，按调用序弹出预置行集
priv struct StubRunner {
  sqls : Array[String]
  mut queue : Array[Array[Array[@vae.Value]]]
}

///|
impl @exec.QueryRunner for StubRunner with fn query(self, desc : @eql.SqlDesc) -> Array[
  Array[@vae.Value],
] {
  self.sqls.push(desc.sql)
  if self.queue.length() == 0 {
    return []
  }
  let first = self.queue[0]
  let rest : Array[Array[Array[@vae.Value]]] = []
  for i in 1..<self.queue.length() {
    rest.push(self.queue[i])
  }
  self.queue = rest
  first
}

///|
fn runner_of(rows : Array[Array[Array[@vae.Value]]]) -> StubRunner {
  { sqls: [], queue: rows, }
}

///|
fn resolver() -> StubResolver {
  { primary: "t_main", pk: ["id"], rels: Map::from_array([]), }
}

///|
fn simple_bean() -> @mdl.QueryBean {
  {
    name: None,
    offset: 0L,
    limit: 0,
    cursor: None,
    find_prev: false,
    distinct: false,
    fields: Some([fld("name")]),
    aggregates: false,
    source_name: Some("t_main"),
    dim_fields: None,
    joins: None,
    left_join_props: None,
    filter: None,
    order_by: None,
    group_by: None,
    timeout: None,
    disable_logical_delete: false,
  }
}

///|
fn name_err_kind(name : String) -> String {
  let _ = split_sql_name(name) catch {
    SqlLibError::EInvalidSqlName(..) => return "invalid"
    SqlLibError::ESqlItemNotFound(..) => return "notfound"
    SqlLibError::EKindMismatch(..) => return "kind"
  }
  "ok"
}

///|
fn item_err_kind(store : MapStore, name : String) -> String {
  let _ = get_sql_item(store, name) catch {
    SqlLibError::EInvalidSqlName(..) => return "invalid"
    SqlLibError::ESqlItemNotFound(..) => return "notfound"
    SqlLibError::EKindMismatch(..) => return "kind"
  }
  "ok"
}

///|
fn invoke_err_kind(item : SqlItem) -> String {
  let r = runner_of([])
  let _ = invoke(item, None, None, Map::from_array([]), r, resolver()) catch {
    @mdl.EKindMismatch(..) => return "kind"
    @mdl.EUnsupportedFieldAttr(..) => return "attr"
    @mdl.ENoDimFields(..) => return "no-dim"
    _ => return "other"
  }
  "ok"
}

///|
test "注册表路由：全名拆分/路径形/未找到/无效名（INV-SL1 SqlLibManager:113/163）" {
  assert_eq(name_err_kind("no-dot"), "invalid")
  assert_eq(name_err_kind("a.b.item"), "ok")
  let (cls, item) = split_sql_name("io.nop.demo.Task.findTasks")
  assert_eq(cls, "io.nop.demo.Task")
  assert_eq(item, "findTasks")
  assert_eq(
    sql_lib_path_from_class("io.nop.demo.Task"),
    "/io/nop/demo/Task.sql.lib",
  )
  assert_eq(sql_lib_path_from_class("X"), "/X.sql.lib")
  let store : MapStore = { items: Map::from_array([]), }
  // 无 '.' → EInvalidSqlName（ERR_SQL_LIB_INVALID_SQL_NAME 同形）；库内无 item → ESqlItemNotFound
  assert_eq(item_err_kind(store, "nodot"), "invalid")
  assert_eq(item_err_kind(store, "a.b.missing"), "notfound")
  // 命中面（L163 双段直取同库路径）
  let hit = query_item("a.b.item", None, _ => simple_bean())
  let store2 : MapStore = {
    items: Map::from_array([("/a/b.sql.lib#item", hit)]),
  }
  assert_eq(get_sql_item(store2, "a.b.item").name, "a.b.item")
  assert_eq(get_sql_item_at(store2, "/a/b.sql.lib", "item").name, "a.b.item")
  let _ = store
}

///|
test "缺省方法路由：显式优先 + range 有值=findPage 否则 findAll（QuerySqlItemModel:83）" {
  assert_eq(resolve_method(Some(MExists), false), MExists)
  assert_eq(resolve_method(None, false), MFindAll)
  assert_eq(resolve_method(None, true), MFindPage)
  assert_eq(resolve_method(Some(MFindFirst), true), MFindFirst)
}

///|
test "行映射：平铺/点列嵌套/compute 后置+as 缺省（SqlFiledRowMapper 同形）" {
  let cols = ["name", "cust.id", "amount"]
  let row = [@vae.VStr("a"), @vae.VInt(1L), @vae.VInt(9L)]
  let fields : Array[SqlFieldModel] = [
    {
      name: "amount",
      as_name: None,
      compute: Some(map => {
        match map.get("amount") {
          Some(v) => v
          None => @vae.VNull
        }
      }),
    },
    {
      name: "doubled",
      as_name: Some("cust.double"),
      compute: Some(_ => @vae.VInt(2L)),
    },
  ]
  let m = map_row(cols, row, fields)
  assert_eq(m.get("name"), Some(@vae.VStr("a")))
  assert_eq(m.get("amount"), Some(@vae.VInt(9L)))
  match m.get("cust") {
    Some(@vae.VMap(nested)) => {
      assert_eq(nested.get("id"), Some(@vae.VInt(1L)))
      assert_eq(nested.get("double"), Some(@vae.VInt(2L)))
    }
    _ => assert_false(true)
  }
}

///|
test "<query> findAll：闭包绑定 + RMap shape + SQL 观测（INV-SL2）" {
  let runner = runner_of([[[@vae.VStr("a")], [@vae.VStr("b")]]])
  let item = query_item("t.findAll", None, scope => {
    let _ = scope
    simple_bean()
  })
  let out = invoke(item, None, None, Map::from_array([]), runner, resolver())
  match out {
    OList(vs) => {
      assert_eq(vs.length(), 2)
      match vs[0] {
        @vae.VMap(m) => assert_eq(m.get("name"), Some(@vae.VStr("a")))
        _ => assert_false(true)
      }
    }
    _ => assert_false(true)
  }
  assert_eq(runner.sqls.length(), 1)
  assert_eq(runner.sqls[0], "SELECT \"name\", \"id\" FROM \"t_main\"")
}

///|
test "<query> findPage：offset/limit 回写 LIMIT/OFFSET 观测 + range 缺省 0/10" {
  let runner = runner_of([])
  let item = query_item("t.findPage", None, _ => simple_bean())
  let _ = invoke(
    item,
    Some(20L),
    Some(5),
    Map::from_array([]),
    runner,
    resolver(),
  )
  assert_eq(
    runner.sqls[0],
    "SELECT \"name\", \"id\" FROM \"t_main\" OFFSET 20 ROWS FETCH FIRST 5 ROWS ONLY",
  )
  let runner2 = runner_of([])
  let _ = invoke(
    query_item("t.findPage2", None, _ => simple_bean()),
    Some(0L),
    None,
    Map::from_array([]),
    runner2,
    resolver(),
  )
  assert_eq(
    runner2.sqls[0],
    "SELECT \"name\", \"id\" FROM \"t_main\" FETCH FIRST 10 ROWS ONLY",
  )
}

///|
test "exists 分支：只判主查询（子表条件不进 exists 形）、单次 runner 调用（INV-QX5 OrmEntityDao:591）" {
  let j : @exec.RelJoin = {
    left_prop: Some("id"),
    right_prop: Some("cust_id"),
    left_value: None,
  }
  let rel : @exec.EntityRelation = {
    ref_entity_name: "t_orders",
    collection_name: "orders",
    ref_prop_name: "cust",
    joins: [j],
  }
  let r : StubResolver = {
    primary: "t_main",
    pk: ["id"],
    rels: Map::from_array([("orders", rel)]),
  }
  let q : @mdl.QueryBean = {
    ..simple_bean(),
    fields: Some([fld("name"), owned("orders", "amount")]),
  }
  let runner = runner_of([[[@vae.VStr("a")]]])
  let item = query_item("t.exists", Some(MExists), _ => q)
  let out = invoke(item, None, None, Map::from_array([]), runner, r)
  match out {
    OExists(b) => assert_true(b)
    _ => assert_false(true)
  }
  // 只判主查询：单次执行、SQL 只含主实体，子表 t_orders 条件不进 exists 形
  assert_eq(runner.sqls.length(), 1)
  assert_false(runner.sqls[0].contains("t_orders"))
  let runner2 = runner_of([])
  let out2 = invoke(
    query_item("t.exists2", Some(MExists), _ => simple_bean()),
    None,
    None,
    Map::from_array([]),
    runner2,
    resolver(),
  )
  match out2 {
    OExists(b) => assert_false(b)
    _ => assert_false(true)
  }
}

///|
test "<sql>/<eql> 文本闭包路由 + findFirst 单值路由" {
  let runner = runner_of([[[@vae.VInt(1L)]], []])
  let item = text_item("t.raw", KSql)
  let out = invoke(item, None, None, Map::from_array([]), runner, resolver())
  match out {
    OList(vs) => {
      assert_eq(vs.length(), 1)
      match vs[0] {
        @vae.VMap(m) => assert_eq(m.get("v"), Some(@vae.VInt(1L)))
        _ => assert_false(true)
      }
    }
    _ => assert_false(true)
  }
  // findFirst 路由：第二调用空行集 → OFirst(None)
  let out_first = invoke(
    query_item("t.first", Some(MFindFirst), _ => simple_bean()),
    None,
    None,
    Map::from_array([]),
    runner,
    resolver(),
  )
  match out_first {
    OFirst(v) => assert_true(v is None)
    _ => assert_false(true)
  }
  // eql kind 同一文本面（kind 保留，执行器选择 = 宿主）
  let runner3 = runner_of([[[@vae.VInt(7L)]]])
  let out_eql = invoke(
    text_item("t.eql", KEql),
    None,
    None,
    Map::from_array([]),
    runner3,
    resolver(),
  )
  match out_eql {
    OList(vs) => assert_eq(vs.length(), 1)
    _ => assert_false(true)
  }
}

///|
test "kind 缺配错误面：query 无闭包 / text 无闭包 → EKindMismatch" {
  let no_query : SqlItem = {
    name: "t.bad",
    kind: KQuery,
    query_source: None,
    text_source: None,
    sql_method: None,
    result_shape: RMap,
    fields: [],
    query_space: None,
  }
  let no_text : SqlItem = {
    name: "t.bad2",
    kind: KSql,
    query_source: None,
    text_source: None,
    sql_method: None,
    result_shape: RMap,
    fields: [],
    query_space: None,
  }
  assert_eq(invoke_err_kind(no_query), "kind")
  assert_eq(invoke_err_kind(no_text), "kind")
}
