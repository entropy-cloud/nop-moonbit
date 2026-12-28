/// NFA matching semantics — projection of upstream
/// nop-stream-cep/.../nfa/ (NFA.java 1153L, NFAState, ComputationState,
/// State, StateTransition, StateTransitionAction, DeweyNumber) and
/// nfa/sharedbuffer/ (SharedBuffer/Accessor/Node/Edge/EventId/NodeId/Lockable).
/// The single-event step (decision graph over TAKE/IGNORE/PROCEED edges,
/// Dewey version budgets, start-state version increase) is a pure function
/// over an in-memory shared buffer. advanceTime / timeout handling =
/// host-bound (timers excluded by adjudication).

///|
/// DeweyNumber — pattern-path versioning (upstream DeweyNumber.java):
/// compatible iff this contains other as a prefix or they differ only in the
/// last digit with this ≥ other.
pub(all) struct DeweyNumber {
  digits : Array[Int32]
}

///|
pub fn DeweyNumber::new(start : Int32) -> DeweyNumber {
  { digits: [start], }
}

///|
pub fn DeweyNumber::copy_of(other : DeweyNumber) -> DeweyNumber {
  let out : Array[Int32] = []
  for d in other.digits {
    out.push(d)
  }
  { digits: out, }
}

///|
pub fn DeweyNumber::length(self : DeweyNumber) -> Int32 {
  self.digits.length()
}

///|
pub fn DeweyNumber::get_run(self : DeweyNumber) -> Int32 {
  self.digits[0]
}

///|
pub fn DeweyNumber::is_compatible_with(
  self : DeweyNumber,
  other : DeweyNumber,
) -> Bool {
  if self.length() > other.length() {
    // prefix case
    for i in 0..<other.length() {
      if other.digits[i] != self.digits[i] {
        return false
      }
    }
    true
  } else if self.length() == other.length() {
    let last = self.length() - 1
    for i in 0..<last {
      if other.digits[i] != self.digits[i] {
        return false
      }
    }
    self.digits[last] >= other.digits[last]
  } else {
    false
  }
}

///|
/// increase(): last digit + times (Int overflow = typed fail, upstream
/// StreamException "DeweyNumber overflow")
pub fn DeweyNumber::increase(
  self : DeweyNumber,
  times : Int32,
) -> DeweyNumber raise CepError {
  let out : Array[Int32] = []
  for d in self.digits {
    out.push(d)
  }
  let last = out.length() - 1
  let sum = out[last] + times
  if sum < out[last] && times > 0 {
    raise EDeweyOverflow("DeweyNumber overflow: \{out[last]} + \{times}")
  }
  out[last] = sum
  { digits: out, }
}

///|
pub fn DeweyNumber::increase_one(
  self : DeweyNumber,
) -> DeweyNumber raise CepError {
  self.increase(1)
}

///|
/// addStage(): append a 0 as the new last digit
pub fn DeweyNumber::add_stage(self : DeweyNumber) -> DeweyNumber {
  let out : Array[Int32] = []
  for d in self.digits {
    out.push(d)
  }
  out.push(0)
  { digits: out, }
}

///|
pub fn DeweyNumber::to_string(self : DeweyNumber) -> String {
  let buf = StringBuilder()
  for i, d in self.digits {
    if i > 0 {
      buf.write_char('.')
    }
    buf.write_string(d.to_string())
  }
  buf.to_string()
}

///|
pub fn dewey_from_string(s : String) -> DeweyNumber raise CepError {
  let digits : Array[Int32] = []
  let mut current = 0
  let mut has = false
  let mut neg = false
  for ch in s {
    let c = ch.to_int()
    if c == 46 {
      if !has {
        raise EDeweyOverflow("Failed to parse \{s} as a Dewey number")
      }
      digits.push(if neg { -current } else { current })
      current = 0
      has = false
      neg = false
    } else if c == 45 {
      neg = true
    } else if c >= 48 && c <= 57 {
      current = current * 10 + (c - 48)
      has = true
    } else {
      raise EDeweyOverflow("Failed to parse \{s} as a Dewey number")
    }
  }
  if !has {
    raise EDeweyOverflow("Failed to parse \{s} as a Dewey number")
  }
  digits.push(if neg { -current } else { current })
  { digits, }
}

///|
/// EventId — (id, timestamp) identity of a buffered event; ordering is
/// timestamp-then-id (upstream compareTo drives skip-strategy pruning).
pub(all) struct EventId {
  id : Int32
  timestamp : Int64
}

///|
pub fn EventId::compare(self : EventId, other : EventId) -> Int32 {
  if self.timestamp != other.timestamp {
    if self.timestamp < other.timestamp {
      return -1
    }
    return 1
  }
  if self.id < other.id {
    -1
  } else if self.id > other.id {
    1
  } else {
    0
  }
}

///|
pub fn event_max(a : EventId?, b : EventId?) -> EventId? {
  match (a, b) {
    (None, _) => b
    (_, None) => a
    (Some(x), Some(y)) => if x.compare(y) >= 0 { Some(x) } else { Some(y) }
  }
}

///|
pub fn event_min(a : EventId?, b : EventId?) -> EventId? {
  match (a, b) {
    (None, _) => b
    (_, None) => a
    (Some(x), Some(y)) => if x.compare(y) <= 0 { Some(x) } else { Some(y) }
  }
}

///|
/// NodeId — (pattern state name, event) buffer entry identity.
pub(all) struct NodeId {
  state_name : String
  event : EventId
}

///|
/// SharedBufferEdge — link to the predecessor entry + its version.
pub(all) struct SharedBufferEdge {
  target : NodeId?
  version : DeweyNumber
}

///|
/// SharedBuffer — pure in-memory projection of upstream SharedBuffer +
/// SharedBufferAccessor + Lockable + SharedBufferNode/Edge. Upstream carries
/// the registered survey §6 limitation (not JSON-serializable → CEP×RocksDB
/// unusable); this projection is in-memory pure and the limitation is noted
/// in the README degradation table.
pub(all) struct SharedBuffer {
  /// node → outgoing edges (predecessor links)
  mut entries : Map[String, Array[SharedBufferEdge]]
  /// reference counters (lockable face)
  mut locks : Map[String, Int32]
}

///|
fn node_key(n : NodeId) -> String {
  n.state_name +
  "\u{1}" +
  n.event.id.to_string() +
  "\u{1}" +
  n.event.timestamp.to_string()
}

///|
pub fn SharedBuffer::new() -> SharedBuffer {
  { entries: Map([]), locks: Map([]), }
}

///|
/// put(state, event, predecessor, version): insert the event as the new
/// buffer entry for the state, linked to the predecessor.
pub fn SharedBuffer::put(
  self : SharedBuffer,
  state : String,
  event : EventId,
  predecessor : NodeId?,
  version : DeweyNumber,
) -> NodeId {
  let node : NodeId = { state_name: state, event, }
  let key = node_key(node)
  let existing : Array[SharedBufferEdge] = match self.entries.get(key) {
    Some(l) => l
    None => []
  }
  existing.push({ target: predecessor, version, })
  self.entries.set(key, existing)
  if predecessor is Some(p) {
    let pk = node_key(p)
    self.locks.set(pk, self.locks.get(pk).unwrap_or(0) + 1)
  }
  node
}

///|
pub fn SharedBuffer::lock_node(self : SharedBuffer, n : NodeId?) -> Unit {
  match n {
    Some(p) => {
      let pk = node_key(p)
      self.locks.set(pk, self.locks.get(pk).unwrap_or(0) + 1)
    }
    None => ()
  }
}

///|
/// release_node: reference-count decrement only. Upstream prunes unreferenced
/// entries from its Guava-cache-backed store; this projection keeps the
/// in-memory entry set intact for the lifetime of the buffer (structural GC =
/// host concern; the survey §6 serialization limitation note applies).
pub fn SharedBuffer::release_node(
  self : SharedBuffer,
  n : NodeId?,
  version : DeweyNumber,
) -> Unit {
  match n {
    Some(p) => {
      let pk = node_key(p)
      let remaining = self.locks.get(pk).unwrap_or(1) - 1
      if remaining <= 0 {
        self.locks.remove(pk)
      } else {
        self.locks.set(pk, remaining)
      }
    }
    None => ()
  }
  ignore(version)
}

///|
/// extractPatterns: all complete paths ending at `start` (DFS from the entry
/// backwards through predecessor edges), each path keyed by state name.
pub fn SharedBuffer::extract_patterns(
  self : SharedBuffer,
  start : NodeId?,
  version : DeweyNumber,
) -> Array[Map[String, Array[EventId]]] {
  let results : Array[Map[String, Array[EventId]]] = []
  match start {
    None => ()
    Some(s) => {
      let path : Array[(String, EventId)] = []
      self.dfs(s, version, path, results)
    }
  }
  results
}

///|
fn SharedBuffer::dfs(
  self : SharedBuffer,
  node : NodeId,
  version : DeweyNumber,
  path : Array[(String, EventId)],
  results : Array[Map[String, Array[EventId]]],
) -> Unit {
  let key = node_key(node)
  let current : Array[(String, EventId)] = []
  for p in path {
    current.push(p)
  }
  current.push((node.state_name, node.event))
  let edges : Array[SharedBufferEdge] = match self.entries.get(key) {
    Some(l) => l
    None => []
  }
  if edges.is_empty() {
    // complete path (root entry) → emit as a pattern map
    let out : Map[String, Array[EventId]] = Map([])
    for pair in current {
      match out.get(pair.0) {
        Some(list) => list.push(pair.1)
        None => out.set(pair.0, [pair.1])
      }
    }
    results.push(out)
    return
  }
  for e in edges {
    if !version.is_compatible_with(e.version) {
      continue
    }
    match e.target {
      Some(t) => self.dfs(t, e.version, current, results)
      None => {
        let out : Map[String, Array[EventId]] = Map([])
        for pair in current {
          match out.get(pair.0) {
            Some(list) => list.push(pair.1)
            None => out.set(pair.0, [pair.1])
          }
        }
        results.push(out)
      }
    }
  }
}

///|
/// materializeMatch: pattern-name → event payloads (payload = event id here;
/// the typed payload materialization is host-bound).
pub fn materialize_match(
  pattern : Map[String, Array[EventId]],
) -> Map[String, Array[EventId]] {
  pattern
}

///|
/// StateTransitionAction — TAKE / IGNORE / PROCEED (epsilon).
#derive(Eq)
pub(all) enum StateTransitionAction {
  Take
  Ignore
  Proceed
}

///|
/// StateType (upstream State.StateType).
#derive(Eq)
pub(all) enum StateType {
  Start
  Normal
  Final
  Pending
  Stop
}

///|
/// StateTransition — (action, source, target, condition).
pub(all) struct StateTransition[T] {
  action : StateTransitionAction
  source_name : String
  target : String
  condition : Cond[T]?
}

///|
/// State — named NFA state with its outgoing transitions.
pub(all) struct State[T] {
  name : String
  mut state_type : StateType
  mut transitions : Array[StateTransition[T]]
}

///|
pub fn[T] State::new(name : String, ty : StateType) -> State[T] {
  { name, state_type: ty, transitions: [], }
}

///|
pub fn[T] State::is_final(self : State[T]) -> Bool {
  self.state_type == Final
}

///|
pub fn[T] State::is_start(self : State[T]) -> Bool {
  self.state_type == Start
}

///|
pub fn[T] State::is_stop(self : State[T]) -> Bool {
  self.state_type == Stop
}

///|
pub fn[T] State::add_take(
  self : State[T],
  target : String,
  c : Cond[T]?,
) -> Unit {
  self.transitions.push({
    action: Take,
    source_name: self.name,
    target,
    condition: c,
  })
}

///|
pub fn[T] State::add_ignore(
  self : State[T],
  target : String,
  c : Cond[T]?,
) -> Unit {
  self.transitions.push({
    action: Ignore,
    source_name: self.name,
    target,
    condition: c,
  })
}

///|
pub fn[T] State::add_proceed(
  self : State[T],
  target : String,
  c : Cond[T]?,
) -> Unit {
  self.transitions.push({
    action: Proceed,
    source_name: self.name,
    target,
    condition: c,
  })
}

///|
/// ComputationState — the per-path machine state (current state name,
/// Dewey version, start/previous timestamps, buffer entry, start event id).
pub(all) struct ComputationState {
  current_state_name : String
  version : DeweyNumber
  start_timestamp : Int64
  previous_timestamp : Int64
  previous_buffer_entry : NodeId?
  start_event_id : EventId?
}

///|
pub fn ComputationState::create_start_state(
  state : String,
  version : DeweyNumber,
) -> ComputationState {
  {
    current_state_name: state,
    version,
    start_timestamp: -1L,
    previous_timestamp: -1L,
    previous_buffer_entry: None,
    start_event_id: None,
  }
}

///|
pub fn ComputationState::create_state(
  current_state : String,
  previous_entry : NodeId?,
  version : DeweyNumber,
  start_timestamp : Int64,
  previous_timestamp : Int64,
  start_event_id : EventId?,
) -> ComputationState {
  {
    current_state_name: current_state,
    version,
    start_timestamp,
    previous_timestamp,
    previous_buffer_entry: previous_entry,
    start_event_id,
  }
}

///|
/// NFAState — partial + completed match queues + changed/new-start flags.
pub(all) struct NfaState {
  mut partial_matches : Array[ComputationState]
  mut completed_matches : Array[ComputationState]
  mut state_changed : Bool
  mut new_start_partial_match : Bool
}

///|
pub fn NfaState::new() -> NfaState {
  {
    partial_matches: [],
    completed_matches: [],
    state_changed: false,
    new_start_partial_match: false,
  }
}

///|
pub fn NfaState::reset_state_changed(self : NfaState) -> Unit {
  self.state_changed = false
}

///|
/// NFA — compiled state machine (states by name + window face). The runtime
/// context/timer faces (open/close/advanceTime) = host.
pub(all) struct Nfa[T] {
  mut states : Map[String, State[T]]
  window_time : Int64
  mut window_times : Map[String, Int64]
  handle_timeout : Bool
}

///|
pub fn[T] Nfa::new(
  valid_states : Array[State[T]],
  window_time : Int64,
  window_times : Map[String, Int64],
  handle_timeout : Bool,
) -> Nfa[T] {
  let by_name : Map[String, State[T]] = Map([])
  for s in valid_states {
    by_name.set(s.name, s)
  }
  { states: by_name, window_time, window_times, handle_timeout, }
}

///|
pub fn[T] Nfa::create_initial_nfa_state(self : Nfa[T]) -> NfaState {
  let st = NfaState::new()
  for _, s in self.states {
    if s.state_type == Start {
      st.partial_matches.push(
        ComputationState::create_start_state(s.name, DeweyNumber::new(0)),
      )
    }
  }
  st
}

///|
fn[T] state_of(nfa : Nfa[T], state_name : String) -> State[T]? {
  nfa.states.get(state_name)
}

///|
priv struct OutgoingEdges[T] {
  edges : Array[StateTransition[T]]
  mut total_take_branches : Int32
  mut total_ignore_branches : Int32
}

///|
fn[T] OutgoingEdges::add(
  self : OutgoingEdges[T],
  e : StateTransition[T],
) -> Unit {
  self.edges.push(e)
  match e.action {
    Take => self.total_take_branches += 1
    Ignore => self.total_ignore_branches += 1
    Proceed => ()
  }
}

///|
/// createDecisionGraph: walk the current state's PROCEED chain, collecting
/// all TAKE/IGNORE edges whose condition accepts the event.
fn[T] create_decision_graph(
  nfa : Nfa[T],
  current_state_name : String,
  event : T,
  matched : Array[T],
) -> OutgoingEdges[T] {
  let out : OutgoingEdges[T] = {
    edges: [],
    total_take_branches: 0,
    total_ignore_branches: 0,
  }
  let stack : Array[String] = [current_state_name]
  let visited : Map[String, Bool] = Map([])
  visited.set(current_state_name, true)
  while stack.length() > 0 {
    let name = stack[stack.length() - 1]
    let _ = stack.pop()
    let state = match state_of(nfa, name) {
      Some(s) => s
      None => continue
    }
    for t in state.transitions {
      if cond_filter(t.condition, event, matched) {
        match t.action {
          Proceed =>
            if !visited.contains(t.target) {
              visited.set(t.target, true)
              stack.push(t.target)
            }
          Take => out.add(t)
          Ignore => out.add(t)
        }
      }
    }
  }
  out
}

///|
fn[T] find_final_state_after_proceed(
  nfa : Nfa[T],
  state_name : String,
  event : T,
  matched : Array[T],
) -> String? {
  let stack : Array[String] = [state_name]
  let visited : Map[String, Bool] = Map([])
  while stack.length() > 0 {
    let name = stack[stack.length() - 1]
    let _ = stack.pop()
    if visited.contains(name) {
      continue
    }
    visited.set(name, true)
    let state = match state_of(nfa, name) {
      Some(s) => s
      None => continue
    }
    for t in state.transitions {
      if t.action == Proceed && cond_filter(t.condition, event, matched) {
        let target = match state_of(nfa, t.target) {
          Some(s) => s
          None => continue
        }
        if target.is_final() {
          return Some(t.target)
        }
        stack.push(t.target)
      }
    }
  }
  None
}

///|
/// calculateIncreasingSelfState (upstream): version increment for the
/// start-state re-add and self-ignore branches.
fn calculate_increasing_self_state(
  ignore_branches : Int32,
  take_branches : Int32,
) -> Int32 {
  if take_branches == 0 && ignore_branches == 0 {
    0
  } else {
    let take = if take_branches > 1 { take_branches } else { 1 }
    ignore_branches + take
  }
}

///|
/// Single-event step (upstream NFA.doProcess + computeNextStates +
/// handleTakeEdge/handleIgnoreEdge projection): advances all partial matches
/// for one (event, timestamp), collects completed matches and applies the
/// skip strategy pruning. Pure given the mutable buffers/state container.
pub fn[T] nfa_process(
  nfa : Nfa[T],
  nfa_state : NfaState,
  buffer : SharedBuffer,
  event : T,
  timestamp : Int64,
  event_id : EventId,
  skip : AfterMatchSkipStrategy,
) -> Array[Map[String, Array[EventId]]] raise CepError {
  let new_partial : Array[ComputationState] = []
  let potential : Array[ComputationState] = []
  let snapshot : Array[ComputationState] = []
  for cs in nfa_state.partial_matches {
    snapshot.push(cs)
  }
  for computation_state in snapshot {
    let matched : Array[T] = []
    let current_name = computation_state.current_state_name
    let current = match state_of(nfa, current_name) {
      Some(s) => s
      None => continue
    }
    let outgoing = create_decision_graph(nfa, current_name, event, matched)
    let take_branches_to_visit = if outgoing.total_take_branches - 1 > 0 {
      outgoing.total_take_branches - 1
    } else {
      0
    }
    let mut ignore_branches_to_visit = outgoing.total_ignore_branches
    let total_take_to_skip = if outgoing.total_take_branches - 1 > 0 {
      outgoing.total_take_branches - 1
    } else {
      0
    }
    let resulting : Array[ComputationState] = []
    for edge in outgoing.edges {
      match edge.action {
        Ignore =>
          // handleIgnoreEdge: only non-start states stay on their branch
          if !current.is_start() {
            let version = if edge.target == current_name {
              // stay in the same state (looping / singleton)
              let to_increase = calculate_increasing_self_state(
                outgoing.total_ignore_branches,
                outgoing.total_take_branches,
              )
              computation_state.version.increase(to_increase)
            } else {
              // IGNORE after PROCEED
              let v = computation_state.version
                .increase(total_take_to_skip + ignore_branches_to_visit)
                .add_stage()
              ignore_branches_to_visit -= 1
              v
            }
            resulting.push(
              ComputationState::create_state(
                edge.target,
                computation_state.previous_buffer_entry,
                version,
                computation_state.start_timestamp,
                computation_state.previous_timestamp,
                computation_state.start_event_id,
              ),
            )
            buffer.lock_node(computation_state.previous_buffer_entry)
          }
        Take => {
          // handleTakeEdge: put the event into the buffer, version budget
          let current_version = computation_state.version.increase(
            take_branches_to_visit,
          )
          let next_version = DeweyNumber::copy_of(current_version).add_stage()
          let new_entry = buffer.put(
            current_name,
            event_id,
            computation_state.previous_buffer_entry,
            current_version,
          )
          let (start_ts, start_eid) = if current.is_start() {
            (timestamp, Some(event_id))
          } else {
            (
              computation_state.start_timestamp,
              computation_state.start_event_id,
            )
          }
          resulting.push(
            ComputationState::create_state(
              edge.target,
              Some(new_entry),
              next_version,
              start_ts,
              timestamp,
              start_eid,
            ),
          )
          // optional target: PROCEED path to a final state emits too
          match
            find_final_state_after_proceed(nfa, edge.target, event, matched) {
            Some(final_name) =>
              resulting.push(
                ComputationState::create_state(
                  final_name,
                  Some(new_entry),
                  next_version,
                  start_ts,
                  timestamp,
                  start_eid,
                ),
              )
            None => ()
          }
        }
        Proceed => ()
      }
    }
    // start states re-add themselves with an increased version (event may
    // begin a new match)
    if current.is_start() {
      let total_branches = calculate_increasing_self_state(
        outgoing.total_ignore_branches,
        outgoing.total_take_branches,
      )
      let start_version = computation_state.version.increase(total_branches)
      resulting.push(
        ComputationState::create_start_state(current_name, start_version),
      )
    }
    // release the computation state's own buffer reference (consumed above)
    if computation_state.previous_buffer_entry is Some(_) {
      buffer.release_node(
        computation_state.previous_buffer_entry,
        computation_state.version,
      )
    }
    for next_state in resulting {
      let target = match state_of(nfa, next_state.current_state_name) {
        Some(s) => s
        None => continue
      }
      if target.is_final() {
        potential.push(next_state)
      } else if target.is_stop() {
        // stop state reached → discard the path (release its branch entry)
        if next_state.previous_buffer_entry is Some(_) {
          buffer.release_node(
            next_state.previous_buffer_entry,
            next_state.version,
          )
        }
      } else {
        if next_state.start_event_id is Some(_) &&
          next_state.start_timestamp >= 0L &&
          current.is_start() {
          nfa_state.new_start_partial_match = true
        }
        new_partial.push(next_state)
      }
    }
    if resulting.length() != 1 {
      nfa_state.state_changed = true
    } else {
      let only = resulting[0]
      let changed_name = only.current_state_name !=
        computation_state.current_state_name
      let changed_version = only.version.to_string() !=
        computation_state.version.to_string()
      if changed_name || changed_version {
        nfa_state.state_changed = true
      }
    }
  }
  nfa_state.partial_matches = new_partial
  for p in potential {
    nfa_state.completed_matches.push(p)
  }
  let result : Array[Map[String, Array[EventId]]] = []
  if potential.length() > 0 {
    nfa_state.state_changed = true
  }
  process_matches_according_to_skip_strategy(nfa_state, buffer, skip, result)
  result
}

///|
/// processMatchesAccordingToSkipStrategy (upstream): drain completed matches
/// while they are not later than the earliest partial, prune partials and
/// completed entries per strategy, materialize each match once.
fn process_matches_according_to_skip_strategy(
  nfa_state : NfaState,
  buffer : SharedBuffer,
  skip : AfterMatchSkipStrategy,
  result : Array[Map[String, Array[EventId]]],
) -> Unit raise CepError {
  let matched_ids : Map[String, Bool] = Map([])
  let keep : Array[ComputationState] = []
  for st in nfa_state.completed_matches {
    let key = st.current_state_name +
      "@" +
      st.version.to_string() +
      "@" +
      (match st.start_event_id {
        Some(e) => e.id.to_string() + ":" + e.timestamp.to_string()
        None => "none"
      })
    if matched_ids.contains(key) {
      buffer.release_node(st.previous_buffer_entry, st.version)
      continue
    }
    matched_ids.set(key, true)
    keep.push(st)
  }
  nfa_state.completed_matches = keep
  let remaining : Array[ComputationState] = []
  for earliest in nfa_state.completed_matches {
    if skip.is_skip_strategy() {
      // ordering guard: only process when no earlier partial is pending
      let mut has_earlier = false
      for pm in nfa_state.partial_matches {
        if is_earlier(pm, earliest) {
          has_earlier = true
        }
      }
      if has_earlier {
        remaining.push(earliest)
        continue
      }
    }
    let patterns = buffer.extract_patterns(
      earliest.previous_buffer_entry,
      earliest.version,
    )
    if patterns.is_empty() {
      buffer.release_node(earliest.previous_buffer_entry, earliest.version)
      continue
    }
    skip.prune(nfa_state.partial_matches, patterns, buffer)
    skip.prune(nfa_state.completed_matches, patterns, buffer)
    result.push(materialize_match(patterns[0]))
    buffer.release_node(earliest.previous_buffer_entry, earliest.version)
  }
  nfa_state.completed_matches = remaining
}

///|
fn is_earlier(a : ComputationState, b : ComputationState) -> Bool {
  let ta = match a.start_event_id {
    Some(e) => e.timestamp
    None => 9223372036854775807L
  }
  let tb = match b.start_event_id {
    Some(e) => e.timestamp
    None => 9223372036854775807L
  }
  if ta != tb {
    return ta < tb
  }
  let ia = match a.start_event_id {
    Some(e) => e.id
    None => 2147483647
  }
  let ib = match b.start_event_id {
    Some(e) => e.id
    None => 2147483647
  }
  ia < ib
}
