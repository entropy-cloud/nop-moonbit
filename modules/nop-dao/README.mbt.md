# nop-dao

`entropy-cloud/nop-dao` 是 nop 平台 MoonBit 移植的持久化边界 module：kernel 最小驱动契约面（`Driver` trait + 事务三步 + `MockDriver`/`with_tx`）与显式脏跟踪 `Session`（INV-S2 投影）。

## Derivation（候选 C + 迁移裁决）

- 契约来源：`docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md` §INV-S1~S5 + 候选 C（kernel 最小 `Driver` trait + host 驱动适配层 + 显式 Session 脏跟踪；推荐方案）。**上游 `nop-dao` java 直挂包不存在**（上游探针实测：nop-datav/nop-file/nop-wf 各有 `*-dao` 子模块=业务 DAO 面，非驱动契约面）——本 module 的 Evidence 锚为该文档（path@commit 探针按 ISS-0045 形钉定于 plan Current Baseline）。
- **首例跨模块抽取先例**：`Driver`/`DriverEvent`（4 变体）/`MockDriver`/`MockDriver::new`/`with_tx` 五面自 `modules/nop-eql/src/driver.mbt` 整体迁出（WI1 nop-data-service，评审裁决①形态=方案 b 所有权移转）。既往提升均为「原型/示例合并入新 module」（nop-postgres 为反向合并），本 WI 首次从既有正式 module 抽取。nop-eql 委托 shim 结构不可行（nop-dao 依赖 nop-eql 复用 SqlDesc、模块依赖无环、trait 无 re-export/别名）→ **nop-eql pub face 移除 = 文档化破坏性变更**（module map §2 行 2 + §2 注登记）。除 `pub trait` → `pub(open) trait`（跨包实现需要，WI21 工具链事实）与 `SqlDesc` 改 `@eql.SqlDesc` 引用外，迁出面与源逐字同形；等价硬门 = nop-eql 余下测试不变全绿（13→10，-3 为两 W-3 契约测试迁入本 module + driver 内联测试随文件迁移）。
- 工具链 live probe（2026-12-29 实测）：`&Driver` trait 作参数与 struct 字段均可用——Evidence「trait 不能直接作字段/参数类型（须泛型约束）」为 scratch 时代结论，已被 nop-eql `with_tx(d : &Driver, ...)` 实态与本次 probe 反证过时；结果钉入 plan Execution。

## 包布局（`source = "src"`）

- `driver/`（INV-D1~D4 见 `driver.mbt` 头注）：`Driver` trait（begin/commit/rollback/execute(SqlDesc)->Int32/events）、`DriverEvent`（TxBegin/TxCommit/TxRollback/Exec）、`MockDriver` + `MockDriver::new`、`with_tx(&Driver, () -> Unit raise Error)`；迁移测试（两 W-3 契约测试事件序列逐字节等价 + with_tx 内联测试）+ tx-boundary/MockDriver 事件测试。真实驱动接入 = host 适配层（候选 C），本包零具体驱动实现。
- `session/`（INV-SE1~SE5 见 `session.mbt` 头注）：显式脏跟踪 `Session`（attach/set/flush 生成参数化 `SqlDesc`，仅 INSERT/UPDATE）+ `SessionError` 有限错误面；`Session.driver : &Driver`（live probe 形态）。WI3 增量（`cascade.mbt` INV-CA1~CA6）：version 乐观锁冲突投影 + 级联保存/删除派发序与孤儿处理（`CascadeGraph` 注入面）+ dirty check 最小更新集（UPDATE 仅变更列）。WI2 增量（`entity_state.mbt`/`entity_cache.mbt`/`orm_session.mbt` INV-OS1~OS7）：7 状态机 `EntityState` + identity map `EntityCache` + load/get 分叉（load→PROXY 占位、get miss→null/markMissing）+ save/update/delete 状态门禁 + flush 写序（CascadePass→BatchLoad→WaitDelete→internalFlush→flushChanged MAX=10 守卫）+ 懒加载占位 `proxy_for`；真实 DB = 宿主注入闭包 `OrmRowLoader`，派发序经 `FlushOp` 记录面。
- `txn/`（INV-TX1~TX8 / INV-SS1~SS2 / INV-RW1~RW3 见各 `.mbt` 头注；WI4 增量，上游 @ pin `5b0e96ca…` 逐文件实名锚）：`TxTemplate::run_in_transaction`（ITransactionTemplate L53 缺省 REQUIRED；REQUIRES_NEW suspend→inner→resume 事件序；group 子事务 Join；MANDATORY/NEVER fail-fast）+ `run_without_transaction` + `TransactionListener` 注册面（afterCommit 仅成功 commit 后、afterRollback 于 rollback 路径，AbstractTransaction L379/393/440）+ `@Tx`/服务级/mutation 默认事务拦截面（TransactionActionDecoratorCollector L53-55 投影，nop-biz 源零触碰）+ `SingleSessionInvoker`（@SingleSession 方法域单 session 复用）+ `ReadWriteRouter`（WI13 OA-3 上游语义重写：PRIMARY/UNSET→写库 L109-110；**读 hint 永不落写库**——per-replica 冷却表按副本键控，冷却副本跳过取下一可用副本；失败阈值（达阈值才冷却）；时钟注入 seam（单调纳秒域）；时间半开探测态放行；全冷却/池空 → `ETxNoReplicaAvailable` 显式失败（错误码字面 `ERR_ORM_NO_REPLICA_AVAILABLE`），零写库回落——裁定 10 API 破坏性变更无 shim）。事务边界 = 宿主注入闭包 `TxResource`/`SessionOpener`/`RwLoadBalancer`，事件序可观察断言，零真实连接。
- `tenant/`（WI5 增量，上游 @ pin `5b0e96ca…` 逐文件实名锚）：多租户语义投影——`TenantProvider` 注入 trait（ContextProvider.currentTenantId() 投影）+ `tenant_fill`（EntityPersisterImpl L447-467 persist 前空租户填上下文）+ `tenant_protect`（L652-661 跨租户 fail-closed）+ `tenant_guard_set`（OrmErrors L390 脏实体改租户列拒绝）+ `require_entity_tenant`（OrmErrors L243）+ `tenant_filter`/`apply_tenant_filter`（GenSqlHelper L101-105/L485-487 eq 自动过滤投影，注入可观察；`disabled` = `orm_disableTenantFilter` 跳过位）+ `DEFAULT_TENANT_ID`（DaoConstants L17）/`effective_tenant` 缺省位 + `MockTenantProvider::with_temp` 临时切换全路径恢复 + `TenantOrmSessionEntityCache`（session 一级缓存按 tenantId 分桶投影，跨租户互不可见）+ `TenantResourceCache`（VFS 资源租户隔离声明，TenantAwareResourceLoadingCache）。租户上下文源 = 宿主注入；实体模型面消费 WI1 `nop-orm-model` `tenant_prop`（wire-not-rebuild）；编译缝租户 eq 注入已由 `logical_delete` `compile_sql` 承载（WI13 OA-1；勘误：旧「EQL 编译期默认过滤归 WI6/WI7」载体指向不存在，残余一般 AST 注入面归 ISS-0059）。
- `logical_delete/`（WI5 增量）：逻辑删除投影——`on_save_init`（LogicalDeleteHelper onSave：flag 空初始化 0/version 空初始化 0，EntityPersisterImpl L308 调用位）+ `on_delete_convert`（onDelete：flag=1 + `newDeleteVersion`；flag/version 同列仅写版本；EntityPersisterImpl L338-339 delete→UPDATE 判定，终态 DELETED 归 WI2 状态机）+ `delete_flag_filter`（L838-839 + GenSqlHelper L495 查询自动补 `flag = 0`）+ `entity_disable_logical_delete`（`orm_disableLogicalDelete` 绕过位，OrmEntity L737-743/IOrmEntity L307-309）+ `compile_sql`（IOrmSessionFactory compileSql disableLogicalDelete 形；租户 eq 注入经 `tenant_filter` `TENANT_PARAM` 参数槽——disable 位透传如实投影、常量插值形诚实披露，WI13 OA-1 编译缝最小交付；勘误：旧「EQL 编译期注入归 WI6/WI7」载体指向不存在，上游本体 = nop-orm-eql 模型感知编译层 `EqlTransformVisitor.collectDefaultEntityFilter`，残余面归 ISS-0059）。`DeleteVersionGenerator` 注入 trait = `env.newDeleteVersion()` 闭包面；模型面消费 WI1 `use_logical_delete`/`delete_flag_prop`/`delete_version_prop`；`CrudBizModel.findLogicalDeleted()` = service 层 Non-Goal。
- `shard/`（WI5 增量；WI13 OA-2 勘误）：分片运行时投影——`ShardMissingPolicy` 闭集（MissingShardPolicy NONE/FAIL/DEFAULT_SHARD/FANOUT）+ 缺分片键 FAIL fail-fast `ERR_ORM_SHARD_CONDITION_MISSING` + `resolve_shard`（`physical` 分片全集入参：FANOUT 非空全集真展开，**空全集 fail-closed raise `EShardFanoutNotSupport`**，错误码字面 `ERR_ORM_SHARD_FANOUT_NOT_SUPPORT`（上游 OrmErrors L358 define 字面 `nop.err.orm.shard.fanout-not-support`）——勘误：旧「空 physical 经 WI2 面回退逻辑表」静默降级表述与上游 fail-closed 语义相悖，已删除零残留；一般 fanout 资格面（SELECT-only/ROW_LIMIT）归 ISS-0059）+ `ShardSelector` 注入 trait/`ForcedShardSelector`/`ShardSelection` 单 querySpace 约束 + `FanoutQueryPlan`/`fanout_plan`（直调面保持 WI2 wire 语义零回归：`shardTableName ?? tableName` 回退 + INV-DE3 fail-closed，零重建）。分片事务一致性复用 WI4 `TxTemplate` 面；真实多数据源 = 宿主。
- `cache/`（WI9 增量，上游 @ pin `5b0e96ca…` 逐文件实名锚，详见 `src/cache/README.mbt.md`）：实体二级缓存/失效面——region 按 entityName 命名（`SessionFactoryImpl` L76 投影）+ 键形态三支（idString / 租户前缀复合键 `tenantId + ":" + idString`（`getCacheKey` L649-668）/ `isGlobalUniqueId` 免前缀（`TenantOrmSessionEntityCache` 回退 sharedCache 同源））+ `useGlobalCache` 模型位双半区默认关（init L78：模型位 `EntityCacheModelBits` 显式输入面 × `CFG_ENTITY_GLOBAL_CACHE_ENABLED` store 开关投影；probe 实证 `OrmEntityModel` 封闭清单加字段破坏 `pub(all)` 全字段字面量——模型清单零触碰，披露于 cache 包 README）+ 读穿透（miss→loader→fence 快照 CAS 胜者回填版本化值）+ 写穿透（flush 后 put 位投影 + missing 分支）+ 一级命中优先（identity map 命中即返，region/loader 均不触碰）+ save/update/delete flush 路同一 evict（fence 立即推进 + 墓碑置空——Cache 契约无 remove 面，真实 removeAsync = 宿主边界登记行）+ 事务级聚合 evict listener（pendingTxnEvictKeys 集集聚：afterCommit 派发移除 / ROLLBACK·close 仅清理不失效；裁定 10 形态，零 event bus）+ GenerationFence 世代围栏（唯一回填公式 readGen == fenceGen，CAS 必败投影）+ 租户键隔离（跨租户不可见）+ 逻辑删除失效交互（WI5 删除转 UPDATE 同一失效路，delVersion 推进旧值不可命中）+ 批量一致性（批量逐键聚合 evict + updateByQuery/deleteByQuery region 级聚合失效）+ 宿主分布式缓存边界登记表四行（裁定 11：广播/簇/removeAsync/真实时钟——声明不实现）。**wire 消费 `nop-cache` `Cache` trait**（local LruCache `[String, Value]` 单态实例，nop-cache 本体零改动，依赖无环 `moon check` 实证）。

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
| EQL 编译期注入（编译缝已交付：`compile_sql` 租户 eq + flag 过滤，WI13 OA-1；一般 EQL AST join/子查询 where 注入、`ShardMarkerInjector` 表标记改写、fanout 归并引擎资格面 SELECT-only/ROW_LIMIT） | 残余面 → ISS-0059 唯一登记（勘误：旧「WI6/WI7 载体」指向不存在）；本面 SQL 条件投影 + 编译缝（WI5/WI13） |
| VFS 资源真实装载 | 宿主；本面仅租户隔离缓存声明（`TenantResourceCache`，WI5） |
| `env.newDeleteVersion()` 持久化版本源 | 注入 trait `DeleteVersionGenerator`（WI5）；持久化 = 宿主 |
| 真实多数据源/分片中间件物理路由 | 宿主（Non-Goals）；本面 selector/policy/fanout 投影（WI5） |
| 事务边界执行（begin/commit/rollback 物理执行）、连接/池/JDBC | host 注入闭包 `TxResource`（WI4）；真实连接 = db-schema WI5 live 载体 |
| `@Tx`/`@SingleSession` 注解反射、AOP 织入 | 声明面投影（`TxAnnotation`/`SingleSessionInvoker` 显式调用形）；JVM 注解/AOP 运行时 = 宿主 |
| 读写分离真实数据源/驱动路由 | 声明 + 路由决策面投影（`ReadWriteRouter`；WI13 OA-3：读面全不可用 = 显式失败不回落写库，上游 DaoErrors 裁定）；JDBC 数据源 = 宿主 |
| 全局缓存载体（ICacheProvider 远程簇）/分布式失效广播/removeAsync/真实时钟 TTL | host 边界登记（WI9 `host_boundary_registry()` 四行显式声明；本面 region = local LruCache wire 消费投影、移除位 = 世代推进 + 墓碑投影、TTL = tick 注入） |
| `useGlobalCache` 模型位承载 | `EntityCacheModelBits` 显式输入面（默认关，probe 披露见 cache 包 README）；读取位 `region_for` 双半区保真 |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-dao && moon test --target all    # 成员级四后端
```

包级 99 test 块（driver 4 + session 30 + txn 25 + tenant 15 + logical_delete 15 + shard 10：WI5 租户填充/过滤/跨租户 fail-closed/缓存隔离 + 逻辑删除初始化/删除转 UPDATE/查询过滤/绕过/compile_sql 租户 eq 注入（WI13 OA-1）+ 分片 policy/selector/fanout 空全集 fail-closed（WI13 OA-2）/读写路由五谓词（WI13 OA-3）），四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。

## WI8 扩展模型 + 端到端竖切片（nop-orm-compat WI8；上游锚 @ pin `5b0e96ca…`）

### 包布局增量

- `dynamic/`（INV-DY1~DY4）：`DynamicOrmEntity` 动态实体面——map 承载属性存取（上游 `support/DynamicOrmEntity.java` `values`/`refProps` 投影）+ `prop_get`/`prop_set` 分派门禁（compute/view/toMany 写拒绝 → `nop.err.orm.entity-prop-not-allow-set` 谱系）+ `to_session_entity` 同一 session 面接线（WI2 `SessionEntity`，零第二套会话语义）+ `apply_domain` 扩列（wire 消费 WI1 `nop-orm-model` `sync_column_domain`/`resolve_sql_type`/`default_data_type_name` stdSqlType↔stdDataType 映射，零重建；未知类型 fail-loud）。
- `ext/`（INV-EX1~EX3）：自定义实体/DAO/方言三扩展点——`EntityRegistry`（实体名 → `EntityFactory` 注册/替换，缺省回退动态实体缺省工厂；锚 `dao/OrmDaoProvider.java`）；`DaoRegistry` + `DefaultDao`（`IEntityDao.java` getEntityName/getTableName/isUseLogicalDelete/isUseTenant 元数据族投影）；`DialectRegistry` + `DialectExtension`（wire 消费 WI6 `SqlDialect`/`Capability`：扩展只做能力位输入变换 `Capability::of(base)` 叠加，SQL 生成器零重建；锚 `dialect/*.dialect.xml` 方言声明族）。
- `slice/`（INV-SL1~SL4）：端到端竖切片底座——`BridgeDriver`（注入 Driver + 确定性内存桥，MockDriver 先例形：参数化 INSERT/UPDATE SqlDesc 前缀解析落内存行集 + 脚本化 SELECT 精确匹配 + 负行数失败注入）+ `BridgeRowLoader`（`OrmRowLoader` 桥接装载）+ 组合面（tenant filter/logical delete plan/dynamic entity wire）；`WI9_CACHE_CARRIER` 占位已由 WI9 消费兑现为真实 face 披露（二级缓存可观察位 `slice_cached_props` 走 `src/cache` 真实面：一级命中优先 + 读穿透；**占位→实现差异诚实披露**：WI8 时点仅声明不实现，WI9 落 region/键形态/读写穿透/失效/fence-CAS/租户与逻辑删除交互/批量一致性/宿主边界登记表，wire 消费 nop-cache `Cache` trait）。

### 四类支持边界表（INV-DY1）

| 类 | 可读 | 可写 | 进 flush 写集（主表 INSERT/UPDATE 列） | 进 session 级联 | 形态 |
| --- | --- | --- | --- | --- | --- |
| compute | yes | no | no（只读投影，不落写集） | no | `ComputeGetter` 注入闭包（上游 `IComputePropModel.getValue` IEvalAction 投影） |
| component | yes | yes（嵌套面） | yes（嵌套列映射进主表 SQL） | yes | `OrmComponentModel` 声明式 prop→column 映射（`IEntityComponentModel.getColumnPropIdMap` 投影） |
| view | yes | no | no（只读，排除出 INSERT/UPDATE） | no | `view_fields` 声明式字段表（`OrmViewEntityModel`/ViewField 只读位投影） |
| domain | — | — | 经 stdSqlType↔stdDataType 映射扩列 | — | WI1 `OrmDomainModel`/`sync_column_domain` wire 消费（`OrmDomainModel.java` 投影） |

### 竖切片 case 表（权威面；裁定 4）

| case | 操作序 | 派发 SQL 序 / 结果 / 错误投影 |
| --- | --- | --- |
| C1 读 get 命中 | 桥内 INSERT 落行 → `OrmSession::get("User","7")` | 1 条 `INSERT INTO t_user (id, name, tenant) VALUES (?, ?, ?)`；结果 Managed + props 逐字（name=n1/tenant=t0）；装载经内存桥闭包零额外 SQL |
| C2 读 get miss | `get` 行缺 → `load` | 零 SQL；结果 None + identity map 该实体 MISSING（get-miss→null 分叉） |
| C3 写 save→flush | `Session::attach(t_user,[id,name,tenant])` → `flush` | `INSERT INTO t_user (id, name, tenant) VALUES (?, ?, ?)` 逐字 + 绑定值参数化；桥内行集落位（id=7/name=n1）；flush 后脏清空 |
| C4 写最小更新集 | C3 后 `set(name=n2)` → `flush` | 第 2 条 `UPDATE t_user SET name = ?`（仅变更列）；桥内 name=n2、tenant 不变 |
| C5 flush 失败投影 | `fail_on("INSERT INTO t_user", -1)` → `flush` | `SessionError::EFlushFailed(t_user)`；脏标记保持可重试；撤销注入后重试成功 |
| C6 事务提交 | `with_tx`（1 条 UPDATE） | 事件序 `TxBegin → Exec("UPDATE t_user SET name = ?") → TxCommit` |
| C7 事务回滚 | `with_tx` body 抛错 | 事件序 `TxBegin → Exec → TxRollback`；先前 Exec 保留（确定性桥不做回滚值恢复——值恢复归 WI9 事务语义边界 Non-Goal 沿用） |
| C8 租户 fill+filter | `tenant_fill`（空租户）→ 写桥 → `apply_tenant_filter` | fill 后 tenant=t9 落 INSERT 第 3 列；过滤条件逐字 `t_user.tenant = :tenant`；`disabled` 位零注入 |
| C9 跨租户 fail-closed | `tenant_protect`（实体 t1 vs 上下文 t9） | 错误投影 `TenantError::ETenantOtherTenant("User","t1","t9")` |
| C10 逻辑删除 + 动态实体 + WI9 carrier | `delete_flag_filter`/`compile_sql` + `DynamicOrmEntity` → `OrmSession::save` | 读计划逐字 `SELECT * FROM t_user WHERE id = 7 AND deleted = 0`；动态实体经同一 session 面派发 `SaveOp(User,#7)`；`WI9_CACHE_CARRIER` 占位已由 WI9 消费兑现为真实 face 披露（实现见 C11/C12 与 `src/cache` 面） |
| C11 WI9 二级缓存消费 | `slice_cached_props`（store 开关 + 模型位双半区） | 默认关 → 直接 loader；显式开启 → region 读穿透回填 + 二次读命中（loader 恰一次）；flush 后失效 → 再读重新穿透（`WI9_CACHE_CARRIER` 占位消费兑现：占位→实现差异见 slice INV-SL3） |
| C12 WI9 租户键隔离切片 | `slice_cached_props`（t1/t2 同 id） | t1 回填值对 t2 不可见（租户前缀复合键 `t1:7` ≠ `t2:7`；t2 读 miss 走自身 loader） |

### 测试入口增量

`dynamic` + `ext` + `slice` 三包 test 块增量：dynamic 8（列存取/边界表/compute/component/view/domain/session 接线/响亮投影）+ ext 3（实体/DAO/方言扩展点）+ slice 10（case 表 C1~C10 逐字断言）= 21 块。WI9 增量：`cache` 包 13 test 块（五契约族 + 边界登记 + 版本化值兼容解包）+ slice C11/C12 两块（占位消费 + 租户隔离切片），WI13 增量（shard 毛增 3/净计 +1——删旧钉 1 + 增 2、txn 2、logical_delete 4 = 净计 +7 块）后包级合计 135 test 块，四后端绿（全树现值以 WI13 门禁实测为准）。
