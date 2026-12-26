# 并发、异步与事务：线程池/锁 → 结构化并发 + host 事务适配

> 源项目：nop · 影响面：平台层全模块（nop-dao 事务族 / nop-api-core FutureHelper·Context / nop-commons 线程池·锁 / nop-core 任务队列·watch 服务 / nop-biz action 事务装饰） · 证据：`/Users/abc/app/nop-entropy`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M2-WI9 · 对应盘点：[00-inventory.md](00-inventory.md) D4（严重度=高）、N3（ThreadLocal 上下文） · 语言构造依据：[../../03-engineering/async-and-concurrency.md](../../03-engineering/async-and-concurrency.md)（下称「async guide」）

## 1. 问题

nop 平台的并发模型是「线程 + `CompletionStage`/`CompletableFuture` + `ThreadLocal`」三件套。事务管理器按 `txnGroup` 把事务注册进线程上下文（`ITransactionManager.registerTransaction`，接口注释明写「将事务对象注册到线程上下文中」），支持挂起/恢复（`suspendTransaction`/`resumeTransaction`）；`TransactionTemplateImpl` 提供同步 `runInTransaction` 与异步 `runInTransactionAsync` 两条入口，rollback 判定统一收敛在 `NopException.shouldRollback`；action 层由 `BizActionInvoker` 在入口统一包装 `TransactionPropagation.REQUIRED` 事务。线程侧，`ExecutorHelper` 直接构造 `ThreadPoolExecutor`，`GlobalExecutors.globalWorker()/globalTimer()` 是全局线程池单例，`NioFileWatchService` 用单线程 executor 轮询 watch key；共享状态靠 `synchronized`（nop-kernel/nop-persistence/nop-service-framework 三个语料树内 374 处）与并发容器（`ConcurrentHashMap` 182 处）保护；上下文（`IContext`、租户、数据源路由提示）靠 `ThreadLocal` 隐式传播（`BaseContextProvider.java` 第 15 行、`ResourceTenantManager.java` 第 70 行、`DynamicDataSource.java` 第 23 行）。此外还有一条注解式通道：`@Transactional`（`TransactionPropagation` 六值传播）经 AOP 装饰落地（`TransactionalMethodInterceptor.java` 第 34/43 行 转调 `runInTransaction(Async)`，`TransactionActionDecoratorCollector.java` 第 30-60 行 为 biz action 生成 `TransactionActionDecorator`）——**注解只是声明式外壳，语义完全由编程式模板承载**。

MoonBit 的并发/异步语义与线程模型根本不同（见 async guide）：异步是编译器管辖的结构化并发（task group 内生、作用域结束即汇合），没有 `await` 关键字、没有线程局部存储、没有 `synchronized`，取消是独立信号而非错误值。因此「谁持有事务」这个线程绑定语义没有直接对应物，需要回答四个子问题——(a) 线程池/executor 的能力（并发执行、定时、单线程串行队列）在无原生线程的 MoonBit 各后端上落在哪；(b) `CompletionStage` 回调链/`FutureHelper` 桥接如何映射为 async/结构化并发；(c) `synchronized`/并发容器/`ThreadLocal` 三类共享状态与上下文传播如何重构；(d) 编程式事务边界（六值传播 + `shouldRollback` rollback 判定 + `suspendTransaction` 挂起/恢复）如何在无线程环境下保语义等价。

## 2. 约束与不变量

移植后必须保持以下行为不变量（编号供 §6 验收引用）：

1. **INV-T1 事务原子性可判定**：每个 `withTx` 作用域恰好落在 commit 或 rollback 之一上；`commit` 失败必须触发补偿 rollback（Java 侧 `TransactionTemplateImpl.java` 第 255-272 行 的 commit-失败补-rollback 分支），rollback 自身失败不得覆盖原始业务异常（Java 侧以 `addSuppressed` 附加）。
2. **INV-T2 rollback 判定规则一致**：rollback 与否由「异常是否带 `notRollback` 标记」决定（`NopException.java` 第 110 行：`NopException` 按 `isNotRollback()` 判定、其它异常一律回滚；同步路径另有「任务已执行完（executed）则无条件走 rollback/补偿」的分支）。MoonBit 侧判定必须收敛为一个纯函数，规则逐条等价。
3. **INV-T3 传播行为六值等价**：`REQUIRED`/`SUPPORTS`/`MANDATORY`/`REQUIRES_NEW`/`NOT_SUPPORTED`/`NEVER` 的「新建/挂接/挂起/报错」判定逐格等价于 `TransactionTemplateImpl.openTransaction`（`TransactionTemplateImpl.java` 第 279-324 行）的 switch 分支，包括 `MANDATORY` 无事务抛 `ERR_TXN_NOT_IN_TRANSACTION`、`NEVER` 有事务抛 `ERR_TXN_NOT_ALLOW_TRANSACTION`。
4. **INV-T4 挂起/恢复对称**：`REQUIRES_NEW`/`NOT_SUPPORTED` 对既有事务的 `suspendTransaction` 与作用域收尾的 `resumeTransaction` 必须配对（含 `runWithoutTransaction` 的挂起-执行-恢复窗口，`TransactionTemplateImpl.java` 第 228-240 行）；同一时刻一个 `txnGroup` 至多一个活跃事务的注册表语义不变。
5. **INV-C1 上下文传播不丢**：`ThreadLocal` 携带的上下文（`IContext`、租户、`ReadWriteHint` 数据源路由提示）在作用域内可取、作用域结束即失效，async 切换（Java 侧 `completeAsyncOnContext`，`ContextProvider.java` 第 252-255 行）后不丢失；MoonBit 侧等价物是显式上下文参数/作用域对象。
6. **INV-C2 结构化并发汇合语义**：spawn 的任务在作用域结束时全部终止；任一任务失败（未 `allow_failure`）→ 同伴被取消、错误向外传播——编排结果与 Java `FutureHelper.java` 第 419 行 的 `allOf`/`anyOf` 语义在「全部完成/任一失败」两个维度等价。
7. **INV-C3 取消不吞清理**：被取消路径上的资源释放（连接归还、事务收尾）必须执行且不被取消信号打断——对应 `TaskGroup::add_defer` 要求 `nocancel` 回调、`protect_from_cancel` 的 nocancel 区域。
8. **INV-C4 锁语义降级可声明**：`synchronized` 保护的临界区在单任务作用域内退化为顺序执行（无竞态）；确需跨任务互斥时使用 host/async 原语（如 `moonbitlang/core/async` 的 `Mutex`）且获取点显式可见，不允许隐式重入假设。
9. **INV-B1 后端能力差异显式化**：同一方案在 wasm/wasm-gc/js/native 上的并发能力差异（wasm-gc async 测试 unsupported 等）必须显式登记，不以「默认后端通过」冒充全后端等价。

MoonBit 侧硬约束：并发构造以 async guide 记载的 `with_task_group`/`spawn`/`spawn_bg`/`allow_failure`/`defer`/`errdefer`/`protect_from_cancel`/`handle_cancellation`/`@asy.sleep`/`async test` 为准；**没有 `await`**（直接调用）、**没有 `ThreadLocal`**（guide §5 对照表）、**没有 `synchronized` 对应物**（共享状态要显式设计）；`try ... catch` 未来不再捕获取消信号，异步清理禁止靠 catch-all。`moonbitlang/core/async` 另提供 `Mutex`/`Lazy`/`Timer`/`with_timeout`（`pkg.generated.mbti` 实测可查），属 guide 对照表之外的补充原语，本 WI 已在 scratch 中核验 `protect_from_cancel` 可用。

## 3. 候选方案（含否决理由）

以下对比只用 async guide 与 `moonbitlang/core/async` API 记载的构造。

### 候选 A：全同步单线程化（去掉全部异步，逻辑照搬到单线程顺序执行）

思路：所有 `CompletionStage` 编排拍平为同步顺序代码，事务模板只保留同步 `with_tx`，由宿主（如 wasm 宿主 JS 侧）负责并发。

- 优点：模型最简单，无并发推理负担；事务/锁语义最易保真（单任务内无竞态）。
- 缺点（否决理由）：**吞吐不可接受**——Java 侧线程池并发点（`ExecutorHelper.java` 第 100 行 的可扩缩池、`DefaultTaskExecutionQueue.java` 第 142 行 的全局 worker、`NioFileWatchService.java` 第 59-60 行 的轮询线程）在 IO 密集场景（ORM 批量读写、watch 轮询、消息驱动）全部退化为串行；且 `runInTransactionAsync` 的调用面（`TransactionalMethodInterceptor` async 分支）本就是为不阻塞调用线程设计的，拍平后调用方语义改变。**否决：性能红线，且对异步入口是破坏性 API 变更。** [S]

### 候选 B：host async 直译（每个 Java 并发点一一映射到宿主语言原语）

思路：js 后端直译 `Promise`/`setTimeout`，wasm 后端由宿主注入 executor 抽象，`FutureHelper` 各工具函数逐个翻译成宿主等价物；事务模板照抄 Java 分支结构。

- 优点：语义迁移路径最短，Java 侧结构可逐行对照。
- 缺点（否决理由）：**每后端一套实现、语义分叉**——`FutureHelper` 599 行工具面（promise 缓存单例、`blockOnFutureTask` 类阻塞桥接、`allOf`/`anyOf` 编排，`FutureHelper.java` 第 42-48、419 行）逐函数翻译成本高且无编译期保障；线程上下文语义（事务注册表挂在线程上）在宿主事件循环下没有「线程」可挂，直译会得到「事务状态悬空」的隐式全局可变量——恰好是 guide §7 警告的「共享可变全局状态」反模式。**否决：维护成本 × 后端数的乘积不可控，且丢掉 MoonBit 结构化并发的取消/汇合保障。** [S]

### 候选 C：结构化并发 + 显式上下文/显式取消（推荐，见 §4）

思路：任务编排统一落 `with_task_group`（`CompletableFuture.allOf` → 同 group spawn 汇合，`Future.cancel` → 取消信号 + `protect_from_cancel`/`handle_cancellation`）；事务与上下文从「线程绑定 ThreadLocal」改为「显式作用域对象」——`TxScope`（注册表 + 当前事务）与 `Ctx`（租户/trace/路由提示）作为参数显式穿过事务模板与 action 入口；事务模板 `withTx` 以 `try/catch` + 显式 rollback 判定函数镜像 Java 分支；确需跨任务互斥/定时的点（如 watch 轮询、锁管理器）落在边界处的 host 原语（`@asy.Mutex`、`@asy.Timer`）并显式声明后端可用性。

- 优点：汇合/取消语义由编译器与运行时保障（INV-C2/C3 免费获得）；上下文显式化消灭「跨线程 close 残留」一类 Java 侧注释明写的隐患（`BaseContextProvider.java` 第 27 行）；事务判定逻辑可整体单元测试（§5 已验证）。
- 缺点：`ThreadLocal` 隐式传播改显式参数是**侵入式签名变更**（所有中间层都要带 `ctx~`）；`synchronized` 临界区需要逐个判定「真并发还是防御性写法」，无法机械翻译。
- 结论：**推荐**，理由见 §4。 [V]（scratch 实测，见 §5）

### 候选 D：每后端分支实现（wasm-gc 单线程事件循环 / js Promise / native 真线程三套运行时）

思路：承认后端并发能力差异，为三个后端分别实现调度与事务承载，向上提供统一 trait。

- 优点：每后端都能发挥最优能力（native 真并发、js 原生事件循环）。
- 缺点（否决理由）：统一 trait 之下的三套语义对齐（取消传播、锁公平性、定时精度）没有编译期检查，`--target all` 全绿也无法证明行为等价（INV-B1 只能靠差分测试兜底，成本极高）；M2 阶段语料没有对单后端硬依赖的场景（无线程亲和 API 使用点证据），先付三分成本没有对应收益。**否决：先以候选 C 单模型 + 显式后端差异登记（INV-B1）推进，native 真并发需求出现时再在此 trait 下落分支，属 §7 升级路径而非当下方案。** [S]

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐候选 C**：结构化并发任务编排 + 显式事务/上下文作用域 + 边界处 host 原语。

- **可行性**：`with_task_group`/`spawn`/`spawn_bg`/`protect_from_cancel` 均为 async guide 记载且本仓库 `examples/concurrency` 验证过的构造；本 WI scratch 包 `moon check --deny-warn` 0 告警 + `moon test --target all`（wasm/js/native 各 10/10 通过，wasm-gc async 测试 unsupported——guide §6 明文预期的差异，非失败）全绿（见 §5），可行性闭合。[V] 每后端落点：(a) wasm-gc——单任务事件循环，无抢占，临界区天然顺序化，真并发需求由宿主注入；(b) js——MoonBit async 落宿主 Promise 微任务，`with_task_group` 汇合由 async 运行时承担；(c) native——async 运行时承载协作式调度，MoonBit 不暴露原生线程 API 给移植层，线程池语义由任务组 + 必要时 host 原语表达。
- **优雅**：三个子问题各有一个对齐 Java 概念的显式结构：`TxScope` ↔ 线程绑定事务注册表（`suspendTransaction`/`resumeTransaction` 变成作用域对象的字段翻转，语义可逐格测试）；`Ctx~` 显式参数 ↔ `ThreadLocal`（传播不丢变成类型检查可捕获的缺失参数）；task group ↔ 线程池编排（`allOf`/`anyOf`/`cancel` 全部落到 guide 对照表已有条目）。注解通道（`@Transactional`）在 MoonBit 侧收敛为「调用点显式写 `with_tx(scope, Required, ...)`」，或由代码生成补声明式糖（与 WI7 AOP 源生成同范式）。
- **效率**：结构化并发的任务创建是运行时内建（无 Java 线程池的队列/锁开销）；事务作用域对象每次作用域一次分配（Java 侧 `TxnState` 同样每次分配，持平）；`try`/`raise` 错误路径无栈回溯采集，失败路径开销不高于 Java 异常。
- **取舍声明**：优雅代价是「隐式 → 显式」的签名侵入（`ctx~`/`scope~` 穿层），迁移期与 Java 语料的对照阅读成本上升；效率上放弃 native 真并发（候选 D）意味着 CPU 密集并行负载（benchmark 模块类）无法加速——语料中该类负载全部在 benchmark/测试代码，业务面无证据，判定可弃。

**事务语义表：传播行为 × host 能力矩阵**（判定列逐格对照 `TransactionTemplateImpl.openTransaction`，`[V]` 于 §5 scratch）：

| 传播行为 | Java 语义（现有事务 E / 无事务 N） | MoonBit host 承载（`TxScope`） | host 能力依赖 |
| --- | --- | --- | --- |
| REQUIRED | E→挂接并确保 open；N→新建并 open | `scope.registered` 判定后挂接或 create+open；`openExistingTransaction` 的 group 事务分支归 `TxScope.groupTxn` 字段 | 无额外依赖 |
| SUPPORTS | E→挂接不强制 open；N→创建未 open 事务对象（非事务执行） | 同上判定，`opened=false` 即非事务路径 | 无额外依赖 |
| MANDATORY | 必须有打开事务，否则 `ERR_TXN_NOT_IN_TRANSACTION` | `raise` 同错误码 `TxError`（经 `ErrCtx`，WI6 载荷） | 无额外依赖 |
| REQUIRES_NEW | 挂起 E（`suspendTransaction`），新建独立事务 | `scope.suspended=true` + 新事务对象；作用域收尾 `resumeTransaction` 配对（INV-T4） | 无额外依赖 |
| NOT_SUPPORTED | 挂起 E，非事务执行 | 同上挂起；`runWithoutTransaction` 的挂起-执行-恢复窗口镜像 | 无额外依赖 |
| NEVER | 有打开事务则 `ERR_TXN_NOT_ALLOW_TRANSACTION` | 同错误码 `raise` | 无额外依赖 |
| rollback 判定 | `NopException.shouldRollback`（notRollback 标记；executed 分支；commit 失败补 rollback；suppressed 附加） | 纯函数 `should_rollback(e)` + `with_tx` 分支结构（§5 逐分支测试） | 无额外依赖 |
| 异步事务（`runInTransactionAsync`） | `completeAsyncOnContext` 保证上下文切换后 commit/rollback 在正确上下文执行 | async `with_tx_async`：作用域即上下文（INV-C1 免费成立），commit/rollback 在同一作用域内串行 | 无额外依赖 |
| 事务收尾（cleanup） | `finally { cleanupTransaction }` | `defer`（作用域收尾必达）；不可被打断的释放用 `protect_from_cancel`/`TaskGroup::add_defer`（nocancel） | 无额外依赖 |
| 真并发临界区（`synchronized` 防真竞态处，如 `NioFileWatchService.java` 第 31-32 行 注释明写的 watchKeyMap） | JVM 锁 + `ConcurrentHashMap` | 单任务作用域内顺序化（wasm-gc/js 天然成立）；确需跨任务互斥用 `@asy.Mutex`（`core/async` 记载原语） | `@asy.Mutex`（后端内建） |

**子问题结论**：(a) 线程池/executor——编排面落 task group，单线程串行队列（watch 轮询类）落单任务 + `spawn_loop` 形态，定时落 `@asy.Timer`；无原生线程，CPU 并行明确放弃（§3 候选 D 裁决）；(b) `CompletionStage`——async 直接调用（无 `await`）替代 then 链，`allOf`/`anyOf` 落同 group spawn/`allow_failure`；(c) 锁与共享状态——`synchronized` 逐点判定「真并发/防御性」，`ConcurrentHashMap` 在单作用域内降级为普通 `Map`，`ThreadLocal` 全部改显式 `ctx~`（含 `ResourceTenantManager`/`DynamicDataSource`/`BaseContextProvider` 三处盘点证据）；(d) 事务边界——编程式 `withTx` + `TxScope` + 传播语义表 + `shouldRollback` 纯函数，注解通道 `@Transactional` 仅是声明式外壳（`TransactionalMethodInterceptor` 落点即编程式模板调用），MoonBit 侧由调用点显式化或源生成承接。

## 5. MoonBit 代码（[V]）

验证包（已入库，2026-12-26 迁移）：`examples/prototypes/porting_verify/concurrency_tx/`（根 moon.mod 内的包，复跑命令见下）。

**验证命令与输出摘要**（2026-12-23 实跑）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
(repo root，逐包复跑) moon check --deny-warn -p examples/prototypes/porting_verify/concurrency_tx
moon check --deny-warn        # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning）
moon test                     # → Total tests: 10, passed: 10, failed: 0.
moon test --target all        # → 10/10 passed on [wasm] [js] [native]；[wasm-gc] unsupported: 10（guide §6 预期的后端差异，exit 0）
```

wasm-gc 的 async 测试 unsupported 与 async guide §6 记载一致，如实登记而非宣称四后端全绿；其余后端无失败。[V]

**2026-12-26 迁移复跑（入库包实跑）**：`moon test --target all -p examples/prototypes/porting_verify/concurrency_tx` → wasm/js/native 各 10/10、wasm-gc 7/7 + unsupported 3（exit 0），exit 0；`moon check --deny-warn -p examples/prototypes/porting_verify/concurrency_tx` 0 告警。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

核心代码（与 scratch 实跑版本一致，节选主干；10 个内联测试见 scratch 文件）：

```moonbit
// rollback 判定：镜像 NopException.shouldRollback（INV-T2）
pub fn should_rollback(e : Error) -> Bool {
  match e {
    TxError::Biz(ctx~) => !ctx.not_rollback
    _ => true
  }
}

// 可注入事务资源 mock：记录 begin/commit/rollback 调用序列
pub struct MockTx {
  log : Array[String]
  mut fail_on_commit : Bool
  mut fail_on_rollback : Bool
}

// withTx 语义骨架：镜像 TransactionTemplateImpl.runInTransaction 的三分支
// （成功 commit / rollback / 非 rollback 异常降级 commit + commit 失败补 rollback；
// rollback 失败只记 suppressed 不覆盖原始异常——INV-T1/T2）
pub fn[T] with_tx(tx : MockTx, body : () -> T raise Error) -> T raise Error {
  tx.begin()
  let outcome : Result[T, Error] = try Ok(body()) catch { e => Err(e) }
  match outcome {
    Ok(result) =>
      match (try Ok(tx.commit()) catch { e => Err(e) }) {
        Ok(_) => result
        Err(commit_error) => {
          match (try Ok(tx.rollback()) catch { e => Err(e) }) {
            Err(rb_error) => tx.log.push("suppressed:\{err_code(rb_error)}")
            Ok(_) => ()
          }
          tx.log.push("suppressed:\{err_code(commit_error)}")
          raise commit_error
        }
      }
    Err(e) => {
      if should_rollback(e) {
        match (try Ok(tx.rollback()) catch { e => Err(e) }) { ... }
      } else {
        // notRollback=true → 降级 commit，commit 失败补 rollback（镜像 Java else 分支）
        ...
      }
      raise e
    }
  }
}

// async 版本：镜像 runInTransactionAsync——业务体 async 闭包（对应
// Function<ITransaction, CompletionStage<T>>），上下文由作用域天然承载（INV-C1），
// 收尾落在 protect_from_cancel 的 nocancel 区域（INV-C3）
pub async fn[T] with_tx_async(tx : MockTx, body : async () -> T raise Error) -> T raise Error {
  tx.begin()
  let outcome : Result[T, Error] = @asy.protect_from_cancel(() => { ... })
  ...  // 与同步版同构的 commit/rollback 分支
}

// 传播行为状态机：openTransaction 六分支（INV-T3），判定结果逐格对照语义表
pub fn open_transaction(reg : TxRegistry, propagation : Propagation) -> TxDecision raise Error {
  match propagation {
    Required => ...      // E→挂接 / N→create+open
    Supports => ...      // E→挂接不强制 open / N→创建未 open
    Mandatory => ...     // 无打开事务 → ERR_TXN_NOT_IN_TRANSACTION
    RequiresNew => ...   // 挂起现有 + 新建（suspended 位，收尾 resume 配对）
    NotSupported => ...  // 挂起现有、非事务执行
    Never => ...         // 有打开事务 → ERR_TXN_NOT_ALLOW_TRANSACTION
  }
}

// 结构化并发组合子：allOf 形态（INV-C2）与不可打断收尾（INV-C3）
pub async fn parallel_pair(task_a : () -> Unit, task_b : () -> Unit) -> Unit raise Error {
  @asy.with_task_group(group => {
    group.spawn_bg(() => { task_a() })
    group.spawn_bg(() => { task_b() })
  })
}
pub async fn finalize_uncancellable(log : Array[String], label : String) -> Unit raise Error {
  @asy.protect_from_cancel(() => { log.push("finalized:\{label}") })
}
```

内联测试覆盖（10 个）：withTx 成功 commit / 业务错 rollback / `notRollback=true` 降级 commit / commit 失败补 rollback 且错误保留 / rollback 失败不覆盖原始异常；async 版 commit+rollback；传播六分支逐格（REQUIRED×2、SUPPORTS、MANDATORY 报错、REQUIRES_NEW 挂起、NOT_SUPPORTED 挂起、NEVER 报错）；task group 汇合与「短任务失败取消长任务同伴」；`protect_from_cancel` nocancel 区域收尾。根工作区在 scratch 后复跑仍绿（见 §6）。

## 6. 验证计划与验收标准

测试向量来源：Java 侧语义以 `TransactionTemplateImpl.runInTransaction`/`openTransaction`/`runInTransactionAsync` 与 `NopException.shouldRollback` 的分支结构为黄金参照（逐分支人工对照 + scratch 断言）；MoonBit 侧全部用 `moon test` 内联测试。

验收标准（逐条可机械判定）：

- **A-1** `with_tx` 正常路径 commit、抛错路径 rollback 均有测试且通过——scratch `with_tx commits on success` / `with_tx rolls back on business error`。[V]
- **A-2** `notRollback=true` 异常走降级 commit——scratch `with_tx commits when error is marked not_rollback`。[V]
- **A-3** commit 失败触发补偿 rollback，rollback 失败不覆盖原始异常（suppressed 可观测）——scratch `with_tx commit failure...` / `rollback failure does not override original error`。[V]
- **A-4** 传播语义表逐格对照 Java：六分支判定（含两个报错分支的错误码路径）各有断言——scratch `propagation matrix mirrors Java openTransaction`。[V]
- **A-5** cancellation 传播不泄漏资源：长任务在同伴失败时被取消且其副作用不发生；不可打断收尾在 nocancel 区域完成——scratch `task failure cancels sibling...` / `finalize runs in nocancel region`。[V]
- **A-6** scratch 独立包 `moon check --deny-warn` + `moon test --target all` exit 0（wasm-gc unsupported 按登记豁免，不算失败也不冒充已执行）。[V]
- **A-7** 根工作区 scratch 交付后复跑 `moon check --deny-warn` 与 `moon test --target all` 仍全绿（2026-12-23 实跑：check 0 告警；`--target all` wasm/js/native 全过、wasm-gc unsupported 1、native unsupported 2 与既有基线一致）。[V]
- **A-8** 完整原型（真实 host 事务适配 + `TxScope` 贯穿 ORM 读写路径）的验收：以本节 A-1～A-5 为底，加「`Ctx~` 上下文在 async 作用域内不丢（对应 `completeAsyncOnContext`）」与「REQUIRES_NEW/NOT_SUPPORTED 挂起-恢复在嵌套作用域下对称」两条，落 `examples/prototypes/` 后由原型 WI 验收。

**P0 原型归置（显式裁决，无 as-needed 残留）**：roadmap M6 清单（WI26–WI32）无并发/事务原型 WI，而 M2-WI9 为 P0 级难点。**裁决：建议 roadmap 增补并发/事务原型 WI**（建议定位 `examples/prototypes/concurrency_tx/`，验收标准用 A-8），理由：P0 分级标准要求 P0 难点有可运行原型，scratch 只覆盖「语义骨架 + mock 资源」，未覆盖真实 host 事务适配（连接持有/隔离级别/超时）与 `TxScope` 在 ORM 路径的贯穿（与 WI10 持久化边界强耦合），凭 scratch 勾选 P0 完成会形成验证空洞；在该原型 WI 立项前，本 WI 以 [V] scratch 为最小可运行验证。若 roadmap 修订最终不增补，则替代裁决为：推迟完整原型至 WI10（持久化边界）交付后合流验证，理由是真实事务适配的验收面依赖 WI10 的连接/session 边界定型——两条路都写死，不留「视情况」。

## 7. 风险与未决点

1. **R-1 wasm-gc async 能力缺口**：async 测试在 wasm-gc unsupported（本 WI scratch 实测 10 个全部 unsupported）。影响：事务/并发逻辑在该后端无法用测试证明，只能靠 wasm/js/native 三后端 + 差分。观察方式：跟踪 `moonbitlang/core/async` 对 wasm-gc 的支持进展，每次工具链升级重跑 `moon test --target all` 看 unsupported 计数变化。
2. **R-2 MoonBit async 运行时形态未定**：结构化并发/取消语义仍标注 experimental（`allow-experimental-packages`），guide 记载的构造（如 `try catch` 不再捕获取消）有明确的演进意向。影响：`with_tx`/取消清理写法可能随版本返工。观察方式：锁定 async guide 变更记录 + 升级时重跑 scratch（`examples/prototypes/porting_verify/concurrency_tx/` 可随时重建复验）。
3. **R-3 `ctx~`/`scope~` 显式化的签名侵入面**：`ThreadLocal` 改显式参数会改动所有中间层签名，与 WI7 反射替代的 API 重塑叠加。影响：迁移期估算偏差、与 Java 语料的对照成本。观察方式：WI10 落 ORM 读写路径时先统计穿层深度再定代码生成策略。
4. **R-4 native 真并发需求回归**：若后续业务 WI（如 WI21 数据规模、WI25 吞吐）出现 CPU 密集并行负载，候选 D 的「后端分支」将重新上桌。影响：§4 单模型结论需修订。观察方式：WI21/WI25 取证时专项 grep 线程池并行计算点（当前语料仅 benchmark/测试代码）。
5. **R-5 完整原型未立项前的 P0 验证空洞**：在 roadmap 增补并发/事务原型 WI 之前，P0 难点的「可运行原型」只有 mock 级 scratch。影响：coordinator 验收需知晓验证边界（mock 资源 vs 真实事务适配）。观察方式：以 §6 P0 裁决两条路为准，原型 WI 立项或 WI10 合流时闭合。

## 8. 证据

源码（`/Users/abc/app/nop-entropy` 只读；未引用 `_tmp/`、`target/`、构建副本）：

1. `/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/txn/impl/TransactionTemplateImpl.java`——`runInTransactionAsync`（第 199-238 行，`shouldRollback` 分支第 210 行）、`runInTransaction`（第 242-273 行，executed/rollback/降级 commit 分支第 252-272 行）、`openTransaction` 六分支 switch（第 279-324 行）、`suspendTransaction`/`resumeTransaction` 调用点（第 189/193/310/439 行）、`runWithoutTransaction` 挂起-执行-恢复（第 228-240 行）。
2. `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/exceptions/NopException.java`——`shouldRollback`（第 110-118 行：`NopException` 按 `isNotRollback()`、其余一律回滚）。
3. `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/annotations/txn/TransactionPropagation.java`——REQUIRED/SUPPORTS/MANDATORY/REQUIRES_NEW/NOT_SUPPORTED/NEVER 六值枚举（EJB 同名语义注释）。
4. `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/annotations/txn/Transactional.java`——`txnGroup()`/`propagation()` 注解定义（第 44-53 行）；消费者 `/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/txn/interceptor/TransactionalMethodInterceptor.java` 第 29-43 行（注解 → `runInTransaction(Async)` 转调）；`/Users/abc/app/nop-entropy/nop-service-framework/nop-biz/src/main/java/io/nop/biz/decorator/TransactionActionDecoratorCollector.java` 第 30-60 行（biz action 事务装饰，mutation 类型默认事务化）。
5. `/Users/abc/app/nop-entropy/nop-service-framework/nop-biz/src/main/java/io/nop/biz/service/BizActionInvoker.java`——入口统一包装：`invokeActionSync` 第 48 行 `runInTransaction(null, TransactionPropagation.REQUIRED, ...)`、`invokeActionAsync` 第 70 行 `runInTransactionAsync(..., REQUIRED, ...)`。
6. `/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/txn/ITransactionManager.java`——「注册到线程上下文」语义注释（第 61-63 行）、`suspendTransaction`/`resumeTransaction`（第 44-58 行）、`getOrCreateRegisteredTransaction` 原子化裁定注释（第 27-42 行）；`ITransaction.java` 第 29-42 行（open/close/commit/rollback、`commitAsync` 经 `FutureHelper`）；`impl/DefaultTransactionManager.java`（第 198-207 行挂起/恢复实现）、`impl/TransactionRegistry.java`、`impl/AbstractTransaction.java`、`impl/GroupTransaction.java`。
7. `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/util/FutureHelper.java`——599 行 CompletionStage 工具面：缓存单例 promise（第 42-48 行）、`allOf`/`anyOf` 编排（第 419 行）。
8. `/Users/abc/app/nop-entropy/nop-kernel/nop-commons/src/main/java/io/nop/commons/concurrent/executor/ExecutorHelper.java`——`new ThreadPoolExecutor` 构造点（第 72/100 行）、`submit`/`submitTracked` 系列（第 203 行起）；`GlobalExecutors`（globalWorker/globalTimer）消费点：`/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/execution/DefaultTaskExecutionQueue.java` 第 142 行、`/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/resource/zip/ZipFileWatcher.java` 第 38 行、`/Users/abc/app/nop-entropy/nop-kernel/nop-commons/src/main/java/io/nop/commons/concurrent/ResourceRetirementQueue.java` 第 55-57 行。
9. `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/resource/watch/NioFileWatchService.java`——单线程 executor 轮询（第 59-60 行）、`ConcurrentHashMap` 竞态注释与字段（第 31-32 行）。
10. ThreadLocal 上下文：`/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/context/BaseContextProvider.java` 第 15-27 行（`IContext` 持有 + 跨线程 close 残留惰性清除）、`/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/resource/tenant/ResourceTenantManager.java` 第 70 行、`/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/jdbc/datasource/DynamicDataSource.java` 第 23 行、`/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/jdbc/datasource/ReadWriteHint.java`；异步上下文挂接 `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/context/ContextProvider.java` 第 252-258 行（`completeAsyncOnContext`）。
11. 上下文传播过滤视图：`grep -rn "ThreadLocal<" --include=*.java` 于 nop-kernel/nop-persistence/nop-service-framework 语料树（排除 test）：17 个文件持有 `ThreadLocal`；`synchronized` 374 处、`ConcurrentHashMap` 182 处（2026-12-23 实测计数，供规模评估）。
12. MoonBit 语言构造：`docs/moonbit-guide/03-engineering/async-and-concurrency.md`（本仓库 guide：结构化并发契约 §3、取消/清理 §4、Java/TS 对照 §5、后端差异 §6）；`~/.moon/lib/core/async/pkg.generated.mbti`（`with_task_group`/`spawn`/`spawn_bg`/`protect_from_cancel`/`Mutex`/`Timer` 签名，2026-12-23 实查）。
13. 原型：`/Volumes/data2/app/worktrees/nop-moonbit-porting-difficulties/examples/prototypes/porting_verify/concurrency_tx/`（`moon.mod` + `moon.pkg` + `concurrency_tx.mbt`，10 个内联测试，`moon check --deny-warn` 0 告警、`moon test --target all` wasm/js/native 各 10/10 通过、wasm-gc unsupported 10）。
14. 盘点：`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md` §D4（严重度=高）与 §N3（ThreadLocal 上下文）。
