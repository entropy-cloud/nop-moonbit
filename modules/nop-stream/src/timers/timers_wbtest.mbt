/// WI4 evidence: timer contract + SuspendDataPolicy registered limitation.

///|
fn policy_msg(body : () -> Unit raise TimerPolicyError) -> String {
  try {
    body()
    "ok"
  } catch {
    e =>
      match e {
        ESkipGapUnsupportedSource(m) => m
      }
  }
}

///|
test "InternalTimer orders by timestamp (TIMER_COMPARATOR face)" {
  let a : InternalTimer = { timestamp: 1L, key: "k", ns_: "w", }
  let b : InternalTimer = { timestamp: 2L, key: "k", ns_: "w", }
  assert_eq(a.compare(b), -1)
  assert_eq(b.compare(a), 1)
  assert_eq(a.compare({ timestamp: 1L, key: "other", ns_: "x", }), 0)
}

///|
test "HeapInternalTimerService register/delete + idempotent set semantics" {
  let s = HeapInternalTimerService::new()
  s.register_processing_time_timer("k1", "w", 100L)
  s.register_processing_time_timer("k1", "w", 100L)
  s.register_processing_time_timer("k1", "w", 200L)
  assert_eq(s.processing_timers.length(), 2)
  s.delete_processing_time_timer("k1", "w", 100L)
  assert_eq(s.processing_timers.length(), 1)
  s.register_event_time_timer("k1", "w", 50L)
  s.register_event_time_timer("k1", "w", 150L)
  s.delete_event_time_timer("k1", "w", 150L)
  assert_eq(s.event_timers.length(), 1)
  // watermark starts at Long.MIN and never regresses
  s.advance_watermark(10L) |> ignore
  s.advance_watermark(5L) |> ignore
  assert_eq(s.current_watermark, 10L)
}

///|
test "advanceWatermark fires due event-time timers only; fired timers removed" {
  let s = HeapInternalTimerService::new()
  s.register_event_time_timer("k1", "w1", 50L)
  s.register_event_time_timer("k2", "w1", 90L)
  s.register_event_time_timer("k3", "w1", 150L)
  s.register_processing_time_timer("k1", "w1", 60L)
  let fired = s.advance_watermark(100L)
  assert_eq(fired.length(), 2)
  assert_eq(fired[0].key, "k1")
  assert_eq(fired[1].key, "k2")
  assert_eq(s.event_timers.length(), 1)
  // processing-time domain untouched by the watermark
  assert_eq(s.processing_timers.length(), 1)
  assert_eq(s.has_processing_time_timers_due(50L), false)
  assert_eq(s.has_processing_time_timers_due(60L), true)
}

///|
test "fireProcessingTimeTimers fires due timers and removes them" {
  let s = HeapInternalTimerService::new()
  s.register_processing_time_timer("k1", "w", 10L)
  s.register_processing_time_timer("k2", "w", 20L)
  let fired = s.fire_processing_time_timers(15L)
  assert_eq(fired.length(), 1)
  assert_eq(fired[0].key, "k1")
  assert_eq(s.processing_timers.length(), 1)
  assert_eq(s.fire_processing_time_timers(20L).length(), 1)
  assert_eq(s.fire_processing_time_timers(9999L).length(), 0)
}

///|
test "TimerServiceManager fan-out in registration order" {
  let m = TimerServiceManager::new()
  assert_eq(m.num_timer_services(), 0)
  let s1 = HeapInternalTimerService::new()
  let s2 = HeapInternalTimerService::new()
  s1.register_event_time_timer("a", "w", 10L)
  s2.register_event_time_timer("b", "w", 20L)
  s2.register_processing_time_timer("c", "w", 5L)
  m.register_timer_service(s1)
  m.register_timer_service(s2)
  assert_eq(m.num_timer_services(), 2)
  let fired = m.advance_watermark(100L)
  assert_eq(fired.length(), 2)
  assert_eq(fired[0].key, "a")
  assert_eq(fired[1].key, "b")
  let pt = m.fire_processing_time_timers(10L)
  assert_eq(pt.length(), 1)
  assert_eq(pt[0].key, "c")
  assert_eq(m.has_processing_time_timers_due(100L), false)
}

///|
test "SuspendDataPolicy: REPLAY_GAP default + SKIP_GAP registered limitation" {
  // REPLAY_GAP: replayable → replay from offset; non-replayable → no effect
  assert_eq(
    resolve_suspend_seek(ReplayGap, "CollectionReplayableSource")
    is ReplayFromOffset,
    true,
  )
  assert_eq(
    resolve_suspend_seek(ReplayGap, "KafkaSourceFunction") is NoEffect,
    true,
  )
  // SKIP_GAP: CollectionReplayableSource is the only supported seek target
  assert_eq(
    resolve_suspend_seek(SkipGap, "CollectionReplayableSource") is SeekToLatest,
    true,
  )
  // SKIP_GAP: other replayable source → typed startup rejection (loud failure)
  assert_eq(
    policy_msg(fn() raise TimerPolicyError {
      resolve_suspend_seek(SkipGap, "CustomReplayableSource") |> ignore
    }),
    "SKIP_GAP does not support replayable source 'CustomReplayableSource': only CollectionReplayableSource has a deterministic latest position (upstream SuspendDataPolicy.java:26-51).",
  )
  // SKIP_GAP over a non-replayable source: no offset to seek, no effect
  assert_eq(
    resolve_suspend_seek(SkipGap, "KafkaSourceFunction") is NoEffect,
    true,
  )
}
