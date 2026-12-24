# MoonBit Web 生态能力矩阵（W1 / M1-WI1）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` W1（用户 2026-12-24 目标）
> Evidence: 本地语料 `~/ai/moonbit/`（只读；实际子根 `~/ai/moonbit/official/`、`~/ai/moonbit/community/`、`~/ai/moonbit/ecosystem/`）。文中路径均为相对语料根的真实路径，已逐一 `ls`/grep 验证；禁引 `_tmp/`、`target/`、`build/` 目录。
> Status: ✅ 已交付（验收以 roadmap 勾选为准；W11 一致性检查修正——00-index 与 roadmap 均已勾选，本行状态标记漏更）
> 方法纪律（WI7 教训）：每个被引用的符号/签名均 grep 语料源码或 `pkg.generated.mbti` 取证并记录出处；后端可用性以 `moon.pkg`/`moon.mod` target 声明或 README 明文为证，不凭记忆。

## 1. 元信息

- 语料子根：`~/ai/moonbit/official/`（官方仓库克隆）、`~/ai/moonbit/community/`（moonbit-community 等社区仓库克隆）、`~/ai/moonbit/ecosystem/`（按 GitHub 用户组织的其余仓库克隆）。目标项目实际路径见 §2 表。
- 活跃度取各自仓库 `git log -1` 的最近提交日期（2026-12-24 取证）。
- 后端术语：`native`（C FFI 本机）、`wasm`（classic wasm1，moon 工具链默认 wasm 目标）、`wasm-gc`、`js`。

## 2. 总览矩阵

| 项目 | 语料路径 | 角色 | 后端可用性 | 活跃度（最近提交） | 关键证据 |
| --- | --- | --- | --- | --- | --- |
| moonbitlang/async（standalone，core/async 前身） | `~/ai/moonbit/official/async` | 异步 IO 运行时：socket/tls/http/websocket/fs/process | wasm1+native 全量（Linux/macOS/Windows）；js 有限（浏览器兼容级）；wasm-gc 未支持（README 明文待办）；tls 需 OpenSSL/Schannel | 2026-12-15 | `~/ai/moonbit/official/async/README.md` L5-6、L29、L71-73；`~/ai/moonbit/official/async/moon.mod`（`preferred_target = "native"`） |
| moonbitlang/core/async（stdlib 内置版） | `~/ai/moonbit/official/core/async` | 同上，stdlib 版（官方推荐新项目直接用） | 同族同源；含 `.wasm.mbt` 后端分文件（如 `integration.wasm.mbt`、`tls/tls.wasm.mbt`、`socket/ffi.wasm.mbt`） | core 仓库 2026-12-21 | `~/ai/moonbit/official/core/async/MIGRATION.md`；`~/ai/moonbit/official/core/async/tls/tls.wasm.mbt` |
| http-server-mbt | `~/ai/moonbit/ecosystem/unmbt/http-server-mbt` | 静态文件 HTTP 服务器（CLI，零依赖，内核零拷贝 sendfile/TransmitFile/IOCP） | native（三平台 CI 矩阵）；另有 Node WasmGC 宿主嵌入示例（实验性，非自持服务端） | 2026-11-12 | `~/ai/moonbit/ecosystem/unmbt/http-server-mbt/README.md`（Platform Support Matrix 表、wasm-node 段）；`moon.mod` `preferred_target = "native"` |
| moonhttp | `~/ai/moonbit/ecosystem/moonbitstack/moonhttp` | HTTP 协议格式库（无 I/O）：HTTP/1–HTTP/3、WebSocket 帧、SSE、multipart、cookie/form/conditional | 无 `supported_targets` 限制（grep 全包无声明）→ 后端无关的纯格式编解码；I/O 需自接（如 core/async socket） | 2026-12-21 | `~/ai/moonbit/ecosystem/moonbitstack/moonhttp/README.md` L1-3；`src/` 包清单（http1/http2/http3/ws/sse/hpack/qpack…） |
| http_router | `~/ai/moonbit/community/http_router` | 高性能 HTTP 路由（radix tree，1.2k 行） | 仅 native（`moon.pkg` `targets: { "http_router.mbt": [ "native" ] }`）；依赖 `moonbitlang/core/async`（http/io） | 2026-12-01 | `~/ai/moonbit/community/http_router/moon.pkg`；`~/ai/moonbit/community/http_router/pkg.generated.mbti` |
| moonback | `~/ai/moonbit/official/moonback` | 官方 web 后端框架：路由、中间件、WebSocket 升级、优雅停机、模块级 DI | 声明无 `supported_targets` 限制，但运行底座是 `moonbitlang/core/async`（allow-experimental-packages 引用其 async/http/websocket/socket）→ 实际可用面随 async 后端矩阵；`moon.mod` `preferred_target = "native"` | 2026-12-03 | `~/ai/moonbit/official/moonback/README.md` L1-33；`~/ai/moonbit/official/moonback/moonback/moon.pkg`（import 块）；`~/ai/moonbit/official/moonback/moonback/moon.mod` |
| rabbita | `~/ai/moonbit/community/rabbita` | 前端声明式 UI 框架（Elm/Bonsai 风格，流式 VDOM，~15KB min+gzip） | 浏览器端框架（js/wasm 浏览器产物；warren 以 js 构建 browser entry） | 2026-12-20 | `~/ai/moonbit/community/rabbita/README.md` L1-22；`~/ai/moonbit/community/rabbita/rabbita/moon.mod`（`moonbit-community/rabbita` 0.19.0） |
| warren | `~/ai/moonbit/community/rabbita/warren` | Rabbita 应用 dev/build CLI（预览、SSR+hydration 打包） | 工具本身 `preferred_target = "native"`；产物约定：`cmd/browser` → js，`cmd/server` → wasm（默认）或 native（`--server-target native`） | 2026-12-20 | `~/ai/moonbit/community/rabbita/warren/README.md` L1-30；`~/ai/moonbit/community/rabbita/warren/moon.mod` |
| proton | `~/ai/moonbit/community/proton` | 桌面应用框架（CEF 内嵌 Chromium + web 前端，模板用 Rabbita+Warren） | 桌面三平台（macOS Apple Silicon / Windows x64 / Linux x64）native；非 web 服务端框架 | 2026-12-16 | `~/ai/moonbit/community/proton/README.md` L1-42 |
| otelmoonback | `~/ai/moonbit/ecosystem/kkkiio/otelmoonback` | Moonback 的 OpenTelemetry HTTP 服务端插桩（SERVER span、W3C trace context、时长 metric） | 仅 native（`moon.pkg` `supported_targets = "native"`） | 2026-12-07 | `~/ai/moonbit/ecosystem/kkkiio/otelmoonback/pkg.generated.mbti`；`~/ai/moonbit/ecosystem/kkkiio/otelmoonback/moon.pkg` |
| postgres.mbt | `~/ai/moonbit/community/postgres.mbt` | PostgreSQL 驱动：`client`（FIFO 单会话）+ `pgpool`（多会话并发池）+ `protocol`（后端无关） | client/pgpool：`native+wasm`（classic，`moon.pkg` 声明）；README 明文 WasmGC 缺 socket/TLS runtime，live 连接不可用 | 2026-11-19 | `~/ai/moonbit/community/postgres.mbt/README.md` L12-17；`~/ai/moonbit/community/postgres.mbt/client/moon.pkg` L22、`pgpool/moon.pkg` L10 |
| sqlite3.mbt | `~/ai/moonbit/community/sqlite3.mbt` | SQLite3 薄绑定（C API：open/prepare/bind/step/column） | native+wasm（classic；native 仓内自带 SQLite 3.49.1，wasm 走 moonrun host imports） | 2026-11-12 | `~/ai/moonbit/community/sqlite3.mbt/moon.pkg` L20；`~/ai/moonbit/community/sqlite3.mbt/README.md` L5-6 |
| fullstack-moonbit（示例） | `~/ai/moonbit/community/fullstack-moonbit` | 全栈 todo 示例：Rabbita+Moonback、SSR+hydration、warren dev/build、Proton 桌面打包 | warren 产物矩阵（server wasm 默认/native 可选）；注意其依赖为旧坐标 `hackwaly/moonback@0.8.1` + `moonbitlang/async@0.21.0` | 2026-08-20 | `~/ai/moonbit/community/fullstack-moonbit/README.md` L1-37；`~/ai/moonbit/community/fullstack-moonbit/moon.mod` import 块 |

## 3. 逐项目小节

### 3.1 moonbitlang/async 与 moonbitlang/core/async（异步运行时五模块）

两个克隆同源：`~/ai/moonbit/official/async` 是 standalone 发布仓（moonbitlang/async 0.22.11），`~/ai/moonbit/official/core/async` 是并入 stdlib 的版本（官方 README 明文「This library will be replaced by moonbitlang/core/async … we recommend using moonbitlang/core/async directly」——`~/ai/moonbit/official/async/README.md` L9-12）。

**后端声明** [S]：`~/ai/moonbit/official/async/README.md` L5-6「full support on Wasm1/native backend on Linux/MacOS/Windows, and has limited, browser-compatible support on JavaScript backend」；L71-73 待办表 `[X] wasm1 backend / [ ] wasm-gc / [X] Javascript backend`。

- **http**（客户端+服务端，含 CONNECT 代理）[S]：`~/ai/moonbit/official/async/src/http/pkg.generated.mbti`
  - 服务端：`pub async fn Server::Server(@socket.Addr, dual_stack? : Bool, reuse_addr? : Bool, headers? : Map[CaseInsensitiveString, String]) -> Self`、`pub async fn Server::run_forever(Self, async (Request, &@io.Reader, ServerConnection) -> Unit, allow_failure?, max_connections?) -> Unit`、`ServerConnection::send_response(Int32, String, extra_headers?, cookies?)`。
  - 客户端：`pub async fn get(String, headers?, body?, proxy? : Client) -> (Response, &@io.Data)`、`RequestMethod` enum（Get/Head/Post/…/Connect）。
- **websocket**（wss 支持）[S]：`~/ai/moonbit/official/async/src/websocket/pkg.generated.mbti` — `pub async fn Conn::connect(String, headers?, proxy?) -> Self`、`Conn::from_http_server(@http.Request, @http.ServerConnection) -> Self`（服务端升级）、`Conn::send_text/send_binary/recv/ping`。
- **tls**（OpenSSL/Schannel）[S]：`~/ai/moonbit/official/async/src/tls/pkg.generated.mbti` — `pub async fn[Inner : @io.Reader + @io.Writer] Tls::client(Inner, verify?, host?, sni?, trust? : TrustedRoot) -> Self`、`Tls::server(Inner, private_key_file~, certificate_file~, …)`；实现文件 `~/ai/moonbit/official/async/src/tls/openssl.mbt` + `openssl.c`、`schannel.mbt` + `schannel.c`、`tls.wasm.mbt`（wasm1）。
- **socket**（TCP/UDP，native-stub）[S]：`~/ai/moonbit/official/async/src/socket/pkg.generated.mbti` — `pub struct Tcp`、`pub async fn Tcp::connect(Addr) -> Self`、`Tcp::connect_to_host(StringView, port~)`、`pub struct TcpServer`；`~/ai/moonbit/official/async/src/socket/moon.pkg` `options("native-stub": [ "socket.c" ])`。
- **fs** [S]：`~/ai/moonbit/official/async/src/fs/pkg.generated.mbti` — `pub async fn open(StringView, mode~, …) -> File`、`read_file`、`write_file`、`opendir`、`readdir`；目录监听 `watch.mbt`（`watch_inotify.c`/`watch_kqueue.c`/`watch_windows.c` native stub）。

开放问题（→W2/W5）：
1. js 后端「limited, browser-compatible」的确切边界（哪些 API 在 js 下 unimplemented——`~/ai/moonbit/official/async/src/http/client.js.mbt` 与 `unimplemented.mbt` 的覆盖面）需在 W2 实测确认，直接影响 W6「native+js 双后端验证」的示例选型。
2. core/async 版与 standalone 版的 API 漂移面（`~/ai/moonbit/official/core/async/MIGRATION.md` 列出的迁移项）——新代码统一以哪版为准需在 W5 裁决（官方推荐 core 版，但 moonback/http_router 当前各引不同版本）。
3. `Server::run_forever` 的 handler 签名是「无中间件抽象的裸回调」（`Request, &@io.Reader, ServerConnection`），中间件/路由组合需自建或叠 moonback——W2 需确认 body 流式读取的惯用法。

### 3.2 http-server-mbt（静态文件服务器）

- 角色 [S]：「zero-dependency, high-performance static HTTP server」——`~/ai/moonbit/ecosystem/unmbt/http-server-mbt/README.md` L9；核心静态服务逻辑在 `~/ai/moonbit/ecosystem/unmbt/http-server-mbt/core/`（`core.mbt`、`routing.mbt`、`range.mbt`、`cache.mbt`、`mime.mbt`）。
- 后端 [S]：native 三平台内核零拷贝（README Platform Support Matrix：Windows `TransmitFile`+IOCP、Linux `sendfile`+`epoll`/io_uring、macOS `sendfile`+`kqueue`）；`moon.mod` `preferred_target = "native"`。实验性 Node WasmGC 宿主嵌入示例（examples/wasm-node，README L14-15）——是「WasmGC 构建产物嵌入 Node 宿主」，非独立 wasm 服务端。
- 活跃度：最近提交 2026-11-12（toolchain 0.10.20 升级）。
- 定位裁剪：它是**静态文件服务器 CLI**（对标 node http-server），不是通用 web 应用框架——无 handler 注册/中间件模型；对 W5 的价值在部署形态与基准参考，不在服务骨架复用。

开放问题（→W2/W5）：
1. 其 `core/` 包能否拆出复用（Range/缓存/压缩协商逻辑）还是仅 CLI 整体取用——W2 需读 `core/core.mbt` 的模块边界。
2. WasmGC Node 宿主示例的 socket 语义（宿主侧代理）是否可迁移为通用「wasm 服务端 + host I/O」范式——影响 wasm 后端切分线表述。

### 3.3 moonhttp（无 I/O 的 HTTP 协议格式库）

- 角色 [S]：「The HTTP family for MoonBit: the formats a request and a response are written in, with nothing about sockets in them」——`~/ai/moonbit/ecosystem/moonbitstack/moonhttp/README.md` L1-3。包清单（`src/`）：http1/http2/http3、ws（帧编解码）、sse、upgrade、hpack/qpack/huffman（头部压缩）、cookie/form/conditional/range/deflate/pmd/cache/client/header/method。
- API 形态 [S]（README 示例，均对应 `src/` 各包）：`@ws.Frame { fin, opcode: @ws.Opcode::Text, payload }.encode(mask=…)`、`@sse.events(str)`/`@sse.Event::new(...).encode()`、`@cookie.get("sid=s3cr3t; theme=dark", "theme")`、`@form.parse(bytes, content_type)`、`@conditional.Ask::read(...).evaluate(verb=…)`。
- 后端 [S]：grep 全仓 `moon.pkg` 无任何 `supported_targets` 限制 → 纯字节编解码、后端无关；无 socket 代码。
- 活跃度：2026-12-21 仍活跃（v0.17.0 准备中），是矩阵中最活跃的社区 HTTP 库。

开放问题（→W2/W5）：
1. moonhttp（格式层）+ core/async socket（I/O 层）+ http_router（路由层）能否拼出可用服务骨架——W2 需确认 `@http1` 的请求解析入口签名与流式边界。
2. HTTP/2、HTTP/3 包的完成度（qpack/hpack 是否全量）与是否依赖 wasm 不可用的能力。

### 3.4 http_router（路由）

- API 形态 [S]：`~/ai/moonbit/community/http_router/pkg.generated.mbti` — `pub fn Router::new() -> Self`、`Router::get/post/put/delete/patch/head/options(Self, String, async (@http.RequestHeader, &@io.BinaryReader, @http.ServerConnection, Array[Param]) -> Unit) -> Unit raise`、`Router::handle(Self, String, String, …)`、`Router::lookup(Self, String, String) -> ((handler)?, Array[Param], Bool) raise`、`Router::allowed_methods`（405 语义）、`Router::try_redirect`。
- 后端 [S]：`~/ai/moonbit/community/http_router/moon.pkg` `options(targets: { "http_router.mbt": [ "native" ], … })` → **仅 native**；import `moonbitlang/core/async`、`moonbitlang/core/async/http`、`moonbitlang/core/async/io`。
- 活跃度：2026-12-01「Migrate async I/O to MoonBit core」——刚完成向 core/async 的迁移。
- 注意：其 handler 类型绑定 `core/async/http` 的 `ServerConnection`，与 `~/ai/moonbit/official/async`（standalone）版不可直接混用（两仓类型同名不同源）。

开放问题（→W2/W5）：
1. native-only 声明是历史遗留还是硬约束（源码无 C stub 时或许只是保守声明）——W5 若要在 js/wasm 复用需实测 `moon check --target js`。
2. Param 提取语义（路径参数/通配符语法）与 MoonBack 内置路由（trie）的能力重叠度——二选一还是叠加需 W2 对比。

### 3.5 moonback + rabbita + warren（官方全栈组合）

- **moonback** [S]：官方 web 后端框架（`~/ai/moonbit/official/moonback/moonback/moon.mod`：`name = "moonbitlang/moonback"` 0.9.0，`description = "A web backend framework for MoonBit"`，`preferred_target = "native"`）。README L7-10：「routing, middleware, typed request and response helpers, WebSocket upgrades, graceful shutdown, and module-scoped dependency injection」。API 形态（`~/ai/moonbit/official/moonback/moonback/pkg.generated.mbti`）：`pub async fn listen(reuse_addr?, dual_stack?, host?, port? : UInt16) -> @http.Server`、`pub async fn App::App(Module, config? : Config) -> Self`、`App::serve(Self, &Listener, take_ownership?)`、`App::handle_request(Self, Request, Responder)`、`Middleware::chain/compose/apply`、`Context::with_middlewares`。中间件目录 `~/ai/moonbit/official/moonback/moonback/middlewares/`：`unstable_cors`、`unstable_logreq`、`unstable_requestid`、`unstable_static`。quick start（README L22-31）：`@moonback.App(ctx => { ctx.get("/", …) })` + `@moonback.listen(port=3000)` + `app.serve(server)`。0.8.2 起由 `hackwaly/moonback` 改名 `moonbitlang/moonback`（README L21-30）。
- **rabbita** [S]：前端声明式 UI 框架（`~/ai/moonbit/community/rabbita/README.md` L1-5：Elm/Bonsai 风格、typed messages/commands；L13-15：~15 KB min+gzip 含流式 VDOM diff）。模块 `~/ai/moonbit/community/rabbita/rabbita/moon.mod`（moonbit-community/rabbita 0.19.0）。
- **warren** [S]：dev/build CLI（`~/ai/moonbit/community/rabbita/warren/moon.mod`：moonbit-community/warren 0.5.0，`description = "Tool for discovering and developing Rabbita applications"`，`preferred_target = "native"`）。README L11-17：约定 `cmd/browser` 恒为 js、`cmd/server` 默认 wasm 或 `--server-target native`；支持 `.mbtx` 浏览器入口与 `--server-entry ""` 纯浏览器模式。
- 活跃度：moonback 2026-12-03（0.9.0）；rabbita/warren 2026-12-20。
- 组合实证：`~/ai/moonbit/community/fullstack-moonbit`（见 §3.10）。
- 后端注意 [S]：moonback 运行底座是 `moonbitlang/core/async`（`~/ai/moonbit/official/moonback/moonback/moon.pkg` import 块 + `options("allow-experimental-packages": …)`），故其真实后端可用面 = core/async 后端矩阵（native 全量、js 有限、wasm1 可、wasm-gc 未支持）；`preferred_target = "native"` 是当前验证重心。

开放问题（→W2/W5/W8）：
1. moonback 的会话/依赖注入模型细节（`Module::initialize`、`TypedKey` userdata）与 IoC「显式注册表编译期装配」范式的对齐度——W2 深读重点。
2. moonback 自带 trie 路由 vs http_router 的取舍；`ctx.get("/", …)` 的 handler 签名与中间件链的精确形态。
3. warren 的 SSR+hydration 契约（server wasm 与 browser js 的通信协议）——W8 示例改造成本评估。

### 3.6 proton（桌面框架）

- 角色 [S]：「MoonBit framework for building native desktop applications with a web frontend. It embeds Chromium through CEF」——`~/ai/moonbit/community/proton/README.md` L3-5；模板默认前端用 Rabbita、服务用 Warren（README L23-27 quick start）。
- 后端/平台 [S]：README L7「macOS Apple Silicon, Windows x64 and Linux x64」native 桌面；非 web 服务端框架。
- 活跃度：2026-12-16。
- 定位裁剪：对 W5 的价值仅在「同一 Rabbita 前端可复用到桌面壳」的分发选项（fullstack-moonbit 已实证，§3.10），服务骨架不经过 proton。

开放问题（→W8）：
1. proton 模板中「web 服务 + 桌面壳」双形态的资源组织（`templates/isomorphic`）对 fullstack_notes 的可参照度。

### 3.7 otelmoonback（可观测性）

- API 形态 [S]：`~/ai/moonbit/ecosystem/kkkiio/otelmoonback/pkg.generated.mbti` — `pub fn new_middleware(tracer~ : @trace.Tracer, meter~ : @metrics.Meter, scheme?, filter?, span_name?) -> @moonback.Middleware`、`pub fn get_span(@moonback.Request) -> @trace.Span?`、`set_route(@moonback.Request, String)`。依赖 `moonbit-community/opentelemetry/interface/{trace,context,common,propagation,metrics}`（`moon.pkg` import 块）。
- 角色 [S]：README L1-3「creates SERVER spans and extracts W3C trace context through the opentelemetry.mbt public API, and can record request duration」。
- 后端 [S]：`moon.pkg` `supported_targets = "native"`（明确单后端声明）。
- 活跃度：2026-12-07。

开放问题（→W5/W10）：
1. 其 `@moonback.Middleware` 挂接协议即 moonback 中间件范式的实例——W5 的横切面（logging/metrics）可直接复用该形态；需确认 metrics 导出器在长驻服务下的 flush 语义（README 示例为一次性 flush 后退出）。

### 3.8 postgres.mbt（PostgreSQL 驱动）

- API 角色 [S]：`~/ai/moonbit/community/postgres.mbt/moon.mod`（moonbit-community/postgres 0.1.4，`description = "A secure, easy-to-use PostgreSQL client library for MoonBit with an included connection pool."`）。README L8-11：`client`「sends all operations for a PostgreSQL session, in FIFO order」；`pgpool`「runs operations concurrently across separate sessions」；包结构 `~/ai/moonbit/community/postgres.mbt/{client,pgpool,protocol}/`。
- 后端 [S]（WasmGC 切分线的直接证据）：`~/ai/moonbit/community/postgres.mbt/README.md` L12-16：「The `client`, `pgpool`, and PostgreSQL integration-test packages support the `native` and classic `wasm` targets. WasmGC lacks the socket and TLS runtime required for live connections. The packages under `protocol` are backend-independent.」`moon.pkg` 声明：`client/moon.pkg` L22、`pgpool/moon.pkg` L10 均 `supported_targets = "native+wasm"`。
- TLS [S]：README L109-126 TLS 模式表（`verify-full` 默认），trust store 平台默认 / 显式 PEM（`moonbitlang/async/tls`）。
- 活跃度：2026-11-19。

开放问题（→W3/W7）：
1. 事务/流语义（README L18-20「Streams and transactions hold their `client.Client` session until they finish」+ `Pool::with_session`）的精确 API——W3 深读重点，W7 直接受约束。
2. `protocol` 包后端无关的边界（能否支撑 W4/W9 的纯 SQL 文本层单测不触网）。

### 3.9 sqlite3.mbt（嵌入式库）

- API 形态 [S]：`~/ai/moonbit/community/sqlite3.mbt/pkg.generated.mbti` — `pub fn Connection::open(String) -> Self raise SqliteError`、`Connection::prepare(Self, String) -> Statement`、`Statement::step(Self) -> Bool raise`、`Statement::bind[T : Bind]`、`Statement::column[T : Column]`、`Statement::finalize`。
- 后端 [S]：`~/ai/moonbit/community/sqlite3.mbt/moon.pkg` L20 `supported_targets = "native+wasm"`；README L5-6「The native backend vendors SQLite `3.49.1` directly in the repository; the Wasm backend uses moonrun's `moonbitlang/sqlite` host imports」——注意 wasm 路径依赖 moonrun 宿主导入（非浏览器可移植）。
- 附带 [S]：`~/ai/moonbit/community/sqlite3.mbt/async.mbt` 提供 async 版 step（`StepResult { Row | Done(changes~ : Int64?) }`），基于 `moonbitlang/async`。
- 活跃度：2026-11-12（0.2.5）。

开放问题（→W3）：
1. wasm 后端依赖 moonrun host imports 的可移植性（自建 wasm 运行时需自供 sqlite 导入）——影响 W5 后端矩阵中 sqlite 行的注记。
2. async.mbt 的异步包装是否已接入 core/async（当前 import 为 `moonbitlang/async` standalone，版本错位风险）。

### 3.10 fullstack-moonbit（全栈示例）

- 角色 [S]：`~/ai/moonbit/community/fullstack-moonbit/README.md` L3：「A full-stack todo example using Rabbita and Moonback, with SSR and hydration.」工作流：`moon install moonbit-community/warren` + `warren dev`（L10-19）；`warren build` / `warren build --server-target native` 产出 `dist/`（浏览器资产 + server wasm 或 native 可执行，L21-27）；另可经 Proton CLI 打桌面包（L31-37）。
- 依赖坐标 [S]：`~/ai/moonbit/community/fullstack-moonbit/moon.mod` import 块：`hackwaly/moonback@0.8.1`、`moonbitlang/async@0.21.0`、`moonbit-community/rabbita@0.15.4`、`moonbit-community/proton@0.1.17`、`moonbitlang/x@0.5.1`——注意是改名前的旧 moonback 与旧 async，相对 2026-12-24 生态（moonback 0.9.0 / async 0.22.11 / rabbita 0.19.0）已落后。
- 活跃度：2026-08-20（最旧的目标项目，仍可作 warren 产物矩阵的形态参考）。

开放问题（→W8）：
1. 依赖升级面：升级到 `moonbitlang/moonback@0.9.x` + core/async 后 SSR/hydration 契约是否保持——W8 改造的第一验证点。
2. warren `cmd/server` 默认 wasm 分发与「wasm-gc 无 socket」切分线的关系（此处 wasm 指 classic wasm1 + 宿主运行时）需在 W8 实证其运行载体。

## 4. 结论摘要

- **可用（native 主线）**：core/async（http/websocket/tls/socket/fs）+ http_router + moonback + postgres.mbt + sqlite3.mbt + otelmoonback 组成一条 native 全链路；moonhttp 作为后端无关格式层可叠加。
- **可用（classic wasm）**：postgres.mbt client/pgpool、sqlite3.mbt（moonrun 宿主）、warren `cmd/server` 默认 wasm 分发、core/async wasm1（README `[X] wasm1 backend`）。
- **不可用/受限**：wasm-gc——core/async README 待办未勾（`~/ai/moonbit/official/async/README.md` L72）、postgres.mbt README 明文缺 socket/TLS runtime（`~/ai/moonbit/community/postgres.mbt/README.md` L13-14）→ live 网络与 live 数据库连接的 wasm-gc 切分线成立；js 后端为「limited, browser-compatible」级（`~/ai/moonbit/official/async/README.md` L6），服务端场景（socket/fs）不可假设可用。
- **存疑**：http_router 的 native-only 声明是否硬约束；moonback 未声明 `supported_targets`、其真实后端面随 core/async；moonhttp HTTP/2、HTTP/3 完成度。均已列入各节开放问题，作为 W2/W3/W5 的深读输入。
