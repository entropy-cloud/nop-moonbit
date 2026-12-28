/// nop-auth/acauth：操作权限判定 + 数据权限投影 + 用户/角色最小模型
/// （WI10 nop-data-service，裁决②③④⑥）。
///
/// 上游探锚（path@commit 钉定：nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2）：
/// - `nop-auth/nop-auth-service/src/main/java/io/nop/auth/service/auth/
///   DefaultActionAuthChecker.java` L35-42（admin-skip 开关后委托）。
/// - `.../sitemap/SiteMapProviderImpl.java` `containsRole` L274-287（隐式 ROLE_USER
///   + ∩ 判定）；`.../sitemap/SiteCacheData.java` `isPermitted` L79（permission→roles
///   集合，空集→false）。
/// - `.../auth/DefaultDataAuthChecker.java` `isPermitted` L177-193（objAuth 缺→allow）
///   /`getFilter` L196-208（roleAuth 缺→ERR_AUTH_NO_DATA_AUTH）。
/// - `nop-service-framework/nop-biz-auth-core/.../model/RoleDataAuthModel.java`
///   `compareTo` L24（priority 升序）/`generateFilter` L50（FILTER_OP_AND 合成）；
///   `ObjDataAuthModel.java` `getRoleAuth` L29-39（升序首中 + ROLE_USER 隐含）。
/// - `io/nop/api/core/auth/IUserContext.java`（userId/tenantId/getRoles 面，非 IUserModel）。
///
/// INV-P1：操作权限判定 = required roles 含隐式 ROLE_USER→allow，否则 ∩ 用户角色
///   ≠∅→allow；资源未登记/空集→deny；admin-skip=true 且用户含 admin|nop-admin→allow
///   （上游配置开关投影为显式参数，偏离登记）。
/// INV-P2：数据权限判定序 = objAuth 缺→原样放行（allow unchanged）；roleAuth 按
///   priority 升序首中（ROLE_USER 隐含）；无命中 roleAuth→`ENoDataAuth`；谓词经
///   `Cond::And` 合成并与既有 `where_cond` 叠加（上游 XNode filter 树→nop-eql Cond
///   注入投影，裁决③；ORM 执行=ISS-0009 不触碰）。
/// INV-P3：`extract_user_ctx` 从 nop-biz `ServiceContext` 提取 `UserCtx`
///   （user_id/tenant_id 直取，roles 取 attrs "roles" 键——VStr 单值或 VList 多值，
///   未知形态忽略），aauth/dataauth 入口经此真实消费 ServiceContext（裁决⑥）。

///|
/// 角色/权限常量（上游 AuthCoreConstants.ROLE_USER="user" L17；
/// NopAuthConstants.ROLE_ADMIN="admin"/ROLE_NOP_ADMIN="nop-admin" L18/L20）。
pub const ROLE_USER : String = "user"

///|
pub const ROLE_ADMIN : String = "admin"

///|
pub const ROLE_NOP_ADMIN : String = "nop-admin"

///|
/// 用户上下文最小 struct（INV-P3/裁决④：上游 IUserContext 判定输入面投影，
/// 非 IUserModel DAO 实体；_gen DSL 载体不移植）。
pub(all) struct UserCtx {
  user_id : String
  tenant_id : String
  roles : Set[String]
}

///|
/// UserCtx 构造（显式三字段）。
pub fn UserCtx::new(
  user_id : String,
  tenant_id : String,
  roles~ : Set[String] = Set::from_array([]),
) -> UserCtx {
  { user_id, tenant_id, roles, }
}

///|
/// 从 nop-biz ServiceContext 提取 UserCtx（INV-P3）：user_id/tenant_id 直取；
/// roles 从 attrs "roles" 键读取（VStr 单值 / VList 多值），并隐含 ROLE_USER。
pub fn extract_user_ctx(sc : @biz.ServiceContext) -> UserCtx {
  let roles : Set[String] = Set::from_array([])
  roles.insert(ROLE_USER)
  match sc.attrs.get("roles") {
    Some(@vae.VStr(r)) => roles.insert(r)
    Some(@vae.VList(items)) =>
      for it in items {
        match it {
          @vae.VStr(r) => roles.insert(r)
          _ => ()
        }
      }
    _ => ()
  }
  { user_id: sc.user, tenant_id: sc.tenant, roles, }
}

///|
/// 资源→角色集合登记项（上游 SiteCacheData permissionToRoles 集合面投影；
/// SiteMap DAO/装载=宿主，此处仅承载纯判定输入）。
pub(all) struct ResourceRoles {
  permission : String
  role_ids : Set[String]
}

///|
pub fn ResourceRoles::new(
  permission : String,
  role_ids : Set[String],
) -> ResourceRoles {
  { permission, role_ids, }
}

///|
/// AuthError：错误面（上游 NopException 错误码 → suberror 变体）。
#derive(Eq, Debug)
pub suberror AuthError {
  /// 上游 ERR_AUTH_NO_DATA_AUTH（biz_obj, user）——objAuth 有登记但角色无命中
  ENoDataAuth(String, String)
  /// 兜底
  EUnknown(String)
}

///|
/// 角色命中判定（上游 containsRole/getRoleAuth 隐含 ROLE_USER 同构）：
/// required 含 ROLE_USER→true；否则与用户角色集任一交集→true。
fn roles_match(required : Set[String], user_roles : Set[String]) -> Bool {
  if required.contains(ROLE_USER) {
    return true
  }
  for r in user_roles {
    if required.contains(r) {
      return true
    }
  }
  false
}

///|
/// 操作权限判定（INV-P1，上游 DefaultActionAuthChecker L35-42 +
/// SiteMapProviderImpl.containsRole L274-287 + SiteCacheData.isPermitted L79 同构）：
/// admin_skip=true 且用户含 ROLE_ADMIN/ROLE_NOP_ADMIN→allow；资源未登记或空集→deny；
/// 隐式 ROLE_USER + ∩ 非空→allow。
pub fn is_action_permitted(
  permission : String,
  user_ctx : UserCtx,
  resources_roles : Array[ResourceRoles],
  admin_skip~ : Bool = false,
) -> Bool {
  if admin_skip &&
    (
      user_ctx.roles.contains(ROLE_ADMIN) ||
      user_ctx.roles.contains(ROLE_NOP_ADMIN)
    ) {
    return true
  }
  for rr in resources_roles {
    if rr.permission == permission {
      if rr.role_ids.is_empty() {
        return false
      }
      return roles_match(rr.role_ids, user_ctx.roles)
    }
  }
  false
}

///|
/// 操作权限判定入口（ServiceContext 形态，INV-P3：内部提取 UserCtx 后委托）。
pub fn is_action_permitted_sc(
  permission : String,
  sc : @biz.ServiceContext,
  resources_roles : Array[ResourceRoles],
  admin_skip~ : Bool = false,
) -> Bool {
  is_action_permitted(
    permission,
    extract_user_ctx(sc),
    resources_roles,
    admin_skip~,
  )
}

///|
/// 数据谓词操作符（最小面，投影到 nop-eql CmpOp）。
pub(all) enum AuthOp {
  OpEq
  OpNe
  OpLt
  OpLe
  OpGt
  OpGe
}

///|
fn to_cmp(op : AuthOp) -> @eql.CmpOp {
  match op {
    OpEq => @eql.CmpEq
    OpNe => @eql.CmpNe
    OpLt => @eql.CmpLt
    OpLe => @eql.CmpLe
    OpGt => @eql.CmpGt
    OpGe => @eql.CmpGe
  }
}

///|
/// 最小谓词面契约（field, op, value → Cond，裁决③）。
pub(all) struct DataPredicate {
  field : String
  op : AuthOp
  value : @vae.Value
}

///|
pub fn DataPredicate::new(
  field : String,
  op : AuthOp,
  value : @vae.Value,
) -> DataPredicate {
  { field, op, value, }
}

///|
fn predicate_cond(p : DataPredicate) -> @eql.Cond {
  @eql.Compare(@eql.Col(p.field), to_cmp(p.op), @eql.Lit(p.value))
}

///|
/// 角色数据权限模型（上游 RoleDataAuthModel 判定面投影：role_ids/priority/谓词；
/// filter-bean 树/when 表达式/check 面=注入投影或宿主，裁决③④）。
pub(all) struct RoleDataAuth {
  role_ids : Set[String]
  priority : Int32
  predicates : Array[DataPredicate]
}

///|
pub fn RoleDataAuth::new(
  role_ids : Set[String],
  priority~ : Int32 = 0,
  predicates~ : Array[DataPredicate] = [],
) -> RoleDataAuth {
  { role_ids, priority, predicates, }
}

///|
/// 业务对象数据权限登记（上游 ObjDataAuthModel 面：obj + 角色 auths）。
pub(all) struct ObjDataAuth {
  obj : String
  role_auths : Array[RoleDataAuth]
}

///|
pub fn ObjDataAuth::new(
  obj : String,
  role_auths : Array[RoleDataAuth],
) -> ObjDataAuth {
  { obj, role_auths, }
}

///|
/// 升序稳定排序（上游 DataAuthModel.sort L32-36 → ObjDataAuthModel.sort L26
/// → RoleDataAuthModel.compareTo L24：Integer.compare(priority) 升序）。
fn sort_by_priority(auths : Array[RoleDataAuth]) -> Array[RoleDataAuth] {
  let sorted = auths.copy()
  sorted.sort_by(fn(a, b) { a.priority.compare(b.priority) })
  sorted
}

///|
/// 首个角色命中的 roleAuth（上游 ObjDataAuthModel.getRoleAuth L29-39 同构：
/// 升序遍历、首个命中即取、ROLE_USER 隐含）。
fn pick_role_auth(
  role_auths : Array[RoleDataAuth],
  user_roles : Set[String],
) -> RoleDataAuth? {
  for ra in sort_by_priority(role_auths) {
    if roles_match(ra.role_ids, user_roles) {
      return Some(ra)
    }
  }
  None
}

///|
/// 数据权限投影（INV-P2，裁决③）：
/// - objAuth 未登记→原样放行（allow unchanged，上游 isPermitted objAuth==null→true）。
/// - 无命中 roleAuth→`ENoDataAuth`（上游 getFilter L206 ERR_AUTH_NO_DATA_AUTH）。
/// - 命中→谓词 `Cond::And` 合成；query 已有 `where_cond` 则 AND 叠加（上游
///   mergeFilter/generateFilter FILTER_OP_AND 语义）。
pub fn apply_data_auth(
  user_ctx : UserCtx,
  query : @eql.Select,
  obj_auths : Array[ObjDataAuth],
) -> @eql.Select raise AuthError {
  let mut obj_auth : ObjDataAuth? = None
  for oa in obj_auths {
    if oa.obj == query.entity {
      obj_auth = Some(oa)
      break
    }
  }
  let obj_auth = match obj_auth {
    Some(oa) => oa
    None => return query
  }
  let ra = match pick_role_auth(obj_auth.role_auths, user_ctx.roles) {
    Some(ra) => ra
    None => raise ENoDataAuth(obj_auth.obj, user_ctx.user_id)
  }
  // 谓词 AND 合成（上游 FILTER_OP_AND）
  let mut cond : @eql.Cond? = None
  for p in ra.predicates {
    let c = predicate_cond(p)
    cond = match cond {
      Some(acc) => Some(@eql.And(acc, c))
      None => Some(c)
    }
  }
  match cond {
    Some(c) =>
      match query.where_cond {
        Some(existing) => { ..query, where_cond: Some(@eql.And(existing, c)), }
        None => { ..query, where_cond: Some(c), }
      }
    None => query
  }
}

///|
/// 数据权限投影入口（ServiceContext 形态，INV-P3：内部提取 UserCtx 后委托）。
pub fn apply_data_auth_sc(
  sc : @biz.ServiceContext,
  query : @eql.Select,
  obj_auths : Array[ObjDataAuth],
) -> @eql.Select raise AuthError {
  apply_data_auth(extract_user_ctx(sc), query, obj_auths)
}

///|
/// 测试/调用方显式抛兜底错误的助手（EUnknown 构造面）。
pub fn raise_unknown(msg : String) -> @eql.Select raise AuthError {
  raise EUnknown(msg)
}
