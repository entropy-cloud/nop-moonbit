/// nop-rpc/core：RPC 三层调用模型可移植纯逻辑面（WI11 nop-data-service）。
///
/// 上游探锚（path@commit 钉定：nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2，
/// 本执行实测 `git merge-base --is-ancestor` 对 HEAD `05964ca2c9…` 通过；ISS-0045 形）：
/// - **锚修正（Closed Adjudication ①，评审实探）**：原计划锚 nop-network/nop-rpc-api 在
///   pin 处仅 1 个测试文件（`src/test/java/io/nop/rpc/api/TestContextBinderTracePropagation.java`，
///   无 main core 面）；真实契约面 = `nop-kernel/nop-api-core/src/main/java/io/nop/api/core/rpc/`
///   （IRpcService.java / IRpcServiceInvoker.java / IRpcCall.java / IRpcServiceInterceptor.java /
///   IRpcServiceInvocation.java / IRpcServiceLocator.java）+ `/px/` 校验面
///   `nop-cluster/nop-rpc-cluster/src/main/java/io/nop/rpc/cluster/ClusterRpcServiceInvoker.java`。
/// - IRpcService（逐文件对读）：`callAsync(String serviceMethod, ApiRequest<?>, ICancelToken):
///   CompletionStage<ApiResponse<?>>`；javadoc "返回的 ApiResponse 保证不为 null，
///   调用失败经 CompletionStage 抛异常"；default 同步 `call` = FutureHelper.syncGet。
///   → MoonBit 投影（guide §6 映射行）：`trait RpcService { call(Self, op, req: Bytes) -> Bytes raise }`
///   ——异步 CompletionStage/future 编排=宿主，投影为同步 raise 形；req/resp 载体=Bytes
///   （真实 ApiRequest 序列化=注入，nop-serialization/nop-codec 域）；"失败经 future 抛异常"
///   → `raise` 通道（INV-R1）。
/// - IRpcServiceInvoker（逐文件对读）：`extends IRpcServiceLocator`；
///   `invokeAsync(String serviceName, String serviceMethod, ApiRequest<?>, ICancelToken)`；
///   default `getRpcService(serviceName)` = 闭包降维（(m,r,t) -> invokeAsync(name,m,r,t)）。
///   → MoonBit 投影：`RpcInvoker` 注册表（register_service/invoke）——serviceName→service
///   发现路由 + op→service.call 方法路由（service 与 method 双参各司其职，INV-R2）。
/// - /px/ 组合（Closed Adjudication ② + docs-for-ai rpc-and-distributed-rpc.md 实文）：
///   `POST /px/{serviceName}/{opName}`，如 `/px/nop-auth-service/NopAuthUser__findPage`；
///   serviceName=RPC 注册名（部署面），opName=GraphQL 操作名 `{bizObj}__{method}`
///   （`GraphQLConstants.OBJ_ACTION_SEPARATOR = "__"`，nop-graphql-core L110，实测 grep 钉定）。
///   → `split_pxy_path` 纯函数 + `validate_service_name`（白名单语义）+ `validate_op_name`
///   （`__` 分隔形校验）。
/// - serviceName 白名单（逐文件对读 `ClusterRpcServiceInvoker.java` L107-112 isAllowedService）：
///   `allowedServiceNames == null → false`（默认空=全部拒绝）；`contains(name) || contains("*")`
///   ——逐项**精确**匹配 + 裸 `*` 全放行（不移植 matchSimplePattern——该白名单非通配匹配器
///   语义）；同构面 `HttpRpcServiceInvoker.isAllowedService`（裁决②引）。配置面
///   `nop.rpc.proxy.allowed-service-names`（逗号分隔）=宿主装配（INV-R4）。
/// - opName 合法性：本地可投影面 = `{bizObj}__{method}` 形校验（`__` 存在、两端非空）；
///   目标端注册解析（schemaLoader 未命中 → ERR_GRAPHQL_UNDEFINED_OBJECT/UNKNOWN_OPERATION）
///   =宿主（INV-R5）。
/// - token 载体（Closed Adjudication ③，逐文件对读 ApiMessage.java L27-54 headers
///   Map<String,Object> + ApiRequest.java L39 withHeaders/L130 getHeaders 复制 + docs-for-ai
///   rpc-and-distributed-rpc.md L193-213 捕获链实文）：HTTP headers
///   （排除 `connection`/`accept`/`accept-encoding`/`content-length`）→ ApiRequest.headers
///   原样 → 远端 HttpRpcService.toHttpRequest 还原。传播头配置 `nop.rpc.propagate-headers`
///   （ApiConfigs.java L81-84，默认 `ApiConstants.HEADER_SVC_ROUTE/HEADER_TAGS/HEADER_CLIENT_ADDR`
///   = `nop-svc-route`/`nop-tags`/`nop-client-addr`，实测 grep 钉定）。
///   → MoonBit 投影：`RpcHeaders` String→String 纯 struct + `capture_headers` 过滤纯函数 +
///   常量集；token 签发与密码学校验=宿主安全域（INV-R6）。
/// - 宿主集（Closed Adjudication ⑤，不投影）：HTTP 传输（HttpRpcService/nop-rpc-http/netty/
///   vertx）、网关 /px/ 入口（GraphQLWebService.runProxy）、服务发现与集群路由
///   （ClusterRpcServiceInvoker/ClusterRpcClient/BroadcastRpcClient/Nacos）、异步架构
///   （CompletionStage 全链）、token 签发与密码学校验、nopProxyRpcServiceInvoker 装配、
///   AopRpcService/CancellableRpcClient 拦截器装饰族。
///
/// INV-R1：RpcService.call 为 IRpcService.callAsync 同步 raise 投影——op:String 承载
///   serviceMethod 方法路由，req/resp=Bytes；失败经 raise 上行（上游 future 抛异常语义）。
/// INV-R2：RpcInvoker 双参路由与 IRpcServiceInvoker 逐序同构：先 serviceName 发现路由
///   （未登记 → EUnknownService——目标端 op 解析=宿主，故仅名字级失败），
///   后 op 形校验（EInvalidOpName）与委托（call 的任意错误沿链透传不吞）。
/// INV-R3：split_pxy_path 为 `/px/{service}/{op}` 组合规则投影——前缀 `/px/` 必有、
///   恰两段且均非空，否则 EBadPxyPath（宿主 HTTP 入口解析面的纯逻辑部分）。
/// INV-R4：validate_service_name 为 ClusterRpcServiceInvoker.isAllowedService 逐句同构：
///   空表=deny-all、含 `*`=allow-all、其余逐项精确相等；无通配符语义。
/// INV-R5：validate_op_name 为 `{bizObj}__{method}` 形校验——`__` 分隔符存在、两端非空。
/// INV-R6：RpcHeaders 为 ApiRequest.headers 载体投影——capture_headers 按
///   excluded_capture_headers() 过滤（hop-by-hop 传输头）；propagate_headers() 三常量
///   与 ApiConfigs 默认值逐字；值面 String→String（上游 Map<String,Object> 的 HTTP 头
///   实态收窄）。

///|
/// RpcError：错误面（裁决①映射：上游 NopException 错误码 + 本地校验 fail-fast → suberror 变体）。
#derive(Eq, Debug)
pub suberror RpcError {
  /// 服务名未登记（IRpcServiceLocator 发现路由失败；目标端 op 解析=宿主）
  EUnknownService(String)
  /// /px/ 组合路径畸形（缺 /px/ 前缀、段数≠2、空段）
  EBadPxyPath(String)
  /// 服务名不满足白名单语义之外的本地形态校验（预留给宿主装配前的输入判定）
  EInvalidServiceName(String)
  /// opName 缺 `__` 分隔符或两端空（{bizObj}__{method} 形校验失败）
  EInvalidOpName(String)
  /// 兜底（内部态等）
  EUnknown(String)
}

///|
/// RpcService：IRpcService 投影（INV-R1）。
///
/// 上游 `callAsync(serviceMethod, ApiRequest<?>, ICancelToken): CompletionStage<ApiResponse<?>>`
/// → 同步 raise 形；`op` 承载 serviceMethod（方法路由），req/resp=Bytes（序列化=注入域）；
/// ICancelToken 取消语义=宿主异步架构面不投影。
pub(open) trait RpcService {
  fn call(Self, op : String, req : Bytes) -> Bytes raise RpcError
}

///|
/// RpcInvoker：IRpcServiceInvoker 投影（INV-R2）。
///
/// serviceName→service 发现路由注册表；default getRpcService 闭包降维语义 =
/// 以登记的 service 实现 call。跨包实现经 `&RpcService`（nop-dao live-probe 先例形）。
/// （工具链事实：trait object 字段不可 derive Eq/Debug——不 derive，WI11 登记。）
pub(all) struct RpcInvoker {
  priv services : Map[String, &RpcService]
}

///|
pub fn RpcInvoker::new() -> RpcInvoker {
  { services: {}, }
}

///|
/// 登记服务（serviceName=RPC 注册名，部署面）。
pub fn RpcInvoker::register_service(
  self : RpcInvoker,
  name : String,
  service : &RpcService,
) -> Unit {
  self.services[name] = service
}

///|
/// 已登记服务名集合（发现路由面观测用途）。
pub fn RpcInvoker::service_names(self : RpcInvoker) -> Array[String] {
  let names : Array[String] = []
  for name, _ in self.services {
    names.push(name)
  }
  names
}

///|
/// 调用（INV-R2 解析序）：op 形校验（EInvalidOpName）→ serviceName 发现路由
/// （未登记 EUnknownService）→ 委托 service.call（错误沿链透传不吞）。
/// 目标端 op 注册解析=宿主（GraphQLConstants OBJ_ACTION_SEPARATOR 面），故
/// op 仅做 `{bizObj}__{method}` 形校验，命中与否由目标 service 自身决定。
pub fn RpcInvoker::invoke(
  self : RpcInvoker,
  service_name : String,
  op : String,
  req : Bytes,
) -> Bytes raise RpcError {
  if !validate_op_name(op) {
    raise EInvalidOpName(op)
  }
  match self.services.get(service_name) {
    Some(service) => service.call(op, req)
    None => raise EUnknownService(service_name)
  }
}

///|
/// split_pxy_path：`/px/{serviceName}/{opName}` 组合规则（INV-R3）。
///
/// 必须以 `/px/` 开头、余部恰两段且均非空；返回 (service_name, op_name)；
/// 否则 EBadPxyPath。宿主 HTTP 入口（GraphQLWebService.runProxy）的纯逻辑部分。
pub fn split_pxy_path(path : String) -> (String, String) raise RpcError {
  let prefix = "/px/"
  if path.length() <= prefix.length() || path[0:4].to_owned() != prefix {
    raise EBadPxyPath(path)
  }
  let rest = path[4:].to_owned()
  let parts : Array[String] = []
  for part in rest.split("/") {
    parts.push(part.to_owned())
  }
  if parts.length() != 2 || parts[0] == "" || parts[1] == "" {
    raise EBadPxyPath(path)
  }
  (parts[0], parts[1])
}

///|
/// validate_service_name：白名单语义（INV-R4，ClusterRpcServiceInvoker.isAllowedService
/// L107-112 逐句同构）。空表=deny-all（上游 allowedServiceNames==null 实态）；
/// 含裸 `*`=allow-all；其余逐项精确相等；无通配符/分段匹配语义。
pub fn validate_service_name(name : String, allowed : Array[String]) -> Bool {
  if allowed.is_empty() {
    return false
  }
  for item in allowed {
    if item == "*" {
      return true
    }
    if item == name {
      return true
    }
  }
  false
}

///|
/// validate_op_name：`{bizObj}__{method}` 形校验（INV-R5）——`__` 分隔符存在、两端非空。
/// 目标端注册解析=宿主。
pub fn validate_op_name(op : String) -> Bool {
  let parts : Array[String] = []
  for part in op.split("__") {
    parts.push(part.to_owned())
  }
  parts.length() == 2 && parts[0] != "" && parts[1] != ""
}

///|
/// hop-by-hop 传输头排除名单（裁决③：捕获链排除集，逐字）。
///
/// （工具链事实：`pub const` 仅接受不可变原始类型，数组常量集以零参函数承载——
/// 每次返回新表，语义=固定常量集；WI11 偏差登记。）
pub fn excluded_capture_headers() -> Array[String] {
  ["connection", "accept", "accept-encoding", "content-length"]
}

///|
/// RPC 自动传播头默认集（ApiConfigs CFG_RPC_PROPAGATE_HEADERS 默认值逐字：
/// nop-svc-route/nop-tags/nop-client-addr）。
pub fn propagate_headers() -> Array[String] {
  ["nop-svc-route", "nop-tags", "nop-client-addr"]
}

///|
/// RpcHeaders：ApiRequest.headers 载体投影（INV-R6）——String→String map
/// （上游 Map<String,Object> 的 HTTP 头实态收窄）。
#derive(Eq, Debug)
pub(all) struct RpcHeaders {
  entries : Map[String, String]
}

///|
pub fn RpcHeaders::new() -> RpcHeaders {
  { entries: {}, }
}

///|
pub fn RpcHeaders::get(self : RpcHeaders, name : String) -> String? {
  self.entries.get(name)
}

///|
pub fn RpcHeaders::set(
  self : RpcHeaders,
  name : String,
  value : String,
) -> Unit {
  self.entries[name] = value
}

///|
pub fn RpcHeaders::names(self : RpcHeaders) -> Array[String] {
  let names : Array[String] = []
  for name, _ in self.entries {
    names.push(name)
  }
  names
}

///|
/// capture_headers：HTTP 头捕获过滤（裁决③捕获链纯逻辑部分）——按
/// EXCLUDED_CAPTURE_HEADERS 排除，其余原样进入载体（authorization/x-access-token/
/// cookie 等全部转发实态）。
pub fn capture_headers(all : Map[String, String]) -> RpcHeaders {
  let headers = RpcHeaders::new()
  for name, value in all {
    let mut excluded = false
    for hit in excluded_capture_headers() {
      if name == hit {
        excluded = true
        break
      }
    }
    if !excluded {
      headers.set(name, value)
    }
  }
  headers
}
