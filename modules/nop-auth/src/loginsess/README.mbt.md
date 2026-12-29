# nop-auth/loginsess（WI3 nop-service-runtime-compat）

登录/会话外部契约**声明面**投影（封闭裁决③落位：module nop-auth 新增子包，与 pathauth
判定面同源内聚——上游宿主包 `io.nop.auth.core`）。真实 JWT 签发（KID/密钥管理）、密码学
（BCrypt/SHA256 摘要计算）、SSO/OAuth、短信/邮件发送通道 = **宿主安全域**（裁决④）；
本包零自有密码学、零 I/O。

## 上游探锚（pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，已验 HEAD 祖先）

| 面 | 上游实名锚 | 本包投影 |
| --- | --- | --- |
| 令牌用途/claims 键/KID | `JwtHelper.java` L55-57 + `AuthApiConstants.java` L74-85 + `JwtAuthTokenProvider.java` L22-24 | `TOKEN_TYPE_*`/`JWT_CLAIMS_*`/`KID_*` 常量逐字 + `kid_for_token_type` 分派（INV-LS1） |
| AuthToken 七面 | `login/AuthToken.java` L16-22 + `isExpired` L67-69 | `AuthToken` 七字段 + `is_expired(now)`（INV-LS2；sessionId 非空 fail-loud） |
| toAuthToken | `JwtHelper.java` L67-77 | `to_auth_token`：sid→jti 回退、expire_seconds=(exp-iat)/1000、preferred_username（INV-LS3） |
| parseToken 决策链 | `JwtHelper.java` L142-176（legacy 宽限 L145-158/216-228、`NopExpiredJwtException` L89-91/142） | `parse_token_face(TokenFace)`：KID 分派→legacy 门→验签→过期→iss/aud/typ 逐项 fail-closed（INV-LS4）；真实验签 = 宿主注入 |
| genToken claims 装配 | `JwtHelper.java` L193-219 | `gen_token_claims`：iss/sub/exp/iat/jti/preferred_username + aud/typ 条件挂载（INV-LS5）；签名/序列化 = 宿主 |
| return-user-id | `AbstractLoginService.java` L48 `@cfg:nop.login.return-user-id|true` | `AuthSwitches.return_user_id` 缺省 true（INV-LS6） |
| 配置开关族 | `AuthCoreConfigs.java` L20-35 + beans `auth-service.beans.xml` L329 `@cfg:nop.auth.service-public|false` + `docs/dev-guide/auth/service-auth.md` L7/L26 | `auth_switches` 显式覆盖 precedence + `cfg_switch` 非法字面量 `EBadSwitchValue` fail-closed（INV-LS6） |
| service 路径 | `AuthFilterConfig.java` `isServicePath` L159-165 + `servicePublic` L43/152-156 | `is_service_path` + `service_anonymous_allowed`（缺省 false 恒不放行，INV-LS7） |
| 密码策略 | `DefaultPasswordPolicy.java` L88-125 | `check_allowed_password` 判定序逐门 fail-loud（INV-LS8）+ `PasswordEncoderKind` 三值 kind 注册表（真实摘要 = 宿主） |
| MFA/扫码 | `MfaLoginDecision.java` L22-33 + `LoginServiceImpl.java` L168 `nop.auth.mfa.enabled` + `ChannelTypeCodes.java` L27-30 | `MfaLoginDecision` 三分支闭集 + `mfa_gate_enabled` 缺省 false + `scan_login_channels` 声明注册（INV-LS9；真实 TOTP/sms/email/OAuth = 宿主） |
| 四类路径声明 | beans `auth-service.beans.xml` L268-330 | `default_auth_declarations` 逐行 + `path_class_of`（登录/静态/文件/健康）+ `is_anonymous_allowed` wire `pathauth::is_public_path`（WI10 面零重做，INV-LS10） |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-auth && moon test --target all   # 成员级四后端
```

loginsess 13 test 块（INV-LS1~LS10 契约向量；注入闭包先例形——TokenFace/claims/开关表
全显式注入，零宿主依赖），四后端绿。宿主安全域边界见 module README 保真/降级表 WI3 行。
