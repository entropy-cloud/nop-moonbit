/// Timer contract projection (WI4 Closed Adjudication DELTA ④⑤): upstream
/// io.nop.stream.core.operators + checkpoint @ pin
/// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 (READ-ONLY).
///
/// - InternalTimer.java: (timestamp, key, ns_) priority face — the
///   TIMER_COMPARATOR orders by timestamp only.
/// - InternalTimerService.java / HeapInternalTimerService.java: timer
///   registry per (key, ns_, time) for the processing-time and
///   event-time domains; advanceWatermark fires event-time timers due at or
///   before the watermark and never regresses it; fireProcessingTimeTimers
///   fires timers due at or before `now`.
/// - TimerServiceManager.java: fan-out over registered services in
///   registration order (fail-fast first-error contract is a host runtime
///   concern — the pure projection collects in order).
/// - SuspendDataPolicy.java:26-51 (WI4 new registration): REPLAY_GAP is the
///   default (replay from restored offset); SKIP_GAP seeks only supported
///   replayable sources (currently CollectionReplayableSource, seek to its
///   size); any other ReplayableSource is REJECTED with a typed error at
///   startup; a non-replayable source has nothing to seek (SKIP_GAP no
///   effect, its own recovery semantics apply).

///|
pub(all) suberror TimerPolicyError {
  /// SKIP_GAP over an unsupported replayable source (upstream: typed error
  /// at startup — "a loud failure beats a wrong guess about what latest
  /// means for that source")
  ESkipGapUnsupportedSource(String)
}

///|
/// InternalTimer — in-flight timer identity (upstream InternalTimer.java).
pub(all) struct InternalTimer {
  timestamp : Int64
  key : String
  ns_ : String
}

///|
/// PriorityComparator face: timers order by timestamp only (upstream
/// InternalTimer.TIMER_COMPARATOR).
pub fn InternalTimer::compare(
  self : InternalTimer,
  other : InternalTimer,
) -> Int32 {
  if self.timestamp < other.timestamp {
    -1
  } else if self.timestamp > other.timestamp {
    1
  } else {
    0
  }
}

///|
fn timer_key(key : String, ns_ : String, time : Int64) -> String {
  key + "\u{1}" + ns_ + "\u{1}" + time.to_string()
}

///|
/// HeapInternalTimerService — pure timer-registry projection. The heap /
/// scheduler / host clock injection = host; register/delete/fire semantics
/// are the contract.
pub(all) struct HeapInternalTimerService {
  mut current_processing_time : Int64
  /// never regresses (upstream advanceWatermark contract)
  mut current_watermark : Int64
  /// processing-time timers keyed (key, ns_, time)
  mut processing_timers : Map[String, InternalTimer]
  /// event-time timers keyed (key, ns_, time)
  mut event_timers : Map[String, InternalTimer]
}

///|
pub fn HeapInternalTimerService::new() -> HeapInternalTimerService {
  {
    current_processing_time: 0L,
    current_watermark: -9223372036854775808L,
    processing_timers: Map([]),
    event_timers: Map([]),
  }
}

///|
/// registerProcessingTimeTimer / deleteProcessingTimeTimer (idempotent).
pub fn HeapInternalTimerService::register_processing_time_timer(
  self : HeapInternalTimerService,
  key : String,
  ns_ : String,
  time : Int64,
) -> Unit {
  let k = timer_key(key, ns_, time)
  self.processing_timers.set(k, { timestamp: time, key, ns_, })
}

///|
pub fn HeapInternalTimerService::delete_processing_time_timer(
  self : HeapInternalTimerService,
  key : String,
  ns_ : String,
  time : Int64,
) -> Unit {
  self.processing_timers.remove(timer_key(key, ns_, time))
}

///|
/// registerEventTimeTimer / deleteEventTimeTimer (idempotent).
pub fn HeapInternalTimerService::register_event_time_timer(
  self : HeapInternalTimerService,
  key : String,
  ns_ : String,
  time : Int64,
) -> Unit {
  let k = timer_key(key, ns_, time)
  self.event_timers.set(k, { timestamp: time, key, ns_, })
}

///|
pub fn HeapInternalTimerService::delete_event_time_timer(
  self : HeapInternalTimerService,
  key : String,
  ns_ : String,
  time : Int64,
) -> Unit {
  self.event_timers.remove(timer_key(key, ns_, time))
}

///|
/// advanceWatermark: fire all event-time timers with timestamp <= watermark;
/// the watermark never regresses. Fired timers are removed from the
/// registry (upstream event-time trigger semantics).
pub fn HeapInternalTimerService::advance_watermark(
  self : HeapInternalTimerService,
  timestamp : Int64,
) -> Array[InternalTimer] {
  if timestamp > self.current_watermark {
    self.current_watermark = timestamp
  }
  let fired : Array[InternalTimer] = []
  let due : Array[String] = []
  for pair in self.event_timers {
    if pair.1.timestamp <= timestamp {
      due.push(pair.0)
      fired.push(pair.1)
    }
  }
  for k in due {
    self.event_timers.remove(k)
  }
  fired
}

///|
/// fireProcessingTimeTimers: fire all processing-time timers due at or
/// before `now`; fired timers are removed.
pub fn HeapInternalTimerService::fire_processing_time_timers(
  self : HeapInternalTimerService,
  now : Int64,
) -> Array[InternalTimer] {
  let fired : Array[InternalTimer] = []
  let due : Array[String] = []
  for pair in self.processing_timers {
    if pair.1.timestamp <= now {
      due.push(pair.0)
      fired.push(pair.1)
    }
  }
  for k in due {
    self.processing_timers.remove(k)
  }
  fired
}

///|
/// hasProcessingTimeTimersDue (upstream: single volatile check face).
pub fn HeapInternalTimerService::has_processing_time_timers_due(
  self : HeapInternalTimerService,
  now : Int64,
) -> Bool {
  for pair in self.processing_timers {
    if pair.1.timestamp <= now {
      return true
    }
  }
  false
}

///|
/// TimerServiceManager — fan-out over registered services in registration
/// order (upstream TimerServiceManager.java; runtime fail-fast/suppressed
/// exception wiring = host).
pub(all) struct TimerServiceManager {
  mut services : Array[HeapInternalTimerService]
}

///|
pub fn TimerServiceManager::new() -> TimerServiceManager {
  { services: [], }
}

///|
pub fn TimerServiceManager::register_timer_service(
  self : TimerServiceManager,
  s : HeapInternalTimerService,
) -> Unit {
  self.services.push(s)
}

///|
pub fn TimerServiceManager::num_timer_services(
  self : TimerServiceManager,
) -> Int32 {
  self.services.length()
}

///|
/// advanceWatermark over all registered services (registration order).
pub fn TimerServiceManager::advance_watermark(
  self : TimerServiceManager,
  timestamp : Int64,
) -> Array[InternalTimer] {
  let fired : Array[InternalTimer] = []
  for s in self.services {
    for t in s.advance_watermark(timestamp) {
      fired.push(t)
    }
  }
  fired
}

///|
/// fireProcessingTimeTimers over all registered services.
pub fn TimerServiceManager::fire_processing_time_timers(
  self : TimerServiceManager,
  timestamp : Int64,
) -> Array[InternalTimer] {
  let fired : Array[InternalTimer] = []
  for s in self.services {
    for t in s.fire_processing_time_timers(timestamp) {
      fired.push(t)
    }
  }
  fired
}

///|
pub fn TimerServiceManager::has_processing_time_timers_due(
  self : TimerServiceManager,
  now : Int64,
) -> Bool {
  for s in self.services {
    if s.has_processing_time_timers_due(now) {
      return true
    }
  }
  false
}

///|
/// SuspendDataPolicy — upstream checkpoint/SuspendDataPolicy.java:26-51
/// (WI9/plan 2333 contract; WI4 registered limitation face).
pub(all) enum SuspendDataPolicy {
  /// default: replay from the restored offset (downtime gap recompute)
  ReplayGap
  /// seek supported replayable sources to latest after restore
  SkipGap
}

///|
/// Recovery-time seek decision for one source under the policy.
pub(all) enum SeekDecision {
  /// SKIP_GAP over a supported source: seek to latest available position
  SeekToLatest
  /// REPLAY_GAP: re-emit from the restored offset
  ReplayFromOffset
  /// non-replayable source: nothing to seek — own recovery semantics apply
  NoEffect
}

///|
/// resolve_suspend_seek — the SKIP_GAP registered limitation as a typed
/// face (WI4 Closed Adjudication (c)): SKIP_GAP over a replayable source
/// other than CollectionReplayableSource fails fast at startup (upstream:
/// "rejected with a typed error"); REPLAY_GAP replays for replayable
/// sources and has no effect on non-replayable ones.
pub fn resolve_suspend_seek(
  policy : SuspendDataPolicy,
  source_kind : String,
) -> SeekDecision raise TimerPolicyError {
  let replayable = source_kind.contains("Replayable")
  match policy {
    ReplayGap => if replayable { ReplayFromOffset } else { NoEffect }
    SkipGap =>
      if source_kind == "CollectionReplayableSource" {
        SeekToLatest
      } else if replayable {
        raise ESkipGapUnsupportedSource(
          "SKIP_GAP does not support replayable source '\{source_kind}': only CollectionReplayableSource has a deterministic latest position (upstream SuspendDataPolicy.java:26-51).",
        )
      } else {
        NoEffect
      }
  }
}
