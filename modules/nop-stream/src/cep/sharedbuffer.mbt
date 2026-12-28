/// SharedBuffer explicit projection (WI4 Closed Adjudication DELTA ③):
/// upstream nop-stream-cep/.../nfa/sharedbuffer/{SharedBuffer,
/// SharedBufferAccessor,SharedBufferNode,SharedBufferEdge,EventId,NodeId,
/// Lockable}.java @ pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 (READ-ONLY).
///
/// The nfa.mbt simplified face stays untouched; this file carries the
/// explicit class-by-class projection: Lockable<T> reference counter
/// (upstream Lockable.java — release()/releaseOrDetach() with the
/// over-release guard), SharedBufferNode (edge list of Lockable edges,
/// upstream SharedBufferNode.java), SharedBufferAccessor (scope regime:
/// null scope = legacy shared regime flushed on close, keyed scope =
/// write-through no-op close — upstream SharedBuffer.java class doc) and
/// the entry registry (upstream SharedBuffer.put/accessor face).
///
/// CEP × RocksDB capability boundary (upstream SharedBuffer.java:50,167-171:
/// the Lockable value graphs are Java-serialized into byte[] and embedded in
/// the JSON snapshot — not JSON-serializable → Memory backend only). The
/// comment-level registration in this package's header and the README is
/// upgraded here to a TEST-VISIBLE fail-closed check
/// (`check_cep_state_backend`) per WI4 Closed Adjudication (c).

///|
/// Lockable<T> — reference-counted element wrapper (upstream Lockable.java).
pub(all) struct Lockable[T] {
  mut ref_counter : Int32
  element : T
}

///|
pub fn[T] Lockable::new(element : T, ref_counter : Int32) -> Lockable[T] {
  { ref_counter, element, }
}

///|
/// lock(): increment the reference counter (upstream Lockable.lock()).
pub fn[T] Lockable::lock(self : Lockable[T]) -> Unit {
  self.ref_counter = self.ref_counter + 1
}

///|
/// release(): decrement the counter; over-release is a typed fail (upstream
/// throws StreamRuntimeException when the counter would go negative).
/// Returns true when no more locks remain (upstream: old == 1).
pub fn[T] Lockable::release(self : Lockable[T]) -> Bool raise CepError {
  if self.ref_counter <= 0 {
    self.ref_counter = 0
    raise ELockOverRelease("Lockable over-release: refCounter went negative")
  }
  let old = self.ref_counter
  self.ref_counter = old - 1
  old == 1
}

///|
/// release_or_detach(): release if locked, report detach-complete when the
/// counter is already 0 (upstream Lockable.releaseOrDetach()).
pub fn[T] Lockable::release_or_detach(
  self : Lockable[T],
) -> Bool raise CepError {
  if self.ref_counter < 0 {
    self.ref_counter = 0
    raise ELockOverRelease("Lockable over-release: refCounter went negative")
  }
  if self.ref_counter == 0 {
    return true
  }
  let old = self.ref_counter
  self.ref_counter = old - 1
  old == 1
}

///|
/// SharedBufferNode — edge list entry (upstream SharedBufferNode.java: each
/// edge is held in a Lockable wrapper created at ref-counter 0).
pub(all) struct SharedBufferNode {
  mut edges : Array[Lockable[SharedBufferEdge]]
}

///|
pub fn SharedBufferNode::new() -> SharedBufferNode {
  { edges: [], }
}

///|
pub fn SharedBufferNode::add_edge(
  self : SharedBufferNode,
  edge : SharedBufferEdge,
) -> Unit {
  self.edges.push(Lockable::new(edge, 0))
}

///|
fn node_id_key(n : NodeId) -> String {
  n.state_name +
  "\u{1}" +
  n.event.id.to_string() +
  "\u{1}" +
  n.event.timestamp.to_string()
}

///|
/// SharedBufferEntry — explicit SharedBuffer registry projection: entries are
/// Lockable<SharedBufferNode> keyed by NodeId; event locks mirror the
/// upstream lockEvent counter (SharedBuffer.java put/accessor face).
pub(all) struct SharedBufferEntry {
  mut nodes : Map[String, Lockable[SharedBufferNode]]
  /// event id key → event lock counter (upstream lockEvent)
  mut event_locks : Map[String, Int32]
  /// registered events by id key (upstream events MapState face, in-memory)
  mut events : Map[String, EventId]
  mut next_event_id : Int32
}

///|
pub fn SharedBufferEntry::new() -> SharedBufferEntry {
  { nodes: Map([]), event_locks: Map([]), events: Map([]), next_event_id: 0, }
}

///|
fn event_key(e : EventId) -> String {
  e.id.to_string() + "\u{1}" + e.timestamp.to_string()
}

///|
/// registerEvent: mint the next event id at the given timestamp (upstream
/// SharedBuffer.registerEvent — ids increase monotonically per buffer).
pub fn SharedBufferEntry::register_event(
  self : SharedBufferEntry,
  timestamp : Int64,
) -> EventId {
  let id = self.next_event_id
  self.next_event_id = id + 1
  let e : EventId = { id, timestamp, }
  self.events.set(event_key(e), e)
  e
}

///|
fn SharedBufferEntry::lock_event(self : SharedBufferEntry, e : EventId) -> Unit {
  let k = event_key(e)
  self.event_locks.set(k, self.event_locks.get(k).unwrap_or(0) + 1)
}

///|
/// SharedBufferAccessor.put projection: link the event into the state under
/// its predecessor (locking the predecessor and the event on first creation
/// — upstream SharedBufferAccessor.put).
pub fn SharedBufferEntry::put(
  self : SharedBufferEntry,
  state_name : String,
  event_id : EventId,
  previous : NodeId?,
  version : DeweyNumber,
) -> NodeId raise CepError {
  match previous {
    Some(p) => self.lock_node(p, version)
    None => ()
  }
  let node : NodeId = { state_name, event: event_id, }
  let k = node_id_key(node)
  match self.nodes.get(k) {
    Some(_) => ()
    None => {
      self.nodes.set(k, Lockable::new(SharedBufferNode::new(), 0))
      self.lock_event(event_id)
    }
  }
  self.nodes.get(k).unwrap().element.add_edge({ target: previous, version, })
  node
}

///|
/// lockNode: lock the node entry and its event (upstream
/// SharedBufferAccessor.lockNode — version-compat guard mirrored from the
/// simplified face: the edge version must be compatible).
pub fn SharedBufferEntry::lock_node(
  self : SharedBufferEntry,
  n : NodeId,
  version : DeweyNumber,
) -> Unit raise CepError {
  let k = node_id_key(n)
  match self.nodes.get(k) {
    Some(l) => {
      for edge_lock in l.element.edges {
        if !version.is_compatible_with(edge_lock.element.version) {
          raise EDeweyOverflow(
            "lockNode: incompatible version for state \{n.state_name}",
          )
        }
      }
      l.lock()
      self.lock_event(n.event)
    }
    None => ()
  }
}

///|
/// releaseNode: reference-count decrement; removing the last lock reports
/// detach (structural GC = host; the upstream prune needs the serialized
/// state backend face).
pub fn SharedBufferEntry::release_node(
  self : SharedBufferEntry,
  n : NodeId,
  version : DeweyNumber,
) -> Bool raise CepError {
  ignore(version)
  let k = node_id_key(n)
  match self.nodes.get(k) {
    Some(l) => l.release_or_detach()
    None => true
  }
}

///|
/// SharedBufferAccessor — the two access regimes of upstream SharedBuffer
/// (class doc): scope = None selects the legacy unshared regime whose shared
/// caches are flushed on close(); a keyed scope makes every mutation
/// write-through so close() is a no-op.
pub(all) struct SharedBufferAccessor {
  buf : SharedBufferEntry
  scope : String?
  /// legacy regime: set by close() (flushCache projection)
  mut cache_flushed : Bool
}

///|
pub fn SharedBufferAccessor::new(
  buf : SharedBufferEntry,
  scope : String?,
) -> SharedBufferAccessor {
  { buf, scope, cache_flushed: false, }
}

///|
/// close(): flush the shared caches in the legacy regime; no-op under a
/// keyed scope (upstream getAccessor/close contract).
pub fn SharedBufferAccessor::close(self : SharedBufferAccessor) -> Bool {
  match self.scope {
    None => {
      self.cache_flushed = true
      true
    }
    Some(_) => false
  }
}

///|
/// CEP × RocksDB capability boundary — fail-closed, test-visible (WI4 Closed
/// Adjudication (c)). Upstream SharedBuffer.java:50,167-171 registers the
/// limitation: the Lockable value graphs (user events + node/edge structures)
/// are Java-serialized into byte[] and embedded in the JSON snapshot — the
/// state is NOT JSON-serializable, so the RocksDB (JSON-keyed) backend cannot
/// host CEP state; production CEP is Memory-backend only. "memory" passes;
/// every other backend fails with ECepRocksdbUnavailable.
pub fn check_cep_state_backend(backend : String) -> Unit raise CepError {
  if backend != "memory" {
    raise ECepRocksdbUnavailable(
      "CEP state backend '\{backend}' is unavailable: SharedBuffer node/edge structures are Java-serialized (not JSON-serializable) — Memory backend only (upstream SharedBuffer.java:50,167-171).",
    )
  }
}
