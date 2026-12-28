/// acauth 测试矩阵：操作判定（∩ 语义/隐式 ROLE_USER/admin-skip/空集与未登记 deny，
/// INV-P1）、数据权限投影（优先级排序首中/无 roleAuth deny/obj 缺 allow/
/// Cond 形态与既有 where_cond AND 叠加，INV-P2）、ServiceContext 提取路径
/// （INV-P3）与错误路径。

///|
fn sc_new(
  user~ : String = "u1",
  tenant~ : String = "t1",
  roles~ : Array[@vae.Value] = [],
) -> @biz.ServiceContext {
  let sc = @biz.ServiceContext::new(user~, tenant~)
  if roles.length() > 0 {
    sc.attrs["roles"] = @vae.VList(roles)
  }
  sc
}

///|
fn catch_auth(f : () -> @eql.Select raise AuthError) -> AuthError? {
  let captured : Array[AuthError] = []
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
fn sel(entity~ : String = "Order") -> @eql.Select {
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
fn q(
  pred~ : String = "tenant_id",
  op~ : AuthOp = OpEq,
  val~ : @vae.Value = @vae.VStr("t1"),
) -> Array[DataPredicate] {
  [DataPredicate::new(pred, op, val)]
}

///|
test "操作判定：required 含隐式 ROLE_USER→allow（containsRole 同构）" {
  let u = UserCtx::new("u1", "t1")
  let rrs = [ResourceRoles::new("Order.view", Set::from_array(["user"]))]
  assert_eq(is_action_permitted("Order.view", u, rrs), true)
}

///|
test "操作判定：required ∩ 用户角色 ≠ ∅→allow" {
  let u = UserCtx::new("u1", "t1", roles=Set::from_array(["r1", "r2"]))
  let rrs = [ResourceRoles::new("Order.audit", Set::from_array(["r2", "r9"]))]
  assert_eq(is_action_permitted("Order.audit", u, rrs), true)
}

///|
test "操作判定：交集为空→deny" {
  let u = UserCtx::new("u1", "t1", roles=Set::from_array(["rx"]))
  let rrs = [ResourceRoles::new("Order.audit", Set::from_array(["r2"]))]
  assert_eq(is_action_permitted("Order.audit", u, rrs), false)
}

///|
test "操作判定：资源未登记→deny；登记但空集→deny（SiteCacheData 空集同构）" {
  let u = UserCtx::new("u1", "t1", roles=Set::from_array(["r1"]))
  assert_eq(is_action_permitted("Nope.x", u, []), false)
  let rrs = [ResourceRoles::new("Nope.x", Set::from_array([]))]
  assert_eq(is_action_permitted("Nope.x", u, rrs), false)
}

///|
test "操作判定：admin-skip 开关——admin|nop-admin 直放行，普通角色不受开关影响" {
  let admin = UserCtx::new("a1", "t1", roles=Set::from_array([ROLE_ADMIN]))
  let nop_admin = UserCtx::new("n1", "t1", roles=Set::from_array(["nop-admin"]))
  let user = UserCtx::new("u1", "t1", roles=Set::from_array(["r1"]))
  let rrs = [ResourceRoles::new("Any.x", Set::from_array(["other"]))]
  assert_eq(is_action_permitted("Any.x", admin, rrs, admin_skip=true), true)
  assert_eq(is_action_permitted("Any.x", nop_admin, rrs, admin_skip=true), true)
  assert_eq(is_action_permitted("Any.x", user, rrs, admin_skip=true), false)
  // 开关关闭：admin 仍需走集合判定
  assert_eq(is_action_permitted("Any.x", admin, rrs, admin_skip=false), false)
}

///|
test "操作判定 ServiceContext 入口：extract_user_ctx 真实消费（INV-P3）" {
  let sc = sc_new(user="alice", tenant="acme", roles=[@vae.VStr("r1")])
  let rrs = [ResourceRoles::new("Order.view", Set::from_array(["r1"]))]
  assert_eq(is_action_permitted_sc("Order.view", sc, rrs), true)
  assert_eq(is_action_permitted_sc("Order.view", sc, []), false)
}

///|
test "提取：user/tenant 直取 + attrs roles VStr/VList 读取 + 隐含 ROLE_USER（INV-P3）" {
  let u = extract_user_ctx(
    sc_new(user="bob", tenant="t9", roles=[@vae.VStr("r1"), @vae.VStr("r2")]),
  )
  assert_eq(u.user_id, "bob")
  assert_eq(u.tenant_id, "t9")
  assert_eq(u.roles.contains(ROLE_USER), true)
  assert_eq(u.roles.contains("r1") && u.roles.contains("r2"), true)
  let sc2 = @biz.ServiceContext::new(user="c", tenant="t")
  sc2.attrs["roles"] = @vae.VStr("solo")
  let u2 = extract_user_ctx(sc2)
  assert_eq(u2.roles.contains("solo"), true)
  // 未知形态忽略
  let sc3 = @biz.ServiceContext::new(user="d", tenant="t")
  sc3.attrs["roles"] = @vae.VInt(3)
  assert_eq(extract_user_ctx(sc3).roles, Set::from_array([ROLE_USER]))
}

///|
test "数据权限：obj 未登记→原样放行（上游 objAuth==null→allow，INV-P2）" {
  let u = UserCtx::new("u1", "t1")
  let query = sel()
  let out = apply_data_auth(u, query, [])
  assert_eq(out.where_cond, None)
  assert_eq(out, query)
}

///|
test "数据权限：无命中 roleAuth→ENoDataAuth（上游 ERR_AUTH_NO_DATA_AUTH）" {
  let u = UserCtx::new("u1", "t1", roles=Set::from_array(["rx"]))
  let auths = [
    ObjDataAuth::new("Order", [
      RoleDataAuth::new(Set::from_array(["r1"]), predicates=q()),
    ]),
  ]
  let err = catch_auth(fn() raise AuthError { apply_data_auth(u, sel(), auths) })
  assert_eq(err, Some(ENoDataAuth("Order", "u1")))
}

///|
test "数据权限：priority 升序首中（compareTo 语义）——高优先级(小值)谓词胜出" {
  let u = UserCtx::new("u1", "t1", roles=Set::from_array(["r1", "r2"]))
  let auths = [
    ObjDataAuth::new("Order", [
      RoleDataAuth::new(
        Set::from_array(["r2"]),
        priority=10,
        predicates=q(val=@vae.VStr("low")),
      ),
      RoleDataAuth::new(
        Set::from_array(["r1"]),
        priority=1,
        predicates=q(val=@vae.VStr("high")),
      ),
    ]),
  ]
  let out = apply_data_auth(u, sel(), auths)
  assert_eq(
    out.where_cond,
    Some(
      predicate_cond(DataPredicate::new("tenant_id", OpEq, @vae.VStr("high"))),
    ),
  )
}

///|
test "数据权限：谓词 AND 合成 + 与既有 where_cond 叠加（FILTER_OP_AND 语义）" {
  let u = UserCtx::new("u1", "t1", roles=Set::from_array([ROLE_USER]))
  let preds = [
    DataPredicate::new("tenant_id", OpEq, @vae.VStr("t1")),
    DataPredicate::new("amount", OpLe, @vae.VInt(100)),
  ]
  let auths = [
    ObjDataAuth::new("Order", [
      RoleDataAuth::new(Set::from_array(["user"]), predicates=preds),
    ]),
  ]
  let out = apply_data_auth(u, sel(), auths)
  let expected = @eql.And(
    @eql.Compare(@eql.Col("tenant_id"), @eql.CmpEq, @eql.Lit(@vae.VStr("t1"))),
    @eql.Compare(@eql.Col("amount"), @eql.CmpLe, @eql.Lit(@vae.VInt(100))),
  )
  assert_eq(out.where_cond, Some(expected))
  // 叠加：既有 where_cond 保留在左侧
  let base = {
    ..sel(),
    where_cond: Some(
      @eql.Compare(@eql.Col("status"), @eql.CmpEq, @eql.Lit(@vae.VStr("open"))),
    ),
  }
  let out2 = apply_data_auth(u, base, auths)
  match out2.where_cond {
    Some(@eql.And(existing, _)) =>
      assert_eq(
        existing,
        @eql.Compare(
          @eql.Col("status"),
          @eql.CmpEq,
          @eql.Lit(@vae.VStr("open")),
        ),
      )
    other =>
      assert_eq(
        other,
        Some(
          @eql.Compare(
            @eql.Col("status"),
            @eql.CmpEq,
            @eql.Lit(@vae.VStr("open")),
          ),
        ),
      )
  }
}

///|
test "数据权限：谓词全空 roleAuth 命中→原样返回（generateFilter 无子→null 同构）" {
  let u = UserCtx::new("u1", "t1")
  let auths = [
    ObjDataAuth::new("Order", [RoleDataAuth::new(Set::from_array(["user"]))]),
  ]
  let query = sel()
  assert_eq(apply_data_auth(u, query, auths), query)
}

///|
test "数据权限 ServiceContext 入口：提取后投影 + 错误沿 AuthError 上行（INV-P3）" {
  let sc = sc_new(user="u9", roles=[@vae.VStr("r1")])
  let auths = [
    ObjDataAuth::new("Order", [
      RoleDataAuth::new(Set::from_array(["r1"]), predicates=q()),
    ]),
  ]
  let out = apply_data_auth_sc(sc, sel(), auths)
  assert_eq(
    out.where_cond,
    Some(predicate_cond(DataPredicate::new("tenant_id", OpEq, @vae.VStr("t1")))),
  )
  let sc2 = sc_new(user="u0", roles=[@vae.VStr("none")])
  assert_eq(
    catch_auth(fn() raise AuthError { apply_data_auth_sc(sc2, sel(), auths) }),
    Some(ENoDataAuth("Order", "u0")),
  )
}

///|
test "AuthError 兜底变体可用（EUnknown）" {
  let err = catch_auth(fn() raise AuthError { raise_unknown("boom") })
  assert_eq(err, Some(EUnknown("boom")))
}
