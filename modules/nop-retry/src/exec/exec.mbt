///|
/// INV-E1 注入 clock 契约（闭裁决 (d)）：真实睡眠 = 宿主 clock 注入
/// （INV-E1）。sleep(ms) = 调度延迟投影（上游 record.setNextTriggerTime + scanner
/// 调度面 → 同步循环内 clock 睡眠投影）；now_ms = recordStore.
/// getCurrentTime 投影。
pub(open) trait Clock {
  fn now_ms(Self) -> Int64
  fn sleep(Self, Int64) -> Unit
}

///|
/// INV-E1 注入 RNG 契约：Math.random → 注入 rand01 ∈ [0,1)。
pub(open) trait Rng {
  fn rand01(Self) -> Double
}

///|
/// INV-E2 结果面（闭裁决 (d)）：值 | 耗尽（dead-letter 等价终态：
/// maxRetryCount 用尽 + 末次错误三元组投影）| deadline 终态。
/// 上游无 retryable-exception 白名单——任意失败均计入重试（闭裁决 (c)）。
pub(all) enum RetryResult[T, E] {
  Done(T)
  Exhausted(Int32, E) // retry_count_used, last error
  DeadlineExceeded(Int32, E) // retry_count_used, last error
}

///|
/// INV-E2 同步 attempt 循环投影（闭裁决 (d)）：上游为持久化账本式异步
/// 重试引擎（CompletableFuture + scanner/store/dao/dead-letter，nop-retry
/// 9 子模块 72 java）——MoonBit 投影为注入 action/clock/RNG 的同步循环：
/// attempt 成功 → Done；失败按 (c) 判 maxRetryCount（retryCount >=
/// maxRetryCount → Exhausted 终态，handleExecutionFailure :852-871
/// moveToDeadLetter 等价）与 deadline（:490-495/:838）→ 继续时按 (a)/(b)
/// 取 delay（即时相固定 immediateRetryIntervalMs，越过即时相走
/// next_delay backoff）经 clock.sleep 睡眠投影 → 下一 attempt。
/// labeled 偏差：action 取 `() -> Result[T, E]` 形（typed raise 闭包
/// 错误捕获无法以 E 形回收——WI4/WI24 先例族，Result 即上游
/// Throwable→错误三元组落账投影）。
pub fn[T, E] run(
  policy : @policy.RetryPolicy,
  clock : &Clock,
  rng : &Rng,
  action~ : () -> Result[T, E],
) -> RetryResult[T, E] raise @policy.RetryError {
  let create_ms = Clock::now_ms(clock)
  let mut retry_count = 0
  while true {
    match action() {
      Ok(v) => return Done(v)
      Err(e) => {
        // 无 retryable 白名单：任意失败计数（闭裁决 (c)）。
        retry_count += 1
        // maxRetryCount 用尽 → dead-letter 等价终态（:858-861）。
        if retry_count >= policy.max_retry_count {
          return Exhausted(retry_count, e)
        }
        // deadline 总限（:490-495 + :838-843）。
        if @policy.deadline_exceeded(policy, create_ms, Clock::now_ms(clock)) {
          return DeadlineExceeded(retry_count, e)
        }
        // delay：即时相固定间隔，否则 backoff（jitter 经 RNG 注入）。
        let delay = if @policy.is_immediate_phase(policy, retry_count) {
          policy.immediate_retry_interval_ms
        } else {
          @policy.next_delay(policy, retry_count, Rng::rand01(rng))
        }
        Clock::sleep(clock, delay)
      }
    }
  } nobreak {
    abort("unreachable")
  }
}
