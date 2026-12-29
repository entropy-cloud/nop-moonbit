# nop-dao/txn

WI4 DELTA——事务边界语义投影（上游 @ pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 逐文件实名锚，cite 见各 `.mbt` 包头注）：事务边界 = 宿主注入闭包/`TxResource` trait（延续 WI2/WI3 `OrmRowLoader` 注入形），事件序可观察断言，零真实连接。INV-TX1~TX8 / INV-SS1~SS2 / INV-RW1~RW3。

- `txn.mbt`：`TxEvent`（Begin/Commit/Rollback/Suspend/Resume/Join/AfterCommit/AfterRollback 记录面）+ `TxPropagation` 传播闭集（REQUIRED/REQUIRES_NEW/NOT_SUPPORTED/SUPPORTS/MANDATORY/NEVER，TransactionPropagation.java 逐值）+ `TxResource` 注入 trait + `MockTxResource` + `TxTemplate::run_in_transaction`（ITransactionTemplate L53：缺省传播 REQUIRED；REQUIRED join 已活跃事务、group 子事务 Join 复用外层物理事务；REQUIRES_NEW suspend→inner→resume 事件序；MANDATORY/NEVER fail-fast `ETxNoActiveTransaction`/`ETxProhibited`）+ `run_in_txn` 缺省入口 + `run_without_transaction` + rollback/afterCommit 触发序（AbstractTransaction L379/393/440）。
- `listener.mbt`：`TransactionListener` 注册面（ITransactionListener 投影；afterCommit 仅成功 commit 后、afterRollback 于 rollback 路径；注册序 = 触发序）。
- `interceptor.mbt`：`TxAnnotation`（@Tx 缺省 REQUIRED）+ `transactional_method_intercept`（注解在位→按注解传播、缺位→零事务）+ `transaction_service_intercept` + `BizActionType`/`default_transactional`（TransactionActionDecoratorCollector L53-55：mutation→defaultTransactional）+ `transaction_action_decorate`（nop-biz 源零触碰投影）。
- `single_session.mbt`：`SessionOpener` 注入 trait + `SingleSessionInvoker`（@SingleSession 方法域单 session 复用：懒开/作用域内复用/`close` 后重开，SingleSessionFunctionInvoker 投影）。
- `routing.mbt`：`ReadWriteHint`（Primary/Unset/ReadOnlyChannel）+ `ReplicaChannel` + `RwLoadBalancer` 注入 trait + `ReadWriteRouter`（PRIMARY/UNSET→写库 fail-safe L109-110；副本失败冷却→读回落写库；半开探测成功→恢复路由 L131+）。

测试：`txn_wbtest.mbt` 23 契约 test（缺省 REQUIRED 序/rollback 上抛/group Join/跨 group join/REQUIRES_NEW 全序/内层失败恢复/runWithoutTransaction 挂起/无事务直跑/SUPPORTS 两分支/MANDATORY·NEVER fail-fast/afterCommit 成功序/AfterRollback 序/多监听序/@Tx 两分支/@Tx REQUIRES_NEW/服务级声明/mutation 默认事务/session 复用/close 重开/PRIMARY·UNSET fail-safe/负载均衡副本/冷却回落+半开恢复）。真实连接/池/JDBC = 宿主（db-schema WI5 live 载体）。
