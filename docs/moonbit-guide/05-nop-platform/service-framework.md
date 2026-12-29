# 服务框架：BizModel、GraphQL、网关与权限

> 何时读我：要理解 Nop 的服务层（BizModel/GraphQL/REST）、移植权限模型、或判断哪些服务层能力在 MoonBit 里可复用时。
> 证据：`~/app/nop-entropy/nop-service-framework/`、`~/app/nop-entropy/nop-auth/`、`~/app/nop-entropy/docs-for-ai/02-core-guides/{service-layer,auth-and-permissions,tenant-model}.md`。`[S]` 官方文档/源码。

## 1. 模块地图

| 模块 | 职责 | MoonBit 相关性 |
| --- | --- | --- |
| `nop-service-framework/nop-biz` | BizModel 基类、`CrudBizModel`、`ICrudBiz`、`IServiceContext` | 中–高（接口与执行器） |
| `nop-service-framework/nop-graphql` | GraphQL 执行器、selection 处理 | 中（执行器可移植） |
| `nop-service-framework/nop-gateway` | API 网关 | 低（宿主） |
| `nop-service-framework/nop-biz-auth-*` | BizModel 权限集成 | 中（策略可移植） |
| `nop-service-framework/nop-biz-file-core` | 文件服务 | 低 |
| `nop-auth/*`（api/codegen/dao/meta/service/sso/web/app） | 用户、角色、权限、SSO、菜单 | 中（模型与判定逻辑） |
| `nop-oauth` | OAuth | 低（宿主） |

## 2. BizModel：Nop 的服务层

`service-layer.md` 的核心 `[S]`：

- 业务服务由 `BizModel` + `I*Biz` 接口承担，而不是 Spring 的 `*Service`/`*Controller`。
- 方法用 `@BizQuery` / `@BizMutation` / `@BizAction` 标记；`I*Biz` 是能力清单，必须与实现同步。
- `CrudBizModel<T extends IOrmEntity>` 提供 `get/save/update/delete/findPage` 等标准方法；自定义方法不能与标准方法重名。
- 方法签名以 `IServiceContext context` 结尾；它承载用户身份、数据权限、缓存、事务上下文。
- `@BizMutation` 默认包事务；`@SingleSession` 用于非 BizModel 场景。
- 返回实体优先；GraphQL 按 selection 取字段，xmeta 控制可见性。
- 参数 1–5 个用 `@Name`，更多用 `@RequestBean` DTO。

## 3. 三层权限

`auth-and-permissions.md` 的默认结论 `[S]`：

| 层 | 控制点 | 默认 |
| --- | --- | --- |
| HTTP 路径认证 | `nopAuthFilterConfig` bean | 静态资源公开（`defaultPublic=true`） |
| 操作权限 | `nopActionAuthChecker` | 关闭（`nop.auth.enable-action-auth=false`） |
| 数据权限 | `nopDataAuthChecker` | 自动附加到查询条件 |

路径判定顺序：`publicPaths` → `loginUrl` → `authPaths` → `defaultPublic`。模式是 `*` 通配（不是正则）：

| 模式 | 含义 |
| --- | --- |
| `/graphql*` | GraphQL 端点（需认证） |
| `/r/*` | REST（BizModel 方法） |
| `/p/*` | 指定 contentType 的内容 |
| `/f/*` | 文件上传下载 |
| `/jsonrpc` | JSON-RPC |
| `/px/*` | 分布式服务代理 |
| `/r/LoginApi_*` | 登录（公开） |
| `/q/health*`、`/q/metrics*` | 健康/指标（公开） |

`defaultPublic=true` 是为了让前端静态资源无需登录即可加载。开发时可用 `-Dnop.auth.service-public=true` 跳过认证。

## 4. GraphQL

- BizModel 的 action 通过 GraphQL 暴露；xmeta 定义对象字段；selection 决定返回字段。
- GraphQL 执行器（解析 + 校验 + 字段选择 + 调用 BizModel）是纯逻辑，**可移植**。
- HTTP/WebSocket 宿主、会话、CSRF 等是 JVM 宿主，**不可移植**。
- 请求语义契约投影（schema/introspection 面 = `modules/nop-graphql-schema/src/schema`；请求解析/校验/执行面 = `modules/nop-graphql-exec`）：请求信封 bean（operationName/query/variables）+ 单 operation 文档强制（`ERR_GRAPHQL_DOC_OPERATION_SIZE_NOT_ONE`，上游 `GraphQLEngine.parseOperationFromText` 语义——spec 多 operation 选择器不实现，钉上游）+ operationName 未知 → `ERR_GRAPHQL_UNKNOWN_OPERATION`；querydoc 面 = 变量定义（defaults）/别名/命名 fragment（展开 + cycle 防护 + 链深≤maxDepth）/`@skip`/`@include`/`@Exclude` 消费投影，inline fragment 维持显式拒（上游 `GraphQLDocumentParser` 同路径）；mutation 顶层串行链完成序 = 文档序（上游 `GraphQLExecutor` thenCompose 链形）、query 并行发起声明；参数强制 `FIELD_NULL_ARG`/`FIELD_EMPTY_ARG`；响应信封 extensions 承载 `nop-status`/`nop-error-code`（`ApiConstants` 键面）+ errors `locations`；多租户/auth/tx 副作用与 subscription = api WI3 边界。

## 5. 多租户

`tenant-model.md`：租户是查询过滤维度之一，与数据权限、逻辑删除并列。MoonBit 侧应把它建模为显式的查询上下文（`QueryContext { tenant_id, user_id, ... }`）而不是隐式切面。

## 6. MoonBit 映射

| Java/Nop | MoonBit |
| --- | --- |
| `@BizQuery` 注解 | 显式函数 + action 注册表 `enum Action { Query; Mutation; ... }` |
| `I*Biz` 接口 | `trait OrderBiz { ... }` |
| `CrudBizModel` 泛型基类 | 泛型 struct + 方法，或 trait 默认实现 |
| `IServiceContext` | `struct ServiceContext { user; tenant; txn; cache }` |
| 动态代理 + 注解路由 | `Map[String, Handler]` 显式注册 |
| 数据权限 AOP | `fn apply_data_auth(ctx, query) -> Query` |
| HTTP 路径认证 | 纯函数 `fn is_public(path, config) -> Bool`（可测试） |
| xmeta 字段可见性 | `fn visible_fields(meta, user) -> Set[String]` |
| GraphQL 执行器 | 解析 + AST + 执行器（可移植） |
| `xbiz.xdef` BizModel 模型面 | `modules/nop-biz-model`（BizModel/BizActionModel/BizLoaderModel 结构/语义投影：必需/缺省/唯一面 + auth 声明面 + bo: 内置动作声明面 + GraphQL 操作投影（内部 action 注册不投影）+ `x:extends` wire-only 解析；inventory `xbiz` family 912/912 闭包守卫 `nop-compat/tools/check-xbiz-closure.mjs`；运行时执行/auth 强制=service-runtime WI2/WI4 边界，本 module 只投影模型契约） |
| BizModel 执行语义（注解分族/标准方法重名约束/1–5 参数与 `@RequestBean`/返回形/`@BizLoader`/`bo:` 动作/`{bizObj}__{method}` operationName/`@query:` 取数前缀/BizObject 三态注册解析序/统一后处理/xmeta selection 裁剪与 dict `_label`） | `modules/nop-biz` `src/bizsem/`（执行语义契约投影；注解分族=显式 `SemKind` 注册表 + 可观察 face；三态解析序/xmeta 路径序经 `SemEnv` 注入 trait，VFS/DataLoader=宿主；auth 只投影声明面，数据权限 enforcement=service-runtime WI4；传输层/页面模板层不做） |
| 登录/会话外部契约（Bearer/JWT 令牌用途 typ + KID 分派 + claims 键面 `preferred_username`/`sid`/`typ`/`realm_access`/`roles`、`AuthToken` 七面、`toAuthToken`/`parseToken` 决策链含 legacy 宽限与 `NopExpiredJwtException`、`genToken` claims 装配、密码策略判定序 + 编码器 kind 注册表、MFA 三分支 + `nop.auth.mfa.enabled` 门 + 扫码通道声明、`nop.auth.service-public`/`AuthCoreConfigs` 开关缺省 vs 显式覆盖 fail-closed、四类路径（登录/静态/文件/健康）声明投影） | `modules/nop-auth` `src/loginsess/`（声明面投影；真实 JWT 签发（KID/密钥管理）/密码学摘要/SSO-OAuth/sms-email 发送通道 = 宿主安全域（fidelity 表登记）；路径判定 wire `src/pathauth` 零重做） |
| 操作权限门 + 数据库驱动权限 + 内置模型资源对账（beans `@cfg:nop.auth.enable-action-auth|false` 缺省门 + 显式覆盖 precedence + SiteMap 过滤门面、`mergeRoleAuth` 数据库驱动声明形（roleIds csv→set/priority 缺省 100/filterConfig-whenConfig 保形）、内置 action-auth/data-auth 四资源闭集（50 权限维度 + delta 层配对）、when/roleDecider/check 面确认） | `modules/nop-auth` `src/dataauth/`（DELTA 投影，判定核 wire `src/acauth` 零重做；真实 DB 执行/XNode-XPL 求值/beans 装载 = 宿主） |

## 7. 可移植性结论

| 部分 | 结论 |
| --- | --- |
| 路径匹配/公开路径判定 | ✅ 纯函数 |
| 数据权限/租户/逻辑删除的查询谓词 | ✅ 若查询 AST 在 MoonBit 侧 |
| GraphQL 解析与执行 | ✅ 可移植 |
| BizModel 接口与 action 路由模型 | ✅ 可移植（用 trait/注册表） |
| HTTP 服务器、会话、CSRF、过滤器链 | ❌ 宿主 |
| Spring/Quarkus 集成、SSO/OAuth 端点 | ❌ 宿主 |
| 动态代理/注解切面 | ❌ 无运行期反射 |

## 8. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 照搬注解切面 | 显式注册表 + 包装函数 |
| 把权限检查藏在代理里 | 显式 `check_*` 函数 |
| 在 MoonBit 里写 HTTP 服务器 | 交给宿主，MoonBit 只做纯逻辑 |
| 忽略 `context` 透传 | 显式传 `ServiceContext` |
| 认为 `defaultPublic=true` 是安全默认 | 它是静态资源的需要，敏感路径必须显式 `authPaths` |
| 把 xmeta 可见性当装饰 | 实体返回前显式裁剪字段 |

## 9. 证据

- `~/app/nop-entropy/nop-service-framework/{nop-biz,nop-graphql,nop-gateway,nop-biz-auth-*}`
- `~/app/nop-entropy/nop-auth/`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/{service-layer,auth-and-permissions,tenant-model}.md`
- 持久化与事务：`persistence-and-orm.md`
