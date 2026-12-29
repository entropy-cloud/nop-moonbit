/// INV-C6 断点续传 resume 断言补强（WI3 闭裁决 (c) 切片 3；上游语义锚见
/// chk.mbt 头注——loadTaskState0 恢复语义（闭裁决 (d)）：行即计数回填 +
/// recoverMode + 启动闸；loader 从 completedIndex 续读；失败 chunk 不前推
/// completedIndex（at-least-once）；completedIndex>0 输出截断/重建）。

///|
/// 失败后 resume：completed_index 不前推、计数原样回填、recoverMode=true；
/// 重跑从 completed_index+1 续读——失败 chunk 被再次执行（at-least-once
/// 重放证据），重放成功后计数在持久行基础上继续累计。
test "resume/after_failed_chunk_replays_at_least_once" {
  let store = InMemoryStateStore::new()
  let st = TaskState::new(sid="t1")
  let mut chunk0_runs = 0
  // chunk 0 第二条记录失败（process 失败）
  try {
    let _ = chunk_loop(
      st,
      store,
      reader=fn(i : Int32) {
        if i == 0 {
          chunk0_runs += 1
          [1, 2]
        } else if i == 1 {
          [3]
        } else {
          []
        }
      },
      consume=fn(_item : Int32) { () },
      process=fn(item : Int32) raise BatchChkError {
        if chunk0_runs == 1 && item == 2 {
          raise ERecordFailed("boom")
        }
        item
      },
    )
    assert_true(false)
  } catch {
    ERecordFailed(m) => assert_eq(m, "boom")
    _ => assert_true(false)
  }
  // 失败 chunk 不前推 completed_index（at-least-once）；状态落 FAILED
  let failed_row_option = BatchStateStore::load_task_state(store, sid="t1")
  let failed_row = match failed_row_option {
    Some(r) => r
    None => {
      assert_true(false)
      TaskState::new()
    }
  }
  assert_eq(failed_row.completed_index, -1)
  assert_eq(failed_row.status, Failed)
  assert_eq(failed_row.complete_item_count, 1)
  assert_eq(failed_row.process_item_count, 1)
  // 断点恢复：计数原样回填 + recoverMode=true + 启动闸通过
  let resumed = resume_task(sid="t1", store)
  assert_eq(resumed.recover_mode, true)
  assert_eq(resumed.completed_index, -1)
  assert_eq(resumed.complete_item_count, 1)
  assert_eq(resumed.process_item_count, 1)
  // 重跑：chunk 0 被再次执行（第二次进入 reader），本次成功后从 chunk 1 续读
  let rerun = chunk_loop(
    resumed,
    store,
    reader=fn(i : Int32) {
      if i == 0 {
        chunk0_runs += 1
        [1, 2]
      } else if i == 1 {
        [3]
      } else {
        []
      }
    },
    consume=fn(_item : Int32) { () },
  )
  assert_eq(chunk0_runs, 2)
  assert_eq(rerun.completed_index, 1)
  assert_eq(rerun.status, Completed)
  // at-least-once：chunk 0 两条记录计数重放累计（1+2）
  assert_eq(rerun.complete_item_count, 1 + 2 + 1)
  assert_eq(rerun.process_item_count, 1 + 2 + 1)
}

///|
/// resume 启动闸：KILLED 拒启（allowRestartIfKilled 旁路）、COMPLETED 拒启
/// （allowStartIfComplete 旁路）、RUNNING + 活租约拒双实例——resume_task
/// 统一折为 ERecordFailed("resume gate: ...")。
test "resume/gate_rejections" {
  let store = InMemoryStateStore::new()
  let st0 = TaskState::new(sid="g1")
  let st = { ..st0, status: Killed, exec_count: 1, }
  let _ = BatchStateStore::save_task_state(store, st)
  try {
    let _ = resume_task(sid="g1", store)
    assert_true(false)
  } catch {
    ERecordFailed(m) =>
      assert_eq(
        m, "resume gate: killed task cannot restart (startExistingTask)",
      )
    _ => assert_true(false)
  }
  // allowRestartIfKilled 旁路放行
  let ok = resume_task(sid="g1", store, allow_restart_if_killed=true)
  assert_eq(ok.status, Killed)
  // COMPLETED 拒启
  let done0 = TaskState::new(sid="g2")
  let done = { ..done0, status: Completed, exec_count: 1, }
  let _ = BatchStateStore::save_task_state(store, done)
  try {
    let _ = resume_task(sid="g2", store)
    assert_true(false)
  } catch {
    ERecordFailed(m) =>
      assert_eq(
        m, "resume gate: completed task cannot restart unless allowStartIfComplete",
      )
    _ => assert_true(false)
  }
  // RUNNING + 另一 worker 活租约拒双实例：start_gate 直驱断言（resume_task
  // 不外泄租约入参——租约活性由宿主 store 判定，闭裁决 (d)）
  let run0 = TaskState::new(sid="g3")
  let run = { ..run0, status: Running, lease_live: true, exec_count: 1, }
  let _ = BatchStateStore::save_task_state(store, run)
  try {
    start_gate(run, other_worker_lease_live=true)
    assert_true(false)
  } catch {
    ELiveLease(m) =>
      assert_eq(m, "running task held by live lease of another worker")
    _ => assert_true(false)
  }
}

///|
/// resume 无持久行 → ERecordFailed（loadTaskState0 加载失败）；
/// worker_id 换乘（恢复行携带恢复 worker 标识）。
test "resume/missing_row_and_worker_swap" {
  let store = InMemoryStateStore::new()
  try {
    let _ = resume_task(sid="none", store)
    assert_true(false)
  } catch {
    ERecordFailed(m) => assert_eq(m, "resume: no persisted task state for sid")
    _ => assert_true(false)
  }
  let st0 = TaskState::new(sid="w1", worker_id="worker-1")
  let st = { ..st0, exec_count: 2, }
  let _ = BatchStateStore::save_task_state(store, st)
  let resumed = resume_task(sid="w1", store, worker_id="worker-2")
  assert_eq(resumed.worker_id, "worker-2")
  assert_eq(resumed.exec_count, 2)
}

///|
/// 输出重建谓词（ResourceRecordConsumerProvider.java:156-161）：completed
/// Index>0 → 截断/重建；0/−1（无前缀）不重建——resume 与该谓词组合的
/// 边界钉定。
test "resume/rebuild_output_predicate" {
  assert_eq(should_rebuild_output(-1), false)
  assert_eq(should_rebuild_output(0), false)
  assert_eq(should_rebuild_output(1), true)
  assert_eq(should_rebuild_output(5), true)
  // 成功完成若干 chunk 后 resume：completed_index>0 → 需重建前缀输出
  let store = InMemoryStateStore::new()
  let st = TaskState::new(sid="r1")
  let mid = chunk_loop(
    st,
    store,
    reader=fn(i : Int32) raise BatchChkError {
      if i == 0 {
        [1, 2]
      } else {
        // 模拟中断：loader 抛错即 fail-fast 退出（completedIndex 保持 0）
        raise ERecordFailed("interrupted")
      }
    },
    consume=fn(_item : Int32) { () },
  ) catch {
    e =>
      match e {
        ERecordFailed(m) => {
          assert_eq(m, "interrupted")
          match BatchStateStore::load_task_state(store, sid="r1") {
            Some(r) => r
            None => TaskState::new()
          }
        }
        _ => TaskState::new()
      }
  }
  assert_eq(mid.completed_index, 0)
  // 严格谓词：completedIndex==0（仅 chunk 0 已压实）不触发重建
  assert_eq(should_rebuild_output(mid.completed_index), false)
}
