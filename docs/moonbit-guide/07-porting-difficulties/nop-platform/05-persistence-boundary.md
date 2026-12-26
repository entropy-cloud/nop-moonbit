# 持久化边界：JDBC/DAO/session → MoonBit kernel + host 驱动适配

> 源项目：nop · 影响面：平台层持久化全链（nop-dao JDBC 面 / nop-orm session 语义 / 方言与参数绑定 / 与 nop-dao 事务的耦合） · 证据：`/Users/abc/app/nop-entropy`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M2-WI10 · 对应盘点：[00-inventory.md](00-inventory.md) D5（严重度=高） · 语言构造依据：[../../03-engineering/ffi-and-backends.md](../../03-engineering/ffi-and-backends.md)（下称「ffi guide」）、[../../02-language/types-and-patterns.md](../../02-language/types-and-patterns.md) · 上游衔接：[04-concurrency-and-transactions.md](04-concurrency-and-transactions.md)（WI9 事务语义表）、[03-value-and-numeric-model.md](03-value-and-numeric-model.md)（WI8 `Value` 绑定值表示）

## 1. 问题

nop 平台的持久化是「JDBC 直连面 + ORM session 语义 + 方言适配」三层叠加。最底层 `IJdbcTemplate`/`JdbcTemplateImpl` 直接消费 `java.sql` 全家：连接从事务对象懒取（`currentConnection` 把 `ITransaction` 向下转型为 `IJdbcTransaction` 后取 `getConnection()`，`JdbcTemplateImpl` 第 130/231 行），语句经 `JdbcHelper.prepareStatement` 构造 `PreparedStatement`（第 326/364/431 行），读取走 `ResultSet`（`JdbcComplexDataSet` 包装），元数据探测直接用 `DatabaseMetaData`（`getIndexInfo`/`getTables`/`getColumns`/`getImportedKeys`，第 789/825/863/870 行）；读写分离经 `ReadWriteHint` 的 `ThreadLocal` 提示路由（`withTxnForSql` 第 236-247 行）。中间层 ORM 在 JDBC 上复刻 Hibernate 的 session 语义：`IOrmSession` 提供 `isDirty`/`flush`/`evict`/`reset`/`attach`/`detach`/`save`/`refresh`/`lock`（`IOrmSession.java` 第 46/51/90/107/207/218/144/171/193 行），实现 `OrmSessionImpl`（1577 行）用 `dirty` 标志 + 实体级脏标记 + batchActionQueue 驱动 flush（第 106/177-178/189-240 行），懒加载依赖实体代理（`IOrmEntityEnhancer`，与 WI7 反射难点耦合）。最上层 DAO 是 provider 模式：`IDaoProvider.dao(entityName)` 按实体名发放 `IEntityDao<T>`（`IDaoProvider.java` 第 15-25 行），`IDaoComponent`/`IDaoEntity` 是实体侧最小接口——语料中不存在字面 `IDao.java`（WI10 review #review-20261223-wi10-persistence-boundary-1-5a19c6e3 P2 处置）。方言差异集中在 `IDialect`（分页 handler、标准→原生类型映射、转义、批量/超时能力开关，`IDialect.java` 第 38-73 行），分页有 Limit/Offset 与 Offset/Fetch 两族 handler。

MoonBit 侧没有任何一层有直接对应物：无 JDBC（语言与各后端运行时都不带数据库能力，真实驱动必然在 host 侧）、无动态代理（懒加载代理不可照搬，WI7 已裁决 trait/注册表）、无线程池（连接池的「池」语义在单任务作用域下退化）、无 `DatabaseMetaData` 等运行期探测面。因此要回答四个子问题——(a) JDBC 面（Connection/Statement/ResultSet/元数据）如何收窄为 kernel trait + 按后端的 host 驱动适配；(b) 连接/会话生命周期（session attach/detach/flush、脏跟踪、session 缓存一致性）如何用显式 session 对象 + kernel 管理的脏跟踪边界重建；(c) SQL 方言与参数绑定（分页、类型映射、转义）如何变成方言表 + 经 WI8 `Value` 的绑定值；(d) session 生命周期如何与 WI9 事务语义表对接（session × transaction 耦合）。

## 2. 约束与不变量

移植后必须保持以下行为不变量（编号供 §6 验收引用）：

1. **INV-S1 事务内 session 绑定**：session 的连接获取必须挂接在 WI9 事务作用域上（Java 侧连接来自 `IJdbcTransaction.getConnection()` 懒取路径且在事务 open 时缓存自主库，`JdbcTransaction.java` 第 27/72/106 行；「活动事务内一律主库」一致性契约见 `JdbcTemplateImpl` 第 236-247 行注释）——MoonBit 侧 session 在 `with_tx` 作用域内取用同一驱动资源，事务收尾（`defer`/`protect_from_cancel`，WI9 INV-C3）负责连接释放。
2. **INV-S2 脏跟踪一致性**：flush 成功后清空脏标记；flush 中 driver 执行失败时脏标记保持（重试 flush 不被 `!dirty` 短路）；flush 窗口内新产生的脏修改不得被静默丢弃——逐条对应 `OrmSessionImpl.flush` 第 199-233 行的裁定注释（plan 2517 R2-14 裁定⑫/plan 2587）。
3. **INV-S3 参数化不可退化**：所有 SQL 经占位符 + 绑定值执行，值文本永不拼接进 SQL（Java 侧 `SQL` 对象 + `JdbcHelper.prepareStatement` 即参数化通道；SQL 注入面收敛在方言表的标识符转义一处——`DialectImpl.escapeSQLName` 第 636 行、`escapeSql` 第 756-757 行）。
4. **INV-S4 session 内读写一致**：同一 session 内先读后写再读命中同一实体实例（identity map 语义，`IOrmSession.getSessionCache` 第 60 行 + `OrmSessionEntityCache`）；`evict`/`detach` 后不再参与 flush（`IOrmSession.java` 第 84-91、212-218 行注释）。
5. **INV-S5 回滚后 session 状态恢复**：`reset` 的「新增删除、修改复原、删除取消」语义（`IOrmSession.java` 第 101-107 行）在事务 rollback 路径上成立——快照/恢复是 WI9 `with_tx` 失败分支的必达动作。
6. **INV-S6 方言确定性**：同一逻辑查询在某方言上生成的分页/类型/转义输出由方言表唯一决定（Java 侧对应 `IDialect.getPaginationHandler` 第 52 行、`stdToNativeSqlType` 第 44 行、`LimitOffsetPaginationHandler`/`OffsetFetchPaginationHandler` 两族，`LimitOffsetPaginationHandler.java` 第 15-16 行）；同输入必同输出且可逐格对照。
7. **INV-S7 后端能力差异显式化**：驱动能力按后端登记（native C FFI / js 宿主 driver / wasm·wasm-gc host import），不以单后端通过冒充全后端等价（对应 ffi guide §1「永远用 `moon test --target all` 验证」与 WI9 INV-B1 同纪律）。

MoonBit 侧硬约束：真实数据库驱动只能落在 host 侧（ffi guide §8 决策清单：调用现成 C 库 → `native-stub`；浏览器/Node API → `extern "js"`；各后端能链接的驱动集合完全不同）；**trait 不能直接作为字段/参数类型**（本 WI scratch 实测报错 `` `Driver` is a trait, not a type ``——需类型参数 `D : Driver` 约束注入，types-and-patterns 的泛型约束记法）；无线程池，连接「池」在单任务作用域下退化为「作用域一条连接」；懒加载代理需 WI7 的显式包装/批量加载队列（`IOrmBatchLoadQueue`，`IOrmSession.java` 第 70 行）承接，本文档只定边界不展开。

## 3. 候选方案（含否决理由）

### 候选 A：逐后端全 FFI 原生驱动（kernel 直接绑定 libpq/sqlite3 等 C 驱动，绕过抽象）

思路：跳过 kernel trait，按数据库 × 后端直接写 `extern "C"`（native-stub）/`extern "js"` 绑定，`JdbcTemplateImpl` 的调用面逐点翻译。

- 优点：每条路径最优性能，无间接层。
- 缺点（否决理由）：**维护成本 = 数据库数 × 后端数**，且 js/wasm 后端根本不能链接 C 库（ffi guide §1：C stub 仅 native；§4 js 走宿主值）——「全 FFI」在四后端上本来就只能是「各自 FFI」，同一 kernel 调用面没有编译期共同契约（INV-S7 无法成立）；元数据探测面（`DatabaseMetaData` 五类调用，`JdbcTemplateImpl` 第 789-882 行）每驱动重写。**否决：抽象缺失 + 面积爆炸。** [S]（ffi guide §1/§3/§4 后端能力表）

### 候选 B：每后端 host driver import 直译（无 kernel trait，MoonBit 侧仅薄封装各宿主驱动）

思路：js 后端 `extern "js"` 包 pg/better-sqlite3，native 后端 C stub 包 libpq/sqlite3，wasm/wasm-gc 由宿主 import 注入——各封装直接暴露给业务层。

- 优点：迁移路径短，每后端可用成熟宿主驱动。
- 缺点（否决理由）：各宿主驱动的 API 形状、错误语义、事务原语（begin/commit/rollback 或 autocommit 开关）不同，业务层直接消费会得到**每后端一套语义**（WI9 候选 D 同一否决逻辑）；session/脏跟踪/方言逻辑无处安放（它们是 kernel 逻辑，不该知道驱动从哪来）。**否决：语义分叉不可验收；驱动差异必须被 kernel trait 吸收。** [S]

### 候选 C：kernel 最小 `Driver` trait + host 驱动适配层 + 显式 session 脏跟踪（推荐，见 §4）

思路：kernel 侧定义最小驱动面 `Driver`（execute + begin/commit/rollback，见 §5）与显式 `Session`（attach/set/flush 生成参数化 `SqlDesc`）；每后端一个适配器把 `Driver` 落到真实驱动（native：C stub libpq/sqlite3；js：`extern "js"` 宿主 driver；wasm/wasm-gc：host import）；方言差异由方言表在生成 `SqlDesc` 前吸收，绑定值经 WI8 `Value`；session 生命周期与 WI9 `with_tx` 作用域绑定（INV-S1/S5）。

- 优点：共同契约编译期成立（`D : Driver` 约束）；SQL 生成与驱动执行解耦，参数化面（INV-S3）可独立测试；mock driver 让 session/事务语义在四后端全绿验证（§5 实测）。
- 缺点：适配器层本身是真实工作量（连接生命周期、错误翻译、类型映射）；host import（wasm/wasm-gc）本仓库无现成样例（ffi guide §5 `foreign_library` 亦 `[U]`），需 §7 R-4 实测。
- 结论：**推荐**，scratch 最小验证通过（见 §5）。 [V]

### 候选 D：嵌入式 SQLite 统一底座（全后端一份 SQLite，方言坍缩为一种）

思路：所有后端统一经 SQLite（amalgamation C 或 wasm 版）执行，方言表退化为一张。

- 优点：单方言、单驱动，测试与部署最简。
- 缺点（否决理由）：**方言坍缩是假象**——nop 语料的方言面（`IDialect` 能力开关、分页两族、`UpsertStyle`，`UpsertStatements.java`）服务的是生产数据库矩阵（MySQL/PG/Oracle 类），SQLite 只能作为开发/测试底座不能替代方言表；且 wasm 线性内存后端不能编 C amalgamation（ffi guide §1），「统一底座」仍要在 js/wasm 上换 wasm 版 SQLite（又回到候选 B 的每后端宿主形态）。**否决：降级为测试夹具（mock driver 的真实化选项），不作为方案主轴。** [S]

### 候选 E：`moondb` 驱动（roadmap WI10 条目点名的 MoonBit 生态驱动）

思路：以 `moondb` 作为 MoonBit 侧统一数据库驱动，`Driver` trait 直接落 `moondb` 实现。

- 优点：若成熟，则 native/js 等后端可共享一套 MoonBit 原生驱动实现，候选 C 的适配器层被显著压缩。
- 缺点（否决理由）：本仓库 guide 未记载 `moondb` 的 API 面（ffi guide、async guide 均无条目），仓库依赖清单中未引入该包，四后端可用性与事务/参数化语义**无本仓库实测证据**（盘点 D5 与 roadmap 仅以「host or `moondb` driver」并列提出，无定稿 API）。**否决（当下）：证据不足，不作为推荐方案；作为 §7 R-5 观察项保留——若 `moondb` 稳定且四后端可用，它就是候选 C 的一个 `Driver` 实现，接口不变、无返工。** [U]

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐候选 C**：kernel 最小 `Driver` trait（execute + 事务三步）+ 按后端 host 驱动适配层 + 显式 `Session` 脏跟踪 + 方言表 + WI8 `Value` 绑定值。

- **可行性**：kernel 侧全部构造为 guide 记载能力（trait + `impl Trait for Struct with`、泛型类型参数约束 `D : Driver`、enum/match、`Array`/`Map`、`raise`/`try catch`——scratch `moon check --deny-warn` 0 告警 + `moon test --target all` 四后端 9/9 全绿，见 §5）；host 侧按 ffi guide 的三条既有通道落驱动（见下方矩阵）。一个 scratch 实测的工具链事实：**MoonBit 当前不允许 trait 直接作为字段/参数类型**（报 `` `Driver` is a trait, not a type ``），session 经类型参数注入驱动——推荐方案按此定型。[V]
- **优雅**：三个 Java 概念各有一个对齐结构：`IJdbcTemplate`/`Connection` 面 ↔ `Driver` trait（每后端一个 `impl Driver for XxxDriver`）；`IOrmSession` 脏跟踪 ↔ 显式 `Session` 的 `dirty` 属性名列表 + 状态机（无代理、无反射，`set` 即登记脏，`flush` 按状态机产出 INSERT/UPDATE/DELETE 的 `SqlDesc`）；`IDialect` ↔ 方言表（分页两族、类型映射、标识符转义收敛为纯函数，输入经 WI8 `Value`）。`IOrmSession.reset`/rollback 语义由快照/恢复（snapshot/restore）显式表达，`IOrmSession.attach/detach`（第 207/218 行）对应 session 实体进出列。
- **效率**：flush 生成 `SqlDesc` 是字符串拼接占位符 + 数组拷贝，每脏实体一次；无代理拦截开销（懒加载改批量队列显式触发）；真实驱动执行开销由 host 层决定，kernel 侧无额外间接层（泛型约束静态分派）。会话缓存在单任务作用域下就是普通 `Map`，无并发容器开销。
- **取舍声明**：放弃「JDBC API 完整复刻」——`DatabaseMetaData` 五类探测（`JdbcTemplateImpl` 第 789-882 行）不进 kernel trait，收窄为按需的 `Driver` 扩展方法（建表/列存在性探测在 ddl 场景才需要，WI 移植到 `nop-dbtool` 时再定）；连接池语义在单任务后端退化为作用域连接，多路复用归 host（native 服务端形态出现时再评，对齐 WI9 候选 D 的升级路径）。

**后端 × 驱动策略矩阵**（host 适配层落点，ffi guide 依据标注）：

| 后端 | 驱动策略 | FFI 形态 | 类型映射（跨边界） | 依据 |
| --- | --- | --- | --- | --- |
| native | C stub 绑定 libpq / sqlite3（服务端 PG + 嵌入 SQLite） | `extern "C"` + `native-stub` + `cc-link-flags: -lpq/-lsqlite3` | `Int32/Int64/Double/Bool(ABI int32)/Bytes`，句柄用 `#external type` 或 wrapper type | ffi guide §3 [S] |
| js | `extern "js"` 宿主 driver（Node pg / better-sqlite3 / wasm sqlite） | `#external type` 宿主连接对象；数组边界用 `FixedArray[T]` | JS 值直映；`Value` → JS 值的转换函数显式成对 | ffi guide §4 [S] |
| wasm | host import：宿主（JS 宿主环境）注入 `Driver` 实现 | `extern "wasm"` 内联 import / 宿主注入 | 经宿主 ABI（`externref`） | ffi guide §1/§2 [S] |
| wasm-gc | host import（组件模型宿主） | 同 wasm；`foreign_library` 导出侧本仓库未验证 | 同上 | ffi guide §1/§5（`[U]`，见 §7 R-4） |

**子问题结论**：(a) JDBC 面 = `Driver` trait（execute + begin/commit/rollback）为 kernel 面，`PreparedStatement`/`ResultSet`/元数据全部收进 host 适配器，元数据探测按需扩展；(b) 会话 = 显式 `Session[D]`（attach/modify/flush + snapshot/restore），脏跟踪是 kernel 管理的纯数据边界（脏属性名列表 + 状态机），session 缓存 = session 内 identity `Map`；(c) 方言 = 方言表纯函数（分页/类型映射/转义），绑定值经 WI8 `Value`，`SqlDesc { sql, values }` 是 kernel 与驱动的唯一交换物；(d) 事务耦合 = session 生命周期挂接 WI9 `with_tx` 作用域：begin 时取快照、commit 前 flush、rollback 时恢复快照 + 驱动 rollback（语义表见 §5 `with_tx` 与 §6 A-8/A-9）。

**session × transaction 生命周期表**（衔接 [04-concurrency-and-transactions.md](04-concurrency-and-transactions.md) §4 事务语义表）：

| 阶段（WI9 `with_tx`） | session 动作 | Java 侧对应 | 不变量 |
| --- | --- | --- | --- |
| begin | 取 session 快照；驱动 `begin` | 事务 open 时连接缓存自主库（`JdbcTransaction` 第 72-106 行） | INV-S1 |
| body（读写） | attach/set/mark_deleted 累积脏 | `attach`/属性修改 `internalMarkDirty`（`OrmSessionImpl` 第 967-968 行） | INV-S2/S4 |
| commit 前 | `flush`（成功清脏；失败保留脏并使事务失败） | `OrmSessionImpl.flush` 第 189-240 行（dirty=false 移至批 DML 成功后，第 221-233 行） | INV-S2 |
| commit | 驱动 `commit` | `cleanupTransaction` → commit（WI9 语义表「事务收尾」行） | INV-S1 |
| rollback（业务异常） | 驱动 `rollback` + 恢复快照 | `reset` 语义面（`IOrmSession.java` 第 101-107 行）+ 事务回滚 | INV-S5 |
| 事务收尾（defer/nocancel） | 连接归还/关闭（host 适配器职责） | `releaseConnection`（`JdbcTransaction` 第 106-107 行 eager 路径） | INV-S1/S7 |

## 5. MoonBit 代码（[V]）

验证包（已入库，2026-12-26 迁移）：`examples/prototypes/porting_verify/persistence/`（根 moon.mod 内的包，复跑命令见下）。

**验证命令与输出摘要**（2026-12-23 实跑）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
(repo root) moon check --deny-warn -p examples/prototypes/porting_verify/persistence
(repo root) moon test --target all -p examples/prototypes/porting_verify/persistence        # → Total tests: 9, passed: 9, failed: 0. [wasm] [wasm-gc] [js] [native]（四后端全绿，无 unsupported）
```

四个后端（wasm/wasm-gc/js/native）全部 9/9 通过——本样例为纯同步 kernel 逻辑（不经 `moonbitlang/core/async`），无 WI9 的 wasm-gc async unsupported 差异；真实驱动的 host 适配层不在本样例范围（见 §7 R-4）。[V]

核心代码（与 scratch 实跑版本一致，节选主干；9 个内联测试见 scratch 文件）：

```moonbit
// 绑定值：WI8 Value 的最小投影（正式表示见 03-value-and-numeric-model.md §4）
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VBool(Bool)
  VInt(Int64)
  VStr(String)
}

// 参数化 SQL 描述：文本只含 `?` 占位符（INV-S3）
#derive(Eq, Debug)
pub struct SqlDesc {
  sql : String
  values : Array[Value]
}

// kernel 最小驱动面：JDBC 的 Connection+Statement+事务三步收窄于此；
// 真实驱动 = 每后端一个 impl Driver（native C stub / js extern / wasm host import）
pub trait Driver {
  execute(self : Self, desc : SqlDesc) -> Unit raise Error
  begin(self : Self) -> Unit raise Error
  commit(self : Self) -> Unit raise Error
  rollback(self : Self) -> Unit raise Error
}

// 内存 mock driver：记录 execute 序列供测试断言；可指定某表 UPDATE 失败模拟驱动错误
pub struct MockDriver {
  log : Array[String]
  execs : Array[SqlDesc]
  mut fail_on_table : String
}
pub impl Driver for MockDriver with execute(self, desc) {
  self.execs.push(desc)
  self.log.push("execute:\{desc.sql}")
  if self.fail_on_table != "" && desc.sql.has_prefix("UPDATE \{self.fail_on_table}") {
    raise DbError::Failed(msg="mock driver failure on table \{self.fail_on_table}")
  }
}

// 实体状态机（= OrmEntityState 最小投影）+ 脏属性名列表（= internalMarkDirty 的实体级投影）
#derive(Eq, Debug)
pub(all) enum EntityState { New; Managed; Deleted }
pub struct Prop { name : String, mut value : Value }
pub struct Entity {
  table : String
  id : Int64
  props : Array[Prop]
  mut state : EntityState
  mut dirty : Array[String]
}
// 修改属性：managed 态且值变化时登记脏（INV-S2 的登记端）
pub fn Entity::set(self : Entity, name : String, value : Value) -> Bool { /* 见 scratch */ }

// 显式 session：驱动经类型参数注入（工具链事实：trait 不能直接作字段类型）
pub struct Session[D] {
  driver : D
  entities : Array[Entity]
}

// flush：按 attach 顺序把脏实体转成参数化 SqlDesc 交给 driver；
// 成功清脏（New→Managed、Deleted 出列）；失败保留脏（可重试）——INV-S2
pub fn[D : Driver] Session::flush(self : Session[D]) -> Unit raise Error {
  // New → "INSERT INTO t (id, c1, c2) VALUES (?, ?, ?)" + [VInt(id), ..]
  // Managed(脏) → "UPDATE t SET c2 = ? WHERE id = ?" + [脏值, VInt(id)]
  // Deleted → "DELETE FROM t WHERE id = ?" + [VInt(id)]
  ...
}

// 快照/恢复（= IOrmSession.reset 的回滚语义面，INV-S5）
pub fn[D] Session::snapshot(self : Session[D]) -> SessionSnapshot { /* 见 scratch */ }
pub fn[D] Session::restore(self : Session[D], snap : SessionSnapshot) -> Unit { /* 见 scratch */ }

// with_tx：镜像 WI9 withTx 骨架（INV-S1/S5）：
// begin → 快照 → body → commit 前 flush → commit；异常 → 驱动 rollback（失败压制）→ 恢复快照 → raise
pub fn[D : Driver, T] with_tx(session : Session[D], body : () -> T raise Error) -> T raise Error { /* 见 scratch */ }
```

内联测试覆盖（9 个）：INSERT/UPDATE/DELETE 三类参数化描述逐字断言（含「值不进 SQL 文本」断言）；仅脏属性进 SET 子句；flush 后脏集清空、二次 flush 空操作；未修改实体不产生 SQL；driver 失败后脏标记保留可重试（对齐 INV-S2 的 `OrmSessionImpl` 裁定）；`with_tx` 成功路径 begin→flush→commit 的驱动日志序断言；`with_tx` 业务异常 rollback + 属性值恢复 + 无部分写入；rollback 恢复 New 态与删除标记。scratch 实测获得的工具链事实：trait 不能直接作字段/参数类型（用 `D : Driver` 泛型约束）；`String::starts_with` 已废弃（用 `has_prefix`）；`StringBuilder` 无 `append`（用 `write_string` 或数组 `join`）；`Array::length` 是方法（`length()`）。[V]

## 6. 验证计划与验收标准

测试向量来源：Java 侧语义以 `IOrmSession`/`OrmSessionImpl` 的 flush/attach/detach/reset 注释与裁定注释（plan 2517/2587）、`JdbcTemplateImpl` 的连接/语句/元数据调用点为黄金参照；MoonBit 侧全部 `moon test` 内联测试。

验收标准（逐条可机械判定）：

- **A-1** flush 生成参数化 SQL 描述（占位符 + 绑定值）而非拼接字符串——scratch 测试 `flush 生成参数化 INSERT 描述…` 含 `values` 序列断言与「值不进 SQL 文本」断言。[V]
- **A-2** UPDATE 仅含脏属性、WHERE id 绑定——scratch `managed 实体修改生成 UPDATE…`。[V]
- **A-3** flush 后脏对象集合清空，二次 flush 为空操作——scratch `flush 后脏集清空…`。[V]
- **A-4** 未修改实体不产生 SQL——scratch `未修改的托管实体不产生 SQL…`。[V]
- **A-5** driver 执行失败后脏标记保留、重试 flush 成功——scratch `driver 失败后脏标记保留…`（对齐 `OrmSessionImpl` 第 221-233 行裁定）。[V]
- **A-6** `with_tx` 成功路径驱动日志序 = begin → execute → commit——scratch `with_tx 成功路径…`。[V]
- **A-7** 事务回滚后 session 状态恢复（属性值、New 态、删除标记；无部分写入）——scratch `with_tx 业务异常…` 与 `rollback 恢复新建实体状态…`。[V]
- **A-8** scratch 独立包 `moon check --deny-warn` + `moon test --target all` exit 0 且四后端全绿（2026-12-23 实测 9/9 ×4）。[V]
- **A-9** 根工作区 scratch 交付后复跑 `moon check --deny-warn` 与 `moon test --target all` 仍全绿（unsupported 计数与既有基线一致：wasm-gc 1、native 2，均为 WI9 时代既有 async unsupported 登记）。[V]
- **A-10** 文档引用无悬空：`node tools/check-doc-references.mjs` 等 age-docs 三命令 exit 0。
- **A-11** 方言表逐格对照（完整版归 EQL/ORM 原型 WI）：对每个方言 × 分页 handler × 标准类型，生成输出与 Java 侧 `IDialect.getPaginationHandler`/`stdToNativeSqlType` 结果可逐格差分；参数化不变量（INV-S3）在方言表输出上复检。

**WI27 EQL subset 前置验收项**（P0 规则满足路径：roadmap WI27 deps 明示依赖 WI10；本 WI 的 `Driver`/`Session` 契约即 WI27 `examples/prototypes/eql_subset/` 落库层的输入契约）：

- **W-1** EQL → SQL 生成必须输出 `SqlDesc`（占位符 + `Array[Value]`），禁止值文本拼接——WI27 的 SQL emit 测试断言 `desc.sql` 只含 `?` 且 `values` 与字面量一一对应（复用 §5 `SqlDesc` 定义）。
- **W-2** EQL 分页生成走本 WI 方言表（Limit/Offset 与 Offset/Fetch 两族），每方言一个差分向量组。
- **W-3** EQL 查询执行入口以 `Driver` trait 为底（`with_tx` 作用域内 execute），原型以 mock driver 断言执行序列；真实驱动接入属 host 适配层，不阻塞 WI27 的 lexer/parser/SQL emit 验收。
- **W-4** EQL 字面量/参数映射到 WI8 `Value`（VNull/VBool/VInt/VDec/VStr），与本 WI 绑定值表示同一 enum，禁止 WI27 私定第二套值表示。

## 7. 风险与未决点

1. **R-1 host 适配层未实现**：本 WI 只交付 kernel 面契约 + mock 验证；libpq/sqlite3 C stub、js 宿主 driver、wasm host import 三通道均未实作。影响：真实数据库读写尚不可运行。观察方式：host 适配 WI 立项后按 §4 矩阵逐后端交付，每后端以 `moon test --target all` + 真实向量验收。
2. **R-2 wasm/wasm-gc host import 无仓库样例**：ffi guide §2 记载 `#external`/host import 语法，但本仓库 `examples/` 只有 c_ffi 与 js_interop 两条通道实测，wasm host import 与 `foreign_library` 均 `[U]`。影响：wasm 形态的驱动适配需先 scratch 实测。观察方式：适配 W1 号驱动时先建 `host-import-scratch` 实测。
3. **R-3 懒加载/代理联动未展开**：`IOrmEntityEnhancer` 代理与批量加载队列（`IOrmBatchLoadQueue`）与 WI7 反射替代强耦合，本文档只定「批量队列显式触发」边界。影响：懒加载语义（`load` 返回 proxy 不访问数据库，`IOrmSession.java` 第 118-127 行）需要 WI7 的显式包装方案落地后才能验收。观察方式：ORM 原型 WI 取证时专项对照 WI7 的 trait/registry 方案。
4. **R-4 元数据探测面收窄的返工点**：`DatabaseMetaData` 五类探测被移出 kernel trait（§4 取舍）。影响：`nop-dbtool`/ddl 类 WI 需要时要在 `Driver` 上扩展能力接口（trait 方法增加是破坏性变更，适配器同步改）。观察方式：ddl 移植 WI 立项时先盘点五类调用的真实消费面再定接口。
5. **R-5 `moondb` 成熟度**（候选 E 保留项）：若 `moondb` 提供稳定 MoonBit 原生驱动且四后端可用，可作为候选 C 的一个 `Driver` 实现，接口不变。影响：无返工，适配器层可选缩减。观察方式：跟踪 MoonBit 生态包发布与 guide 记载，出现稳定 API 时以 scratch 实测登记。
6. **R-6 trait 用法随上游演进**：本 WI 定型「trait 不能直接作字段类型 → `D : Driver` 泛型约束」；MoonBit 后续若引入 trait object 类型，`Session[D]` 可简化。影响：API 形状微调，语义不变。观察方式：工具链升级时重跑 scratch（`examples/prototypes/porting_verify/persistence/` 可随时重建复验）。

## 8. 证据

源码（`/Users/abc/app/nop-entropy` 只读；未引用 `_tmp/`、`target/`、构建副本；均已在引用前 `ls`/`grep` 核验）：

1. `/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/jdbc/impl/JdbcTemplateImpl.java`（980 行）——JDBC 直接使用点：事务内懒取连接 `((IJdbcTransaction) txn).getConnection()`（第 130、231 行）、`PreparedStatement` 构造与执行（第 318/326、355/364、423/431 行）、`ResultSet` 读取（第 359、375-376、426 行）、`DatabaseMetaData` 元数据探测 `getIndexInfo`/`getTables`/`getColumns`/`getImportedKeys`（第 789、825、863、870 行）、读写分离 `ReadWriteHint` 路由注释与 `withTxnForSql`（第 236-247 行，含「活动事务内一律主库」一致性契约）。
2. **session 调用点（带行号）**：`/Users/abc/app/nop-entropy/nop-persistence/nop-orm/src/main/java/io/nop/orm/session/OrmSessionImpl.java`（1577 行）——`dirty` 字段（第 106 行）、`isDirty`（第 177-178 行）、`flush` 主体与脏标记裁定（第 189-240 行：第 199-201 行 `!dirty` 短路、第 221-233 行「dirty=false/clearDirty 移至 batchActionQueue.flush 成功之后；批 DML 失败后 dirty 保持 true，重试 flush 不再被 !dirty 短路 no-op」、flush 窗口重入保脏注释）、`markDirty`（第 967-968 行）、`attach`（第 1435 行）与 `detach`（第 1472 行，级联 detach 顺序注释第 1479-1503 行）。
3. `/Users/abc/app/nop-entropy/nop-persistence/nop-orm/src/main/java/io/nop/orm/IOrmSession.java`（255 行）——session 契约面：`isDirty`（第 46 行）、`flush`（第 51 行）、`getSessionCache`（第 60 行）、批量加载队列（第 70 行）、`evict`（第 90 行）、`reset`「新增删除、修改复原、删除取消」（第 101-107 行）、`save`/`refresh`/`saveOrUpdate`（第 144/171/193 行）、`attach`（第 207 行）、`detach`（第 212-218 行注释：detach 后不参与 flush）、`executeUpdate`/`executeQuery`（第 243/245 行）。
4. DAO provider 模式（语料无字面 `IDao.java`）：`/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/api/IDaoProvider.java`（`dao(entityName)`/`daoFor(Class)` 按实体名发放 `IEntityDao<T>`，第 15-25 行）、`IDaoComponent.java`（`orm_propValueByName` 最小接口）、`IDaoEntity.java`；同目录 `IEntityDao.java`、`DaoProvider.java`（实现）。
5. 方言面：`/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/dialect/IDialect.java`（`stdToNativeSqlType` 第 44 行、`getPaginationHandler` 第 52 行、`isSupportExecuteLargeUpdate`/`isSupportQueryTimeout`/`isSupportBatchUpdate` 等能力开关第 60-73 行）、`impl/DialectImpl.java`（`escapeSQLName` 第 636 行、字符串转义 `escapeSql` 第 756-757 行）、`pagination/LimitOffsetPaginationHandler.java`（第 15-16 行）与 `pagination/OffsetFetchPaginationHandler.java`。
6. 连接与事务耦合：`/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/jdbc/txn/JdbcTransaction.java`（连接 Supplier 懒取字段第 27 行、`getConnection` 第 72 行、eager 释放第 106-107 行）；`/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/jdbc/IJdbcTemplate.java`（`currentConnection`/`openConnection`/`runWithConnection` 契约，第 33-40 行）；`datasource/DynamicDataSource.java`（`ThreadLocal` 路由提示第 23 行）。
7. 批量与 upsert：`/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/jdbc/JdbcBatcher.java`、`UpsertStatements.java`、`UpsertStyle.java`（批量/upsert 策略面，方言能力开关消费方）。
8. ORM session 支撑面：`/Users/abc/app/nop-entropy/nop-persistence/nop-orm/src/main/java/io/nop/orm/OrmEntityState.java`、`session/OrmSessionEntityCache.java`（session 缓存 identity 语义）、`impl/OrmSessionRegistry.java`、`impl/OrmTemplateImpl.java`（`attach`/`detach` 经 `requireSession()` 转调，第 536-543 行）、`txn/OrmTransactionListener.java`（ORM 与事务联动点）、`IOrmEntityEnhancer`（懒加载代理接口）。

本仓库：

- 语言/工具链构造依据：`docs/moonbit-guide/03-engineering/ffi-and-backends.md`（四后端能力表 §1、C FFI/native-stub §3、JS FFI §4、后端分文件组织 §6、决策清单 §8）
- 泛型约束/enum/trait 记法：`docs/moonbit-guide/02-language/types-and-patterns.md`
- 上游衔接：`docs/moonbit-guide/07-porting-difficulties/nop-platform/03-value-and-numeric-model.md`（WI8 `Value` 绑定值表示）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/04-concurrency-and-transactions.md`（WI9 `with_tx` 骨架与事务语义表——本 WI 的 session × transaction 生命周期表直接挂接其 `TxScope`/传播行为行）
- 盘点依据：`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md` D5
- 本 WI scratch 包（[V] 实测）：`examples/prototypes/porting_verify/persistence/`（`moon.mod` + `moon.pkg` + `persistence.mbt`，9 个内联测试；`moon check --deny-warn` 0 告警；`moon test --target all` wasm/wasm-gc/js/native 各 9/9 通过）
- `moondb` 依据：`docs/roadmaps/porting-difficulties-roadmap.md` WI10 条目（「kernel + host or `moondb` driver」并列提名）；guide 与仓库依赖中无 `moondb` API 记载（[U]，候选 E 否决理由与 §7 R-5 观察项）


**2026-12-26 迁移复跑（入库包实跑）**：`moon test --target all -p examples/prototypes/porting_verify/persistence` → 四后端各 10/10，exit 0；`moon check --deny-warn -p examples/prototypes/porting_verify/persistence` 0 告警。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]
