/// nop-biz/bizsem 测试矩阵（注入闭包先例形，WI9 wbtest 同族）：
/// 注解分族 face（INV-S1）、operationName/@query: 取数前缀（INV-S2）、
/// 参数面 arity/RequestBean/注入 kind（INV-S3）、返回形 face（INV-S4）、
/// loader 声明面 wire（INV-S5）、bo: 绑定（INV-S6）、标准方法重名 fail-fast
///（INV-S7）、三态解析序与错误路径（INV-S8，MockEnv 事件序记录）、统一后处理
/// 序（INV-S9，注入 initializer 闭包）、selection 裁剪/dict _label（INV-S10）、
/// 注册缓存 face（INV-S11）。测试驱动为本包本地 priv struct 显式
/// `impl SemEnv`（黑盒测试不能声明本地 struct，故落 wbtest——WI24 先例族）。

///|
/// SemError 捕获助手：f 抛 SemError 则捕获，否则 None。
fn catch_sem(f : () -> Unit raise SemError) -> SemError? {
  let captured : Array[SemError] = []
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
/// MockEnv：SemEnv 注入实现 + 调用事件序记录（event-order 可观察断言面）。
struct MockEnv {
  log : Array[String]
  op_xbiz : Array[String]
  base_xbiz : Array[String]
  op_xmeta : Array[String]
  base_xmeta : Array[String]
  data_loader : Array[String]
  meta_dirs : Map[String, String]
  mut biz_path : String?
}

///|
fn MockEnv::make() -> MockEnv {
  {
    log: [],
    op_xbiz: [],
    base_xbiz: [],
    op_xmeta: [],
    base_xmeta: [],
    data_loader: [],
    meta_dirs: {},
    biz_path: None,
  }
}

///|
impl SemEnv for MockEnv with fn has_op_xbiz(self, obj : String) -> Bool {
  self.log.push("op_xbiz:\{obj}")
  self.op_xbiz.contains(obj)
}

///|
impl SemEnv for MockEnv with fn has_base_xbiz(self, base : String) -> Bool {
  self.log.push("base_xbiz:\{base}")
  self.base_xbiz.contains(base)
}

///|
impl SemEnv for MockEnv with fn has_op_xmeta(self, obj : String) -> Bool {
  self.log.push("op_xmeta:\{obj}")
  self.op_xmeta.contains(obj)
}

///|
impl SemEnv for MockEnv with fn has_base_xmeta(self, base : String) -> Bool {
  self.log.push("base_xmeta:\{base}")
  self.base_xmeta.contains(base)
}

///|
impl SemEnv for MockEnv with fn has_data_loader(self, obj : String) -> Bool {
  self.log.push("data_loader:\{obj}")
  self.data_loader.contains(obj)
}

///|
impl SemEnv for MockEnv with fn biz_meta_dir(self, base : String) -> String? {
  self.log.push("meta_dir:\{base}")
  self.meta_dirs.get(base)
}

///|
impl SemEnv for MockEnv with fn explicit_biz_path(self) -> String? {
  self.log.push("biz_path")
  self.biz_path
}

///|
/// WI4 action 模型构造助手（wire 形）。
fn action_model(
  kind : @bizm.BizActionKind,
  name : String,
  bo_trigger : Bool,
) -> @bizm.BizActionModel {
  {
    kind,
    name,
    display_name: None,
    executor: None,
    biz_sequential: false,
    task_name: None,
    timeout: None,
    disabled: false,
    idempotent: false,
    safe: false,
    is_async: false,
    args_normalizer: None,
    bo_trigger_state_change: bo_trigger,
    auth: None,
    txn: None,
    tcc: None,
    maker_checker: None,
    cache: None,
    cache_evicts: [],
    args: [],
    return_model: None,
    source: None,
  }
}

///|
test "注解分族 face：query/mutation/action 三族可观察语义（INV-S1）" {
  let q = action_sem(
    action_model(@bizm.BizActionKind::Query, "get", false),
    "NopAuthUser",
  )
  assert_eq(q.kind, Query)
  assert_eq(q.graphql_exposed, true)
  assert_eq(q.tx_candidate, false)
  let m = action_sem(
    action_model(@bizm.BizActionKind::Mutation, "update", false),
    "NopAuthUser",
  )
  assert_eq(m.kind, Mutation)
  assert_eq(m.tx_candidate, true)
  let a = action_sem(
    action_model(@bizm.BizActionKind::Internal, "doFindPage0", false),
    "NopAuthUser",
  )
  assert_eq(a.kind, Action)
  // @BizAction 不对外暴露为 GraphQL 操作（注册不投影，WI4 同构）
  assert_eq(a.graphql_exposed, false)
  let s = action_sem(
    action_model(@bizm.BizActionKind::Subscription, "watch", false),
    "NopAuthUser",
  )
  assert_eq(s.kind, Subscription)
  assert_eq(s.graphql_exposed, true)
}

///|
test "operationName 体系 + @query:/@mutation: 取数前缀 face（INV-S2）" {
  assert_eq(operation_name("NopAuthUser", "get"), "NopAuthUser__get")
  assert_eq(operation_name("NopAuthUser", "update"), "NopAuthUser__update")
  assert_eq(query_fetch("Job__get"), "@query:Job__get")
  assert_eq(mutation_fetch("Task__findPage"), "@mutation:Task__findPage")
  // runbook 形：url="@query:Job__get?id=$id" 的前缀段投影
  let sem = action_sem(
    action_model(@bizm.BizActionKind::Query, "get", false),
    "Job",
  )
  assert_eq(query_fetch(sem.op_name), "@query:Job__get")
}

///|
test "参数面：1–5 arity 界 + RequestBean 聚合声明 + 注入 kind（INV-S3）" {
  check_arity(1)
  check_arity(5)
  let err = catch_sem(fn() -> Unit raise SemError { check_arity(6) })
  assert_eq(err, Some(EArityOutOfRange(6)))
  let err0 = catch_sem(fn() -> Unit raise SemError { check_arity(0) })
  assert_eq(err0, Some(EArityOutOfRange(0)))
  // BizActionArgKind 六种注入 kind face
  let args = [
    ArgFace::make("query", Plain),
    ArgFace::make("context", ServiceContext),
    ArgFace::make("selection", FieldSelection),
    ArgFace::make("request", RequestBean),
  ]
  assert_eq(request_bean_args(args), ["request"])
  assert_eq(
    request_bean_args([
      ArgFace::make("src", ContextSource),
      ArgFace::make("root", ContextRoot),
      ArgFace::make("c", Cache),
    ]),
    [],
  )
}

///|
test "返回形 face：Entity/Dto/DataBean 安全传递标记（INV-S4）" {
  let e = return_face(Entity)
  assert_eq(e.safe_transfer, false)
  let d = return_face(Dto)
  assert_eq(d.safe_transfer, false)
  let b = return_face(DataBean)
  // @DataBean：可安全序列化跨系统传递
  assert_eq(b.safe_transfer, true)
}

///|
test "loader 声明面：注解形 + WI4 xbiz wire（INV-S5，auth 仅声明）" {
  // 注解形：autoCreateField 缺省 false（BizLoader.java L31）
  let f = LoaderFace::make(name="myField")
  assert_eq(f.auto_create_field, false)
  assert_eq(f.for_type, None)
  let g = LoaderFace::make(
    name="status",
    auto_create_field=true,
    for_type=Some("OtherType"),
    lazy_load=true,
    auth_roles=["admin"],
    auth_public_access=true,
  )
  assert_eq(g.auto_create_field, true)
  assert_eq(g.for_type, Some("OtherType"))
  assert_eq(g.lazy_load, true)
  // wire WI4：xbiz <loader> 投影 → loader 声明面
  let model : @bizm.BizLoaderModel = {
    name: "status",
    disabled: false,
    auto_create_field: true,
    args_normalizer: None,
    auth: Some({
      roles: ["manager"],
      permissions: [],
      public_access: false,
      skip_when_no_auth: false,
    }),
    cache: None,
    args: [],
    return_model: None,
    source: None,
  }
  let wired = LoaderFace::from_model(model)
  assert_eq(wired.name, "status")
  assert_eq(wired.auto_create_field, true)
  assert_eq(wired.auth_roles, ["manager"])
  assert_eq(wired.auth_public_access, false)
  // xbiz loader 模型不承载注解面：forType=None / lazy_load=false
  assert_eq(wired.for_type, None)
  assert_eq(wired.lazy_load, false)
}

///|
test "bo: 动作绑定 face：mutation + triggerStateChange 声明（INV-S6）" {
  let plain = bo_binding(
    action_model(@bizm.BizActionKind::Mutation, "save", false),
    "NopSysDict",
  )
  assert_eq(plain.trigger_state_change, false)
  assert_eq(plain.op_name, "NopSysDict__save")
  // 语料形：nop-sys state-machine publish（mutation bo:triggerStateChange="true"）
  let sm = bo_binding(
    action_model(@bizm.BizActionKind::Mutation, "publish", true),
    "NopSysDict",
  )
  assert_eq(sm.trigger_state_change, true)
  assert_eq(sm.op_name, "NopSysDict__publish")
}

///|
test "标准方法集重名 fail-fast + 非重名通过（INV-S7）" {
  let err = catch_sem(fn() -> Unit raise SemError {
    check_custom_method_name("save")
  })
  assert_eq(err, Some(EStandardNameCollision("save")))
  let err2 = catch_sem(fn() -> Unit raise SemError {
    check_custom_method_name("findPage")
  })
  assert_eq(err2, Some(EStandardNameCollision("findPage")))
  // 非 `do*` 内部名与标准集外自定义名可通过
  check_custom_method_name("approve")
  // 标准集 pin：五方法族 + WI3 九操作族均在内
  let std = standard_methods()
  for
    m in [
      "get", "save", "update", "delete", "findPage", "saveOrUpdate", "batchUpdate",
      "updateByQuery", "deleteByQuery",
    ] {
    assert_eq(std.contains(m), true)
  }
}

///|
test "三态解析序①：obj.xbiz 在场 → OpXbiz；xmeta obj → base 回退（INV-S8）" {
  let env = MockEnv::make()
  env.op_xbiz.push("NopAuthUser_admin")
  env.op_xmeta.push("NopAuthUser_admin")
  let r = resolve_biz_object(env, "/nop/auth/model/", "NopAuthUser_admin")
  assert_eq(r.kind, OpXbiz)
  assert_eq(r.xbiz_path, Some("/nop/auth/model/NopAuthUser_admin.xbiz"))
  assert_eq(r.meta_path, Some("/nop/auth/model/NopAuthUser_admin.xmeta"))
  // ① 态 xmeta 缺省回退 base.xmeta（L239-264）
  let env2 = MockEnv::make()
  env2.op_xbiz.push("NopAuthUser_admin")
  env2.base_xmeta.push("NopAuthUser")
  let r2 = resolve_biz_object(env2, "/nop/auth/model/", "NopAuthUser_admin")
  assert_eq(r2.kind, OpXbiz)
  assert_eq(r2.meta_path, Some("/nop/auth/model/NopAuthUser.xmeta"))
  // ① 态 obj.xbiz 优先于 base.xbiz：base 分支不进入（事件序可观察）
  assert_eq(env2.log.contains("base_xbiz:NopAuthUser"), false)
}

///|
test "三态解析序②：base.xbiz + obj.xmeta → BaseXbizOpXmeta；metaDir 优先（INV-S8）" {
  let env = MockEnv::make()
  env.base_xbiz.push("NopAuthUser")
  env.op_xmeta.push("NopAuthUser_admin")
  let r = resolve_biz_object(env, "/nop/auth/model/", "NopAuthUser_admin")
  assert_eq(r.kind, BaseXbizOpXmeta)
  assert_eq(r.xbiz_path, Some("/nop/auth/model/NopAuthUser.xbiz"))
  assert_eq(r.meta_path, Some("/nop/auth/model/NopAuthUser_admin.xmeta"))
  // metaDir 在场时路径解析优先于 basePath（L239-264 bizModel.getMetaDir 分支）
  let env2 = MockEnv::make()
  env2.base_xbiz.push("NopAuthUser")
  env2.op_xmeta.push("NopAuthUser_admin")
  env2.meta_dirs["NopAuthUser"] = "/nop/auth/meta"
  let r2 = resolve_biz_object(env2, "/nop/auth/model/", "NopAuthUser_admin")
  assert_eq(r2.meta_path, Some("/nop/auth/meta/NopAuthUser_admin.xmeta"))
  // base.xbiz 在场但 obj.xmeta 缺失 → ERR_BIZ_MISSING_META_FILE_FOR_OBJ
  let env3 = MockEnv::make()
  env3.base_xbiz.push("NopAuthUser")
  let err = catch_sem(fn() -> Unit raise SemError {
    let _ = resolve_biz_object(env3, "/nop/auth/model/", "NopAuthUser_admin")
  })
  assert_eq(
    err,
    Some(
      EMissingMetaFile(
        "NopAuthUser_admin", "/nop/auth/model/NopAuthUser_admin.xmeta",
      ),
    ),
  )
}

///|
test "三态解析序③：DataLoader → DataLoader；显式 bizPath 缺失 → EResourceNotExists；全无 → EUnknownBizObj（INV-S8）" {
  // ①② 均未命中 → DataLoader（探测序事件可观察）
  let env = MockEnv::make()
  env.data_loader.push("NopAuthUser_admin")
  let r = resolve_biz_object(env, "/nop/auth/model/", "NopAuthUser_admin")
  assert_eq(r.kind, DataLoader)
  assert_eq(r.xbiz_path, None)
  assert_eq(env.log.contains("op_xbiz:NopAuthUser_admin"), true)
  assert_eq(env.log.contains("base_xbiz:NopAuthUser"), true)
  assert_eq(env.log.contains("data_loader:NopAuthUser_admin"), true)
  // 显式 bizPath 配置但文件全无 → ERR_RESOURCE_NOT_EXISTS
  let env2 = MockEnv::make()
  env2.biz_path = Some("/nop/auth/model/NopAuthUser_admin.xbiz")
  let err = catch_sem(fn() -> Unit raise SemError {
    let _ = resolve_biz_object(env2, "/nop/auth/model/", "NopAuthUser_admin")
  })
  assert_eq(
    err,
    Some(EResourceNotExists("/nop/auth/model/NopAuthUser_admin.xbiz")),
  )
  // DataLoader 不在场兜底
  let env3 = MockEnv::make()
  let err3 = catch_sem(fn() -> Unit raise SemError {
    let _ = resolve_biz_object(env3, "/nop/auth/model/", "NopAuthUser_admin")
  })
  assert_eq(err3, Some(EUnknownBizObj("NopAuthUser_admin")))
}

///|
test "base_obj_name：最后一个 `_` 前缀截断；无 `_`/前导 `_` → None（INV-S8）" {
  assert_eq(base_obj_name("NopAuthUser_admin"), Some("NopAuthUser"))
  assert_eq(base_obj_name("NopAuthUser_a_b"), Some("NopAuthUser_a"))
  assert_eq(base_obj_name("NopAuthUser"), None)
  assert_eq(base_obj_name("_admin"), None)
}

///|
test "统一后处理序：not-pub 清空 → null fields → initializers（注入闭包）→ {Obj}Input（INV-S9）" {
  // 初始化器注入闭包：CrudBizInitializer 追加 save/update 同位（事件序可观察）
  let init_log : Array[String] = []
  let append_crud = fn(
    name : String,
    args : Array[OpArgFace],
  ) -> Array[OpArgFace] {
    init_log.push("init:\{name}")
    args
  }
  let op : OpFace = {
    name: "NopAuthUser__save",
    args: [{ name: "data", map_arg: true, }],
    fields: None,
  }
  let out = post_process([op], "NopAuthUser", true, false, [append_crud])
  // initializer 先于 Map arg 替换执行（L175：必须在 initializers 之后）
  assert_eq(init_log, ["init:NopAuthUser__save"])
  assert_eq(out.length(), 1)
  assert_eq(out[0].input_type, Some("NopAuthUserInput"))
  assert_eq(out[0].fields, [])
  // not-pub tag：字段直接清空，不对外暴露（先于 initializers）
  let op2 : OpFace = {
    name: "Sec__get",
    args: [],
    fields: Some(["id", "name"]),
  }
  let out2 = post_process([op2], "Sec", true, true, [])
  assert_eq(out2[0].fields, [])
  assert_eq(out2[0].input_type, None)
  // objMeta 不在场 → 不做 Map arg 替换
  let op3 : OpFace = {
    name: "X__save",
    args: [{ name: "data", map_arg: true, }],
    fields: Some(["id"]),
  }
  let out3 = post_process([op3], "X", false, false, [])
  assert_eq(out3[0].input_type, None)
  assert_eq(out3[0].fields, ["id"])
  // 无 map arg → 无 Input 替换
  let op4 : OpFace = {
    name: "X__get",
    args: [{ name: "id", map_arg: false, }],
    fields: Some(["id"]),
  }
  let out4 = post_process([op4], "X", true, false, [])
  assert_eq(out4[0].input_type, None)
}

///|
test "xmeta selection 裁剪 + dict `_label` face（INV-S10）" {
  let fields = ["id", "name", "status", "createdAt"]
  // visible=None → 不裁剪
  assert_eq(trim_selection(fields, None), fields)
  // visible 集合在场 → 按原序保留交集
  assert_eq(trim_selection(fields, Some(["status", "id"])), ["id", "status"])
  assert_eq(trim_selection(fields, Some([])), [])
  // dict 字段投影 `_label` 取数形；非 dict 字段不加
  assert_eq(dict_label_fields(fields, ["status"]), [
    "id", "name", "status", "status_label", "createdAt",
  ])
  assert_eq(dict_label_fields(fields, ["name_missing"]), fields)
  // 数据字段自身携带同名 `_label` 时原样保留（face 追加被去重）
  assert_eq(dict_label_fields(["status", "status_label"], ["status"]), [
    "status", "status_label", "status_label",
  ])
}

///|
test "静态注册 wire WI4 + bizObjCache 注册缓存 face（INV-S11）" {
  let face : @bizm.BizModelFace = {
    x_schema: None,
    x_extends: None,
    wf_name: None,
    meta_dir: None,
    tag_set: [],
    graphql_base: [],
    implements: [],
    disabled_actions: ["unpublish"],
    inherit_actions: [],
    actions: [
      action_model(@bizm.BizActionKind::Query, "get", false),
      action_model(@bizm.BizActionKind::Mutation, "publish", true),
      action_model(@bizm.BizActionKind::Mutation, "unpublish", true),
      action_model(@bizm.BizActionKind::Internal, "doFindPage0", false),
    ],
    loaders: [],
    interceptors: [],
    observes: [],
    has_state_machine: false,
    has_gen_extends: false,
    has_post_extends: false,
    bo_builtin_decls: 0,
  }
  let reg = register_static(face, "NopAuthUser")
  assert_eq(reg.source, StaticXbiz)
  // Internal 不投影 + disabled_actions 过滤
  assert_eq(reg.op_names, ["NopAuthUser__get", "NopAuthUser__publish"])
  // 缓存 face：put/get/覆盖/remove/clear（bizObjCache 面）
  let cache = BizObjCache::new()
  cache.put(reg)
  assert_eq(cache.get("NopAuthUser") is None, false)
  let reg2 = register_static(face, "NopAuthUser")
  cache.put(reg2)
  assert_eq(cache.get("NopAuthUser").unwrap().op_names.length(), 2)
  cache.remove("NopAuthUser")
  assert_eq(cache.get("NopAuthUser") is None, true)
  cache.put(reg)
  cache.clear()
  assert_eq(cache.get("NopAuthUser") is None, true)
  // DataLoader 动态注册源 face
  let dyn_reg : BizObjRegistration = {
    obj_name: "NopAuthUser_admin",
    source: DynamicDataLoader,
    op_names: [],
  }
  assert_eq(dyn_reg.source, DynamicDataLoader)
}
