// INV-R1..R5 测试（黑盒）：策略闭面 / next_delay 向量 / 即时相 / clamp /
// jitter 边界 / deadline / 错误路径。

///|
fn strats() -> (RetryPolicy, RetryPolicy) {
  let fixed = {
    ..default_policy(),
    backoff_strategy: FixedInterval,
    initial_interval_ms: 100L,
    max_interval_ms: 100000L,
    max_retry_count: 5,
  }
  let expo = {
    ..default_policy(),
    backoff_strategy: ExponentialBackoff,
    initial_interval_ms: 1L,
    max_interval_ms: 1000000L,
    max_retry_count: 20,
  }
  (fixed, expo)
}

///|
test "immediate phase returns fixed immediate interval (INV-R2/R3)" {
  let (p, _) = strats()
  let p = { ..p, immediate_retry_count: 2, immediate_retry_interval_ms: 50L, }
  assert_true(is_immediate_phase(p, 0))
  assert_true(is_immediate_phase(p, 1))
  assert_false(is_immediate_phase(p, 2))
  assert_eq(next_delay(p, 0, 0.5), 50L)
  assert_eq(next_delay(p, 1, 0.5), 50L)
}

///|
test "fixed strategy keeps initial interval across retry counts (INV-R3)" {
  let (fixed, _) = strats()
  assert_eq(next_delay(fixed, 1, 0.0), 100L)
  assert_eq(next_delay(fixed, 3, 0.0), 100L)
  assert_eq(next_delay(fixed, 7, 0.0), 100L)
}

///|
test "exponential shift sequence 1,2,4,... cap 2^10 (INV-R3)" {
  let (_, expo) = strats()
  let mut expected = 1L
  for i in 1..<=10 {
    assert_eq(next_delay(expo, i, 0.0), expected)
    expected = expected * 2L
  }
  // retryCount-1 >= 10 → 封顶 2^10（shift min(rc-1, 10)）。
  assert_eq(next_delay(expo, 11, 0.0), 1024L)
  assert_eq(next_delay(expo, 12, 0.0), 1024L)
  assert_eq(next_delay(expo, 100, 0.0), 1024L)
}

///|
test "clamp to max_interval_ms (INV-R3)" {
  let (_, expo) = strats()
  let p = { ..expo, initial_interval_ms: 1000L, max_interval_ms: 3000L, }
  assert_eq(next_delay(p, 1, 0.0), 1000L)
  assert_eq(next_delay(p, 2, 0.0), 2000L)
  assert_eq(next_delay(p, 3, 0.0), 3000L)
  assert_eq(next_delay(p, 4, 0.0), 3000L)
  assert_eq(next_delay(p, 20, 0.0), 3000L)
}

///|
test "jitter bounds: rand 0 -> 1-ratio, 1 -> 1+ratio, 0.5 -> 1.0 (INV-R3)" {
  let (p, _) = strats()
  let p = { ..p, jitter_ratio: 0.5, }
  assert_eq(next_delay(p, 1, 0.0), 50L)
  assert_eq(next_delay(p, 1, 1.0), 150L)
  assert_eq(next_delay(p, 1, 0.5), 100L)
  // ratio <= 0 短路（上游 Math.random 不消费）。
  let no_jitter = { ..p, jitter_ratio: 0.0, }
  assert_eq(next_delay(no_jitter, 1, 0.0), 100L)
}

///|
test "deadline total cap: strict > and deadline 0 disabled (INV-R5)" {
  let (p, _) = strats()
  let p = { ..p, deadline_timeout_ms: 1000L, }
  assert_false(deadline_exceeded(p, 0L, 1000L))
  assert_true(deadline_exceeded(p, 0L, 1001L))
  let no_deadline = { ..p, deadline_timeout_ms: 0L, }
  assert_false(deadline_exceeded(no_deadline, 0L, 999999L))
}

///|
test "error paths: bad retry_count, bad config (INV-R4)" {
  let (fixed, _) = strats()
  fn expect_err(
    f : () -> Int64 raise RetryError,
    want : String,
  ) -> Unit raise Error {
    try {
      let _ = f()
      assert_true(false)
    } catch {
      e => {
        let msg = match e {
          EBadRetryCount(m) => "rc:" + m
          EBadConfig(m) => "cfg:" + m
          _ => "other"
        }
        assert_true(msg.has_prefix(want))
      }
    }
  }
  expect_err(fn() raise RetryError { next_delay(fixed, -1, 0.0) }, "rc:")
  let backoff_at_zero = { ..fixed, immediate_retry_count: 0, }
  expect_err(
    fn() raise RetryError { next_delay(backoff_at_zero, 0, 0.0) },
    "rc:",
  )
  expect_err(
    fn() raise RetryError {
      next_delay({ ..fixed, jitter_ratio: 1.5, }, 1, 0.0)
    },
    "cfg:",
  )
  expect_err(
    fn() raise RetryError {
      next_delay({ ..fixed, jitter_ratio: -0.1, }, 1, 0.0)
    },
    "cfg:",
  )
  expect_err(
    fn() raise RetryError {
      next_delay({ ..fixed, initial_interval_ms: -5L, }, 1, 0.0)
    },
    "cfg:",
  )
}
