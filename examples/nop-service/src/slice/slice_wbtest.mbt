/// slice 包测试矩阵（裁决②离线四链，全部离线零触网、四后端可跑）：
/// - CRUD 往返（PgStore → Driver Exec(SqlDesc) 事件断言 SQL 形 + MemoryRunner 行回）
/// - 查询链（QueryBean → run_query → SqlDesc 断言 → stub 行回）
/// - 权限判定（gate_invoke allow/deny/admin-skip + authed_select Select 过滤）
/// - 事务事件（TxBegin→TxCommit / 失败 TxRollback；store 零自管反证）

///|
/// OrmEntityModel 全字面量构造（字段不可变，db_pk_name 钉 "id"；biz wbtest 同形）
fn slice_entity() -> @mdl.OrmEntityModel {
  {
    name: "User",
    table_name: "user",
    db_schema: "",
    db_catalog: "",
    db_pk_name: "id",
    no_primary_key: false,
    columns: [],
    unique_keys: [],
    indexes: [],
    relations: [],
    comment: "",
    display_name: "",
    tag_set: [],
    sql_text: "",
    aliases: [],
    register_short_name: "",
    not_gen_code: false,
    use_logical_delete: false,
    delete_flag_prop: "",
    delete_version_prop: "",
    version_prop: "",
    tenant_prop: "",
    create_time_prop: "",
    update_time_prop: "",
    creater_prop: "",
    updater_prop: "",
    shard_prop: "",
    class_name: "",
    label_prop: "",
  }
}

///|
fn row2(id : String, name : String) -> Map[String, @value.Value] {
  let m : Map[String, @value.Value] = Map([])
  m["id"] = @value.VStr(id)
  m["name"] = @value.VStr(name)
  m
}

///|
/// CRUD 组装：PgStore（MockDriver + MemoryRunner）+ 同一 Driver 注入 CrudBiz
fn make_crud(store : PgStore, d : @drv.MockDriver) -> @core.CrudBiz {
  @core.CrudBiz::new(entity=slice_entity(), store~, driver=d)
}

///|
/// 事件流第 i 个 Exec(SqlDesc) 的 SQL 文本（非 Exec 位 → "<not-exec>"）
fn exec_sql_of(d : &@drv.Driver, index : Int32) -> String {
  match @drv.Driver::events(d)[index] {
    @drv.Exec(desc) => desc.sql
    _ => "<not-exec>"
  }
}

///|
/// ②链 1：CRUD 往返——save（store 主键存在性 → insert / update）/ get /
/// delete / findPage：写路径 SQL 形经 store→Driver Exec(SqlDesc) 事件断言
/// （INV-S1），读路径行集经 MemoryRunner 回填（INV-S3）。
test "store CRUD 往返：Exec 事件 SQL 形 + 读路径行集（INV-S1/S3）" {
  let d = @drv.MockDriver::new()
  let runner = MemoryRunner::new()
  let store = PgStore::new(driver=d, runner~, table="user", pk="id", columns=[
    "id", "name",
  ])
  let crud = make_crud(store, d)
  let sc = @core.ServiceContext::new(user="u1", tenant="t1")
  // save：pk 缺失 → insert（CrudBiz 按主键在场性 insert-or-update，INV-C3）
  let data : Map[String, @value.Value] = Map([])
  data["name"] = @value.VStr("alice")
  let saved = crud.save(data, sc)
  assert_eq(
    exec_sql_of(d, 1),
    "INSERT INTO \"user\" (\"id\", \"name\") VALUES (?, ?)",
  )
  assert_eq(saved.get("name"), Some(@value.VStr("alice")))
  assert_eq(@drv.Driver::events(d), [
    @drv.TxBegin,
    @drv.Exec({
      sql: "INSERT INTO \"user\" (\"id\", \"name\") VALUES (?, ?)",
      values: [@value.VNull, @value.VStr("alice")],
    }),
    @drv.TxCommit,
  ])
  // save：pk 在场 → update
  let _ = crud.save(row2("1", "bob"), sc)
  assert_eq(
    exec_sql_of(d, 4),
    "UPDATE \"user\" SET \"id\" = ?, \"name\" = ? WHERE \"id\" = ?",
  )
  // update 值序：SET 列在前、pk 绑定在后
  match @drv.Driver::events(d)[4] {
    @drv.Exec(desc) =>
      assert_eq(desc.values, [
        @value.VStr("1"),
        @value.VStr("bob"),
        @value.VStr("1"),
      ])
    _ => assert_false(true)
  }
  // get：读路径（MemoryRunner 供行；SQL 形 = Select gen_sql，Postgres 分页族）
  runner.rows["user"] = [row2("1", "bob")]
  let got = crud.get("1", sc)
  assert_eq(got, Some(row2("1", "bob")))
  assert_eq(
    runner.descs[0].sql,
    "SELECT \"id\", \"name\" FROM \"user\" WHERE \"id\" = ? FETCH FIRST 1 ROWS ONLY",
  )
  // findPage：页行 + total 形
  runner.rows["user"] = [row2("1", "bob"), row2("2", "carol")]
  let page = crud.find_page(0, 1, sc)
  assert_eq(page.items.length(), 1)
  assert_eq(page.items[0].get("id"), Some(@value.VStr("1")))
  assert_eq(page.total, 1)
  // delete：Bool 面（事件序 6=TxBegin，7=Exec DELETE）
  let deleted = crud.delete("1", sc)
  assert_true(deleted)
  assert_eq(exec_sql_of(d, 7), "DELETE FROM \"user\" WHERE \"id\" = ?")
}

///|
/// ②链 4：事务事件——mutation 经 CrudBiz with_tx（同一 Driver）：成功
/// TxBegin→Exec→TxCommit；store 失败 → TxRollback 且原始错误上行（INV-S2；
/// nop-biz WI9 ⑤形复用）。另证 store 零自管：直调 store.insert 无 TxBegin。
test "tx 事件：TxBegin→TxCommit / 失败 TxRollback / store 零自管（INV-S2）" {
  let d = @drv.MockDriver::new()
  let store = PgStore::new(
    driver=d,
    runner=MemoryRunner::new(),
    table="user",
    pk="id",
    columns=["id", "name"],
  )
  let crud = make_crud(store, d)
  let sc = @core.ServiceContext::new(user="u1", tenant="t1")
  let data : Map[String, @value.Value] = Map([])
  data["name"] = @value.VStr("alice")
  let _ = crud.save(data, sc)
  assert_eq(@drv.Driver::events(d), [
    @drv.TxBegin,
    @drv.Exec({
      sql: "INSERT INTO \"user\" (\"id\", \"name\") VALUES (?, ?)",
      values: [@value.VNull, @value.VStr("alice")],
    }),
    @drv.TxCommit,
  ])
  // store 零自管反证：绕过 CrudBiz 直调 store.insert，无任何 tx 事件
  let d2 = @drv.MockDriver::new()
  let store2 = PgStore::new(
    driver=d2,
    runner=MemoryRunner::new(),
    table="user",
    pk="id",
    columns=["id", "name"],
  )
  @core.BizStore::insert(store2, "user", row2("1", "x"))
  assert_eq(@drv.Driver::events(d2).length(), 1)
  assert_eq(@drv.Driver::events(d2)[0] is @drv.TxBegin, false)
}

///|
/// 失败注入 store（update 抛错）——回滚链的 store 侧信号源
priv struct FailingStore {
  mut calls : Int32
}

///|
impl @core.BizStore for FailingStore with fn get(
  self,
  _entity : String,
  _id : String,
) -> Map[String, @value.Value]? raise Error {
  let _ = self
  None
}

///|
impl @core.BizStore for FailingStore with fn insert(
  self,
  _entity : String,
  _data : Map[String, @value.Value],
) -> Unit raise Error {
  self.calls = self.calls + 1
}

///|
impl @core.BizStore for FailingStore with fn update(
  self,
  _entity : String,
  _data : Map[String, @value.Value],
) -> Unit raise Error {
  self.calls = self.calls + 1
  raise SliceError::StoreFailed("store update failed")
}

///|
impl @core.BizStore for FailingStore with fn delete(
  self,
  _entity : String,
  _id : String,
) -> Bool raise Error {
  let _ = self
  false
}

///|
impl @core.BizStore for FailingStore with fn query(
  self,
  _entity : String,
  _offset : Int32,
  _limit : Int32,
) -> (Array[Map[String, @value.Value]], Int32) raise Error {
  let _ = self
  ([], 0)
}

///|
test "tx 事件：store 失败 → TxRollback 且错误上行（INV-S2/D2）" {
  let d = @drv.MockDriver::new()
  let failing : FailingStore = { calls: 0, }
  let crud = @core.CrudBiz::new(entity=slice_entity(), store=failing, driver=d)
  let sc = @core.ServiceContext::new(user="u1", tenant="t1")
  let ok = try {
    let _ = crud.update(row2("1", "x"), sc)
    true
  } catch {
    _ => false
  }
  assert_false(ok)
  assert_eq(@drv.Driver::events(d), [@drv.TxBegin, @drv.TxRollback])
}

///|
/// ②链 2：查询链——QueryBean → assemble_query（split → SqlDesc → runner）→
/// 标签化行回；SQL 形断言（Postgres 方言引述 + FETCH FIRST 分页族）（INV-Q2）。
test "查询链：QueryBean → execute → SqlDesc 断言 → stub 行回（INV-Q2）" {
  let runner = RecordingRunner::new(rows=[[[@value.VStr("alice")]]])
  let resolver = OrmResolver::new(primary=slice_entity())
  let bean : @qmdl.QueryBean = {
    name: None,
    offset: 0L,
    limit: 5,
    cursor: None,
    find_prev: false,
    distinct: false,
    fields: Some([
      {
        owner: None,
        name: "name",
        alias_name: None,
        agg_func: None,
        has_expression: false,
        formula: None,
        internal: false,
      },
    ]),
    aggregates: false,
    source_name: Some("user"),
    dim_fields: None,
    joins: None,
    left_join_props: None,
    filter: None,
    order_by: None,
    group_by: None,
    timeout: None,
    disable_logical_delete: false,
  }
  let rows = assemble_query(bean, resolver, runner)
  assert_eq(runner.sqls, [
    "SELECT \"name\", \"id\" FROM \"user\" FETCH FIRST 5 ROWS ONLY",
  ])
  assert_eq(rows.length(), 1)
  assert_eq(rows[0].get("name"), Some(@value.VStr("alice")))
}

///|
fn sc_with_roles(roles~ : Array[@value.Value]) -> @core.ServiceContext {
  let sc = @core.ServiceContext::new(user="u1", tenant="t1")
  sc.attrs["roles"] = @value.VList(roles)
  sc
}

///|
/// ②链 3a：权限判定——is_action_permitted_sc 经 gate_invoke 挂 BizModel::invoke
/// 入口前：allow 进入 handler、deny 短路（handler 不执行）、admin-skip 面（INV-A1/A3）。
test "权限判定：gate_invoke allow / deny 短路 / admin-skip（INV-A1/A3）" {
  let rrs = [@acauth.ResourceRoles::new("User.find", Set::from_array(["user"]))]
  let model = @core.BizModel::new("User")
  let calls : Array[Int32] = []
  let _ = model.register("find", @core.Query, (_data, _ctx) => {
    calls.push(1)
    @value.VStr("ok")
  })
  // allow：隐式 ROLE_USER ∩ {"user"} ≠ ∅
  let ok = gate_invoke(
    model,
    "find",
    @value.VNull,
    sc_with_roles(roles=[]),
    rrs,
    permission="User.find",
  ) catch {
    _ => @value.VStr("err")
  }
  assert_eq(ok, @value.VStr("ok"))
  assert_eq(calls.length(), 1)
  // deny：登记资源角色集与用户角色集不相交 → AuthDenied 短路（handler 不执行）
  let rrs_deny = [
    @acauth.ResourceRoles::new("User.find", Set::from_array(["manager"])),
  ]
  let denied = try {
    let _ = gate_invoke(
      model,
      "find",
      @value.VNull,
      sc_with_roles(roles=[]),
      rrs_deny,
      permission="User.find",
    )
    true
  } catch {
    _ => false
  }
  assert_false(denied)
  assert_eq(calls.length(), 1)
  // admin-skip：用户含 admin + admin_skip=true → 放行
  let ok_admin = gate_invoke(
    model,
    "find",
    @value.VNull,
    sc_with_roles(roles=[@value.VStr("admin")]),
    rrs_deny,
    admin_skip=true,
    permission="User.find",
  ) catch {
    _ => @value.VStr("err")
  }
  assert_eq(ok_admin, @value.VStr("ok"))
  assert_eq(calls.length(), 2)
}

///|
/// ②链 3b：数据权限——apply_data_auth_sc 过滤前后 Select：objAuth 命中 →
/// 谓词 AND 叠加既有 where_cond；objAuth 未登记 → 原样放行（INV-A2）。
test "数据权限：authed_select Select 过滤前后（INV-A2）" {
  let base : @eql.Select = {
    distinct: false,
    columns: ["id"],
    entity: "user",
    where_cond: Some(
      @eql.Cond::Compare(
        @eql.Expr::Col("active"),
        @eql.CmpOp::CmpEq,
        @eql.Expr::Lit(@value.VBool(true)),
      ),
    ),
    order_by: [],
    limit: None,
  }
  let auth = @acauth.ObjDataAuth::new("user", [
    @acauth.RoleDataAuth::new(Set::from_array(["user"]), predicates=[
      @acauth.DataPredicate::new("tenant", @acauth.OpEq, @value.VStr("t1")),
    ]),
  ])
  let filtered = authed_select(base, sc_with_roles(roles=[]), [auth])
  match filtered.where_cond {
    Some(
      @eql.And(
        _,
        @eql.Compare(
          @eql.Expr::Col(f),
          @eql.CmpOp::CmpEq,
          @eql.Expr::Lit(@value.VStr(v)),
        ),
      ),
    ) => {
      assert_eq(f, "tenant")
      assert_eq(v, "t1")
    }
    _ => assert_false(true)
  }
  // objAuth 未登记 → 原样放行
  let untouched = authed_select(base, sc_with_roles(roles=[]), [])
  assert_eq(untouched, base)
}

///|
/// 组装冒烟：BizModel 注册 crud 动作 → gate_invoke（auth 入口）→ CrudBiz
/// find_page —— 离线端到端竖切（store→Driver / auth→invoke / 查询读面）。
test "组装面：gate_invoke → CrudBiz find_page 离线端到端" {
  let d = @drv.MockDriver::new()
  let runner = MemoryRunner::new()
  let store = PgStore::new(driver=d, runner~, table="user", pk="id", columns=[
    "id", "name",
  ])
  let crud = assemble_crud(store, d, slice_entity())
  let model = @core.BizModel::new("User")
  let _ = model.register("findPage", @core.Query, (_data, ctx) => {
    // CrudBiz 面为 raise Error（typed-raise 非协变，WI9 披露）；handler 面为
    // typed raise BizError——错误映射 = 宿主传输面（Non-Goal），示例内捕获投影。
    try {
      let page = crud.find_page(0, 10, ctx)
      @value.VInt(page.total.to_int64())
    } catch {
      _ => @value.VNull
    }
  })
  runner.rows["user"] = [row2("1", "alice")]
  let out = gate_invoke(
    model,
    "findPage",
    @value.VNull,
    sc_with_roles(roles=[]),
    [@acauth.ResourceRoles::new("User.findPage", Set::from_array(["user"]))],
    permission="User.findPage",
  ) catch {
    _ => @value.VNull
  }
  assert_eq(out, @value.VInt(1L))
  // 读路径 SQL 形经 MemoryRunner 落证（Postgres 分页族）
  assert_eq(
    runner.descs[0].sql,
    "SELECT \"id\", \"name\" FROM \"user\" FETCH FIRST 10 ROWS ONLY",
  )
}
