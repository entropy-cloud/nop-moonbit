/// AfterMatchSkipStrategy family — projection of upstream
/// nfa/aftermatch/ 8 classes: AfterMatchSkipStrategy (base + prune),
/// NoSkip, SkipPastLast, SkipToNext, SkipRelativeToWholeMatch (shared base
/// shape), SkipToFirst/SkipToLast (SkipToElementStrategy + throw-on-miss).

///|
#derive(Eq, Debug)
pub(all) enum SkipKind {
  NoSkip
  SkipPastLast
  SkipToNext
  SkipToFirst
  SkipToLast
}

///|
pub(all) struct AfterMatchSkipStrategy {
  kind : SkipKind
  /// pattern name for SkipToFirst/SkipToLast
  pattern_name : String
  /// SkipToElementStrategy.throwExceptionOnMiss
  should_throw_on_miss : Bool
}

///|
pub fn no_skip() -> AfterMatchSkipStrategy {
  { kind: NoSkip, pattern_name: "", should_throw_on_miss: false, }
}

///|
pub fn skip_past_last_event() -> AfterMatchSkipStrategy {
  { kind: SkipPastLast, pattern_name: "", should_throw_on_miss: false, }
}

///|
pub fn skip_to_next() -> AfterMatchSkipStrategy {
  { kind: SkipToNext, pattern_name: "", should_throw_on_miss: false, }
}

///|
pub fn skip_to_first(pattern_name : String) -> AfterMatchSkipStrategy {
  { kind: SkipToFirst, pattern_name, should_throw_on_miss: false, }
}

///|
pub fn skip_to_last(pattern_name : String) -> AfterMatchSkipStrategy {
  { kind: SkipToLast, pattern_name, should_throw_on_miss: false, }
}

///|
/// throwExceptionOnMiss projection: enables typed fail on missing pattern
/// name in the match (None pattern name = ERR_STREAM_NULL_NAME typed fail).
pub fn AfterMatchSkipStrategy::throw_exception_on_miss(
  self : AfterMatchSkipStrategy,
) -> AfterMatchSkipStrategy raise CepError {
  if self.pattern_name.is_empty() {
    raise ESkipToMissingElement("pattern name must not be null")
  }
  {
    kind: self.kind,
    pattern_name: self.pattern_name,
    should_throw_on_miss: true,
  }
}

///|
pub fn AfterMatchSkipStrategy::is_skip_strategy(
  self : AfterMatchSkipStrategy,
) -> Bool {
  self.kind != NoSkip
}

///|
pub fn AfterMatchSkipStrategy::get_pattern_name(
  self : AfterMatchSkipStrategy,
) -> String? {
  if self.kind == SkipToFirst || self.kind == SkipToLast {
    Some(self.pattern_name)
  } else {
    None
  }
}

///|
fn should_prune(
  self : AfterMatchSkipStrategy,
  start : EventId,
  pruning : EventId,
) -> Bool {
  if self.kind == SkipPastLast || self.kind == SkipToNext {
    // SkipRelativeToWholeMatchStrategy: start ≤ pruning
    start.compare(pruning) <= 0
  } else {
    // SkipToElementStrategy: start < pruning
    start.compare(pruning) < 0
  }
}

///|
/// getPruningId projection: SkipPastLast takes the max of each pattern's
/// last event; SkipToNext the min of first events; SkipToFirst/Last the
/// max of the named pattern's first/last event (with throw-on-miss guards).
fn AfterMatchSkipStrategy::get_pruning_id(
  self : AfterMatchSkipStrategy,
  match_map : Map[String, Array[EventId]],
) -> EventId? raise CepError {
  match self.kind {
    NoSkip =>
      raise ENoSkipUnsupported(
        "NoSkipStrategy.getPruningId should never be called. Please file a bug.",
      )
    SkipPastLast => {
      let mut pruning : EventId? = None
      for _, list in match_map {
        if list.length() == 0 {
          continue
        }
        pruning = event_max(pruning, Some(list[list.length() - 1]))
      }
      pruning
    }
    SkipToNext => {
      let mut pruning : EventId? = None
      for _, list in match_map {
        if list.length() == 0 {
          continue
        }
        pruning = event_min(pruning, Some(list[0]))
      }
      pruning
    }
    SkipToFirst | SkipToLast => {
      let mut pruning : EventId? = None
      let named = match match_map.get(self.pattern_name) {
        Some(list) if list.length() > 0 => {
          let idx = if self.kind == SkipToFirst { 0 } else { list.length() - 1 }
          pruning = event_max(pruning, Some(list[idx]))
          true
        }
        _ => false
      }
      if !named && self.should_throw_on_miss {
        raise ESkipToMissingElement(
          "No event mapped to pattern name \{self.pattern_name}",
        )
      }
      if self.should_throw_on_miss && named {
        // start-event guard: pruning equal to the match start = no matches
        let mut min_id : EventId? = None
        for _, list in match_map {
          for e in list {
            min_id = event_min(min_id, Some(e))
          }
        }
        match (pruning, min_id) {
          (Some(p), Some(m)) =>
            if p.compare(m) == 0 {
              raise ESkipNoMatch(
                "Skip strategy pruned all matches for \{self.pattern_name}",
              )
            }
          _ => ()
        }
      }
      pruning
    }
  }
}

///|
/// prune: discard partial/completed matches whose start event predates the
/// pruning event (release their buffer entries).
pub fn AfterMatchSkipStrategy::prune(
  self : AfterMatchSkipStrategy,
  matches_to_prune : Array[ComputationState],
  matched_result : Array[Map[String, Array[EventId]]],
  buffer : SharedBuffer,
) -> Unit raise CepError {
  if !self.is_skip_strategy() {
    return
  }
  let mut pruning : EventId? = None
  for m in matched_result {
    let p = self.get_pruning_id(m)
    pruning = event_max(pruning, p)
  }
  match pruning {
    None => ()
    Some(pruning_id) => {
      let keep : Array[ComputationState] = []
      for cs in matches_to_prune {
        match cs.start_event_id {
          Some(start) =>
            if should_prune(self, start, pruning_id) {
              buffer.release_node(cs.previous_buffer_entry, cs.version)
            } else {
              keep.push(cs)
            }
          None => keep.push(cs)
        }
      }
      matches_to_prune.clear()
      for cs in keep {
        matches_to_prune.push(cs)
      }
    }
  }
}
