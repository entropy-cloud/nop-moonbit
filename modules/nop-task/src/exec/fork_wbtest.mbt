/// INV-F1~F7 fork/fork-n/parallel + 步骤包装面测试（WI3 切片 1；上游
/// 语义锚见 fork.mbt 头注——AbstractForkTaskStep/ForkTaskStep/ForkNTaskStep/
/// ParallelTaskStep/Timeout|RateLimit|Throttle|TryTaskStepWrapper 投影）。

///|
fn fork_err_tag(e : Error) -> String {
  match e {
    EMaxForkCount(m) => "max(\{m})"
    EJoinFailed(m) => "join(\{m})"
    ERateExceeded(m) => "rate(\{m})"
    EThrottleTimeout(m) => "tt(\{m})"
    EThrottleReentry(m) => "tr(\{m})"
    ECancelled(m) => "cancel(\{m})"
    EStepFailed(m) => "step(\{m})"
    _ => "other"
  }
}

///|
fn expect_fork_err(
  f : () -> BranchReturn raise ForkError,
  want : ForkError,
) -> Unit raise Error {
  try {
    let _ = f()
    assert_true(false)
  } catch {
    e => assert_eq(fork_err_tag(e), fork_err_tag(want))
  }
}

///|
fn expect_fork_err_core(
  f : () -> ForkAggregate raise ForkError,
  want : ForkError,
) -> Unit raise Error {
  try {
    let _ = f()
    assert_true(false)
  } catch {
    e => assert_eq(fork_err_tag(e), fork_err_tag(want))
  }
}

///|
/// fork 全成功聚合：键 1..n（String.valueOf(index) 1 起计）、顺序记账。
test "fork/all_done_keys_and_order" {
  let seen : Array[String] = []
  let agg = fork_execute(JoinAllComplete, 3, branch=fn(i : Int32) {
    seen.push((i + 1).to_string())
    BrDone
  })
  assert_eq(agg.suspended, false)
  assert_eq(agg.entries.length(), 3)
  assert_eq(seen, ["1", "2", "3"])
  for i, e in agg.entries {
    assert_eq(e.key, (i + 1).to_string())
    assert_eq(e.done, true)
    assert_eq(e.ok, true)
  }
}

///|
/// 挂起传播：任一已完成分支 SUSPEND → aggregate.suspended（聚合结果无
/// 意义，向上传播——buildAggResult 首段检测）。
test "fork/suspend_propagation" {
  let agg = fork_execute(JoinAllComplete, 2, branch=fn(i : Int32) {
    if i == 1 {
      BrSuspend
    } else {
      BrDone
    }
  })
  assert_eq(agg.suspended, true)
  assert_eq(agg.entries[0].suspend, false)
  assert_eq(agg.entries[1].suspend, true)
  assert_eq(agg.entries[1].done, true)
}

///|
/// anySuccess 提前返回：首个成功即停，余下分支记未完成占位（done=false，
/// plan 349 Phase 5 补占位）。
test "fork/any_success_early_return_placeholder" {
  let agg = fork_execute(JoinAnySuccess, 3, branch=fn(i : Int32) {
    if i <= 1 {
      BrDone
    } else {
      BrErr("no-run")
    }
  })
  assert_eq(agg.entries.length(), 3)
  assert_eq(agg.entries[0].ok, true)
  assert_eq(agg.entries[1].done, false)
  assert_eq(agg.entries[2].done, false)
  assert_eq(agg.entries[2].err, None)
}

///|
/// anyFailure 提前返回：首个失败即停，余下记占位。
test "fork/any_failure_early_return" {
  let agg = fork_execute(JoinAnyFailure, 3, branch=fn(i : Int32) {
    if i == 0 {
      BrErr("boom")
    } else {
      BrDone
    }
  })
  assert_eq(agg.entries[0].err, Some("boom"))
  assert_eq(agg.entries[1].done, false)
  assert_eq(agg.entries[2].done, false)
}

///|
/// allSuccess：任一失败 → EJoinFailed（「要求所有步骤都成功，否则抛出
/// 异常」）。
test "fork/all_success_raises_on_error" {
  expect_fork_err_core(
    fn() raise ForkError {
      fork_join_core(JoinAllSuccess, ["a", "b"], branch=fn(
        _i : Int32,
        _k : String,
      ) {
        BrErr("x")
      })
    },
    EJoinFailed("a:x"),
  )
}

///|
/// allSuccess：全成功通过；allComplete：错误只记账不抛。
test "fork/all_success_pass_and_all_complete_records_error" {
  let agg1 = fork_join_core(JoinAllSuccess, ["a"], branch=fn(
    _i : Int32,
    _k : String,
  ) {
    BrDone
  })
  assert_eq(agg1.suspended, false)
  let agg2 = fork_join_core(JoinAllComplete, ["a", "b"], branch=fn(
    i : Int32,
    _k : String,
  ) {
    if i == 0 {
      BrErr("e")
    } else {
      BrDone
    }
  })
  assert_eq(agg2.entries[0].err, Some("e"))
  assert_eq(agg2.entries[1].ok, true)
}

///|
/// parallel：聚合键为 stepName（非 index）。
test "parallel/keys_are_step_names" {
  let agg = parallel_execute(JoinAllComplete, ["p1", "p2"], step=fn(
    _i : Int32,
    _n : String,
  ) {
    BrDone
  })
  assert_eq(agg.entries[0].key, "p1")
  assert_eq(agg.entries[1].key, "p2")
}

///|
/// forkN count 守卫：超上界（默认 1000）EMaxForkCount；<=0 空 fork
/// no-op 不拒绝；合法值直通。
test "fork_n/count_guard" {
  try {
    let _ = fork_n_count(1001)
    assert_true(false)
  } catch {
    EMaxForkCount(m) =>
      assert_eq(
        m, "fork count is a runtime expression; 1001 exceeds nop.task.step.max-fork-count=1000",
      )
    _ => assert_true(false)
  }
  assert_eq(fork_n_count(0), 0)
  assert_eq(fork_n_count(-3), -3)
  assert_eq(fork_n_count(7), 7)
  assert_eq(fork_n_count(1000), 1000)
}

///|
/// 超时包装：内层在 deadline 前完成 → 原样透传；deadline 触发中断
/// （BrRunning）→ ECancelled（TIMEOUT=EXPIRED 别名，不另立状态）。
test "timeout/wrap_passthrough_and_cancel" {
  let mut t = 100L
  let ret = timeout_wrap(50L, now_ms=fn() -> Int64 { t }, body=fn(
    _expired : () -> Bool,
  ) {
    BrDone
  })
  assert_eq(ret, BrDone)
  try {
    let _ = timeout_wrap(10L, now_ms=fn() -> Int64 { t }, body=fn(
      expired : () -> Bool,
    ) {
      t = t + 20L
      if expired() {
        BrRunning
      } else {
        BrDone
      }
    })
    assert_true(false)
  } catch {
    ECancelled(m) => assert_eq(m, "timeout 10ms exceeded")
    _ => assert_true(false)
  }
}

///|
/// 限流包装：keyExpr 空值/缺失 → stepPath 兜底（getKey 投影）；acquire
/// 失败 → ERateExceeded 携 key；成功透传。
test "rate_limit/wrap_key_fallback_and_exceeded" {
  let got_key : Array[String] = []
  let ret = rate_limit_wrap(
    Some(""),
    "/step/a",
    5,
    try_acquire=fn(k : String, w : Int32) {
      got_key.push(k)
      got_key.push(w.to_string())
      true
    },
    body=fn() { BrDone },
  )
  assert_eq(ret, BrDone)
  assert_eq(got_key, ["/step/a", "5"])
  expect_fork_err(
    fn() raise ForkError {
      rate_limit_wrap(
        None,
        "/s",
        3,
        try_acquire=fn(_k : String, _w : Int32) { false },
        body=fn() { BrDone },
      )
    },
    ERateExceeded("/s"),
  )
  let ret2 = rate_limit_wrap(
    Some("api"),
    "/s",
    1,
    try_acquire=fn(_k : String, _w : Int32) { true },
    body=fn() { BrSuspend },
  )
  assert_eq(ret2, BrSuspend)
}

///|
/// 节流包装：acquire 失败 → EThrottleTimeout 无释放；重入同 key →
/// EThrottleReentry 且 permit 成对归还（本层不登记 held）；成功路径
/// held 登记→移除 + release 成对；内层异常路径同样成对归还。
test "throttle/wrap_acquire_reentry_release_pairs" {
  let released : Array[String] = []
  let held : Set[String] = Set([])
  // ① acquire 失败：无释放
  expect_fork_err(
    fn() raise ForkError {
      throttle_wrap(
        None,
        "/t",
        2,
        held,
        try_acquire=fn(_k : String, _c : Int32) { false },
        release=fn(k : String) { released.push(k) },
        body=fn() { BrDone },
      )
    },
    EThrottleTimeout("/t"),
  )
  assert_eq(released.length(), 0)
  // ② 重入：held 命中 → EThrottleReentry + permit 归还 + held 不动
  held.insert("/t")
  expect_fork_err(
    fn() raise ForkError {
      throttle_wrap(
        None,
        "/t",
        2,
        held,
        try_acquire=fn(_k : String, _c : Int32) { true },
        release=fn(k : String) { released.push(k) },
        body=fn() { BrDone },
      )
    },
    EThrottleReentry("/t"),
  )
  assert_eq(released, ["/t"])
  assert_eq(held.contains("/t"), true)
  held.remove("/t")
  // ③ 成功：执行 + held 移除 + release 成对
  let ret = throttle_wrap(
    None,
    "/t",
    2,
    held,
    try_acquire=fn(_k : String, _c : Int32) { true },
    release=fn(k : String) { released.push(k) },
    body=fn() { BrDone },
  )
  assert_eq(ret, BrDone)
  assert_eq(held.contains("/t"), false)
  assert_eq(released, ["/t", "/t"])
  // ④ 内层异常：成对归还（W-06 不泄漏）
  try {
    let _ = throttle_wrap(
      None,
      "/t",
      2,
      held,
      try_acquire=fn(_k : String, _c : Int32) { true },
      release=fn(k : String) { released.push(k) },
      body=fn() raise ForkError { raise EStepFailed("inner") },
    )
    assert_true(false)
  } catch {
    EStepFailed(m) => assert_eq(m, "inner")
    _ => assert_true(false)
  }
  assert_eq(held.contains("/t"), false)
  assert_eq(released.length(), 3)
}

///|
/// try 包装：内层失败 → catchAction 结果 + finally 执行；取消在
/// catchInternalException=false 时不被吞（rethrow）且 finally 仍执行；
/// 无 catch → rethrow；catchInternalException=true → 取消可被 catch。
test "try/wrap_catch_finally_cancel_rethrow" {
  let fin : Array[String] = []
  // 成功路径：finally(None)
  let ok = try_wrap(body=fn() { BrDone }, finally_action=fn(e : ForkError?) {
    fin.push(if e is None { "ok" } else { "err" })
  })
  assert_eq(ok, BrDone)
  assert_eq(fin, ["ok"])
  // 失败路径：catch 驱动 + finally(Some)
  let ret = try_wrap(
    body=fn() raise ForkError { raise EStepFailed("boom") },
    catch_action=fn(e : ForkError) {
      match e {
        EStepFailed(m) => BrErr(m)
        _ => BrDone
      }
    },
    finally_action=fn(e : ForkError?) {
      fin.push(if e is None { "ok" } else { "err" })
    },
  )
  assert_eq(ret, BrErr("boom"))
  assert_eq(fin, ["ok", "err"])
  // 取消不被吞（catchInternalException=false）
  try {
    let _ = try_wrap(body=fn() raise ForkError { raise ECancelled("outer") }, catch_action=fn(
      _e : ForkError,
    ) {
      BrDone
    })
    assert_true(false)
  } catch {
    ECancelled(m) => assert_eq(m, "outer")
    _ => assert_true(false)
  }
  // 取消 rethrow 路径无 finally 注入（默认 finally_action 不记账）
  assert_eq(fin, ["ok", "err"])
  // catchInternalException=true：取消可被 catch
  let ret2 = try_wrap(
    body=fn() raise ForkError { raise ECancelled("inner-cancel") },
    catch_action=fn(e : ForkError) {
      match e {
        ECancelled(m) => BrErr("caught:\{m}")
        _ => BrDone
      }
    },
    catch_internal_exception=true,
  )
  assert_eq(ret2, BrErr("caught:inner-cancel"))
  // 无 catch → rethrow
  expect_fork_err(
    fn() raise ForkError {
      try_wrap(
        body=fn() raise ForkError { raise EStepFailed("nc") },
        has_catch=false,
      )
    },
    EStepFailed("nc"),
  )
}
