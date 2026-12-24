# Development Log - 2026-12-24

### 2026-12-24

## W1 生态能力矩阵落盘（web-frameworks roadmap，w1-executor）

- User decision: 启动「MoonBit Web/服务框架」roadmap（11 个 WI，M1–M4），W1 生态能力矩阵为首个执行项；文档根 `docs/moonbit-guide/08-web-frameworks/`。
- W1 完成（[01-ecosystem-matrix.md](../../moonbit-guide/08-web-frameworks/01-ecosystem-matrix.md)）：总览矩阵覆盖 roadmap W1 点名全部目标 + fullstack-moonbit 示例，共 13 行；逐项目小节给出真实签名摘录（全部 grep 语料 `pkg.generated.mbti`/源码取证）与后端矩阵（`moon.pkg`/`moon.mod`/README 声明为证）。骨架入口 `docs/moonbit-guide/08-web-frameworks/00-index.md` 落盘（状态图例 + W1–W11 映射 + 复用资产指针），并按 WI1-porting 先例在 `docs/moonbit-guide/index.md` §1/§2/§3/§4 四处登记。
- 矩阵结论摘要（可用/不可用/存疑三栏）：
  - 可用（native 主线）：core/async（http/websocket/tls/socket/fs）+ http_router + moonback（0.9.0）+ postgres.mbt（client/pgpool）+ sqlite3.mbt + otelmoonback；moonhttp（0.17.0，最活跃，2026-12-21）为后端无关格式层（HTTP/1–3/ws/SSE/multipart，无 I/O）可叠加。
  - 可用（classic wasm）：postgres.mbt client/pgpool（`supported_targets = "native+wasm"`）、sqlite3.mbt（wasm 走 moonrun host imports）、core/async wasm1（README 待办 `[X] wasm1 backend`）、warren `cmd/server` 默认 wasm 分发。
  - 不可用/受限：wasm-gc——core/async README 待办未勾 + postgres.mbt README 明文「WasmGC lacks the socket and TLS runtime required for live connections」→ live 网络/数据库连接的 wasm-gc 切分线成立（与 porting-difficulties WI9/WI10/WI22 结论一致）；js 后端仅「limited, browser-compatible」级，服务端场景不可假设可用。
  - 存疑：http_router 的 native-only `targets` 声明是否硬约束（无 C stub，或为保守声明）；moonback 未声明 `supported_targets`，真实后端面随 core/async；moonhttp HTTP/2、HTTP/3 完成度。均已写入矩阵各节开放问题清单（≥1 条/项目）作为 W2/W3/W5 深读输入。
- 关键后端约束确认：wasm-gc 无 socket/TLS runtime（证据 `~/ai/moonbit/community/postgres.mbt/README.md` L12-16、`~/ai/moonbit/official/async/README.md` L71-73）；moonback 运行底座为 `moonbitlang/core/async`（`official/moonback/moonback/moon.pkg` import 块），故其后端面承袭 async 矩阵。
- 对 W5 推荐方案的初步信号：HTTP 服务骨架首选 `async/http`（官方、与 socket/tls/websocket 同族）或 moonback（自带路由/中间件/DI/websocket 升级/优雅停机，官方仓）；路由若用 http_router 需注意其 native-only 声明与 core/async 版类型绑定（与 standalone async 版同名类型不可混用）；数据访问首选 postgres.mbt（client FIFO 单会话 / pgpool 并发池），SQL 构造复用 porting-difficulties 参数化 SqlDesc；GraphQL 自研（语料无现成框架）；IoC 显式注册表编译期装配；fullstack/SSR 场景参考 moonback+rabbita+warren（fullstack-moonbit 示例，但依赖旧坐标 `hackwaly/moonback@0.8.1` 需升级验证）。
- 取证纪律（WI7 教训执行）：所有符号先 grep 语料后落笔，证据列记录实际子根路径（official/community/ecosystem）；活跃度取各仓 `git log -1`（2026-12-24 取证）；未引用 `_tmp/`、`target/`、`build/` 目录。
- Bookkeeping: 计划勾选按 plan 文件 Phase 1/Phase 2 checkbox 执行；roadmap 勾选由 coordinator 验收后执行，本执行不触碰 roadmap。

## W2 服务端模型深读落盘（web-frameworks roadmap，w2-executor）

- W2 完成（[02-server-models.md](../../moonbit-guide/08-web-frameworks/02-server-models.md)）：三条服务端路线深读（裸 core/async http、core/async http + http_router、moonback）+ warren dev/build 工作流 + 三路线对比表 + W1 开放问题逐条回签（§6，按矩阵原文锚点 §3.1/§3.3/§3.4/§3.5）+ W5 裁决输入（§7）。全部符号/签名 grep 语料源码或 `pkg.generated.mbti` 取证（server.mbt/app.mbt/middleware.mbt/dev.mbt 等实现深读，非仅 mbti）；`00-index.md` W2 行 ⏳ → ✅ 已交付（实链落位）。
- 关键结论：
  - 两版 async 的 http 服务端 handler 签名不一致：standalone 版 `run_forever(Request, &@io.Reader, ServerConnection)`，core 版已简化为 `(RequestHeader, ServerConnection)`（body 经 ServerConnection 自身的 BinaryReader 面读，不读则 `skip_request_body()`，读一半返回是 panic 级错误）；http_router 绑定 core 版类型，与 standalone 版硬性不可混用。
  - 后端面收窄定论：core/async http 服务端 `server.mbt` targets 仅 `native+wasm`，js 后端无服务端（standalone 版 `unimplemented.mbt` 明文 js/wasm-gc unimplemented）→ moonback（无 targets 声明，随 core/async）可用服务端后端实为 native + classic wasm 两档；http_router 的 native-only 对 js 是上游硬约束、对 wasm 是未实测的保守声明（无 C stub，804 行无 extern/foreign）→ 放开 wasm 列为 W6 低成本实测项。
  - moonback 深读：中间件是 `(Handler)->Handler` 纯函数 newtype，`chain` 声明序 compose、App 级链包在路由匹配外；路由 trie 支持 `:id` 参数与 `*rest` 通配 + RouteConflict；DI 为 TypedKey（自增 Int32 身份 + box/unbox）显式注册表，与 porting-difficulties「显式注册表编译期装配」IoC 范式同构；优雅停机 = stop_timeout 宽限 + `cancel_on_shutdown` 中间件；无内建持久会话（请求级状态走 Context userdata）；http_router 与 moonback 不可叠加（moonback handler 拿不到 ServerConnection，Context.conn_info 为 priv），405 语义需 moonback 侧自建。
  - warren 工作流：SSR+hydration 契约实证为「WARREN_MODE/PORT/CLIENT/DIST 环境变量 + rabbita `Server::Server(api~, assets?)` + Dev 注入 reload 脚本」的三方约定（不绑定具体 HTTP 服务器库）；`warren build` 产物 dist/（index.js + index.html + server wasm/native），`--bundle` 强制 native 单可执行并把静态资产编码为 `warren_assets() -> Map[String, Bytes]` 字节常量喂 `unstable_static.from_assets`。
- **moonhttp HTTP/2/3 存疑项移交 W5 登记**（矩阵 §3.3 问题 2 回签结论）：HTTP/1–2 格式层完成度高且后端无关（hpack/qpack 双端全量、http2 全部十种帧），可作叠加层候选；HTTP/3 需 QUIC 传输层，core/async socket 仅 TCP + `UdpClient`（无 QUIC 栈）→ 「格式可用、无 I/O 底座」悬空层，在 async 生态补齐 QUIC 前不进 W5 推荐矩阵。moonhttp+async+http_router 拼骨架理论可行但语料内无现成粘合层（需自写 socket↔Conn 事件循环适配）。
- 对 W5 的信号（详见 02-server-models.md §7）：常规 web 服务与全栈 SSR 首选 moonback（唯一官方仓、唯一有统一错误边界/优雅停机/DI）；纯 API 路由可选 http_router（native-only 与 pre-1.0 权衡）；极小服务/代理隧道用裸 core/async http；W6 的 js 后端验证须改为 native 服务端 + js 客户端组合（js 服务端不可行）。

## W3 数据访问深读落盘（web-frameworks roadmap，w3-executor）

- W3 完成（[03-data-access.md](../../moonbit-guide/08-web-frameworks/03-data-access.md)）：postgres.mbt 三包（client/pgpool/protocol）深读 + sqlite3.mbt 对照 + SqlDesc/Value 对接面分析。全部符号 grep 语料源码或 `pkg.generated.mbti` 取证（transactions.mbt/query.mbt/connection_loop.mbt/pool.mbt/client_lease.mbt/ffi.wasm.mbt/tls.wasm.mbt/ffi_native.mbt 等实现层，非仅 mbti），行号随引随记。`00-index.md` W3 行 ⏳ → ✅、W1 行 🚧 → ✅（既有漂移修正，评审已准）。
- 关键结论：
  - **client（FIFO 单会话）**：`Client::create → ClientExecutor::run + ready()` 双返回生命周期；FIFO 是源码机制（`connection_loop.mbt` L1-7：一个请求 drain 到 ReadyForQuery 才取下一个，OperationPermit 独占）；关闭双档 `shutdown()`（优雅）/`close()`（同步幂等、defer 可用）；占位符为 PG 原生 `$1..$n`，不翻译 `?`；`ToSql/FromSql` 双 trait 内建 Bool/Int32/Int64/UInt32/Float/Double/String/Bytes/Array[T]/Json/T?，默认 Binary wire format，自定义 codec 惯用法 override 为 Text。
  - **pgpool（并发池）**：普通方法自动 checkout/归还（`pool_api.mbt` 全部 `with_session` 包装）；默认 `DiscardAll` 复位策略 = 归还时 `DISCARD ALL` + 清 statement/type cache + 重跑 `initialize_session` 钩子（`pool.mbt` L1060-1082）；池化句柄重叠操作立即 `OperationInProgress`；事务回调 `Result[T,E]` 形态（Ok 提交/Err 回滚）；统一抽象 `GenericClient` trait（Pool/Session/Transaction 三实现）。
  - **事务语义**：无隐式事务；`BEGIN` 选项拼装（isolation/read_only/deferrable）；嵌套事务 = 命名 savepoint（`moon_tx_<id>`）；commit 三态裁决——tag=ROLLBACK → `CommitRolledBack`、tag≠COMMIT 或交换错误 → `CommitOutcomeUnknown` + 物理断连；有子事务未完成或清理失败时 commit 请求**静默改发 rollback** 再抛 `UnfinishedChildTransaction`；连接级失败无可信 ReadyForQuery 一律断连。
  - **流语义**：`RowStream` 持会话与许可直到耗尽/`finish`/`detach`；事务收口前强制排水；portal 分页 `Portal::with_stream(max_rows)`（0=取全部，`QuerySummary.suspended` 报暂停）。
  - **wasm-gc 切分线根因（源码级）**：client/pgpool 无自身 FFI，I/O 全来自 `moonbitlang/async` socket/tls；classic wasm 后端 = 宿主导入（`ffi.wasm.mbt` `= "moonbitlang/async" "socket/make_tcp_socket"`；`tls.wasm.mbt` 全套 `tls/connection/*` 导入），载体是 moonrun；这些分文件仅声明 `["wasm"]`，wasm-gc 目标下不参与编译且无替代契约，上游 async README `[ ] wasm-gc` 未勾。`protocol/` 包零 async 依赖、无 target 限制——wasm-gc 下协议编解码离线可用。
  - **sqlite3.mbt 同构切分**：native = vendor SQLite 3.49.1 C 源 native-stub；wasm = moonrun `moonbitlang/sqlite` 宿主导入（版本随宿主，moonrun pin 3.53.2）；async 包装仍接 standalone `moonbitlang/async`；无事务 API（文本 SQL），`Column` 无 Bool。W5 sqlite 行注记：「wasm = moonrun-only；其他 wasm 宿主需自供 `moonbitlang/sqlite` 导入」。
- **W10 移交（SqlDesc/Value 对接缺口清单，详见 03-data-access.md §6）**：① `?`→`$n` 占位符重写适配器（postgres 不翻译）；② Driver trait async 化（现同步签名 vs postgres 全 async）；③ `VDec`/`Dec` 无内建 numeric codec（oids.mbt 无 1700，需自定义 Text codec）；④ `VList` 异质数组 / `VMap` → jsonb 语义归一；⑤ 时间类型双端缺口（postgres 有 Type 描述符无 impl、Value 无变体）；⑥ 事务边界建议压到 `with_transaction` 而非裸 begin/commit/rollback；`GenericClient` trait 为驱动无关访问层挂接点。
- **W7 移交**：连接模板 `create → executor.run + ready()`；查询/事务一律作用域化 `with_*` API；并发用 `Pool::with_session`；展示 `CommitRolledBack`/`CommitOutcomeUnknown` 分支。
- **W5 移交**：切分线定稿表述（native=C stub / classic wasm=moonrun 宿主 / wasm-gc 不可用；`protocol` 离线可用）；跨方言类型矩阵输入（Bool 不对称、numeric 双端缺口）。
- W1 矩阵 →W3 开放问题 4 条全部回签（03-data-access.md §7，锚点 §3.8×2、§3.9×2）：事务/流精确 API 已落 §3；protocol 后端无关**成立**（可支撑 W4/W9 离线单测）；moonrun 可移植性注记已给；async.mbt 仍为 standalone 版（官方明文可用，风险不外溢）。
- Bookkeeping: 计划勾选 Phase 1/Phase 2 checkbox 已执行；roadmap 勾选由 coordinator 验收后执行，本执行不触碰 roadmap。验证：age-docs 三门禁 exit 0 + `plan-status --check` receipt integrity PASS（见下方验证记录）。

### W3 验证记录

- `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` → 三门禁 exit 0。
- `node tools/plan-status.mjs --check docs/plans/web-frameworks/2026-12-24-1000-w3-data-access-plan.md` → receipt integrity PASS。

## W4 GraphQL/ORM 现状裁决落盘（web-frameworks roadmap，w4-executor）

- W4 完成（[04-graphql-orm-status.md](../../moonbit-guide/08-web-frameworks/04-graphql-orm-status.md)）：现状实证 + 自研范围裁决 + executor 形态 + ORM 层裁决 + W3 衔接 + 矩阵引证核对 + W9/W10 拆解输入。`00-index.md` W4 行 ⏳ → ✅（实链落位）。
- **裁决级发现：roadmap「语料 grep 0 命中 → 生态无现成 GraphQL 框架」前提被证伪**。`~/ai/moonbit/ecosystem/moonbitstack/moongql/`（0.12.8，`description = "Code-first GraphQL for MoonBit."`，活跃至 2026-12-21）实存：code-first `#gql` 注解、SDL print+parse 双向、subscription、Apollo Federation、DataLoader、内置 IDE、全后端可编译；同 org 还有 moonorm（0.13.0，SQLAlchemy 风格全功能 ORM）。W1 矩阵 grep 未覆盖 `ecosystem/moonbitstack/` 包名面（矩阵 §2 该 org 只收了 moonhttp）。复现命令与计数已录入 04 文档 §1.1 表（moon.mod grep：official/community 0、ecosystem 5；*.mbti grep：official 0、community 3、ecosystem 7——moongql ×4 + 外围 ×3；包名 find：moongql 唯一 gql 系框架）。联网核对已记录：github.com/moonbitstack/moongql 与 mooncakes.io/docs/moonbitstack/moongql（2026-12-24，均 HTTP 200）。
- 裁决结论：自研子集性质从「被迫」改为「有意收窄」（§2：白名单 type/field/argument/非空/列表 + enum 建议，排除 union/interface/subscription/federation/自定义 directive 等，逐项理由 + 重开触发条件）；executor 形态承袭 state_machine `PredicateRegistry` 显式注册表范式（`"<Type>.<field>"` 键 + 函数别名 + fail-closed lookup，无反射），Value 出口用 value_and_errors（保留 `VDec` 定点精度，与 moongql 的 Json/Double 路线差异化）；ORM 层裁决 = 复用 eql_subset `SqlDesc` 为投影层、不做全功能 ORM（生态已有 moonorm/moongql-orm，需要即采、不自研；INSERT/UPDATE/DELETE/JOIN 超出子集边界）。
- **W5 必答移交**：`「复用 moongql vs 自研子集 vs 混合」`对比裁决（04 文档 §2.4）——W5 推荐方案总纲必须显式裁决并记录对 moongql 能力面的否决理由；若选复用/混合，W9/W10 自研范围整体重开、03-data-access §6 缺口清单中 Driver/占位符/codec 三项认领面转移至 moongql `@moondb` 体系。
- **矩阵更正移交（W1 owner/coordinator）**：矩阵 §2 缺 moongql/moonorm 行；矩阵文件不在 W4 Targets 内未改，复现命令见 04 文档 §6.3。
- 其余衔接：protocol 包后端无关「能」结论（03-data-access.md §7.1.2）直接支撑 GraphQL 层离线单测策略（§5.1/§7.1）；§6 矩阵引证核对——矩阵唯一 W4 相关项为 §3.8 L129（挂 →W3 块下，非专属锚点），与 §7 回签一致，不设独立回签清单；03-data-access §6 六项缺口确认为 W10-scoped 既有声明，非新增 W4 义务。
- Bookkeeping: 计划 Phase 1/Phase 2 checkbox 已执行；roadmap 勾选由 coordinator 验收后执行，本执行不触碰 roadmap。

## W5 推荐方案总纲落盘（web-frameworks roadmap，w5-executor）

- W5 完成（[05-recommended-architecture.md](../../moonbit-guide/08-web-frameworks/05-recommended-architecture.md)）：分层裁决总览（§1）+ HTTP 骨架/路由裁决（§2）+ GraphQL 必答三案对比裁决（§3）+ 数据访问选型（§4）+ IoC 定稿（§5）+ 后端总矩阵（§6）+ W6/W7/W8 实现要点（§7）+ 新断言取证清单（§8 N1–N6）。`00-index.md` W5 行 ⏳ → ✅（实链落位）。W9/W10 路由表措辞经核对与裁决一致，未改动（裁决未改变自研前提）。
- **GraphQL 层裁决：自研子集胜出（三案对比）**。复用 moongql 与混合（moongql 协议面 + 自研 resolver 绑定）均否决。决定性新证据（§8 N1–N6，全部 2026-12-24 grep 实证）：moongql 根依赖 15 包（`moongql/moon.mod` import 块），其 server 层绑定 `moonbitstack/moonasgi`（`src/server/pkg.generated.mbti`）而非 core/async/http——moonasgi 又依赖 standalone `moonbitlang/async@0.22.11` + 10 包（`moonasgi/moon.mod`），与推荐骨架（moonback/http_router/postgres.mbt 全绑 core/async）构成同名类型双运行时冲突（判定逻辑承袭 W2 §1.1）；moonasgi 不持有 socket（README L22/L44），语料内无其到 core/async 的传输适配，moongql HTTP 示例仅 TestClient 进程内驱动；`VDec` 定点精度在 moongql 的 `@json.Json` resolver 契约下塌缩为 Double（W4 §3.4 差异化点被放弃）。五维度打分：依赖重量/Value 出口契合/IoC 范式契合三项自研结构性胜出，后端面不劣，维护风险为 moongql 唯一占优维度（被白名单规模 + 离线测试封顶）。
- **W6–W10 影响**：W9/W10 不变（无重开；W4 §2.2/§2.3 重开触发维持；W4 §5.2 三项缺口认领转移不触发，六项缺口全留 W10）；W6 验证形态定为 native 服务端 + js 客户端 + http_router wasm 构建实测附带项；W7 连接模板 pgpool `with_session`/`with_transaction` + 三分支事务演示 + `VDec` Text codec 现场；W8 登记 fullstack-moonbit 旧坐标升级面并点名 standalone-async 混用风险（以 moonasgi/moongql 为反例）。
- **W4 表述修正移交（W4 owner/coordinator）**：W4 §1.2「graphql_handler……core/async http 形态」的 `@http` 来源按 N2 修正为 `moonbitstack/moonasgi/http`（签名同形、命名空间不同源）；W4 文件不在 W5 Targets 内未改。其余衔接：承袭声明见 05 文档 §8 末段（W1–W4 逐锚点）。
- IoC 定稿：三层注册面分界（App 级 TypedKey DI / 请求级 userdata / GraphQL resolver 字符串键注册表）+「配置变更=重编译」口径（设计决策，05 文档 §5.2）。
- Bookkeeping: 计划 Phase 1/Phase 2 checkbox 已执行；roadmap 勾选由 coordinator 验收后执行，本执行不触碰 roadmap。

## W6 最小 HTTP 服务示例交付（web-frameworks roadmap，w6-executor）

- W6 完成（[06-minimal-http.md](../../moonbit-guide/08-web-frameworks/06-minimal-http.md)）：`examples/web/minimal_http/`（moonback 骨架、GET /hello JSON、GET /users/:id trie 参数演示、POST /echo 回显、404 JSON 兜底经 Responder 包装中间件、自建薄 logreq stderr 日志中间件、优雅停机 stop_timeout 注释）+ handler 层测试 6 个（含中间件链序全序断言）+ live smoke 实测（`moon run --target native .` + curl 三路由全过，stderr 日志含 404 路径）。`00-index.md` W6 行 ⏳ → ✅（实链落位）。
- **依赖坐标漂移登记**：`moon add moonbitlang/moonback` registry 实际解析 **0.10.0**（2026-12-24），高于语料 0.9.0（`~/ai/moonbit/official/moonback/moonback/moon.mod`）；示例按解析版本适配，`moon check --deny-warn` + 测试 + live 运行全部实测通过。根 moon.mod 仅新增该 import 块（无 moon.lock 产出）。
- **后端矩阵实测落盘**：native ✅（115/117 passed，2 unsupported 为仓库既有 `examples/basics` panic 用例，本包 6 测试全过）、classic wasm ✅（116/116 全绿）、wasm-gc ❌ / js ❌（moonback 编译失败，首错 `.mooncakes/moonbitlang/moonback/app.mbt:113` `The type @http.ServerConnection is undefined`，原文已录 06 文档 §4）——与 W5 §6 预判一致。**工具行为发现**：`moon test` 从包目录运行实为 module 级全量（含 examples/basics、src/lib 等）；后端矩阵按 per-target 单独实测，不依赖 `--target all` 聚合。
- **http_router wasm 实测结论（W2 §6.4 → W5 §6.1 移交项销账）：wasm 可构建 ✅**。计划偏移：`meguruli/http_router` 未发布 mooncakes（`moon add` → `Module not found in registry`；registry API 实测同），无法按计划在 minimal_http 内声明依赖——探针改为 sibling 包 `examples/web/http_router_wasm_probe/`：语料源码逐字 vendored（804 行零改动，语料只读未动）+ 按实测主旨放开上游 `options(targets: native)` 限制（W2 §6.4「一行 targets 放开」原话）；`moon check --target wasm` exit 0、探针测试 native/wasm 双过。**此项超出本 WI owner 路径（新增 examples/web/http_router_wasm_probe/），在此显式登记**；结论不改变 W5 主裁决（路由仍 moonback 内建 trie，与 http_router 不可叠加）。
- **测试形态口径落地**：计划「不依赖真实端口监听」——moonback `Context` 为 priv 类型，外部无法构造 `Request`，故采用语料先例（`unstable_logreq` wbtest / `otelmoonback` 测试）的 `@moonback.listen(port=0)` 回环临时端口（OS 分配，不绑固定端口）+ 进程内 core/async http client 驱动；纯函数 payload builder 另留脱端口直测面。已在 06 文档 §7 口径漂移登记。
- MoonBit 语法实测踩坑（录 06 文档 §3 供后续示例复用）：async 匿名 lambda 不写 `async`、async 调用不加 `await`、raising 调用需调用方签名带 `raise`、`StringView` 出 JSON 用插值替代已废弃 `to_string()`。
- Bookkeeping: 计划 Phase 1/Phase 2 checkbox 已执行；roadmap 勾选由 coordinator 验收后执行，本执行不触碰 roadmap。

## W7 postgres CRUD 真库示例交付（web-frameworks roadmap，w7-executor）

- W7 完成（[07-pg-crud.md](../../moonbit-guide/08-web-frameworks/07-pg-crud.md)）：`examples/web/pg_crud/`（PG_CRUD_URL 环境注入 + ssl_mode=Disable 连接模板、users 表 CRUD 全参数化、pgpool `with_transaction` Ok 提交/Err 回滚、client 端回调 raise→rollback、client 端 `CommitRolledBack` 第三分支、SqlDesc 读路径最小绑定演示：Select(`?`)→`$n` 重写→Value 装箱 `&ToSql`→真库执行→FromSql 解箱回 Value、VDec 双向 codec 现场解法）+ 9 个真库 wbtest（每操作 ≥2 断言含不存在 id/空页/回滚无痕边界，唯一表名隔离）。**本 WI 是 porting-difficulties WI10 mock-only 缺口登记后的首个真库实证交付——全部断言真实 PostgreSQL 状态，无 mock**。`00-index.md` W7 行 ⏳ → ✅（实链落位）。
- **真库环境登记**：PostgreSQL 17.9（Homebrew postgresql@17）@127.0.0.1:5432（本地 trust），专用库 `web_frameworks_w7`；测试直连，psql 侧独立复核 proof marker 行实测落盘（`w7-proof-row | 99.00`，07 文档 §2）。
- **依赖坐标**：`moon add moonbit-community/postgres` 解析 **0.1.4**（与 W3 语料取证一致，无漂移）；另补 `moonbitlang/async@0.22.5`（postgres 自身依赖，module import 块同步登记）。
- **后端矩阵实测**：native ✅（包级 9/9 全绿；module 级 126 total/124 passed/2 unsupported 既有 panic 用例）；classic wasm ✅（moonrun 宿主导入真库连接跑通，包级 9/9、module 级 125/125 全绿，无 module 级污染）；wasm-gc/js ❌（targets 声明收窄，承袭 W3 §4）。`moon check --deny-warn` exit 0。
- **新发现（07 文档 §8，W8/W10 必读）**：① postgres 0.1.4 绑 standalone async@0.22.5——任务组若用 core/async（moonback 同款）`pool.ready()` 直接 PanicError SIGABRT（双调度器混用是运行时崩溃级，W5 §3 N1 风险升级实证；W8 装配边界必裁决）；② 未类型化参数按服务端推断类型做 accepts 检查（serial 列 `$1` 推断 int4 vs Int64 → WrongType，解法显式 `::int8` cast）；③ `Row::get_text` 不能读 Binary 列，可靠形为 `col::text` + String；④ numeric Binary wire 头实测为 16 位窄化变体（ndigits/weight/sign/dscale 均 u16，两值交叉验证），NumericDec FromSql 据此自解（07 文档 §5.1）；⑤ `CommitRolledBack` 可达路线实测确定：aborted 事务须经 **`Transaction::execute`（portal，不留流）** 触发错误后吞错再 commit——经 `tx.query` 流触发则 finish() `cleanup_error` 记账静默降级 rollback 并重抛原错误（upstream transactions.mbt 源码级定位）；⑥ `ClientError` 为 `pub suberror` 包外只读，示例侧错误走本地 `PgCrudError`。
- **Deferred But Adjudicated（计划已登记显式重开事件）**：pool-TypedKey IoC 装配 → W8（重开事件 = W8 fullstack 装配 moonback+db）；双 `with_session` 并发演示 → W10（重开事件 = W10 resolver 并发取数）。W5 §7.2 其余项全部落地；W3 §6 缺口清单逐条对照落 07 文档 §7（①②③⑤⑥ 实际踩到并有处置，④⑤ 未触发留 W10）。
- MoonBit 语法踩坑补录（承 W6）：`try?` 已移除（`try Ok(e) catch { e => Err(e) }`）、`String::split` 返回 Iter 需 collect、`for i in n` 需区间 `0..<n`、struct 构造 `T::{..}`、泛型 enum 构造后接 `.field` 会被解析为 struct-update（须临时绑定）。
- Bookkeeping: 计划 Phase 1/Phase 2 checkbox 已执行；`## Deferred But Adjudicated` 两行已补显式重开条件（review iteration 2 承诺）；roadmap 勾选由 coordinator 验收后执行，本执行不触碰 roadmap。

### W7 验证记录

- `cd examples/web/pg_crud && moon check --deny-warn` → exit 0。
- `moon test --target native -p nop/nop-moonbit/examples/web/pg_crud` → `Total tests: 9, passed: 9, failed: 0.`；module 级 → `Total tests: 126, passed: 124, failed: 0, unsupported: 2.`（既有 examples/basics panic 用例）。
- `moon test --target wasm -p …` → `Total tests: 9, passed: 9, failed: 0.`；module 级 → `Total tests: 125, passed: 125, failed: 0.`。
- `moon run --target native .` live smoke → `inserted id=1 / paged rows=1 / sqldesc demo values=4`。
- psql 独立复核：`select id, name, age, active, balance from pg_crud_proof …` → 3 行 `w7-proof-row | 99.00`（原文见 07 文档 §2）。
- age-docs 三门禁：`node tools/check-doc-references.mjs`（124 active docs，classifications 全绿）exit 0；`node tools/check-doc-timeliness.mjs` exit 0；`node tools/check-docs-garbled.mjs` exit 0（heuristic 5 likely-garbled 为既有候选，非 blocking）。
- `node tools/plan-status.mjs --check docs/plans/web-frameworks/2026-12-24-1400-w7-pg-crud-plan.md` → `receipt integrity: PASS`（`not delivery-ready` 项为 `## Verification` receipt 未填写所致——按任务边界本执行不写入该 region，由 review/closure 链补）。

## W8 fullstack 参考示例交付（web-frameworks roadmap，w8-executor）

- W8 完成（[08-fullstack-notes.md](../../moonbit-guide/08-web-frameworks/08-fullstack-notes.md)）：`examples/web/fullstack_notes/`（notes 共享组件包 js+native+wasm 同源 SSR/hydration、server 入口经 rabbita/server 0.20.0 装配 moonback + TypedKey DI 装配点 + `/api/notes`/`/api/di/notes-count`、browser 入口 js hydration、public 静态资产）+ 4 个 wbtest 全绿 + warren 工作流四路实测（dev 冒烟含 WARREN_CLIENT 注入 live 断言、build wasm 分发、`--server-target native`、`--bundle` 单执行体异目录自持）。`00-index.md` W8 行 ⏳ → ✅（实链落位）。
- **Dual-scheduler Decision（W7 §8.1 移交项裁决）：不可行，显式否决**。probe 双向嵌套实测对称崩溃（core 驱动下 standalone `pool.ready()`/`with_task_group` PanicError SIGABRT；standalone 驱动下 `@moonback.listen` socket 注册即崩，原文录 08 文档 §3）。根因源码级实证：两套 async 各持独立调度器实例与事件循环（core/async 包级全局自初始化 scheduler vs standalone 经 `@runtime_internal.get_current_scheduler()` 取 runtime 指针），`async fn main` 引导由被链接方的 `run_async_main` 独占，首个跨调度器 I/O 原语即 `current_coroutine().unwrap()` None。**对 W5 架构结论的影响：W5 §6「整栈」矩阵的 moonback+postgres 同进程组合不成立**——需要 db 的推荐栈场景，数据访问层要么等 postgres.mbt 迁 core/async，要么走进程外隔离；重开条件三条已录 08 文档 §3。W7 §9 pool-TypedKey provide 的机制面（TypedKey provide/require + 观测路由）已在本示例落地，pool 实例接入随否决 Deferred。
- **坐标升级验证（W2 遗留回签）**：语料 fullstack-moonbit（hackwaly/moonback@0.8.1、async@0.21.0、rabbita@0.15.4、x@0.5.1）→ 本示例解析 moonbitlang/moonback@0.10.0、async@0.22.5（W7 口径）、rabbita@0.20.0、x@0.5.10、bundle@0.1.0、warren `moon install` 解析 0.6.1——全组合升级成立，SSR+hydration 契约不变量（WARREN_* env + 注入脚本 + `/index.js`）live 验证保持；两处 API 断代：rabbita 0.20.0 `Server(assets?)` 由 Map 语义改 async path reader，warren 0.6.1 bundle 机制由 `warren_assets.mbt` 桩改为 `moon.pkg.in`（`@WARREN_LINK_FLAGS@`）+ `moonbit-community/bundle`（`open_self`），语料 0.5.0 README 迁移指引对 0.6.1 已过时（08 文档 §4.1）。
- **后端矩阵**：native ✅（check --deny-warn exit 0 + 包级 4/4 + live smoke 200）；classic wasm ⚠️ 分发实测成立（bundle 接入前 `dist/server.wasm` moonrun 跑通 SSR/api 200），接入后 in-tree wasm 构建被 `bundle` 包 `supported_targets = "native"` 阻塞（`does not support target backend 'wasm'` 原文录档）——bundle 与 wasm 分发在包声明层互斥，登记 residual；js ✅ 浏览器入口（warren 以 `--target js` 构建 browser 包实测） / ❌ 服务端（承 W2 §1.5）；wasm-gc ❌（承切分线）。
- 计划偏移登记（均录 08 文档）：① 本 WI 未按语料 README 造 `warren_assets.mbt`（0.6.1 不消费，最终形态已删）；② server 包 targets 从计划的 native+wasm 收窄为 native（bundle 依赖所致，wasm 分发证据保留于接入前实测）；③ 测试端口用固定高位端口 + 启动重试（rabbita Server 不暴露监听器、`port=0` 端口不可知 + 重绑竞态，与 W6 `port=0` 口径差异已注记）。
- Bookkeeping: 计划 Phase 1/Phase 2 checkbox 已执行；roadmap 勾选由 coordinator 验收后执行，本执行不触碰 roadmap。

### W8 验证记录

- `cd examples/web/fullstack_notes && moon check --deny-warn` → exit 0。
- `moon test --target native -p nop/nop-moonbit/examples/web/fullstack_notes/server` → `Total tests: 4, passed: 4, failed: 0.`
- `moon run --target native server` live smoke → SSR `/` 含 notes 项 + `id="notes-list"` 挂载锚 + `/index.js`/`/styles.css` 引用 + `__rabbita_transcript` 标记；`/api/notes` → `{"notes":[...],"count":3}`；`/api/di/notes-count` → `{"key":"fullstack_notes.store","resolved":true,"count":3}`。
- warren 0.6.1：`warren dev --browser-entry browser --server-entry server --server-target native` 冒烟 ✅（live HTML 含 `__warren/client.js` 注入脚本）；`warren build`（wasm）/`--server-target native`/`--bundle` 产物结构清单与运行断言录 08 文档 §4。
- age-docs 三门禁 + `plan-status --check`：见下方验证记录。

### W8 record-note 评估（guide §8）
- bug note：不需要——未发现上游/产品缺陷级回归；rabbita 0.20 assets API 断代与 warren 0.6.1 bundle 机制变更是上游 API 语义演进，已在 08 文档升级表 + 断代登记中完整记录（非本仓库 bug）。
- lesson：值得写——「上游 mooncakes 依赖坐标升级需先做断代面核对（README 迁移指引可能滞后于实际版本，如 warren 0.6.1）」为跨会话实践规则，登记为候选 lesson，随 W11 收口统一落 `docs/lessons/`（本行即评估记录，非 negative）。

## W9 GraphQL schema 子集 parser 交付（web-frameworks roadmap，w9-executor）

- W9 完成（[09-graphql-schema.md](../../moonbit-guide/08-web-frameworks/09-graphql-schema.md)）：`examples/web/graphql_schema/`（手写 RD lexer→parser→enum AST→printer，纯算法包：仅 moonbitlang/core，无 I/O、无 mooncakes 依赖；INV 契约注释承袭 eql_subset 先例）。文法面 = W4 §2.2 白名单逐条对应（默认值字面量六变体枚举标注为计划派生、非 W4 原文，review 要求）；排除面（union/interface/implements/directive/schema{}/description/`|`/`@`）解析拒绝各 ≥1 反例；错误模型四类别（IllegalToken/UnterminatedString/UnexpectedToken/MalformedType）带字节偏移位置；round-trip `parse ∘ print` Eq 等价（AST 无 span 裁决，plan Goals-3 可选项落定）。`00-index.md` W9 行 ⏳ → ✅（实链落位）。
- 实现过程中修复两处设计缺陷（均测试先行暴露）：① parse_field 的 argument 循环依赖逗号 token 分隔，而 lexer 按 GraphQL 语义跳过逗号 → 多 argument 无逗号输入死循环（改为逐个消费直到 `)`）；② parse_type 的 `[` 分支漏包 `TList` 包装 → 列表类型被静默降级为非空标量（`[User!]!` → `User!!`），contract 正例与 round-trip 捕获。另加字段/argument 循环无进展强制前进守卫（TIllegal 错误分支不消耗 token 的死循环防护，承袭 eql_subset 同步恢复性质）。
- 四后端全绿（包级 `moon test -p`，20 tests × native/wasm/js/wasm-gc，per-target 实测原文见 09 文档 §6）；`moon check --deny-warn` exit 0。（W10 执行时顺带修正：本行原记「17 tests」为 closure audit 回归新增前的旧计数，20 为现行实测。）
- Bookkeeping: 计划 Phase 1/Phase 2 checkbox 已执行；roadmap 勾选由 coordinator 验收后执行，本执行不触碰 roadmap。

### W9 验证记录

- `cd examples/web/graphql_schema && moon check --deny-warn` → exit 0。
- `moon test --target native -p nop/nop-moonbit/examples/web/graphql_schema` → `Total tests: 20, passed: 20, failed: 0.`
- `moon test --target wasm -p …` → `Total tests: 20, passed: 20, failed: 0.`；js / wasm-gc 同口径各 20/20（四后端矩阵原文录 09 文档 §6）。（W10 执行时顺带修正：原记 17 为 closure audit 前旧计数。）
- age-docs 三门禁 + `plan-status --check`：见下方验证记录。

### W9 record-note 评估（guide §8）

- bug note：不需要——两处设计缺陷均为本 WI 新代码在自身测试中先行暴露并当次修复，非既有产品缺陷，无回归面。
- lesson：候选一条——「手写 parser 的循环终止不得依赖可选分隔符 token（如 GraphQL 逗号为无意义分隔符），须以结构边界（`)`/`}`/EOF）为循环条件并配无进展守卫」；与 eql_subset 既有同步恢复实践同源，随 W11 收口统一评估是否落 `docs/lessons/`（本行即评估记录）。
- W9 closure audit round 1 修复（blocking ×1 + non-blocking ×1）：printer `print_value` 字符串默认值补文法转义集重转义（`\"` `\\` `\n` `\t`，与 09 文档 §2 EBNF escape 集一致——原实现对含转义字符默认值 round-trip 断裂）；新增 round-trip 回归 2 例（转义默认值 round-trip + 重 parse 值恒等）与负数默认值 `= -1` 解析拒绝错误路径 1 例（词法面无 `-` token，IllegalToken@pos20）；四后端复跑 20/20 全绿（native/wasm/js/wasm-gc 同计数），`moon check --deny-warn` exit 0，age-docs 三门禁复跑 exit 0；09 文档 §6 矩阵与测试组织同步更新。「round-trip 成立」验收断言保持无限定词成立。

## W10 GraphQL executor + resolver 显式注册表交付（web-frameworks roadmap，w10-executor）

- W10 完成（[10-graphql-exec.md](../../moonbit-guide/08-web-frameworks/10-graphql-exec.md)）：`examples/web/graphql_exec/`——查询文档心形 parser（**lex-reuse 裁决：复用 graphql_schema 导出 `lex`**，其 Token 集覆盖 `{ } ( ) : = 名称/标量`，逗号跳过已验；fragment/变量/别名/操作名解析显式拒绝各 ≥1 测试）→ schema 校验器（字段存在/参数名与必填匹配/字面量类型匹配/默认值回填/选择集形态/类型引用存在，错误带点分路径如 `user.notes.title`）→ resolver 显式注册表（`"Type.field"` 字符串键 register/lookup/**duplicate-reject**——较 state_machine PredicateRegistry 的静默覆盖更强，plan Phase 1 要求）→ executor（query = pool 会话面逐根字段求值；**mutation = 每操作文档一次 `with_transaction`**，根字段错误整文档回滚——W4 §5.2 缺口⑥裁决落地）→ postgres resolver 原型（users get/list 分页/insert/update/delete：读路径 SqlDesc 投影全链 `Select→gen_sql→?→$n→装箱→真库→按 shape 解箱`，写路径原生参数化 SQL；DDL 用 bigserial 贴合 VInt(Int64) 通道）。
- W4 §5.2 / 03-data-access §6 缺口逐条裁决落档（10 文档 §5.1 表，8 条）：占位符 `?`→`$n` 通用适配、numeric codec（DecText/NumericDec 双向 carrier）、Driver async 化（resolver 契约直接 async，同步 Driver trait 不消费）、事务边界压 `with_transaction` 四项**实现**；VList/VMap 归一、时间类型、UInt64 计数（窄化等值比较不入 Value 面）、跨库 Bool 不对称四项**显式不支持/登记**（各带重开条件）。`04-graphql-orm-status.md` §5.2 已追加 W10 裁决结果回指；`00-index.md` W10 行 ⏳ → ✅（实链落位）。
- **W5 §3 架构结论验证性回签**：自研子集裁决（依赖重量/Value 出口契合/IoC 范式契合三维度胜出）经 W10 实装复验成立——① 零新增 mooncakes 依赖（仅本仓库原型 + W7 口径 postgres@0.1.4/async@0.22.5）；② resolver 直出 `Value`、`VDec` 定点全程贯穿（真库实测 balance 7.25 经 numeric 精度无损回读/落库，psql 侧独立复核一致）；③ `Type.field` 注册表承袭 state_machine 范式零范式分裂。W5 §5.1 三层注册面第 3 层（schema 派生静态绑定面 → 字符串键注册表）按裁决落地。一处范式增强（非偏离）：registry duplicate-reject 较 state_machine 静默覆盖更强，系 plan Phase 1 显式要求。
- 测试：离线 3（parser/validator/registry）+ 真库 3（端到端 query 含分页三边界与 VDec 定点回读、mutation 事务提交/整文档回滚数据不变/query 误入通道拒绝、psql 复核专表），6 tests 全绿；唯一表名隔离承 W7 口径；无 module-level 污染、无 wasm 失败（native/wasm 同计数，per W7 先例无需登记）。
- 实现中当次修复两处设计缺陷（测试先行暴露）：① `exec_values` 写路径 SQL 未经 `?`→`$n` 适配即下发（postgres.mbt 只认 $1..$n）→ Database 错误，修复为写路径同过通用重写；② 可空 miss 直通不彻底——`user` 返回 `VNull` 后其子选择集报 `subselection on non-object value`、且父 null 时子字段投影报 resolver miss → 补 null 双向短路（project VNull 直通 + 子树父 null 直通）。
- Bookkeeping: 计划 Phase 1/Phase 2 checkbox 已执行；roadmap 勾选由 coordinator 验收后执行，本执行不触碰 roadmap；本节顺带修正上文 W9 小节「17 tests」旧计数为 20（closure audit 后现行值）。

### W10 验证记录

- `cd examples/web/graphql_exec && moon check --deny-warn` → exit 0。
- `moon test --target native -p nop/nop-moonbit/examples/web/graphql_exec` → `Total tests: 6, passed: 6, failed: 0.`
- `moon test --target wasm -p nop/nop-moonbit/examples/web/graphql_exec` → `Total tests: 6, passed: 6, failed: 0.`
- psql 侧独立复核（`gql_exec_proof`）：`select id, name, age, active, balance from gql_exec_proof order by id;` → `1 | w10-gql-exec-proof | 42 | t | 7.25`。
- age-docs 三门禁 + `plan-status --check`：见下方验证记录。

### W10 record-note 评估（guide §8）

- bug note：不需要——两处设计缺陷均为本 WI 新代码在自身 wbtest 中先行暴露并当次修复，非既有产品缺陷，无回归面（承 W9 同口径评估）。
- lesson：候选一条——「跨层占位符契约（`?` vs `$n`）必须在统一收口点适配，写路径与读路径同源；绕过收口点的原生 SQL 组装点是回归高发位」，随 W11 收口统一评估是否落 `docs/lessons/`（本行即评估记录）。

## W11 横向一致性检查与完成总结——roadmap 收口（web-frameworks roadmap，w11-executor）

- **roadmap 完成总结**：web-frameworks roadmap 11 个 WI（M1×4 / M2×4 / M3×2 / M4×1）全部交付。文档面：`docs/moonbit-guide/08-web-frameworks/` 00–11 共 12 个文档（新增 [11-closeout.md](../../moonbit-guide/08-web-frameworks/11-closeout.md) 完成快照：架构定稿快照含 dual-scheduler 修订 / 交付清单与测试计数 / 后端约束切分线总表 / 残留与重开条件汇总表 11 行 / 后续建议）；示例面：`examples/web/` 6 包全绿。roadmap「Recommended Implementation」节按 W11 定稿重写（moonback 骨架 + dual-scheduler 修订后的数据访问边界 + 自研 GraphQL + 编译期注册表 IoC + wasm-gc 离线-only 五条）；Current Baseline「GraphQL 无现成框架 grep 0 命中」陈旧前提已按 W4 证伪结论改写（moongql 实存，W5 对比裁决维持自研）。roadmap W11 勾选由 coordinator 验收后执行，本执行不触碰 roadmap；`00-index.md` W11 行 → ✅ 已交付（实链 11-closeout.md）。
- **一致性检查结论**（逐条录 11-closeout.md §5）：dual-scheduler 结论 07 §8.1 / 08 §3（权威 Decision 原文）/ 10 §7 三处为同一裁决的不同粒度引用，无矛盾；后端切分线与注册表范式措辞跨文档一致；裁决链 W4→W5→W8→W10 无自相矛盾。笔误级修正 3 处：① 01-ecosystem-matrix.md Status 🚧→✅（漏更）；② 06 文档「6 个 async test」→5（以包代码 `-p` 实测计数为准，append-only 日志不改写、本行登记）；③ 本计划 Current Baseline「4 个示例包」→6 目录计数修正。实质矛盾 0，无需升级 Fix 项。
- **残留裁决**：① W8 hydration 浏览器闭环自动化 → **登记 residual**（本仓库 e2e 基建为 React 内核驱动，不覆盖 MoonBit js 浏览器产物；单建基建超出示例定位；重开条件见 11-closeout §4 表第 3 行）；② W10 `check_root_resolvers` 覆盖 → **补 1 测试**（离线 fail-closed root 反查 + 子对象投影豁免；native/wasm 7/7 全绿，销账，10 文档 §6 矩阵同步 6→7）；③ 全 roadmap 残留汇总为重开条件表 11 行（11-closeout §4：dual-scheduler 三条件、bundle/wasm 互斥拆包、405、numeric wire、W4 排除项、类型缺口、HTTP/3 QUIC、moongql 复用等）。
- **lesson 落盘**：`docs/lessons/03-mooncakes-coordinate-upgrade-api-break-check.md`（W8 record-note 承接：mooncakes 依赖坐标升级须先做断代面核对——旧坐标 README 迁移指引对解析版本不成立，签名同形也须验语义；compact register 承 01 先例格式），已登记 lessons/README.md 索引。W9/W10 候选 lesson（parser 循环终止守卫、占位符统一收口）经收口评估暂不落盘：规则面已被 eql_subset/10 文档既有契约与 INV 注释承载，无独立新增决策路径——本行即评估记录。
- **moon-test 执行注记**：按计划绑定循环 6 包（graphql_schema/graphql_exec/pg_crud/fullstack_notes/server/minimal_http/http_router_wasm_probe），**全部走 primary `-p nop/nop-moonbit/<pkg>` 分支，无一回退到 module 级分支**；`moon check --deny-warn` 循环 6/6 exit 0。
- Bookkeeping: 计划 Phase 1/Phase 2 checkbox 已执行；roadmap 勾选由 coordinator 验收后执行，本执行不触碰 roadmap。

### W11 验证记录

- `for d in examples/web/*/; do (cd "$d" && moon check --deny-warn); done` → 6/6 exit 0。
- moon-test 循环（primary `-p` 分支）：graphql_schema **20/20**、graphql_exec **7/7**（含 W11 新增 check_root_resolvers 测试）、pg_crud **9/9**（真库）、fullstack_notes/server **4/4**、minimal_http **5/5**、http_router_wasm_probe **1/1**——全绿，0 failed。
- `moon test --target wasm -p …graphql_exec` → 7/7（补测后 wasm 复跑，10 文档 §6 矩阵同步）。
- age-docs 三门禁 + `plan-status --check`：见下方验证记录。
