# Async 与并发

> 何时读我：写异步 I/O、并发任务、取消/清理逻辑，或把 Java 线程池 / TS Promise 代码映射到 MoonBit 时。
> 证据：`~/ai/moonbit/official/moonbit-docs/next/language/async-experimental.md`、`~/ai/moonbit/official/moonbit-agent-guide/moonbit-agent-guide/SKILL.md`、本仓库 `examples/concurrency`（`moon test --target all` 通过）。`[V]` 实测、`[S]` 官方文档。

## 1. 核心模型

- MoonBit 的异步是**结构化并发**：任务在 task group 里生，group 结束时所有任务都已终止。
- **没有 `await` 关键字**：调用 async 函数直接写（G17）。
- `async fn` 默认可 raise；不要加 `raise`，只在必须不抛错时加 `noraise`。
- 取消（cancellation）是编译器的独立信号，**不是** `suberror`；`catch` 抓不到它。
- 后端差异：async 测试在 wasm-gc 上被标 unsupported（其它后端可跑）`[V]`。

## 2. 最小例子

```moonbit
// moon.pkg
import {
  "moonbitlang/core/async" @asy,
} for "test"

options("allow-experimental-packages": true)
```

```moonbit
///|
async test "sleep is called without await" {
  @asy.sleep(1)
  assert_true(true)
}
```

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
