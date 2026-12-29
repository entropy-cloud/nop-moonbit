/// INV-R7 deadline 集成 + 输入 bean→策略面测试（WI3 切片 3；上游语义锚见
/// policy.mbt INV-R5 / input.mbt INV-R6 / exec.mbt INV-E2 头注——
/// NopRetryPolicyInputBean 字段闭面 + RetryEngineImpl :490-495 deadline 闸
/// + :838-843 handleDeadlineExceeded → moveToDeadLetter("DEADLINE_EXCEEDED")）。

///|
/// 注入 clock 桩：now_ms 可编程推进；sleep 累加推进（调度延迟投影）。
priv struct DeadClock {
  mut now : Int64
  mut sleeps : Int64
}

///|
fn DeadClock::new(now : Int64) -> DeadClock {
  { now, sleeps: 0L, }
}

///|
impl Clock for DeadClock with fn now_ms(self : DeadClock) -> Int64 {
  self.now
}

///|
impl Clock for DeadClock with fn sleep(self : DeadClock, ms : Int64) -> Unit {
  self.sleeps = self.sleeps + ms
  self.now = self.now + ms
}

///|
/// 注入 RNG 桩：jitter_ratio=0 时从不取值（Math.random 短路同形）。
priv struct NoRng {
  mut calls : Int32
}

///|
impl Rng for NoRng with fn rand01(self : NoRng) -> Double {
  self.calls = self.calls + 1
  0.5
}

///|
/// deadline 总限集成：maxRetryCount=10 未耗尽前，elapsed 越过
/// deadlineTimeoutMs → DeadlineExceeded（RetryEngineImpl :490-495 闸 +
/// :838-843 dead-letter 终态），并携带上次错误。
test "deadline/run_integration_before_exhaustion" {
  let clock = DeadClock::new(1000L)
  let rng : NoRng = { calls: 0, }
  let policy0 = @policy.default_policy()
  let policy = {
    ..policy0,
    max_retry_count: 10,
    deadline_timeout_ms: 100L,
    backoff_strategy: @policy.FixedInterval,
    initial_interval_ms: 60L,
  }
  let mut attempts = 0
  let result = run(policy, clock, rng, action=fn() -> Result[Int32, String] {
    attempts += 1
    Err("boom")
  })
  match result {
    DeadlineExceeded(used, e) => {
      // 第 1 次失败 elapsed=0 未越限 → sleep 60 → 第 2 次失败 elapsed=60
      // 未越限（>100 才越限）→ sleep 60 → 第 3 次失败 elapsed=120 > 100
      assert_eq(used, 3)
      assert_eq(e, "boom")
      assert_eq(attempts, 3)
    }
    _ => assert_true(false)
  }
  assert_eq(clock.sleeps, 120L)
}

///|
/// deadline_timeout_ms=0（bean 未设置缺省）→ 总限关闭 → 走满
/// maxRetryCount → Exhausted（dead-letter 等价终态 :858-861）。
test "deadline/disabled_default_zero_exhausts" {
  let clock = DeadClock::new(0L)
  let rng : NoRng = { calls: 0, }
  let policy0 = @policy.default_policy()
  let policy = {
    ..policy0,
    max_retry_count: 3,
    backoff_strategy: @policy.FixedInterval,
    initial_interval_ms: 10L,
  }
  let result = run(policy, clock, rng, action=fn() -> Result[Int32, String] {
    Err("x")
  })
  match result {
    Exhausted(used, e) => {
      assert_eq(used, 3)
      assert_eq(e, "x")
    }
    _ => assert_true(false)
  }
}

///|
/// 终态优先序：耗尽判定先于 deadline 判定（run 循环先查 maxRetryCount）
/// ——maxRetryCount=1 时首次失败即 Exhausted，deadline 不再短路。
test "deadline/exhaustion_precedes_deadline" {
  let clock = DeadClock::new(0L)
  let rng : NoRng = { calls: 0, }
  let policy0 = @policy.default_policy()
  let policy = { ..policy0, max_retry_count: 1, deadline_timeout_ms: 1L, }
  let result = run(policy, clock, rng, action=fn() -> Result[Int32, String] {
    Err("first")
  })
  match result {
    Exhausted(used, e) => {
      assert_eq(used, 1)
      assert_eq(e, "first")
    }
    _ => assert_true(false)
  }
}

///|
/// 输入 bean → 策略面（NopRetryPolicyInputBean 投影）：deadline 集成链——
/// bean 携 deadlineTimeoutMs + 即时相字段 → 策略 → run 即时相内即触
/// DeadlineExceeded（deadline 检查不依赖 backoff 相位）。
test "deadline/input_bean_driven_immediate_phase" {
  let input0 = @policy.RetryPolicyInput::empty(sid="p1", name="policy-1")
  let input = {
    ..input0,
    immediate_retry_count: Some(5),
    immediate_retry_interval_ms: Some(50L),
    max_retry_count: Some(9),
    deadline_timeout_ms: Some(40L),
  }
  let policy = @policy.policy_from_input(input)
  let clock = DeadClock::new(0L)
  let rng : NoRng = { calls: 0, }
  let result = run(policy, clock, rng, action=fn() -> Result[Int32, String] {
    Err("slow")
  })
  // 第 1 次失败 elapsed=0 → sleep 50（即时相固定间隔）→ 第 2 次失败
  // elapsed=50 > 40 → DeadlineExceeded
  match result {
    DeadlineExceeded(used, e) => {
      assert_eq(used, 2)
      assert_eq(e, "slow")
    }
    _ => assert_true(false)
  }
  // 即时相延迟面：两次尝试之间只睡 immediateRetryIntervalMs
  assert_eq(clock.sleeps, 50L)
  assert_eq(rng.calls, 0)
}

///|
/// bean 缺省面：全 None bean → default_policy 等价（backoffStrategy 缺省
/// EXPONENTIAL_BACKOFF :26-27）；backoff_strategy 码闭集 1/2；非法码
/// EBadConfig fail-loud。
test "policy_input/defaults_and_closed_set" {
  let empty = @policy.RetryPolicyInput::empty()
  let def = @policy.default_policy()
  let p = @policy.policy_from_input(empty)
  assert_eq(
    p.backoff_strategy is ExponentialBackoff,
    def.backoff_strategy is ExponentialBackoff,
  )
  assert_eq(p.max_retry_count, def.max_retry_count)
  assert_eq(p.deadline_timeout_ms, 0L)
  let fixed = @policy.policy_from_input({ ..empty, backoff_strategy: Some(1), })
  assert_true(fixed.backoff_strategy is @policy.FixedInterval)
  let expo = @policy.policy_from_input({ ..empty, backoff_strategy: Some(2), })
  assert_true(expo.backoff_strategy is @policy.ExponentialBackoff)
  let msg : String = (fn() raise @policy.RetryError {
    let _ = @policy.policy_from_input({ ..empty, backoff_strategy: Some(3), })
    "no-raise"
  })() catch {
    EBadConfig(m) => "cfg:\{m}"
    EBadRetryCount(m) => "rc:\{m}"
  }
  assert_eq(
    msg, "cfg:backoff_strategy must be 1(FIXED_INTERVAL) or 2(EXPONENTIAL_BACKOFF), got 3",
  )
}
