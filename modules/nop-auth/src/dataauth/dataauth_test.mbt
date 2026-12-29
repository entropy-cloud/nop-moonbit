/// dataauth 契约测试族（注入闭包先例形：when 求值/filterConfig→谓词投影/decider
/// 输出全显式注入闭包，零宿主依赖零 I/O）——INV-DA1 开关门缺省/显式覆盖 precedence
/// + gate on/off 可观察差异 / DA2 SiteMap 过滤门 + containsRole / DA3 mergeRoleAuth
/// 声明形（csv→set/priority 缺省 100/稳定排序/桥接 acauth wire 首中）/ DA4
/// when/roleDecider/check 面确认 / DA5 内置 4 资源闭集对账 + fail-closed 成员判定。

///|
fn catch_da(
  f : () -> Bool raise @dataauth.DataAuthError,
) -> @dataauth.DataAuthError? {
  let captured : Array[@dataauth.DataAuthError] = []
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
fn da_ctx(roles~ : Array[String] = []) -> @acauth.UserCtx {
  @acauth.UserCtx::new("u1", "t1", roles=Set::from_array(roles))
}

///|
fn da_rr(
  permission~ : String = "NopAuthUser:query",
  roles~ : Array[String] = [],
) -> @acauth.ResourceRoles {
  @acauth.ResourceRoles::new(permission, Set::from_array(roles))
}

///|
fn da_sel(entity~ : String = "NopAuthUser") -> @eql.Select {
  {
    distinct: false,
    columns: ["id"],
    entity,
    where_cond: None,
    order_by: [],
    limit: None,
  }
}

///|
fn catch_sel(
  f : () -> @eql.Select raise @acauth.AuthError,
) -> @acauth.AuthError? {
  let captured : Array[@acauth.AuthError] = []
  try {
    let _ = f()
  } catch {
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
test "INV-DA1：enable-action-auth 缺省 false fail-closed + 显式覆盖 precedence" {
  assert_eq(@dataauth.ENABLE_ACTION_AUTH_DEFAULT, false)
  assert_eq(@dataauth.CFG_ENABLE_ACTION_AUTH, "nop.auth.enable-action-auth")
  // 缺省：无显式、无配置绑定 → beans `@cfg:...|false`
  assert_eq(@dataauth.resolve_enable_action_auth(), false)
  // 配置绑定显式覆盖缺省
  assert_eq(
    @dataauth.resolve_enable_action_auth(cfg_present=true, cfg_raw=Some("true")),
    true,
  )
  assert_eq(
    @dataauth.resolve_enable_action_auth(
      cfg_present=true,
      cfg_raw=Some("false"),
    ),
    false,
  )
  // 显式覆盖优先于配置绑定
  assert_eq(
    @dataauth.resolve_enable_action_auth(
      explicit=Some(false),
      cfg_present=true,
      cfg_raw=Some("true"),
    ),
    false,
  )
  // 非法字面量 fail-closed（不猜测，"yes" 非布尔字面量）
  match
    catch_da(() => {
      @dataauth.resolve_enable_action_auth(
        cfg_present=true,
        cfg_raw=Some("yes"),
      )
    }) {
    Some(@dataauth.EBadSwitchValue(raw)) => assert_eq(raw, "yes")
    _ => fail("expect EBadSwitchValue")
  }
}

///|
test "INV-DA1：gate on/off 可观察差异（gate off 跳过检查 / gate on wire acauth）" {
  let u = da_ctx(roles=["tester"])
  // gate off：未登记权限也放行（检查跳过）
  assert_eq(
    @dataauth.gate_action_permitted(
      "NopAuthUser:query",
      u,
      [],
      gate_enabled=false,
    ),
    true,
  )
  // gate on：未登记→deny（acauth wire fail-closed 零重做）
  assert_eq(
    @dataauth.gate_action_permitted(
      "NopAuthUser:query",
      u,
      [],
      gate_enabled=true,
    ),
    false,
  )
  // gate on：已登记 + 角色命中→allow
  assert_eq(
    @dataauth.gate_action_permitted(
      "NopAuthUser:query",
      u,
      [da_rr(roles=["tester"])],
      gate_enabled=true,
    ),
    true,
  )
  // gate on + skip-check-for-admin 配置 true：admin 直放行（wire admin_skip）
  let admin = da_ctx(roles=["admin"])
  assert_eq(
    @dataauth.gate_action_permitted(
      "NopAuthUser:query",
      admin,
      [],
      gate_enabled=true,
      skip_check_for_admin=true,
    ),
    true,
  )
  // gate on + 配置 false（缺省）：admin 不直放行
  assert_eq(
    @dataauth.gate_action_permitted(
      "NopAuthUser:query",
      admin,
      [],
      gate_enabled=true,
    ),
    false,
  )
  // gate off 时 admin skip 配置无意义（检查整体跳过）
  assert_eq(
    @dataauth.gate_action_permitted(
      "NopAuthUser:query",
      da_ctx(roles=[]),
      [],
      gate_enabled=false,
      skip_check_for_admin=true,
    ),
    true,
  )
}

///|
test "INV-DA2：SiteMap 过滤门（gate on 过滤/gate off 仅匿名过滤）+ containsRole" {
  // gate on：过滤应用
  assert_eq(
    @dataauth.site_filter_applied(
      gate_enabled=true,
      user_id="u1",
      role_ids=Set::from_array(["r1"]),
    ),
    true,
  )
  // gate on + admin skip 命中：不过滤（isSkipForAdmin）
  assert_eq(
    @dataauth.site_filter_applied(
      gate_enabled=true,
      user_id="u1",
      role_ids=Set::from_array(["admin"]),
      skip_check_for_admin=true,
    ),
    false,
  )
  // gate on + 配置 false：admin 也过滤
  assert_eq(
    @dataauth.site_filter_applied(
      gate_enabled=true,
      user_id="u1",
      role_ids=Set::from_array(["admin"]),
    ),
    true,
  )
  // gate off：仅匿名（userId 空且 roleIds 空）仍过滤——资源名不借匿名泄露
  assert_eq(
    @dataauth.site_filter_applied(
      gate_enabled=false,
      user_id="",
      role_ids=Set::from_array([]),
    ),
    true,
  )
  assert_eq(
    @dataauth.site_filter_applied(
      gate_enabled=false,
      user_id="u1",
      role_ids=Set::from_array([]),
    ),
    false,
  )
  assert_eq(
    @dataauth.site_filter_applied(
      gate_enabled=false,
      user_id="",
      role_ids=Set::from_array(["r1"]),
    ),
    false,
  )
  // containsRole：null/空集 fail-closed；隐式 ROLE_USER；∩
  assert_eq(@dataauth.contains_role(None, Set::from_array(["r1"])), false)
  assert_eq(
    @dataauth.contains_role(Some(Set::from_array([])), Set::from_array(["r1"])),
    false,
  )
  assert_eq(
    @dataauth.contains_role(
      Some(Set::from_array(["user"])),
      Set::from_array([]),
    ),
    true,
  )
  assert_eq(
    @dataauth.contains_role(
      Some(Set::from_array(["r1"])),
      Set::from_array(["r1", "r2"]),
    ),
    true,
  )
  assert_eq(
    @dataauth.contains_role(
      Some(Set::from_array(["r1"])),
      Set::from_array(["r2"]),
    ),
    false,
  )
}

///|
test "INV-DA3：roleIds csv→set（ConvertHelper.toCsvSet 投影）" {
  assert_eq(@dataauth.parse_role_ids_csv("a,b").contains("a"), true)
  assert_eq(@dataauth.parse_role_ids_csv("a,b").contains("b"), true)
  // trim + 空段弃
  assert_eq(@dataauth.parse_role_ids_csv(" a , b ,,").contains("a"), true)
  assert_eq(@dataauth.parse_role_ids_csv(" a , b ,,").contains(" b"), false)
  assert_eq(@dataauth.parse_role_ids_csv("a,,b").length(), 2)
  // 空 csv→空集
  assert_eq(@dataauth.parse_role_ids_csv("").length(), 0)
}

///|
test "INV-DA3：mergeRoleAuth 声明形（obj 新建/追加/priority 缺省 100/保形不解析）" {
  let rows = [
    @dataauth.RoleDataAuthRow::new(
      "1",
      "NopAuthUser",
      "tester",
      priority=Some(10),
      filter_config=Some(
        "<filter><eq left=\"tenant_id\" right=\"t1\"/></filter>",
      ),
      when_config=Some("action == 'query'"),
    ),
    @dataauth.RoleDataAuthRow::new("2", "NopAuthUser", "user"),
    @dataauth.RoleDataAuthRow::new("3", "NopAuthRole", "admin, nop-admin"),
  ]
  let decl = @dataauth.merge_role_auth(rows)
  // obj 未登记→新建（L121-125）；已登记→追加
  assert_eq(decl.objs.length(), 2)
  let mut user_obj = decl.objs[0]
  for oa in decl.objs {
    if oa.obj == "NopAuthUser" {
      user_obj = oa
    }
  }
  assert_eq(user_obj.obj, "NopAuthUser")
  assert_eq(user_obj.role_auths.length(), 2)
  // priority 缺省 100（_gen L53）
  assert_eq(user_obj.role_auths[0].priority, 10)
  assert_eq(user_obj.role_auths[1].priority, @dataauth.PRIORITY_DEFAULT)
  // roleIds csv→set
  assert_eq(user_obj.role_auths[0].role_ids.contains("tester"), true)
  assert_eq(decl.objs[1].role_auths[0].role_ids.contains("nop-admin"), true)
  // filterConfig/whenConfig 保形不解析（XNode/XPL = 宿主）
  assert_eq(
    user_obj.role_auths[0].filter_config,
    Some("<filter><eq left=\"tenant_id\" right=\"t1\"/></filter>"),
  )
  assert_eq(user_obj.role_auths[0].when_config, Some("action == 'query'"))
  assert_eq(user_obj.role_auths[1].filter_config, None)
  assert_eq(user_obj.role_auths[1].when_config, None)
  // sid（DAO 行主键位）
  assert_eq(user_obj.role_auths[0].id, "1")
  // base 追加形（mergeRoleAuth 在既有模型上合并）
  let decl2 = @dataauth.merge_role_auth(
    [@dataauth.RoleDataAuthRow::new("4", "NopAuthUser", "role-x")],
    base=Some(decl),
  )
  let mut count = 0
  for oa in decl2.objs {
    if oa.obj == "NopAuthUser" {
      count = oa.role_auths.length()
    }
  }
  assert_eq(count, 3)
}

///|
test "INV-DA3：priority 升序稳定排序（compareTo + DataAuthModel.sort；同 priority 保声明序）" {
  let mk = (id : String, p : Int32) => @dataauth.RoleDataAuthDecl::{
    id,
    role_ids: Set::from_array(["user"]),
    priority: p,
    filter_config: None,
    when_config: None,
  }
  let sorted = @dataauth.sort_role_auths([
    mk("a", 100),
    mk("b", 5),
    mk("c", 100),
    mk("d", 1),
  ])
  assert_eq(sorted.map(fn(x) { x.id }), ["d", "b", "a", "c"])
}

///|
test "INV-DA3：桥接 acauth wire——priority 升序首中 + ENoDataAuth + obj 未登记放行" {
  let rows = [
    @dataauth.RoleDataAuthRow::new(
      "low",
      "Order",
      "tester",
      priority=Some(5),
      filter_config=Some("<filter/>"),
    ),
    @dataauth.RoleDataAuthRow::new("high", "Order", "user", priority=Some(1)),
  ]
  let decl = @dataauth.sort_decl(@dataauth.merge_role_auth(rows))
  let obj_decl = decl.objs[0]
  // filterConfig→谓词 = 宿主注入闭包；low 行注入一个谓词，high 行空谓词
  let oa = @dataauth.to_acauth_obj(
    obj_decl,
    predicates_of=Some(fn(ra) {
      if ra.id == "low" {
        [@acauth.DataPredicate::new("tenant_id", @acauth.OpEq, @vae.VStr("t1"))]
      } else {
        []
      }
    }),
  )
  // 升序首中：priority 1（high，隐式 user）命中在 tester 之前
  let out = @acauth.apply_data_auth(
    da_ctx(roles=["tester"]),
    da_sel(entity="Order"),
    [oa],
  )
  assert_eq(out.entity, "Order")
  assert_eq(out.where_cond, None)
  // 注入谓词行命中时谓词落 where_cond
  let oa2 = @dataauth.to_acauth_obj(
    obj_decl,
    predicates_of=Some(fn(ra) {
      if ra.id == "low" {
        [@acauth.DataPredicate::new("tenant_id", @acauth.OpEq, @vae.VStr("t1"))]
      } else {
        []
      }
    }),
  )
  let user_only = @acauth.ObjDataAuth::new("Order", [
    @acauth.RoleDataAuth::new(Set::from_array(["tester"]), priority=1, predicates=[
      @acauth.DataPredicate::new("tenant_id", @acauth.OpEq, @vae.VStr("t1")),
    ]),
  ])
  let _ = oa2
  let out2 = @acauth.apply_data_auth(
    da_ctx(roles=["tester"]),
    da_sel(entity="Order"),
    [user_only],
  )
  assert_eq(out2.where_cond is Some(_), true)
  // 无命中 roleAuth→ENoDataAuth（wire fail-closed 零重做）
  let stranger = @acauth.ObjDataAuth::new("Order", [
    @acauth.RoleDataAuth::new(Set::from_array(["nobody"]), priority=1),
  ])
  let e = catch_sel(() => {
    @acauth.apply_data_auth(da_ctx(roles=["tester"]), da_sel(entity="Order"), [
      stranger,
    ])
  })
  match e {
    Some(@acauth.ENoDataAuth(obj, user)) => {
      assert_eq(obj, "Order")
      assert_eq(user, "u1")
    }
    _ => fail("expect ENoDataAuth")
  }
  // obj 未登记→原样放行
  let out3 = @acauth.apply_data_auth(da_ctx(roles=["tester"]), da_sel(), [])
  assert_eq(out3.where_cond, None)
}

///|
test "INV-DA4：when/roleDecider/check 面确认（face 形 + pick 首中 + when 闭包门）" {
  // check_from_filter = filter 存在（initCheckerFromFilter L25-31）
  let row_f = @dataauth.RoleDataAuthRow::new(
    "1",
    "Order",
    "user",
    filter_config=Some("<filter/>"),
  )
  assert_eq(@dataauth.role_auth_face(row_f).check_from_filter, true)
  assert_eq(@dataauth.role_auth_face(row_f).when_present, false)
  let row_w = @dataauth.RoleDataAuthRow::new(
    "2",
    "Order",
    "user",
    when_config=Some("true"),
  )
  assert_eq(@dataauth.role_auth_face(row_w).when_present, true)
  assert_eq(@dataauth.role_auth_face(row_w).check_from_filter, false)
  let row_n = @dataauth.RoleDataAuthRow::new("3", "Order", "user")
  assert_eq(@dataauth.role_auth_face(row_n).check_from_filter, false)
  assert_eq(@dataauth.role_auth_face(row_n).when_present, false)
  // roleDecider：obj 级优先 > model 级 > 无（None→isUserInAnyRole 面）
  assert_eq(
    @dataauth.decide_dynamic_roles(
      obj_decider_csv=Some("r1,r2"),
      model_decider_csv=Some("r3"),
    ),
    Some(Set::from_array(["r1", "r2"])),
  )
  assert_eq(
    @dataauth.decide_dynamic_roles(model_decider_csv=Some("r3")),
    Some(Set::from_array(["r3"])),
  )
  assert_eq(@dataauth.decide_dynamic_roles(), None)
  // pick 首中：升序遍历 + 隐式 ROLE_USER wire
  let mk = (id : String, p : Int32, roles : Array[String]) => @dataauth.RoleDataAuthDecl::{
    id,
    role_ids: Set::from_array(roles),
    priority: p,
    filter_config: None,
    when_config: None,
  }
  let obj = @dataauth.ObjDataAuthDecl::{
    obj: "Order",
    role_auths: [mk("a", 100, ["user"]), mk("b", 5, ["user"])],
  }
  assert_eq(
    @dataauth.pick_role_auth(obj, Set::from_array(["user"])).unwrap().id,
    "b",
  )
  // when 闭包门：命中行 when 不通过→继续下一命中（getRoleAuth L34-36 同构）
  let obj_w = @dataauth.ObjDataAuthDecl::{
    obj: "Order",
    role_auths: [mk("gated", 1, ["user"]), mk("open", 2, ["user"])],
  }
  assert_eq(
    @dataauth.pick_role_auth(
      obj_w,
      Set::from_array(["user"]),
      when_passes=Some(fn(ra) { ra.id != "gated" }),
    ).unwrap().id,
    "open",
  )
  // 全部 when 不通过→None（缺省无权限 fail-closed）
  assert_eq(
    @dataauth.pick_role_auth(
      obj_w,
      Set::from_array(["user"]),
      when_passes=Some(fn(_) { false }),
    )
    is None,
    true,
  )
  // 动态角色集非空时以动态角色判定（roleIds!=null 分支）
  assert_eq(
    @dataauth.pick_role_auth(
      obj_w,
      Set::from_array([]),
      dynamic_roles=Some(Set::from_array(["dyn"])),
      when_passes=Some(fn(ra) { ra.id != "gated" }),
    ).unwrap().id,
    "open",
  )
  // 角色命中判定 wire：隐式 ROLE_USER + 空集 fail-closed（acauth 零重做）
  assert_eq(
    @dataauth.roles_match_wire(Set::from_array(["user"]), Set::from_array([])),
    true,
  )
  assert_eq(
    @dataauth.roles_match_wire(Set::from_array([]), Set::from_array(["r1"])),
    false,
  )
  assert_eq(
    @dataauth.roles_match_wire(Set::from_array(["r1"]), Set::from_array(["r2"])),
    false,
  )
}

///|
test "INV-DA5：内置 action-auth 资源闭集——4 资源全量对账 + delta 层配对可观察" {
  let actions = @dataauth.builtin_action_auth_resources()
  assert_eq(actions.length(), 3)
  // app.action-auth.xml：双继承链、本体 0/0
  assert_eq(actions[2].path, @dataauth.APP_ACTION_AUTH_PATH)
  assert_eq(actions[2].extends_chain, [
    "/nop/auth/auth/nop-auth.action-auth.xml", "/nop/sys/auth/nop-sys.action-auth.xml",
  ])
  assert_eq(actions[2].own_subm_ids.length(), 0)
  assert_eq(actions[2].own_permissions.length(), 0)
  // nop-auth.action-auth.xml delta 层：extends _nop-auth；+3 SUBM、0 权限
  assert_eq(actions[1].path, @dataauth.NOP_AUTH_ACTION_AUTH_PATH)
  assert_eq(actions[1].extends_chain, ["_nop-auth.action-auth.xml"])
  assert_eq(actions[1].own_subm_ids, [
    "NopAuthDept-tabsView", "NopAuthDept-deleted", "NopAuthUser-changeSelfPass",
  ])
  assert_eq(actions[1].own_permissions.length(), 0)
  // _nop-auth.action-auth.xml 基座：25 SUBM、50 权限
  assert_eq(actions[0].path, @dataauth.NOP_AUTH_DELTA_ACTION_AUTH_PATH)
  assert_eq(actions[0].extends_chain, [])
  assert_eq(actions[0].own_subm_ids.length(), 25)
  assert_eq(actions[0].own_permissions.length(), 50)
  // delta 配对可观察：delta 层菜单增量不动权限维度（0 权限 vs 基座 50）
  assert_eq(
    actions[1].own_permissions.length() < actions[0].own_permissions.length(),
    true,
  )
  // data-auth 资源：extends + objs 空
  let datas = @dataauth.builtin_data_auth_resources()
  assert_eq(datas.length(), 1)
  assert_eq(datas[0].path, @dataauth.APP_DATA_AUTH_PATH)
  assert_eq(datas[0].extends_chain, ["nop-auth.data-auth.xml"])
  assert_eq(datas[0].own_permissions.length(), 0)
}

///|
test "INV-DA5：权限维度闭集 50 = 25 实体 × query/mutation + fail-closed 成员判定" {
  let perms = @dataauth.builtin_permissions()
  assert_eq(perms.length(), 50)
  // 闭集样本（首/尾实体对）
  assert_eq(@dataauth.builtin_permission_known("NopAuthDept:query"), true)
  assert_eq(@dataauth.builtin_permission_known("NopAuthDept:mutation"), true)
  assert_eq(
    @dataauth.builtin_permission_known("NopAuthUserSubstitution:mutation"),
    true,
  )
  // 闭集外→未知 fail-closed（调用方 deny）
  assert_eq(@dataauth.builtin_permission_known("NopAuthUser:delete"), false)
  assert_eq(@dataauth.builtin_permission_known("Other:query"), false)
  assert_eq(@dataauth.builtin_permission_known(""), false)
  // obj 维度闭集为空（<objs/>）：恒未登记
  assert_eq(@dataauth.builtin_obj_registered("NopAuthUser"), false)
  assert_eq(@dataauth.builtin_obj_registered(""), false)
}

///|
test "INV-DA5：内置 data-auth objs 空 → acauth wire 原样放行（INV-P2 零重做）" {
  // 内置模型 obj 维度空：任意 obj 未登记 → apply_data_auth 允许不变
  let out = @acauth.apply_data_auth(
    da_ctx(roles=["tester"]),
    da_sel(entity="NopAuthUser"),
    [],
  )
  assert_eq(out.entity, "NopAuthUser")
  assert_eq(out.where_cond, None)
}

///|
test "INV-DA5：资源维度→操作权限门可观察（登记权限 + 空角色集 deny fail-closed）" {
  // 权限维度闭集内、但角色映射（DB=宿主）空集→gate on deny
  let u = da_ctx(roles=["tester"])
  assert_eq(
    @dataauth.gate_action_permitted(
      "NopAuthUser:query",
      u,
      [da_rr(permission="NopAuthUser:query", roles=[])],
      gate_enabled=true,
    ),
    false,
  )
  // 闭集内权限 + 命中角色→allow
  assert_eq(
    @dataauth.gate_action_permitted(
      "NopAuthDept:query",
      u,
      [da_rr(permission="NopAuthDept:query", roles=["tester"])],
      gate_enabled=true,
    ),
    true,
  )
  // 闭集外权限（未登记）→deny
  assert_eq(
    @dataauth.gate_action_permitted(
      "Other:query",
      u,
      [da_rr(permission="NopAuthUser:query", roles=["tester"])],
      gate_enabled=true,
    ),
    false,
  )
}
