# nop-credential

`entropy-cloud/nop-credential` 是 nop 平台 MoonBit 移植的凭证模型/授权判定纯逻辑
core module（NopCredential 15 字段闭面 + 三个附属实体字段面 + CredentialOwnership
授权判定纯函数 + CredentialType 类型面 + saveCredential 纯校验面 + grant 拒绝/
单条访问 fail-closed 决策规则 + CredentialError 错误面）：上游
`nop-credential/`（6 maven 子模块 api/app/dao/kms-vault/service/web + deploy/pom，
main java 46：api 9 / app 1 / dao 14 / kms-vault 2 / service 20 / web 0，不含测试）
可移植面为闭裁决圈定的纯模型/纯判定/纯校验面
（`docs/plans/nop-engines-formats/2026-12-28-4200-wi18-nop-credential-plan.md`
Closed Adjudication (a)-(e)），其余为宿主面。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-credential@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，为上游 HEAD `c2f1d097` 祖先，本执行 `git merge-base --is-ancestor`
亲验）。逐文件探针钉定：

| 探针文件 | 圈定面 |
| --- | --- |
| `nop-credential/nop-credential-dao/src/main/java/io/nop/credential/dao/entity/_gen/_NopCredential.java` | 15 字段闭面 PROP_ID 1-15（(a)；实测上游另有 remark(16)/scope(17)/ownerId(18) 超闭面，见关键发现③） |
| `.../_gen/_NopCredentialAuth.java` | 5 字段面 L25-52：authId PK/credentialId/roleId/createTime/createdBy + ref credential（(a)） |
| `.../_gen/_NopCredentialUsage.java` | 4 字段面 L25-45：usageId PK/credentialId/consumerRef/createTime（(a)） |
| `.../_gen/_NopCredentialOauthState.java` | 7 字段面 L25-49：state PK/credentialId/userId/expireAt/consumed/createTime/createdBy——仅字段面，生命周期=宿主 OAuth 流程（(a)） |
| `nop-credential-service/src/main/java/io/nop/credential/service/CredentialOwnership.java` | 134L 判定纯面：isValidScope L36-38 / isUserScope L43-44（NULL≡system）/ hasLoginUser L48-49 / isAdmin L58-64 / adminRoles L69-81 / isOwner L91-92 / canSee L94-101 / writeDenialReason L107-121 / normalizeEmptyToNull L122-124 / adminRolesAsString L131-133（(b)） |
| `nop-credential-api/src/main/java/io/nop/credential/api/registry/CredentialType.java` | 242L 类型面：AUTH_TYPE_* L29-32 / OAUTH_RESERVED_FIELD_NAMES L38-40 / isOauth2Type L112 / OAuth2Metadata refreshWindowSeconds L134 / CredentialField L172-241（(b)） |
| `nop-credential-service/src/main/java/io/nop/credential/service/entity/NopCredentialBizModel.java` | saveCredential 输入规则 L190-215（typeName fail-closed L195-198/name L201-204/fields L206-209/scope 归一+isValidScope L211-217/保留字段拒绝 L219-230）+ status 缺省 "enabled" L333-334 + typeList 保留字段过滤 L155-171（L576 filter 行）+ 单条访问 fail-closed requireVisibleForSingleAccess L518+（(b)(c)） |
| `nop-credential-service/src/main/java/io/nop/credential/service/entity/NopCredentialAuthBizModel.java` | grant 拒绝规则 requireGrantableCredential L183-187：缺行 NOT_FOUND / delFlag 删除 EDeleted / user scope → ERR_CREDENTIAL_AUTH_NOT_SYSTEM_SCOPE（(b)） |
| `nop-credential-service/src/main/java/io/nop/credential/crypto/CredentialErrors.java` | 错误码闭面（ERR_CREDENTIAL_UNKNOWN_TYPE/NAME_REQUIRED/FIELDS_REQUIRED/INVALID_SCOPE/RESERVED_FIELD_INPUT/OWNER_REQUIRED/OWNERSHIP_IMMUTABLE/AUTH_NOT_SYSTEM_SCOPE/NOT_FOUND/DELETED；NopCredentialErrors.java 为空接口，码实居此）（(c)） |
| `nop-credential-api/src/main/java/io/nop/credential/api/CredentialData.java` | 53L POJO：typeName(可选, W16-impl additive)+fields，null→emptyMap（(a)） |
| `nop-credential-api/src/main/java/io/nop/credential/api/MaskedCredential.java` | 30L POJO：masked fields，null→emptyMap（(a)） |
| `nop-credential-api/src/main/java/io/nop/credential/api/TestResult.java` | 41L POJO：success/message/testedAt（(a)） |

**关键发现（闭裁决逐项）**：

- **① 归属判定全部为「注入参数下的纯函数」**（(b)）：上游读
  `IUserContext`（接口参数）与 `CredentialConfigs.CFG_CREDENTIAL_ADMIN_ROLES`
  CSV（宿主配置）；本面以 `UserContext`（user_id+roles）与 admin-roles 数组
  作注入参数——`parse_admin_roles` 承载 L69-81 CSV→trim→去空→去重（保首现序）
  纯投影，配置读取本身=宿主。
- **② NULL scope ≡ system（W11 语义裁定）**：`is_user_scope(None)`=false、
  `can_see`/`write_denial_reason` 对 NULL scope 按 system 级处理（无登录态
  system 写=内部调用放行，phase-1 行为）；但 `is_valid_scope(None)`=false——
  显式非法值校验与「存量 NULL 视同 system」两语义并存（L36-38 vs L43-44）。
- **③ 上游字段面超闭裁决 15 字段闭集**：pinned commit 的 `_NopCredential`
  实测另带 remark(PROP_ID 16)/scope(17)/ownerId(18)（W11 演进）；裁决闭面取
  15 字段（usageScope PROP 7 与 scope 17 是两个字段），scope/ownerId 由归属
  判定面以参数承载，三 prop 不入模型面——README/关键发现登记。
- **④ 单条访问不可见 → NOT_FOUND fail-closed**（L518+）：不可见（含不存在）
  一律归一 `ERR_CREDENTIAL_NOT_FOUND`，绝不返回可见性专属错误码——存在性
  oracle 防护（provider 归属错误码不泄露行存在性）；本面
  `check_single_access_visible` 承载该规则（注入 exists/scope/owner/ctx/
  admin_roles）。
- **⑤ grant 仅限 system 级**（NopCredentialAuthBizModel L183-187）：
  缺行→NOT_FOUND、delFlag≠0→EDeleted（fail-closed）、user scope→
  EAuthNotSystemScope——`check_grantable` 承载；dao 点查=宿主。

**保真面（单包 `src/model`）**：15+5+4+7 字段闭面 ×4 实体 + api POJO ×3 +
归属判定纯函数 ×9（含 CSV 解析/字符串化）+ 类型面（AUTH_TYPE 闭域/保留字段
闭集 5/oauth2 判定/refreshWindowSeconds/CredentialField/OAuth2Metadata）+
save 校验五序 + status 缺省 + 可见字段过滤 + grant/单条访问两决策规则 +
CredentialError 十变体。

**降级/宿主面**：

| 面 | 处置 |
| --- | --- |
| OAuth 流程（OAuthFlowService/OAuthTokenClient/OAuthTokenResponse/NopCredentialOauthStateStore/CredentialOAuthApiBizModel） | 宿主（(e)；oauth-state 仅字段面入保真表） |
| 令牌签发/加密/KMS（CredentialCipher/DefaultCredentialKeyProvider/api crypto ICredentialKeyProvider/kms-vault 2 java） | 宿主（(e)；data 字段仅密文 blob 文本投影） |
| 存储/dao（entity/_gen 机制面/DynamicOrmEntity/PROP_NAME_TO_NAME/orm xml/QueryBean/DaoConstants） | 宿主 ORM——仅取字段闭面（(e)） |
| 注册表加载与配置（CredentialConfigs/NopCredentialConfigs/DefaultCredentialTypeRegistry *.credential-type.xml） | 宿主——类型面 POJO 可移植，加载不可；admin-roles CSV 作注入参数 |
| 服务编排（CredentialProviderImpl/CredentialMigrationSupportImpl/BizModel dao 写/归属不可变存量比对/加密写遍/setData(null) 明文边界） | 宿主（(e)） |
| web/dao/app/service 机制面 | 宿主（web main java=0，app 仅 NopCredentialApplication 启动类） |
| saveCredential 存量行归属不可变判定（ERR_CREDENTIAL_OWNERSHIP_IMMUTABLE） | 码入错误面，比对本体=宿主（依赖存量行读取，计划 (c) 载变体不载规则本体） |
| ERR_CREDENTIAL_ADMIN_REQUIRED / ERR_CREDENTIAL_OWNER_NOT_ALLOWED（CredentialErrors L208/L222） | **两码未入十变体闭面**——W11 创建路径归属强制（admin-required 校验/owner 强制落登录用户）裁定切宿主编排（需 dao 行读写），与已移植注入式判定（can_see/check_grantable）不同层；EOwnerRequired/EOwnershipImmutable 零模块内生产者即此因 | 明示裁切（WI21 F-2 勘误落地；原「闭面」表述不准确，以本行为准） |
| ERR_CREDENTIAL_OWNER_REQUIRED（user 级创建无登录态拒绝） | 码入错误面；创建路径用户/owner 强制规则本体=宿主编排（注入 hasLogin 已可在宿主组装） |
| ErrorCode .param() 参数机制 | 消息文本载荷折叠（README/错误注释载逐变体映射） |
| TestResult Timestamp | epoch-millis Int64? 投影 |
| WI5 DELTA 残留：OAuth 流程全量（OAuthFlowService/OAuthTokenClient）；KMS/vault | 本 WI 增 NopCredentialAuth 授权判定面块（grant 链序 + 无登录 fail-closed）；OAuth = 宿主边界声明行不落测试 | 宿主 |

**零 import（闭裁决 (d)）**：moon.mod 按 owner 行（module map §6.5）声明
nop-core，包级实测零消费——WI11「声明未消费」口径登记（先例
WI12/WI13/WI14/WI15/WI16/WI17）。
