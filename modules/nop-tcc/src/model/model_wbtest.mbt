// INV-T1/T2 测试（黑盒）：16 值 code 闭集矩阵 / from_code 越界 / 派生谓词
// 全矩阵（含 TIMEOUT_FAILED 不入 cancelled）。

///|
test "16 codes closed set: code() 0..15 and from_code round-trip (INV-T1)" {
  let all : Array[TccStatus] = [
    Created,
    Trying,
    TrySuccess,
    TryFailed,
    TryUnknown,
    Confirming,
    ConfirmFailed,
    Cancelling,
    CancelFailed,
    BeforeTimeout,
    TimeoutFailed,
    ConfirmSuccess,
    CancelSuccess,
    BizCancelFailed,
    TimeoutSuccess,
    Killed,
  ]
  for i, s in all {
    assert_eq(s.code(), i)
    assert_eq(TccStatus::from_code(i), Some(s))
  }
  assert_eq(all.length(), 16)
}

///|
test "from_code out of range -> None, not raise (INV-T1 :117-125)" {
  assert_eq(TccStatus::from_code(-1), None)
  assert_eq(TccStatus::from_code(16), None)
  assert_eq(TccStatus::from_code(999), None)
}

///|
test "finished predicate: exactly five terminal states (INV-T2)" {
  let finished = [
    ConfirmSuccess,
    CancelSuccess,
    BizCancelFailed,
    TimeoutSuccess,
    Killed,
  ]
  let not_finished = [
    Created,
    Trying,
    TrySuccess,
    TryFailed,
    TryUnknown,
    Confirming,
    ConfirmFailed,
    Cancelling,
    CancelFailed,
    BeforeTimeout,
    TimeoutFailed,
  ]
  for s in finished {
    assert_true(s.is_finished())
  }
  for s in not_finished {
    assert_false(s.is_finished())
  }
}

///|
test "allow_confirm: TRY_SUCCESS and CONFIRM_SUCCESS only (INV-T2)" {
  assert_true(TrySuccess.is_allow_confirm())
  assert_true(ConfirmSuccess.is_allow_confirm())
  assert_false(Confirming.is_allow_confirm())
  assert_false(TryUnknown.is_allow_confirm())
  assert_false(CancelSuccess.is_allow_confirm())
}

///|
test "in_transaction / rollback_only matrix (INV-T2)" {
  // CREATED 非事务态
  assert_false(Created.is_in_transaction())
  // 终态非事务态
  assert_false(ConfirmSuccess.is_in_transaction())
  assert_false(Killed.is_in_transaction())
  // TRY_SUCCESS 在事务态且 allowConfirm -> rollbackOnly=false
  assert_true(TrySuccess.is_in_transaction())
  assert_false(TrySuccess.is_rollback_only())
  // TRYING/TRY_UNKNOWN/BEFORE_TIMEOUT 在事务态非 allowConfirm -> rollbackOnly
  for s in [Trying, TryUnknown, BeforeTimeout] {
    assert_true(s.is_in_transaction())
    assert_true(s.is_rollback_only())
  }
  // confirm/cancel 半区中间态 rollbackOnly（CONFIRMING/CONFIRM_FAILED/
  // CANCELLING/CANCEL_FAILED/TIMEOUT_FAILED）
  for s in [Confirming, ConfirmFailed, Cancelling, CancelFailed, TimeoutFailed] {
    assert_true(s.is_rollback_only())
  }
  // TRY_FAILED rollbackOnly（失败 try 须回滚证据面）
  assert_true(TryFailed.is_rollback_only())
}

///|
test "cancelled: TIMEOUT_FAILED NOT in set (re-compensable, INV-T2 :147-151)" {
  for s in [TryFailed, CancelSuccess, TimeoutSuccess, BizCancelFailed] {
    assert_true(s.is_cancelled())
  }
  // 关键反证：TIMEOUT_FAILED 可再补偿——cancelled=false
  assert_false(TimeoutFailed.is_cancelled())
  assert_false(ConfirmSuccess.is_cancelled())
  assert_false(Trying.is_cancelled())
  assert_false(Killed.is_cancelled())
}

///|
test "is_confirmed: CONFIRM_SUCCESS only (INV-T2)" {
  assert_true(ConfirmSuccess.is_confirmed())
  for s in [Confirming, ConfirmFailed, CancelSuccess, TrySuccess] {
    assert_false(s.is_confirmed())
  }
}

///|
test "undirected: null/CREATED/TRYING/TRY_SUCCESS only (INV-T6 :478-481)" {
  assert_true(is_undirected(None))
  assert_true(is_undirected(Some(Created)))
  assert_true(is_undirected(Some(Trying)))
  assert_true(is_undirected(Some(TrySuccess)))
  for
    s in [
      TryFailed,
      TryUnknown,
      Confirming,
      ConfirmFailed,
      Cancelling,
      CancelFailed,
      BeforeTimeout,
      TimeoutFailed,
      ConfirmSuccess,
      CancelSuccess,
      BizCancelFailed,
      TimeoutSuccess,
      Killed,
    ] {
    assert_false(is_undirected(Some(s)))
  }
}

///|
test "records closed field set + error face constructors (INV-T3/T4)" {
  let rec = {
    txn_group: "default",
    txn_id: "t1",
    status: Some(Trying),
    expire_time: 100L,
  }
  assert_eq(rec.txn_group, "default")
  assert_eq(rec.txn_id, "t1")
  rec.status = None // 可空脏数据面
  assert_eq(rec.status, None)
  let br : TccBranchRecord = {
    txn_group: "default",
    txn_id: "t1",
    branch_id: "b1",
    branch_no: Some(1),
    parent_branch_id: "",
    service_name: "svc",
    service_method: "doTry",
    request: "{}",
    confirm_method: "doConfirm",
    cancel_method: "doCancel",
    branch_status: Some(TrySuccess),
    max_retry_times: Some(3),
    retry_times: Some(0),
    create_time: 1L,
    update_time: 2L,
  }
  assert_eq(br.confirm_method, "doConfirm")
  br.branch_status = None
  assert_eq(br.branch_status, None)
  let txn : TccTransaction = {
    initiator: true,
    driving_epoch: 7L,
    record: {
      txn_group: "default",
      txn_id: "t1",
      status: None,
      expire_time: 0L,
    },
  }
  assert_true(txn.initiator)
  assert_eq(txn.driving_epoch, 7L)
  // 错误面闭集：5 变体构造+相等（INV-T4）
  assert_eq(
    mk_cas_conflict("t1", "b1", "TRYING", "CANCELLING"),
    ECasConflict("t1", "b1", "TRYING", "CANCELLING"),
  )
  assert_eq(
    mk_invalid_phase("t1", "b1", "CANCELLED"),
    EInvalidPhase("t1", "b1", "CANCELLED"),
  )
  assert_eq(mk_direction_conflict("t1"), EDirectionConflict("t1"))
  assert_eq(
    mk_unsettled_branch("t1", "TRYING"),
    EUnsettledBranch("t1", "TRYING"),
  )
  assert_eq(mk_write_exhausted("t1", 3), EWriteExhausted("t1", 3))
}
