# 服务端模型深读（W2 / M1-WI2）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` W2（用户 2026-12-24 目标）
> Evidence: 本地语料 `~/ai/moonbit/`（只读；子根 `~/ai/moonbit/official/`、`~/ai/moonbit/community/`、`~/ai/moonbit/ecosystem/`）。文中路径均为相对语料根的真实路径，已逐一 grep/`sed` 验证；禁引 `_tmp/`、`target/`、`build/`。
> Status: ✅ 已交付（验收以 roadmap 勾选为准）
> 方法纪律：每个被引用的符号/签名均 grep 语料源码或 `pkg.generated.mbti` 取证并记录出处；后端可用性以 `moon.pkg`/`moon.mod`/README 声明为证，不凭记忆。本文在 W1 矩阵（[01-ecosystem-matrix.md](01-ecosystem-matrix.md)）基础上深读一层：实际签名、实际中间件链机制、实际 CLI 命令与产物。

## 1. async/http 服务端 handler 形态

### 1.1 两个版本的并存与 API 漂移（先读这一段）

语料中同源两版：standalone `~/ai/moonbit/official/async`（moonbitlang/async 0.22.11）与 stdlib 版 `~/ai/moonbit/official/core/async`。迁移差异以 `~/ai/moonbit/official/core/async/MIGRATION.md` 为准（L1-4 声明覆盖全部非 deprecated 破坏性变更；L27-32：`@io.Reader` trait 拆分为 `@io.BinaryReader`/`@io.BinaryReaderImpl`/`@io.TextReader` 三 trait，`@io.Writer` 同样拆分）。**服务端 handler 签名在两版间不一致**，这是选择路由层/框架时类型混用问题的根源（§2、§6.3）：

| | standalone async（0.22.11） | core/async（stdlib 版） |
| --- | --- | --- |
| `Server::run_forever` handler | `async (Request, &@io.Reader, ServerConnection) -> Unit`（`~/ai/moonbit/official/async/src/http/pkg.generated.mbti` L162） | `async (RequestHeader, ServerConnection) -> Unit`（`~/ai/moonbit/official/core/async/http/pkg.generated.mbti` L186） |
| 请求抽象 | `pub(all) struct Request { meth, path, headers }`（standalone mbti L119-124，标注 `#deprecated`） | `pub struct RequestHeader`（core mbti L147） |
| body 读取 | handler 第二参数 `&@io.Reader` 直读 | 经 `ServerConnection` 自身（它实现 `@io.BinaryReader`/`@io.BinaryWriter`，core mbti 「pub impl @io.BinaryReader for ServerConnection」；standalone 侧为 `ServerConnection::read/read_exactly/read_until/read_all`，`~/ai/moonbit/official/async/src/http/pkg.generated.mbti` L172-185） |

两版的 `Request`/`RequestHeader`、`ServerConnection` 同名不同源，互相不可赋值——`http_router` 绑定 core 版类型即无法跑在 standalone 版 `Server` 上（§2）。

### 1.2 最小服务需要什么（core/async 版代码形摘录）

写一个最小 native/wasm HTTP 服务只需三步 [S]：

1. 建服务：`pub async fn Server::Server(@socket.Addr, dual_stack? : Bool, reuse_addr? : Bool, headers? : Map[CaseInsensitiveString, String]) -> Self`（`~/ai/moonbit/official/core/async/http/pkg.generated.mbti` L182）。
2. 跑主循环：`pub async fn Server::run_forever(Self, async (RequestHeader, ServerConnection) -> Unit, allow_failure? : Bool, max_connections? : Int32) -> Unit`（同文件 L186）。
3. 在 handler 里：`send_response(Int32, ...)` 起响应头 → 把 `ServerConnection` 当 `@io.BinaryWriter` 写 body → `end_response()` 收尾（core 版方法面见同文件 L195-215 一带：`send_response`、`write(BytesView)`、`end_response`）。

响应协议惯例在源码 docstring 有明文：`~/ai/moonbit/official/async/src/http/server.mbt` L266-274（standalone 版同义）「1. initiate a response and send response header via `.send_response()` 2. send response body by using the `@http.ServerConnection` as `@io.Writer` 3. (optional) complete the response via `.end_response()`. If `.end_response()` is not called, it will be called automatically after `f` returns.」——即 handler 返回时自动补 `end_response`，正常路径无需手动收尾。

### 1.3 连接生命周期与错误处理（读 server.mbt 实现，非仅 mbti）

`run_forever` 的实现（`~/ai/moonbit/official/async/src/http/server.mbt` L299-323，core 版同构于 `~/ai/moonbit/official/core/async/http/server.mbt` L329-339）：

- 外层 `defer self.close()`：**取消或出错时服务自动关闭**，调用方无需手动 close（docstring L297-299 明文）。
- 每连接一个任务：`ServerConnection::new(conn, headers=...)` 后 `for ;;` 循环逐请求 `read_request()` → `f(request, conn, conn)`；循环内按 `sender.mode` 状态机决定 `end_response` / 跳出（Passthrough 模式跳出，`WaitingRequestBody` 直接 panic——即「读了一半请求体就返回」是编程错误）。
- `allow_failure`（默认 true）：handler 抛错不炸整个服务，但该连接被中止（docstring L276-279）。
- `max_connections`：并行连接上限，新客户端等前一个终止后才被处理（docstring L282-284）。
- 连接复用（keep-alive）内建：请求循环直到连接关闭或进入 passthrough；`enter_passthrough_mode()`（server.mbt L325-343）把连接降级为裸 TCP 隧道，供 CONNECT 代理与协议升级用。
- body 流式读取惯用法：请求体经 `ServerConnection` 的 reader 面（`read/read_exactly/read_until/read_some`）按需读；不想读时 `skip_request_body()`（core 版 `~/ai/moonbit/official/core/async/http/server.mbt` L141-144，实现为 `self.reader.skip_body()`）——这是 W1 §3.1 开放问题 3 的直接答案（§6.1）。

### 1.4 中间件抽象：无

两版 `http` 包的 `pkg.generated.mbti` 全文均无 Middleware/trait 抽象（`~/ai/moonbit/official/async/src/http/pkg.generated.mbti`、`~/ai/moonbit/official/core/async/http/pkg.generated.mbti` 逐行核对，仅有 Client/Server/Connection/Request/Response/Cookie 与顶层便捷函数）——handler 就是裸回调，横切面（日志/CORS/鉴权）要么自建包装函数，要么上 moonback（§3）。

### 1.5 后端面（§1 的裁决输入）

- core/async `http` 的 `moon.pkg` targets（`~/ai/moonbit/official/core/async/http/moon.pkg` L63-82）：**`server.mbt: ["native", "wasm"]`**、`parser.mbt`/`send.mbt`/`client_connection.mbt`: `["native","wasm"]`，而 `client.mbt`/`client.js.mbt`/`types.mbt` 覆盖 `["native","js","wasm"]`。结论 [S]：**HTTP 服务端只在 native + classic wasm 存在，js 后端没有服务端**（客户端才有 js 路径）。
- standalone 版同构（`~/ai/moonbit/official/async/src/http/moon.pkg` L35-53）且有明文：`~/ai/moonbit/official/async/src/http/unimplemented.mbt` L17-19「This package currently does not support JavaScript or wasm-gc backend」，以 `#cfg(not(any(target="native", target="wasm")))` 机制表达——即整包在 js/wasm-gc 下显式 unimplemented。wasm-gc 缺口与 W1 矩阵结论一致（README 待办未勾）。
- 对 W6 的直接影响：`examples/web/minimal_http/`（roadmap 点名 native+js 双后端验证）的 js 侧只能做**客户端**验证或另选宿主方案，js 服务端不可行 [S]。

## 2. http_router 与 async/http 的组合形态

### 2.1 绑定事实

`~/ai/moonbit/community/http_router/moon.pkg`：import 块为 `moonbitlang/core/async`、`moonbitlang/core/async/http`、`moonbitlang/core/async/io`——绑定 **core/async 版**。其 handler 类型（`~/ai/moonbit/community/http_router/pkg.generated.mbti`）：

```moonbit
pub type Handle = async (@http.RequestHeader, &@io.BinaryReader, @http.ServerConnection, Array[Param]) -> Unit
pub type HttpHandle = async (@http.RequestHeader, &@io.BinaryReader, @http.ServerConnection) -> Unit
```

其中 `@http.RequestHeader`/`@http.ServerConnection` 是 core/async/http 的类型。因此：

- **与 standalone `moonbitlang/async` 不可混用** [S]：standalone 版 `Server::run_forever` 回调给的是 `Request`（非 `RequestHeader`）与 standalone 版 `ServerConnection`，同名不同源（§1.1），`Router::serve_http(Self, @http.RequestHeader, &@io.BinaryReader, @http.ServerConnection)`（mbti `serve_http` 行）无法以 standalone 连接直接调用。W1 矩阵该论断成立，此处为类型级实证。
- **与 core/async 版组合方式**：`Router::serve_http` 的参数恰好可由 core 版 `run_forever` 回调的两个参数供给——`conn` 同时充当 `&@io.BinaryReader`（body）与 `@http.ServerConnection`（§1.3 的 reader/writer 复用）。即 `server.run_forever((header, conn) => router.serve_http(header, conn, conn))` 是该库期望的接入形（`serve_http`/`lookup` 签名为证，mbti）。
- `Router` 注册面：`get/post/put/delete/patch/head/options(Self, String, Handle)`、`handle(Self, String, String, Handle)`、`lookup(Self, String, String) -> (Handle?, Array[Param], Bool)`、`allowed_methods`（405 语义）、`try_redirect`（trailing-slash/fix-path 重定向）、以及 `not_found`/`method_not_allowed`/`global_options`/`panic_handler` 四个可注入槽（mbti Router 字段区）——错误处理面比 core/async 裸回调完整（404/405/panic 三类兜底均可自定义）。

### 2.2 native-only 声明是否保守（回签 §6.4 前置证据）

- 声明 [S]：`~/ai/moonbit/community/http_router/moon.pkg` `options(targets: { "http_router.mbt": [ "native" ], "http_router_test.mbt": [ "native" ] })`——单文件级 native 限定。
- 源码面：`~/ai/moonbit/community/http_router/http_router.mbt`（804 行）grep 无 `extern`/`foreign`——**无 C stub**，唯一对外依赖是 core/async 类型与 `@async.now()`（L14-16，防 unused-import 的占位调用）。
- 判定：js 后端是**上游硬约束**（core/async http 服务端无 js，§1.5），router 自身声明救不了；classic wasm 是**保守声明**——它绑定的全部类型在 core/async/http 里 wasm 目标存在（`server.mbt: ["native","wasm"]`），router 自身无 FFI，理论可 wasm 编译，但本执行受「语料只读、不建产物」纪律约束未实测（`moon check --target wasm` 会写语料目录）。结论：声明对 js 是正确约束、对 wasm 是未验证的保守收窄；是否放开留给 W5/W6 实测。

## 3. moonback 路由/中间件/会话模型

### 3.1 包事实

`~/ai/moonbit/official/moonback/moonback/moon.mod`：`moonbitlang/moonback` 0.9.0，`preferred_target = "native"`；`moon.pkg` import `moonbitlang/core/async{,/http,/websocket,/io,/os_error,/socket}` 且全部走 `allow-experimental-packages`（moon.pkg 原文），**无 `supported_targets`/`targets` 声明**——后端面完全由所依赖的 core/async 决定（§6.5 回签）。核心包文件清单：`app.mbt`(279 行)、`router.mbt`+`trie.mbt`、`middleware.mbt`、`context.mbt`、`module.mbt`+`dependency.mbt`+`typed_key.mbt`、`listener.mbt`、`connection_tracker.mbt`、`request.mbt`/`request_body.mbt`/`responder.mbt`、`middlewares/{unstable_cors,unstable_logreq,unstable_requestid,unstable_static}`。

### 3.2 App::serve 内部机制（读 app.mbt，非仅 README）

`App` 是薄壳：`pub struct App { priv inst : AppInst }`（`~/ai/moonbit/official/moonback/moonback/app.mbt` L13-16）；`AppInst` 持有 `config/router/middlewares/close_hook/dependencies(@immut/sorted_map.SortedMap[Int32, TypedBox])/shutdown_requested + @async.Cond`（L3-11）。`App::App(root, config?)` 即执行 root `Module` 的初始化闭包填充 `AppInst`（L50-54，docstring L44-48「This returns after the root module has finished loading」）。

`App::serve(Self, &Listener, take_ownership? : Bool)`（app.mbt L174-233）深读要点：

- 自定义 `Listener` trait：`async fn accept(Self) -> (@http.ServerConnection, @socket.Addr)` + `close`（`listener.mbt` L16-24），官方提供 `impl Listener for @http.Server`；`@moonback.listen(reuse_addr?, dual_stack?, host?, port? : UInt16) -> @http.Server`（`pkg.generated.mbti` L17）只是 Server 构造糖。**serve 不绑定 socket**，任何能产 `ServerConnection` 的源（测试 mock、unix socket 封装）都可注入。
- accept 循环按 `Config.max_connections` 分岔：有上限时用 `@async.Semaphore(limit)` 闸门（app.mbt L204-216），每连接 `group.spawn_bg(allow_failure=true, ...)`。
- 每连接 `serve_on_connection`（L118-155）：keep-alive 循环 `read_request` → 构造 `Request{ctx, meth, path, search, headers, params, body}`（`split_path_search` 拆 query）→ `group.spawn(handle_request)`，并 `tracked_conn.on_close(() => task.cancel())`——**客户端断开自动取消正在处理的 handler**；请求体读取经 `RequestBody::from_ready_stream(tracked_conn, group~)` 接入任务组。
- 优雅停机：serve 的 `errdefer` 在取消时先 `listener.close()`、置 `shutdown_requested`、广播条件变量，再给在途连接 `Config.stop_timeout` 秒宽限（`@async.with_timeout_opt((timeout*1000).to_int(), ...)` 包住 `active_connections` 等待循环，app.mbt L186-200）；配合 `cancel_on_shutdown()` 中间件（`middleware.mbt` L33-52）可在停机开始时主动取消长驻流/WebSocket handler。serve 后再 serve 会 panic（L176 guard）——重启需新建 App。

### 3.3 中间件链的精确形态

- 定义：`pub(all) struct Middleware((Handler) -> Handler)`（`pkg.generated.mbti` L85）——纯函数变换，无 trait 无对象；`Handler = async (Request, Responder) -> Unit`（`handler.mbt` L3-4，即 `ctx.get("/", …)` 的 handler 签名，回签 §6.6）。
- 组合语义（`middleware.mbt` L43-49）：`compose(self, other)` = `Middleware(next => (self.0)((other.0)(next)))`，docstring 明文「The current middleware runs before `other`」；`chain(ArrayView)` 按**声明序**递归 compose（`[first, ..rest] => first.compose(chain(rest))`）——先声明的在最外层、最先执行。
- 两个挂接层级：**App 级**（`ModuleContext::add_middleware`，每请求都过）与**handler 级**（`Context::with_middlewares(ArrayView[Middleware], Handler)`，`context.mbt` L60-71——实现仅一行 `Middleware::chain(middlewares)(handler)`，是 per-route 糖）。请求分发处（`app.mbt` L40-47 `dispatch_request`）：先 `router.route(meth, path)` 取 handler 并把路径参数合入 `Request`，再 `Middleware::chain(self.middlewares)(handler)(req, res)`——**全局中间件包在路由匹配之外**，404 请求同样经过中间件链（miss 时换 `default_handler` 404）。
- 官方中间件只有四个实验性目录（§3.1 清单）+ `cancel_on_shutdown`；常规横切面参考 `~/ai/moonbit/ecosystem/kkkiio/otelmoonback`（W1 矩阵 §3.7）。
- 静态资产：`~/ai/moonbit/official/moonback/moonback/middlewares/unstable_static/pkg.generated.mbti` L9 `pub fn from_assets(Map[String, Bytes], rewrite_trailing_slash_index?, history_fallback? : String?) -> @moonback.Middleware`——内存 Map 驱动（warren `--bundle` 嵌入产物正是喂给它，§4.3）。

### 3.4 路由模型：trie 与参数语义

`router.mbt` + `trie.mbt` 深读：

- `Trie[T]` 节点（`~/ai/moonbit/official/moonback/moonback/trie.mbt` L5-11）：静态子节点按「首 UTF-16 code unit 低位」分 128 桶 + `param_child`（`:id` 参数段）+ `catch_all_child`（`*rest` 通配段）。
- 每个 path 一条 `Route { get?, post?, other: Array[(RequestMethod, Handler)], fallback? }`（`router.mbt` L8-16）：GET/POST 走快速字段，其余方法线性查 `other`，均可配 per-path `fallback`；重复注册同方法抛 `RouterError::RouteConflict(path~)`（L18-21）。
- 未命中走 `App` 级 `default_handler`（404，`handler.mbt` L7-8）；无内建 405 自动语义（对比 http_router 的 `allowed_methods`，§6.7）。
- 路径参数提取结果放入 `Request.params : Map[StringView, StringView]`（`pkg.generated.mbti` Request struct L135-144），由 `dispatch_request` 合入（§3.2）。

### 3.5 会话/状态模型（Module + TypedKey 深读）

moonback 没有内建「登录会话」存储；它的状态模型分三层 [S]：

1. **App 级依赖注入（DI）**：`ModuleContext::provide(TypedKey[T], T)` / `require` / `resolve`（`pkg.generated.mbti` L103-105；实现 `dependency.mbt` L10-40——存入 `AppInst.dependencies: SortedMap[Int32, TypedBox]`，重复 provide 抛 `DependencyError`，require miss 抛 Missing）。`TypedKey[T]`（`typed_key.mbt` L5-30）用**进程级自增 Int32 作身份 + 显式 box/unbox 函数**包装进 `TypedBox` extenum——类型安全注册表，无运行期反射。这与 porting-difficulties 验证的「显式注册表编译期装配」IoC 范式同构（00-index.md §4）。
2. **Module 生命周期**：`pub(all) struct Module(async (ModuleContext) -> Unit)`，`Module::initialize` 是 `Extension` trait 的实现（`module.mbt` L60-66 + `pkg.generated.mbti` L91-93）——`ModuleContext::use_` 直接吃任何 `Extension`，自定义装配单元不必包成 Module。`ModuleContext` 可 `add_route`/`get/post`/`add_middleware`/`mount`（子 App 挂载，`MountErrorMode::Propagate|Isolate` 错误边界，`module.mbt` L38-46）/`on_close`（App 关闭时逆序执行 close_hook，`app.mbt` L27-37）/`provide`。模块即「应用结构声明」，不含启动逻辑。
3. **请求级 userdata**：`Context::get_userdata/set_userdata(TypedKey[T])`（`context.mbt` L48-58，同样 Int32→TypedBox 不可变 Map）——中间件往请求上下文塞每请求状态（如鉴权后的用户对象）的标准通道。

会话持久化需自建（配合 cookie 助手 `cookie.mbt` + W3 的 postgres/sqlite）。WebSocket 升级：`Responder::upgrade(Request) -> @websocket.Conn`（mbti L162），升级后 `Context.conn_info` 进入 `Upgraded(@websocket.Conn, @socket.Addr)` 态（`context.mbt` L14-18）且连接不再复用（app.mbt L152-153）。

### 3.6 错误处理与 responder 面

`AppInst::handle_request`（app.mbt L50-70）：dispatch 抛错时 `ClientDisconnected` 静默吞掉；连接已不可用则上抛；否则若响应未提交且未升级，发 500（源码含 `// TODO: log the error`——日志中间件尚缺位）。Responder 面（mbti L156-162）：`respond(status?, headers?) -> &WriteFlusher`（流式）、`send_text/send_json/send_html/send_void`（便捷）、`upgrade`。`RequestBody`（mbti L151-153）：`binary/json/text` 一次性读 + `reader(no_buffer?)` 流式读。

## 4. warren dev/build 工作流

### 4.1 CLI 命令面（读 main.mbt）

`~/ai/moonbit/community/rabbita/warren/moon.mod`：moonbit-community/warren 0.5.0，`preferred_target = "native"`。CLI（`~/ai/moonbit/community/rabbita/warren/main.mbt`）：子命令 `dev`（L101）、`build`（L135）、`new`（脚手架）分发于 L221/L241/L273，`about="Preview and build full-stack MoonBit applications."`（L185）。通用旗标：`-C/--directory` 选项目根；`--browser-entry`/`--server-entry` 覆盖约定（README L11-22：`cmd/browser` 恒为 js、`cmd/server` 默认 wasm；`--server-entry ""` 纯浏览器模式）；`.mbtx` 单文件浏览器入口（README L24-28）。

### 4.2 dev 模式（读 dev.mbt）

- 无 server entry：内置开发服务器（诊断 UI、live reload、`--direct`）。有 server entry：warren 只构建浏览器资产并**启动用户程序**，通过环境变量交接（`dev.mbt` L196-208 `dev_server_environment`）：`WARREN_MODE=DEV`、`WARREN_PORT`、`WARREN_CLIENT`（外部 reload 脚本 URL）、`WARREN_DIST`（静态目录绝对路径）——HTTP/静态服务完全留给用户程序。
- 用户侧消费方即 rabbita server 包 [S]：`~/ai/moonbit/community/rabbita/rabbita/server/server.mbt` L30-70 `Server::Server(api~, port~, assets? : Map[String, Bytes], ...)` 启动时读这四个 `WARREN_*` 环境变量，`WARREN_MODE=DEV` 用 `WARREN_DIST` + 注入 `warren_client` reload 脚本（L155-156 `inject_warren_client`），Prod 用嵌入 `assets` + `@static.from_assets`（L103-110）。**SSR+hydration 契约就是这套环境变量 + 注入脚本约定**，不绑定具体 HTTP 服务器库（warren README L44-49 明文）。
- fullstack dev 下构建失败策略（README L80-82）：浏览器构建失败在开发 UI 报告并保留上次成功产物；全栈模式失败则停服退出；native server 仅在产物变更或旧进程退出时重启（`dev.mbt` L29-40 `server_needs_restart` + artifact digest）。

### 4.3 build 模式与产物形态（读 README + bundle.mbt）

- `warren build`（默认 dist/，先清空 → 拷 `public/` → 写 `index.js` + 生成/更新 `index.html` → 拷 server 产物保留原名；wasm server 产物打印启动命令 `cd dist && moon run server.wasm`——README L84-95）。`--server-target native` 换 native 可执行。
- `warren build --bundle`：强制 native 单可执行（`bundle.mbt` L2-5 `validate_bundle` 显式拒绝 wasm）；把 `index.js`/`index.html`/`public/` 全部编码为 MoonBit 字节常量生成 `warren_assets.mbt`（`bundle.mbt` L65-68 `render_bundle_assets` → `fn warren_assets() -> Map[String, Bytes]`），产物从任意工作目录自持服务，零 warren/moon 依赖（README L98-118）。
- 分发矩阵 [S]：浏览器 js（恒）、server classic wasm（默认，宿主为 moonrun 类运行时）、server native（`--server-target native` / `--bundle`）。wasm-gc 不在产物矩阵（与 §1.5 切分线一致）。
- 消费实证：`~/ai/moonbit/community/fullstack-moonbit/README.md` L10-29（`warren dev` → 127.0.0.1:4300；`warren build` / `--server-target native` → dist）。

## 5. 三条路线对比（W5 裁决输入）

| 维度 | A. 裸 core/async http | B. core/async http + http_router | C. moonback |
| --- | --- | --- | --- |
| 抽象层级 | 传输层：Server/ServerConnection + 裸回调（§1.2） | 传输层 + 路由表（radix/trie、405、redirect、panic_handler，§2.1） | 应用框架：App/Module/Middleware/DI（§3） |
| handler 签名 | `(RequestHeader, ServerConnection)`（core 版） | `(@http.RequestHeader, &@io.BinaryReader, @http.ServerConnection, Array[Param])` | `(Request, Responder)`（`Handler`，类型安全、连接不外泄） |
| 中间件 | 无（§1.4） | 无（仅四个错误兜底槽） | 声明序 compose 链，App 级 + per-route 双层（§3.3） |
| 路由 | 无 | 高性能 trie + `Param` + `try_redirect` | trie `:id`/`*rest` + RouteConflict + per-path fallback + 子 App mount |
| 错误处理 | allow_failure/连接自动中止（§1.3） | 404/405/panic 可注入 | 统一 500 边界、ClientDisconnected 静默、优雅停机 stop_timeout |
| 会话/状态 | 无 | 无 | TypedKey DI（App 级）+ Context userdata（请求级）（§3.5） |
| WebSocket | `Conn::from_http_server`（standalone 版 mbti）/ passthrough 升级 | 无内建 | `Responder::upgrade` 一等公民 |
| 后端面 | native+wasm（js 无服务端，§1.5） | 同左 + router 自身 native 声明（wasm 未实测，§2.2） | 同左（随 core/async，§6.5） |
| 最小服务成本 | 3 步（§1.2），横切面自建 | + 路由注册，需自写 serve 接线一行 | 模块声明 + `listen()`/`serve()`，生态最全但 pre-1.0（README L9-11） |
| 适用场景（输入 W5） | 极小服务、代理/隧道类（passthrough）、需要完全控制连接生命周期 | 纯 API 路由、要多方法+405+路径参数且不想引入框架 | 常规 web 服务/全栈 SSR（warren 组合）、需要 DI/优雅停机/中间件 |
| 任意路线可叠加 | moonhttp 格式层（HTTP/1–3/ws/SSE 编解码，无 I/O，§6.2）——但生态无现成粘合层 | 同左 | 静态资产走 `unstable_static.from_assets`；横切面走 Middleware |

## 6. W1 开放问题逐条回签（按矩阵原文锚点）

### 6.1 矩阵 §3.1 开放问题 3（run_forever「裸回调」与 body 流式读取惯用法）

矩阵原文：「`Server::run_forever` 的 handler 签名是『无中间件抽象的裸回调』（`Request, &@io.Reader, ServerConnection`），中间件/路由组合需自建或叠 moonback——W2 需确认 body 流式读取的惯用法。」
回签 [S]：**已判定**。①「裸回调、无中间件」成立（§1.4 逐行核对两版 mbti）。②body 惯用法分版：standalone 版 handler 第二参数 `&@io.Reader` 直读；core 版经 `ServerConnection` 自身（实现 `@io.BinaryReader`），不读则 `skip_request_body()`（§1.3），读一半就返回是 panic 级编程错误（sender 状态机 `WaitingRequestBody => panic()`）。③注意矩阵所引签名是 standalone 版形态，core 版已简化为 `(RequestHeader, ServerConnection)`（§1.1）——回签时两版须分写，避免 W5/W6 引用错版本。

### 6.2 矩阵 §3.3 开放问题（moonhttp）

问题 1 原文：「moonhttp（格式层）+ core/async socket（I/O 层）+ http_router（路由层）能否拼出可用服务骨架——W2 需确认 `@http1` 的请求解析入口签名与流式边界。」
回签 [S]：**可拼，但无现成粘合层**。入口签名：`~/ai/moonbit/ecosystem/moonbitstack/moonhttp/src/http1/pkg.generated.mbti` L22 `pub fn request(BytesView, limits? : Limits) -> (Request, Int32) raise Refused`（返回值第二项为已消费字节数，body 边界由 `pub(all) enum Body { Empty | Sized(Int32) | Chunked | Closed }`（L47-52）声明）；整连接流式状态机为 `Conn::receive(BytesView)` / `Conn::next() -> Event` / `Conn::send(Event) -> Bytes`（L66-73，README L157「octets in and events out」）。即格式层是同步纯函数，接 I/O 需自写「socket 读写 → Conn::receive → Event 分发」循环；路由层接 http_router 需再把 Event 转成 `(@http.RequestHeader, &@io.BinaryReader, @http.ServerConnection)` 形——类型适配层语料内无现成实现（grep 全仓无 moonhttp+async/http 组合示例，`src/examples/` 为纯格式示例）。**判定：理论可行、工程成本在自写粘合层；对 W5 属「可行但非首选」证据。**

问题 2 原文：「HTTP/2、HTTP/3 包的完成度（qpack/hpack 是否全量）与是否依赖 wasm 不可用的能力。」
回签 [S]：**完成度较高且后端无关；HTTP/3 缺 I/O 底座**。README 包矩阵（`~/ai/moonbit/ecosystem/moonbitstack/moonhttp/README.md` L148-159）：`http2`「all ten frame types…with stream states, flow control, settings, push and field validation」（RFC 9113/8441）；`http3`「frames, their placement rules, settings, stream types and connection…WebSocket over HTTP/3 as the extended CONNECT RFC 9220 defines」（RFC 9114/9220）；`hpack`/`qpack`「both tables, both ends」。后端：grep 全仓 `moon.pkg` 无 `supported_targets` 限制（W1 结论维持，本次复核 http2/http3 两包 moon.pkg 同样无声明）——纯字节编解码不依赖 wasm 不可用能力。但 **HTTP/3 传输层需 QUIC，而 core/async socket 只有 TCP + `UdpClient`（`~/ai/moonbit/official/core/async/socket/pkg.generated.mbti` L98-103），无 QUIC 栈** → HTTP/3 目前是「格式可用、无 I/O 底座」的悬空层。**→ 移交 W5 登记：moonhttp HTTP/2 可作叠加层候选，HTTP/3 在 async 生态补齐 QUIC 前不进推荐矩阵。**（该移交已登记入 `docs/logs/2026/12-24-web-frameworks.md` W2 小节。）

### 6.3 矩阵 §3.4 注意项（与 standalone async 不可混用）

矩阵原文：「其 handler 类型绑定 `core/async/http` 的 `ServerConnection`，与 `~/ai/moonbit/official/async`（standalone）版不可直接混用（两仓类型同名不同源）。」
回签 [S]：**确认为硬约束**。moon.pkg import 块绑定 core/async（§2.1）；`Router::serve_http` 形参类型逐一来自 core/async/http；standalone 版 `run_forever` 回调供给的是 `Request` + standalone `ServerConnection`（§1.1 表），类型不匹配无法编译期通过。附加结论：混用问题在新代码里应直接以「统一 core/async」消解（官方推荐 core 版，W1 §3.1 已引 README L9-12）。

### 6.4 矩阵 §3.4 开放问题 1（native-only 是否保守）

矩阵原文：「native-only 声明是历史遗留还是硬约束（源码无 C stub 时或许只是保守声明）——W5 若要在 js/wasm 复用需实测 `moon check --target js`。」
回签：**拆两半判定**。js：上游硬约束——core/async http 服务端 targets 仅 native+wasm（§1.5），js 连 `ServerConnection` 类型都不存在，router 的 js 版本无意义（无需实测即可排除，静态类型证据）。wasm：保守声明——`http_router.mbt` 804 行无 `extern`/`foreign`（§2.2），所绑类型在 core/async/http 的 wasm targets 下存在；「实测 `moon check --target wasm`」本执行未做（语料只读纪律，构建会写语料目录）。**对 W5：js 路线关闭；wasm 路线列为 W6 的低成本实测项（一行 targets 放开 + 一次构建验证）。**

### 6.5 矩阵 §3.5 后端注意（moonback 未声明 supported_targets）

矩阵原文：「moonback 运行底座是 `moonbitlang/core/async`…故其真实后端可用面 = core/async 后端矩阵（native 全量、js 有限、wasm1 可、wasm-gc 未支持）；`preferred_target = "native"` 是当前验证重心。」
回签 [S]：**矩阵论断成立并可再收窄**。`~/ai/moonbit/official/moonback/moonback/moon.pkg` 全文无 targets 声明（本次逐行复核），其 HTTP 服务层最终落到 core/async/http 的 `server.mbt: ["native","wasm"]`——故 moonback 可用服务端后端实际为 **native + classic wasm 两档**（js 的「有限支持」仅体现在 core/async 客户端面，对服务端框架无意义；wasm-gc 维持不可用）。W5 后端矩阵的 moonback 行可直接写 native+wasm。

### 6.6 矩阵 §3.5 开放问题 2（handler 签名与中间件链精确形态）

矩阵原文：「moonback 自带 trie 路由 vs http_router 的取舍；`ctx.get("/", …)` 的 handler 签名与中间件链的精确形态。」
回签 [S]：**已判定**。签名：`pub type Handler = async (Request, Responder) -> Unit`（`handler.mbt` L3-4）。中间件链：`Middleware((Handler)->Handler)` newtype，`compose` 语义「current runs before other」、`chain` 声明序（§3.3），App 级链包在路由匹配外（404 也过链）。取舍：**二选一，不能叠加**——moonback 的 `Context.conn_info` 为 priv（`context.mbt` L13-18），handler 拿不到 `@http.ServerConnection`，http_router 的 `Handle` 类型无处落地；且能力重叠度高（路径参数双方都有，§3.4 vs §2.2），moonback 多出子 App mount/fallback/与 DI/中间件/优雅停机的整合。http_router 的独有点是 405 自动语义与 trailing-slash redirect（`allowed_methods`/`try_redirect`）——若 W5 推荐路线 C，405 需在 moonback 侧自建（小成本：Route miss 时反查 trie）。

### 6.7 矩阵 §3.5 开放问题 1（会话/DI 模型与 IoC 范式对齐度）

矩阵原文：「moonback 的会话/依赖注入模型细节（`Module::initialize`、`TypedKey` userdata）与 IoC『显式注册表编译期装配』范式的对齐度——W2 深读重点。」
回签 [S]：**对齐度高**。`Module::initialize` 即 `Extension` trait 方法（`pkg.generated.mbti` L92-93），模块是普通闭包值可组合复用（`module.mbt` L33-56 docstring）；DI 是 `TypedKey[T]`（自增 Int32 身份 + box/unbox）驱动的显式注册表（§3.5）——与 porting-difficulties `state_machine` 谓词注册表同一范式（无反射、编译期类型安全、运行期查表），差异仅在 moonback 用不可变 SortedMap + `DependencyError`（重复提供即错）。会话：无内建持久会话，请求级状态走 `Context::set_userdata`（§3.5 第 3 层）。

### 6.8 矩阵 §3.5 开放问题 3（warren SSR+hydration 契约）

矩阵原文：「warren 的 SSR+hydration 契约（server wasm 与 browser js 的通信协议）——W8 示例改造成本评估。」
回签 [S]：**契约已实证为环境变量 + 注入脚本约定**（§4.2）：`WARREN_MODE/WARREN_PORT/WARREN_CLIENT/WARREN_DIST`（`dev.mbt` L196-208）+ rabbita `Server::Server(api~, assets?)` 消费（`server.mbt` L39-70）+ Dev 注入 reload 脚本（L155-156）。非「server↔browser 私有协议」，而是「静态资产目录 + API 路由 + 注入 hydration 客户端脚本」的三方约定——W8 升级到 moonback 0.9.x 时该契约不变量在 warren/rabbita 侧而非 moonback 侧，改造成本主要在旧依赖坐标（W1 §3.10 已登记）。

### 6.9 矩阵 §3.1 开放问题 1 / §3.2 开放问题（→W2 标记的其余项，简签）

- §3.1 问题 1（js 后端边界）：**静态可判定**——服务端整包在 js 下显式 unimplemented（`~/ai/moonbit/official/async/src/http/unimplemented.mbt` L17-19 + moon.pkg targets 表），js 仅 HTTP 客户端（`client.js.mbt: ["js"]`）。W6 的「native+js 双后端验证」须改为 native 服务端 + js 客户端组合。
- §3.2 问题 1（http-server-mbt `core/` 可否拆出）：**可拆**——`~/ai/moonbit/ecosystem/unmbt/http-server-mbt/core/pkg.generated.mbti` 导出面为纯函数工具集（percent-decode、MIME、Range/ETag/Cache-Control 格式化、安全头、glob/base-url 匹配，L9-57 抽样核对），无 socket 依赖；服务循环不在此包。对 W5 的价值：静态文件语义（Range/缓存协商）可直接复用其纯函数。
- §3.2 问题 2（wasm-node 宿主范式）：维持 U 判定，非 W2 范围（部署形态，归 W5/W8）。

## 7. 对 W5 的裁决输入：每条路线「何时选它」

- **选 A（裸 core/async http）**：目标是代理/隧道/自定义协议升级（passthrough 一等支持，§1.3）、或服务面极小且不想引入框架依赖时。代价：中间件/路由/错误边界全自建。它也是 B/C 的公共底座——W5 的后端矩阵（native+wasm 服务端、js 仅客户端）三条路线通用。
- **选 B（+ http_router）**：纯 JSON/API 服务、要高性能 trie 路由 + 405 语义、又嫌 moonback pre-1.0（README L9-11「compatibility may change between minor releases」）。风险：native-only 声明（wasm 待 W6 实测，§6.4）、与 moonback 不可叠加（§6.6）、无 websocket/DI/优雅停机——都要自建。
- **选 C（moonback）**：常规 web 服务与全栈 SSR（warren/rabbita 契约直接对接，§4.2）、需要 DI/模块化装配/优雅停机/WebSocket 升级/中间件链时。它是唯一官方仓、唯一有 404/500 统一边界与停机宽限的选项；代价是 experimental async 依赖（`allow-experimental-packages`）与 405/日志横切面的小缺口（§3.6 TODO、§6.6）。
- **叠加项**：moonhttp 作格式层对三条路线理论可叠加（§6.2 问题 1），HTTP/2 包完整度可作为长连接/压测场景的候选；HTTP/3 在 QUIC 底座出现前不进矩阵（移交 W5 登记，§6.2 问题 2）。数据访问（W3）、GraphQL（W4）不在本文范围。
