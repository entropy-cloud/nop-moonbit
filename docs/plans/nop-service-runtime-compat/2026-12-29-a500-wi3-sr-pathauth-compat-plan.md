---
status: active
mission: nop-service-runtime-compat
work-item: WI3
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-a500-wi3-sr-pathauth-compat-plan 路径认证与登录/会话外部契约

> Source: `docs/roadmaps/nop-service-runtime-compat-roadmap.md` WI3；Owner: `docs/moonbit-guide/05-nop-platform/service-framework.md`
> Related: deps WI2 ✓ + data-service WI10 ✓ + parity WI1 ✓；Deliverable：路径认证/登录契约兼容证据 + 宿主边界声明。评审须对账已交付 WI1 装配面（nop-http/nop-boot faces）+ WI2 BizModel 执行语义（wire）+ data-service WI10 认证面（nop-auth 模型/判定——wire-not-rebuild）并锚上游实名文件。

## Current Baseline

- moon.work 64 members；service-runtime WI1 ✓（装配面）+ WI2 ✓（BizModel 执行语义——bizsem faces wire）；data-service WI10 ✓（nop-auth 用户/角色/三层权限模型与判定——wire-not-rebuild）；runner adapter ✓。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，`merge-base --is-ancestor`=true 祖先已验）。评审者逐文件实名锚定（path@commit）：
  - 路径判定族：`nop-service-framework/nop-biz-auth-core/src/main/java/io/nop/auth/core/filter/AuthFilterConfig.java` `isPublicPath` L167-192（判定序：publicPaths 通配命中→public；loginUrl `startsWith(path)` 预筛 + `?query` 剥离精确相等→public（非前缀放行）；authPaths 命中→非 public、优先于 defaultPublic；defaultPublic 回退）、`isServicePath` L159-165（同匹配器）、`servicePublic` 字段 L43/152-156；`nop-kernel/nop-commons/.../StringHelper.java` `matchSimplePattern` L2150（五形态通配，非正则）。
  - 登录/会话族：`filter` 同目录 `jwt/JwtHelper.java`（`toAuthToken` L67-77、`TOKEN_TYPE_REFRESH` L55、过期→`NopExpiredJwtException` L89-91/142、legacy key 宽限 L157、`genToken` claims 写入 L193-219）、`jwt/JwtAuthTokenProvider.java` L22（access/refresh/code 按用途分独立签名密钥 KID）、`login/AuthToken.java` L16-22（token/subject/sessionId/userName/expireAt/expireSeconds/claims 七面）、`login/AbstractLoginService.java` L48（`@cfg:nop.login.return-user-id|true`）；`nop-biz-auth-api/.../AuthApiConstants.java` L74-85（claims 键面 `preferred_username`/`sid`/`typ`/`realm_access`/`roles`）。
  - 密码策略族：`password/DefaultPasswordPolicy.java` L88（minLength 校验）；`IPasswordEncoder` + `BCrypt/SHA256/CompositePasswordEncoder`（编码器面）。
  - MFA/扫码声明族：`mfa/MfaLoginDecision.java` L22-33（三分支：null 放行 / `restricted` 受限签发 / challenge 分支携 `challengeToken`+`mfaType`）；`mfa/store/`（SmsCodeStore/EmailCodeStore/MfaChallengeStore + Local* 实现）+ `totp/TOTPAuthenticator`；`nop.auth.mfa.enabled` 开关（`nop-auth-service/.../login/LoginServiceImpl.java` L168）；扫码登录声明面：`LoginServiceImpl` + `TestScanLoginMfa`/`TestChannelScanBindLoginE2E`。
  - 配置开关族：`AuthCoreConfigs.java` L82-96（`nop.auth.site-map.support-debug`/`nop.auth.use-secure-cookie`/`nop.auth.trust-forwarded-tenant`/`nop.auth.use-user-id-for-audit-fields`）；`nop.auth.service-public` 缺省 false、显式 true=服务对象匿名放行（上游 `docs/dev-guide/auth/service-auth.md` L7/L26 `@cfg:` 绑定 `servicePublic`）。
- 封闭裁决（评审 iteration 1）：
  - ① 上游逐文件实名锚如上（含判定序、claims 键、开关键实名）。
  - ② DELIVERED vs DELTA（wire-not-rebuild，零重做）：WI1 装配面 `modules/nop-http` model 7 + transfer 15 = 22 测试块；WI2 bizsem `modules/nop-biz/src/bizsem` 14 测试块；data-service WI10 `modules/nop-auth/src/pathauth` 判定序/五形态通配 12 测试块（INV-A1/A2/A3 已锚上游）+ `src/acauth` 操作/数据判定 14 测试块（WI4 底座，本 WI 不动）。genuine residue（DELTA）=登录/会话契约面（Bearer/JWT claims/refresh/AuthToken 七面/密码策略/MFA·扫码声明）+ `nop.auth.service-public` 等开关缺省 vs 显式覆盖 fail-closed 投影 + 四类路径（登录/静态/文件/健康）声明投影（pathauth 现测覆盖判定序与通配，未逐类投影声明面）+ 宿主安全域边界行 + 契约证据测试族。
  - ③ 落位裁定：既有 `modules/nop-auth` 新增 `src/loginsess` 子包承载 DELTA 纯逻辑投影——上游宿主包即 `io.nop.auth.core`（nop-biz-auth-core），MoonBit 对应 module=nop-auth 且 pathauth 判定面已在彼处，判定/登录面同 module 内聚；`modules/nop-http` 保持 WI1 装配面零改动（不落 nop-http）。Phase 1 Targets 的「评审定模块」与 `moon-test-member`/`moon-info` 占位命令已按此实化。
  - ④ MFA/jwt-crypto/SSO 宿主边界行：真实 JWT 签发（KID/密钥管理）、密码学（BCrypt 等摘要计算）、SSO/OAuth、短信/邮件发送通道=宿主安全域，README fidelity 表显式登记；MoonBit 侧只投声明面（MfaLoginDecision 三分支、token 类型/claims 键面、策略阈值形）。
  - ⑤ 证据形：契约测试族（注入闭包先例形）+ RAW 尾行 + `check-test-counts` 新基线；MFA/扫码声明面「有则投、无则登记降级」记 README fidelity 表。
  - ⑥ 排除面：Non-Goals 确认——操作/数据权限（WI4，acauth 底座不动）、GraphQL auth 入口接线（api WI3 消费本 WI）、真实 JWT 签发/SSO/密码学（宿主）、WebSocket subscription；suite 单向 oracle 下新 case 扩容归 nop-parity-acceptance 流程。
  - ⑦ 工作量裁决：单一 work item 不拆分——DELTA 集中于 nop-auth 一模块一子包 + README/INV 更新，远低于拆分阈值，phases 1-2 两相就序。

## Goals

- 增量落位（评审对账后定 DELTA——WI1/WI2/data-service WI10 面零重做，wire 承接）：
  - 路径认证判定面：判定序（publicPaths/loginUrl/authPaths/defaultPublic）+通配匹配+四类路径（登录/静态/文件/健康）投影，按声明支持面。
  - 登录/会话契约面：Bearer/JWT claims/refresh token 声明面投影；密码策略声明面；MFA/两阶段/扫码=声明支持面登记（有则投、无则登记降级）。
  - 配置开关面：`nop.auth.service-public` 等键缺省 vs 显式覆盖行为投影（fail-closed）。
  - 宿主安全域边界：密码学/JWT 签发/SSO 显式登记（README fidelity 表）。
  - 证据：契约测试族（注入闭包先例形）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 操作/数据权限（WI4）；GraphQL auth 入口接线（api WI3 消费本 WI）；真实 JWT 签发/SSO/密码学（宿主）；WebSocket subscription。

## Task Route

- Type: `implementation`（路径认证/登录契约扩展；落位 `modules/nop-auth` `src/loginsess`，裁决③）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-auth && moon test --target all` |
| `moon-info` | `cd modules/nop-auth && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-service-runtime-compat/2026-12-29-a500-wi3-sr-pathauth-compat-plan.md` |

## Phase 1 — 契约扩展 + 证据 + 全树验证

Targets: 评审定模块, owner doc 状态同步, 本计划

- [x] Add: `modules/nop-auth` 新增 `src/loginsess` 登录/会话/配置开关投影（pathauth wire 复用不重做）+ 宿主边界行 + 证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。（新基线 2394/2337=2333+4/2339/2399=2397+2 均匀 +13 = loginsess 13 块；RAW 尾行见 `## Verification`）

Exit Criteria:

- [x] 契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-nsr3-1-1 exit=0 payload=acce04814dc42d873cd402aa9e624108f527f85df161a2a7f940953178fc2e82
- pass moon-check-all exec-nsr3-1-2 exit=0 payload=acce04814dc42d873cd402aa9e624108f527f85df161a2a7f940953178fc2e82
- pass moon-fmt exec-nsr3-1-3 exit=0 payload=acce04814dc42d873cd402aa9e624108f527f85df161a2a7f940953178fc2e82
- pass moon-test-all exec-nsr3-1-4 exit=0 payload=acce04814dc42d873cd402aa9e624108f527f85df161a2a7f940953178fc2e82
  - RAW 尾行：wasm `Total tests: 2394, passed: 2394, failed: 0.` · wasm-gc `Total tests: 2337, passed: 2333, failed: 0, unsupported: 4.` · js `Total tests: 2339, passed: 2339, failed: 0.` · native `Total tests: 2399, passed: 2397, failed: 0, unsupported: 2.`（对基线 2381/2324=2320+4/2326/2386=2384+2 均匀 +13 = loginsess 13 块；`node tools/check-test-counts.mjs 2394,2337,2339,2399` exit 0）
- pass moon-test-member exec-nsr3-1-5 exit=0 payload=acce04814dc42d873cd402aa9e624108f527f85df161a2a7f940953178fc2e82
  - 成员级 `cd modules/nop-auth && moon test --target all` 四后端全绿（pathauth 12 + acauth 14 + loginsess 13 ×4）
- pass moon-info exec-nsr3-1-6 exit=0 payload=acce04814dc42d873cd402aa9e624108f527f85df161a2a7f940953178fc2e82
  - `moon info` 后本执行者文件零 tracked diff（mbti gitignore 生成物再生幂等）
- pass age-docs exec-nsr3-1-7 exit=0 payload=acce04814dc42d873cd402aa9e624108f527f85df161a2a7f940953178fc2e82
  - `check-doc-references`/`check-doc-timeliness`/`check-docs-garbled --blocking` 均 exit 0
- pass plan-check exec-nsr3-1-8 exit=0 payload=acce04814dc42d873cd402aa9e624108f527f85df161a2a7f940953178fc2e82
  - `plan-status --check` exit 0（receipt integrity PASS；pending-reverify 预期：Phase 2 复审未启动）；`check-plan-receipt-format docs/plans/nop-service-runtime-compat` exit 0

- payload acce04814dc42d873cd402aa9e624108f527f85df161a2a7f940953178fc2e82 base=65a87acdd5adac46322c4ea1a913ed26ec9d387b paths=["docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/service-framework.md","docs/plans/nop-service-runtime-compat/2026-12-29-a500-wi3-sr-pathauth-compat-plan.md","modules/nop-auth/README.mbt.md","modules/nop-auth/moon.mod","modules/nop-auth/src/loginsess/README.mbt.md","modules/nop-auth/src/loginsess/loginsess.mbt","modules/nop-auth/src/loginsess/loginsess_wbtest.mbt","modules/nop-auth/src/loginsess/moon.pkg"]

## Independence Record

- Plan author: lead · Plan review: nsr3-plan-reviewer · Executor: nsr3-executor · 复审: nsr3-reverifier · Closure audit: nsr3-closure-auditor（互异、冷启动；与 nsr2/nsr1/ndb5/ndb4/napi2/napi1/norm7/norm6/neng6/nmod5/nmod4/nmod3/nmod2/nmod1/neng5/neng4/norm5/norm4/norm3/ndsl5/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-nsr3-2026-12-29-a500-wi3-sr-pathauth-compat-plan-1-02262570 to nsr3-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-nsr3-2026-12-29-a500-wi3-sr-pathauth-compat-plan-1-02262570
  （冷启动独立评审者亲写封闭裁决 ①–⑦ 入计划并就地修正：①上游逐文件实名锚钉定于 Current Baseline——路径判定族 AuthFilterConfig.java isPublicPath L167-192/isServicePath L159-165/servicePublic L43/152-156 + StringHelper.matchSimplePattern L2150，登录/会话族 JwtHelper.java L55/67-77/89-91/142/157/193-219 + JwtAuthTokenProvider.java L22 分 KID + AuthToken.java L16-22 七面 + AbstractLoginService.java L48 + AuthApiConstants.java L74-85 claims 键面，密码族 DefaultPasswordPolicy.java L88 + BCrypt/SHA256/Composite 编码器，MFA/扫码族 MfaLoginDecision.java L22-33 三分支 + mfa/store + TOTPAuthenticator + nop.auth.mfa.enabled（LoginServiceImpl L168）+ 扫码 TestScanLoginMfa/TestChannelScanBindLoginE2E，开关族 AuthCoreConfigs.java L82-96 + `nop.auth.service-public` 缺省 false 显式 true 匿名放行（service-auth.md L7/L26 @cfg 绑定）；探针 pin 祖先已验 `merge-base --is-ancestor`=true；②DELIVERED 对账（nop-http 22 测试块 + nop-biz bizsem 14 测试块 + nop-auth pathauth 12 测试块 + acauth 14 测试块 wire-not-rebuild）、residue=登录会话面/service-public fail-closed/四类路径声明投影/宿主边界行/证据族；③落位裁定=既有 `modules/nop-auth` 新增 `src/loginsess` 子包（上游 io.nop.auth.core 同源内聚），nop-http 零改动，`moon-test-member`/`moon-info` 占位符已实化为 nop-auth 成员级命令、Phase 1 Targets「评审定模块」已实化、标题 a400→a500 笔误已修；④宿主安全域行=JWT 签发/密码学/SSO/发送通道登记 README fidelity 表、声明面投影；⑤证据形=契约测试族注入闭包先例形 + RAW 尾行 + check-test-counts 新基线；⑥排除面确认（WI4/api WI3/宿主/WebSocket、suite 单向 oracle）；⑦工作量裁决=单一 work item 不拆分；标题/keys 与全部其他工作项 actor 前缀五-way 互异；Non-Goals/Verification placement note 保留。）

## Execution

- Executor: nsr3-executor
- 2026-12-29（Phase 1 冷启动执行）：落位遵封闭裁决——`modules/nop-auth` 新子包 `src/loginsess`（裁决③同源内聚，nop-http 零改动）；pathauth 12 块/acauth 14 块/WI1 22 块/WI2 bizsem 14 块零触碰（wire-not-rebuild）。上游 cite 全部亲验（READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，HEAD `bad8d7502b`，`merge-base --is-ancestor`=true）：JwtHelper（L55-57 TOKEN_TYPE 三值/L67-77 toAuthToken/L89-91+142 NopExpiredJwtException/L145-158+216-228 legacy 宽限/L193-219 genToken claims）、JwtAuthTokenProvider L22-24 KID 三值、AuthToken L16-22 七面+isExpired L67-69、AbstractLoginService L48 `@cfg:nop.login.return-user-id|true`、AuthApiConstants L74-85 claims 键五值、DefaultPasswordPolicy L88-125 判定序+StringHelper L4378-4381 字符集、MfaLoginDecision L22-33 三分支、LoginServiceImpl L168 mfa 门、ChannelTypeCodes L27-30 通道四值、AuthFilterConfig isServicePath L159-165/servicePublic L43/152-156、beans `auth-service.beans.xml` L268-330 默认路径声明 + L329 `@cfg:nop.auth.service-public|false` + service-auth.md L7/L26，逐文件实名读源。交付 = INV-LS1~LS10 面 + 13 注入闭包形契约块（TokenFace/claims/开关表显式注入）+ 包 README + module README additive（保真/降级 +5 宿主边界行）+ moon.mod description + owner doc §6 +loginsess 行 + log 一节。工具链事实登记：标注实参语法 `label=value`（`label~=..` 非法）、空 Map 须 `Map([])`（ambiguous `{}` deny-warn）、`now_ms` 标签化后调用点须带标签、`fn() raise E {…}` 效果注解必填。偏差：①plan Current Baseline `AuthCoreConfigs.java L82-96` 实探 L20-35（键名逐字一致，行号笔误按实态投影）；②四类路径 feature:on/off 门（quarkus-dev-public/download-file-public）声明登记、求值=宿主装载面；③Phase 2 复审未自签——归 nsr3-reverifier。


- 2026-12-29：复审 pass #reverify-nsr3-reverifier-1-d0c864a0（nsr3-reverifier 冷启动独立，零编辑）：裁决面逐项对照上游 pin 亲验源码全 pass（token/claims 逐字对齐 toAuthToken 逐序 sid→jti 回退+iat 缺失 fail-closed+gen_token_claims iss 缺省/exp/jti 非空守卫/aud+typ 条件挂载+签名=宿主 TokenFace 注入；KID 三值+未知→None；expiry 边界 expireAt<now 61000L false/61001L true+决策链逐序 KID 未命中/验签失败→EInvalidToken、过期→EExpiredJwt=NopExpiredJwtException 同位+legacy 宽限五负例；AuthToken 七面+sessionId 非空 fail-loud；return-user-id 缺省 true；claims 键五值逐字；密码判定序逐门+encoder kind 三值封闭 crypto=宿主；MFA 三分支闭集 Pass/Restricted/Challenge+enabled 门缺省 false+扫码通道封闭四值；service-public beans L329 @cfg 缺省 false 恒不放行/显式 true 才放行/非法字面量 EBadSwitchValue fail-closed/显式覆盖优先；四类路径 beans L268-330 wire pathauth::is_public_path 零重做；宿主 +5 行）；AuthCoreConfigs 偏差裁定成立（实探 L20-35 键名逐字，评审行号笔误，投影正确无需返工）；零触碰复点 22+14+12+14 原样；门禁复跑全 exit 0（2394/2337=2333+4/2339/2399=2397+2 逐位、成员 pathauth 12+acauth 14+loginsess 13×4、info 幂等、counts/log-order）；snapshot 零漂移 payload=d0c864a0e2cc02cb1605580fa32081162a00937791cbbaae5f0388794fba5a20 base=65a87ac；P3 仅记 plan L18 JwtHelper 路径笔误（实为 io/nop/auth/core/jwt/，锚行号内容无误）
## Closure
- dispatch audit #audit-nsr3-closure-auditor-1-acce0481 to nsr3-closure-auditor
- accepted #audit-nsr3-closure-auditor-1-acce0481: 2026-12-29 WI3 路径认证与登录/会话外部契约 冷启动独立收口审计 pass（nsr3-closure-auditor 冷启动零编辑，五方互异，HEAD 65a87ac）：snapshot 9 声明路径逐位复现 payload=acce04814dc42d873cd402aa9e624108f527f85df161a2a7f940953178fc2e82 base=65a87ac（与 coordinator 快照 bit-identical；d0c864a0 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行续期=本编辑）；实质抽检全 pass（parse_token_face L310-376 决策链 KID 分派→legacy 门五负例→验签→expiry EExpiredJwt=NopExpiredJwtException 同位→非 legacy iss/aud/typ fail-closed 对 JwtHelper L142-176 逐序；is_expired 边界 61000L false/61001L true；service_anonymous_allowed=service_public&&is_service_path 缺省 false 恒不放行+EBadSwitchValue+显式覆盖优先；MFA 三分支闭集+enabled 门缺省 false；gen_token_claims iss 缺省 nop/exp=iat+expire×1000/jti=sessionId 非空守卫；git diff 恰 9 声明路径零越界）；回执面 pass（8 pass 行语法/落位+RAW 尾行、复审回执 #reverify-nsr3-reverifier-1-d0c864a0、Draft pair 02262570 canonical、Executor 行前导 dash、Independence 五方互异与 35 前序全异、log WI3 节、plan-check exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn/scoped fmt(nop-auth)/age-docs 三检 exit 0、nop-auth js 2339/2339（含 loginsess 13）。roadmap WI3 勾选 post-commit（payload 外）。 payload=acce04814dc42d873cd402aa9e624108f527f85df161a2a7f940953178fc2e82 ownership=whole-files



## Deferred But Adjudicated

（操作/数据权限 → WI4；GraphQL 入口 → api WI3；JWT 签发/SSO/密码学 → 宿主；MFA 未声明部分 → 降级登记）
