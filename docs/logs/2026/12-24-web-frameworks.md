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
