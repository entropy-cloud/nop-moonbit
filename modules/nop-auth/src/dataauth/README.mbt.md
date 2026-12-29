# nop-auth/dataauth（WI4 nop-service-runtime-compat）

操作权限 enable-action-auth 门面 + 数据库驱动权限声明形（mergeRoleAuth）+ 内置
action-auth/data-auth 模型资源对账投影（封闭裁决② DELTA 四项落位）。acauth 判定核
（roleId ∩/隐式 ROLE_USER/admin-skip/priority 首中/ENoDataAuth）**零重做**——本包
wire 复用 `acauth::is_action_permitted` / `acauth::apply_data_auth`；真实 DB 执行 =
宿主边界声明行（裁决④）；filterConfig XNode 解析 / whenConfig XPL 求值 = 宿主注入
闭包（本包保形不解析）。

## 上游探锚（pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，HEAD 祖先已验）

| 面 | 上游实名锚 | 本包投影 |
| --- | --- | --- |
| enable-action-auth 缺省门 | beans `auth-service.beans.xml` L11 + `biz-defaults.beans.xml` L13 `@cfg:nop.auth.enable-action-auth\|false` + `SiteMapProviderImpl.java` L225-253 + `GraphQLEngine.java` L169/391（true+无 checker→fail） | `ENABLE_ACTION_AUTH_DEFAULT=false` + `resolve_enable_action_auth`（显式 > 配置 > 缺省 fail-closed，非法字面量 `EBadSwitchValue`）+ `gate_action_permitted`（off→跳过放行；on→wire acauth）——INV-DA1 |
| SiteMap 过滤门 | `SiteMapProviderImpl.java` L225-253（gate off 仅匿名按空集过滤）+ `isSkipForAdmin` L244-249 + `containsRole` L277-289 | `site_filter_applied` + `contains_role`（null/空→false fail-closed、隐式 ROLE_USER）——INV-DA2 |
| skip-check-for-admin / use-data-auth-table / data-auth-config-path | `NopAuthConfigs.java` L65-77 | `CFG_*` 键 + 缺省值常量（均 false；path 缺省 `PATH_MAIN_DATA_AUTH` 位登记） |
| 数据库驱动权限声明形 | `DefaultDataAuthChecker.java` `mergeRoleAuth` L117-137（`ConvertHelper.toCsvSet` / priority 直传 / filterConfig XNode / `buildWhen`）+ `_gen/_RoleDataAuthModel.java` L53（priority 缺省 100） | `RoleDataAuthRow`（宿主 DB 行声明）+ `parse_role_ids_csv` + `merge_role_auth`（obj 未登记新建、保形不解析）+ `sort_role_auths`/`sort_decl`（升序稳定插入排序，lesson-14 合同面禁平台 sort）+ `to_acauth_obj`（谓词 = 注入闭包，缺省空）——INV-DA3 |
| when/roleDecider/check 面 | `DataAuthModel.java` L21-45（`initCheckerFromFilter`/`sort`/`decideDynamicRoles`）+ `ObjDataAuthModel.java` L25-49（getRoleAuth 升序首中 + when 门 + `isUserInRole` L41-49） | `role_auth_face`（check_from_filter/when_present）+ `decide_dynamic_roles`（obj > model > 无）+ `pick_role_auth`（when = 注入闭包，无闭包按 when 缺省；角色命中 wire acauth）——INV-DA4 |
| 内置模型资源对账 | `nop-auth-app/.../auth/app.action-auth.xml`（双继承、0/0）+ `app.data-auth.xml`（`<objs/>` 空）+ `nop-auth-web/.../auth/nop-auth.action-auth.xml`（delta 层 +3 SUBM/0 权限）+ `_nop-auth.action-auth.xml`（基座 25 SUBM/50 权限） | `builtin_action_auth_resources`/`builtin_data_auth_resources` 闭集 + `builtin_permissions`（25 实体 × query/mutation = 50）+ `builtin_permission_known`/`builtin_obj_registered`（fail-closed 成员判定）——INV-DA5；delta 配对可观察（菜单增量不动权限维度） |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-auth && moon test --target all   # 成员级四后端
```

dataauth 12 test 块（INV-DA1~DA5 契约向量；注入闭包先例形——when 求值/filterConfig→
谓词投影/decider 输出全显式注入闭包，零宿主依赖），四后端绿。宿主边界（真实 DB 查询、
XNode/XPL 求值、beans 装载）见 module README 保真/降级表 WI4 行。
