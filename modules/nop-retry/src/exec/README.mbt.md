# nop-retry/exec

重试执行投影包：同步 attempt 循环（注入 action/clock/RNG）。契约来源：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下
`nop-retry-engine/.../impl/RetryEngineImpl.java`
（handleExecutionFailure :852-871 / deadline 闸 :490-495 +
handleDeadlineExceeded :838-843 / 每 attempt 终态化 :761-785，
逐行引用见包内 INV-E1/E2 注）。

## 面

- `Clock` / `Rng` 注入契约（INV-E1）：真实睡眠 = 宿主 clock 注入；
  Math.random → 注入 rand01。
- `run`（INV-E2）：attempt → 成功 `Done`；任意失败计数（**无
  retryable-exception 白名单**，闭裁决 (c)）；retryCount >=
  maxRetryCount → `Exhausted`（dead-letter 等价终态：maxRetryCount
  用尽 + 末次错误）；deadline 超限 → `DeadlineExceeded`；继续时按
  即时相/backoff 取 delay 经 clock.sleep 睡眠投影。
- `RetryResult[T, E]` 三态结果面（Done / Exhausted /
  DeadlineExceeded，均携带已用重试计数）。

labeled 偏差：action 取 `() -> Result[T, E]` 形（typed raise 闭包错误
捕获无法以 E 形回收——WI4/WI24 先例族）。

测试 6：成功首试零延迟、N 败后成功延迟序列（stub clock 记录）、耗尽
终态 + 末次错误传播、deadline 总限、即时相先于 backoff、种子化 jitter
延迟向量。
