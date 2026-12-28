/// WI4 evidence: windowing strategy + session/merging window contracts.

///|
fn win_msg(body : () -> Unit raise WindowingError) -> String {
  try {
    body()
    "ok"
  } catch {
    e =>
      match e {
        EInvalidArg(m) => m
        EInvalidTimestamp(m) => m
      }
  }
}

///|
test "WindowingStrategy guards: negative allowedLateness/maxDelay typed fail" {
  let s = WindowingStrategy::make(
    "ws",
    "tumble-10s",
    "event-time",
    0L,
    Discarding,
    0L,
  )
  assert_eq(s.allowed_lateness, 0L)
  assert_eq(s.max_delay, 0L)
  let s2 = WindowingStrategy::make("ws", "w", "t", 5L, Accumulating, 1500L)
  assert_eq(s2.accumulation_mode is Accumulating, true)
  assert_eq(s2.max_delay, 1500L)
  assert_eq(
    win_msg(fn() raise WindowingError {
      WindowingStrategy::make("ws", "w", "t", -1L, Discarding, 0L) |> ignore
    }),
    "allowedLateness must be >= 0, but was: -1",
  )
  assert_eq(
    win_msg(fn() raise WindowingError {
      WindowingStrategy::make("ws", "w", "t", 0L, Discarding, -2L) |> ignore
    }),
    "maxDelay must be >= 0 (0 = disabled), but was: -2",
  )
}

///|
test "SessionWindows gap guard + default trigger contract" {
  assert_eq(
    win_msg(fn() raise WindowingError {
      SessionWindows::with_gap(0L, true) |> ignore
    }),
    "sessionTimeout must be positive, got: 0",
  )
  let w = SessionWindows::with_gap(5000L, true)
  let t = w.default_trigger()
  assert_eq(t.trigger_id, "event-time")
  assert_eq(t.is_event_time, true)
}

///|
test "session assignWindow: invalid timestamp + overflow typed fail, happy path" {
  let w = SessionWindows::with_gap(3000L, true)
  let win = w.assign_window(1000L)
  assert_eq(win.start, 1000L)
  assert_eq(win.end_, 4000L)
  assert_eq(win.max_timestamp(), 3999L)
  assert_eq(
    win_msg(fn() raise WindowingError {
      w.assign_window(-9223372036854775808L) |> ignore
    }),
    "Session window requires a valid timestamp, got: -9223372036854775808",
  )
  assert_eq(
    win_msg(fn() raise WindowingError {
      w.assign_window(9223372036854775807L) |> ignore
    }),
    "Session window end overflows: timestamp=9223372036854775807, sessionTimeout=3000",
  )
}

///|
test "merging session windows: adjacent intersect into cover, disjoint stay apart" {
  let g = merge_session_windows([
    { start: 0L, end_: 3000L, },
    { start: 5000L, end_: 8000L, },
    { start: 2500L, end_: 5500L, },
    { start: 20000L, end_: 23000L, },
  ])
  assert_eq(g.length(), 2)
  // first group: [0,3000) + [2500,5500) + [5000,8000) → cover [0,8000)
  assert_eq(g[0].merge_result.start, 0L)
  assert_eq(g[0].merge_result.end_, 8000L)
  assert_eq(g[0].to_be_merged.length(), 3)
  assert_eq(g[1].merge_result.start, 20000L)
  assert_eq(g[1].merge_result.end_, 23000L)
  // single window → single self group; empty → no groups
  let one = merge_session_windows([{ start: 1L, end_: 2L, }])
  assert_eq(one.length(), 1)
  assert_eq(one[0].to_be_merged.length(), 1)
  assert_eq(merge_session_windows([]).length(), 0)
}
