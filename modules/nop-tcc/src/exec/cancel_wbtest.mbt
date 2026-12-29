/// INV-C10 cancel 失败路径转移 + 幂等守卫测试（WI3 切片 2；语义锚见
/// cancel.mbt 头注——TccRunner.cancelAllAsync / aggregateCancelBranchStatus /
/// TccTransaction.doCancelAsync/endAsync + 五个核心上游测试文件语义）。

///|
fn seed_branch(store : MemStore, b : @model.TccBranchRecord) -> Unit {
  match b.branch_status {
    Some(s) => store.branches.set(MemStore::br_key(b.txn_id, b.branch_id), s)
    None => ()
  }
}

///|
/// 决策表全闭集判定（16 态 + null）：ReDrive 闭集 = {TRYING, TRY_SUCCESS,
/// TRY_UNKNOWN, CANCELLING, CANCEL_FAILED, BEFORE_TIMEOUT, TIMEOUT_FAILED}；
/// BIZ_CANCEL_FAILED → NoBizRetry；其余（含 null 脏态）→ NoOpDone。
test "cancel_repeat/decision_matrix_full_closure" {
  let re_drive : Array[@model.TccStatus?] = [
    Some(@model.Trying),
    Some(@model.TrySuccess),
    Some(@model.TryUnknown),
    Some(@model.Cancelling),
    Some(@model.CancelFailed),
    Some(@model.BeforeTimeout),
    Some(@model.TimeoutFailed),
  ]
  for s in re_drive {
    assert_eq(cancel_repeat_decision(s), ReDrive)
  }
  assert_eq(cancel_repeat_decision(Some(@model.BizCancelFailed)), NoBizRetry)
  let no_op : Array[@model.TccStatus?] = [
    None,
    Some(@model.Created),
    Some(@model.TryFailed),
    Some(@model.Confirming),
    Some(@model.ConfirmFailed),
    Some(@model.ConfirmSuccess),
    Some(@model.CancelSuccess),
    Some(@model.TimeoutSuccess),
    Some(@model.Killed),
  ]
  for s in no_op {
    assert_eq(cancel_repeat_decision(s), NoOpDone)
  }
}

///|
/// CANCEL_FAILED → 重驱动 → CANCEL_SUCCESS 转移：recover_cancel 复用
/// begin_cancel（重写方向证据 CANCELLING）+ finish_cancel（BizSuccess →
/// CANCEL_SUCCESS）。
test "recover_cancel/from_cancel_failed_to_success" {
  let store = MemStore::new()
  let b = mk_branch("b1", Some(@model.CancelFailed))
  seed_branch(store, b)
  let fin = recover_cancel(store, b, false, outcome=fn(
    _b : @model.TccBranchRecord,
  ) {
    BizSuccess
  })
  assert_eq(fin, @model.CancelSuccess)
  assert_eq(b.branch_status, Some(@model.CancelSuccess))
  assert_eq(store.writes, [
    "br:b1:CANCEL_FAILED->CANCELLING", "br:b1:CANCELLING->CANCEL_SUCCESS",
  ])
}

///|
/// TIMEOUT_FAILED → 非超时路径重驱动 → BizFailed → CANCEL_FAILED
/// （取消失败必须可重新补偿，:148-149 源注释；失败重驱仍可再失败落
/// CANCEL_FAILED，恢复循环继续）。
test "recover_cancel/from_timeout_failed_redrive" {
  let store = MemStore::new()
  let b = mk_branch("b2", Some(@model.TimeoutFailed))
  seed_branch(store, b)
  let fin = recover_cancel(store, b, false, outcome=fn(
    _b : @model.TccBranchRecord,
  ) {
    BizFailed
  })
  assert_eq(fin, @model.CancelFailed)
  assert_eq(b.branch_status, Some(@model.CancelFailed))
  assert_eq(store.writes, [
    "br:b2:TIMEOUT_FAILED->CANCELLING", "br:b2:CANCELLING->CANCEL_FAILED",
  ])
}

///|
/// BEFORE_TIMEOUT + timeout=true → RpcFailed → TIMEOUT_FAILED；闭集外
/// 相位守卫：已补偿幂等态（CANCEL_SUCCESS/TIMEOUT_SUCCESS）、BIZ 终态、
/// TRY_SUCCESS、null 脏态全部 EInvalidPhase（BIZ_CANCEL_FAILED 永不重驱
/// ——TestTccLedgerCleanup_C10_007 语义）。
test "recover_cancel/closed_set_guard" {
  let store = MemStore::new()
  let b = mk_branch("b3", Some(@model.BeforeTimeout))
  seed_branch(store, b)
  let fin = recover_cancel(store, b, true, outcome=fn(
    _b : @model.TccBranchRecord,
  ) {
    RpcFailed
  })
  assert_eq(fin, @model.TimeoutFailed)
  for
    s in [
      Some(@model.CancelSuccess),
      Some(@model.TimeoutSuccess),
      Some(@model.BizCancelFailed),
      Some(@model.TrySuccess),
      None,
    ] {
    let bb = mk_branch("bx", s)
    seed_branch(store, bb)
    let err = catch_err(fn() raise @model.TccError {
      let _ = recover_cancel(store, bb, false, outcome=fn(
        _x : @model.TccBranchRecord,
      ) {
        BizSuccess
      })
    })
    match err {
      Some(@model.EInvalidPhase(_, _, name)) => assert_eq(name, status_name(s))
      _ => assert_true(false)
    }
  }
}

///|
/// 幂等 cancel-all：混合分支账本——已补偿（CANCEL_SUCCESS/TIMEOUT_SUCCESS）
/// 跳过零状态写、BIZ_CANCEL_FAILED 永不重驱、TRY_SUCCESS/CANCEL_FAILED
/// 正常重驱动至 CANCEL_SUCCESS；cancel 侧在途态（CANCELLING）重驱动。
test "cancel_all_idempotent/mixed_ledger" {
  let store = MemStore::new()
  let done1 = mk_branch("ok1", Some(@model.CancelSuccess))
  let done2 = mk_branch("ok2", Some(@model.TimeoutSuccess))
  let biz = mk_branch("biz", Some(@model.BizCancelFailed))
  let failed = mk_branch("cf", Some(@model.CancelFailed))
  let inflight = mk_branch("ci", Some(@model.Cancelling))
  let fresh = mk_branch("fresh", Some(@model.TrySuccess))
  for b in [done1, done2, biz, failed, inflight, fresh] {
    seed_branch(store, b)
  }
  let branches : Array[@model.TccBranchRecord] = [
    done1, done2, biz, failed, inflight, fresh,
  ]
  cancel_all_idempotent(store, branches, false, outcome=fn(
    _b : @model.TccBranchRecord,
  ) {
    BizSuccess
  })
  assert_eq(done1.branch_status, Some(@model.CancelSuccess))
  assert_eq(done2.branch_status, Some(@model.TimeoutSuccess))
  assert_eq(biz.branch_status, Some(@model.BizCancelFailed))
  assert_eq(failed.branch_status, Some(@model.CancelSuccess))
  assert_eq(inflight.branch_status, Some(@model.CancelSuccess))
  assert_eq(fresh.branch_status, Some(@model.CancelSuccess))
  // 幂等：只有 ReDrive 分支落状态写（幂等跳过分支零写）
  assert_eq(store.writes, [
    "br:cf:CANCEL_FAILED->CANCELLING", "br:cf:CANCELLING->CANCEL_SUCCESS", "br:ci:CANCELLING->CANCELLING",
    "br:ci:CANCELLING->CANCEL_SUCCESS", "br:fresh:TRY_SUCCESS->CANCELLING", "br:fresh:CANCELLING->CANCEL_SUCCESS",
  ])
}

///|
/// 幂等重入：cancel_all_idempotent 二次调用（全账本已 CANCEL_SUCCESS）
/// → 全部 NoOpDone 零状态写（重复补偿幂等守卫）。
test "cancel_all_idempotent/repeat_zero_writes" {
  let store = MemStore::new()
  let b = mk_branch("b1", Some(@model.TrySuccess))
  seed_branch(store, b)
  let branches : Array[@model.TccBranchRecord] = [b]
  cancel_all_idempotent(store, branches, false, outcome=fn(
    _x : @model.TccBranchRecord,
  ) {
    BizSuccess
  })
  assert_eq(b.branch_status, Some(@model.CancelSuccess))
  let writes_after_first = store.writes.length()
  cancel_all_idempotent(store, branches, false, outcome=fn(
    _x : @model.TccBranchRecord,
  ) {
    BizSuccess
  })
  assert_eq(store.writes.length(), writes_after_first)
  assert_eq(b.branch_status, Some(@model.CancelSuccess))
}

///|
/// 事务级幂等：do_cancel 折叠 CANCEL_SUCCESS 后 end_async 二次调用 →
/// NoOp("cancelled-or-finished")（finished 终态互斥守卫短路，零写）。
test "end_async/repeat_noop_after_cancel_done" {
  let store = MemStore::new()
  let txn = mk_txn(Some(@model.Trying))
  store.txns.set(MemStore::txn_key("default", "t1"), @model.Trying)
  let b = mk_branch("b1", Some(@model.TrySuccess))
  seed_branch(store, b)
  let branches : Array[@model.TccBranchRecord] = [b]
  // 执行失败 → 任一分支失败即 cancel（endAsync :104-110 半区）
  let d1 = end_async(
    store,
    txn,
    branches,
    false,
    true,
    cancel_outcome=fn(_x : @model.TccBranchRecord) { BizSuccess },
    confirm_outcome=fn(_x : @model.TccBranchRecord) { BizSuccess },
  )
  assert_eq(d1, CancelDone(@model.CancelSuccess))
  let writes_after_first = store.writes.length()
  let d2 = end_async(
    store,
    txn,
    branches,
    false,
    false,
    cancel_outcome=fn(_x : @model.TccBranchRecord) { BizSuccess },
    confirm_outcome=fn(_x : @model.TccBranchRecord) { BizSuccess },
  )
  assert_eq(d2, NoOp("cancelled"))
  assert_eq(store.writes.length(), writes_after_first)
}

///|
/// cancel 失败恢复链：事务折 CANCEL_FAILED 后 end_async 强制 cancel
/// 半区（CANCELLING/CANCEL_FAILED → 强制 cancel，cancel 开始后不允许
/// confirm）——重驱动成功 → CancelDone(CANCEL_SUCCESS)。
test "end_async/forced_cancel_from_cancel_failed_txn" {
  let store = MemStore::new()
  let txn = mk_txn(Some(@model.CancelFailed))
  store.txns.set(MemStore::txn_key("default", "t1"), @model.CancelFailed)
  let b = mk_branch("b1", Some(@model.CancelFailed))
  seed_branch(store, b)
  let branches : Array[@model.TccBranchRecord] = [b]
  let d = end_async(
    store,
    txn,
    branches,
    false,
    false,
    cancel_outcome=fn(_x : @model.TccBranchRecord) { BizSuccess },
    confirm_outcome=fn(_x : @model.TccBranchRecord) { BizSuccess },
  )
  assert_eq(d, CancelDone(@model.CancelSuccess))
  assert_eq(txn.record.status, Some(@model.CancelSuccess))
}

///|
/// 混合失败聚合补充：CANCEL_FAILED + TIMEOUT_FAILED 并存 → 保守聚合
/// CANCEL_FAILED（TIMEOUT_FAILED 映射，:280-283）；全结算 CANCEL_SUCCESS
/// 不因幂等跳过分支受扰。
test "aggregate_cancel/mixed_failure_family" {
  let fin = aggregate_cancel([
    Some(@model.CancelFailed),
    Some(@model.TimeoutFailed),
  ])
  assert_eq(fin, @model.CancelFailed)
  let ok = aggregate_cancel([Some(@model.CancelSuccess)])
  assert_eq(ok, @model.CancelSuccess)
}
