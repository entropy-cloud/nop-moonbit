# 持久化、ORM、EQL 与事务

> 何时读我：要移植 Nop 的数据访问层、理解 ORM 模型与 EQL、或在 MoonBit 里设计数据库访问边界时。
> 证据：`~/app/nop-entropy/nop-persistence/` 源码，`~/app/nop-entropy/docs-for-ai/02-core-guides/{eql-and-database-compatibility,orm-model-design,datasource-and-readwrite-splitting,logical-deletion,tenant-model}.md`、`service-layer.md`。`[S]` 官方文档/源码。

## 1. 模块地图

`nop-persistence/` 的子模块：

| 子模块 | 职责 | MoonBit 相关性 |
| --- | --- | --- |
| `nop-dao` | 数据访问抽象、Session、事务、数据源 | 中（抽象可参考，JDBC 否） |
| `nop-orm` | ORM 运行时（实体映射、会话、懒加载、拦截器） | 低-中（运行时绑定 JVM/DB） |
| `nop-orm-model` | ORM 模型（实体/列/关系） | **高**（纯数据模型） |
| `nop-orm-eql` | EQL：解析、语义分析、方言转换、SQL 生成 | **高**（编译器！） |
| `nop-orm-drivers` | es / mongo / redis / tdengine 等非关系驱动 | 低 |
| `nop-orm-data` / `nop-orm-geo` / `nop-orm-pdm` | 数据装载、地理类型、PDM 模型 | 中 |
| `nop-orm-rpc` | 远程 ORM | 低 |
| `nop-orm-migration` | 分片扩容/机房迁移的状态机编排 | 中（状态机可移植） |
| `nop-cdc` | CDC 捕获 | 低 |
| `nop-nosql` | NoSQL 抽象 | 低 |
| `nop-dbtool` / `nop-db-migration` | 数据库工具与迁移脚本 | 中（SQL 文本生成） |

## 1.1 代理与拦截器：真实机制（不要误写成 AOP）

nop-orm 的核心**不做字节码增强，也不用 Spring AOP 生成实体代理**：实体是由模型生成的普通类（`IOrmEntity`），Session 是显式的。但有两处“代理/拦截”是真实存在的，且是显式机制 `[S]`：

- **会话身份图中的 PROXY 状态**：`OrmEntityState` 共 7 个状态 `TRANSIENT / SAVING / PROXY / MANAGED / MISSING / DELETING / DELETED`。`IOrmTemplate.load(entityName, id)` 在记录不在 Session 时创建一个代理占位对象（“新建代理对象，未从数据库装载”），`get(...)` 则直接装载。`MISSING` 表示代理装载失败。这不是 Hibernate 式的字节码懒加载代理，而是 Session 内的占位状态。
- **显式拦截器链**：`IOrmInterceptor` 提供 `pre/post Save/Update/Delete/Load`、`preFlush/postFlush` 等钩子（`MultiOrmInterceptor` 聚合、`XplOrmInterceptor` 用 XPL 配置）。`nop-sys` 用它做审计等横切逻辑。它是接口回调列表，不是 AOP 代理。

对移植的含义：这两块都是**纯状态机 + 回调链**，比“AOP 魔法”容易移植得多；难点不在这里。

## 2. EQL：最值得移植的部分

`eql-and-database-compatibility.md` 的定义 `[S]`：

- **EQL = 标准 SQL + 实体关联属性自动展开**。它不是新语言，而是在 SQL 语法上加实体属性导航：

```sql
-- EQL
SELECT o.id, o.customer.name FROM NopAppOrder o WHERE o.customer.status = 1

-- 等价 SQL（需要手写 JOIN）
SELECT o.ID, c.NAME FROM APP_MALL_ORDER o
  LEFT JOIN APP_MALL_CUSTOMER c ON o.CUSTOMER_ID = c.ID
  WHERE c.STATUS = 1
```

- `<eql>` 与 `<sql>`：EQL 用实体名 + 属性名（驼峰）、自动 LEFT JOIN、自动方言适配；原生 SQL 直接执行。**规则：能写 EQL 就不写 SQL。**
- 可用性 = **grammar 接受度 ∩ 方言能力位 ∩ 方言继承链**。语法接受不等于目标数据库能执行（例如 H2 不支持 `LATERAL`，必须避开）。
- 支持窗口函数、LATERAL、CROSS JOIN 等；能力位（如 `supportLateral`）在编译期决定是否报错。

为什么适合 MoonBit：EQL 是一个完整的**语言前端**（词法/语法/AST/语义/代码生成），正是 MoonBit 的强项，而且完全不依赖数据库即可测试（输入 EQL 文本，输出 SQL 文本 + 错误）。

## 3. 事务与服务层

`service-layer.md` 的规则 `[S]`：

- BizModel 的 mutation 方法**默认**被事务装饰器包裹（含无 `<txn>` 声明和后台直调路径）；再叠 `@Transactional` 是冗余而非禁止。
- `@SingleSession` 是 **non-BizModel** 场景（定时任务、独立 service bean）的注解，BizModel 上不需要。
- `txn().afterCommit(...)` 只有在已在事务中时才能注册。
- `IServiceContext context` 作为最后一个参数，承载用户身份、数据权限、缓存与事务上下文；跨服务调用必须透传。

对 MoonBit 的含义：**事务是宿主能力**，MoonBit 侧能做的是显式的边界模型：

```moonbit
///|
pub fn[T] with_transaction(conn : Connection, f : (Txn) -> T raise) -> T raise {
  let txn = conn.begin()
  errdefer txn.rollback()      // 出错时回滚；正常路径不执行
  let value = f(txn)
  txn.commit()
  value
}
```

MoonBit 侧事务语义面落位 `modules/nop-dao/src/txn`：`TxTemplate::run_in_transaction` 承载 `ITransactionTemplate` 缺省 REQUIRED 传播、REQUIRES_NEW 挂起/恢复与组子事务 Join、`run_without_transaction`、`TransactionListener` afterCommit/afterRollback 事件序、`@Tx`/mutation 默认事务/服务级拦截投影、`@SingleSession` 方法域 session 复用与读写分离只读路由（PRIMARY/UNSET→写库；读面 per-replica 冷却/阈值/时钟 seam/时间半开，冷却副本跳过不落写库，全不可用显式失败——WI13 OA-3 上游语义）——事务边界 = 宿主注入闭包（`TxResource`），事件序可观察断言；物理连接与 commit/rollback 执行仍属宿主。

MoonBit 侧多租户/逻辑删除/分片运行时面落位 `modules/nop-dao/src/tenant`、`src/logical_delete`、`src/shard`：租户面承载 `ContextProvider.currentTenantId()` 注入 trait（`TenantProvider`）、persist 前空租户填上下文与跨租户 fail-closed 保护（`EntityPersisterImpl` L447-467/L652-661 投影）、SQL 侧 tenant eq 自动过滤注入（GenSqlHelper 投影，注入可观察）、临时切换全路径恢复与 `orm_disableTenantFilter` 跳过位、`DEFAULT_TENANT_ID="0"` 缺省位、session 一级缓存按 tenantId 分桶与 VFS 资源租户隔离声明；逻辑删除面承载 onSave 删除标志/版本自动初始化、删除转 UPDATE（flag=1 + `newDeleteVersion`，同列仅写版本）、查询自动补 `flag = 0` 过滤与 `orm_disableLogicalDelete`/`compileSql(disableLogicalDelete)` 绕过位；分片面承载 `MissingShardPolicy` 四值闭集（缺分片键 FAIL 抛 `ERR_ORM_SHARD_CONDITION_MISSING` fail-fast）、selector/`ForcedShardSelector`/fanout 归并投影并 wire 消费 db-schema 已交付的 `shardTableName ?? tableName` N 表展开面——租户上下文源/版本源/物理路由均为宿主注入闭包；编译缝注入已交付（`compile_sql` 租户 eq `TENANT_PARAM` 参数槽 + flag 过滤，WI13 OA-1）与 fanout 空全集 fail-closed（`ERR_ORM_SHARD_FANOUT_NOT_SUPPORT`，WI13 OA-2）；编译期默认过滤本体在上游 nop-orm-eql 模型感知编译层，一般 AST 注入/ShardMarkerInjector/fanout 归并引擎资格残余面归 ISS-0059。

（`Connection`/`Txn` 是 FFI 外部类型；不能假设 MoonBit 能直接开数据库连接。片段已在独立 probe 中通过 `moon check --deny-warn` 的语法检查。）

## 4. 实体、DTO 与权限

- 实体优先：`CrudBizModel.get()` 返回 `T extends IOrmEntity`，GraphQL 按 selection 取字段，xmeta 控制可见性。
- DTO 用于多字段返回（`@DataBean`）或跨边界传输。
- 数据权限：`checkDataAuth` / `checkMetaFilter` 在 `I*Biz.get()` 等入口触发；关联读取用实体关系 getter 更直接。
- 多租户与逻辑删除是查询过滤器（`tenant-model.md`、`logical-deletion.md`）。

MoonBit 侧：没有 AOP/动态代理，权限与租户过滤要变成**显式的查询构造参数**或包装函数，而不是注解切面。

## 5. 移植结论

| 部分 | 结论 |
| --- | --- |
| ORM 模型类型（Entity/Column/Relation） | ✅ 移植 |
| `stdSqlType` ↔ `stdDataType` 映射 | ✅ 移植（见 model-first 文档） |
| EQL 词法/语法/AST/方言转换/SQL 生成 | ✅ **优先移植** |
| DDL / 迁移 SQL 生成 | ✅ 可移植 |
| ORM Session、懒加载、JDBC 驱动、连接池 | ❌ 宿主/重写 |
| 事务执行 | ⚠️ 语义模型可移植，执行靠宿主 |
| BizModel / GraphQL 执行器 | ⚠️ 执行器可移植，HTTP/权限切面不可 |
| 分片迁移状态机 | ✅ 状态机纯逻辑 |

## 6. MoonBit 设计草图（EQL 前端）

```moonbit
///|
pub(all) enum Dialect {
  Postgres
  MySQL
  H2
  Oracle
}

///|
pub(all) struct Capability {
  support_lateral : Bool
  support_window : Bool
}

///|
pub(all) enum SqlExpr {
  Column(qualifier~ : String?, name~ : String)
  Binary(op~ : String, left~ : SqlExpr, right~ : SqlExpr)
  Select(columns~ : Array[SqlExpr], from~ : SqlExpr, where_~ : SqlExpr?)
}

///|
pub fn parse_eql(input : StringView) -> SqlExpr raise EqlError { ... }

///|
pub fn to_sql(expr : SqlExpr, dialect : Dialect, cap : Capability) -> String raise EqlError { ... }
```

测试可以完全脱离数据库：`parse_eql(...)` 的 AST 快照 + `to_sql` 的字符串对比 + 错误分支。

## 6.1 MoonBit 侧的外部数据库现状（2026-12-22 语料调研）

- **标准接口层**：`moonbitstack/moondb`（`~/ai/moonbit/ecosystem/moonbitstack/moondb`）是社区的统一驱动契约（`Value`/`Row`/`ExecResult`/`DbError`/`Driver`），对标 Go 的 `database/sql/driver` 与 Python DB-API 2.0；零依赖、纯接口、四个后端都能编译，连接池分 `moondb/pool`（同步）与 `moondb/apool`（异步）。它刻意不做连接、协议和 SQL 构建。
- **SQLite**：`moonbit-community/sqlite3.mbt`（native 内置 SQLite 3.49.1，wasm 用 moonrun 的 host imports）、`kkkiio/sqlite.mbt`（native 链接系统 libsqlite3 + JS/Node）、`mizchi/sqlike`（纯 MoonBit 的 SQLite 子集，浏览器/Node + IndexedDB）。
- **PostgreSQL**：`moonbit-community/postgres.mbt`（client + pool，native+wasm，走 wire protocol）、`bikallem/pgsql`（PostgreSQL wire protocol v3，native-only，依赖 async）。
- **Redis**：`oboard/moonbit-redis`（含内存版 `miniredis`）。
- **MariaDB/MySQL**：`bikallem/mariadb.mbt`（C 绑定，alpha）。
- **ORM/查询层**：`oboard/morm`（明确“无运行期反射”）、`moonbitstack/moonorm`。

结论：MoonBit **能**访问外部数据库，路径是 C FFI（native）、host imports（wasm）或纯 MoonBit wire protocol + async socket；但**没有 JDBC**，也没有 JVM 那样的统一标准。移植 Nop 时，EQL/SQL 生成可以留在 MoonBit kernel，真正执行要么交给 JVM 宿主（JDBC），要么在 MoonBit 侧接一个上述驱动。

## 7. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 在 MoonBit 里照搬 JDBC/连接池 | FFI 或宿主进程 |
| 把 `@Transactional` 注解逻辑直译 | 显式 `with_transaction` 包装 |
| 假设语法接受就能在目标库执行 | 方言能力位 + 测试 |
| 忽略租户/逻辑删除过滤 | 显式查询条件 |
| 用反射拦截器做权限 | 显式检查函数 |
| ORM 运行时与模型混为一谈 | 模型可移植，运行时不可 |

## 8. 证据

- `~/app/nop-entropy/nop-persistence/`（14 个子模块）
- `~/app/nop-entropy/docs-for-ai/02-core-guides/eql-and-database-compatibility.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/service-layer.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/{orm-model-design,datasource-and-readwrite-splitting,logical-deletion,tenant-model}.md`
- 模型与生成链：`model-first-and-codegen.md`

## 9. 移植难度评估

规模（实测，`[S]`）：

| 模块 | 文件 | Java 行 |
| --- | --- | --- |
| `nop-orm-eql` | 348 | 75,484 |
| `nop-orm` | 361 | 63,543 |
| `nop-dao` | 198 | 28,423 |
| `nop-orm-model` | 105 | 15,171 |
| 合计（核心四块） | 1,012 | 182,621 |

分块评级：

| 部分 | 难度 | 理由 |
| --- | --- | --- |
| ORM 模型/元数据（`nop-orm-model`） | 低–中 | 纯数据模型 + 校验 |
| EQL 前端（`nop-orm-eql`） | 中 | 词法/语法/AST/语义/方言/SQL 生成；MoonBit 强项，可完全离线测试 |
| 实体状态机 + Session 身份图 + persister | 中–难 | 7 状态 enum + Map + 参数绑定都是纯逻辑；JDBC 边界是唯一硬点 |
| 拦截器链（审计/多租户/逻辑删除） | 低–中 | 回调链 + 显式上下文 |
| DAO/JDBC/连接池/事务/方言驱动（`nop-dao`） | 难 / 宿主 | 绑定 JVM JDBC；MoonBit 侧只能 FFI 或交给宿主 |
| 代码生成（orm.xml → 实体/DAO） | 中 | 模板 + 字符串/AST 生成 |

结论：**nop ORM 的可移植面比 Hibernate 类 ORM 大**，因为实体是普通数据、Session 显式、没有字节码代理。一个现实的切分是：

1. 先移植模型 + EQL + DDL/SQL 生成 + 状态机逻辑（约 10 万行的纯计算部分）；
2. JDBC/事务/连接池/驱动留在宿主（或用 `moondb` 契约接一个 MoonBit 驱动）；
3. 拦截器的语义用显式包装函数实现，不做 AOP。

这不改变 `platform-landscape.md` 的相关性评级（持久化=中），但把“中”具体化为“核心可移植、边界在数据库宿主”。

> MoonBit 交付对照：ORM 模型/DDL/迁移生成面已落地 `modules/nop-orm-model`（模型+类型映射+DDL+diff）与 `modules/nop-dbtool`（元信息 wrapper+同步排序+外部输出契约投影：diff/useless-diff/type-change 外部形、reverse-db 边界 `oracle-reverse` 词表单项+不支持项显式拒绝、dbtool CLI 命令面投影、real-db 兼容矩阵 12 方言×7 维=84 格显式登记（77 `not-run(host-unavailable)`+H2 5 可验证通道维+pool/TLS 2 宿主边界行）+逐方言 live-schema 声明面投影+H2 离线形纯逻辑链延展+WI6 162 个内置 orm 族三层 schema/DDL 证据链（层 1 对象集闭合 162 项全枚举×13 real-db=2106 闭合格+8 非 DDL 注册对象行注记+check-orm-closure 162/82/80/278/64/98 口径对账；层 2 规范化 schema 语义 11 维逐方言投影+每方言实名逐位锚；层 3 DDL 顺序/幂等位矩阵 24 格 22 `not-run(host-unavailable)`+H2 离线形——全量逐位文本对照与真实连接=parity live CI；向量数据 GENERATED 单载体自固定 pin inventory 再生，禁手写转写）——真实连接=宿主/parity live CI）；驱动/session 面=`modules/nop-dao`（自 nop-eql 迁出）；ORM 扩展模型支持边界已交付 `modules/nop-dao/src/dynamic`、`src/ext`、`src/slice`（`DynamicOrmEntity` 动态实体 map 存取经同一 session 面；compute/component/view/domain 四类支持边界表——compute 只读投影不落 flush 写集、component 嵌套列映射进主表 SQL + session 级联、view 只读排除出 INSERT/UPDATE、domain 经 WI1 stdSqlType↔stdDataType 映射扩列；自定义实体/DAO/方言三扩展点注册/替换面，方言扩展 wire 消费 WI6 `Capability` 零 SQL 生成重建；端到端读/写/事务/租户竖切片 case 表权威面在 `modules/nop-dao` 的 module README 竖切片节——桥接 DB = 注入 Driver 确定性内存桥）；ORM 二级缓存/失效面已交付 `modules/nop-dao/src/cache`（region 按 entityName 命名、键形态 idString/租户前缀复合键/`isGlobalUniqueId` 免前缀、`useGlobalCache` 模型位双半区默认关显式启用、读穿透回填版本化值 + 写穿透 put 位投影 + 一级命中优先、save/update/delete flush 路同一 evict + 事务级聚合 evict listener（afterCommit 派发/ROLLBACK 仅清理，零 event bus）、GenerationFence 世代围栏（readGen == fenceGen CAS 唯一回填公式，迟到回填必败）、租户键隔离、逻辑删除转 UPDATE 同一失效路（delVersion 推进旧值不可命中）、批量逐键聚合 evict + updateByQuery/deleteByQuery region 级聚合失效；wire 消费 `nop-cache` `Cache` trait 零本体改动；宿主分布式缓存边界登记表显式四行——分布式失效广播/分布式缓存簇/removeAsync/真实时钟 TTL 归宿主，声明不实现；`WI9_CACHE_CARRIER` 占位已消费兑现为真实 face 披露）；本页其余运行时面按 ISS-0009 归 moonorm/宿主。
