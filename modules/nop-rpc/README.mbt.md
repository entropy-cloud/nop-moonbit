# nop-rpc

`entropy-cloud/nop-rpc` 是 nop 平台 MoonBit 移植的 RPC 三层调用模型纯逻辑面 module：类型化 `RpcService`/`RpcInvoker` 契约、`/px/` 组合路径规则与合法性校验、RPC token 载体投影（WI11 nop-data-service）。

## Derivation（上游探锚 + 锚修正）

- 上游 pin：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（本执行实测 `git merge-base --is-ancestor` 对 HEAD `05964ca2c9…` 通过，ISS-0045 形）。
- **锚修正（Closed Adjudication ①，评审实探，执行者复核成立）**：原计划锚 `nop-network/nop-rpc-api` 在 pin 处**仅 1 个测试文件**（`src/test/java/io/nop/rpc/api/TestContextBinderTracePropagation.java`，无 main core 面）；真实契约面 = `nop-kernel/nop-api-core/src/main/java/io/nop/api/core/rpc/`（IRpcService.java / IRpcServiceInvoker.java / IRpcCall.java / IRpcServiceInterceptor.java / IRpcServiceInvocation.java / IRpcServiceLocator.java，实探 6 文件）；`/px/` 校验面 = `nop-cluster/nop-rpc-cluster/src/main/java/io/nop/rpc/cluster/ClusterRpcServiceInvoker.java`（isAllowedService L107-112 逐文件对读）。`IRpcInvoker` 已正名 **IRpcServiceInvoker**。
- 逐文件对读：`IRpcService.java`（callAsync + javadoc "ApiResponse 保证不为 null、失败经 future 抛异常"）、`IRpcServiceInvoker.java`（invokeAsync 双参 + default getRpcService 闭包降维）、`ApiMessage.java` L27-54（headers Map<String,Object>）、`ApiRequest.java` L39 withHeaders / L130 getHeaders 复制、`ApiConfigs.java` L81-84（CFG_RPC_PROPAGATE_HEADERS 默认 nop-svc-route/nop-tags/nop-client-addr，经 ApiConstants L109/L119/L156 实测逐字）、`GraphQLConstants.java` L110（OBJ_ACTION_SEPARATOR="```__```"）、docs-for-ai `rpc-and-distributed-rpc.md` L193-213（headers 捕获链排除 connection/accept/accept-encoding/content-length 实文）。

## 包布局（`source = "src"`）

- `core/`（INV-R1~R6 见 `core.mbt` 头注）：`RpcService` trait（callAsync 同步 raise 投影）/`RpcInvoker`（serviceName 发现路由注册表 + invoke 双参解析序）/`split_pxy_path`（`/px/{service}/{op}` 组合规则）/`validate_service_name`（白名单语义）/`validate_op_name`（`{bizObj}__{method}` 形校验）/`RpcHeaders` + `capture_headers` + 传播/排除常量集/`RpcError` suberror。

## 保真/降级表

| 上游面 | 本 module 形态 |
| --- | --- |
| `IRpcService.callAsync(serviceMethod, ApiRequest, ICancelToken)` | `RpcService::call(op, req: Bytes)` 同步 raise（**投影偏离**：typed `RpcError` 收窄，guide §6 映射行为裸 `raise`；异步 CompletionStage=宿主） |
| `IRpcServiceInvoker extends IRpcServiceLocator`（invokeAsync + default getRpcService 降维） | `RpcInvoker` 注册表（register_service/invoke）；双参路由逐序同构（INV-R2） |
| 目标端 op 注册解析（schemaLoader 未命中 → ERR_GRAPHQL_*） | **宿主**——invoker 仅做 `{bizObj}__{method}` 形校验，未命中由目标 service 决定 |
| `ClusterRpcServiceInvoker.isAllowedService`（L107-112） | `validate_service_name`：空表=deny-all / 裸 `*`=allow-all / 逐项精确；**无通配匹配**（非 matchSimplePattern 语义） |
| `nop.rpc.proxy.allowed-service-names` 配置装配 | **宿主**（白名单判定纯函数本侧可投影） |
| `/px/` HTTP 入口（GraphQLWebService.runProxy） | **宿主**；`split_pxy_path` = 其纯逻辑组合规则面 |
| HTTP 传输（HttpRpcService/netty/vertx）、服务发现与集群路由（ClusterRpcClient/BroadcastRpcClient/Nacos）、异步架构、AopRpcService/CancellableRpcClient 装饰族、nopProxyRpcServiceInvoker 装配 | **宿主**（Non-Goal） |
| token 签发与密码学校验 | **宿主安全域**（Non-Goal） |
| `ApiRequest.headers` 载体（Map<String,Object>） | `RpcHeaders` String→String 纯 struct（HTTP 头实态收窄） |
| headers 捕获链（排除 connection/accept/accept-encoding/content-length） | `capture_headers` + `excluded_capture_headers()` 常量集（**工具链**：`pub const` 仅原始类型，数组常量以零参函数承载，每次新表） |
| `nop.rpc.propagate-headers` 默认三头 | `propagate_headers()` 常量集逐字（nop-svc-route/nop-tags/nop-client-addr） |
| IContext 传播（nop-locale/nop-timezone/nop-tenant） | 辅助面=宿主；透传不依赖（裁决③实文） |
| 序列化格式（ApiRequest↔Bytes 真实编解码） | **注入域**（nop-engines-formats/nop-codec，Non-Goal） |
| deps：module map §6.4 规划 nop-core/nop-serialization | **初版 import = nop-core 单依赖**（裁决④；nop-serialization/nop-biz 声明未消费——api-core 契约面无 ServiceContext 接触点，WI8/WI9 先例形偏离登记，module map §6.4 行注明）；**包级实际零 import**（纯逻辑自足，nop-core 为声明依赖） |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-rpc && moon test --target all    # 成员级四后端
```

包级 16 test 块（core_wbtest.mbt），四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
