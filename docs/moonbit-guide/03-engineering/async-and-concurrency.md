# Async 与并发

> 何时读我：写异步 I/O、并发任务、取消/清理逻辑，或把 Java 线程池 / TS Promise 代码映射到 MoonBit 时。
> 证据：`~/ai/moonbit/official/moonbit-docs/next/language/async-experimental.md`、`~/ai/moonbit/official/moonbit-agent-guide/moonbit-agent-guide/SKILL.md`、本仓库 `examples/concurrency`（`moon test --target all` 通过）。`[V]` 实测、`[S]` 官方文档。

## 1. 核心模型

- MoonBit 的异步是**结构化并发**：任务在 task group 里生，group 结束时所有任务都已终止。
- **没有 `await` 关键字**：调用 async 函数直接写（G17）。
- `async fn` 默认可 raise；不要加 `raise`，只在必须不抛错时加 `noraise`。
- 取消（cancellation）是编译器的独立信号，**不是** `suberror`；`catch` 抓不到它。
- 后端差异：async 测试在 wasm-gc 上被标 unsupported（其它后端可跑）`[V]`。
- **运行时是单线程协作式**（`moonbitlang/core/async` README）`[S]`：没有用户态 OS 线程；没有挂起点的代码是原子的；长计算或阻塞 I/O 会卡住整个程序；取消只发生在挂起点；运行时内部可能用 OS 线程完成 I/O。`Mutex`/`Semaphore`/`CondVar` 是**任务间**同步原语，不是线程锁。
- 官方支持矩阵：native 与 wasm 完整支持；JS 为浏览器兼容的有限集合（HTTP 走 fetch）；**wasm-gc 不支持**。

## 1.1 系统能力在哪里（与 Rust std 对照）

MoonBit 的系统能力不在 core 顶层，而是集中在 `moonbitlang/core/async`（需要逐包 import）：

| 能力 | MoonBit | Rust std 对照 |
| --- | --- | --- |
| 文件/目录 I/O | `async/fs`（另有 `moonbitlang/x/fs`） | `std::fs` |
| TCP/UDP socket | `async/socket`（另有 `tonyfettes/socket.mbt` 等） | `std::net` |
| 进程 | `async/process`、`async/shell` | `std::process` |
| 标准输入输出 | `async/stdio` | `std::io` |
| HTTP/HTTPS 客户端与服务端 | `async/http`（含 CONNECT 代理） | 无（需 crate） |
| WebSocket | `async/websocket` | 无（需 crate） |
| TLS | `async/tls`（OpenSSL/Schannel） | 无（需 crate） |
| 信号 | `async/signal` | `std::os` 部分 |
| 任意 fd 接入事件循环 | `async/raw_fd`（仅 native） | `std::os::fd` |
| 环境变量/参数 | `core/env`、`core/argparse` | `std::env` |
| 路径 | `core/path` | `std::path` |
| URL | `core/net/url` | 无（需 crate） |
| 时间/日期 | `moonbitlang/x/time`（core 无时间包） | `std::time` |
| 线程 | **无用户态线程 API**；async 内部有线程池 | `std::thread` |
| 同步原语 | async 的 `Mutex`/`Semaphore`/`CondVar`（任务间） | `std::sync`（线程间） |
| 内存/指针/FFI | `extern "C"`、`moonbit.h`、`Bytes`/`FixedArray` | `std::ffi`、`std::ptr` |
| WASI | `wasip1` 包（wasm 后端的文件/环境等） | wasm32-wasi target |

一句话：**底层能力并不缺，只是分布不同**——I/O 在 `async`，平台差异靠后端与 FFI，线程不是用户可见的并发单位。

## 2. 最小例子

```moonbit
// moon.pkg
import {
  "moonbitlang/core/async" @asy,
} for "test"
```

```moonbit
///|
async test "sleep is called without await" {
  @asy.sleep(1)
  assert_true(true)
}
```

注：当前工具链（moon 0.1.20261207）如上直接导入 `moonbitlang/core/async` 并写 `async test` 即可通过，**无需** `options("allow-experimental-packages": true)` `[V]`；该选项仅在依赖声明的实验包被拒时才需要。
可执行程序里用 `fn main`，内部：

```moonbit
///|
fn main {
  @asy.with_task_group(group => {
    group.spawn_bg(() => {
      @asy.sleep(50)
      println("A")
    })
    group.spawn_bg(() => {
      @asy.sleep(20)
      println("B")
    })
  })
}
```

- 闭包写法：`() => { ... }` 最惯用（async 性由上下文推断）；`async fn() { ... }` 等价；`fn() { ... }` 在异步上下文里会触发 `deprecated_syntax` 警告；`async () => ...` 是解析错误 `[S]`。
- 入口需要 `pkgtype(kind: "executable")`，并导入 `moonbitlang/core/async` 及相关子包（`@fs`、`@process`、`@stdio`…各自单独 import）。

## 3. `with_task_group` 的契约

`[S]` 官方语义：

1. `with_task_group` 返回时，group 内每个 task 都已终止。
2. 任一 task 失败（且未 `allow_failure=true`）→ 整个 group 失败：其它 task 被取消，错误向外传播。
3. 取消不是普通失败，不会触发同伴取消。

资源清理仍然由 task 自己负责。

## 4. 取消与清理

| 需求 | 做法 |
| --- | --- |
| 总是清理 | `defer { ... }` |
| 出错或取消时清理 | `errdefer { ... }` |
| 清理必须完成、不能被取消打断 | `@async.protect_from_cancel`（`nocancel` 区域） |
| 显式处理取消 | `@async.handle_cancellation` |
| 等待一组任务 | `with_task_group` 作用域结束 |

注意：`noraise` 不等于不可取消（`@asy.sleep` 就是 `noraise` 但可被取消）。`TaskGroup::add_defer` 需要 `nocancel` 回调。

## 5. Java / TS 对照

| Java / TS | MoonBit |
| --- | --- |
| `new Thread(...)` / `ExecutorService` | `with_task_group` + `spawn`/`spawn_bg` |
| `CompletableFuture.allOf` | 在同一个 group 里 spawn，作用域结束即汇合 |
| `async/await`（TS） | `async fn` + 直接调用（无 `await`） |
| `Promise.allSettled` | `allow_failure=true`（按官方语义按需使用） |
| `Thread.sleep` | `@asy.sleep(ms)` |
| `try/finally` | `defer` / `errdefer` |
| `Future.cancel` | 取消信号 + `protect_from_cancel` / `handle_cancellation` |
| `synchronized` | 没有直接对应物；共享状态要显式设计（不要假设单线程） |
| `ThreadLocal` | 无直接对应物；显式上下文参数 |

## 6. 测试

- 异步测试用 `async test "..." { ... }`，不是普通 `test`。
- 异步测试默认并行执行：避免共享端口、文件、环境变量、全局可变状态。
- 每个测试自己隔离资源（临时目录、随机端口）。
- 需要 native 专属 API 时加 `--target native`，否则默认后端即可。
- CI 里跑 `moon test --target all` 时，wasm-gc 的 async 测试会是 unsupported（exit 仍为 0），不要把它当失败或当已执行。

## 7. AI 常见错误

| 不要 | 要 |
| --- | --- |
| `await f()` | 直接 `f()`（G17） |
| `async () => ...` / `fn() async` | `() => ...` 或 `async fn() { ... }` |
| 给 async 函数加 `raise` | 不加；需要不抛时用 `noraise` |
| 用 `catch` 清理取消 | `defer` / `errdefer` |
| 在 `noraise` 里假设不可取消 | 需要时用 `protect_from_cancel` |
| 共享可变全局状态 | 每测试隔离资源 |
| 只跑默认后端 | `moon test --target all` 并看 unsupported 计数 |

## 8. 决策清单

- 有并发任务吗？→ `with_task_group`。
- 需要等待子任务吗？→ `spawn`（前台）/ `spawn_bg`（后台）。
- 有清理吗？→ `defer`（总是）/ `errdefer`（错误或取消）。
- 取消要保护吗？→ `protect_from_cancel`。
- 要跨后端吗？→ 先在目标后端跑，再 `--target all`。
- 是测试吗？→ `async test` + 资源隔离。

## 9. 同步 trait vs async 宿主 I/O：异步桥函数承载 `[V]`

移植 Java 同步 SPI 到 MoonBit 时常见错配：被移植面定义了**同步**注入 trait（如 nop-query `QueryRunner`），而底层宿主能力是 async I/O（如 nop-postgres 客户端）。WI12 实测结论：

- **不要为 async 宿主强行改同步 trait**，也不要把 async 调用塞进同步 trait impl（阻塞/不可行）；同步 trait 面保持离线可测（stub runner 注入），**live 路径用异步桥函数承载**——桥函数（如 `examples/nop-service/src/pg/` 的 live 桥）在 async 上下文里串接 `trait 合成的 SQL 描述 → async 客户端调用`，同步 trait 仅用于离线测试与纯逻辑面。
- 离线/live 测试分拆照 `09-nop-porting-practices.md` §7：live 桥测试进 `supported_targets = "native+wasm"` 的包并环境门控，同步 trait 矩阵四后端全跑。
- 登记：该形是显式降级（README 保真/降级表逐行），不是隐藏偏离。
