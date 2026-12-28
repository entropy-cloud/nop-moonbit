/// Pure operator face — upstream io.nop.stream.core.operators subset.
/// Operators are projected as pure functions over StreamRecord arrays: no
/// Output collector, no chained runtime, no timers (host-bound upstream).

///|
/// StreamRecord — value + timestamp carrier (upstream streamrecord/StreamRecord
/// envelope; the timestamp rides the record, mirroring upstream propagation).
#derive(Eq, Debug)
pub(all) struct StreamRecord[T] {
  value : T
  timestamp : Int64
}

///|
pub(all) suberror OpError {
  /// StreamReduceOperator.processElement: reduce requires key context
  /// (upstream ERR_STREAM_OPERATOR_ERROR "requires key context. Ensure the
  /// stream is keyed via keyBy() before applying reduce.")
  EReduceRequiresKeyContext(String)
}

///|
/// 8 upstream interfaces/markers as enum/struct shapes:
/// StreamOperator / OneInputStreamOperator / Input / Output / Triggerable /
/// ChainingStrategy / Shareable / KeyContext.
#derive(Eq, Debug)
pub(all) enum ChainingStrategy {
  /// AbstractStreamOperator default: chain whenever possible
  Always
  /// head operators (source) and never-chain markers
  Never
  /// source head
  Head
}

///|
/// StreamOperator marker (carries the declared chaining strategy)
pub(all) struct StreamOperatorFace {
  chaining : ChainingStrategy
}

///|
/// OneInputStreamOperator marker: single input, same record type in/out
pub(all) struct OneInputStreamOperatorFace {}

///|
/// Input / Output markers (the record channel faces)
pub(all) struct InputFace {}

///|
pub(all) struct OutputFace {}

///|
/// Triggerable marker (timer-facing operators; timers themselves = host)
pub(all) struct TriggerableFace {}

///|
/// Shareable marker
pub(all) struct ShareableFace {}

///|
/// KeyContext shape: current key storage (upstream setCurrentKey/getCurrentKey)
pub(all) struct KeyContext {
  mut current_key : String?
}

///|
pub fn KeyContext::new() -> KeyContext {
  { current_key: None, }
}

///|
/// StreamMap.processElement projection: OUT = f(IN.value), timestamp kept.
pub fn[IN, OUT] stream_map(
  records : Array[StreamRecord[IN]],
  f : (IN) -> OUT,
) -> Array[StreamRecord[OUT]] {
  let out : Array[StreamRecord[OUT]] = []
  for rec in records {
    out.push({ value: f(rec.value), timestamp: rec.timestamp, })
  }
  out
}

///|
/// StreamFilter.processElement projection: element passes when f(value) is
/// true (pass-through record, not a copy).
pub fn[T] stream_filter(
  records : Array[StreamRecord[T]],
  f : (T) -> Bool,
) -> Array[StreamRecord[T]] {
  let out : Array[StreamRecord[T]] = []
  for rec in records {
    if f(rec.value) {
      out.push(rec)
    }
  }
  out
}

///|
/// StreamFlatMap.processElement projection: each input may emit 0..N records
/// (Collector contract), all with the input record's timestamp.
pub fn[IN, OUT] stream_flat_map(
  records : Array[StreamRecord[IN]],
  f : (IN) -> Array[OUT],
) -> Array[StreamRecord[OUT]] {
  let out : Array[StreamRecord[OUT]] = []
  for rec in records {
    for value in f(rec.value) {
      out.push({ value, timestamp: rec.timestamp, })
    }
  }
  out
}

///|
/// StreamReduceOperator.processElement projection (LAST-VALUE-WINS
/// final-value semantics, WI11 D1=(a): every input element emits the current
/// running reduction for its key — output is NOT append-only and NOT a
/// retract stream; downstream must treat the latest value per key as current).
/// state is the keyed running values map, returned as a new map (pure step).
pub fn[T] reduce_step(
  state : Map[String, T],
  key : String?,
  rec : StreamRecord[T],
  f : (T, T) -> T,
) -> (Map[String, T], StreamRecord[T]) raise OpError {
  let key = match key {
    Some(k) => k
    None =>
      raise EReduceRequiresKeyContext(
        "StreamReduceOperator requires key context. Ensure the stream is keyed via keyBy() before applying reduce.",
      )
  }
  let out : Array[(String, T)] = []
  for pair in state {
    if pair.0 != key {
      out.push(pair)
    }
  }
  match state.get(key) {
    Some(current) => {
      // current value exists → reduced = f(current, value); emit reduced with
      // the element's timestamp (upstream emits new StreamRecord(reduced, ts))
      let reduced = f(current, rec.value)
      out.push((key, reduced))
      (Map(out), { value: reduced, timestamp: rec.timestamp, })
    }
    None => {
      // first value for the key → put + emit the element itself
      out.push((key, rec.value))
      (Map(out), rec)
    }
  }
}

///|
/// StreamUnionOperator projection: multi-input pass-through preserving input
/// order (union inputs keep their declaration order — the semantic edge order
/// carried by GraphNode.inputs).
pub fn[T] stream_union(
  inputs : Array[Array[StreamRecord[T]]],
) -> Array[StreamRecord[T]] {
  let out : Array[StreamRecord[T]] = []
  for part in inputs {
    for rec in part {
      out.push(rec)
    }
  }
  out
}

///|
/// TimeWindow — pure window data type (upstream windowing/windows/TimeWindow).
pub(all) struct TimeWindow {
  mut start : Int64
  mut end_ : Int64
}

///|
/// maxTimestamp = end - 1 (upstream contract: windows are [start, end)).
pub fn TimeWindow::max_timestamp(self : TimeWindow) -> Int64 {
  self.end_ - 1L
}

///|
/// Intersecting windows share at least one millisecond.
pub fn TimeWindow::intersects(self : TimeWindow, other : TimeWindow) -> Bool {
  self.start <= other.end_ - 1L && other.start <= self.end_ - 1L
}

///|
/// cover = union of two intersecting windows (merging semantics base).
pub fn TimeWindow::cover(self : TimeWindow, other : TimeWindow) -> TimeWindow {
  let start = if self.start < other.start { self.start } else { other.start }
  let end_ = if self.end_ > other.end_ { self.end_ } else { other.end_ }
  { start, end_, }
}

///|
/// GlobalWindow — the never-expiring window (maxTimestamp = Long.MAX_VALUE).
pub(all) struct GlobalWindow {
  mut marker : Unit
}

///|
pub fn GlobalWindow::new() -> GlobalWindow {
  { marker: (), }
}

///|
pub fn GlobalWindow::max_timestamp() -> Int64 {
  9223372036854775807L
}
