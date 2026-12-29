---
status: active
mission: nop-service-runtime-compat
work-item: WI4
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-a700-wi4-sr-actiondataauth-compat-plan 操作权限与数据权限兼容

> Source: `docs/roadmaps/nop-service-runtime-compat-roadmap.md` WI4；Owner: `docs/moonbit-guide/05-nop-platform/service-framework.md`
> Related: deps WI3 ✓ + data-service WI10 ✓ + parity WI1 ✓；Deliverable：操作/数据权限兼容证据 + model 覆盖。评审须对账已交付 WI3 loginsess 面（wire）+ data-service WI10 nop-auth acauth 14 块（wire-not-rebuild——a 系判定已有面，DELTA 为 data-auth 域）并锚上游实名文件。

## Current Baseline

- moon.work 64 members；service-runtime WI1-WI3 ✓（loginsess 13 wire）；data-service WI10 ✓（nop-auth acauth 14 块——roleId 匹配/隐式 ROLE_USER/admin skip/enable-action-auth 开关已有面 wire-not-rebuild）；runner adapter ✓。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：`action-auth.xml` roleId 匹配/隐式 `ROLE_USER`/admin skip 配置/`nop.auth.enable-action-auth` 开关缺省与显式覆盖/未登记与空集 fail-closed；`data-auth.xml` roleAuth priority/obj 未登记放行/无数据权限错误/数据库驱动权限；内置 action-auth/data-auth 模型资源全量对账。
- 评审裁决①（上游逐文件实名锚定，READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，HEAD 即 pin，`merge-base --is-ancestor`=true；占位名 DataAuthManager/DataAuthConfig 不存在，实名如下）——数据权限族 `DefaultDataAuthChecker.java`（`loadDataAuthModel` L92-131：VFS 按 `CFG_AUTH_DATA_AUTH_CONFIG_PATH` 装载 data-auth.xml + `CFG_AUTH_USE_DATA_AUTH_TABLE` 时 `mergeRoleAuth` L117-137 数据库驱动合并 + `sort`；`isPermitted` L184-203：objAuth==null→true 未登记放行、roleAuth==null→false 缺省无权限 fail-closed；`getFilter` L205-221：roleAuth==null→`ERR_AUTH_NO_DATA_AUTH`）+ `DataAuthModel.java` L21-45（`initCheckerFromFilter`/`sort`/`decideDynamicRoles` roleDecider）+ `ObjDataAuthModel.java` L25-49（`getRoleAuth` 排序后首中；`isUserInRole` L41-49 隐式 `ROLE_USER`="user" 同 `AuthCoreConstants.java` L17）+ `RoleDataAuthModel.java` L24 compareTo（priority 升序，缺省 100，`_gen/_RoleDataAuthModel.java` L53）+ `AuthApiErrors.java` L49 `ERR_AUTH_NO_DATA_AUTH`；操作权限族 `DefaultActionAuthChecker.java` L35-42（`CFG_AUTH_SKIP_CHECK_FOR_ADMIN`→admin|nop-admin 直放行→委托 `SiteMapProviderImpl.isPermitted`）+ `SiteMapProviderImpl.java` L225-253（`enableActionAuth` 门；`containsRole` L277-289 隐式 `ROLE_USER` + 空集 fail-closed L281-282）+ `NopAuthConfigs.java` L65-77（`nop.auth.data-auth.config-path`/`use-data-auth-table`/`nop.auth.skip-check-for-admin|false`）+ 开关缺省 `auth-service.beans.xml` L11 与 `biz-defaults.beans.xml` L13（`@cfg:nop.auth.enable-action-auth|false` 缺省 false、配置显式覆盖；GraphQL 侧 `GraphQLEngine.java` L169/391 true+无 checker→fail）。
- 评审裁决②（DELIVERED vs DELTA 对账）：DELIVERED=acauth 14 测试块（操作：roleId∩/隐式 ROLE_USER/admin-skip/未登记+空集 fail-closed；数据：obj 未登记放行/ENoDataAuth/priority 升序首中/AND 合成/空 filter null/ServiceContext 入口）已覆盖 WI4 bullet 判定核心——wire-not-rebuild 零重做；DELTA=①`nop.auth.enable-action-auth` 开关缺省 false 与显式覆盖投影（acauth 仅显式参数形，未测缺省门）；②数据库驱动权限声明形（`mergeRoleAuth`：roleIds csv→set、priority、filterConfig/whenConfig 解析形）；③内置 action-auth/data-auth 模型资源全量对账投影——`nop-auth-app/src/main/resources/_vfs/nop/auth/auth/app.action-auth.xml` + `app.data-auth.xml`、`nop-auth-web/.../auth/nop-auth.action-auth.xml` + `_nop-auth.action-auth.xml`（资源名/维度闭集，fail-closed）；④roleAuth when 条件/roleDecider/check 面对账确认（acauth 已声明注入投影/宿主，不缺口）。
- 评审裁决③（落位）：`modules/nop-auth` 新增 `src/dataauth` 子包承载 DELTA（WI3 loginsess 先例；上游 io.nop.auth.service.auth 同源内聚），pathauth/acauth/loginsess 零触碰。
- 评审裁决④（数据库驱动权限宿主声明）：`CFG_AUTH_USE_DATA_AUTH_TABLE`/dao `NopAuthRoleDataAuth`/真实 DB=宿主边界；交付声明形投影（mergeRoleAuth 形语义）+ README fidelity 表宿主边界行，不重造 DB。
- 评审裁决⑤（证据形）：契约测试族注入闭包先例形 + RAW 尾行 + `node tools/check-test-counts.mjs <新基线>`。
- 评审裁决⑥（排除面）：路径认证/登录会话（WI3 已交付）、GraphQL 入口（api WI3）、真实 DB 执行、nop-compat suite 单向 oracle（不本仓改 expected）。
- 评审裁决⑦（工作量）：单一 work item 不拆分，两 Phase。

## Goals

- 增量落位（评审对账后定 DELTA——acauth 既有 14 块零重做，loginsess wire）：
  - data-auth 判定面：roleAuth priority 序/obj 未登记放行/无数据权限错误/数据库驱动权限声明形。
  - 内置模型资源全量对账：内置 action-auth/data-auth 模型资源清单投影（资源名/维度闭集，fail-closed）。
  - 证据：契约测试族（注入闭包先例形）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 路径认证/登录会话（WI3 已交付）；GraphQL 入口接线（api WI3）；数据库驱动权限真实执行（宿主声明形）。

## Task Route

- Type: `implementation`（data-auth 判定契约扩展）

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-service-runtime-compat/2026-12-29-a700-wi4-sr-actiondataauth-compat-plan.md` |

## Phase 1 — 契约扩展 + 证据 + 全树验证

Targets: `modules/nop-auth` 新增 `src/dataauth`（裁决③）, owner doc 状态同步, 本计划

- [x] Add: data-auth 判定面 + 内置模型资源对账投影 + 证据测试族 + README/INV 更新。
- [x] Add 落位（裁决③④）：`src/dataauth` 承载 enable-action-auth 开关缺省/显式覆盖投影 + 数据库驱动权限声明形（mergeRoleAuth 形语义）+ 内置模型资源对账投影；acauth 14 块零重做。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-nsr4-1-1 exit=0 payload=55b4d7229ac6fa41786b23c20d8c8d063791d4e95688d94960b38b02e2b99fc7
- pass moon-check-all exec-nsr4-1-2 exit=0 payload=55b4d7229ac6fa41786b23c20d8c8d063791d4e95688d94960b38b02e2b99fc7
- pass moon-fmt exec-nsr4-1-3 exit=0 payload=55b4d7229ac6fa41786b23c20d8c8d063791d4e95688d94960b38b02e2b99fc7
- pass moon-test-all exec-nsr4-1-4 exit=0 payload=55b4d7229ac6fa41786b23c20d8c8d063791d4e95688d94960b38b02e2b99fc7
- pass moon-test-member exec-nsr4-1-5 exit=0 payload=55b4d7229ac6fa41786b23c20d8c8d063791d4e95688d94960b38b02e2b99fc7
- pass moon-info exec-nsr4-1-6 exit=0 payload=55b4d7229ac6fa41786b23c20d8c8d063791d4e95688d94960b38b02e2b99fc7
- pass age-docs exec-nsr4-1-7 exit=0 payload=55b4d7229ac6fa41786b23c20d8c8d063791d4e95688d94960b38b02e2b99fc7
- pass plan-check exec-nsr4-1-8 exit=0 payload=55b4d7229ac6fa41786b23c20d8c8d063791d4e95688d94960b38b02e2b99fc7
- payload 55b4d7229ac6fa41786b23c20d8c8d063791d4e95688d94960b38b02e2b99fc7 base=21cf28c159fc5fbaa07c1f0a7d9a241b917e591c paths=["docs/moonbit-guide/05-nop-platform/service-framework.md","docs/plans/nop-service-runtime-compat/2026-12-29-a700-wi4-sr-actiondataauth-compat-plan.md","modules/nop-auth/README.mbt.md","modules/nop-auth/moon.mod","modules/nop-auth/src/dataauth/README.mbt.md","modules/nop-auth/src/dataauth/dataauth.mbt","modules/nop-auth/src/dataauth/dataauth_test.mbt","modules/nop-auth/src/dataauth/moon.pkg"]

## Independence Record

- Plan author: lead · Plan review: nsr4-plan-reviewer · Executor: nsr4-executor · 复审: nsr4-reverifier · Closure audit: nsr4-closure-auditor（互异、冷启动；与 nsr3/nsr2/nsr1/ndb5/ndb4/napi2/napi1/norm7/norm6/neng6/nmod5/nmod4/nmod3/nmod2/nmod1/neng5/neng4/norm5/norm4/norm3/ndsl5/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-nsr4-2026-12-29-a700-wi4-sr-actiondataauth-compat-plan-1-986667ce to nsr4-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-nsr4-2026-12-29-a700-wi4-sr-actiondataauth-compat-plan-1-986667ce
  （冷启动独立评审者亲写封闭裁决 ①–⑦ 入计划并就地修正：①上游逐文件实名锚定于 Current Baseline——数据权限族 DefaultDataAuthChecker.java loadDataAuthModel L92-131/mergeRoleAuth L117-137/isPermitted L184-203（objAuth==null→true 未登记放行、roleAuth==null→false fail-closed）/getFilter L205-221（ERR_AUTH_NO_DATA_AUTH，AuthApiErrors.java L49）+ DataAuthModel.java L21-45 + ObjDataAuthModel.java L25-49（getRoleAuth 首中/isUserInRole L41-49 隐式 ROLE_USER，AuthCoreConstants.java L17）+ RoleDataAuthModel.java L24 compareTo（priority 升序缺省 100，_gen L53），操作权限族 DefaultActionAuthChecker.java L35-42 admin-skip + SiteMapProviderImpl.java L225-253 enableActionAuth 门/containsRole L277-289 + NopAuthConfigs.java L65-77 + 开关缺省 `@cfg:nop.auth.enable-action-auth|false`（auth-service.beans.xml L11、biz-defaults.beans.xml L13）+ GraphQLEngine.java L169/391 true+无 checker fail；占位名 DataAuthManager/DataAuthConfig 不存在已替换实名；探针 pin 祖先已验 `merge-base --is-ancestor`=true；②DELIVERED 对账：acauth 14 块已覆盖 WI4 bullet 判定核心（wire-not-rebuild 零重做），genuine DELTA=enable-action-auth 缺省门投影 + 数据库驱动权限声明形 + 内置模型资源全量对账（app.action-auth.xml/app.data-auth.xml/nop-auth.action-auth.xml/_nop-auth.action-auth.xml 四资源）+ when/roleDecider/check 面确认；③落位裁定=`modules/nop-auth` 新增 `src/dataauth` 子包（WI3 loginsess 先例），Phase 1 Targets「评审定模块」已实化；④数据库驱动权限=宿主声明形（裁决④行）不重造 DB；⑤证据形=注入闭包契约族+RAW 尾行+check-test-counts 新基线；⑥排除面确认（WI3/api WI3/真实 DB/suite 单向 oracle）；⑦工作量=单一 work item 不拆分；标题 a600→a700 与文件名笔误已修；keys/成员级 moon-test-member/moon-info 命令已实化（nop-auth）、Verification placement note 保留、Independence 五方互异且与全部 35 前序 actor 前缀五-way 互异核验 pass。）

## Execution

- Executor: nsr4-executor
- 2026-12-29（Phase 1，冷启动独立执行；裁决①-⑦逐项落位，DELTA ONLY——acauth 14 块判定核零重做，wire 复用）：
  - **DELTA① enable-action-auth 门面**（`dataauth.mbt`）：`ENABLE_ACTION_AUTH_DEFAULT=false`（beans `auth-service.beans.xml` L11 + `biz-defaults.beans.xml` L13 `@cfg:nop.auth.enable-action-auth|false` 逐字）+ `resolve_enable_action_auth` precedence（显式 > 配置绑定 > beans 缺省 fail-closed；非法字面量 `EBadSwitchValue` 不猜测，loginsess cfg_switch 先例同形）+ `gate_action_permitted`（gate off→检查跳过放行；gate on→wire `acauth::is_action_permitted`，admin skip 仅 gate on 且配置 true 生效）+ `site_filter_applied`/`contains_role`（`SiteMapProviderImpl` L225-253 gate 分支同构：gate off 仅匿名按空集过滤；`containsRole` L277-289 null/空 fail-closed + 隐式 ROLE_USER）——INV-DA1/DA2，gate on/off 可观察差异测试钉定。
  - **DELTA② 数据库驱动权限声明形**：`RoleDataAuthRow`（宿主 DB 行声明，裁决④不重造 DB）→ `parse_role_ids_csv`（`ConvertHelper.toCsvSet` 投影：逗号分割 trim 空段弃）+ `merge_role_auth`（`DefaultDataAuthChecker` L117-137 同构：obj 未登记新建、priority 缺省 100（`_gen` L53）、filterConfig/whenConfig 保形不解析）+ `sort_role_auths`/`sort_decl`（priority 升序稳定插入排序，lesson-14 合同面禁平台 sort）+ `to_acauth_obj`（filterConfig→谓词 = 注入闭包，缺省空谓词）wire `apply_data_auth` 升序首中/`ENoDataAuth`/obj 未登记放行——INV-DA3。
  - **DELTA③ 内置模型资源对账**：4 资源闭集（实测于 pin：`app.action-auth.xml` 双继承 0/0、`app.data-auth.xml` `<objs/>` 空、`nop-auth.action-auth.xml` delta 层 +3 SUBM/0 权限、`_nop-auth.action-auth.xml` 基座 25 SUBM × FNPT query/mutation = 50 权限闭集）+ `builtin_permission_known`/`builtin_obj_registered` fail-closed 成员判定 + delta 层配对可观察（菜单增量不动权限维度）+ `<objs/>` 空 → wire 原样放行——INV-DA5。
  - **DELTA④ when/roleDecider/check 面确认**：`role_auth_face`（check_from_filter = filter 存在，`initCheckerFromFilter` L25-31）+ `decide_dynamic_roles`（obj > model > 无→isUserInAnyRole 面，`DataAuthModel` L36-45）+ `pick_role_auth`（升序首中 + when 注入闭包门，`ObjDataAuthModel` L29-39 同构；无闭包按 when 缺省不猜测）+ `roles_match_wire`（角色命中判定 wire acauth 零重做）——INV-DA4。
  - 证据：`dataauth_test.mbt` 12 契约 test 块（注入闭包先例形：when 求值/谓词投影/decider 输出全显式注入闭包，零宿主依赖）；`dataauth/README.mbt.md` + module README（包布局行 + 保真/降级表 4 WI4 行 + 测试计数 12）+ `moon.mod` description additive + owner doc `docs/moonbit-guide/05-nop-platform/service-framework.md` 模块映射表新增 WI4 行（Phase 1 Targets 同步）；`pkg.generated.mbti` moon info 再生（gitignore 生成物，不入 payload paths）。
  - 上游 READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（HEAD 祖先 `git merge-base --is-ancestor`=true 亲验）；Nop 侧零触碰。
  - 验证（实跑）：`moon check --deny-warn` / `--target all` / `moon fmt --check` exit 0；`moon test --target all` exit 0——wasm 2406/2406 · wasm-gc 2349=2345+4 · js 2351/2351 · native 2411=2409+2（对基线 2394/2337=2333+4/2339/2399=2397+2 均匀 +12 = 本执行者 dataauth 12，零回退）；`node tools/check-test-counts.mjs 2406,2349,2351,2411` exit 0；成员级 `cd modules/nop-auth && moon test --target all` 四后端全绿（+12）；`moon info` mbti 再生；age-docs 三检 / `check-plan-receipt-format` / `plan-status --check`（pending-reverify 预期）/ `check-log-order` exit 0；payload = commit-plan --snapshot 固定点。
  - 偏差：①`dataauth_test.mbt` 采用黑盒 `_test.mbt` 形而非 `_wbtest.mbt`——白盒形式下 `@vae`/`@eql` 主代码零消费会触发 unused_package deny-warn，黑盒 `for "test"` import 先例（nop-boot assembly）同形，pub API 全覆盖不损失；②Phase 2 复审未自签——归 nsr4-reverifier。未 commit（交付归 coordinator）。


- 2026-12-29：复审 pass #reverify-nsr4-reverifier-1-cd3814c7（nsr4-reverifier 冷启动独立，零编辑）：DELTA 四面源检全 pass（①gate beans L11/L13 逐字缺省 false+显式>cfg>缺省 precedence+EBadSwitchValue fail-closed+gate_action_permitted off→skip-allow/on→acauth wire admin-skip 仅 gate on+contains_role 对 SiteMapProviderImpl L277-289 逐分支同构+gate on/off 可观察差异测试；②merge_role_auth csv→set/priority 缺省 100 _gen 实证/filterConfig·whenConfig 保形不解析（宿主）/obj 未登记新建 L121-125 同构/stable insertion sort lesson-14/to_acauth_obj 谓词注入；③4 资源 pin 实测 app.action-auth 0/0+app.data-auth `<objs/>` 空+nop-auth.action-auth delta 恰 +3 SUBM/0 权限+_nop-auth 基座 25 SUBM×FNPT=50 权限且 25 实体名与 SUBM id 集合逐一 MATCH+fail-closed 成员+delta 配对测试；④when/roleDecider/check wire role_auth_face/decide_dynamic_roles obj>model>None/pick_role_auth 升序首中+when 闭包门/roles_match_wire 零重做）；零触碰 git 复点（acauth 14/pathauth 12/loginsess 13/dataauth 12 完好）；偏差成立（黑盒 _test.mbt 12 块——白盒 @vae/@eql 主包零消费 deny-warn，nop-boot/src/assembly 先例，pub API 全覆盖）；substance 抽查 pass；门禁复跑全 exit 0（2406/2349=2345+4/2351/2411=2409+2 逐位、成员、info 幂等、counts/log-order）；snapshot 零漂移 payload=cd3814c724c928e2a470f43e244d19b66a75574900a2c7957c6dfa659b2486f4 base=21cf28c；非阻塞备注 upstream HEAD 前移至 f1b8a9c8（pin 仍祖先——引用均 pin 上 git show 亲验不受影响）
## Closure
- dispatch audit #audit-nsr4-closure-auditor-1-55b4d722 to nsr4-closure-auditor
- accepted #audit-nsr4-closure-auditor-1-55b4d722: 2026-12-29 WI4 操作权限与数据权限兼容 冷启动独立收口审计 pass（nsr4-closure-auditor 冷启动零编辑，五方互异与 35 前序全异，HEAD 21cf28c）：snapshot 8 声明路径逐位复现 payload=55b4d7229ac6fa41786b23c20d8c8d063791d4e95688d94960b38b02e2b99fc7 base=21cf28c（与 coordinator 快照 bit-identical 零漂移；cd3814c7 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行续期=本编辑）；实质抽检全 pass（gate precedence 显式>配置>beans L11/L13 缺省 false 逐字 fail-closed+非法字面量 EBadSwitchValue 不猜测+gate off 跳过/on wire acauth admin-skip 仅 gate on；merge_role_auth csv→set trim 空段弃/priority 缺省 100/obj 未登记新建/filterConfig·whenConfig 保形不解析/stable insertion sort lesson-14；4 资源闭集 pin 亲验 _nop-auth 25 SUBM×50 query/mutation+nop-auth delta 恰 +3 SUBM/0 权限+app.action-auth extends 链逐字+app.data-auth `<objs/>` 空+成员判定 fail-closed+delta 配对可观察；acauth/pathauth/loginsess git 复点零触碰）；回执面 pass（8 pass 行语法/落位+RAW 尾行、复审回执 #reverify-nsr4-reverifier-1-cd3814c7、Draft pair 986667ce canonical、Executor 行前导 dash、Independence 五方互异、log WI4 节、plan-check exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn(250 tasks)/scoped fmt(nop-auth)/age-docs 三检 exit 0、nop-auth js 2351/2351（含 dataauth 12）；非阻塞备注 upstream HEAD 前移 f1b8a9c8（pin 仍祖先——引用均 pin 上亲验）。roadmap WI4 勾选 post-commit（payload 外）。 payload=55b4d7229ac6fa41786b23c20d8c8d063791d4e95688d94960b38b02e2b99fc7 ownership=whole-files



## Deferred But Adjudicated

（路径认证/登录会话 → WI3 已交付；GraphQL 入口 → api WI3；数据库驱动权限真实执行 → 宿主声明形）
