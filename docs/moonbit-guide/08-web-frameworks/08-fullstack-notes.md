# 示例：fullstack 参考（SSR + hydration，warren 工作流变体）（W8 / M2-WI8）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` W8（W5 §7.3 裁决落地示例）
> Related: [05-recommended-architecture.md](05-recommended-architecture.md)（§5.1/§7.3 裁决）、[02-server-models.md](02-server-models.md)（§3/§4 moonback+warren 深读）、[07-pg-crud.md](07-pg-crud.md)（§8.1 dual-scheduler 移交）、`docs/plans/web-frameworks/2026-12-24-1500-w8-fullstack-notes-plan.md`
> Status: ✅ 已交付（验收以 roadmap 勾选为准）
> 方法纪律：示例代码为本文的一手事实；全部坐标以 `moon add` 实际解析版本（2026-12-24 mooncakes registry）为准并实测编译/运行通过；warren 产物为 `warren build`/`warren dev` 实测清单；后端矩阵为 per-target 实测结果，非推断。语料只读参照 `~/ai/moonbit/community/fullstack-moonbit`（旧坐标 todo 示例）。

## 1. 交付物与目录结构

```
examples/web/fullstack_notes/
├── notes/                          # 共享组件包（仅 rabbita，无 moonback/core/async）
│   ├── moon.pkg                    # supported_targets = "js+native+wasm"（SSR 与浏览器同源）
│   └── notes.mbt                   # Note 视图模型 + stub 种子 + notes_page 组件（SSR/hydration 同源）
├── server/                         # 服务端入口（pkgtype executable）
│   ├── moon.pkg                    # supported_targets = "native"（见 §4 bundle 互斥说明）
│   ├── moon.pkg.in                 # warren --bundle 模板（@WARREN_LINK_FLAGS@ 占位）
│   ├── main.mbt                    # rabbita/server Server 装配 + @bundle.open_self 资产桥
│   ├── api.mbt                     # TypedKey DI 装配点 + GET /api/notes + GET /api/di/notes-count
│   └── server_wbtest.mbt           # 4 个 async test（SSR HTML/JSON/TypedKey/404，回环驱动）
├── browser/                        # 浏览器入口（pkgtype executable）
│   ├── moon.pkg                    # supported_targets = "js"
│   └── main.mbt                    # @rabbita.new(@notes.notes_page).hydrate()
└── public/                         # warren 静态资产（index.html + styles.css）
```

根 `moon.mod` 本 WI 新增 import（`moon add` 全部变更；`moonbitlang/x` 为 path 解析需要）：

```moonbit
import {
  "moonbitlang/moonback@0.10.0",
  "moonbit-community/postgres@0.1.4",
  "moonbitlang/async@0.22.5",
  "moonbit-community/rabbita@0.20.0",
  "moonbitlang/x@0.5.10",
  "moonbit-community/bundle@0.1.0",
}
```

## 2. 坐标升级验证（W2 遗留回签）

语料 `~/ai/moonbit/community/fullstack-moonbit/moon.mod`（2026-08-20）import 块 vs 本示例 `moon add` 实际解析（2026-12-24 registry）：

| 坐标 | 语料 fullstack-moonbit | W1/W2 对照锚 | 本示例解析 | 升级结论 |
| --- | --- | --- | --- | --- |
| moonback | `hackwaly/moonback@0.8.1`（改名前旧坐标） | 0.9.0（`~/ai/moonbit/official/moonback`） | **`moonbitlang/moonback@0.10.0`** | ✅ 升级成立；handler 形已为 `(Request, Responder)`，本示例经 `@rabbita/server` 间接装配，不直写 handler |
| async | `moonbitlang/async@0.21.0` | 0.22.11（语料 standalone） | **`moonbitlang/async@0.22.5`**（承 W7 postgres 绑定口径） | ✅ 升级成立；本示例服务端仅用 core/async（moonback 内部），standalone async 因 §3 Decision 未接线 |
| rabbita | `moonbit-community/rabbita@0.15.4` | 0.19.0（W1 矩阵 `~/ai/moonbit/community/rabbita/rabbita/moon.mod`） | **`moonbit-community/rabbita@0.20.0`** | ✅ 升级成立；`Server::Server(assets?)` 形参从 0.19 的 `Map[String, Bytes]` 语义变为 **async path reader**（`async (String) -> Bytes?`，相对路径 `index.js`，None = 缺失）——语料 0.5.0 warren README 的 `warren_assets() -> Map` 直接传参形态**不可用** |
| warren | `moonbit-community/warren` 0.5.0（语料 clone `~/ai/moonbit/community/rabbita/warren/moon.mod`） | 同左 | **`moon install moonbit-community/warren` 解析 0.6.1**（`~/.moon/registry/cache/moonbit-community/warren/0.6.1.zip`） | ✅ 安装成功；0.5.0→0.6.1 有工作流断代（§4） |
| x | `moonbitlang/x@0.5.1` | 0.5.10（W1 矩阵） | **`moonbitlang/x@0.5.10`** | ✅；仅用于 `x/path`（后因 core/path 弃用警告改用 `moonbitlang/core/path`，x 保留为根 import） |
| proton | `moonbit-community/proton@0.1.17` | — | **未采** | 桌面打包（Proton CLI）非本 WI 范围，升级不适用 |

**升级验证总判**：旧坐标全组合升级后 fullstack 组合仍成立——SSR+hydration 契约不变量（WARREN_* 环境变量 + 注入 reload 脚本 + `/index.js` 引用，W2 §6.8）在 warren/rabbita 0.20.0/0.6.1 侧全部保持并经 live curl 断言（§4）。变化集中在两处 API 断代：rabbita 0.20.0 `assets` 参数形（Map→reader）与 warren 0.6.1 bundle 机制（`warren_assets.mbt`→`moon.pkg.in` + `moonbit-community/bundle`）。

## 3. Dual-scheduler Decision（全文）

> W7 §8.1 移交的裁决项：core/async（moonback）与 standalone async（postgres pgpool）能否在同一进程共存。本节为 Decision 落盘原文。

**结论：不可行（当前上游形态下显式否决）。本示例接内存 stub 数据源，不接 pgpool；W7 §9 pool-TypedKey provide 演示随否决一并 Deferred。**

**实测证据（2026-12-24，probe 双向嵌套均复现崩溃；probe 为临时包已删，原样输出如下）**：

1. **core/async 上下文内调 standalone 池**（moonback 风格 main：core/async `with_task_group` 服务 moonback + standalone `with_task_group` 驱动 `pool.ready()`）：

```
PanicError
    at @moonbitlang/core/option.Option::unwrap[@moonbitlang/core/async/internal/coroutine.Coroutine] (~/.moon/lib/core/builtin/option.mbt:40)
    at @moonbitlang/core/async/internal/coroutine.current_coroutine (~/.moon/lib/core/async/internal/coroutine/scheduler.mbt:35)
    at @moonbitlang/core/async.with_task_group (~/.moon/lib/core/async/task_group.mbt:248)
    ...
    at @moonbitlang/async.with_task_group[Unit].anon (~/.mooncakes/moonbitlang/async/src/task_group.mbt:244)
    at @moonbitlang/async/internal/event_loop.EventLoop::run_forever (.../event_loop.mbt:367)
    at @moonbitlang/async.run_async_main (.../integration.mbt:22)
    at moonbit_main
```

（退出码 134 = SIGABRT；与 W7 §8.1 现象同源。注意崩溃点在 core/async `with_task_group` 入口——**core/async 侧连任务组都建不起来**。）

2. **standalone 上下文内跑 moonback**（standalone `with_task_group` 驱动 main + `@moonback.listen` + `app.serve`）：

```
PanicError
    at @moonbitlang/core/async/internal/event_loop.IoHandle::from_fd.inner (~/.moon/lib/core/async/internal/event_loop/io.mbt:110)
    at @moonbitlang/core/async/socket.TcpServer::TcpServer.inner (~/.moon/lib/core/async/socket/tcp.mbt:109)
    at @moonbitlang/core/async/http.Server::Server.inner (~/.moon/lib/core/async/http/server.mbt:269)
    at @moonbitlang/moonback.listen.inner (.mooncakes/moonbitlang/moonback/util.mbt:44)
    ...
    at @moonbitlang/async.run_async_main (.../integration.mbt:22)
```

（standalone 驱动的 main 里连 `@moonback.listen` 的 socket 注册都崩——moonback 完全无法在 standalone 事件循环下启动。）

**根因（源码级，2026-12-24 逐文件 diff 实证）**：两套 async 各持**独立的调度器实例与事件循环**——

- core/async：`~/ai/moonbit/official/core/async/internal/coroutine/scheduler.mbt` L33 `pub let scheduler : Scheduler = { coro_id: 0, curr_coro: None, run_later: Deque([]), all_coros: Set([]) }`——**包级全局值自初始化**，配 core 自己的 event_loop；
- standalone async：`~/ai/moonbit/official/async/src/internal/coroutine/scheduler.mbt` L42-47 `let scheduler = from_core_scheduler(@runtime_internal.get_current_scheduler())`——从 **runtime 全局指针**取调度器（源码自注「runtime sharing mechanism is a big temporary hack」），配 standalone 自己的 event_loop（`internal/event_loop/event_loop.mbt`）；
- `async fn main` 的引导由**被链接的那一方**的 `run_async_main` 承担（`~/ai/moonbit/official/async/src/integration.mbt` L22，包级 import 即链接；core 版同构）。一个进程只有一条 `moonbit_main` → 一个 `run_async_main` → 一条事件循环；非主导方的 `current_coroutine()` 读到的是自己调度器全局的 `curr_coro: None`，首个跨库 async 原语（`with_task_group` / socket 注册 / `pool.ready()` 的 `Completion::wait`）即 `Option::unwrap` None → PanicError → SIGABRT。

即 W7 §8.1 的观察不是「嵌套方式不对」而是**结构性互斥**：两个方向（core 驱动下调 standalone、standalone 驱动下跑 core）在首个跨调度器 I/O 原语处对称崩溃。

**对 W5 架构结论的影响（已登记日志）**：W5 §6「整栈 native/classic wasm」的数据访问列对 moonback+postgres 同进程组合**不成立**——「HTTP 骨架 moonback（core/async）+ 数据访问 postgres.mbt（standalone async）」在当前上游不可同进程装配；W5 推荐栈在需要 db 的场景下，数据访问层要么等 postgres.mbt 迁移 core/async，要么走进程外隔离。W7 §9 pool-TypedKey provide 的**机制面**（TypedKey provide/require 本身）已在本示例 §2 装配点以 stub store 等形落地，pool 实例接入重开条件如下。

**重开条件（满足其一即重开 pool-TypedKey 装配）**：

1. postgres.mbt / pgpool 迁移到 core/async 调度器（上游单调度器化）；
2. 上游提供官方的跨调度器桥（如 external_loop_integration 形态的正式 API 覆盖此场景）；
3. MoonBit 提供可用的 OS 线程隔离 + 显式通道移交原语，且 postgres/pgpool 官方认可该宿主形态（经独立线程跑 standalone 调度器、主线程 core/async，结果经 channel 往返——本 WI 未实测，MoonBit 线程面未在语料中取证到官方支持，属 [U] 项）。

## 4. warren 工作流实测（命令 + 产物清单）

warren 经 `moon install moonbit-community/warren` 安装（解析 **0.6.1**；`~/.moon/bin/warren`）。全部命令在 `examples/web/fullstack_notes/` 下执行：

| 命令 | 结果 | 实测要点 |
| --- | --- | --- |
| `moon install moonbit-community/warren` | ✅ `Success: Installed warren to ~/.moon/bin/warren`（0.6.1） | 无降级需要 |
| `warren dev --browser-entry browser --server-entry server --server-target native` | ✅ | 浏览器 js 构建（evol minify）+ 启动 native server（`WARREN_PORT=4300`）；live curl `GET /` 断言 SSR HTML 含三条 notes 项 + `id="notes-list"` 挂载锚 + **WARREN_CLIENT 注入脚本** `<script src="http://127.0.0.1:<hub-port>/__warren/client.js" defer></script>`——W2 §4.2 环境变量契约 live 验证成立 |
| `warren build --browser-entry browser --server-entry server`（server wasm 默认） | ✅（**本 WI 内完成于 bundle 依赖接入前**） | `dist/` 产物：`index.html`（warren 生成/更新，含 `/index.js` 引用）、`index.js`（浏览器 bundle，~157KB）、`server.wasm`（~645KB）；启动命令 `cd dist && moon run server.wasm` 实测：SSR `/` + `/api/notes` 均 200 |
| `warren build --browser-entry browser --server-entry server --server-target native` | ✅ | `dist/`：`index.html` + `index.js` + `server.exe`；从 `dist/` 运行实测 SSR/api 200（bundle 依赖下非 bundled 二进制 `@bundle.open_self()` 返回 None，回退磁盘 `dist` 静态资产） |
| `warren build --browser-entry browser --server-entry server --bundle` | ✅（需 `server/moon.pkg.in`，§4.1） | `dist/` 仅 `server.exe` 单执行体；**从任意工作目录运行**（`/tmp` 下实测）SSR `/` 200、`/index.js` 200（160986 B 内嵌资产）、`/styles.css` 200（public 内嵌）、`/api/notes` 200——零 warren/moon 依赖自持服务 |
| `warren build --browser-entry browser --server-entry server`（bundle 依赖接入后重试 wasm） | ❌ 原文：`Failure: build.mbt:187:5-187:22@moonbit-community/warren FAILED: Error: Package 'entropy-cloud/nop-moonbit/examples/web/fullstack_notes/server' does not support target backend 'wasm'. Supported backends: [native]` | bundle/wasm 分发互斥，见 §4.1 |

### 4.1 warren 0.5.0 → 0.6.1 工作流断代（升级面核心发现）

语料 warren 0.5.0 README 的 bundle 流程是「server 包加 `warren_assets.mbt` 空桩（`fn warren_assets() -> Map[String, Bytes]`），build 时 warren 临时替换为生成实现」。**0.6.1 已不走此路**，实测断代点：

1. `--bundle` 硬性要求 server 入口包提供 **`moon.pkg.in` 模板**（缺省报错原文：`Failure: bundle.mbt:38:5-40:6@moonbit-community/warren FAILED: macOS --bundle requires .../server/moon.pkg.in. See Warren's server migration instructions.`）——模板内 `options(link: { "native": { "cc-link-flags": @WARREN_LINK_FLAGS@ } })` 是资产链接进可执行体的通道；`warren new <name> --template server` 脚手架即此形（本示例 `server/moon.pkg.in` 按其形手写）。
2. 资产消费 API 从 warren_assets Map 桩改为 **`moonbit-community/bundle@0.1.0`**：server main 里 `@bundle.open_self() -> Bundle?`（非 bundled 二进制/Dev 模式为 None），`Bundle::read(String) -> Bytes?` 读内嵌文件；本示例经 rabbita `Server(assets=reader)` 桥接（`main.mbt` warren bundle integration 块）。
3. `warren_assets.mbt` 在 0.6.1 下不再需要（bundle 构建全程未触碰该文件；本示例最终形态已删除），语料 README 的迁移指引对 0.6.1 已过时。
4. `bundle` 包 `supported_targets = "native"`（含 `self.c` native stub、Mach-O 自读取）——**bundle 分发（native 单执行体）与 server wasm 分发在包声明层互斥**：接入 bundle 即把 server 入口钉死 native（本示例 `server/moon.pkg` `supported_targets = "native"`）。wasm 分发行（`server.wasm`）的产物结构与 moonrun 运行在本 WI 内（接入 bundle 前）已实测成立（§4 表），接入后的 in-tree wasm 构建被上游声明阻塞，见 §7 residual。

## 5. SSR + hydration 装配结构与测试口径

- **同源组件**：`notes/notes_page()` 是唯一视图源——server 侧经 `@rabbita/server` 的 `page_service` 在 `GET /` 做 SSR（`@rabbita.new(component).render(url, head)`，同步渲染 stub 数据，响应即含 notes 项），browser 侧 `@rabbita.new(@notes.notes_page).hydrate()` 对同一棵树做 hydration。SSR 响应实测形（节选）：

```html
<!DOCTYPE html><html lang="en"><head><title>Fullstack Notes (W8)</title>
<link href="/styles.css" rel="stylesheet"><script src="/index.js" type="module"></script>
<script id="__rabbita_transcript" type="application/json">{}</script></head>
<body><h1 id="page-title">Notes</h1><ul id="notes-list">
<li id="note-1">Set up moonback skeleton</li>
<li id="note-2">SSR the notes list with rabbita</li>
<li id="note-3">Hydrate from the browser entry</li></ul></body></html>
```

  rabbita 0.20.0 的 hydration 契约除 DOM 匹配外还含 `__rabbita_transcript` JSON 标记（SSR/客户端状态移交面），dev 模式追加 WARREN_CLIENT reload 脚本——`/index.js` + `/styles.css` + transcript 标记即「hydration 挂载点 + 客户端产物引用」的落地面。
- **TypedKey DI 装配点**（W7 §9 移交的机制面落地）：`server/api.mbt` 定义 `notes_store_key : @moonback.TypedKey[NotesStore]`（extenum 扩展 `@moonback.TypedBox += NotesStoreDependency(...)` 的官方 box/unbox 形，moonback `examples/dependency_injection` 先例），module 闭包内 `ctx.provide(...)` + `ctx.require(...)` 完成解析，`/api/di/notes-count` 路由是解析结果的观测面（`{"key":"fullstack_notes.store","resolved":true,"count":3}`）。pool 实例接入被 §3 Decision 否决，机制面等形可平移。
- **测试**（`server_wbtest.mbt`，4 个 async test 全绿）：经真实 `@rabbita/server` 回环驱动（W6 `app_wbtest` 先例）。口径注记：rabbita `Server` 不暴露内部 App/监听器，`port=0` 的 OS 分配端口无法从包外获知，且被取消的 `run_forever` 存在端口重绑竞态——故每个测试用独立固定高位端口（43107–43110）+ `get_when_ready` 启动重试（listener 在 `run_forever` 内创建，spawn 后立发请求会竞速 bind）。断言面：SSR HTML 含 notes 项与挂载锚 + 客户端脚本引用；`/api/notes` JSON 形状（`notes` 数组 + `count`）；TypedKey 解析路由；未知 API 路径 404。

## 6. 后端矩阵（per-target 实测，2026-12-24）

| 目标 | 结果 | 实测原文/要点 |
| --- | --- | --- |
| native | ✅ 全绿 | `moon check --deny-warn`（示例目录）exit 0；`moon test --target native -p entropy-cloud/nop-moonbit/examples/web/fullstack_notes/server` → `Total tests: 4, passed: 4, failed: 0.`；`moon run --target native server` live smoke：SSR `/`（notes 项 + 挂载锚 + `/index.js`）与 `/api/notes`、`/api/di/notes-count` 均 200。bundle native 单执行体另经 warren `--bundle` 实测（§4） |
| classic wasm（moonrun 宿主） | ⚠️ 分发行本 WI 内实测成立，接入 bundle 后 in-tree 构建被上游声明阻塞 | 接入 `moonbit-community/bundle`（native-only）前：`warren build`（server wasm 默认）产出 `dist/server.wasm`，`cd dist && moon run server.wasm` 实测 SSR/api 200；接入后 `warren build` wasm 报 `does not support target backend 'wasm'. Supported backends: [native]`（原文见 §4 表）。与 W5 §6「moonback 服务端 wasm 可用、bundle 为 native-only」两条上游事实的组合结果一致 |
| js | ❌ 服务端 / ✅ 浏览器入口 | 服务端承 W2 §1.5（core/async http 无 js，moonback 随之）；**browser 入口 js 构建实测 ✅**——warren dev/build 均以 `--target js` 构建本示例 `browser/` 包成功（rabbita 0.20.0 js 面）。js 残留为「浏览器客户端可构建、无服务端」 |
| wasm-gc | ❌ | 承 W3 §4/W2 §6.5 切分线：core/async http server 仅 `["native","wasm"]`，wasm-gc 不在编译面；本示例未另测（矩阵行保持 W5 §6 原判） |

## 7. Residual

- **hydration 浏览器端行为无自动化**（计划 Test Strategy 既定 residual，交 W11 评估）：js 入口可构建（warren dev/build 实测）但 `App::hydrate()` 的浏览器闭环（DOM diff 接管、`__rabbita_transcript` 消费）超出本仓库 e2e 基建，未自动化。
- **bundle 与 wasm 分发互斥**（§4.1 第 4 条）：若需同时保留两条分发路径，需将 bundle 集成拆到独立 server 入口包（server-wasm 版不带 `moon.pkg.in`/bundle 依赖）——本示例以 bundle（native 单执行体）为主分发形态，wasm 产物结构以本 WI 实测清单为准；重开条件 = 示例需要 wasm 分发回归时拆包。
- **pgpool 接线**：随 §3 Decision 否决，stub store 顶替；重开条件见 §3。
- **proton 桌面打包**：语料 fullstack-moonbit 的 Proton 链路未验证（Non-Goal）。
- moonback `Context` priv 类型导致的固定端口测试口径（§5）：与 W6 的 `port=0` 口径不一致的根因是 rabbita Server 封装面，非框架缺陷；若 rabbita 后续暴露 `local_addr` 可回收临时端口形。
- warren dev 的 `WARREN_DIST`/`WARREN_CLIENT` 仅做了注入面 live 断言；hub 端口生命周期/断线重连等 dev UI 细节未深测（warren 0.6.1 无对应文档，语料 README 为 0.5.0 形）。
