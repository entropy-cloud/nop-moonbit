# nop-biz

`entropy-cloud/nop-biz` 是 nop 平台 MoonBit 移植的服务框架纯逻辑面 module：ServiceContext 最小投影、BizModel 注册/调度、装饰器链与 CrudBiz 五方法面（WI9 nop-data-service）+ BizModel 执行语义契约投影包 `bizsem/`（WI2 nop-service-runtime-compat）。

## Derivation（上游探锚 + 关键修正）

- 上游 pin：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（已验为 HEAD `05964ca2…` 祖先，ISS-0045 形）；目录 `nop-service-framework/nop-biz/src` 实探 **174 文件**（main/java 108 + main/resources 6 + test 60）。
- **关键修正（裁决②）**：上游**不存在** `BizDispatchManager` 类，亦无 `forceCheckDuplicateName`（全仓 grep 零）——action 解析实态为 `io/nop/biz/impl/BizObjectImpl.method_invoke`（L252-297）：`getAction` 未命中抛 `ERR_BIZ_OBJECT_NOT_SUPPORT_ACTION`；context 缺失抛 `ERR_BIZ_ACTION_NO_SVC_CONTEXT`（context 强制）。
- **重名规则投影偏离**：「自定义方法不得与标准方法重名」上游非运行期强制（BizObjectBuilder/BizModel 无 dup 检查，xmeta/codegen 约定）→ MoonBit 侧显式化为注册期 fail-fast（`EDuplicateAction`），登记为投影偏离。
- IServiceContext（`nop-kernel/nop-core/.../core/context/IServiceContext.java`，174 行）→ `ServiceContext { user, tenant, txn_depth, attrs }` 纯逻辑最小投影；auth checker 句柄仅留插槽不实现（WI10 域）；request/response/headers = 宿主域不投影。
- 拦截器链：上游 `IServiceActionDecorator` 装饰链按 order 优先级包装（`TransactionActionDecorator.decorate` L37-48）→ 有序装饰器列表，最小 order 最外层；短路 = 内层不执行；异常沿链透传。
- CrudBizModel 五方法（`crud/CrudBizModel.java`）：`get` L1068、`save` L584-586、`update` L898、`delete` L1141-1142、`findPage` L344-403（PageBean{items,offset,limit,total}）；存储经注入 `BizStore` trait（ORM session 域 = ISS-0009 外）。
- 事务包裹（裁决⑤）：@BizMutation 经 `TransactionActionDecorator` 包 `ITransactionTemplate.runInTransaction` → 复用 nop-dao `Driver::with_tx`。
- deps（裁决⑥）：**nop-core + nop-dao + nop-orm-model；nop-ioc 不 import**（纯逻辑注册表 = struct face 显式注入，无容器；偏离登记，WI8 先例形；module map §6.4 状态行注明）。

## 包布局（`source = "src"`）

- `core/`（INV-B1~B4 + INV-C1~C6 见 `core.mbt`/`crud.mbt` 头注）：`ServiceContext`/`ActionKind`/`BizError`/`BizMethod`/`BizModel`（register fail-fast + invoke 解析序）/`BizDecorator`+`apply_decorators`（order 链）/`BizStore` trait/`PageBean`/`CrudBiz`（五方法 + `tx_wrap`）。
- `core/`（WI3 增量，INV-I1~I5 见 `interceptor.mbt` 头注 + INV-O1~O8 见 `ops.mbt` 头注）：ORM 拦截器族（`OrmEvent`/`ProcessOutcome`/`OrmInterceptor` + pre 短路/post 恒行分发器）+ XPL 配置形态投影（`XplOrmInterceptor`/`InterceptorAction`/`load_xpl_interceptor`，XPL 求值=宿主注入闭包）+ 九操作补齐面（`CrudOps`：findList/findFirst/findListByQuery/findFirstByQuery/updateByQuery/deleteByQuery/saveOrUpdate/deleteById/batchSave）+ 批量参数上限（`BizLimits`/`check_max_batch_size`，覆写只升不降）+ prepare 校验/扩展点链（`EntityPrepare`/`apply_entity_prepares`）；`BizError` 增量变体 `EBatchSizeExceedsLimit`/`EInterceptorAbort`。
- `bizsem/`（WI2 nop-service-runtime-compat 增量，INV-S1~S11 见 `bizsem.mbt` 头注）：BizModel 执行语义契约投影——注解分族 face（`SemKind`/`ActionSem`：query/mutation/action 三族可观察语义，Internal 注册不投影）+ operationName 体系与 `@query:`/`@mutation:` URL 取数前缀 face（`{bizObj}__{method}`）+ 参数面（1–5 arity、`BizActionArgKind` 六种注入 kind、`@RequestBean` Map→bean 聚合声明）+ 返回形 face（Entity/Dto/`@DataBean` 安全传递标记）+ `@BizLoader` 声明面（`autoCreateField`/`forType`/`@LazyLoad`/auth 声明——enforcement=WI4 不做）+ `bo:` 动作绑定面（mutation+`triggerStateChange` 声明）+ CrudBizModel 标准方法集重名 fail-fast（`check_custom_method_name`，投影偏离同 INV-B2 形）+ BizObject 三态注册解析序（`resolve_biz_object`+`SemEnv` 注入 trait：`{obj}.xbiz` ∨ `{base}.xbiz`+`{obj}.xmeta` ∨ DataLoader；`ERR_BIZ_MISSING_META_FILE_FOR_OBJ`/`ERR_RESOURCE_NOT_EXISTS`/`ERR_BIZ_UNKNOWN_BIZ_OBJ_NAME` 错误面）+ 统一后处理序（`post_process`：not-pub 清空 → null fields → 注入 initializers → Map arg→`{Obj}Input`）+ xmeta selection 裁剪与 dict `_label` face + `bizObjCache` 注册缓存 face；wire `entropy-cloud/nop-biz-model/bizmodel`（WI4 结构投影，不重建）；`SemError` 错误族 `EUnknownBizObj`/`EMissingMetaFile`/`EResourceNotExists`/`EArityOutOfRange`/`EStandardNameCollision`。

## 保真/降级表

| 上游面 | 本 module 形态 |
| --- | --- |
| `@BizQuery`/`@BizMutation`/`@BizAction` 注解 | 显式注册 `ActionKind{Query;Mutation}`（换范式） |
| BizDispatchManager | **不存在**——解析 = `BizObjectImpl.method_invoke` 投影（关键修正） |
| 重名规则（xmeta/codegen 约定） | 注册期 fail-fast（**投影偏离**，显式运行期强制） |
| IServiceContext（174L） | `ServiceContext{user,tenant,txn_depth,attrs}` 最小投影；auth checker 插槽 = WI10；request/response/headers = 宿主 |
| `IServiceActionDecorator` order 链 | `BizDecorator{order,wrap}` + `apply_decorators`（短路+透传） |
| `@BizMutation` 事务模板 | `Driver::with_tx` 复用（注入 `&Driver`） |
| GraphQL 执行器/通道 | 宿主或后续 WI（Non-Goal） |
| xmeta 可见性/selection 裁剪、dict `_label` | `bizsem/` `trim_selection`/`dict_label_fields` face（WI2 投影） |
| BizObject 三态注册解析序（BizObjectBuilder L64-65/175/239-264） | `bizsem/` `resolve_biz_object`+`SemEnv` 注入 trait + `post_process`（WI2 投影） |
| `@query:`/`@mutation:` 页面取数前缀 | `bizsem/` `query_fetch`/`mutation_fetch`（`@query:{BizObj__method}` face；页面模板层不投影） |
| `{bizObj}__{method}` operationName | `bizsem/` `operation_name`（WI2 投影） |
| `@RequestBean` DTO 绑定（Map→bean 聚合声明面） | `bizsem/` `ArgKindFace::RequestBean`+`request_bean_args`（WI2 声明面；绑定执行=宿主） |
| 数据权限判定 | WI10 nop-auth 域（Non-Goal） |
| 分布式 RPC | WI11 域（Non-Goal） |
| ORM 实体运行时/ORM session | ISS-0009→moonorm（Non-Goal） |
| nop-ioc bean 装配 | struct face 显式注入（**偏离登记**，WI8 先例形） |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-biz && moon test --target all    # 成员级四后端
```

包级 47 test 块（core_wbtest.mbt 15 + interceptor_wbtest.mbt 7 + ops_wbtest.mbt 11，WI3 +18；bizsem_wbtest.mbt 14，WI2 +14），四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
| typed-raise 非协变（BizError 闭包不入 with_tx 形参） | BizStore/CrudBiz 面 raise Error（BizError 变体沿链上行） | 声明降级（工具链 typed-raise 严格性） |
| `IOrmInterceptor` L14-50（pre*/post* 方法面） | `OrmEvent` 事件 enum + `OrmInterceptor{order,handle}` + 分发器（pre 首 Stop 短路/post 恒行） | WI3 投影 |
| `MultiOrmInterceptor`（聚合短路/恒行） | `dispatch_pre_event`/`dispatch_post_event` 按 order 升序（包内稳定插入排序） | WI3 投影 |
| `XplOrmInterceptor`+`XplOrmInterceptorLoader`（event→entity→actions 三层表 + loader 分组排序） | `load_xpl_interceptor` 条目流投影 + `XplOrmInterceptor::is_empty/dispatch/to_interceptor`；XPL 求值引擎 = 宿主注入闭包 | WI3 投影（DSL 解析/VFS 扫描 = 宿主） |
| `getMaxBatchSize`/`checkMaxBatchSize`（CFG_BIZ_MAX_BATCH_SIZE + EXT_MAX_BATCH_SIZE 覆写只升不降 + ERR_BIZ_BATCH_SIZE_EXCEEDS_LIMIT） | `BizLimits{max_batch_size, ext_max_batch_size}` 闭包面 + `check_max_batch_size` → `EBatchSizeExceedsLimit`（超限零派发） | WI3 投影（config=宿主注入） |
| `findList/findFirst/findListByQuery/findFirstByQuery/updateByQuery/deleteByQuery/saveOrUpdate/deleteById` | `CrudOps` 九操作补齐面（查询过滤 = 宿主 matched-ids/行窗闭包；by-query 空 data 零调用 no-op；deleteById 行数投影） | WI3 投影 |
| `invokeDefaultPrepare*` 校验/扩展点钩子 | `EntityPrepare` order 链 + `apply_entity_prepares`（校验失败沿链上行） | WI3 投影 |
