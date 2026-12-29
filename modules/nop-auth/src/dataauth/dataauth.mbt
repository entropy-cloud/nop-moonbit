/// nop-auth/dataauth：操作权限 enable-action-auth 门面 + 数据库驱动权限声明形
/// （mergeRoleAuth）+ 内置 action-auth/data-auth 模型资源对账投影
/// （WI4 nop-service-runtime-compat，封闭裁决①-⑦；DELTA ONLY——acauth 14 块判定核
/// 零重做，本包只投缺省门/声明形/资源对账/动态角色面，wire 复用 acauth）。
///
/// 上游探针（READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @
/// pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，HEAD 祖先已验
/// `git merge-base --is-ancestor`=true；逐文件实名锚定，裁决①）：
/// - 开关门（DELTA①）：`nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/
///   beans/auth-service.beans.xml` L11 与 `nop-service-framework/nop-biz/src/main/
///   resources/_vfs/nop/biz/beans/biz-defaults.beans.xml` L13——
///   `<property name="enableActionAuth" value="@cfg:nop.auth.enable-action-auth|false"/>`
///   （缺省 false、配置显式覆盖）；`.../sitemap/SiteMapProviderImpl.java` L225-253
///   （gate on→applyAuthFilter 权限过滤（admin skip 除外）；gate off→跳过过滤，但匿名
///   （userId 空且 roleIds 空）仍按空角色集过滤——路由/组件名不借匿名泄露）+
///   `containsRole` L277-289（authRoles null/空→false fail-closed；隐式 ROLE_USER；
///   否则 ∩）；`.../NopAuthConfigs.java` L65-77（data-auth-config-path 缺省
///   PATH_MAIN_DATA_AUTH / use-data-auth-table 缺省 false / skip-check-for-admin
///   缺省 false）；GraphQLEngine.java L169/391（gate true + 无 checker→fail）。
/// - 数据库驱动权限声明形（DELTA②）：`.../auth/DefaultDataAuthChecker.java`
///   `loadDataAuthModel` L92-104（VFS data-auth.xml 装载 + `CFG_AUTH_USE_DATA_AUTH_TABLE`
///   时 mergeRoleAuth）+ `mergeRoleAuth` L117-137（`ConvertHelper.toCsvSet(roleIds)`
///   csv→set、priority 直传、filterConfig XNode 文本解析=宿主、`buildWhen` whenConfig
///   空→null）；真实 DB 执行 = 宿主边界声明行（裁决④，不重造 DB）。
/// - when/roleDecider/check 面确认（DELTA④）：`nop-service-framework/nop-biz-auth-core/
///   src/main/java/io/nop/auth/core/model/DataAuthModel.java` L21-45（`initCheckerFromFilter`
///   check==null && filter!=null→FilterChecker；`sort` per-obj；`decideDynamicRoles`
///   obj 级 roleDecider 优先→model 级→null）；`ObjDataAuthModel.java` L25-49
///   （`getRoleAuth` 升序遍历首中：isUserInRole 命中且（when==null || when.passConditions）
///   才返回；`isUserInRole` L41-49 roleIds 非空时隐式 ROLE_USER + ∩，否则
///   isUserInAnyRole 面）；`RoleDataAuthModel.java` L24 compareTo（priority 升序，
///   缺省 100——`_gen/_RoleDataAuthModel.java` L53）+ `mergeFilter`（FILTER_OP_AND）。
/// - 内置模型资源全量对账（DELTA③，4 资源闭集实测于 pin）：
///   `nop-auth/nop-auth-app/src/main/resources/_vfs/nop/auth/auth/app.action-auth.xml`
///   （x:extends nop-auth+nop-sys，本体 0 资源 0 权限）+ `app.data-auth.xml`
///   （x:extends nop-auth.data-auth.xml，`<objs/>` 空——obj 未登记→acauth wire 放行）
///   + `nop-auth/nop-auth-web/.../auth/nop-auth.action-auth.xml`（x:extends
///   _nop-auth，delta 层：+3 SUBM 菜单资源、0 新权限）+ `_nop-auth.action-auth.xml`
///   （基座：25 SUBM × FNPT query/mutation = 50 权限闭集）。
///
/// INV-DA1（开关门面）：`@cfg:nop.auth.enable-action-auth|false` 缺省 false fail-closed
///   + 显式覆盖 precedence（显式 > 配置 > 缺省，非法字面量 EBadSwitchValue 不猜测，
///   loginsess cfg_switch 先例同形）；gate off→操作权限检查跳过放行，gate on→wire
///   `acauth::is_action_permitted`（admin skip 仅在 gate on 且配置 true 时经 wire 生效）。
/// INV-DA2（SiteMap 过滤门面，L225-253 同构）：gate on→过滤应用（admin skip 命中除外）；
///   gate off→仅匿名（userId 空且 roleIds 空）仍按空角色集过滤——资源名/路由不借匿名泄露。
/// INV-DA3（mergeRoleAuth 声明形）：DB 行（sid/bizObj/roleIds csv/priority/filterConfig/
///   whenConfig）→ roleIds csv→set（逗号分割 trim、空段弃）、priority 缺省 100、
///   filterConfig/whenConfig 保形不解析（XNode/XPL 求值 = 宿主）；obj 未登记则新建
///   （L121-125）；合并后 priority 升序稳定排序（compareTo L24 + DataAuthModel.sort；
///   合同面禁平台 sort，lesson-14 包内插入排序先例）；桥接 `to_acauth_obj` 谓词经注入
///   闭包（filterConfig→Cond 投影 = 宿主闭包，缺省空谓词）落 acauth wire 执行首中。
/// INV-DA4（when/roleDecider/check 面确认）：check_from_filter = filter 存在
///   （initCheckerFromFilter L25-31）；roleDecider obj 级 > model 级 > 无（动态角色
///   None→isUserInAnyRole 面）；`pick_role_auth` 升序首中且（when 缺省 || 注入闭包
///   when_passes 命中）才返回——when 求值 = 宿主闭包，无闭包不猜测；角色命中判定 wire
///   `acauth::is_action_permitted`（隐式 ROLE_USER/空集 fail-closed 零重做）。
/// INV-DA5（内置资源闭集对账）：4 资源名/extends 链/资源维度闭集逐项钉定——
///   权限维度闭集 50（25 实体 × query/mutation）、delta 层配对可观察（nop-auth 层
///   +3 SUBM/+0 权限 vs _nop-auth 基座 25/50）、app 层 0/0 纯继承；成员判定 fail-closed
///   （闭集外权限一律未知→deny）；app.data-auth.xml `<objs/>` 空→obj 未登记→acauth
///   `apply_data_auth` 原样放行（INV-P2 wire 零重做）。

///|
/// 配置键面（NopAuthConfigs L65-77 逐字）。
pub const CFG_ENABLE_ACTION_AUTH : String = "nop.auth.enable-action-auth"

///|
pub const CFG_SKIP_CHECK_FOR_ADMIN : String = "nop.auth.skip-check-for-admin"

///|
pub const CFG_USE_DATA_AUTH_TABLE : String = "nop.auth.use-data-auth-table"

///|
pub const CFG_DATA_AUTH_CONFIG_PATH : String = "nop.auth.data-auth-config-path"

///|
/// 缺省值面（beans `@cfg:nop.auth.enable-action-auth|false` L11/L13 +
/// NopAuthConfigs L67/L69/L76-77 + `_gen/_RoleDataAuthModel.java` L53 priority 缺省）。
pub const ENABLE_ACTION_AUTH_DEFAULT : Bool = false

///|
pub const SKIP_CHECK_FOR_ADMIN_DEFAULT : Bool = false

///|
pub const USE_DATA_AUTH_TABLE_DEFAULT : Bool = false

///|
pub const PRIORITY_DEFAULT : Int32 = 100

///|
/// 错误面（开关字面量非法 fail-closed，不猜测——loginsess EBadSwitchValue 先例同形）。
#derive(Eq, Debug)
pub suberror DataAuthError {
  EBadSwitchValue(String)
}

///|
/// `@cfg:<key>|<default>` 布尔绑定投影（INV-DA1；loginsess cfg_switch 同形）：
/// absent→default；"true"/"false" 字面量逐字；其余字面量 fail-closed。
pub fn gate_switch(
  present : Bool,
  raw : String?,
  default : Bool,
) -> Bool raise DataAuthError {
  if !present {
    return default
  }
  match raw {
    Some("true") => true
    Some("false") => false
    Some(other) => raise EBadSwitchValue(other)
    None => default
  }
}

///|
/// enable-action-auth 门解析（INV-DA1 precedence：显式覆盖 > 配置绑定 > beans 缺省
/// false fail-closed）。显式 Some 直接生效（配置显式覆盖缺省）；配置绑定经
/// `gate_switch` 非法字面量 fail-closed。
pub fn resolve_enable_action_auth(
  explicit~ : Bool? = None,
  cfg_present~ : Bool = false,
  cfg_raw~ : String? = None,
) -> Bool raise DataAuthError {
  match explicit {
    Some(v) => v
    None => gate_switch(cfg_present, cfg_raw, ENABLE_ACTION_AUTH_DEFAULT)
  }
}

///|
/// 操作权限门判定（INV-DA1）：gate off→检查跳过放行（上游 enableActionAuth=false
/// 不做权限过滤）；gate on→wire `acauth::is_action_permitted`（隐式 ROLE_USER/∩/
/// 未登记+空集 fail-closed/admin-skip 零重做；skip_check_for_admin 为
/// `CFG_AUTH_SKIP_CHECK_FOR_ADMIN` 配置位显式投影）。
pub fn gate_action_permitted(
  permission : String,
  user_ctx : @acauth.UserCtx,
  resources_roles : Array[@acauth.ResourceRoles],
  gate_enabled~ : Bool,
  skip_check_for_admin~ : Bool = SKIP_CHECK_FOR_ADMIN_DEFAULT,
) -> Bool {
  if !gate_enabled {
    return true
  }
  @acauth.is_action_permitted(
    permission,
    user_ctx,
    resources_roles,
    admin_skip=skip_check_for_admin,
  )
}

///|
/// SiteMap 菜单过滤门面（INV-DA2，SiteMapProviderImpl L225-253 同构）：返回
/// 「本角色集是否应用 auth 过滤」。gate on→应用，但 admin skip 命中（配置 true 且
/// 含 admin|nop-admin，isSkipForAdmin L244-249）除外；gate off→仅匿名（userId 空
/// 且 roleIds 空）仍按空角色集过滤（注释钉定：路由/组件/显示名是侦察输入）。
pub fn site_filter_applied(
  gate_enabled~ : Bool,
  user_id~ : String,
  role_ids~ : Set[String],
  skip_check_for_admin~ : Bool = SKIP_CHECK_FOR_ADMIN_DEFAULT,
) -> Bool {
  if gate_enabled {
    if skip_check_for_admin &&
      (
        role_ids.contains(@acauth.ROLE_ADMIN) ||
        role_ids.contains(@acauth.ROLE_NOP_ADMIN)
      ) {
      return false
    }
    return true
  }
  user_id.is_empty() && role_ids.is_empty()
}

///|
/// containsRole 面投影（INV-DA2，L277-289 逐分支同构）：authRoles null/空→false
/// fail-closed；隐式 ROLE_USER→true；否则与用户角色 ∩ 非空→true。（判定核 =
/// acauth wire；此处保菜单过滤面独立可观察形。）
pub fn contains_role(
  auth_roles : Set[String]?,
  user_roles : Set[String],
) -> Bool {
  let auth_roles = match auth_roles {
    Some(s) => s
    None => return false
  }
  if auth_roles.is_empty() {
    return false
  }
  if auth_roles.contains(@acauth.ROLE_USER) {
    return true
  }
  for r in user_roles {
    if auth_roles.contains(r) {
      return true
    }
  }
  false
}

///|
/// 数据库驱动权限宿主声明行（INV-DA3，裁决④：`NopAuthRoleDataAuth` DAO 行投影；
/// 真实 DB 查询 = 宿主边界，本 struct 只承载声明形）。
pub(all) struct RoleDataAuthRow {
  sid : String
  biz_obj : String
  role_ids_csv : String
  priority : Int32?
  filter_config : String?
  when_config : String?
}

///|
pub fn RoleDataAuthRow::new(
  sid : String,
  biz_obj : String,
  role_ids_csv : String,
  priority~ : Int32? = None,
  filter_config~ : String? = None,
  when_config~ : String? = None,
) -> RoleDataAuthRow {
  { sid, biz_obj, role_ids_csv, priority, filter_config, when_config, }
}

///|
/// roleIds csv→set（mergeRoleAuth L131 `ConvertHelper.toCsvSet` 投影）：逗号分割、
/// trim、空段弃；空 csv→空集。
pub fn parse_role_ids_csv(csv : String) -> Set[String] {
  fn trim_spaces(s : String) -> String {
    let n = s.char_length()
    let mut i = 0
    let mut j = n
    // ASCII 空格 trim（ConvertHelper.toCsvSet csv 分割面投影；csv 段按空格 trim）
    while i < j {
      match s.get_char(i) {
        Some(' ') => i = i + 1
        _ => break
      }
    }
    while j > i {
      match s.get_char(j - 1) {
        Some(' ') => j = j - 1
        _ => break
      }
    }
    let buf = StringBuilder()
    for k in i..<j {
      match s.get_char(k) {
        Some(c) => buf.write_char(c)
        None => ()
      }
    }
    buf.to_string()
  }
  let out : Set[String] = Set::from_array([])
  for part in csv.split(",") {
    let s = trim_spaces(part.to_owned())
    if !s.is_empty() {
      out.insert(s)
    }
  }
  out
}

///|
/// 合并后的角色数据权限声明项（`RoleDataAuthModel` 判定输入面投影）。
pub(all) struct RoleDataAuthDecl {
  id : String
  role_ids : Set[String]
  priority : Int32
  filter_config : String?
  when_config : String?
}

///|
/// 业务对象数据权限声明（`ObjDataAuthModel` 面）。
pub(all) struct ObjDataAuthDecl {
  obj : String
  role_auths : Array[RoleDataAuthDecl]
}

///|
/// data-auth 声明模型（`DataAuthModel` 面；objs 容器）。
pub(all) struct DataAuthDecl {
  objs : Array[ObjDataAuthDecl]
}

///|
/// mergeRoleAuth 投影（INV-DA3，DefaultDataAuthChecker L117-137 同构）：逐 DB 行——
/// obj 未登记→新建登记（L121-125）；roleIds csv→set、priority 缺省 100
/// （`_gen` L53）、filterConfig/whenConfig 保形不解析（XNode 解析/`buildWhen` XPL
/// 求值 = 宿主）。
pub fn merge_role_auth(
  rows : Array[RoleDataAuthRow],
  base~ : DataAuthDecl? = None,
) -> DataAuthDecl {
  let objs : Array[ObjDataAuthDecl] = match base {
    Some(d) => d.objs
    None => []
  }
  for row in rows {
    let role_ids = parse_role_ids_csv(row.role_ids_csv)
    let decl = RoleDataAuthDecl::{
      id: row.sid,
      role_ids,
      priority: match row.priority {
        Some(p) => p
        None => PRIORITY_DEFAULT
      },
      filter_config: row.filter_config,
      when_config: row.when_config,
    }
    let mut obj_auth : ObjDataAuthDecl? = None
    for oa in objs {
      if oa.obj == row.biz_obj {
        obj_auth = Some(oa)
        break
      }
    }
    match obj_auth {
      Some(oa) => oa.role_auths.push(decl)
      None => objs.push({ obj: row.biz_obj, role_auths: [decl], })
    }
  }
  { objs, }
}

///|
/// priority 升序稳定排序（INV-DA3，`RoleDataAuthModel.compareTo` L24 +
/// `DataAuthModel.sort` L33-36 同构；同 priority 保持声明序——合同面禁平台 sort，
/// 包内插入排序，lesson-14 先例）。
pub fn sort_role_auths(
  role_auths : Array[RoleDataAuthDecl],
) -> Array[RoleDataAuthDecl] {
  let sorted = role_auths.copy()
  for i in 1..<sorted.length() {
    let key = sorted[i]
    let mut j = i - 1
    while j >= 0 && sorted[j].priority > key.priority {
      sorted[j + 1] = sorted[j]
      j = j - 1
    }
    sorted[j + 1] = key
  }
  sorted
}

///|
/// 声明模型整体 sort（DataAuthModel L33-36：per-obj 排序）。
pub fn sort_decl(decl : DataAuthDecl) -> DataAuthDecl {
  {
    objs: decl.objs.map(fn(oa) {
      { ..oa, role_auths: sort_role_auths(oa.role_auths), }
    }),
  }
}

///|
/// 桥接 acauth wire（INV-DA3）：decl 项 → `@acauth.RoleDataAuth`；谓词经注入闭包
/// `predicates_of`（filterConfig XNode→(field,op,value) Cond 投影 = 宿主闭包；None
/// 缺省空谓词——filterConfig 文本本包不解析，INV-DA3）。
pub fn to_acauth_obj(
  obj_decl : ObjDataAuthDecl,
  predicates_of~ : ((RoleDataAuthDecl) -> Array[@acauth.DataPredicate])? = None,
) -> @acauth.ObjDataAuth {
  let auths : Array[@acauth.RoleDataAuth] = []
  for ra in sort_role_auths(obj_decl.role_auths) {
    let preds = match predicates_of {
      Some(f) => f(ra)
      None => []
    }
    auths.push(
      @acauth.RoleDataAuth::new(
        ra.role_ids,
        priority=ra.priority,
        predicates=preds,
      ),
    )
  }
  @acauth.ObjDataAuth::new(obj_decl.obj, auths)
}

///|
/// when/roleDecider/check 面报告（INV-DA4）：check_from_filter = filter 存在且
/// check 未显式设（`initCheckerFromFilter` L25-31 check==null && filter!=null →
/// FilterChecker）；when_present = whenConfig 非空（`buildWhen` 空→null）。
pub(all) struct RoleAuthFace {
  when_present : Bool
  check_from_filter : Bool
}

///|
pub fn role_auth_face(row : RoleDataAuthRow) -> RoleAuthFace {
  {
    when_present: match row.when_config {
      Some(w) => !w.is_empty()
      None => false
    },
    check_from_filter: row.filter_config is Some(_),
  }
}

///|
/// 动态角色面（INV-DA4，`decideDynamicRoles` DataAuthModel L36-45 同构）：
/// obj 级 roleDecider 优先，其次 model 级；两者皆无→None（上游返回 null→
/// `getRoleAuth` 走 `isUserInAnyRole` 面）。返回 Some(csv 集) = decider 输出
/// csv→set（`ConvertHelper.toCsvSet` 投影，求值本身 = 宿主闭包输出）。
pub fn decide_dynamic_roles(
  obj_decider_csv~ : String? = None,
  model_decider_csv~ : String? = None,
) -> Set[String]? {
  match obj_decider_csv {
    Some(c) => Some(parse_role_ids_csv(c))
    None =>
      match model_decider_csv {
        Some(c) => Some(parse_role_ids_csv(c))
        None => None
      }
  }
}

///|
/// 角色命中判定 wire（INV-DA4，`isUserInRole` ObjDataAuthModel L41-49 语义零重做）：
/// 经 `acauth::is_action_permitted` 判定（隐式 ROLE_USER + ∩ + 空集 fail-closed）。
pub fn roles_match_wire(
  auth_role_ids : Set[String],
  user_roles : Set[String],
) -> Bool {
  let u = @acauth.UserCtx::new("face-user", "face-tenant", roles=user_roles)
  @acauth.is_action_permitted("face.role-check", u, [
    @acauth.ResourceRoles::new("face.role-check", auth_role_ids),
  ])
}

///|
/// getRoleAuth 首中面（INV-DA4，`ObjDataAuthModel.getRoleAuth` L29-39 同构）：
/// role_auths 须已按 priority 升序（上游 sort 后遍历）；首个满足
/// （角色命中 wire &&（when 缺省 || 注入闭包 when_passes 命中））的项返回。
/// when 求值 = 宿主闭包；无闭包按 when 缺省处理（XPL 求值本包不做，INV-DA4）。
/// 动态角色集非空时以动态角色判定（L41-49 roleIds!=null 分支）；None 时用户角色
/// 直判（isUserInAnyRole 面）。
pub fn pick_role_auth(
  obj_decl : ObjDataAuthDecl,
  user_roles : Set[String],
  dynamic_roles~ : Set[String]? = None,
  when_passes~ : ((RoleDataAuthDecl) -> Bool)? = None,
) -> RoleDataAuthDecl? {
  let effective_roles = match dynamic_roles {
    Some(rs) => rs
    None => user_roles
  }
  for ra in sort_role_auths(obj_decl.role_auths) {
    if roles_match_wire(ra.role_ids, effective_roles) {
      let when_ok = match when_passes {
        Some(f) => f(ra)
        None => true
      }
      if when_ok {
        return Some(ra)
      }
    }
  }
  None
}

///|
/// 内置模型资源对账项（INV-DA5；实测于 pin，4 资源全量闭集）。
pub(all) struct BuiltinAuthResource {
  path : String
  extends_chain : Array[String]
  own_subm_ids : Array[String]
  own_permissions : Array[String]
}

///|
/// app 层 action-auth 资源 id（`app.action-auth.xml`：x:extends nop-auth+nop-sys，
/// 本体空——0 资源 0 权限纯继承）。
pub const APP_ACTION_AUTH_PATH : String = "/nop/auth/auth/app.action-auth.xml"

///|
pub const NOP_AUTH_ACTION_AUTH_PATH : String = "/nop/auth/auth/nop-auth.action-auth.xml"

///|
pub const NOP_AUTH_DELTA_ACTION_AUTH_PATH : String = "/nop/auth/auth/_nop-auth.action-auth.xml"

///|
pub const APP_DATA_AUTH_PATH : String = "/nop/auth/auth/app.data-auth.xml"

///|
/// 基座 `_nop-auth.action-auth.xml` 资源维度闭集：25 SUBM（`NopAuthXxx-main`）。
fn base_subm_ids() -> Array[String] {
  [
    "NopAuthDept-main", "NopAuthEmailCode-main", "NopAuthExtLogin-main", "NopAuthGroup-main",
    "NopAuthLoginAttempt-main", "NopAuthMfaChallenge-main", "NopAuthMfaCredential-main",
    "NopAuthMfaRecoveryCode-main", "NopAuthMfaSetting-main", "NopAuthMfaTrustedDevice-main",
    "NopAuthOpLog-main", "NopAuthPosition-main", "NopAuthRateLimitCounter-main",
    "NopAuthResource-main", "NopAuthResource_main-main", "NopAuthRole-main", "NopAuthRoleDataAuth-main",
    "NopAuthRoleMfaPolicy-main", "NopAuthSession-main", "NopAuthSite-main", "NopAuthSmsCode-main",
    "NopAuthTenant-main", "NopAuthUser-main", "NopAuthUser_tenant-main", "NopAuthUserSubstitution-main",
  ]
}

///|
/// 权限维度闭集实体名（25，FNPT `<permissions>` 逐条提取于 pin）。
fn base_entities() -> Array[String] {
  [
    "NopAuthDept", "NopAuthEmailCode", "NopAuthExtLogin", "NopAuthGroup", "NopAuthLoginAttempt",
    "NopAuthMfaChallenge", "NopAuthMfaCredential", "NopAuthMfaRecoveryCode", "NopAuthMfaSetting",
    "NopAuthMfaTrustedDevice", "NopAuthOpLog", "NopAuthPosition", "NopAuthRateLimitCounter",
    "NopAuthResource", "NopAuthResource_main", "NopAuthRole", "NopAuthRoleDataAuth",
    "NopAuthRoleMfaPolicy", "NopAuthSession", "NopAuthSite", "NopAuthSmsCode", "NopAuthTenant",
    "NopAuthUser", "NopAuthUser_tenant", "NopAuthUserSubstitution",
  ]
}

///|
/// 内置 action-auth 资源全量对账（INV-DA5，3 项）：
/// - `_nop-auth.action-auth.xml` 基座：auth-gen:DefaultActionAuthPostExtends 后扩展；
///   25 SUBM × FNPT query/mutation = 50 权限。
/// - `nop-auth.action-auth.xml` delta 层：x:extends _nop-auth；+3 SUBM 菜单资源
///   （NopAuthDept-tabsView/NopAuthDept-deleted/NopAuthUser-changeSelfPass）、
///   0 新权限——delta 配对可观察（菜单增量不动权限维度）。
/// - `app.action-auth.xml`：x:extends nop-auth+nop-sys 双链；本体 0/0 纯继承。
pub fn builtin_action_auth_resources() -> Array[BuiltinAuthResource] {
  [
    BuiltinAuthResource::{
      path: NOP_AUTH_DELTA_ACTION_AUTH_PATH,
      extends_chain: [],
      own_subm_ids: base_subm_ids(),
      own_permissions: builtin_permissions(),
    },
    BuiltinAuthResource::{
      path: NOP_AUTH_ACTION_AUTH_PATH,
      extends_chain: ["_nop-auth.action-auth.xml"],
      own_subm_ids: [
        "NopAuthDept-tabsView", "NopAuthDept-deleted", "NopAuthUser-changeSelfPass",
      ],
      own_permissions: [],
    },
    BuiltinAuthResource::{
      path: APP_ACTION_AUTH_PATH,
      extends_chain: [
        "/nop/auth/auth/nop-auth.action-auth.xml", "/nop/sys/auth/nop-sys.action-auth.xml",
      ],
      own_subm_ids: [],
      own_permissions: [],
    },
  ]
}

///|
/// 内置 data-auth 资源对账（INV-DA5，1 项）：`app.data-auth.xml` x:extends
/// nop-auth.data-auth.xml、`<objs/>` 空——obj 维度闭集为空（obj 未登记→wire 放行）。
pub fn builtin_data_auth_resources() -> Array[BuiltinAuthResource] {
  [
    BuiltinAuthResource::{
      path: APP_DATA_AUTH_PATH,
      extends_chain: ["nop-auth.data-auth.xml"],
      own_subm_ids: [],
      own_permissions: [],
    },
  ]
}

///|
/// 权限维度闭集（INV-DA5）：25 实体 × `:query`/`:mutation` = 50（基座 FNPT
/// `<permissions>` 全量）。
pub fn builtin_permissions() -> Array[String] {
  let out : Array[String] = []
  for e in base_entities() {
    out.push(e + ":query")
    out.push(e + ":mutation")
  }
  out
}

///|
/// 权限闭集成员判定（INV-DA5 fail-closed）：闭集外一律未知→调用方 deny（上游
/// SiteCacheData.isPermitted 未登记→false 同语义，判定 wire acauth）。
pub fn builtin_permission_known(permission : String) -> Bool {
  for p in builtin_permissions() {
    if p == permission {
      return true
    }
  }
  false
}

///|
/// obj 维度成员判定（INV-DA5）：内置 data-auth 模型 `<objs/>` 空——恒未登记；
/// `acauth::apply_data_auth` obj 未登记→原样放行（INV-P2 wire 零重做）。
pub fn builtin_obj_registered(obj : String) -> Bool {
  let _ = obj
  false
}
