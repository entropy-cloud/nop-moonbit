# nop-dao

`entropy-cloud/nop-dao` 是 nop 平台 MoonBit 移植的持久化边界 module：kernel 最小驱动契约面（`Driver` trait + 事务三步 + `MockDriver`/`with_tx`）与显式脏跟踪 `Session`（INV-S2 投影）。

## Derivation（候选 C + 迁移裁决）

- 契约来源：`docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md` §INV-S1~S5 + 候选 C（kernel 最小 `Driver` trait + host 驱动适配层 + 显式 Session 脏跟踪；推荐方案）。**上游 `nop-dao` java 直挂包不存在**（上游探针实测：nop-datav/nop-file/nop-wf 各有 `*-dao` 子模块=业务 DAO 面，非驱动契约面）——本 module 的 Evidence 锚为该文档（path@commit 探针按 ISS-0045 形钉定于 plan Current Baseline）。
- **首例跨模块抽取先例**：`Driver`/`DriverEvent`（4 变体）/`MockDriver`/`MockDriver::new`/`with_tx` 五面自 `modules/nop-eql/src/driver.mbt` 整体迁出（WI1 nop-data-service，评审裁决①形态=方案 b 所有权移转）。既往提升均为「原型/示例合并入新 module」（nop-postgres 为反向合并），本 WI 首次从既有正式 module 抽取。nop-eql 委托 shim 结构不可行（nop-dao 依赖 nop-eql 复用 SqlDesc、模块依赖无环、trait 无 re-export/别名）→ **nop-eql pub face 移除 = 文档化破坏性变更**（module map §2 行 2 + §2 注登记）。除 `pub trait` → `pub(open) trait`（跨包实现需要，WI21 工具链事实）与 `SqlDesc` 改 `@eql.SqlDesc` 引用外，迁出面与源逐字同形；等价硬门 = nop-eql 余下测试不变全绿（13→10，-3 为两 W-3 契约测试迁入本 module + driver 内联测试随文件迁移）。
- 工具链 live probe（2026-12-29 实测）：`&Driver` trait 作参数与 struct 字段均可用——Evidence「trait 不能直接作字段/参数类型（须泛型约束）」为 scratch 时代结论，已被 nop-eql `with_tx(d : &Driver, ...)` 实态与本次 probe 反证过时；结果钉入 plan Execution。

## 包布局（`source = "src"`）

- `driver/`（INV-D1~D4 见 `driver.mbt` 头注）：`Driver` trait（begin/commit/rollback/execute(SqlDesc)->Int32/events）、`DriverEvent`（TxBegin/TxCommit/TxRollback/Exec）、`MockDriver` + `MockDriver::new`、`with_tx(&Driver, () -> Unit raise Error)`；迁移测试（两 W-3 契约测试事件序列逐字节等价 + with_tx 内联测试）+ tx-boundary/MockDriver 事件测试。真实驱动接入 = host 适配层（候选 C），本包零具体驱动实现。
- `session/`（INV-SE1~SE5 见 `session.mbt` 头注）：显式脏跟踪 `Session`（attach/set/flush 生成参数化 `SqlDesc`，仅 INSERT/UPDATE）+ `SessionError` 有限错误面；`Session.driver : &Driver`（live probe 形态）。WI3 增量（`cascade.mbt` INV-CA1~CA6）：version 乐观锁冲突投影 + 级联保存/删除派发序与孤儿处理（`CascadeGraph` 注入面）+ dirty check 最小更新集（UPDATE 仅变更列）。WI2 增量（`entity_state.mbt`/`entity_cache.mbt`/`orm_session.mbt` INV-OS1~OS7）：7 状态机 `EntityState` + identity map `EntityCache` + load/get 分叉（load→PROXY 占位、get miss→null/markMissing）+ save/update/delete 状态门禁 + flush 写序（CascadePass→BatchLoad→WaitDelete→internalFlush→flushChanged MAX=10 守卫）+ 懒加载占位 `proxy_for`；真实 DB = 宿主注入闭包 `OrmRowLoader`，派发序经 `FlushOp` 记录面。
- `txn/`（INV-TX1~TX8 / INV-SS1~SS2 / INV-RW1~RW3 见各 `.mbt` 头注；WI4 增量，上游 @ pin `5b0e96ca…` 逐文件实名锚）：`TxTemplate::run_in_transaction`（ITransactionTemplate L53 缺省 REQUIRED；REQUIRES_NEW suspend→inner→resume 事件序；group 子事务 Join；MANDATORY/NEVER fail-fast）+ `run_without_transaction` + `TransactionListener` 注册面（afterCommit 仅成功 commit 后、afterRollback 于 rollback 路径，AbstractTransaction L379/393/440）+ `@Tx`/服务级/mutation 默认事务拦截面（TransactionActionDecoratorCollector L53-55 投影，nop-biz 源零触碰）+ `SingleSessionInvoker`（@SingleSession 方法域单 session 复用）+ `ReadWriteRouter`（PRIMARY/UNSET→写库 fail-safe L109-110；副本冷却/半开恢复 L131+）。事务边界 = 宿主注入闭包 `TxResource`/`SessionOpener`/`RwLoadBalancer`，事件序可观察断言，零真实连接。
- `tenant/`（WI5 增量，上游 @ pin `5b0e96ca…` 逐文件实名锚）：多租户语义投影——`TenantProvider` 注入 trait（ContextProvider.currentTenantId() 投影）+ `tenant_fill`（EntityPersisterImpl L447-467 persist 前空租户填上下文）+ `tenant_protect`（L652-661 跨租户 fail-closed）+ `tenant_guard_set`（OrmErrors L390 脏实体改租户列拒绝）+ `require_entity_tenant`（OrmErrors L243）+ `tenant_filter`/`apply_tenant_filter`（GenSqlHelper L101-105/L485-487 eq 自动过滤投影，注入可观察；`disabled` = `orm_disableTenantFilter` 跳过位）+ `DEFAULT_TENANT_ID`（DaoConstants L17）/`effective_tenant` 缺省位 + `MockTenantProvider::with_temp` 临时切换全路径恢复 + `TenantOrmSessionEntityCache`（session 一级缓存按 tenantId 分桶投影，跨租户互不可见）+ `TenantResourceCache`（VFS 资源租户隔离声明，TenantAwareResourceLoadingCache）。租户上下文源 = 宿主注入；实体模型面消费 WI1 `nop-orm-model` `tenant_prop`（wire-not-rebuild）；EQL 编译期默认过滤归 WI6/WI7。
- `logical_delete/`（WI5 增量）：逻辑删除投影——`on_save_init`（LogicalDeleteHelper onSave：flag 空初始化 0/version 空初始化 0，EntityPersisterImpl L308 调用位）+ `on_delete_convert`（onDelete：flag=1 + `newDeleteVersion`；flag/version 同列仅写版本；EntityPersisterImpl L338-339 delete→UPDATE 判定，终态 DELETED 归 WI2 状态机）+ `delete_flag_filter`（L838-839 + GenSqlHelper L495 查询自动补 `flag = 0`）+ `entity_disable_logical_delete`（`orm_disableLogicalDelete` 绕过位，OrmEntity L737-743/IOrmEntity L307-309）+ `compile_sql`（IOrmSessionFactory compileSql disableLogicalDelete 形；EQL 编译期注入归 WI6/WI7）。`DeleteVersionGenerator` 注入 trait = `env.newDeleteVersion()` 闭包面；模型面消费 WI1 `use_logical_delete`/`delete_flag_prop`/`delete_version_prop`；`CrudBizModel.findLogicalDeleted()` = service 层 Non-Goal。
- `shard/`（WI5 增量）：分片运行时投影——`ShardMissingPolicy` 闭集（MissingShardPolicy NONE/FAIL/DEFAULT_SHARD/FANOUT）+ 缺分片键 FAIL fail-fast `ERR_ORM_SHARD_CONDITION_MISSING` + `ShardSelector` 注入 trait/`ForcedShardSelector`/`ShardSelection` 单 querySpace 约束 + `FanoutQueryPlan`/`fanout_plan`（**wire 消费 WI2 已交付 `nop-orm-model` `@ddl.shard_table_names` N 表展开面**，`shardTableName ?? tableName` 回退 + INV-DE3 fail-closed，零重建）。分片事务一致性复用 WI4 `TxTemplate` 面；`ShardMarkerInjector`（EQL 分片标记）归 WI6；真实多数据源 = 宿主。

## 保真/降级表

| 面 | 形态 |
| --- | --- |
| `Driver` 契约面/事务三步 | 候选 C kernel 面保真（`pub(open)` 供跨包实现） |
| 真实数据库驱动（JDBC/libpq/sqlite3…） | host 适配层（候选 C；native C stub / js extern / wasm host import，后端差异显式化 INV-S7） |
| ORM session 完整语义（INV-S1/S4/S5：事务内连接绑定、identity map、回滚快照/值恢复） | **ORM 运行时归宿边界=ISS-0009→moonorm**（评审裁决③ Non-Goal；含 DELETE-marker flush） |
| Session flush 失败信号 | driver 负行数约定（`Driver::execute` 非 raising，上游「driver 异常致 flush 失败」的投影降级；INV-SE4） |
| 标识符引用/转义（方言表面） | 安全标识符假定直接拼入（INV-SE5）；方言表 = 后续 WI Non-Goal |
| 业务 DAO 面（上游 `*-dao` 各域） | 各业务域，不在本 module |
| 租户上下文源（ThreadLocal/请求作用域 ContextProvider） | 宿主注入 `TenantProvider` trait（WI5）；真实上下文 = 宿主 |
| EQL 编译期租户默认过滤/分片标记注入（`TenantParamBuilder` 编译期/`ShardMarkerInjector`） | WI6/WI7 载体（Non-Goal）；本面仅 SQL 条件投影（WI5） |
| VFS 资源真实装载 | 宿主；本面仅租户隔离缓存声明（`TenantResourceCache`，WI5） |
| `env.newDeleteVersion()` 持久化版本源 | 注入 trait `DeleteVersionGenerator`（WI5）；持久化 = 宿主 |
| 真实多数据源/分片中间件物理路由 | 宿主（Non-Goals）；本面 selector/policy/fanout 投影（WI5） |
| 事务边界执行（begin/commit/rollback 物理执行）、连接/池/JDBC | host 注入闭包 `TxResource`（WI4）；真实连接 = db-schema WI5 live 载体 |
| `@Tx`/`@SingleSession` 注解反射、AOP 织入 | 声明面投影（`TxAnnotation`/`SingleSessionInvoker` 显式调用形）；JVM 注解/AOP 运行时 = 宿主 |
| 读写分离真实数据源/驱动路由 | 声明 + fail-safe 决策面投影（`ReadWriteRouter`）；JDBC 数据源 = 宿主 |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-dao && moon test --target all    # 成员级四后端
```

包级 92 test 块（driver 4 + session 30 + txn 23 + tenant 15 + logical_delete 11 + shard 9：WI5 租户填充/过滤/跨租户 fail-closed/缓存隔离 + 逻辑删除初始化/删除转 UPDATE/查询过滤/绕过 + 分片 policy/selector/fanout WI2 wire），四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
