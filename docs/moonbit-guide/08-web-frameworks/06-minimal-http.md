# 示例：最小 HTTP 服务（W6 / M2-WI6）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` W6（W5 裁决落地示例）
> Related: [05-recommended-architecture.md](05-recommended-architecture.md)（§2/§6/§7 裁决）、[02-server-models.md](02-server-models.md)（moonback 深读）、`docs/plans/web-frameworks/2026-12-24-1300-w6-minimal-http-plan.md`
> Status: ✅ 已交付（验收以 roadmap 勾选为准）
> 方法纪律：示例代码为本文的一手事实；moonback API 形态以 `moon add` 实际解析版本（`moonbitlang/moonback@0.10.0`，2026-12-24 mooncakes registry）为准并实测编译/运行通过；后端矩阵全部为 `moon test`/`moon check` per-target 实测结果，非推断。

## 1. 交付物与目录结构

```
examples/web/minimal_http/          # 本 WI 主交付：moonback 最小 HTTP 服务
├── moon.pkg                        # pkgtype executable；import moonback + core/async；@http 仅 wbtest
├── main.mbt                        # async main：build_app + listen(port=3000) + serve；优雅停机注释
├── app.mbt                         # 路由 payload 纯函数 + logging/JSON-404 中间件 + build_app
└── app_wbtest.mbt                  # handler 层测试（5 个 async test，回环端口驱动；W11 一致性检查修正——W6 文/日志原记 6，实测 `moon test -p` 计数为 5，以包代码为准）

examples/web/http_router_wasm_probe/  # W2 §6.4 移交的 http_router wasm 实测探针（见 §5）
├── moon.pkg                        # import core/async{,/http,/io}；无 targets 限制（放开上游 native-only 声明）
├── http_router.mbt                 # 语料 meguruli/http_router 源码逐字 vendored（804 行未改）
└── probe_wbtest.mbt                # 构建 + trie lookup 探针测试
```

根 `moon.mod` 新增 import 块（`moon add moonbitlang/moonback` 的全部变更，无 moon.lock 产出）：

```moonbit
import {
  "moonbitlang/moonback@0.10.0",
}
```

**依赖坐标漂移登记**：语料（`~/ai/moonbit/official/moonback/moonback/moon.mod`）为 0.9.0；mooncakes registry 2026-12-24 实际解析 **0.10.0**（moon 0.1.20261207 `moon add`）。示例按解析版本适配（本文全部 API 已在 0.10.0 下 `moon check --deny-warn` + 测试 + live 运行实测）。

## 2. 依赖写法与运行命令

- 依赖声明：仓库根 module-less 形态（先例 `examples/prototypes/value_and_errors/moon.pkg`），`moon add` 写根 `moon.mod` import 块；包内经 `moon.pkg` import 块以别名 `@moonback` 引用。
- moonback 依赖 `moonbitlang/core/async`（experimental），其自身 `moon.pkg` 已带 `allow-experimental-packages`；本包**直接 import** `moonbitlang/core/async`（`@async.now()` 计时）与 `moonbitlang/core/async/io`（NullWriter trait impl），未直接 import `core/async/http` 运行时代码（client 仅 wbtest 用，放 `for "wbtest"` 块避免 unused_package 告警）。
- 运行（native，主验收后端，已实测）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
cd examples/web/minimal_http
moon run --target native .        # 监听 http://127.0.0.1:3000
```

live smoke 实测（2026-12-24）：`curl /hello` → `{"message":"Hello, MoonBack!","path":"/hello"}`；`curl -X POST -d 'hi there' /echo` → `hi there`；`curl /nope` → `{"error":"not found","path":"/nope"}`；stderr 同步输出 `[logreq] GET /hello (0ms)` 等三行。

- 包级验证（本仓库口径，承袭 W5 Current Baseline / 07-porting-difficulties/index.md §5）：

```bash
cd examples/web/minimal_http && moon check --deny-warn   # exit 0 实测
cd examples/web/minimal_http && moon test --target native # 支持后端全绿
```

**发现登记**：`moon test` 从包目录运行时按 module 级全量执行（含 `examples/basics`、`src/lib` 等其他包，2026-12-24 实测 total 117）——后端矩阵因此按 per-target 单独实测落盘，而非依赖 `--target all` 聚合输出。

## 3. 路由表与实现要点

| 方法/路径 | 行为 | 实现 |
| --- | --- | --- |
| GET /hello | JSON `{"message","path"}` | `ctx.get` + `Responder::send_json(hello_payload())`；payload 为纯函数，可脱离端口直测 |
| GET /users/:id | JSON `{"id":"<param>"}` | moonback 内建 trie `:id` 参数演示（W5 §7.1 落地）；`req.params["id"]` |
| POST /echo | 原样回显 body | `req.body.text()` → `Responder::send_text`；测试含空 body 边界 |
| 其余任意 | 404 JSON `{"error":"not found","path":"<path>"}` | **中间件兜底**（见下） |

- **405 语义缺口**：W5 §2.2 代价 1 的 moonback 无内建 405，本示例未实现（非 W6 目标；W2 §6.6 给出的 trie 反查方向留给后续示例按需落地）。
- **404 JSON 兜底经中间件**：moonback route miss 走 `@moonback.default_handler`（`send_void(status=404)`，`app.mbt:52`）。`json_404_middleware` 利用 `Responder` 是 `pub(all)` newtype（`async (Int32, Headers) -> &WriteFlusher`）这一点**包装 Responder**：拦截 status==404 的首 commitments，改发 JSON payload（配 `NullWriter` 实现 `@io.BinaryWriter + @moonback.Flusher/WriteFlusher` 作返回占位），其余状态原样转发 `(res.0)(status, headers)`。
- **logging 中间件**（W5 §2.2 代价 2 的自建 logreq 落地）：`Middleware(next => { (req, res) => { … next(req, res); eprintln("[logreq] <meth> <path> (<ms>ms)") } })`，`@async.now()` 计时，stderr 输出；挂在链首故 404 兜底路径同样被记录（smoke 实测含 `GET /nope`）。
- **中间件声明序**：`add_middleware` 先声明者在外层（`Middleware::chain` 按声明序 apply，W2 §3.3）；`app_wbtest.mbt` 以双 tag 中间件断言 before/after 全序。
- **优雅停机承接**（`main.mbt` 注释）：shutdown 请求后 in-flight handler 有 `Config.stop_timeout` 秒宽限（默认 30，`@moonback.Config::Config(stop_timeout=…)` 可调）；长驻流/WS handler 应套 `@moonback.cancel_on_shutdown().apply(…)`（README「Cancellation and graceful shutdown」节）。示例无 OS 信号处理，以进程/任务取消停机。
- **MoonBit 语法要点**（实测踩坑，供后续示例复用）：async 匿名 lambda 不写 `async` 关键字（`Middleware(next => { (req, res) => { … } })` 外层块返回 handler）；async 调用不加 `await`（`req.body.text()`）；raising 函数调用方函数签名需带 `raise`（`pub async fn build_app() -> @moonback.App raise`，测试内直接调用即可传播）；`StringView` 出 JSON 用 `"\{sv}"` 插值而非已废弃的 `to_string()`。

## 4. 后端矩阵（per-target 实测，2026-12-24）

实测命令与结果（`cd examples/web/minimal_http`）：

| 后端 | `moon check --target <t>` | `moon test --target <t>` | 结果 |
| --- | --- | --- | --- |
| native | — | Total 117, passed 115, failed 0（2 unsupported 为仓库既有 `examples/basics` panic 示例用例；本包 **5** 测试全过——§1 修正口径；整仓 Total 为 2026-12-24 快照，现行计数以验证台账为准） | ✅ 主开发/验收后端 |
| classic wasm | exit 0 | Total 116, passed 116, failed 0 | ✅ 可部署备选（W5 §6 判定实测成立） |
| wasm-gc | — | 编译失败 | ❌ 与 W5 §6 预判一致 |
| js | — | 编译失败 | ❌ 与 W2 §6.9/§1.5 预判一致（js 无 HTTP 服务端） |

wasm-gc / js 失败报错原文（同为 moonback 包内首错，`.mooncakes/moonbitlang/moonback/app.mbt`，上游代码未落本仓库，路径为构建缓存落位）：

```text
Error: [4032]
 113 │   conn : @http.ServerConnection,
     │          ─────────┬─────────
     │                    ╰──────────── The type @http.ServerConnection is undefined.
Error: [4032]
 114 │   peer_addr : @socket.Addr,
     │               ──────┬─────
     │                     ╰──────── The type @socket.Addr is undefined.
```

（后续为同根因的级联 `4014/4021/4032` 错误：js/wasm-gc 下 core/async http 服务端与 socket 类型不存在，承袭 02-server-models.md §1.5 的 targets 实证。）roadmap W6 原文「native+js 双后端验证」因此按 W5 §2.1/§6/§7.1 与 W2 §6.9 修正落地为「native + classic wasm 服务端实测全绿；js 无服务端，如实登记」。

## 5. http_router wasm 实测结论（W2 §6.4 / W5 §6.1 移交项）

- **计划偏移**：原设想「minimal_http 内 probe 文件 + `moon add meguruli/http_router`」不可行——该模块**未发布 mooncakes**（`moon add` 报 `Module 'meguruli/http_router' not found in registry`；registry API `GET /api/v0/modules/meguruli/http_router` → `{"detail":"Module not found"}`，2026-12-24 实测）。语料仓只读不可改，故探针落 **sibling 包** `examples/web/http_router_wasm_probe/`：源码逐字 vendored（`~/ai/moonbit/community/http_router/http_router.mbt`，804 行零改动），仅在探针包 `moon.pkg` 里按 W2 §6.4 原话「一行 targets 放开」**省略**上游的 `options(targets: { "http_router.mbt": ["native"] })` 限制。探针超出本 WI owner 路径，已在 `docs/logs/2026/12-24-web-frameworks.md` W6 小节显式登记。
- **结论：wasm 可构建 ✅**。`cd examples/web/http_router_wasm_probe && moon check --deny-warn`（native）exit 0；`moon check --target wasm` exit 0；探针测试（`Router::new` + `get("/p/:id")` + `lookup("GET","/p/42")` 断言 param 解析 + miss 分支）在 native 与 wasm 双后端通过（wasm 全量 Total 116 passed 0 failed）。W2 §6.4「native-only 是保守收窄」判定实测成立，W5 §6.1 未验证项销账；不改变 W5 主裁决（路由仍用 moonback 内建 trie，http_router 与 moonback 不可叠加，W2 §6.6）。
- 顺带边界：探针包 wasm-gc / js 同样编译失败（`The type @http.ServerConnection is undefined`，根因同 §4——其 `Handle` 类型绑定 core/async http 服务端类型），与矩阵其余行一致。

## 6. 与 W5 裁决的对应

| W5 裁决 | 本示例落地 |
| --- | --- |
| §1/§2.1 HTTP 骨架 = moonback | `App(ctx => {…})` + `@moonback.listen` + `app.serve(server)`（README quick start 形） |
| §1/§2.1 路由 = moonback 内建 trie | `:id` 参数路由 `/users/:id` 实测；404 兜底经中间件（§3） |
| §2.2 代价 1（无 405） | 未实现，登记为后续示例可选项（§3） |
| §2.2 代价 2（日志缺口自建） | 自建薄 logreq 中间件（§3），补 W2 §3.6「500 无日志」的同型缺口 |
| §5.1 请求级状态走 `set_userdata` | 本示例未演示 userdata（最小面不含鉴权/trace 场景，W7/W8 承接） |
| §6 后端矩阵 native+wasm | §4 实测全绿；wasm-gc/js 如实登记 ❌ |
| §7.1 验证形态 | roadmap 原文「native+js」按 W5 §2.1/§7.1 修正为 native+wasm 服务端实测（§4 矩阵） |

## 7. 口径漂移登记

roadmap W6 原文「async/http + http_router」「native+js 后端验证」按 W5 §2.1/§6/§7.1 与 W2 §6.9 证据修正落地：骨架 **moonback 0.10.0**（registry 解析；语料 0.9.0，见 §1 漂移登记）、路由随骨架内建 trie（http_router 不叠加，仅按 W2 §6.4 移交完成 wasm 构建实测，§5）、后端验证 **native + classic wasm**（js 无服务端）；测试形态「不依赖真实端口监听」落地为「回环临时端口（`listen(port=0)`，OS 分配、进程内 client 驱动）」——moonback `Context` 为 priv 类型，外部无法构造 `Request`，语料先例（`unstable_logreq` wbtest、`otelmoonback` 测试）即此形。

## 8. Residual

- 无真实端口 e2e（`listen(port=3000)` 形态仅 live smoke 手测一次）；W11 收口评估是否补。
- 405 自动语义未实现（W5 §2.2 代价 1，§3 登记）。
- `moon test --target all` 聚合命令在本模块因 wasm-gc/js 失败而非全绿——这是 moonback 后端面的如实结果，非测试缺陷；CI/验收以 §4 per-target 矩阵为准。
