# nop-auth

`entropy-cloud/nop-auth` 是 nop 平台 MoonBit 移植的三层权限判定纯逻辑面 module（WI10 nop-data-service + service-runtime WI3）：HTTP 路径认证判定序 + `*` 通配匹配（`pathauth`）、操作权限判定与数据权限投影到 nop-eql `Cond`（`acauth`）、登录/会话外部契约声明面（`loginsess`）、最小 User/Role 模型。JWT 签发（KID/密钥管理）/密码编码/TOTP/verifycode/session-id 生成 = 宿主（教义：零自有密码学/随机数）；SiteMap 提供者/装载/菜单过滤 = 宿主（判定核可移植）；SSO/OAuth、短信/邮件发送通道 = 宿主（WI3 裁决④）。

## Derivation（上游探锚 + 封闭裁决）

上游 pin：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（已验为 HEAD 祖先，ISS-0045 形）；`nop-service-framework/nop-biz-auth-core/src/main/java` 实探 **66 main java**。逐文件钉定（裁决①-⑤）：

- **① path-auth**（裁决①）：判定类 `io/nop/auth/core/filter/AuthFilterConfig.java`（方法 `isPublicPath` L167-192、`isServicePath` L159 同匹配器）。判定序实钉：publicPaths 逐条 `matchSimplePattern` 命中→public；loginUrl 特判（预筛 `loginUrl.startsWith(path)` 后，`?query` 剥离精确相等→public——**非前缀放行**）；authPaths 命中→**非** public（优先于 defaultPublic）；`defaultPublic=true`→public；否则 false。通配匹配器 = `nop-kernel/nop-commons/src/main/java/io/nop/commons/util/StringHelper.java` `matchSimplePattern`（L2150）：仅五形态——`xxx` 精确、`xxx*` 前缀、`*xxx` 后缀、`*xxx*` **子串包含（跨 `/`，非分段）**、裸 `*` 或 `**` 全匹配；**非正则**。null 串→false；空模式按代码行为走 equals 分支（与 javadoc「空模式 false」不符——**投影按代码实态**并注记）。
- **② action-auth**（裁决②）：`IActionAuthChecker.isPermitted(permission, ISecurityContext)`（nop-api-core）→ 交付实现 `nop-auth/nop-auth-service/.../auth/DefaultActionAuthChecker.java`（`CFG_AUTH_SKIP_CHECK_FOR_ADMIN` 开关命中 ROLE_ADMIN/ROLE_NOP_ADMIN 直放行后委托 L35-42）；集合判定核 = `sitemap/SiteMapProviderImpl.java` `containsRole` L274-287（required 含隐式 `ROLE_USER="user"`（`AuthCoreConstants.java` L17）→true；否则 ∩ 用户角色≠∅→true）+ `sitemap/SiteCacheData.java` `isPermitted` L79（permission→roles 集合、空集→false、`isUserInAnyRole` 委托）。SiteMap 的 DAO/装载/菜单过滤 = 宿主；纯集合判定 = 可移植锚。
- **③ data-auth**（裁决③）：`DefaultDataAuthChecker.java`（nop-auth-service）`isPermitted` L177-193：objAuth 缺→**允许**（return true）；`getFilter` L196-208：objAuth 缺→null、roleAuth 缺→抛 `ERR_AUTH_NO_DATA_AUTH`；角色选取 = `RoleDataAuthModel.compareTo`（priority 升序，`DataAuthModel.sort` L32-36）+ `ObjDataAuthModel.getRoleAuth` L29-39（升序遍历、首个角色命中即取、ROLE_USER 隐含 L41-47）；多角色谓词 `mergeFilter`/`generateFilter`（`RoleDataAuthModel.java` L39/L50-51）= FILTER_OP_AND 合并。上游附着 AST = XNode filter-bean 树（非 nop-eql Cond）→ **裁决：MoonBit 侧注入投影** `apply_data_auth(ctx, query) -> Query` 落 nop-eql `Select.where_cond`（谓词面契约 = 最小 (field, op, value)→`Cond::Compare`）；ORM/SQL 执行 = ISS-0009 域不触碰。
- **④ user/role 模型**（裁决④）：输入面 = `io/nop/api/core/auth/IUserContext`（userId/tenantId/`getRoles(): Set<String>`/isUserInRole/isUserInAnyRole——非 IUserModel DAO 实体）→ MoonBit 最小 `UserCtx{user_id, tenant_id, roles: Set[String]}` + `RoleDataAuth{role_ids, priority, predicates}` + `ResourceRoles{permission, role_ids}`；`AuthRoleModel`/`AuthRoleResourceModel` 等 `_gen` DSL 载体面不搬（装载=宿主）。
- **⑤ 教义宿主**（裁决⑤）：JWT 族/密码编码器族（BCrypt/SHA256/Composite/IPasswordPolicy）+ **totp/TOTPAuthenticator+Base32 + verifycode/IVerifyCodeGenerator + login/RandomSessionIdGenerator** 同为密码学/随机数宿主域（零自有密码学红线）；`AuthFilterConfig` 本体纯 config+纯函数可移植；`AuthHttpServerFilter`/`StateCookieHelper`/login/mfa store 族=宿主（编排）。
- **⑥ deps**（裁决⑥）：初版 import 按 owner 行（module map §6.4）= nop-core + nop-biz（+ nop-eql 谓词投影面）。**真实消费**：`extract_user_ctx` 从 nop-biz `ServiceContext{user,tenant,txn_depth,attrs}`（`core.mbt` INV-B1）提取 `UserCtx`（user_id/tenant_id 直取 + attrs `roles` 键读取），aauth/dataauth 入口签名取 `ServiceContext` 并内部提取；pathauth 纯函数不取 ctx（不构成消费）。

## 包布局（`source = "src"`）

- `pathauth/`：`AuthFilterConfig{public_paths, login_url, auth_paths, default_public}` + `is_public_path` 判定序 + `match_simple_pattern` 五形态通配（非正则、跨 `/`）。
- `acauth/`：`UserCtx`/`RoleDataAuth`/`ResourceRoles` + `extract_user_ctx`（nop-biz ServiceContext 提取）+ `is_action_permitted`（∩ 语义、隐式 ROLE_USER、admin-skip 开关）+ `apply_data_auth`（优先级排序投影到 nop-eql `Cond`；obj 缺→原样放行、无 roleAuth→`ENoDataAuth`）+ `AuthError` suberror（`ENoDataAuth`/`EUnknown`）。
- `loginsess/`（service-runtime WI3，封闭裁决③）：登录/会话外部契约**声明面**投影——令牌用途/KID/claims 键常量（`JwtHelper` L55-57 + `AuthApiConstants` L74-85 + `JwtAuthTokenProvider` L22-24）、`AuthToken` 七面（`AuthToken.java` L16-22）、`to_auth_token`/`parse_token_face`/`gen_token_claims`（`JwtHelper` L67-77/L142-176/L193-219——真实验签/签名 = 宿主注入）、配置开关面（`AuthCoreConfigs` L20-35 + `nop.auth.service-public` 缺省 false fail-closed + `nop.login.return-user-id` 缺省 true）、密码策略判定序（`DefaultPasswordPolicy` L88-125）+ 编码器 kind 注册表、MFA 三分支 + `nop.auth.mfa.enabled` 门 + 扫码通道声明注册、四类路径（登录/静态/文件/健康）声明投影 wire `pathauth::is_public_path`（判定序零重做）。

## 保真/降级表

| 上游面 | 本 module 形态 |
| --- | --- |
| `JwtHelper`/`JwtAuthTokenProvider`/`NopExpiredJwtException` | **宿主**（教义：零自有密码学） |
| 密码编码器族 `BCrypt`/`BCryptPasswordEncoder`/`SHA256PasswordEncoder`/`CompositePasswordEncoder`/`IPasswordEncoder`/`IPasswordPolicy`/`DefaultPasswordPolicy` | **宿主**（零自有密码学红线） |
| SHA256 摘要面 | **宿主**（同上） |
| 密码策略 `IPasswordPolicy`/`DefaultPasswordPolicy` | **宿主** |
| `totp/TOTPAuthenticator` + `Base32` | **宿主**（裁决⑤新增红线面） |
| `verifycode/IVerifyCodeGenerator` 族 | **宿主**（随机数红线） |
| `login/RandomSessionIdGenerator` | **宿主**（随机数红线） |
| JWT 签发面：KID 密钥表管理、HMAC-SHA256 签名/验签、legacy 令牌密钥、`SignedJWT` 序列化 | **宿主**（WI3 裁决④：零自有密码学；MoonBit 只投 `TokenFace`/claims 装配声明面） |
| SSO/OAuth 端点与通道（`nop-oauth`、`ChannelBindService` OAuth 网络边界） | **宿主**（WI3 裁决④/⑥；MoonBit 只投 `scan_login_channels` 声明注册） |
| 短信/邮件发送通道（`SmsCodeStore`/`EmailCodeStore` 发送侧） + `totp/TOTPAuthenticator` | **宿主**（WI3 裁决④；store 判定输入面不搬） |
| beans 装载/feature 门（`auth-service.beans.xml` 装配、`nop.auth.quarkus-dev-public`/`nop.auth.download-file-public` feature 求值） | **宿主**（WI3：MoonBit 投 `default_auth_declarations` 声明面，不装载） |
| 登录流程编排（`LoginServiceImpl` 会话/审计/ORM 面）、`AuthHttpServerFilter` 过滤器链 | **宿主**（Non-Goal） |
| SiteMap 提供者/DAO 装载/菜单过滤（`SiteMapProviderImpl` 装载面） | **宿主**（裁决②：判定核可移植） |
| `SiteCacheData` permission→roles 纯集合判定 + `containsRole` 隐式 ROLE_USER | `is_action_permitted` 纯函数（可移植锚） |
| `DefaultActionAuthChecker` admin-skip（`CFG_AUTH_SKIP_CHECK_FOR_ADMIN`，ROLE_ADMIN/`nop-admin`） | `is_action_permitted` 显式 `admin_skip: Bool` 参数（投影偏离：配置开关→参数） |
| `AuthFilterConfig.isPublicPath` 判定序 | `is_public_path` 逐序同构（publicPaths→loginUrl `?query` 剥离精确→authPaths 反判→defaultPublic） |
| `StringHelper.matchSimplePattern` 五形态 | `match_simple_pattern` 逐分支同构（`*xxx*` 跨 `/` 子串；空模式 equals 行为按代码实态注记） |
| `AuthHttpServerFilter`/`StateCookieHelper`/login/mfa store/cookie 面 | **宿主**（编排） |
| `DefaultDataAuthChecker.getFilter` XNode filter 树 | 注入投影 `apply_data_auth`→nop-eql `Cond`（裁决③；非 Cond 复用上游树） |
| `RoleDataAuthModel.generateFilter`/`mergeFilter`（FILTER_OP_AND 合并） | 多谓词 `Cond::And` 合成 + 与既有 `where_cond` AND 叠加 |
| `ObjDataAuthModel.getRoleAuth` priority 升序首中 + ROLE_USER 隐含 + when 条件 | `apply_data_auth` 升序排序首中；`when` 表达式条件面 = 宿主/后续（不投影） |
| ORM 集成执行（`DataAuthEntityFilterProvider` SQL 编译期注入） | **ISS-0009 域**（Non-Goal） |
| `IUserContext`（getRoles/isUserInAnyRole） | `UserCtx{user_id,tenant_id,roles}` 最小 struct |
| `AuthRoleModel`/`AuthRoleResourceModel` 等 `_gen` DSL 载体 | **不移植**（装载=宿主；裁决④） |
| 登录流程/扫码/MFA 编排、GraphQL 权限面 | **宿主**（Non-Goal） |
| nop-biz `ServiceContext` 提取 UserCtx | `extract_user_ctx`（user/tenant 直取 + attrs `roles` 键；真实消费，⑥不降级） |
| enable-action-auth 开关门（beans `@cfg:nop.auth.enable-action-auth\|false` + `SiteMapProviderImpl` L225-253 gate 分支 + `GraphQLEngine` L169/391 true+无 checker fail） | **`dataauth`**：`resolve_enable_action_auth` 缺省 false fail-closed + 显式覆盖 precedence + `gate_action_permitted`（off→跳过、on→wire acauth）+ `site_filter_applied`/`contains_role`（WI4 ①） |
| 数据库驱动权限（`CFG_AUTH_USE_DATA_AUTH_TABLE` + dao `NopAuthRoleDataAuth` + `mergeRoleAuth` L117-137） | **`dataauth`**：`RoleDataAuthRow` 宿主 DB 声明行（真实 DB 执行 = 宿主边界，WI4 裁决④不重造）→ roleIds csv→set/priority 缺省 100/filterConfig-whenConfig 保形 → `to_acauth_obj` 谓词注入闭包 wire 首中（WI4 ②） |
| 内置 action-auth/data-auth 模型资源（app/nop-auth-web 四资源） | **`dataauth`**：4 资源名/extends 链/维度闭集投影（50 权限闭集、delta 层 +3 SUBM/0 权限配对、`<objs/>` 空→obj 未登记 wire 放行；fail-closed 成员判定）（WI4 ③） |
| when/roleDecider/check（`DataAuthModel` L21-45 + `ObjDataAuthModel` L25-49） | **`dataauth`**：`role_auth_face`/`decide_dynamic_roles`/`pick_role_auth` 注入闭包确认面——when XPL 求值 = 宿主闭包（WI4 ④） |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-auth && moon test --target all   # 成员级四后端
```

pathauth 12 test（判定序矩阵 + 通配向量含 `*a*` 跨 `/` 子串）、acauth 14 test（操作判定矩阵 + 数据权限投影 + 提取路径）、loginsess 13 test（INV-LS1~LS10 登录/会话契约向量，WI3）、dataauth 12 test（INV-DA1~DA5 开关门/声明形/资源对账/动态角色面，WI4），四后端绿。`moon check --deny-warn` / `moon fmt --check` / `moon info` 随 workspace 门禁执行。
