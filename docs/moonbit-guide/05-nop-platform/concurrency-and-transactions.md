# 并发与事务模式

> 何时读我：要移植 Nop 的并发控制/事务边界，或判断一段 Java 并发代码在 MoonBit 里应该怎么重写时。
> 证据：`~/app/nop-entropy/docs-for-ai/02-core-guides/concurrency-and-transactions.md`、`service-layer.md`。`[S]` 官方文档。

## 1. 默认规则

`[S]`：

1. **BizModel 层不需要显式事务**：`@BizMutation` 已自动包事务，不要叠加 `@Transactional`。
2. **Store/DAO 层用 `@Transactional(REQUIRES_NEW)`**：后台调度器（Scanner）通过 Store 操作数据时，每个方法独立事务，与 Scanner 的 `@SingleSession` 长事务隔离。
3. **乐观锁是默认并发控制**：ORM 实体带 `version` 字段，通过 `tryUpdateManyWithVersionCheck()` 实现无锁并发。

## 2. 四种模式

### 模式一：乐观锁 + 预留信号（fetch → tryLock）

`nop-job` 调度器的核心模式，适用于“多实例竞争同一批资源”：

```
Scanner 线程（定时）
  → fetch（无锁读取候选）
  → tryLock（乐观锁 + 状态变更，REQUIRES_NEW）
```

为什么不是竞态：读取不持有锁，写入用 version 条件更新，失败者重试/跳过。

### 模式二：`@SingleSession` + `REQUIRES_NEW` 隔离

问题：Scanner 持有一个长会话，后台写用另一个事务时看不到彼此未提交的数据。
方案：Store 层每个方法独立事务（REQUIRES_NEW），与扫描器的会话隔离。
常见陷阱：`@SingleSession` 下的死代码、无法刷新的缓存。

### 模式三：check-then-act 与二次校验

先检查后动作本身有竞态，正确做法是在写入时再做一次带条件的校验（乐观锁/唯一约束/状态守卫）。

### 模式四：ORM Session 一级缓存与数据新鲜度

- 同一 Session 内重复查询返回缓存实体。
- 同事务里“实体写 → 直接 DB 查询/聚合读回”必须 `flushSession()`，否则读到旧值。
- 需要强制从 DB 重载时用明确的 reload API。

## 3. MoonBit 映射

| Nop/Java | MoonBit |
| --- | --- |
| `@Transactional` / `REQUIRES_NEW` | 宿主能力；MoonBit 侧用显式 `with_transaction` / `requires_new` 边界（见 `persistence-and-orm.md`） |
| `version` 乐观锁 | 纯逻辑：`fn try_update(entity, expected_version) -> Result[Entity, Conflict]` |
| fetch → tryLock | 状态机 + CAS 函数（可完全单测） |
| `@SingleSession` 长会话 | 显式 `Session` 上下文参数 |
| Session 一级缓存 | 显式 `EntityCache` struct（不要隐藏） |
| `synchronized` / 线程池 | MoonBit `async` 结构化并发（语义不同，必须重设计） |
| `ThreadLocal` | 显式上下文参数 |

并发控制的核心算法（版本比较、状态守卫、重试策略）是纯函数，MoonBit 很适合；真正的锁、线程、数据库事务是宿主。

设计草图：

```moonbit
///|
pub(all) struct Versioned[T] {
  value : T
  version : Int64
}

///|
pub(all) enum UpdateResult[T] {
  Updated(Versioned[T])
  Conflict(current~ : Versioned[T])
}

///|
pub fn[T] try_update(current : Versioned[T], expected : Int64, next : T) -> UpdateResult[T] {
  if current.version == expected {
    Updated({ value: next, version: current.version + 1 })
  } else {
    Conflict(current~)
  }
}
```

## 4. 移植结论

| 部分 | 结论 |
| --- | --- |
| 乐观锁版本比较/重试策略 | ✅ 移植（纯逻辑） |
| fetch→tryLock 状态机 | ✅ 移植 |
| check-then-act + 二次校验 | ✅ 作为模式文档 |
| 事务边界模型 | ⚠️ 语义可移植，执行靠宿主 |
| Session 一级缓存 | ⚠️ 显式建模，不要隐式 |
| 线程池/`synchronized`/JMM | ❌ 不直译，按 MoonBit async 重设计 |

## 5. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 在 BizModel 上叠 `@Transactional` | mutation 已默认事务 |
| 用悲观锁当默认 | 乐观锁 + version |
| 先查后改不留二次校验 | 写入时条件更新 |
| 同事务写后直查 DB | 先 `flushSession` |
| 把 `synchronized` 直译 | 结构化并发重设计 |
| 依赖 Session 缓存的新鲜度 | 显式 reload |

## 6. 证据

- `~/app/nop-entropy/docs-for-ai/02-core-guides/concurrency-and-transactions.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/service-layer.md`
- 持久化与事务：`persistence-and-orm.md`
- 工作流的并发契约：`workflow-engine.md`
