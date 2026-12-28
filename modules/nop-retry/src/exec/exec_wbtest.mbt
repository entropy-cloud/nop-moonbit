// INV-E1/E2 测试（黑盒）：成功首试 / N 败后成功延迟序列 / 耗尽终态 /
// deadline 总限 / 注入 jitter / 错误传播。

///|
struct StubClock {
  t : Array[Int64]
  sleeps : Array[Int64]
}

///|
fn StubClock::new() -> StubClock {
  { t: [0L], sleeps: [], }
}

///|
impl Clock for StubClock with fn now_ms(self) -> Int64 {
  self.t[0]
}

///|
impl Clock for StubClock with fn sleep(self, ms : Int64) -> Unit {
  self.sleeps.push(ms)
  self.t[0] = self.t[0] + ms
}

///|
struct SeqRng {
  vals : Array[Double]
  i : Array[Int32]
}

///|
fn SeqRng::new(vals : Array[Double]) -> SeqRng {
  { vals, i: [0], }
}

///|
impl Rng for SeqRng with fn rand01(self) -> Double {
  let v = self.vals[self.i[0]]
  self.i[0] = (self.i[0] + 1) % self.vals.length()
  v
}

///|
fn mk_error_policy() -> @policy.RetryPolicy {
  {
    ..@policy.default_policy(),
    backoff_strategy: FixedInterval,
    initial_interval_ms: 100L,
    max_retry_count: 5,
    jitter_ratio: 0.0,
  }
}

///|
test "success first try: no delay, Done (INV-E2)" {
  let clock = StubClock::new()
  let rng = SeqRng::new([0.5])
  let r : RetryResult[Int32, String] = run(mk_error_policy(), clock, rng, action=fn() {
    Ok(42)
  })
  match r {
    Done(v) => assert_eq(v, 42)
    _ => assert_true(false)
  }
  assert_eq(clock.sleeps.length(), 0)
}

///|
test "N fails then success: delay sequence recorded via stub clock (INV-E2)" {
  let clock = StubClock::new()
  let rng = SeqRng::new([0.5, 0.5])
  let mut calls = 0
  let r : RetryResult[String, String] = run(mk_error_policy(), clock, rng, action=fn() {
    calls += 1
    if calls <= 2 {
      Err("boom")
    } else {
      Ok("ok")
    }
  })
  match r {
    Done(v) => assert_eq(v, "ok")
    _ => assert_true(false)
  }
  assert_eq(clock.sleeps, [100L, 100L])
}

///|
test "exhaustion: retryCount >= maxRetryCount -> dead-letter equivalent terminal (INV-E2)" {
  let clock = StubClock::new()
  let rng = SeqRng::new([0.5])
  let r : RetryResult[Unit, String] = run(
    { ..mk_error_policy(), max_retry_count: 3, },
    clock,
    rng,
    action=fn() { Err("always") },
  )
  match r {
    Exhausted(n, e) => {
      assert_eq(n, 3)
      assert_eq(e, "always")
    }
    _ => assert_true(false)
  }
  // 末次失败不再 sleep（终态即返）。
  assert_eq(clock.sleeps.length(), 2)
}

///|
test "deadline total cap -> DeadlineExceeded terminal (INV-E2/INV-R5)" {
  let clock = StubClock::new()
  let rng = SeqRng::new([0.5])
  let p = {
    ..mk_error_policy(),
    deadline_timeout_ms: 50L,
    max_retry_count: 10,
  }
  let r : RetryResult[Unit, String] = run(p, clock, rng, action=fn() {
    Err("slow")
  })
  match r {
    DeadlineExceeded(n, e) => {
      assert_eq(n, 2)
      assert_eq(e, "slow")
    }
    _ => assert_true(false)
  }
  assert_eq(clock.sleeps, [100L])
}

///|
test "immediate phase delays before backoff (INV-E2/INV-R2)" {
  let clock = StubClock::new()
  let rng = SeqRng::new([0.5, 0.5, 0.5])
  let p = {
    ..mk_error_policy(),
    immediate_retry_count: 2,
    immediate_retry_interval_ms: 5L,
    max_retry_count: 6,
  }
  let r : RetryResult[Unit, String] = run(p, clock, rng, action=fn() {
    Err("x")
  })
  match r {
    Exhausted(n, e) => {
      assert_eq(n, 6)
      assert_eq(e, "x")
    }
    _ => assert_true(false)
  }
  // 首败 retryCount=1 <2 即时相固定 5ms；第二败 retryCount=2 越过即时相
  // → backoff fixed 100ms（isImmediateRetryPhase :513-521 实态）。
  assert_eq(clock.sleeps, [5L, 100L, 100L, 100L, 100L])
}

///|
test "jitter via seeded rng feeds next_delay (INV-E2/INV-R3)" {
  let clock = StubClock::new()
  let rng = SeqRng::new([0.0, 1.0])
  let p = {
    ..mk_error_policy(),
    backoff_strategy: ExponentialBackoff,
    initial_interval_ms: 100L,
    jitter_ratio: 0.5,
    max_retry_count: 3,
  }
  let r : RetryResult[Unit, String] = run(p, clock, rng, action=fn() {
    Err("j")
  })
  match r {
    Exhausted(n, e) => {
      assert_eq(n, 3)
      assert_eq(e, "j")
    }
    _ => assert_true(false)
  }
  // rc=1: 100*(1-0.5)=50; rc=2: 200*(1+0.5)=300。
  assert_eq(clock.sleeps, [50L, 300L])
}
