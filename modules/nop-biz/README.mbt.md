# nop-biz

`entropy-cloud/nop-biz` 是 nop 平台 MoonBit 移植的服务框架纯逻辑面 module：ServiceContext 最小投影、BizModel 注册/调度、装饰器链与 CrudBiz 五方法面（WI9 nop-data-service）。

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

## 保真/降级表

| 上游面 | 本 module 形态 |
| --- | --- |
| `@BizQuery`/`@BizMutation`/`@BizAction` 注解 | 显式注册 `ActionKind{Query;Mutation}`（换范式） |
| BizDispatchManager | **不存在**——解析 = `BizObjectImpl.method_invoke` 投影（关键修正） |
| 重名规则（xmeta/codegen 约定） | 注册期 fail-fast（**投影偏离**，显式运行期强制） |
| IServiceContext（174L） | `ServiceContext{user,tenant,txn_depth,attrs}` 最小投影；auth checker 插槽 = WI10；request/response/headers = 宿主 |
| `IServiceActionDecorator` order 链 | `BizDecorator{order,wrap}` + `apply_decorators`（短路+透传） |
| `@BizMutation` 事务模板 | `Driver::with_tx` 复用（注入 `&Driver`） |
| GraphQL 执行器/通道、xmeta 可见性 | 宿主或后续 WI（Non-Goal） |
| `@RequestBean` DTO 绑定 | 后续（Non-Goal） |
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

包级 15 test 块（core_wbtest.mbt），四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
| typed-raise 非协变（BizError 闭包不入 with_tx 形参） | BizStore/CrudBiz 面 raise Error（BizError 变体沿链上行） | 声明降级（工具链 typed-raise 严格性） |
