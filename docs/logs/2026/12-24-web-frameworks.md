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
