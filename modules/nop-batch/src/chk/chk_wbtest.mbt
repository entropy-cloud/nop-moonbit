///|
fn gate_kind(e : Error) -> String {
  match e {
    EKilledRestartForbidden(_) => "killed"
    EAlreadyCompleted(_) => "completed"
    ELiveLease(_) => "lease"
    _ => "other"
  }
}

///|
fn chk_kind(e : Error) -> String {
  match e {
    ERetrySignal(_) => "retry"
    ERecordFailed(_) => "failed"
    ELostFencing(_) => "fencing"
    _ => "other"
  }
}

///|
fn expect_gate_err(
  f : () -> Unit raise GateError,
  want : String,
) -> Unit raise Error {
  try {
    f()
    assert_true(false)
  } catch {
    e => assert_eq(gate_kind(e), want)
  }
}

///|
fn expect_chk_err(
  f : () -> Unit raise BatchChkError,
  want : String,
) -> Unit raise Error {
  try {
    f()
    assert_true(false)
  } catch {
    e => assert_eq(chk_kind(e), want)
  }
}

///|
/// 完成 chunk 的 checkpoint 计数含 STOP 终局 checkpoint（processChunk
/// :438-440 每 chunk + 任务终局 saveTaskState(false,null) 同形）。
fn fixture_store() -> InMemoryStateStore {
  InMemoryStateStore::new()
}

///|
test "state ladder: 7 codes strictly ordered (adjudication c)" {
  assert_eq(state_code(Created), 0)
  assert_eq(state_code(Running), 10)
  assert_eq(state_code(Suspended), 20)
  assert_eq(state_code(Completed), 30)
  assert_eq(state_code(Failed), 40)
  assert_eq(state_code(Cancelled), 50)
  assert_eq(state_code(Killed), 60)
  // 严格反查 + 非梯值拒绝
  assert_eq(state_from_code(0), Some(Created))
  assert_eq(state_from_code(60), Some(Killed))
  assert_eq(state_from_code(5), None)
  assert_eq(state_from_code(61), None)
  assert_eq(state_from_code(-1), None)
}

///|
test "derive_status matrix: null→COMPLETED / fail→FAILED / cancelReason ladder (adjudication c)" {
  assert_eq(derive_status(ENone), Completed)
  assert_eq(derive_status(EFail("boom")), Failed)
  assert_eq(derive_status(ECancel(Some("suspend"))), Suspended)
  assert_eq(derive_status(ECancel(Some("skip"))), Cancelled)
  assert_eq(derive_status(ECancel(Some("other"))), Killed)
  assert_eq(derive_status(ECancel(None)), Killed)
}

///|
test "new task row: completed_index=-1, counters zero, CREATED (adjudication c)" {
  let st = TaskState::new(sid="t1", worker_id="w1")
  assert_eq(st.completed_index, -1)
  assert_eq(st.complete_item_count, 0)
  assert_eq(st.skip_item_count, 0)
  assert_eq(st.process_item_count, 0)
  assert_eq(st.write_item_count, 0)
  assert_eq(st.retry_item_count, 0)
  assert_eq(st.load_retry_count, 0)
  assert_eq(st.load_skip_count, 0)
  assert_eq(st.exec_count, 0)
  assert_eq(st.status, Created)
  assert_false(st.lease_live)
  assert_false(st.recover_mode)
}

///|
test "start gate: KILLED reject / allowRestartIfKilled bypass (adjudication c)" {
  let st = TaskState::new()
  let killed = { ..st, status: Killed, }
  expect_gate_err(fn() raise GateError { start_gate(killed) }, "killed")
  start_gate(killed, allow_restart_if_killed=true)
}

///|
test "start gate: COMPLETED reject unless allowStartIfComplete (adjudication c)" {
  let st = TaskState::new()
  let done = { ..st, status: Completed, }
  expect_gate_err(fn() raise GateError { start_gate(done) }, "completed")
  start_gate(done, allow_start_if_complete=true)
}

///|
test "start gate: RUNNING + live lease of another worker reject (adjudication c)" {
  let st = TaskState::new()
  let running = { ..st, status: Running, }
  expect_gate_err(
    fn() raise GateError { start_gate(running, other_worker_lease_live=true) },
    "lease",
  )
  // 无活租约（stale）→ 可接管
  start_gate(running, other_worker_lease_live=false)
}

///|
test "is_live_lease: restartTime vs staleCutoff (adjudication c)" {
  assert_true(is_live_lease(1000, 2000))
  assert_false(is_live_lease(0, 200_000))
  assert_true(is_live_lease(190_000, 200_000))
  assert_true(is_live_lease(199_999, 200_000, stale_cutoff=60_000))
}

///|
test "conditional save: execCount fencing single-flight, zombie write dropped (adjudication c)" {
  let store = fixture_store()
  let st = TaskState::new(sid="t")
  // 首写（无持久行）接受
  assert_true(BatchStateStore::save_task_state(store, { ..st, exec_count: 1, }))
  // 单飞推进一格接受
  assert_true(BatchStateStore::save_task_state(store, { ..st, exec_count: 2, }))
  // 僵尸 token（陈旧 execCount=1）→ 条件 UPDATE rowsAffected=0 → false
  assert_false(
    BatchStateStore::save_task_state(store, { ..st, exec_count: 1, }),
  )
  // 现行 execCount 重写（非 +1 推进）→ false
  assert_false(
    BatchStateStore::save_task_state(store, { ..st, exec_count: 2, }),
  )
  // 前跳两格（跳过单飞序列）→ false
  assert_false(
    BatchStateStore::save_task_state(store, { ..st, exec_count: 4, }),
  )
  // 持久行仍为 execCount=2 版本
  assert_eq(
    BatchStateStore::load_task_state(store, sid="t").unwrap().exec_count,
    2,
  )
}

///|
test "load_task_state: absent sid → None, reload returns persisted row" {
  let store = fixture_store()
  assert_true(BatchStateStore::load_task_state(store, sid="nope") is None)
  let st = TaskState::new(sid="t2")
  let _ = BatchStateStore::save_task_state(store, st)
  let loaded = BatchStateStore::load_task_state(store, sid="t2").unwrap()
  assert_eq(loaded.sid, "t2")
  assert_eq(loaded.completed_index, -1)
}

///|
test "adjust_batch_size: ≤0 clamps to 1, jitter applied first (adjudication b)" {
  assert_eq(adjust_batch_size(10), 10)
  assert_eq(adjust_batch_size(0), 1)
  assert_eq(adjust_batch_size(-7), 1)
  assert_eq(adjust_batch_size(10, jitter=fn(x) { x * 2 }), 20)
  assert_eq(adjust_batch_size(10, jitter=fn(_x) { -3 }), 1)
}

///|
test "chunk loop happy path: per-chunk checkpoint asserted via store call count (adjudication b)" {
  let store = fixture_store()
  let chunks : Array[Array[Int32]] = [[1, 2], [3, 4], []]
  let st = chunk_loop(
    TaskState::new(sid="t"),
    store,
    reader=fn(i : Int32) { chunks[i] },
    consume=fn(_x : Int32) { () },
  )
  // 2 个完成 chunk + 1 次 STOP 终局 checkpoint = 3 次条件保存
  assert_eq(store.save_calls, 3)
  assert_eq(st.completed_index, 1)
  assert_eq(st.complete_item_count, 4)
  assert_eq(st.process_item_count, 4)
  assert_eq(st.write_item_count, 4)
  assert_eq(st.status, Completed)
  assert_eq(st.exec_count, 3)
  let persisted = BatchStateStore::load_task_state(store, sid="t").unwrap()
  assert_eq(persisted.status, Completed)
  assert_eq(persisted.completed_index, 1)
}

///|
test "skip policy: should_skip counts skip, not complete (adjudication b)" {
  let store = fixture_store()
  let chunks : Array[Array[Int32]] = [[1, 2, 3], []]
  let st = chunk_loop(
    TaskState::new(sid="t"),
    store,
    reader=fn(i : Int32) { chunks[i] },
    consume=fn(_x : Int32) { () },
    should_skip=fn(x : Int32) { x == 2 },
  )
  assert_eq(st.skip_item_count, 1)
  assert_eq(st.complete_item_count, 2)
  // skip 命中于消费前（SkipConsumeHelper）——跳过项不进 process
  assert_eq(st.process_item_count, 2)
  assert_eq(st.write_item_count, 2)
  assert_eq(st.status, Completed)
}

///|
test "retry: ERetrySignal counted then one-by-one retry succeeds (adjudication b)" {
  let store = fixture_store()
  let chunks : Array[Array[Int32]] = [[1], []]
  let attempts = Array(capacity=8)
  let st = chunk_loop(
    TaskState::new(sid="t"),
    store,
    reader=fn(i : Int32) { chunks[i] },
    consume=fn(x : Int32) raise BatchChkError {
      attempts.push(x)
      if attempts.length() == 1 {
        raise ERetrySignal("transient")
      }
    },
  )
  assert_eq(st.retry_item_count, 1)
  assert_eq(attempts.length(), 2)
  assert_eq(st.complete_item_count, 1)
  assert_eq(st.status, Completed)
}

///|
test "retry exhausted: second ERetrySignal → fail-fast, FAILED checkpoint, completed_index held (at-least-once)" {
  let store = fixture_store()
  let chunks : Array[Array[Int32]] = [[1], [2], []]
  let st = chunk_loop(
    TaskState::new(sid="t"),
    store,
    reader=fn(i : Int32) { chunks[i] },
    consume=fn(_x : Int32) raise BatchChkError {
      raise ERetrySignal("always transient")
    },
  ) catch {
    e => {
      assert_eq(chk_kind(e), "retry")
      BatchStateStore::load_task_state(store, sid="t").unwrap()
    }
  }
  // 失败 chunk 不前推 completed_index（at-least-once）
  assert_eq(st.completed_index, -1)
  assert_eq(st.retry_item_count, 1)
  assert_eq(st.status, Failed)
  assert_eq(st.exec_count, 1)
}

///|
test "record failure → fail-fast rethrow, FAILED persisted, no compaction past failed chunk" {
  let store = fixture_store()
  let chunks : Array[Array[Int32]] = [[1, 2], [3], []]
  let st = chunk_loop(
    TaskState::new(sid="t"),
    store,
    reader=fn(i : Int32) { chunks[i] },
    consume=fn(x : Int32) raise BatchChkError {
      if x == 3 {
        raise ERecordFailed("boom")
      }
    },
  ) catch {
    e => {
      assert_eq(chk_kind(e), "failed")
      BatchStateStore::load_task_state(store, sid="t").unwrap()
    }
  }
  assert_eq(st.completed_index, 0)
  assert_eq(st.complete_item_count, 2)
  assert_eq(st.status, Failed)
}

///|
test "lost single-flight: conditional save false → ELostFencing (adjudication c)" {
  let store = fixture_store()
  // 预置 execCount=5 的持久行 → checkpoint 的 +1 推进序列（0→1）被拒
  let st = TaskState::new(sid="t")
  let _ = BatchStateStore::save_task_state(store, { ..st, exec_count: 5, })
  expect_chk_err(
    fn() raise BatchChkError {
      let _ = chunk_loop(st, store, reader=fn(_i : Int32) { [] }, consume=fn(
        _x : Int32,
      ) {
        ()
      })
    },
    "fencing",
  )
}

///|
test "resume: reload refills counters + recoverMode + gate (adjudication d)" {
  let store = fixture_store()
  let mid = TaskState::new(sid="t", worker_id="w0")
  let mid = {
    ..mid,
    completed_index: 2,
    complete_item_count: 9,
    skip_item_count: 1,
    retry_item_count: 2,
    exec_count: 3,
    status: Suspended,
  }
  let _ = BatchStateStore::save_task_state(store, mid)
  let resumed = resume_task(sid="t", store, worker_id="w1")
  // 计数原样回填（行即计数）
  assert_eq(resumed.completed_index, 2)
  assert_eq(resumed.complete_item_count, 9)
  assert_eq(resumed.skip_item_count, 1)
  assert_eq(resumed.retry_item_count, 2)
  assert_eq(resumed.exec_count, 3)
  // recoverMode + workerId 换新
  assert_true(resumed.recover_mode)
  assert_eq(resumed.worker_id, "w1")
}

///|
test "resume continuity: reader continues at completed_index (adjudication d)" {
  let store = fixture_store()
  let mid = TaskState::new(sid="t")
  let mid = {
    ..mid,
    completed_index: 1,
    complete_item_count: 2,
    exec_count: 2,
    status: Suspended,
  }
  let _ = BatchStateStore::save_task_state(store, mid)
  let resumed = resume_task(sid="t", store)
  let asked : Array[Int32] = Array(capacity=8)
  let chunks : Array[Array[Int32]] = [[], [], []]
  let st = chunk_loop(
    resumed,
    store,
    reader=fn(i : Int32) {
      asked.push(i)
      chunks[i]
    },
    consume=fn(_x : Int32) { () },
  )
  // reader 首问 = completed_index+1 = 2（loader 续读）；该 chunk 为空 → STOP，
  // completed_index 保持 1（空读不前推压实位）
  assert_eq(asked, [2])
  assert_eq(st.completed_index, 1)
  assert_eq(st.status, Completed)
  // 恢复侧输出须截断/重建
  assert_true(should_rebuild_output(resumed.completed_index))
  assert_false(should_rebuild_output(0))
  assert_false(should_rebuild_output(-1))
}

///|
test "resume gate: KILLED row rejected through resume_task (adjudication c/d)" {
  let store = fixture_store()
  let killed = { ..TaskState::new(sid="t"), status: Killed, }
  let _ = BatchStateStore::save_task_state(store, killed)
  expect_chk_err(
    fn() raise BatchChkError { ignore(resume_task(sid="t", store)) },
    "failed",
  )
  // 旁路：allowRestartIfKilled
  let resumed = resume_task(sid="t", store, allow_restart_if_killed=true)
  assert_true(resumed.recover_mode)
}

///|
test "resume: no persisted row → ERecordFailed" {
  let store = fixture_store()
  expect_chk_err(
    fn() raise BatchChkError { ignore(resume_task(sid="ghost", store)) },
    "failed",
  )
}

///|
test "empty-run task: single STOP checkpoint completes from CREATED" {
  let store = fixture_store()
  let st = chunk_loop(
    TaskState::new(sid="t"),
    store,
    reader=fn(_i : Int32) { [] },
    consume=fn(_x : Int32) { () },
  )
  assert_eq(store.save_calls, 1)
  assert_eq(st.completed_index, -1)
  assert_eq(st.status, Completed)
}
