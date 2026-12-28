/// Windowing contract projection (WI4 Closed Adjudication DELTA ②):
/// upstream io.nop.stream.core.windowing @ pin
/// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 (READ-ONLY).
///
/// - WindowingStrategy.java: strategyId/windowFnId/triggerId/allowedLateness/
///   accumulationMode (+ WI8 maxDelay fallback window); constructor guards:
///   allowedLateness >= 0, maxDelay >= 0 (0 = disabled), null accumulation
///   mode defaults to DISCARDING.
/// - MergingWindowAssigner.java + EventTimeSessionWindows.java: session
///   windows — timeout must be positive; assignment requires a valid
///   timestamp (not Long.MIN_VALUE) and a non-overflowing end; merging
///   delegates to TimeWindow.mergeWindows (sort by start, merge intersecting
///   candidates into the cover).
/// - TriggerResult contract shape (upstream windowing/triggers/TriggerResult).

///|
pub(all) suberror WindowingError {
  /// ERR_STREAM_INVALID_ARG (allowedLateness/maxDelay/sessionTimeout guards)
  EInvalidArg(String)
  /// ERR_STREAM_INVALID_TIMESTAMP (session window timestamp guards)
  EInvalidTimestamp(String)
}

///|
/// AccumulationMode (upstream windowing/AccumulationMode): window emission
/// either discards prior results or accumulates over them.
pub(all) enum AccumulationMode {
  Discarding
  Accumulating
}

///|
/// TriggerResult contract shape (upstream windowing/triggers/TriggerResult).
pub(all) enum TriggerResult {
  /// no action
  TContinue
  /// emit the window result
  TFire
  /// drop the window state
  TPurge
  /// emit + drop
  TFireAndPurge
}

///|
/// Trigger contract declaration face: the trigger id plus the time domain it
/// drives (runtime firing = host timer service).
pub(all) struct TriggerContract {
  trigger_id : String
  is_event_time : Bool
}

///|
/// WindowingStrategy — upstream WindowingStrategy.java @DataBean face
/// (incl. the WI8 max-delay fallback window: 0 = disabled, event-time
/// windows only).
pub(all) struct WindowingStrategy {
  strategy_id : String
  window_fn_id : String
  trigger_id : String
  allowed_lateness : Int64
  accumulation_mode : AccumulationMode
  max_delay : Int64
}

///|
/// Constructor with the upstream guard matrix (EInvalidArg on negative
/// allowedLateness / maxDelay; DISCARDING default — modeled by passing the
/// enum explicitly at the call site).
pub fn WindowingStrategy::make(
  strategy_id : String,
  window_fn_id : String,
  trigger_id : String,
  allowed_lateness : Int64,
  accumulation_mode : AccumulationMode,
  max_delay : Int64,
) -> WindowingStrategy raise WindowingError {
  if allowed_lateness < 0L {
    raise EInvalidArg(
      "allowedLateness must be >= 0, but was: \{allowed_lateness}",
    )
  }
  if max_delay < 0L {
    raise EInvalidArg(
      "maxDelay must be >= 0 (0 = disabled), but was: \{max_delay}",
    )
  }
  {
    strategy_id,
    window_fn_id,
    trigger_id,
    allowed_lateness,
    accumulation_mode,
    max_delay,
  }
}

///|
/// SessionWindows — EventTimeSessionWindows / ProcessingTimeSessionWindows
/// face (upstream assigners/): gap must be positive; session windows merge
/// when they intersect.
pub(all) struct SessionWindows {
  session_timeout : Int64
  is_event_time : Bool
}

///|
pub fn SessionWindows::with_gap(
  session_timeout : Int64,
  is_event_time : Bool,
) -> SessionWindows raise WindowingError {
  if session_timeout <= 0L {
    raise EInvalidArg(
      "sessionTimeout must be positive, got: \{session_timeout}",
    )
  }
  { session_timeout, is_event_time, }
}

///|
/// default trigger per upstream assigner: session windows fire on the
/// time-domain trigger of their own kind.
pub fn SessionWindows::default_trigger(
  self : SessionWindows,
) -> TriggerContract {
  { trigger_id: "event-time", is_event_time: self.is_event_time, }
}

///|
/// assignWindows for one element (upstream EventTimeSessionWindows
/// .assignWindows): the window is [timestamp, timestamp + gap); a
/// Long.MIN_VALUE timestamp has no valid session window; end overflow is a
/// typed fail.
pub fn SessionWindows::assign_window(
  self : SessionWindows,
  timestamp : Int64,
) -> @op.TimeWindow raise WindowingError {
  if timestamp == -9223372036854775808L {
    raise EInvalidTimestamp(
      "Session window requires a valid timestamp, got: \{timestamp}",
    )
  }
  let end_ = timestamp + self.session_timeout
  if end_ < timestamp {
    raise EInvalidTimestamp(
      "Session window end overflows: timestamp=\{timestamp}, sessionTimeout=\{self.session_timeout}",
    )
  }
  { start: timestamp, end_, }
}

///|
/// One merge group: the windows merged into `result` (upstream
/// MergeCallback.merge(toBeMerged, mergeResult)).
pub(all) struct WindowMergeGroup {
  to_be_merged : Array[@op.TimeWindow]
  mut merge_result : @op.TimeWindow
}

///|
/// In-package insertion sort by start (deterministic order contract; builtin
/// sort repro registered in this module — see src/model/sortutil.mbt note).
fn sort_windows_by_start(windows : Array[@op.TimeWindow]) -> Unit {
  let n = windows.length()
  let mut i = 1
  while i < n {
    let key = windows[i]
    let mut j = i - 1
    let mut go = true
    while j >= 0 && go {
      if windows[j].start > key.start {
        windows[j + 1] = windows[j]
        j = j - 1
      } else {
        go = false
      }
    }
    windows[j + 1] = key
    i = i + 1
  }
}

///|
/// TimeWindow.mergeWindows (upstream windows/TimeWindow.java:133-170):
/// sorted candidates fold into merged groups — every candidate intersecting
/// the current merge result extends it via cover(); non-intersecting
/// candidates start a new group.
pub fn merge_session_windows(
  windows : Array[@op.TimeWindow],
) -> Array[WindowMergeGroup] {
  let sorted : Array[@op.TimeWindow] = []
  for w in windows {
    sorted.push(w)
  }
  sort_windows_by_start(sorted)
  let groups : Array[WindowMergeGroup] = []
  let mut current : WindowMergeGroup? = None
  for candidate in sorted {
    match current {
      Some(g) =>
        if g.merge_result.intersects(candidate) {
          g.merge_result = g.merge_result.cover(candidate)
          g.to_be_merged.push(candidate)
        } else {
          groups.push(g)
          current = Some({ to_be_merged: [candidate], merge_result: candidate, })
        }
      None =>
        current = Some({ to_be_merged: [candidate], merge_result: candidate, })
    }
  }
  match current {
    Some(g) => groups.push(g)
    None => ()
  }
  groups
}
