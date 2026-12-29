/// nop-biz/bizsem：BizModel 执行语义契约投影（WI2 nop-service-runtime-compat）。
///
/// 上游探针（READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`
/// @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，已验为 HEAD `7ade1ff` 祖先）：
/// - 注解面：`nop-kernel/nop-api-core/.../annotations/biz/{BizQuery,BizMutation,
///   BizAction,BizLoader(L23-39 autoCreateField/forType/forTypeName),RequestBean}.java`
///   + `annotations/core/LazyLoad.java` + `annotations/data/DataBean.java`
///   + `annotations/biz/BizActionArgKind.java`（六种注入 kind）。
/// - `I*Biz` 同步接口：`io/nop/biz/api/IBizModel.java` L17-20（getActions/getAction/getMetaDir）。
/// - 标准方法/自定义/重名：`io/nop/biz/crud/CrudBizModel.java`（@BizQuery/@BizMutation
///   公开方法族；重名约束经 BizObjectBuilder 统一后处理约定，非运行期强制 → 本侧
///   注册期 fail-fast 显式化，同 core INV-B2 投影偏离形）。
/// - 注册与解析序：`io/nop/biz/impl/BizObjectManager.java` L56
///   （IBizObjectManager + IGraphQLSchemaLoader，bizObjCache 资源加载缓存）；
///   `io/nop/biz/impl/BizObjectBuilder.java` L64-65 三态解析
///   （`{name}_{op}.xbiz` ∨ `{name}.xbiz`+`{name}_{op}.xmeta` ∨ DataLoader）、
///   L175 统一后处理（not-pub 清空 → null fields → initializers → Map arg →
///   `{Obj}Input`）、L239-264 xmeta 路径解析序（obj.xmeta → base.xmeta 回退 →
///   bizModel.metaDir 优先，缺失抛 ERR_BIZ_MISSING_META_FILE_FOR_OBJ）。
/// - `@query:`/`@mutation:` 取数前缀：`docs-for-ai/00-start-here/
///   application-project-pitfalls-frontend.md` L8 + `03-runbooks/
///   add-runtime-or-related-page.md` L20,29（`@query:Job__get?id=$id` 形）——
///   投影为 `BizObj__method` 取数形 URL 前缀 face，页面层不做。
///
/// wire-not-rebuild：执行语义 face 依赖 `entropy-cloud/nop-biz-model/bizmodel`
/// 的 WI4 结构投影（BizModelFace/BizActionModel/BizLoaderModel），零重建投影结构；
/// nop-biz WI9 运行时面（core/interceptor/ops/crud）零触碰。
///
/// auth 边界：loader/action 的 auth 只投影声明 face；数据权限/操作权限
/// **enforcement** = nop-service-runtime-compat WI4，本包不做。
///
/// INV-S1：注解分族 face——`SemKind{Query;Mutation;Subscription;Action}`，
///   graphql_exposed = kind ≠ Action（上游 @BizAction 不对外暴露为 GraphQL 操作，
///   除非同时 @BizQuery/@BizMutation；xbiz `action` 元素 = Internal 同构）；
///   tx_candidate = kind == Mutation（@BizMutation 默认包事务）。
/// INV-S2：operationName = `{bizObj}__{method}`；`@query:`/`@mutation:` 为
///   URL 取数前缀 face（`@query:{op}` 形），页面模板层不投影。
/// INV-S3：参数面 = 1–5 arity（上游方法签名约定）+ 注入 kind face
///   （BizActionArgKind 六种：RequestBean/ContextSource/ContextRoot/
///   FieldSelection/ServiceContext/Cache）；RequestBean = Map args → 单 bean
///   聚合声明（RequestBean.java 示例形）。
/// INV-S4：返回形 face = Entity/Dto/DataBean；DataBean = 可安全序列化跨系统
///   传递标记（DataBean.java：安全环境下可配置仅 @DataBean 可跨系统传递）。
/// INV-S5：Loader face = autoCreateField/forType/@LazyLoad + auth 声明面
///   （roles/public_access）；autoCreateField 缺省 false（BizLoader.java L31）；
///   enforcement = WI4 不做。
/// INV-S6：`bo:` 动作绑定 face = mutation kind + `bo:triggerStateChange` 声明面
///   （state-machine 触发声明，不执行状态机）。
/// INV-S7：CrudBizModel 标准方法集 pin（@BizQuery/@BizMutation 公开方法名）；
///   自定义方法与标准集重名 → 注册期 fail-fast `EStandardNameCollision`
///   （投影偏离：上游为 xmeta/codegen 约定，登记同 INV-B2 形）。
/// INV-S8：BizObject 三态解析序（BizObjectBuilder L64-65）：
///   ① `{obj}.xbiz` 在场（xmeta 可选，缺省回退 base.xmeta）
///   ② `{base}.xbiz` + `{obj}.xmeta`（缺失抛 EMissingMetaFile，metaDir 优先于
///      basePath，对应 ERR_BIZ_MISSING_META_FILE_FOR_OBJ）
///   ③ DataLoader 动态对象；显式 bizPath 配置但文件缺失 → EResourceNotExists
///      （ERR_RESOURCE_NOT_EXISTS）；全无 → EUnknownBizObj。
///   base 名 = 最后一个 `_` 前缀截断（getBaseObjName 面）。
/// INV-S9：统一后处理序（BizObjectBuilder L175 一带）：not-pub tag 清空字段 →
///   null fields → `[]` → initializers（注入闭包，先于 Map arg 替换）→
///   map-typed arg 的 GraphQL 类型替换为 `{Obj}Input`（仅 objMeta 在场时）。
/// INV-S10：xmeta 可见字段/selection 裁剪：visible 集合在场 → 交集按 fields 序
///   保留；dict 字段投影 `{f}_label` face（dict 码表标签取数形）。
/// INV-S11：注册缓存 face（BizObjectManager L56 bizObjCache 面）：
///   get/put（覆盖）/remove/clear；注册源 = StaticXbiz | DynamicDataLoader；
///   静态注册自 WI4 BizModelFace wire——disabled_actions 与 Internal action
///   不投影为操作名（与 WI4 GraphQL 操作投影一致）。

///|
/// SemError：执行语义契约错误面（上游错误码映射）。
#derive(Eq, Debug)
pub suberror SemError {
  /// ERR_BIZ_UNKNOWN_BIZ_OBJ_NAME（obj）
  EUnknownBizObj(String)
  /// ERR_BIZ_MISSING_META_FILE_FOR_OBJ（obj, metaPath）
  EMissingMetaFile(String, String)
  /// ERR_RESOURCE_NOT_EXISTS（显式配置 bizPath 缺失）
  EResourceNotExists(String)
  /// 参数数量越 1–5 界（INV-S3）
  EArityOutOfRange(Int32)
  /// 自定义方法与 CrudBizModel 标准方法重名（INV-S7 投影偏离面）
  EStandardNameCollision(String)
}

///|
/// 注解分族 kind（INV-S1）：@BizQuery→Query、@BizMutation→Mutation、
/// @BizSubscription→Subscription、@BizAction（xbiz `action`/Internal）→Action。
#derive(Eq, Debug)
pub(all) enum SemKind {
  Query
  Mutation
  Subscription
  Action
}

///|
/// action 执行语义 face（INV-S1/S2/S6 可观察面）。
#derive(Eq, Debug)
pub(all) struct ActionSem {
  kind : SemKind
  /// operationName：`{bizObj}__{method}`（INV-S2）
  op_name : String
  graphql_exposed : Bool
  /// @BizMutation 默认事务包裹候选（tx 执行 = 既有 core/CrudBiz tx 面）
  tx_candidate : Bool
  /// `bo:triggerStateChange` 声明面（INV-S6；不执行状态机）
  bo_trigger_state_change : Bool
}

///|
/// kind 语义映射（INV-S1）：wire WI4 `BizActionKind` 投影——Query/Mutation/
/// Subscription 对外暴露，Internal（xbiz `action` 元素）注册不投影。
pub fn SemKind::of_action_model(face : @bizm.BizActionModel) -> SemKind {
  match face.kind {
    @bizm.BizActionKind::Query => Query
    @bizm.BizActionKind::Mutation => Mutation
    @bizm.BizActionKind::Subscription => Subscription
    @bizm.BizActionKind::Internal => Action
  }
}

///|
/// action 执行语义投影（INV-S1/S2/S6）：wire WI4 BizActionModel。
pub fn action_sem(face : @bizm.BizActionModel, biz_obj : String) -> ActionSem {
  let kind = SemKind::of_action_model(face)
  {
    kind,
    op_name: operation_name(biz_obj, face.name),
    graphql_exposed: kind != Action,
    tx_candidate: kind == Mutation,
    bo_trigger_state_change: face.bo_trigger_state_change,
  }
}

///|
/// operationName 体系（INV-S2）：`{bizObj}__{method}`（上游 BizQuery.java 注释：
/// BizModel("NopAuthUser") + BizQuery("get") → `NopAuthUser__get`）。
pub fn operation_name(biz_obj : String, method_name : String) -> String {
  "\{biz_obj}__\{method_name}"
}

///|
/// `@query:` URL 取数前缀 face（INV-S2）：`@query:{op}`（runbook
/// `@query:Job__get?id=$id` 形投影；页面模板层不投影）。
pub fn query_fetch(operation : String) -> String {
  "@query:\{operation}"
}

///|
/// `@mutation:` URL 取数前缀 face（INV-S2）。
pub fn mutation_fetch(operation : String) -> String {
  "@mutation:\{operation}"
}

///|
/// 参数注入 kind face（INV-S3，BizActionArgKind.java 六种 + 普通参数）。
#derive(Eq, Debug)
pub(all) enum ArgKindFace {
  RequestBean
  ContextSource
  ContextRoot
  FieldSelection
  ServiceContext
  Cache
  Plain
}

///|
/// 单参数 face：名 + 注入 kind。
#derive(Eq, Debug)
pub(all) struct ArgFace {
  name : String
  kind : ArgKindFace
}

///|
pub fn ArgFace::make(name : String, kind : ArgKindFace) -> ArgFace {
  { name, kind, }
}

///|
/// 参数数量面（INV-S3）：上游方法签名约定 1–5 个 `@Name` 参数，超出应转
/// `@RequestBean` DTO——越界抛 EArityOutOfRange。
pub fn check_arity(arg_count : Int32) -> Unit raise SemError {
  if arg_count < 1 || arg_count > 5 {
    raise EArityOutOfRange(arg_count)
  }
}

///|
/// RequestBean 聚合声明面（INV-S3）：返回标记为 RequestBean 的参数名集合
/// （Map args → 单 bean 整体转型，RequestBean.java 示例形）。
pub fn request_bean_args(args : Array[ArgFace]) -> Array[String] {
  let out : Array[String] = []
  for a in args {
    if a.kind == RequestBean {
      out.push(a.name)
    }
  }
  out
}

///|
/// 返回形（INV-S4）。
#derive(Eq, Debug)
pub(all) enum ReturnShape {
  Entity
  Dto
  DataBean
}

///|
/// 返回形 face：DataBean = 可安全序列化跨系统传递（DataBean.java 声明面）。
#derive(Eq, Debug)
pub(all) struct ReturnFace {
  shape : ReturnShape
  safe_transfer : Bool
}

///|
pub fn return_face(shape : ReturnShape) -> ReturnFace {
  { shape, safe_transfer: shape == DataBean, }
}

///|
/// BizLoader 注解面（INV-S5）：value（GraphQL field 名）/autoCreateField/
/// forType/forTypeName/@LazyLoad + auth 声明面（enforcement = WI4 不做）。
#derive(Eq, Debug)
pub(all) struct LoaderFace {
  name : String
  /// BizLoader.java L31：缺省 false——缺省只对已有字段加 loader 逻辑，不自动增字段
  auto_create_field : Bool
  /// forType/forTypeName：指定应用对象类型（缺省当前 BizModel 对象）
  for_type : String?
  lazy_load : Bool
  /// auth 声明面（角色集合；publicAccess 声明）
  auth_roles : Array[String]
  auth_public_access : Bool
}

///|
pub fn LoaderFace::make(
  name~ : String,
  auto_create_field~ : Bool = false,
  for_type~ : String? = None,
  lazy_load~ : Bool = false,
  auth_roles~ : Array[String] = [],
  auth_public_access~ : Bool = false,
) -> LoaderFace {
  {
    name,
    auto_create_field,
    for_type,
    lazy_load,
    auth_roles,
    auth_public_access,
  }
}

///|
/// WI4 wire：自 xbiz `<loader>` 投影（BizLoaderModel）构造 loader 声明面。
/// forType/@LazyLoad 为 Java 注解面（xbiz loader 模型不承载）→ None/false。
pub fn LoaderFace::from_model(m : @bizm.BizLoaderModel) -> LoaderFace {
  let roles = match m.auth {
    Some(a) => a.roles
    None => []
  }
  let public_access = match m.auth {
    Some(a) => a.public_access
    None => false
  }
  {
    name: m.name,
    auto_create_field: m.auto_create_field,
    for_type: None,
    lazy_load: false,
    auth_roles: roles,
    auth_public_access: public_access,
  }
}

///|
/// `bo:` 动作绑定 face（INV-S6）：mutation kind + triggerStateChange 声明。
#derive(Eq, Debug)
pub(all) struct BoBindingFace {
  biz_obj : String
  method_name : String
  op_name : String
  trigger_state_change : Bool
}

///|
pub fn bo_binding(
  face : @bizm.BizActionModel,
  biz_obj : String,
) -> BoBindingFace {
  {
    biz_obj,
    method_name: face.name,
    op_name: operation_name(biz_obj, face.name),
    trigger_state_change: face.bo_trigger_state_change,
  }
}

///|
/// CrudBizModel 标准方法集（INV-S7 pin）：上游
/// `CrudBizModel.java` @BizQuery/@BizMutation 公开方法名族（excludes `do*`
/// 内部 @BizAction 族）。自定义方法与标准集重名 → EStandardNameCollision
/// （投影偏离：上游为 xmeta/codegen 约定，登记同 core INV-B2 形）。
let crud_standard_methods : Array[String] = [
  "get", "batchGet", "findCount", "findPage", "findPageForTree", "findTreeEntityPage",
  "findTreeEntityList", "findList", "findListForTree", "findRoots", "findFirst",
  "deleted_get", "deleted_findPage", "recoverDeleted", "save", "update", "saveOrUpdate",
  "save_update", "delete", "batchDelete", "batchUpdate", "batchModify", "updateByQuery",
  "deleteByQuery", "asDict", "exportableFields", "addRelations", "removeRelation",
  "removeRelations", "updateRelations", "updateRelationsEx", "addManyToManyRelations",
  "removeManyToManyRelations", "updateManyToManyRelations",
]

///|
pub fn standard_methods() -> Array[String] {
  crud_standard_methods.copy()
}

///|
/// 自定义方法名校验（INV-S7）：与标准集重名 fail-fast。
pub fn check_custom_method_name(name : String) -> Unit raise SemError {
  for m in crud_standard_methods {
    if m == name {
      raise EStandardNameCollision(name)
    }
  }
}

///|
/// 注册源 face（INV-S11）：静态 xbiz 驱动 ∨ DataLoader 动态对象。
#derive(Eq, Debug)
pub(all) enum RegistrationSource {
  StaticXbiz
  DynamicDataLoader
}

///|
/// BizObject 注册 face（IBizObjectManager 面，INV-S11）。
#derive(Eq, Debug)
pub(all) struct BizObjRegistration {
  obj_name : String
  source : RegistrationSource
  /// 已投影操作名（`{obj}__{method}` 族；Internal/disabled 不投影）
  op_names : Array[String]
}

///|
/// 静态注册（INV-S11 wire WI4）：自 xbiz 根模型面投影操作名集合——
/// disabled_actions 过滤 + Internal action 注册不投影（WI4 GraphQL 操作
/// 投影同构）；其余 action 投影 `operation_name`。
pub fn register_static(
  face : @bizm.BizModelFace,
  obj_name : String,
) -> BizObjRegistration {
  let ops : Array[String] = []
  for a in face.actions {
    let disabled = face.disabled_actions.contains(a.name)
    if !disabled && SemKind::of_action_model(a) != Action {
      ops.push(operation_name(obj_name, a.name))
    }
  }
  { obj_name, source: StaticXbiz, op_names: ops, }
}

///|
/// 注册缓存 face（INV-S11，BizObjectManager L56 bizObjCache 面）：
/// get/put（覆盖）/remove/clear；具体资源加载/VFS = 宿主域不投影。
pub struct BizObjCache {
  entries : Map[String, BizObjRegistration]
}

///|
pub fn BizObjCache::new() -> BizObjCache {
  { entries: {}, }
}

///|
pub fn BizObjCache::get(
  self : BizObjCache,
  obj_name : String,
) -> BizObjRegistration? {
  self.entries.get(obj_name)
}

///|
pub fn BizObjCache::put(self : BizObjCache, reg : BizObjRegistration) -> Unit {
  self.entries[reg.obj_name] = reg
}

///|
pub fn BizObjCache::remove(self : BizObjCache, obj_name : String) -> Unit {
  let _ = self.entries.remove(obj_name)
}

///|
pub fn BizObjCache::clear(self : BizObjCache) -> Unit {
  self.entries.clear()
}

///|
/// base 对象名（INV-S8）：`getBaseObjName` 面——最后一个 `_` 前缀截断；
/// 无 `_` 返回 None。
pub fn base_obj_name(obj : String) -> String? {
  let mut idx = -1
  let chars = obj.to_array()
  for i, c in chars {
    if c == '_' {
      idx = i
    }
  }
  if idx <= 0 {
    None
  } else {
    Some(obj[:idx].to_owned())
  }
}

///|
/// 解析环境 trait（INV-S8 注入闭包面）：VFS 存在性探测 + DataLoader 探测 +
/// bizModel.metaDir + 显式 bizPath 配置——宿主/测试以 trait 实现注入。
pub(open) trait SemEnv {
  fn has_op_xbiz(Self, obj : String) -> Bool
  fn has_base_xbiz(Self, base : String) -> Bool
  fn has_op_xmeta(Self, obj : String) -> Bool
  fn has_base_xmeta(Self, base : String) -> Bool
  fn has_data_loader(Self, obj : String) -> Bool
  /// base xbiz 的 bizModel.getMetaDir（无 base xbiz → None）
  fn biz_meta_dir(Self, base : String) -> String?
  /// 显式配置 bizPath（GraphQLBizModels.getBizPath；未配置 → None）
  fn explicit_biz_path(Self) -> String?
}

///|
/// 解析态 kind（INV-S8 三态）。
#derive(Eq, Debug)
pub(all) enum ResolutionKind {
  /// ① `{obj}.xbiz` 在场
  OpXbiz
  /// ② `{base}.xbiz` + `{obj}.xmeta`
  BaseXbizOpXmeta
  /// ③ DataLoader 动态对象
  DataLoader
}

///|
/// 解析结果：xbiz 路径（DataLoader 态为 None）+ 解析出的 xmeta 路径。
#derive(Eq, Debug)
pub(all) struct BizObjResolution {
  kind : ResolutionKind
  xbiz_path : String?
  meta_path : String?
}

///|
/// BizObject 解析（INV-S8，BizObjectBuilder L64-65 + L239-264）：
/// ① obj.xbiz 在场 → OpXbiz（xmeta：obj.xmeta → base.xmeta 回退 → None）；
/// ② base.xbiz 在场 → BaseXbizOpXmeta（metaDir 优先 → basePath，缺失抛
///    EMissingMetaFile）；
/// ③ 显式 bizPath 配置但全无文件 → EResourceNotExists；DataLoader 在场 →
///    DataLoader；否则 EUnknownBizObj。
pub fn resolve_biz_object(
  env : &SemEnv,
  base_path : String,
  obj : String,
) -> BizObjResolution raise SemError {
  match base_obj_name(obj) {
    Some(base) => resolve_with_base(env, base_path, obj, base)
    None => resolve_no_base(env, base_path, obj)
  }
}

///|
/// base 名在场分支（INV-S8 ①②③ 完整序）。
fn resolve_with_base(
  env : &SemEnv,
  base_path : String,
  obj : String,
  base : String,
) -> BizObjResolution raise SemError {
  // 三态序①：`{obj}.xbiz` 在场（可能带 xmeta）
  if env.has_op_xbiz(obj) {
    let xbiz = "\{base_path}\{obj}.xbiz"
    let meta : String? = if env.has_op_xmeta(obj) {
      Some("\{base_path}\{obj}.xmeta")
    } else if env.has_base_xmeta(base) {
      Some("\{base_path}\{base}.xmeta")
    } else {
      None
    }
    return { kind: OpXbiz, xbiz_path: Some(xbiz), meta_path: meta, }
  }
  // 三态序②：base.xbiz + obj.xmeta（缺失即 ERR_BIZ_MISSING_META_FILE_FOR_OBJ）
  if env.has_base_xbiz(base) {
    let meta = match env.biz_meta_dir(base) {
      Some(dir) => "\{dir}/\{obj}.xmeta"
      None => "\{base_path}\{obj}.xmeta"
    }
    if !env.has_op_xmeta(obj) {
      raise EMissingMetaFile(obj, meta)
    }
    return {
      kind: BaseXbizOpXmeta,
      xbiz_path: Some("\{base_path}\{base}.xbiz"),
      meta_path: Some(meta),
    }
  }
  resolve_dynamic(env, obj)
}

///|
/// base 名缺省分支（无 `_`：仅 ①③ 可达）。
fn resolve_no_base(
  env : &SemEnv,
  base_path : String,
  obj : String,
) -> BizObjResolution raise SemError {
  if env.has_op_xbiz(obj) {
    let meta : String? = if env.has_op_xmeta(obj) {
      Some("\{base_path}\{obj}.xmeta")
    } else {
      None
    }
    return {
      kind: OpXbiz,
      xbiz_path: Some("\{base_path}\{obj}.xbiz"),
      meta_path: meta,
    }
  }
  resolve_dynamic(env, obj)
}

///|
/// 显式 bizPath 检查 → DataLoader 三态序③ → 未知对象。
fn resolve_dynamic(
  env : &SemEnv,
  obj : String,
) -> BizObjResolution raise SemError {
  let explicit : String? = env.explicit_biz_path()
  match explicit {
    Some(p) => raise EResourceNotExists(p)
    None => ()
  }
  if env.has_data_loader(obj) {
    return { kind: DataLoader, xbiz_path: None, meta_path: None, }
  }
  raise EUnknownBizObj(obj)
}

///|
/// 操作面（INV-S9 输入形）：args 携带 map-typed 标记；fields=None 表示
/// 未声明（null）字段集。
#derive(Eq, Debug)
pub(all) struct OpArgFace {
  name : String
  map_arg : Bool
}

///|
#derive(Eq, Debug)
pub(all) struct OpFace {
  name : String
  args : Array[OpArgFace]
  fields : Array[String]?
}

///|
/// 后处理结果（INV-S9 可观察面）：input_type = Some("{Obj}Input") 表示
/// map-typed arg 已做实体 Input 类型替换。
#derive(Eq, Debug)
pub(all) struct ProcessedOp {
  name : String
  args : Array[OpArgFace]
  fields : Array[String]
  input_type : String?
}

///|
/// 统一后处理（INV-S9，BizObjectBuilder L175 一带）。序 = not-pub tag 清空
/// 字段 → null fields → `[]` → initializers（注入闭包；CrudBizInitializer
/// 追加 save/update/batchUpdate/batchModify 同位）→ map-typed arg 替换为
/// `{Obj}Input`（仅 objMeta 在场）。
pub fn post_process(
  ops : Array[OpFace],
  obj_name : String,
  has_obj_meta : Bool,
  not_pub : Bool,
  initializers : Array[(String, Array[OpArgFace]) -> Array[OpArgFace]],
) -> Array[ProcessedOp] {
  let out : Array[ProcessedOp] = []
  for op in ops {
    // ① not-pub tag：直接清空字段，不对外暴露
    let fields : Array[String] = if not_pub {
      []
    } else {
      match op.fields {
        Some(f) => f
        None => []
      }
    }
    // ③ initializers（注入闭包）先于 ④ Map arg 替换
    let mut args = op.args.copy()
    for init in initializers {
      args = init(op.name, args)
    }
    // ④ Map arg → `{Obj}Input`（L175 applyEntityInputTypes 面）
    let mut input_type : String? = None
    if has_obj_meta {
      let mut replaced = false
      for a in args {
        if a.map_arg {
          replaced = true
          break
        }
      }
      if replaced {
        input_type = Some("\{obj_name}Input")
      }
    }
    out.push({ name: op.name, args, fields, input_type, })
  }
  out
}

///|
/// selection 裁剪（INV-S10）：visible 集合在场 → 按原序保留交集；
/// visible=None → 不裁剪。
pub fn trim_selection(
  fields : Array[String],
  visible : Array[String]?,
) -> Array[String] {
  match visible {
    None => fields.copy()
    Some(vis) => {
      let out : Array[String] = []
      for f in fields {
        if vis.contains(f) {
          out.push(f)
        }
      }
      out
    }
  }
}

///|
/// dict `_label` face（INV-S10）：dict-typed 字段投影 `{f}_label` 取数形
/// （dict 码表标签面；在场 dict 字段追加 label 字段，重复不追加）。
pub fn dict_label_fields(
  fields : Array[String],
  dict_fields : Array[String],
) -> Array[String] {
  let out : Array[String] = []
  for f in fields {
    out.push(f)
    // dict 字段紧随投影 `{f}_label` 取数形
    if dict_fields.contains(f) {
      let label = "\{f}_label"
      if !out.contains(label) {
        out.push(label)
      }
    }
  }
  out
}
