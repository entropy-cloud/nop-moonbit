# 数据访问深读（W3 / M1-WI3）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` W3（用户 2026-12-24 目标）
> Evidence: 本地语料 `~/ai/moonbit/`（只读；子根 `~/ai/moonbit/official/`、`~/ai/moonbit/community/`）。文中路径均为相对语料根的真实路径，已逐一 grep/sed 验证；禁引 `_tmp/`、`target/`、`build/`。语料实测提交：postgres.mbt HEAD `6d9181d`（2026-11-19）、sqlite3.mbt HEAD `d27a392`（2026-11-12，0.2.5）。
> Status: ✅ 已交付（验收以 roadmap 勾选为准）
> 方法纪律：每个被引用的符号/签名均 grep 语料源码或 `pkg.generated.mbti` 取证并记录出处（含行号）；后端可用性以 `moon.pkg`/README 声明与源码后端分文件为证，不凭记忆。本文承接 W1 矩阵（[01-ecosystem-matrix.md](01-ecosystem-matrix.md)）与 W2 深读（[02-server-models.md](02-server-models.md)），深读 postgres.mbt 三包与 sqlite3.mbt 的实现层（非仅 mbti），并给出与本仓库 SqlDesc/Value 基建（`examples/prototypes/`）的对接面分析。

## 1. postgres.mbt client：FIFO 单会话 API

### 1.1 包结构与后端声明

`~/ai/moonbit/community/postgres.mbt/` 三包：`client/`（单会话驱动）、`pgpool/`（连接池）、`protocol/`（后端无关编解码）。`moon.mod` 为 `moonbit-community/postgres` 0.1.4。后端声明 [S]：`~/ai/moonbit/community/postgres.mbt/client/moon.pkg` L22 与 `pgpool/moon.pkg` L10 均 `supported_targets = "native+wasm"`（classic wasm1，不含 wasm-gc/js）；`protocol/moon.pkg` 全文（L1-9）无 `supported_targets` 且只 import `moonbitlang/core/{buffer,debug,encoding/utf8}`——零 async 依赖，后端无关成立（§7 回签 2 的直接证据）。

### 1.2 生命周期：create → executor.run → ready → shutdown

client 是「句柄 + 单任务驱动」模型 [S]：

- `pub fn Client::create(Config) -> (Self, ClientExecutor)`（`~/ai/moonbit/community/postgres.mbt/client/pkg.generated.mbti` L66）——构造即返回句柄与一次性执行器；README L60-62 明文「Spawn `executor.run()` in a task group, then call `client.ready()` to observe connection and authentication errors. Async client operations also wait for startup.」（`~/ai/moonbit/community/postgres.mbt/README.md`）。
- `pub async fn ClientExecutor::run(Self) -> Unit`（同文件）驱动连接循环；`pub async fn Client::ready(Self) -> Unit` 等待启动完成。
- 关闭语义分两档：`pub async fn Client::shutdown(Self) -> Unit`（mbti L83）优雅关闭等待排空；`pub fn Client::close(Self) -> Unit`（mbti L63）同步幂等、可在 `defer` 中用——立即标记关闭并使活跃/排队请求以 `ClientError::Closed("connection aborted")` 失败（README L64-69）。这是迁移注意点：旧 async `close()` → `shutdown()`、旧 `abort()` → 同步 `close()`（README L71-73）。

连接建立（`~/ai/moonbit/community/postgres.mbt/client/startup.mbt`）：`async fn connect_stream(config : Config) -> ConnectionSetup`（L127）先开 TCP 再按 `ssl_mode` 协商 TLS（L140-203，`SslRequest` → `@tls.Tls::client(...)` L156）；SCRAM-SHA-256 认证链 `begin_scram`/`continue_scram`/`finish_scram`（L370-443）+ channel binding 校验（L340-359）。取消走独立控制连接：`pub async fn CancelToken::cancel(Self) -> Unit` 内部 `@socket.Tcp::connect_to_host(...)` 新建短连接发送 `CancelRequest` 并等到 EOF（`~/ai/moonbit/community/postgres.mbt/client/connect.mbt` L396-419，含「server closes this connection after processing」注释）。

连接配置 `Config`（mbti L127-129，`Config::Config`）：host/hostaddr/port/user/database/password/`ssl_mode`（默认 `VerifyFull`，`client/config.mbt` L152）/`ssl_root_cert`/`channel_binding`/`application_name`/`max_backend_message_body_bytes`（默认 64 MiB=67_108_864，README L88-92）/`scram_max_iterations`（默认 100_000，README L94-97）/`connect_timeout_ms`/keepalive 两项。资源上限语义：无效 client 配置在连接前 `ready()` 抛 `ClientError::InvalidConfig`；超限报文在读取 body 前以 `ClientError::Protocol` 断连（README L92-95）。

### 1.3 FIFO 语义：驱动循环与操作门

FIFO 是**源码级机制**而非 README 口号 [S]：`~/ai/moonbit/community/postgres.mbt/client/connection_loop.mbt` L1-7 docstring「Exactly one request is written and drained through `ReadyForQuery` before the next request is taken from the submission queue. Logical operations may still issue several requests, but the client operation gate keeps all of those stages under one exclusive capability.」`async fn Driver::run`（L9 起）维护 `active : Request?` + 提交队列，任何退出路径（含取消）先关闭活跃与排队请求再通知等待者（L13-36 cleanup 闭包）。同一逻辑操作的 prepare/type-lookup/execute/cleanup 各阶段由 `OperationPermit` 独占持有（`client/resource_scopes.mbt`；client/README.mbt.md L67-69「a row, simple-query, or COPY OUT stream owns the permit until EOF」）。因此**并发提交到同一 Client 的操作严格串行**，并发需求属 pgpool（§2）。

### 1.4 查询执行与参数绑定

四层查询面（全部 mbti L66-100 一带）[S]：

| 需求 | API |
| --- | --- |
| 简单协议/多语句 | `Client::simple_query(String) -> SimpleQueryStream`（无参数绑定，文本协议） |
| 无参批量 | `Client::batch_execute(String)` |
| 参数化（extended 协议） | `Client::query/query_one/query_opt(String, params? : Array[&ToSql])`、`Client::execute(...) -> UInt64` |
| 预编译复用 | `Client::prepare/prepare_typed -> Statement`、`Client::query_statement/execute_raw(Statement, ...)` |

占位符形式 [S]：**PostgreSQL 原生 `$1..$n` 位置参数**，驱动不翻译 `?`。client/README.mbt.md L127-131 示例 `client.query_one("select $1::int4 + 1 as value", params=[...])`；绑定按 Bind 消息逐位置发送，数量不符在本地报 `ClientError::Encode("parameter count mismatch: ...")`（`~/ai/moonbit/community/postgres.mbt/client/query.mbt` L427-438 `OpContext::bind`）。Bind 后 server 可能下发更精化的 RowDescription，驱动从 Statement 形状起 patch（query.mbt L440-448）；列 OID 解析惰性化，保证 portal 稍后绑定也能拿到富类型描述（query.mbt L474-477 注释）。

类型面 [S]（mbti L365-401）：`pub(open) trait FromSql { from_sql(Type, WireFormat, BytesView); accepts(Type); moonbit_type_name(); from_sql_null(...) }` 与 `pub(open) trait ToSql { format(Self, Type) -> WireFormat; accepts; moonbit_type_name; to_sql(Self, Type, Buffer) -> @protocol.IsNull }`。内建实现：`Bool/Int32/Int64/UInt32/Float/Double/String/StringView/Bytes/Array[T]/@json.Json/T?` 双向。默认 wire format 是 **Binary**（`~/ai/moonbit/community/postgres.mbt/client/sqldata.mbt` L73-75「Default `ToSql` implementations use PostgreSQL binary format」）；自定义 codec 惯用法是 override `format` 返回 `Text` + `accepts` 查 OID + `to_sql` 写 UTF-8（sqldata.mbt L44-50 docstring）。NULL 用 `T?` 的 `None` 承载（`impl[T : ToSql] ToSql for T?`，sqldata.mbt L125-128）。字符串安全：内建字符串拒绝 NUL（U+0000），发送前 `ClientError::Encode`（sqldata.mbt L50-53）；文本格式 payload 中的零字节（含自定义 codec）同样被拒。

结果消费 [S]：`RowStream`（`pub async fn next(Self) -> Row?`、`collect`、`one`/`opt`、`finish() -> QuerySummary`、`detach`，mbti L229-241）。`Row` 取值面：`get`（泛型 `T : FromSql`，参数为列下标 Int32）/ `get_name(String)`（类型不符抛 `WrongTypeError{moonbit_type, postgres_type}`）、`try_get/try_get_name -> T?`、`get_raw/get_raw_name -> Bytes?`、`get_text -> String?`、`columns()`（mbti L215-227）。`QuerySummary{command_tag, row_count : UInt64, suspended : Bool}`（mbti L206-210，row_stream.mbt L8-13 注释「row_count includes discarded rows」）。行计数统一 `UInt64`，无计数的命令返回 0，tag 计数缺失/非法/溢出抛 `ClientError::Protocol`（README L52-56）。

### 1.5 错误模型

单一根 `pub suberror ClientError`（`~/ai/moonbit/community/postgres.mbt/client/pkg.generated.mbti` L15-35）[S]，关键变体：`Database(DatabaseError)`（服务端 ErrorResponse，`DatabaseError` 字段含 severity/code/message/detail/hint/schema/table/column/constraint/position 等 18 项，mbti L146-166）、`RequestCancelled`、`CommitRolledBack`、`CommitOutcomeUnknown`、`Closed(String)`、`StatementConnectionMismatch`、`Protocol(String)`、`Encode/Decode`、`WrongType(WrongTypeError)`、`UnfinishedChildTransaction`、`NotReady`、`ExecutorAlreadyStarted`。连接所有权约束：Statement 绑定创建它的连接，跨 Client/Transaction 使用在**本地**抛 `StatementConnectionMismatch`（README L46-48，不触网）。

异步消息（LISTEN/NOTIFY/Notice/参数状态）经 `Client::next_message() -> AsyncMessage?` 拉取（mbti L73，`AsyncMessage{Notice|Notification|ParameterStatus}`），缓冲有容量上限，溢出计数可查（`dropped_async_messages`，README L57-58）。

## 2. pgpool：多会话并发池

### 2.1 池形态与配置

`pub fn Pool::create(Config, options? : PoolOptions) -> (Self, PoolExecutor) raise`（`~/ai/moonbit/community/postgres.mbt/pgpool/pkg.generated.mbti`）——同样「句柄 + 执行器」双返回；池 readiness 指 worker 可受理请求，物理连接 **checkout 时按需打开**（README L60-63）。`Config::Config(Array[ConnectionTarget], ...)`（mbti L60）支持多目标（host/hostaddr/port 数组）+ `TargetSessionAttrs{Any|ReadWrite}` + `LoadBalanceHosts{Disable|Random}`。`PoolConfig`（mbti L159-169）：`max_size`、`timeouts : Timeouts{wait_ms?, create_ms?, recycle_ms?}`、`queue_mode : QueueMode{Fifo|Lifo}`（L220-223）、`health_check : HealthCheck{Passive|Active|Custom(String)}`、`reset_policy : ResetPolicy{DiscardAll|PreserveSession|Reconnect}`（L228-234）、`cleanup_ms`、`event_capacity`、`statement_cache_capacity`、`async_message_capacity`。`PoolOptions` 可注入自定义 `Connector`、`initialize_session`、`before_acquire` 钩子。

### 2.2 获取/归还：with_session 与自动 checkout

普通池方法（`query_one/execute/query_typed_all/...`，全部实现在 `~/ai/moonbit/community/postgres.mbt/pgpool/pool_api.mbt`）都是 `self.with_session(session => ...)` 包装（pool_api.mbt L9-141 逐个可见）——**自动 checkout、回调结束自动归还** [S]。手动持会话用 `pub async fn[T] Pool::with_session(Self, async (Session) -> T, deadline?, timeouts?) -> T`（mbti L142）：

- checkout 路径（`~/ai/moonbit/community/postgres.mbt/pgpool/pool.mbt` L317-357 `checkout_session_with_timeouts`）：校验超时 → `assert_open` → 容量槽预留（取消/失败由 `defer restore_slot()` 兜底）→ `acquire_slot`（受 `wait_ms` 约束；`wait_ms=Some(0)` 是纯轮询）→ `checkout_client`（取空闲连接或新建）→ 交付 `Session`。
- 归还路径（`pool.mbt` L359-368 `with_session`）：`with_scope_exit` 保证**回调任何退出路径都 `session.release()`**；业务 deadline 覆盖获取+回调，cleanup 有独立共享宽限（docstring L353-355）。
- 归还不等于立即可复用：`Session::release`（`~/ai/moonbit/community/postgres.mbt/pgpool/client_lease.mbt` L255-285）触发 `reset_session`（`~/ai/moonbit/community/postgres.mbt/pgpool/pool.mbt` L1060-1082）：非事务空闲则先 `ROLLBACK`；默认 `DiscardAll` 策略执行 **`DISCARD ALL` + 清空 statement cache + `clear_type_cache` + 重跑 `initialize_session` 钩子**（pool.mbt L1067-1077；README L25-27「By default the pool runs DISCARD ALL and reruns the initialization hook before reuse」）。回收阶段还跑健康检查并断言 `client.is_transaction_idle()`，失败抛 `PoolError::HookLeftOpenTransaction` 且连接被丢弃（pool.mbt L702-723）。

### 2.3 与 client 的接口差异

| 维度 | client | pgpool |
| --- | --- | --- |
| 并发 | FIFO 串行（§1.3） | 跨 session 并发（README L9-10） |
| 会话持有 | Client 即会话，stream/tx 占会话到结束 | 普通方法自动 checkout/归还；`with_session` 显式持有 |
| 超时/取消 | `connect_timeout_ms` + 任务取消 | 每调用 `deadline?`/`timeouts?`，六相 `TimeoutKind{Wait|Create|Recycle|Hook|Query|Cleanup}`（mbti） |
| 事务回调 | `with_transaction(async (Transaction) -> T) -> T`（client mbti L93） | `with_transaction(async (Transaction) -> Result[T, E]) -> Result[T, E]`（pgpool mbti L145）——`Ok` 提交、`Err` 回滚（README L27-28） |
| 流消费 | `Client::with_stream/with_typed_stream/with_statement_stream` | 同名 `with_*` 方法 + 每方法 `deadline?`/`timeouts?` 尾参 |
| 预编译 | `with_prepared` → ScopedStatement（连接绑定） | `with_prepared` → `PreparedStatement`（池级 statement cache，按连接缓存） |
| 观测 | `next_message`、`cancel_token` | `status() -> Status{size, available, waiting, max_size, closed}`、`next_event() -> PoolEvent?`、`TransactionRecord` |
| 重叠操作 | 由 permit 门串行 | 池化 Session/Transaction 句柄重叠操作立即抛 `PoolError::OperationInProgress`（README L22-24） |

统一抽象：`pub(open) trait GenericClient`（pgpool mbti L357-371）——`query_all/query_one/query_opt/execute/query_typed_*/execute_typed/batch_execute/check_connection`，`Pool`/`Session`/`Transaction` 三者都实现（各自 `pub impl GenericClient for ...`），是 W10 写驱动无关访问层的挂接点。

## 3. 事务与流式结果的真实语义

### 3.1 Begin：选项拼装为单条 BEGIN

`pub async fn Client::transaction(Self, options? : TransactionOptions) -> Transaction`（client mbti L85）。`TransactionOptions{isolation_level?, read_only?, deferrable?}`（`IsolationLevel{ReadUncommitted|ReadCommitted|RepeatableRead|Serializable}`）。实现（`~/ai/moonbit/community/postgres.mbt/client/transactions.mbt` L78-109 `OpContext::begin_transaction`）：按选项拼 `BEGIN [ISOLATION LEVEL ...] [READ ONLY|READ WRITE] [DEFERRABLE|NOT DEFERRABLE]`，无选项即裸 `BEGIN`，经 `batch_execute` 发送。**没有隐式事务**：不调 `transaction()`/`with_transaction()` 的语句就是自动提交模式。

### 3.2 Commit/Rollback：finish 状态机的裁决路径

`Transaction::commit`（transactions.mbt L513）与 `rollback`（L520）都收敛到 `async fn Transaction::finish(self, action : String)`（L672-786）[S]。关键路径逐条：

1. **前置检查**：`assert_open`；仍有活跃 resource scope 抛 `Closed("transaction has active resource scope")`（L675-677）。
2. **子事务清理**：`cleanup_child()`（L606-638）递归收尾子事务；协议级错误（非 `Database`）时「无可信 ReadyForQuery」→ `client.close()` 物理断连并上抛（L690-698 注释）。
3. **降级裁决**：`must_rollback = cleanup_error 或 unfinished_child`；commit 请求在有任一情况时**静默改发 rollback**（L700-704 `command` 计算）。
4. **COMMIT 应答三态**（L732-741）：tag == `"ROLLBACK"` → `ClientError::CommitRolledBack`（server 自行回滚，如 DEFERRABLE 等待中被杀）；tag != `"COMMIT"` → `CommitOutcomeUnknown`；`Database` 错误原样上抛。**其余任何完成交换中的错误 → `CommitOutcomeUnknown` + `client.close()`**（L742-750 catch 块）——驱动绝不假装 commit 成功。
5. **取消安全**：COMMIT 发出后进入 `cancellation_boundary`，取消不再中断完成交换；errdefer 保证已提交路径先 `finished=true` + 释放 owner permit（L718-731）。
6. **收尾附加错误**：commit 成功但曾清理失败 → 上抛清理错误；commit 请求但子事务未完成 → 上抛 `UnfinishedChildTransaction`（L777-782，此时已回滚）。

`with_transaction` 作用域（L125-153）：正常返回且未手动 finish → 自动 commit；callback 抛错/取消 → `errdefer` 内 best-effort rollback（rollback 的 SQL 错误被吞、保留 callback 原错误；**非 Database/Closed 的 rollback 失败会 `client.close()`**，L128-139 注释明文）。手动路径 `Transaction::commit/rollback` 均可显式调用；未 finish 就放弃句柄由 scope 收口兜底。

### 3.3 嵌套事务 = savepoint

`Transaction::transaction()`（L156-164）生成 `"moon_tx_<id>"` 命名 savepoint（`begin_savepoint` L313 起，名字经 `quote_savepoint_name` L377 白名单校验，非法名有专门错误 `InvalidSavepointName`）。子事务的 commit = `RELEASE SAVEPOINT`、rollback = `ROLLBACK TO SAVEPOINT + RELEASE`（finish L734-739 的 match 分支）；三层组合 API：`Transaction::with_transaction`（嵌套作用域，client mbti L298）、`with_savepoint(String, f)`（mbti L295）、`savepoint(String)`（mbti L290）。

### 3.4 流式结果：stream 持会话 + portal 分页

- **流持会话**：`RowStream` 持有该请求的许可与响应队列（`~/ai/moonbit/community/postgres.mbt/client/row_stream.mbt` L29-45 struct：`responses : @async.Queue[@backend.Message]`、`permit : OperationPermit?`、`cleanup : StreamCleanup?`）；README L17-18「Streams and transactions hold their `client.Client` session until they finish」。临时语句的清理挂在流的终态 `ReadyForQuery` 上——调用方必须耗尽流、`finish()` 或 `detach()`（row_stream.mbt L22-26 docstring）。`next()` 到终态时记录 summary、跑延迟清理、再上抛累积的 Database 错误或返回 `None`（row_stream.mbt L64-77）。
- **事务收口前强制排水**：事务 scope 完成（commit/rollback）前 drain 未完成的查询流（README L50；transactions.mbt `finish` → `cleanup_child` 链路），流丢弃的行仍计入 summary `row_count`。
- **portal 分页**：`Portal` 是唯一公开 portal 句柄；`pub async fn[T] Portal::with_stream(Self, max_rows : Int32, async (RowStream) -> T) -> T`（`~/ai/moonbit/community/postgres.mbt/client/resource_scopes.mbt` L310-320）——`max_rows=0` 取全部剩余，`QuerySummary.suspended` 报告 server 是否在行限处暂停（L304-307 docstring）。惯用法：`Transaction::with_portal` 或 `ScopedStatement::with_portal` 开 portal，回调内多次 `with_stream(fetch_count, ...)` 翻窗，回调结束 portal 自动关闭（README L39-44）。每次 fetch 都完成自己的流，portal 期间同样独占会话。
- **COPY**：`with_copy_in/with_copy_out` 作用域化（client mbti L95-96）；COPY IN 回调内调 `CopyInSink::finish()` 完成拷贝，scope 清理 abort 未完成输入（README L34-38）。

### 3.5 失败路径小结（对 W7 的硬约束）

连接级失败（transport/protocol）没有可信协议状态 → 驱动一律物理断连（§3.2 第 2/4 条）；SQL 级失败（`Database` 错误）协议交换已完成 → 连接可继续用（事务进入 aborted 态由显式 `ROLLBACK` 收口）；取消贯穿全程但 commit/cleanup 关键段有 `protect_from_cancel` 边界。

## 4. 后端切分线源码实证：为什么 classic wasm 可用而 wasm-gc 不可用

声明层 [S]：`client/moon.pkg` L22、`pgpool/moon.pkg` L10 `supported_targets = "native+wasm"`（moon 的 `wasm` 即 classic wasm1；`wasm-gc` 是独立目标，未被声明）；README L12-16「The `client`, `pgpool`, and PostgreSQL integration-test packages support the `native` and classic `wasm` targets. WasmGC lacks the socket and TLS runtime required for live connections.」

源码层根因链 [S]（三层依赖逐级落到 host import）：

1. **postgres client/pgpool 自身无 FFI**——它们的 I/O 全部来自 `moonbitlang/async` 家族：`client/moon.pkg` import 块（L1-20）含 `moonbitlang/async`、`moonbitlang/async/{aqueue,io,socket,tls}`。live 连接的两条硬路径：TCP `@socket.Tcp::connect_to_host`（`client/connect.mbt` L405；startup.mbt L127 connect_stream）与 TLS `@tls.Tls::client`（startup.mbt L156；`TlsChannelBinding::from_tls` L100）。
2. **async socket/tls 的 classic wasm 后端 = moonrun 宿主函数**：`~/ai/moonbit/official/async/src/socket/moon.pkg` L29 把 `ffi.wasm.mbt` 声明为 `["wasm"]`（native 走 `socket.c` native-stub）；`ffi.wasm.mbt` L24-27 用宿主导入语法 `fn make_tcp_socket_ffi(...) -> @fd_util.Fd = "moonbitlang/async" "socket/make_tcp_socket"`——即 classic wasm 产物链接的是 **moonrun 提供的宿主 socket 实现**（TLS 同构：`~/ai/moonbit/official/async/src/tls/moon.pkg` L37 `tls.wasm.mbt: ["wasm"]`；`tls.wasm.mbt` L63-121 全部宿主导入 `= "moonbitlang/async" "tls/connection/new|set_client|add_root_certificate|..."`）。native 路径对应 OpenSSL（`openssl.mbt`+`openssl.c`）/Schannel（`schannel.mbt`+`schannel.c`）。
3. **wasm-gc 缺口 = 这套 wasm1 后端分文件只声明 `["wasm"]`**：宿主导入产物按 moon 的 target 分文件机制只在 classic wasm 目标编译；wasm-gc 目标下这些文件不参与编译、也没有任何 `wasm-gc` 分文件或宿主契约。上游 async 的能力矩阵 README 待办 `[ ] wasm-gc`（`~/ai/moonbit/official/async/README.md` L71-73，L72 未勾）与此一致。因此 postgres.mbt 在 wasm-gc 下不是「连不上」而是**整条 live-I/O 依赖链不参与编译**；README 措辞「lacks the socket and TLS runtime」即指 moonrun 这层宿主 runtime 在 wasm-gc 载体上不存在。

结论 [S]：切分线的准确表述是——**live 数据库连接需要 socket/TLS runtime；该 runtime 在 native 是 C stub（OpenSSL/Schannel），在 classic wasm 是 moonrun 宿主导入；wasm-gc 两者皆无**。`protocol/` 包零 async 依赖、无 target 限制，任何后端都可编译（§1.1）——wasm-gc 下仍可做协议编解码/SQL 文本层的离线工作。sqlite3.mbt 呈现同构切分（§5）。

## 5. sqlite3.mbt 对照

`~/ai/moonbit/community/sqlite3.mbt/`（0.2.5，同步薄绑定）[S]：

- **API 面**（`pkg.generated.mbti`）：`Connection::open(String) raise SqliteError`（L20）/`close`/`changes`/`prepare(String) -> Statement`（L22）/`prepare_next`（逐语句推进，返回 `(Statement, StringView)?`）；`Statement::{bind(index~, T : Bind), column(index~, T : Column), step() -> Bool raise, step_async() -> StepResult, reset(clear_bindings?), finalize, column_count, column_name}`（L141-149）。`step()` 返回 Bool（有行/无行），变更计数经 `Connection::changes()` 或 `StepResult::Done(changes~ : Int64?)`（`async.mbt` L1-14：`Done(changes=None)` 表示只读语句）。
- **类型面**：`trait Bind` 实现于 `Int32/Int64/Double/String/Bytes/BytesView/StringView/Value`；`trait Column` 实现于 `Int64/Double/String/Bytes/Value`（mbti L170-183）。`Value{Null|Integer(Int64)|Real(Double)|Text(String)|Blob(Bytes)}`（mbti L157-164）双向可用——动态取列的兜底面。索引绑定是显式 `index~ : Int32`（1-based SQLite 语义），无具名参数绑定。
- **事务**：无事务 API——BEGIN/COMMIT/ROLLBACK 靠 `prepare_next` 执行 SQL 文本；async 包装（`async.mbt`，root `moon.pkg` L2 import `moonbitlang/async` standalone）只覆盖 open/prepare/step，且 wasm 侧要求带 moon PR #2185 的 moonrun（README L267-272）。
- **后端切分**（与 §4 同构）[S]：root `moon.pkg` L20 `supported_targets = "native+wasm"`。native：`internal/ffi/moon.pkg` `options("native-stub": [...])` 直接 vendor SQLite 3.49.1 C 源（`internal/ffi/sqlite3.c` 等 7 个 C 文件）+ `extern "c" fn ... = "sqlite3_*"`（`ffi_native.mbt` L35-90）。wasm：`ffi_wasm.mbt`/`ffi_async_wasm.mbt` 宿主导入 `= "moonbitlang/sqlite" "sqlite3_make_open_job|..._step_job|..."`（ffi_async_wasm.mbt L75-99）——依赖 **moonrun 的 sqlite 宿主**；README L5 明文「The pinned moonrun revision ... bundles SQLite 3.53.2; other Wasm hosts control their own SQLite version」。wasm-gc 同样无分文件 → 不可用。可移植性注记：非 moonrun 的 wasm 宿主必须自供 `moonbitlang/sqlite` 命名空间全部导入（回签 §7.2.1）。
- **与 postgres 的取舍输入（给 W5）**：sqlite3 = 嵌入式/单文件/无网络栈，适合本地缓存、测试夹具、wasm 宿主内嵌存储；postgres = 网络服务端真并发（pool）+ 完整事务/隔离级别 + TLS/SCRAM。两者类型系统都无 DECIMAL/numeric 高保真通道（§6.3）。

## 6. 与本仓库 SqlDesc/Value 基建的对接面（给 W10）

本仓库基建事实 [V]（`examples/prototypes/`，porting-difficulties WI26/WI27 交付）：

- `SqlDesc{sql : String, values : Array[@vae.Value]}`，契约「值永不进 SQL 文本（INV-S6）」，占位符**恒为 `?`**（`examples/prototypes/eql_subset/ast.mbt` L66-70；`sqlgen.mbt` L40-49 `emit_expr` 对 `Expr::Lit` 一律写 `"?"` 并 push 值；contract.mbt W-1 断言 `count_qmarks(desc.sql) == desc.values.length()`）。
- `Value` enum（`examples/prototypes/value_and_errors/value_numeric.mbt` L218-226）：`VNull | VBool(Bool) | VInt(Int64) | VDec(Dec) | VStr(String) | VList(Array[Value]) | VMap(Map[String, Value])`；`Dec{unscaled : Int64, scale : Int}` 定点。
- Driver trait（`examples/prototypes/eql_subset/driver.mbt` L14-19）：`begin/commit/rollback/execute(SqlDesc) -> Int`——同步四方法、事务边界显式三方法，mock 实现记录 `DriverEvent{TxBegin|TxCommit|TxRollback|Exec}`。

### 6.1 占位符形式缺口（→ W10 必须处理）

1. **`?` → `$n` 重写**：postgres.mbt 只认 `$1..$n`（§1.4），不做翻译。SqlDesc 的 `?` 序列在 Postgres 方言落地时需按下标重写为 `$1..$k`（纯文本层变换，可在 SqlDesc→wire 适配器做；eql_subset 现有 `Dialect::Postgres` 分支只差异标识符引用与分页尾缀，`sqlgen.mbt` L14-19/L102-121，未处理占位符）。
2. **适配器挂接点**：建议实现 `Driver` trait 的 `PgDriver`，`execute(SqlDesc)` 内做 `?`→`$n` 重写 + `values` 逐个装箱为 `&ToSql`；`begin/commit/rollback` 映射到 `Client::transaction` 句柄的 `BEGIN/COMMIT/ROLLBACK`（或直接映射 `with_transaction`，但 Driver trait 的三方法形态与 `Transaction` 手动句柄更同构）。
3. **同步/异步失配**：Driver trait 是同步签名；postgres.mbt 全 async（`async fn` + `raise`）。W10 需要裁决：改 Driver trait 为 async，或在 async 上下文里阻塞调用（MoonBit 无阻塞运行时，实际只能改 async）。
4. **`execute` 返回 Int 行数** vs postgres.mbt `UInt64`（§1.4）——适配层需窄化并定义溢出语义。

### 6.2 Value → ToSql/FromSql 类型映射表（W10 落地基准）

| 本仓库 Value | postgres.mbt ToSql | 状态 |
| --- | --- | --- |
| `VNull` | `T?` 的 `None`（任一 `ToSql` 类型参数化） | ✅ 直接映射（sqldata.mbt L125） |
| `VBool` | `Bool` | ✅ |
| `VInt(Int64)` | `Int64` | ✅ |
| `VStr` | `String`/`StringView` | ✅ |
| `VDec(Dec)` | 无内建 numeric codec | ❌ 缺口 ① |
| `VList(Array[Value])` | `Array[T]`（同质元素 `T : ToSql`） | ⚠️ 缺口 ②（异质列表） |
| `VMap` | `@json.Json` 仅 JSON 字符串语义 | ⚠️ 缺口 ③（hstore/jsonb 对象需自定义） |

FromSql 侧反向同表成立（mbti L365-381 trait + impl 列表）。

### 6.3 缺口清单（逐条给 W10）

1. **Numeric/DECIMAL 无内建通道**：`client/oids.mbt`（全文 100 行）无 `NUMERIC_OID`（1700），grep 全 client 包无 numeric 类型解码；`FromSql`/`ToSql` 内建实现列表（§1.4）无 `Dec`。本仓库 `VDec`/`Dec` 是一等公民 → W10 需按 sqldata.mbt L44-50 的「自定义文本 codec」惯用法实现 `ToSql/FromSql for Dec`（`accepts` 查 numeric OID、`format` 返回 `Text`、`to_sql` 写定点字符串），或下沉 `get_raw`/`get_text` 自行解析。
2. **异质数组**：`Array[T]` 要求同质 `T`；`VList` 装异质 `Value` 时需先归一（全提升为文本）或自写 codec。
3. **Map/结构化**：`VMap` 只能走 `@json.Json`（jsonb 列可，hstore 列需 `protocol/types` 的 `hstore_to_sql`，见 `~/ai/moonbit/community/postgres.mbt/protocol/types/pkg.generated.mbti`）。
4. **跨库 Bool 不对称**：postgres.mbt 的 `Bool` 双向内建（§1.4）；sqlite3 的 `Column` trait **无 `Bool` 实现**（mbti L170-183，仅 Int64/Double/String/Bytes/Value）——跨库双驱动的 SqlDesc 若含 `VBool` 在 sqlite3 侧需降级为 Int（sqlite 动态类型无独立 boolean）。登记为 W5/W10 的跨方言类型矩阵输入。
5. **时间类型**：postgres.mbt 有 `Type::date/time/timestamp/timestamptz` 描述符但 `FromSql/ToSql` 内建实现**不含任何时间类型**（impl 列表仅 §1.4 所列）——本仓库 Value 亦无时间变体；两侧同步缺口，W10 若业务需要需双端补。
6. **Driver trait async 化**（§6.1 第 3 条）与事务语义对齐：pgpool `with_transaction` 的 `Result[T,E]` 形态（§2.3）比 Driver 的 begin/commit/rollback 三方法更防「忘记回滚」，W10 可考虑把 `PgDriver` 事务面直接压到 `with_transaction` 上。

## 7. W1 矩阵 →W3 开放问题回签（按矩阵原文锚点）

### 7.1 §3.8 postgres.mbt（两条）

1. **「事务/流语义（README L18-20 + Pool::with_session）的精确 API」**——已回签：§3 全量（`finish` 状态机、commit 三态 `CommitRolledBack/CommitOutcomeUnknown`、嵌套=savepoint、stream 持会话+portal 分页 `Portal::with_stream(max_rows)`）；pool 侧 §2.2（自动 checkout/`with_session`/`DISCARD ALL` 复位/`Result[T,E]` 事务回调）。W7 直接受约束点：手动 `Transaction` 句柄忘记 finish 会由 scope 兜底回滚；pool 化句柄重叠操作立即 `OperationInProgress`。
2. **「`protocol` 包后端无关边界（能否支撑 W4/W9 纯 SQL 文本层单测不触网）」**——已回签：**能**。`protocol/moon.pkg`（L1-9）零 async import、无 target 声明；导出面为纯同步编解码（`ByteReader`、`ProtocolError`、类型 `*_to_sql/*_from_sql`、escape 的 `escape_literal/escape_identifier`）。W4/W9 的 SQL 文本层单测可用 `protocol` + `moon test` 任意后端离线跑（wasm-gc 也成立，§4 结论）。

### 7.2 §3.9 sqlite3.mbt（两条）

1. **「wasm 后端依赖 moonrun host imports 的可移植性」**——已回签：wasm 路径 = `internal/ffi/ffi_wasm.mbt`/`ffi_async_wasm.mbt` 宿主导入 `moonbitlang/sqlite` 命名空间（§5）；非 moonrun 宿主必须自供全部导入，SQLite 版本随宿主（moonrun pin 为 3.53.2，README L5）。W5 后端矩阵 sqlite 行注记建议：「wasm = moonrun-only；其他 wasm 宿主需自建宿主层」。
2. **「async.mbt 是否已接入 core/async（版本错位风险）」**——已回签：仍接 **standalone `moonbitlang/async`**（root `moon.pkg` import 块第 2 行），非 core/async。README L267 明文「The published `moonbitlang/async` dependency works without modification」——官方立场是 standalone 版即可用；版本错位风险仅在于与 core/async 混用时的类型不同源（同 W2 §1.1 结论），sqlite3 自身不混用，风险不外溢。

## 8. 对 W5/W7/W10 的裁决输入

- **W5（推荐方案总纲/后端矩阵）**：数据访问层推荐 postgres.mbt（client+pgpool 双形态、错误模型单一根、UInt64 计数、TLS/SCRAM 内建）；切分线定稿表述用 §4 结论（native=C stub / classic wasm=moonrun 宿主 / wasm-gc 不可用，`protocol` 离线可用）。sqlite 行注记用 §7.2.1。 Driver 抽象若进 W5，采用「async 化 Driver + SqlDesc `?`→`$n` 适配器」形态（§6.1）。
- **W7（pg CRUD live 示例）**：连接模板用 `Client::create` + spawn `executor.run()` + `ready()`；查询一律 `with_stream`/`with_transaction` 作用域化 API（自动清理、可取消）；事务示例展示 `Ok/Err` 自动提交/回滚（pool 侧）与 `CommitRolledBack` 分支（client 侧）；并发演示用 `Pool::with_session`。
- **W10（executor/resolver 绑定）**：§6 缺口清单逐条消化（numeric codec、占位符重写、Driver async 化）；`GenericClient` trait（pgpool mbti L357-371）是驱动无关访问层的现成挂接点；事务边界建议压到 `with_transaction` 而非裸 begin/commit/rollback。
