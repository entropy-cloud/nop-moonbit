---
status: active
mission: nop-engines-formats
work-item: WI18
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-28-4200-wi18-nop-credential-plan nop-credential module（凭证模型/授权判定——纯逻辑面，OAuth 流程/存储宿主）

> Source: `docs/roadmaps/nop-engines-formats-roadmap.md` WI18；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5（deps nop-core）；Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`
> Related: deps WI11 ✓ + nop-first-batch WI4（nop-core ✓）；moon.work 第 54 member。上游 46 main java。

## Current Baseline

- moon.work 53 members；WI1-17 交付。
- 上游只读探针锚（实 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为 HEAD 祖先（HEAD `c2f1d097`），ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-credential/`（46 main java，不含测试；评审者探明 core 面：凭证模型（_gen 模板）/授权判定语义（scope/过期/类型判定纯函数）——逐文件引用，闭裁决见文末 `## Closed Adjudication`）。

## Goals

- 新 module `modules/nop-credential/`（moon.mod §4.4，import 按裁决），子包划分（评审后定稿，1-2 包）：
  - 凭证模型闭面（_gen 模板）+ 授权判定纯函数（scope 匹配/过期判定/类型面）+ 校验 + 错误面。OAuth 流程/令牌签发/存储=宿主。
- 发布要件：INV、README + module README（保真/降级表：OAuth 流程=宿主；令牌签发/加密=宿主；存储=宿主；web/dao/app/service=宿主）、`moon info` mbti；moon.work 第 54 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；探针钉 path@commit。

## Non-Goals

- OAuth 流程（宿主）；令牌签发/加密（宿主）；存储（宿主）；web/dao/app/service（宿主）。

## Task Route

- Type: `implementation`（新 module：凭证模型与授权判定纯逻辑）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-credential && moon test --target all` |
| `moon-info` | `cd modules/nop-credential && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engines-formats/2026-12-28-4200-wi18-nop-credential-plan.md` |

## Phase 1 — 模型/判定包 + 全树验证

Targets: `modules/nop-credential/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + moon.work 第 54 member + 凭证模型闭面 + 授权判定纯函数 + 校验 + 错误面 + README/INV + mbti + 测试。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 模型包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游模型/判定语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-nef18-1-1 exit=0 payload=a40954be4fba075146e9bc637520df6034d08132239accc72b7d2a0e1fb06393
- pass moon-check-all exec-nef18-1-2 exit=0 payload=a40954be4fba075146e9bc637520df6034d08132239accc72b7d2a0e1fb06393
- pass moon-fmt exec-nef18-1-3 exit=0 payload=a40954be4fba075146e9bc637520df6034d08132239accc72b7d2a0e1fb06393
- pass moon-test-all exec-nef18-1-4 exit=0 payload=a40954be4fba075146e9bc637520df6034d08132239accc72b7d2a0e1fb06393
- pass moon-test-member exec-nef18-1-5 exit=0 payload=a40954be4fba075146e9bc637520df6034d08132239accc72b7d2a0e1fb06393
- pass moon-info exec-nef18-1-6 exit=0 payload=a40954be4fba075146e9bc637520df6034d08132239accc72b7d2a0e1fb06393
- pass age-docs exec-nef18-1-7 exit=0 payload=a40954be4fba075146e9bc637520df6034d08132239accc72b7d2a0e1fb06393
- pass plan-check exec-nef18-1-8 exit=0 payload=a40954be4fba075146e9bc637520df6034d08132239accc72b7d2a0e1fb06393
- payload a40954be4fba075146e9bc637520df6034d08132239accc72b7d2a0e1fb06393 base=24762823176a6531f62038299a84f571ac4f7844 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-engines-formats/2026-12-28-4200-wi18-nop-credential-plan.md","modules/nop-credential/moon.mod","modules/nop-credential/README.mbt.md","modules/nop-credential/src/model/credential_type.mbt","modules/nop-credential/src/model/errors.mbt","modules/nop-credential/src/model/model_wbtest.mbt","modules/nop-credential/src/model/moon.pkg","modules/nop-credential/src/model/ownership.mbt","modules/nop-credential/src/model/README.mbt.md","modules/nop-credential/src/model/record.mbt","modules/nop-credential/src/model/validate.mbt","moon.work"]

## Independence Record

- Plan author: lead · Plan review: nef18-plan-reviewer · Executor: nef18-executor · 复审: nef18-reverifier · Closure audit: nef18-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-4200-wi18-nop-credential-plan-1-6d30713f to nef18-plan-reviewer

- 2026-12-28：iteration 1，共识 pass #review-20261228-4200-wi18-nop-credential-plan-1-6d30713f
  - nef18-plan-reviewer 冷启动独立评审：上游 pin `5b0e96ca` 祖先性亲验（HEAD `c2f1d097`）、46 main java 逐一清点（api 9/app 1/dao 14/kms-vault 2/service 20/web 0）、(a)-(e) 闭裁决逐行落文（`_gen` 4 实体字段面 + `CredentialOwnership` 判定纯函数 L36-124 行引用 + `CredentialType` 类型/保留字段面 + `saveCredential` 纯校验面 L190-215/L333-334/L576 + 排除面逐类点名）；moon.work 现 53 member、增列后第 54 ✓；`## Verification` 位置保持 WI17 形（Phase 2 与 Independence Record 之间）；Non-Goals/Keys/独立性五方互异在案。

## Execution

- Executor: nef18-executor

- 2026-12-29（执行冷启动）：按 Closed Adjudication (a)-(e) 冷启动独立执行 Phase 1。上游只读探针锚亲验：`git merge-base --is-ancestor 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 HEAD` 对上游 worktree HEAD `c2f1d097` 通过；逐文件亲读 `CredentialOwnership.java`（134L 行引用全核对）/`CredentialType.java`（242L）/4 个 `_gen` 模板/`NopCredentialBizModel.java`（L190-215/L333-334/L518+/L576）/`NopCredentialAuthBizModel.java`（L183-187）/`crypto/CredentialErrors.java`（错误码闭面实态——`NopCredentialErrors.java` 为空接口，码居 service crypto errors 文件）/api POJO ×3。新 module `modules/nop-credential/`（moon.mod §4.4、`repository=""`、`source="src"`、`preferred_target="wasm"`、import nop-core@0.1.0）+ `src/model/` 单包 + moon.work 第 54 member。裁决 (a)：四实体字段闭面（15+5+4+7）+ api POJO ×3；(b)：判定纯函数（UserContext + admin-roles 注入参数）/类型面/grant 拒绝 + 单条访问 NOT_FOUND fail-closed 两决策规则；(c)：save 校验五序 + status 缺省 + typeList 保留字段可见过滤 + CredentialError 十变体；(d)：包级零 import → WI11「声明未消费」登记（先例 WI12-WI17）；(e)：排除面 README 降级表 10 行。发布要件：INV（moon.pkg 头注）+ module README（探针钉 12 行表 + 关键发现 5 条 + 保真/降级表）+ 包 README + `moon info` mbti（gitignored 生成面，二次运行无 diff）+ 测试 22（归属矩阵 9 / 类型面 3 / save 校验 5 / 可见过滤 1 / 决策规则 2 / 错误路径 1 / 字段面 1）。
- 执行发现（README 关键发现③登记）：pinned commit 的 `_NopCredential` 实测 18 prop（15 裁决闭面 + remark 16 + scope 17 + ownerId 18，W11 演进）——裁决 15 字段闭面照裁落面，scope/ownerId 由归属判定面参数承载，三 prop 不入模型面；`usageScope`(7) 与 `scope`(17) 为两个不同字段。`NopCredentialErrors` 为空接口、错误码实居 `crypto/CredentialErrors.java`——错误面变体名仍按裁决 (c) 列举镜像。
- 验证（runId exec-nef18-1-*，实跑）：`moon check --deny-warn` exit 0、`--deny-warn --target all` exit 0、`moon fmt --check` exit 0（先 moon fmt 归一新文件后过）；`moon test --target all` exit 0——全树 RAW tails **wasm 1672 / wasm-gc 1633（1629+4 unsupported）/ js 1635 / native 1677（1675+2 unsupported）**，对基线 1650/1611=1607+4/1613/1655=1653+2 均匀 **+22** 零回退零失败；成员级四后端全绿（工作区根解析，包级全限定 `-p entropy-cloud/nop-credential/model` **22/22 ×4 后端**）；`moon info` 无 diff；`node tools/check-test-counts.mjs 1672,1633,1635,1677` exit 0；age-docs 三检查 exit 0；`check-plan-receipt-format`（directory 形）exit 0；`plan-status --check` exit 0（pending-reverify 符合预期）；`check-log-order` exit 0。触碰面核验：仅 `modules/nop-credential/**` + moon.work +1 行 + 本计划 + 日志 + module map §6.5 nop-credential 行——Nop 侧（上游 worktree 仅只读探针零改动）/既有 module/roadmap 零触碰；未 commit（交付归 coordinator）。Phase 2 复审不自签——复审回执留 nef18-reverifier。


- 2026-12-29：复审 pass #reverify-nef18-reverifier-1-2caefe77（nef18-reverifier 冷启动独立，零编辑）：binding (a)-(e) 逐项源亲读全 pass（4 _gen 模板逐字段镜像；**偏差①亲证成立**——pinned commit 实测 18 prop（15 闭面+remark16+scope17+ownerId18），scope(17) 与 usageScope(7) 为不同字段（L49-50 vs L89-90），15 闭面照裁+scope/ownerId 判定面参数承载；CredentialOwnership 134L 逐行对照全一致（is_user_scope NULL≡system/is_admin 空集 false/can_see/write_denial_reason 两态/parse_admin_roles CSV 去重）；CredentialType 面+visible_fields L576 镜像；save 五序 vs L190-215+status 缺省 L333-334；check_grantable 对齐 L183-187+delFlag 守卫；check_single_access_visible fail-closed 对齐 L518+；**偏差②亲证成立**——NopCredentialErrors.java 确为空接口，错误码实居 service crypto/CredentialErrors.java，十变体镜像全命中；偏差③零 import 亲证+WI11/§6.5 同步）；实质抽查 pass；门禁复跑全 exit 0（1672/1633=1629+4/1635/1677=1675+2 均匀 +22 零回退、包级 22/22 ×4、moon info 双跑无 diff、counts/log-order exit 0）；**snapshot 零发散**：payload=2caefe775a5d81efdfaef6aaed43ea05ad10d8afd2cbd912c59134b84ef524d9 base=24762823（与执行者逐字一致——收口定点可直接沿用，除非闭口编辑移位）
## Closure
- dispatch audit #audit-nef18-closure-auditor-1-9e4c2f11 to nef18-closure-auditor
- accepted #audit-nef18-closure-auditor-1-9e4c2f11: 2026-12-29 WI18 nop-credential 冷启动独立收口审计 pass（nef18-closure-auditor 零编辑，HEAD 24762823）：snapshot 14-path 两遍逐位复现 payload=a40954be4fba075146e9bc637520df6034d08132239accc72b7d2a0e1fb06393 base=24762823（execution 节复审散文插入后 lesson-10 renewal 漂移——proof 行 2caefe77 为历史回执值，本行定点）；实质抽检全 pass（ownership.mbt 全文亲读：is_user_scope NULL≡system/can_see 系统可见性/write_denial_reason 两态/is_admin 空集 false/parse_admin_roles CSV 去重；validate.mbt save 五序上游序（typeName fail-closed 含 registry miss→name→fields→scope 归一→oauth2 保留字段）+status 缺省+check_grantable（missing→ENotFound/delFlag≠0→EDeleted/user-scope→EAuthNotSystemScope）+check_single_access_visible fail-closed ENotFound；零 import+nop-core 声明未消费 WI11 登记/§6.5 行同步含偏差①②③）；回执面 pass（8 pass 行语法合规直置 Verification、复审回执 #reverify-nef18-reverifier-1-2caefe77、Draft Review 机读对 canonical 同 id、Executor 在案、Independence 五方互异、log WI18 节 reverse-chron、plan-status exit 0、receipt-format 14 plans 0 malformed）；复跑 moon check --deny-warn(218 tasks)/moon fmt --check/age-docs 三检 exit 0、js -p model 22/22。roadmap WI18 勾选 post-commit（payload 外）。 payload=a40954be4fba075146e9bc637520df6034d08132239accc72b7d2a0e1fb06393 ownership=whole-files



## Deferred But Adjudicated

（OAuth 流程 → 宿主；令牌签发/加密 → 宿主；存储 → 宿主；web/dao/app/service → 宿主）

## Closed Adjudication

上游 pin `5b0e96ca`（HEAD `c2f1d097` 祖先已验）只读探针，路径前缀 `nop-credential/`。**闭口径：凭证模型闭面 + 授权判定纯函数（scope 匹配/过期/类型判定）+ 纯校验面，落 `src/model/` 单包（1 包）**；46 main java（api 9 / app 1 / dao 14 / kms-vault 2 / service 20 / web 0）中圈定源 = `nop-credential-dao/.../dao/entity/_gen/` 4 个 `_gen` 模板（字段面）+ `nop-credential-service/.../service/CredentialOwnership.java`（归属/scope 判定纯面）+ `nop-credential-api/.../api/registry/CredentialType.java`（类型面/保留字段）+ `nop-credential-service/.../service/entity/NopCredentialBizModel.java`（输入校验/判定规则纯面）+ `nop-credential-api` POJO 面（`CredentialData`/`MaskedCredential`/`TestResult`）。

**(a) 凭证模型面**：4 个 `_gen` 实体字段闭集逐一镜像——`_NopCredential.java` PROP_ID 1-15（L25-82）：credentialId(PK)/name/typeName/data/status/delFlag/usageScope/lastUsedAt/expireAt/testResult/version/createTime/createdBy/updateTime/updatedBy；`_NopCredentialAuth.java`（L25-52）：authId(PK)/credentialId/roleId/createTime/createdBy + ref credential；`_NopCredentialUsage.java`（L25-45）：usageId(PK)/credentialId/consumerRef/createTime；`_NopCredentialOauthState.java`（L25-49）：state(PK)/credentialId/userId/expireAt/consumed/createTime/createdBy（仅字段面入保真表，state 生命周期=宿主 OAuth 流程）。`DynamicOrmEntity`/`PROP_NAME_TO_ID` 机制面=宿主 ORM 不移植。api POJO 记录面：`CredentialData.java`（53 行）、`MaskedCredential.java`（30 行）、`TestResult.java`（41 行）字段闭集。

**(b) 授权判定面（纯函数，行引用）**：`CredentialOwnership.java`（134 行）——`isValidScope` L36-38（system|user 闭域）；`isUserScope` L43-44（NULL 视同 system，W11 语义裁定）；`hasLoginUser` L48-49；`isOwner` L91-92；`canSee` L94-101（system 级全员可见；user 级 owner 或管理员）；`writeDenialReason` L107-121（user 级 owner-or-admin / system 级 admin-required 二态拒绝原因）；`normalizeEmptyToNull` L122-124。以上全部为注入 `IUserContext`（接口参数）下的纯判定；管理员角色集来源 `adminRoles()` L54-58 读 `CredentialConfigs` CSV = 宿主配置，MoonBit 侧作注入参数。类型面：`CredentialType.java`（242 行）——`AUTH_TYPE_*` L29-32（none/apiKey/basic/oauth2 闭域）；`OAUTH_RESERVED_FIELD_NAMES` L38-40（accessToken/refreshToken/expiresAt/tokenType/scope 闭集）；`isOauth2Type` L112；`fields` + `OAuth2Metadata`（`refreshWindowSeconds` L134）——POJO 面可移植，XML 加载（`DefaultCredentialTypeRegistry`）=宿主。判定规则面：grant 拒绝 scope≠system（`NopCredentialAuthBizModel.java` L183-187，`ERR_CREDENTIAL_AUTH_NOT_SYSTEM_SCOPE`）；单条访问不可见（含不存在）按 NOT_FOUND fail-closed（`NopCredentialBizModel.java` L518+）——规则可移植，dao 写副作用=宿主。

**(c) 纯校验面**：`NopCredentialBizModel.saveCredential` 输入规则 L190-215——typeName 空→`ERR_CREDENTIAL_UNKNOWN_TYPE`（fail-closed）；name 空→`ERR_CREDENTIAL_NAME_REQUIRED`；fields 空→`ERR_CREDENTIAL_FIELDS_REQUIRED`；scope 归一（`normalizeEmptyToNull`）+ 非法取值→`ERR_CREDENTIAL_INVALID_SCOPE`（L198-200）；oauth2 类型输入含保留字段名→`ERR_CREDENTIAL_RESERVED_FIELD_INPUT`（L204-215）；status 空→缺省 `"enabled"`（L333-334）；masked 字段过滤排除保留字段（L576）。错误面镜像 `NopCredentialErrors.java` 对应变体（unknown-type/name-required/fields-required/invalid-scope/reserved-field-input/auth-not-system-scope/owner-required 等）。

**(d) deps 与 owner 行**：map §6.5 L196 行 deps `nop-core`——上游真实消费 Nop 平台面（`NopException`/`ErrorCode`/`StringHelper`/`IUserContext`），MoonBit 侧按 owner 行声明 nop-core；若最终零 import 则按 WI11「声明未消费」口径在 module map/README 登记（WI16/WI17 同形）。

**(e) 排除确认**：OAuth 流程（`OAuthFlowService`/`OAuthTokenClient`/`OAuthTokenResponse`/`NopCredentialOauthStateStore`/`CredentialOAuthApiBizModel`）=宿主；令牌签发/加密（`CredentialCipher`/`DefaultCredentialKeyProvider`/api `crypto/ICredentialKeyProvider`/`nop-credential-kms-vault` 2 java）=宿主；存储（dao 子模块 entity/_gen/biz/DaoConstants + orm xml）=宿主；web/dao/app/service 机制面=宿主（web main java=0，app 仅 `NopCredentialApplication` 启动类）；注册表加载与配置（`CredentialConfigs`/`NopCredentialConfigs`/`DefaultCredentialTypeRegistry`）=宿主；服务编排（`CredentialProviderImpl`/`CredentialMigrationSupportImpl`）=宿主。目标规模 1 包 `src/model/`，与 plan Goals 行一致。
