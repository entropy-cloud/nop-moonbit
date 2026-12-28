/// WI4 evidence: SharedBuffer explicit projection + capability boundary.

///|
fn cep_msg(body : () -> Unit raise CepError) -> String {
  try {
    body()
    "ok"
  } catch {
    e =>
      match e {
        EMalformedPattern(_) => "EMalformedPattern"
        EDeweyOverflow(m) => "EDeweyOverflow:\{m}"
        ESkipToMissingElement(_) => "ESkipToMissingElement"
        ESkipNoMatch(_) => "ESkipNoMatch"
        ENoSkipUnsupported(_) => "ENoSkipUnsupported"
        ELockOverRelease(m) => m
        ECepRocksdbUnavailable(m) => m
      }
  }
}

///|
test "Lockable lock/release reference counting + over-release typed fail" {
  let l : Lockable[Int32] = Lockable::new(7, 2)
  l.lock()
  assert_eq(l.ref_counter, 3)
  let done1 = l.release()
  assert_eq(done1, false)
  let done2 = l.release()
  assert_eq(done2, false)
  // the third release removes the last lock (upstream returns old == 1)
  let done3 = l.release()
  assert_eq(done3, true)
  // over-release path via Lockable directly
  let v = DeweyNumber::new(1)
  let l0 : Lockable[SharedBufferEdge] = Lockable::new(
    { target: None, version: v, },
    0,
  )
  assert_eq(
    cep_msg(fn() raise CepError { l0.release() |> ignore }),
    "Lockable over-release: refCounter went negative",
  )
  // counter was reset to 0 by the guard (upstream refCounter.set(0))
  assert_eq(l0.ref_counter, 0)
}

///|
test "release_or_detach detaches at zero counter" {
  let l : Lockable[String] = Lockable::new("x", 0)
  // already-zero → detach-complete without touching the counter below zero
  assert_eq(l.release_or_detach(), true)
  assert_eq(l.ref_counter, 0)
  let l2 : Lockable[String] = Lockable::new("y", 1)
  assert_eq(l2.release_or_detach(), true)
}

///|
test "SharedBufferNode edge list + explicit put/register_event face" {
  let buf = SharedBufferEntry::new()
  let v1 = DeweyNumber::new(1)
  let v2 = DeweyNumber::new(1).add_stage()
  let e1 = buf.register_event(10L)
  let e2 = buf.register_event(20L)
  assert_eq(e1.id, 0)
  assert_eq(e2.id, 1)
  let n1 = buf.put("start", e1, None, v1)
  let n2 = buf.put("middle", e2, Some(n1), v2)
  assert_eq(n2.state_name, "middle")
  // node entry exists with one edge back to n1
  let lock = buf.nodes.get(node_id_key(n2)).unwrap()
  assert_eq(lock.element.edges.length(), 1)
  assert_eq(lock.element.edges[0].element.target.unwrap().state_name, "start")
  // event lock was taken on first creation of the entry
  assert_eq(buf.event_locks.get(event_key(e2)).unwrap(), 1)
  // lockNode takes a reference on an existing entry
  buf.lock_node(n2, v2)
  assert_eq(lock.ref_counter, 1)
  let detached = buf.release_node(n2, v2)
  assert_eq(detached, true)
}

///|
test "SharedBufferAccessor scope regimes: legacy close flushes, keyed close no-op" {
  let buf = SharedBufferEntry::new()
  let legacy = SharedBufferAccessor::new(buf, None)
  assert_eq(legacy.close(), true)
  assert_eq(legacy.cache_flushed, true)
  let keyed = SharedBufferAccessor::new(buf, Some("k1"))
  assert_eq(keyed.close(), false)
  assert_eq(keyed.cache_flushed, false)
}

///|
test "CEP × RocksDB unavailable: fail-closed backend check (Memory only)" {
  // registered capability boundary (upstream SharedBuffer.java:50,167-171)
  check_cep_state_backend("memory") catch {
    _ => fail("memory backend must pass")
  }
  assert_eq(
    cep_msg(fn() raise CepError { check_cep_state_backend("rocksdb") }),
    "CEP state backend 'rocksdb' is unavailable: SharedBuffer node/edge structures are Java-serialized (not JSON-serializable) — Memory backend only (upstream SharedBuffer.java:50,167-171).",
  )
}
