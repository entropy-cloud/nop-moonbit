# nop-retry

`entropy-cloud/nop-retry` 是 nop 平台 MoonBit 移植的重试策略纯逻辑 core
module（策略模型 + next-delay 退避计算 + attempt 循环投影）：
**上游 nop-retry 是持久化账本式异步重试引擎**（CompletableFuture +
scanner/store/dao/dead-letter；9 Maven 子模块 72 java：api 19/engine 26/
dao 14/service 9/web 2/app 1/codegen 1），可移植面仅为策略模型 +
next-delay 纯计算 + 同步 attempt 循环投影（闭裁决 (d)/(f)）。

**关键发现（闭裁决逐项）**：

- **无 retryable-exception 白名单**（(c)）——`handleExecutionFailure`
  （:852-871）对任意失败重试：`retryCount+1`；`retryCount >=
  maxRetryCount` → `moveToDeadLetter`（MoonBit 侧 = `Exhausted` 终态：
  maxRetryCount 用尽 + 末次错误）；无独立 retry-condition 谓词字段。
- **无 multiplier 字段**（(a)）——指数步长硬编码移位
  `(1L << min(retryCount-1, 10))`（`RetryEngineImpl.
  calculateNextTriggerTime` :988-1007），封顶 2^10。
- **async-ledger → sync-loop 投影**（(d)）——上游每 attempt 由 scanner
  调度 + 账本持久化 + 每 attempt 终态化；MoonBit 投影为注入 action/
  clock/RNG 的同步 attempt 循环，结果 = `Done(值) |
  Exhausted(max+末错) | DeadlineExceeded`。
- **零 import 偏差**（(e)）——上游 nop-retry 全子模块 pom 零消费
  nop-core（异常面来自 io.nop.api.core）；MoonBit 侧纯逻辑零 import，
  module map §6.5 行 deps `nop-core` 交付时订正为无（WI2/WI3/WI5
  先例，registered deviation）。

## 保真 / 降级表

| 上游面 | 本 module 形态 | 状态 |
| --- | --- | --- |
| next-delay 计算（fixed/exponential/clamp/jitter） | `policy.next_delay` 逐行投影（:988-1007） | 保真 |
| 即时重试相固定间隔（:513-521/:588-596） | `policy.is_immediate_phase` + `next_delay` 即时相分支 | 保真 |
| deadlineTimeoutMs 总限（:490-495/:838-843） | `policy.deadline_exceeded` + `exec.run` 终态 | 保真 |
| Math.random 均匀抖动 | 注入 `Rng` trait（rand01 ∈ [0,1)） | 注入投影 |
| recordStore.getCurrentTime / 真实调度睡眠 | 注入 `Clock` trait（now_ms + sleep 投影） | 宿主 clock |
| 指标/事件（LOG/Metrics） | 不落 | 宿主 |
| 断路器/限流 | 不落 | 宿主或后续 |
| 账本持久化/dao/store/scanner/dead-letter 存储扫描 | `Exhausted`/`DeadlineExceeded` 终态等价 + 不落持久化 | 宿主 |
| callback/ownerId/description/version 管理面（blockStrategy 语义） | `block_strategy` 仅承载字段，无语义 | 管理面不移植 |
| 每 attempt 终态化 FAILED + endTime + 错误三元组（:761-785） | `Exhausted(retry_count, last_error)` 携带 | 投影 |

## 包

- `src/policy/`：`RetryPolicy` 字段闭集（_NopRetryPolicy PROP 梯）、
  `BackoffStrategy`（FIXED_INTERVAL=1 / EXPONENTIAL_BACKOFF=2 默认，
  _NopRetryDaoConstants :59,:64 + NopRetryPolicy :26-27）、`next_delay`
  纯计算、`is_immediate_phase`、`deadline_exceeded`、`RetryError` suberror。
- `src/exec/`：`Clock`/`Rng` 注入契约 + `run` 同步 attempt 循环 +
  `RetryResult[T, E]` 三态结果面。

labeled 偏差：`exec.run` 的 action 取 `() -> Result[T, E]` 形（typed
raise 闭包错误捕获无法以 E 形回收——WI4/WI24 先例族；Result 即上游
Throwable→错误三元组落账投影）。

## 契约来源（上游只读探针锚，path@commit 钉定，ISS-0045）

- `nop-retry/`（9 子模块 72 java：api 19/engine 26/dao 14/service 9/web 2/app 1/codegen 1）@ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（实测 HEAD 祖先，merge-base --is-ancestor OK）：
  - `_NopRetryPolicy.java`（PROP 字段梯，:45-78）；`_NopRetryDaoConstants.java`（BACKOFF_STRATEGY 常量）
  - `RetryEngineImpl.java`（calculateNextTriggerTime :988-1007；handleExecutionFailure :852-871；isImmediateRetryPhase :513-521；deadline :490-495/:838）
  - dao/service/web/app/codegen/scanner/store/dead-letter/callback = 宿主或后续（降级表）
- `src/policy/input.mbt`（WI3 切片 3，INV-R6）：`NopRetryPolicyInputBean` PROP 梯闭集投影 `RetryPolicyInput`（可空面 + `RetryPolicyInput::empty` CRUD 新建入参）+ `policy_from_input`（None → default_policy 缺省；backoff_strategy dao 码闭集 1/2，非法码 EBadConfig fail-loud）。
- `src/exec/deadline_wbtest.mbt`（INV-R7，5 块）：deadline 总限集成（未耗尽前越限 → DeadlineExceeded 携末次错误、deadline=0 缺省关闭走满耗尽、耗尽判定先于 deadline）、bean 驱动即时相内触发 deadline、bean 缺省/码闭集/非法码面。测试桩 = 注入 clock/RNG 闭包（INV-E1 同形）。
