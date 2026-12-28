/// nop-biz/core 测试矩阵：注册/重名 fail-fast（INV-B2）、调度解析序与两上游错误
///（INV-B3）、装饰链 order+短路+透传（INV-B4）、CrudBiz 五方法经 stub store
///（INV-C2~C4/C6）、with_tx 包裹成功/回滚（INV-C5，MockDriver 事件）、错误路径。
/// 测试驱动为本包本地 priv struct 显式 `impl BizStore`（黑盒测试不能声明本地 struct，
/// 故落 wbtest——WI24 先例族）。

///|
/// BizError 捕获助手：f 抛 BizError 则捕获，否则 None（BizError 定型 catch）
fn catch_biz(f : () -> Unit raise BizError) -> BizError? {
  let captured : Array[BizError] = []
  try f() catch {
    e => captured.push(e)
  } noraise {
    _ => ()
  }
  match captured {
    [] => None
    [e, ..] => Some(e)
  }
}

///|
/// Error 捕获助手（crud 面签名 raise Error；BizError 变体沿链上行）
fn catch_err(f : () -> Unit raise) -> Error? {
  let captured : Array[Error] = []
  try f() catch {
    e => captured.push(e)
  } noraise {
    _ => ()
  }
  match captured {
    [] => None
    [e, ..] => Some(e)
  }
}

///|
test "BizModel 注册+按名调度：handler 命中并收到 data/ctx" {
  let m = BizModel::new("User")
  m.register("getUser", Query, fn(data, ctx) {
    let _ = data
    @vae.VStr("u:\{ctx.user}")
  })
  let r = m.invoke(
    "getUser",
    @vae.VNull,
    Some(ServiceContext::new(user="alice")),
  )
  assert_eq(r, @vae.VStr("u:alice"))
}

///|
test "重名 fail-fast：注册期 EDuplicateAction，注册表保持原 handler（INV-B2）" {
  let m = BizModel::new("User")
  m.register("dup", Mutation, fn(_d, _c) { @vae.VStr("first") })
  let err = catch_biz(fn() -> Unit raise BizError {
    m.register("dup", Query, fn(_d, _c) { @vae.VStr("second") })
  })
  assert_eq(err, Some(EDuplicateAction("User", "dup")))
  // 原 handler 未被覆盖
  let r = m.invoke("dup", @vae.VNull, Some(ServiceContext::new()))
  assert_eq(r, @vae.VStr("first"))
}

///|
test "调度解析序①：未知名先于 context 校验抛 ENotSupportedAction（INV-B3）" {
  let m = BizModel::new("User")
  // action 未命中且 ctx 为 None：仍抛 NOT_SUPPORT（method_invoke 先 getAction）
  let err = catch_biz(fn() -> Unit raise BizError {
    let _ = m.invoke("missing", @vae.VNull, None)
  })
  assert_eq(err, Some(ENotSupportedAction("User", "missing")))
  // 已知名 + ctx 缺失：ENoSvcContext
  m.register("known", Query, fn(_d, _c) { @vae.VNull })
  let err2 = catch_biz(fn() -> Unit raise BizError {
    let _ = m.invoke("known", @vae.VNull, None)
  })
  assert_eq(err2, Some(ENoSvcContext("User", "known")))
}

///|
test "调度解析序②：ctx 在场则进入 handler（INV-B3 补面）" {
  let m = BizModel::new("User")
  m.register("known", Query, fn(_d, _c) { @vae.VStr("ok") })
  let r = m.invoke("known", @vae.VNull, Some(ServiceContext::new()))
  assert_eq(r, @vae.VStr("ok"))
}

///|
test "装饰链 order：最小 order 最外层，进出序对称（INV-B4）" {
  let log : Array[String] = []
  fn base(_d, _c) -> @vae.Value raise BizError {
    log.push("inner")
    if log.length() < 0 {
      raise EUnknown("unreachable")
    }
    @vae.VStr("ok")
  }

  fn deco(name : String, order : Int32) -> BizDecorator {
    {
      order,
      wrap: fn(h) {
        fn(d, c) -> @vae.Value raise BizError {
          log.push("enter:\{name}")
          let v = h(d, c)
          log.push("exit:\{name}")
          v
        }
      },
    }
  }

  let h = apply_decorators(base, [deco("c", 30), deco("a", 10), deco("b", 20)])
  let v = h(@vae.VNull, ServiceContext::new())
  assert_eq(v, @vae.VStr("ok"))
  assert_eq(log, [
    "enter:a", "enter:b", "enter:c", "inner", "exit:c", "exit:b", "exit:a",
  ])
}

///|
test "装饰链短路：装饰器在内层调用前抛错，inner 不执行（INV-B4）" {
  let ran : Array[Bool] = []
  fn base(_d, _c) -> @vae.Value raise BizError {
    ran.push(true)
    if ran.length() < 0 {
      raise EUnknown("unreachable")
    }
    @vae.VStr("no")
  }

  let short = {
    order: 1,
    wrap: fn(_h) {
      fn(_d, _c) -> @vae.Value raise BizError {
        raise EUnknown("short-circuit")
      }
    },
  }
  let h = apply_decorators(base, [short])
  let err = catch_biz(fn() -> Unit raise BizError {
    let _ = h(@vae.VNull, ServiceContext::new())
  })
  assert_eq(err, Some(EUnknown("short-circuit")))
  assert_eq(ran, [])
}

///|
test "装饰链透传：inner 抛错沿链上行不吞（INV-B4）" {
  fn base(_d, _c) -> @vae.Value raise BizError {
    raise EUnknown("boom")
  }

  let pass = {
    order: 1,
    wrap: fn(h) {
      fn(d, c) -> @vae.Value raise BizError {
        let v = h(d, c)
        v
      }
    },
  }
  let h = apply_decorators(base, [pass])
  let err = catch_biz(fn() -> Unit raise BizError {
    let _ = h(@vae.VNull, ServiceContext::new())
  })
  assert_eq(err, Some(EUnknown("boom")))
}

///|
/// CrudBiz 测试 stub store：内存行数组 + 事件日志 + 可注失败点
priv struct StubStore {
  rows : Array[(String, Map[String, @vae.Value])]
  mut log : Array[String]
  mut fail_update : Bool
}

///|
fn stub_store() -> StubStore {
  { rows: [], log: [], fail_update: false, }
}

///|
fn row_of(
  id : String,
  extra~ : Map[String, @vae.Value] = Map([]),
) -> Map[String, @vae.Value] {
  let r : Map[String, @vae.Value] = Map([])
  r["id"] = @vae.VStr(id)
  for k, v in extra {
    r[k] = v
  }
  r
}

///|
impl BizStore for StubStore with fn get(self, entity, id) -> Map[
  String,
  @vae.Value,
]? raise Error {
  let _ = entity
  self.log.push("get")
  for pair in self.rows {
    let (rid, row) = pair
    if rid == id {
      return Some(row)
    }
  }
  None
}

///|
impl BizStore for StubStore with fn insert(self, entity, data) -> Unit raise Error {
  let _ = entity
  self.log.push("insert")
  let id = match data.get("id") {
    Some(@vae.VStr(s)) => s
    _ => ""
  }
  self.rows.push((id, data))
}

///|
impl BizStore for StubStore with fn update(self, entity, data) -> Unit raise Error {
  let _ = entity
  self.log.push("update")
  if self.fail_update {
    raise EUnknown("store update failed")
  }
  let id = match data.get("id") {
    Some(@vae.VStr(s)) => s
    _ => ""
  }
  for i = 0; i < self.rows.length(); i = i + 1 {
    if self.rows[i].0 == id {
      self.rows[i] = (id, data)
      return
    }
  }
  self.rows.push((id, data))
}

///|
impl BizStore for StubStore with fn delete(self, entity, id) -> Bool raise Error {
  let _ = entity
  self.log.push("delete")
  for i = 0; i < self.rows.length(); i = i + 1 {
    if self.rows[i].0 == id {
      let _ = self.rows.remove(i)
      return true
    }
  }
  false
}

///|
impl BizStore for StubStore with fn query(self, entity, offset, limit) -> (
  Array[Map[String, @vae.Value]],
  Int32,
) raise Error {
  let _ = entity
  self.log.push("query")
  let items : Array[Map[String, @vae.Value]] = []
  let total = self.rows.length()
  for i = offset; i < total && i < offset + limit; i = i + 1 {
    items.push(self.rows[i].1)
  }
  (items, total)
}

///|
/// OrmEntityModel 全字面量构造（字段不可变，db_pk_name 直接钉 "id"）
fn test_entity() -> @mdl.OrmEntityModel {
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
fn make_crud(store : StubStore, d : @drv.MockDriver) -> CrudBiz {
  CrudBiz::new(entity=test_entity(), store~, driver=d)
}

///|
test "CrudBiz get：按 id 命中/未命中 None（INV-C2）" {
  let store = stub_store()
  let crud = make_crud(store, @drv.MockDriver::new())
  BizStore::insert(store, "User", row_of("1"))
  let hit = crud.get("1", ServiceContext::new())
  assert_eq(hit, Some(row_of("1")))
  let miss = crud.get("404", ServiceContext::new())
  assert_eq(miss, None)
}

///|
test "CrudBiz save：pk 缺失 insert / pk 在场 update（INV-C3）" {
  let store = stub_store()
  let crud = make_crud(store, @drv.MockDriver::new())
  // 无 pk → insert
  let no_pk : Map[String, @vae.Value] = Map([])
  no_pk["name"] = @vae.VStr("a")
  let saved = crud.save(no_pk, ServiceContext::new())
  assert_eq(saved.get("name"), Some(@vae.VStr("a")))
  assert_eq(store.log, ["insert"])
  assert_eq(store.rows.length(), 1)
  // 有 pk → update 路径（stub 内 "1" 不存在则追加为新行）
  let with_pk = row_of("1", extra={ "name": @vae.VStr("b") })
  let _ = crud.save(with_pk, ServiceContext::new())
  assert_eq(store.log, ["insert", "update"])
  assert_eq(store.rows.length(), 2)
  // 再次有 pk → update 原地替换，行数不变（insert-or-update 判定正确）
  let again = row_of("1", extra={ "name": @vae.VStr("c") })
  let _ = crud.save(again, ServiceContext::new())
  assert_eq(store.log, ["insert", "update", "update"])
  assert_eq(store.rows.length(), 2)
  assert_eq(store.rows[1].1.get("name"), Some(@vae.VStr("c")))
}

///|
test "CrudBiz save：空 data 抛 EEmptyData（INV-C3，上游 ERR_BIZ_EMPTY_DATA_FOR_SAVE）" {
  let store = stub_store()
  let crud = make_crud(store, @drv.MockDriver::new())
  let empty : Map[String, @vae.Value] = Map([])
  let err = catch_err(fn() -> Unit raise {
    let _ = crud.save(empty, ServiceContext::new())
  })
  match err {
    Some(EEmptyData(entity)) => assert_eq(entity, "User")
    _ => fail("expected EEmptyData(User)")
  }
  assert_eq(store.log, [])
}

///|
test "CrudBiz update：pk 缺失/空 data 抛 EEmptyData，合法路径仅 update（INV-C4）" {
  let store = stub_store()
  let crud = make_crud(store, @drv.MockDriver::new())
  BizStore::insert(store, "User", row_of("1"))
  let empty : Map[String, @vae.Value] = Map([])
  let e1 = catch_err(fn() -> Unit raise {
    let _ = crud.update(empty, ServiceContext::new())
  })
  match e1 {
    Some(EEmptyData(entity)) => assert_eq(entity, "User")
    _ => fail("expected EEmptyData(User)")
  }
  let no_pk : Map[String, @vae.Value] = Map([])
  no_pk["name"] = @vae.VStr("x")
  let e2 = catch_err(fn() -> Unit raise {
    let _ = crud.update(no_pk, ServiceContext::new())
  })
  match e2 {
    Some(EEmptyData(entity)) => assert_eq(entity, "User")
    _ => fail("expected EEmptyData(User)")
  }
  let _ = crud.update(
    row_of("1", extra={ "name": @vae.VStr("u") }),
    ServiceContext::new(),
  )
  assert_eq(store.log, ["insert", "update"])
  assert_eq(store.rows.length(), 1)
}

///|
test "CrudBiz delete：命中 true 并移除 / 未命中 false（INV-C6，上游 L1141-1142）" {
  let store = stub_store()
  let crud = make_crud(store, @drv.MockDriver::new())
  BizStore::insert(store, "User", row_of("1"))
  assert_eq(crud.delete("1", ServiceContext::new()), true)
  assert_eq(crud.delete("1", ServiceContext::new()), false)
  assert_eq(store.rows.length(), 0)
}

///|
test "CrudBiz findPage：PageBean{items, offset, limit, total}（INV-C6，上游 L344-403）" {
  let store = stub_store()
  let crud = make_crud(store, @drv.MockDriver::new())
  BizStore::insert(store, "User", row_of("1"))
  BizStore::insert(store, "User", row_of("2"))
  BizStore::insert(store, "User", row_of("3"))
  let page = crud.find_page(1, 2, ServiceContext::new())
  assert_eq(page.total, 3)
  assert_eq(page.offset, 1)
  assert_eq(page.limit, 2)
  assert_eq(page.items.length(), 2)
  assert_eq(page.items[0].get("id"), Some(@vae.VStr("2")))
  assert_eq(page.items[1].get("id"), Some(@vae.VStr("3")))
  // 越界偏移：items 空、total 不变
  let page2 = crud.find_page(10, 2, ServiceContext::new())
  assert_eq(page2.items, [])
  assert_eq(page2.total, 3)
}

///|
test "tx 包裹：mutation 经 with_tx 事件序 TxBegin→TxCommit（INV-C5，MockDriver）" {
  let store = stub_store()
  let d = @drv.MockDriver::new()
  let crud = make_crud(store, d)
  let _ = crud.save(row_of("1"), ServiceContext::new())
  assert_eq(@drv.Driver::events(d), [
    @drv.DriverEvent::TxBegin,
    @drv.DriverEvent::TxCommit,
  ])
}

///|
test "tx 包裹失败：store 抛错 → TxRollback 且原始错误上行（INV-C5，MockDriver）" {
  let store = stub_store()
  store.fail_update = true
  let d = @drv.MockDriver::new()
  let crud = make_crud(store, d)
  BizStore::insert(store, "User", row_of("1"))
  store.log = []
  let err = catch_err(fn() -> Unit raise {
    let _ = crud.update(row_of("1"), ServiceContext::new())
  })
  match err {
    Some(EUnknown(msg)) => assert_eq(msg, "store update failed")
    _ => fail("expected EUnknown(store update failed)")
  }
  assert_eq(@drv.Driver::events(d), [
    @drv.DriverEvent::TxBegin,
    @drv.DriverEvent::TxRollback,
  ])
  // get（Query 类）无 tx 包裹：无事务事件
  let _ = crud.get("1", ServiceContext::new())
  assert_eq(@drv.Driver::events(d), [
    @drv.DriverEvent::TxBegin,
    @drv.DriverEvent::TxRollback,
  ])
}
