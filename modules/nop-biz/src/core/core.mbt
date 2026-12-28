/// nop-biz/core：服务框架纯逻辑面（WI9 nop-data-service）。
///
/// 上游探锚（path@commit 钉定：nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2，
/// 已验为 HEAD 祖先；目录 nop-service-framework/nop-biz/src 实探 174 文件）：
/// - IServiceContext：`nop-kernel/nop-core/src/main/java/io/nop/core/context/IServiceContext.java`
///   （174 行）最小投影（裁决①）。
/// - action 解析实态 = `nop-biz/src/main/java/io/nop/biz/impl/BizObjectImpl.java`
///   method_invoke（L252-297）：getAction 未命中抛 ERR_BIZ_OBJECT_NOT_SUPPORT_ACTION；
///   context 缺失抛 ERR_BIZ_ACTION_NO_SVC_CONTEXT（context 强制）。
///   **关键修正**：上游不存在 BizDispatchManager / forceCheckDuplicateName（全仓 grep 零）。
/// - 拦截器链 = `io/nop/biz/decorator/IServiceActionDecorator` 装饰链，按 order 优先级
///   包装（`TransactionActionDecorator.decorate` L37-48；CacheActionDecorator、
///   TraceBizActionDecoratorCollector 同形）；短路=装饰器在调用内层前抛错即终止；
///   异常沿链透传（裁决③）。
/// - 重名规则（自定义方法不得与标准方法重名）上游非运行期强制（BizObjectBuilder/BizModel
///   无 dup 检查，grep 零），属 xmeta/codegen 约定 → MoonBit 侧显式化为注册期 fail-fast
///   （投影偏离，plan 登记，裁决②）。
///
/// INV-B1：ServiceContext 为 IServiceContext 纯逻辑最小投影
///   { user, tenant, txn(txn_depth), attrs }；user=身份句柄、tenant、txn=事务句柄/深度
///   标记、attrs=上游 IContext attribute 面；auth checker 句柄仅留插槽不实现（WI10 域）；
///   request/response/headers=宿主域不投影。
/// INV-B2：BizModel 注册表登记期 fail-fast 重名检查（EDuplicateAction）——上游非运行期
///   强制，本侧显式化（投影偏离，INV 注记）。
/// INV-B3：invoke 解析序与 BizObjectImpl.method_invoke 逐序对应：先 getAction
///   （未命中 ENotSupportedAction）后 context（缺失 ENoSvcContext）。
/// INV-B4：装饰链按 order 升序包装、最小 order 为最外层（上游 order 优先级语义）；
///   短路=内层不执行；异常沿链上行不吞。

///|
/// ServiceContext：IServiceContext 最小投影（INV-B1）。
#derive(Eq, Debug)
pub(all) struct ServiceContext {
  /// 身份句柄（上游 userContext->getUserId() 面；完整 userContext=WI10 域）
  user : String
  /// 租户标识（数据权限判定细节=WI10 域，此处仅承载）
  tenant : String
  /// 事务句柄/深度标记（上游 txn 面投影）
  txn_depth : Int32
  /// 属性面（上游 IContext attribute 用途承载）
  attrs : Map[String, @vae.Value]
}

///|
pub fn ServiceContext::new(
  user~ : String = "",
  tenant~ : String = "",
) -> ServiceContext {
  { user, tenant, txn_depth: 0, attrs: {}, }
}

///|
/// action 种类注册表（guide §6 映射行：@BizQuery/@BizMutation → enum Action{Query;Mutation}）。
#derive(Eq, Debug)
pub(all) enum ActionKind {
  Query
  Mutation
}

///|
/// BizError：错误面（裁决②⑷ 映射：上游 NopException 错误码 → suberror 变体）。
#derive(Eq, Debug)
pub suberror BizError {
  /// 上游 ERR_BIZ_OBJECT_NOT_SUPPORT_ACTION（obj, action）
  ENotSupportedAction(String, String)
  /// 上游 ERR_BIZ_ACTION_NO_SVC_CONTEXT（obj, action）
  ENoSvcContext(String, String)
  /// 注册期 fail-fast 重名冲突（obj, action）——投影偏离面（INV-B2）
  EDuplicateAction(String, String)
  /// 上游 ERR_BIZ_EMPTY_DATA_FOR_SAVE/UPDATE（entity）
  EEmptyData(String)
  /// 上游 ERR_BIZ_BATCH_SIZE_EXCEEDS_LIMIT（obj, param, size, max）——WI3 DELTA ②
  EBatchSizeExceedsLimit(String, String, Int32, Int32)
  /// ORM 拦截器 pre 族 Stop 短路面（entity, event 词）——WI3 DELTA ⑥
  EInterceptorAbort(String, String)
  /// 兜底（链短路/内部态等）
  EUnknown(String)
}

///|
/// 方法表项：name + kind + 处理函数（上游 IServiceAction.invoke(request,selection,context)
/// 的最小化——selection=GraphQL 宿主域不投影）。
pub(all) struct BizMethod {
  name : String
  kind : ActionKind
  handler : (@vae.Value, ServiceContext) -> @vae.Value raise BizError
}

///|
/// BizModel：一个业务对象的方法注册表（上游 BizModel/BizObject 命名面）。
pub struct BizModel {
  name : String
  methods : Map[String, BizMethod]
}

///|
pub fn BizModel::new(name : String) -> BizModel {
  { name, methods: {}, }
}

///|
/// 登记一个 action；重名 fail-fast（INV-B2，投影偏离：上游为 xmeta/codegen 约定）。
pub fn BizModel::register(
  self : BizModel,
  name : String,
  kind : ActionKind,
  handler : (@vae.Value, ServiceContext) -> @vae.Value raise BizError,
) -> Unit raise BizError {
  if self.methods.contains(name) {
    raise EDuplicateAction(self.name, name)
  }
  self.methods[name] = { name, kind, handler, }
}

///|
/// action 调度（INV-B3，对应 BizObjectImpl.method_invoke L252-297 的解析序）：
/// 先按名解析（未命中 ENotSupportedAction），后 context 强制校验（缺失 ENoSvcContext），
/// 再进入 handler。ctx 为 Option：上层通道（宿主）负责装配 ServiceContext，
/// 纯逻辑面只做强制校验。
pub fn BizModel::invoke(
  self : BizModel,
  action_name : String,
  data : @vae.Value,
  ctx : ServiceContext?,
) -> @vae.Value raise BizError {
  let m = match self.methods.get(action_name) {
    Some(mm) => mm
    None => raise ENotSupportedAction(self.name, action_name)
  }
  let context = match ctx {
    Some(c) => c
    None => raise ENoSvcContext(self.name, action_name)
  }
  (m.handler)(data, context)
}

///|
/// BizDecorator：装饰器链单元（上游 IServiceActionDecorator 面）——order 数值小者优先
/// （最外层），wrap 将内层 handler 包装为新 handler（INV-B4）。
pub(all) struct BizDecorator {
  order : Int32
  wrap : ((@vae.Value, ServiceContext) -> @vae.Value raise BizError) -> (
    @vae.Value,
    ServiceContext,
  ) -> @vae.Value raise BizError
}

///|
/// 应用装饰链：按 order 升序排序后自内向外包装（最小 order 最外层）。
/// 上游对应 BizObjectDecoratorProcessor 的 order 有序 decorate 组装面。
pub fn apply_decorators(
  inner : (@vae.Value, ServiceContext) -> @vae.Value raise BizError,
  decorators : Array[BizDecorator],
) -> (@vae.Value, ServiceContext) -> @vae.Value raise BizError {
  let sorted = decorators.copy()
  sorted.sort_by(fn(a, b) {
    if a.order < b.order {
      -1
    } else if a.order > b.order {
      1
    } else {
      0
    }
  })
  let mut acc = inner
  for i = sorted.length() - 1; i >= 0; i = i - 1 {
    acc = (sorted[i].wrap)(acc)
  }
  acc
}
