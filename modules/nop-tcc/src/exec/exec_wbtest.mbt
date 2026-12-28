// INV-E1~E9 测试（白盒）：相位守卫矩阵 / CAS 冲突 / 优先级路由向量
// （endAsync :73-121 逐支）/ 保守聚合 / ≤3 重试 / 脏分支跳过 /
// 三层幂等 / 错误路径 / 会话内注册表。

///|
/// 内存 CAS store 桩：from == 库内状态才更新，否则 ECasConflict
/// （库内「无行」按 from=None 的脏 null 态匹配——上游 status is null 语义）；
/// fail_left 注入非 CAS 瞬时错（重试面），writes 记录全部事务状态写。
priv struct MemStore {
  txns : Map[String, @model.TccStatus]
  branches : Map[String, @model.TccStatus]
  mut fail_left : Int32
  writes : Array[String]
}

///|
fn MemStore::new() -> MemStore {
  { txns: Map([]), branches: Map([]), fail_left: 0, writes: [], }
}

///|
fn MemStore::inject_transient(self : MemStore, n : Int32) -> Unit {
  self.fail_left = n
}

///|
fn MemStore::take_write(self : MemStore) -> Unit raise @model.TccError {
  if self.fail_left > 0 {
    self.fail_left = self.fail_left - 1
    // 注入非 CAS 瞬时错（EUnsettledBranch 作故障载体）
    raise @model.mk_unsettled_branch("t1", "TRANSIENT")
  }
}

///|
fn MemStore::txn_key(g : String, id : String) -> String {
  g + "|" + id
}

///|
fn MemStore::br_key(id : String, bid : String) -> String {
  id + "|" + bid
}

///|
impl TccRecordStore for MemStore with fn save_txn(
  self,
  txn_group : String,
  txn_id : String,
  initial : @model.TccStatus,
) -> Unit raise @model.TccError {
  self.txns.set(MemStore::txn_key(txn_group, txn_id), initial)
  self.writes.push("save-txn:" + status_of_name(initial))
}

///|
impl TccRecordStore for MemStore with fn update_txn_status(
  self,
  txn_group : String,
  txn_id : String,
  from : @model.TccStatus?,
  to : @model.TccStatus,
) -> Unit raise @model.TccError {
  let key = MemStore::txn_key(txn_group, txn_id)
  match self.txns.get(key) {
    Some(cur) =>
      if Some(cur) == from {
        self.take_write()
        self.txns.set(key, to)
        self.writes.push(
          "txn:" + status_opt_name(from) + "->" + status_of_name(to),
        )
      } else {
        raise @model.mk_cas_conflict(
          txn_id,
          "",
          status_opt_name(from),
          status_of_name(to),
        )
      }
    None =>
      if from is None {
        self.take_write()
        self.txns.set(key, to)
        self.writes.push("txn:null->" + status_of_name(to))
      } else {
        raise @model.mk_cas_conflict(
          txn_id,
          "",
          status_opt_name(from),
          status_of_name(to),
        )
      }
  }
}

///|
impl TccRecordStore for MemStore with fn save_branch(
  self,
  branch : @model.TccBranchRecord,
  initial : @model.TccStatus,
) -> Unit raise @model.TccError {
  self.branches.set(MemStore::br_key(branch.txn_id, branch.branch_id), initial)
}

///|
impl TccRecordStore for MemStore with fn update_branch_status(
  self,
  _txn_group : String,
  txn_id : String,
  branch_id : String,
  from : @model.TccStatus?,
  to : @model.TccStatus,
) -> Unit raise @model.TccError {
  let key = MemStore::br_key(txn_id, branch_id)
  match self.branches.get(key) {
    Some(cur) =>
      if Some(cur) == from {
        self.branches.set(key, to)
        self.writes.push(
          "br:" +
          branch_id +
          ":" +
          status_opt_name(from) +
          "->" +
          status_of_name(to),
        )
      } else {
        raise @model.mk_cas_conflict(
          txn_id,
          branch_id,
          status_opt_name(from),
          status_of_name(to),
        )
      }
    None =>
      if from is None {
        self.branches.set(key, to)
        self.writes.push("br:" + branch_id + ":null->" + status_of_name(to))
      } else {
        raise @model.mk_cas_conflict(
          txn_id,
          branch_id,
          status_opt_name(from),
          status_of_name(to),
        )
      }
  }
}

///|
/// 错误捕获助手：调用 raising 闭包，返回 Err 值或 None（成功）。
fn catch_err(f : () -> Unit raise @model.TccError) -> @model.TccError? {
  try {
    f()
    None
  } catch {
    e => Some(e)
  }
}

///|
fn status_of_name(s : @model.TccStatus) -> String {
  status_opt_name(Some(s))
}

///|
fn status_opt_name(s : @model.TccStatus?) -> String {
  match s {
    None => "null"
    Some(@model.Created) => "CREATED"
    Some(@model.Trying) => "TRYING"
    Some(@model.TrySuccess) => "TRY_SUCCESS"
    Some(@model.TryFailed) => "TRY_FAILED"
    Some(@model.TryUnknown) => "TRY_UNKNOWN"
    Some(@model.Confirming) => "CONFIRMING"
    Some(@model.ConfirmFailed) => "CONFIRM_FAILED"
    Some(@model.Cancelling) => "CANCELLING"
    Some(@model.CancelFailed) => "CANCEL_FAILED"
    Some(@model.BeforeTimeout) => "BEFORE_TIMEOUT"
    Some(@model.TimeoutFailed) => "TIMEOUT_FAILED"
    Some(@model.ConfirmSuccess) => "CONFIRM_SUCCESS"
    Some(@model.CancelSuccess) => "CANCEL_SUCCESS"
    Some(@model.BizCancelFailed) => "BIZ_CANCEL_FAILED"
    Some(@model.TimeoutSuccess) => "TIMEOUT_SUCCESS"
    Some(@model.Killed) => "KILLED"
  }
}

///|
fn mk_branch(
  id : String,
  status : @model.TccStatus?,
  confirm~ : String = "doConfirm",
) -> @model.TccBranchRecord {
  {
    txn_group: "default",
    txn_id: "t1",
    branch_id: id,
    branch_no: Some(1),
    parent_branch_id: "",
    service_name: "svc",
    service_method: "doTry",
    request: "{}",
    confirm_method: confirm,
    cancel_method: "doCancel",
    branch_status: status,
    max_retry_times: Some(3),
    retry_times: Some(0),
    create_time: 1L,
    update_time: 2L,
  }
}

///|
fn mk_txn(status : @model.TccStatus?) -> @model.TccTransaction {
  {
    initiator: true,
    driving_epoch: 0L,
    record: { txn_group: "default", txn_id: "t1", status, expire_time: 0L, },
  }
}

///|
fn store_with_txn(status : @model.TccStatus?) -> MemStore {
  let store = MemStore::new()
  store.txns.set(MemStore::txn_key("default", "t1"), status_default(status))
  store
}

///|
fn store_with_txn_br(
  status : @model.TccStatus?,
  branches : Array[@model.TccBranchRecord],
) -> (MemStore, Array[@model.TccBranchRecord]) {
  let store = MemStore::new()
  if status is Some(_) {
    store.txns.set(MemStore::txn_key("default", "t1"), status_default(status))
  }
  for b in branches {
    match b.branch_status {
      Some(s) => store.branches.set(MemStore::br_key("t1", b.branch_id), s)
      None => ()
    }
  }
  (store, branches)
}

///|
fn status_default(status : @model.TccStatus?) -> @model.TccStatus {
  match status {
    Some(s) => s
    None => @model.Created
  }
}

///|
test "phase guard begin_confirm: closed set {TRY_SUCCESS,CONFIRMING,CONFIRM_FAILED,CONFIRM_SUCCESS} else EInvalidPhase (INV-E4 :92-103)" {
  let store = MemStore::new()
  for
    s in [
      @model.TrySuccess,
      @model.Confirming,
      @model.ConfirmFailed,
      @model.ConfirmSuccess,
    ] {
    let b = mk_branch("b1", Some(s))
    store.branches.set(MemStore::br_key("t1", "b1"), s)
    begin_confirm(store, b)
    assert_eq(b.branch_status, Some(@model.Confirming))
    store.branches.set(MemStore::br_key("t1", "b1"), s)
  }
  // 闭集外：守卫拒绝（含 null 脏态）
  for
    s in [
      Some(@model.Trying),
      Some(@model.TryFailed),
      Some(@model.TryUnknown),
      Some(@model.Created),
      Some(@model.CancelSuccess),
      Some(@model.Killed),
      None,
    ] {
    let b = mk_branch("b1", s)
    match catch_err(fn() raise @model.TccError { begin_confirm(store, b) }) {
      Some(@model.EInvalidPhase(txn_id, branch_id, _)) => {
        assert_eq(txn_id, "t1")
        assert_eq(branch_id, "b1")
      }
      _ => abort("expected EInvalidPhase")
    }
  }
}

///|
test "phase guard begin_cancel: isBranchCancellable set else EInvalidPhase; timeout -> BEFORE_TIMEOUT (INV-E4 :140-148)" {
  let store = MemStore::new()
  // TRY_SUCCESS 可取消（业务失败回滚主要目标）
  let b = mk_branch("b1", Some(@model.TrySuccess))
  store.branches.set(MemStore::br_key("t1", "b1"), @model.TrySuccess)
  begin_cancel(store, b, false)
  assert_eq(b.branch_status, Some(@model.Cancelling))
  let b2 = mk_branch("b1", Some(@model.TrySuccess))
  store.branches.set(MemStore::br_key("t1", "b1"), @model.TrySuccess)
  begin_cancel(store, b2, true)
  assert_eq(b2.branch_status, Some(@model.BeforeTimeout))
  // 不可取消集合：TRY_FAILED（已取消面）/已 confirm/已 cancel/KILLED/null
  for
    s in [
      Some(@model.TryFailed),
      Some(@model.ConfirmSuccess),
      Some(@model.CancelSuccess),
      Some(@model.TimeoutSuccess),
      Some(@model.Killed),
      None,
    ] {
    let b3 = mk_branch("b1", s)
    match
      catch_err(fn() raise @model.TccError { begin_cancel(store, b3, false) }) {
      Some(@model.EInvalidPhase(_, _, _)) => ()
      _ => abort("expected EInvalidPhase")
    }
  }
}

///|
test "finish_try matrix: safeFail/unknown/sync-confirm/TRY_SUCCESS/biz-failed (INV-E4 :60-90)" {
  let store = MemStore::new()
  let b1 = mk_branch("b1", Some(@model.Trying))
  store.branches.set(MemStore::br_key("t1", "b1"), @model.Trying)
  finish_try(store, b1, ExecFailed(true))
  assert_eq(b1.branch_status, Some(@model.TryFailed))
  let b2 = mk_branch("b2", Some(@model.Trying))
  store.branches.set(MemStore::br_key("t1", "b2"), @model.Trying)
  finish_try(store, b2, ExecFailed(false))
  assert_eq(b2.branch_status, Some(@model.TryUnknown))
  // 无 confirmMethod -> 同步确认 CONFIRM_SUCCESS
  let b3 = mk_branch("b3", Some(@model.Trying), confirm="")
  store.branches.set(MemStore::br_key("t1", "b3"), @model.Trying)
  finish_try(store, b3, BizSuccess)
  assert_eq(b3.branch_status, Some(@model.ConfirmSuccess))
  let b4 = mk_branch("b4", Some(@model.Trying))
  store.branches.set(MemStore::br_key("t1", "b4"), @model.Trying)
  finish_try(store, b4, BizSuccess)
  assert_eq(b4.branch_status, Some(@model.TrySuccess))
  let b5 = mk_branch("b5", Some(@model.Trying))
  store.branches.set(MemStore::br_key("t1", "b5"), @model.Trying)
  finish_try(store, b5, BizFailed)
  assert_eq(b5.branch_status, Some(@model.TryFailed))
}

///|
test "finish_confirm / finish_cancel matrices incl BIZ_CANCEL_FAILED + timeout faces (INV-E4)" {
  let store = MemStore::new()
  let bc = mk_branch("bc", Some(@model.Confirming))
  store.branches.set(MemStore::br_key("t1", "bc"), @model.Confirming)
  finish_confirm(store, bc, RpcFailed)
  assert_eq(bc.branch_status, Some(@model.ConfirmFailed))
  let bc2 = mk_branch("bc2", Some(@model.Confirming))
  store.branches.set(MemStore::br_key("t1", "bc2"), @model.Confirming)
  finish_confirm(store, bc2, BizSuccess)
  assert_eq(bc2.branch_status, Some(@model.ConfirmSuccess))
  let bc3 = mk_branch("bc3", Some(@model.Confirming))
  store.branches.set(MemStore::br_key("t1", "bc3"), @model.Confirming)
  finish_confirm(store, bc3, BizFailed)
  assert_eq(bc3.branch_status, Some(@model.ConfirmFailed))
  // cancel：BizSuccess 超时/非超时；RpcFailed；BizFatal；BizFailed
  let bl1 = mk_branch("bl1", Some(@model.Cancelling))
  store.branches.set(MemStore::br_key("t1", "bl1"), @model.Cancelling)
  finish_cancel(store, bl1, true, BizSuccess)
  assert_eq(bl1.branch_status, Some(@model.TimeoutSuccess))
  let bl2 = mk_branch("bl2", Some(@model.Cancelling))
  store.branches.set(MemStore::br_key("t1", "bl2"), @model.Cancelling)
  finish_cancel(store, bl2, false, BizSuccess)
  assert_eq(bl2.branch_status, Some(@model.CancelSuccess))
  let bl3 = mk_branch("bl3", Some(@model.BeforeTimeout))
  store.branches.set(MemStore::br_key("t1", "bl3"), @model.BeforeTimeout)
  finish_cancel(store, bl3, true, RpcFailed)
  assert_eq(bl3.branch_status, Some(@model.TimeoutFailed))
  let bl4 = mk_branch("bl4", Some(@model.Cancelling))
  store.branches.set(MemStore::br_key("t1", "bl4"), @model.Cancelling)
  finish_cancel(store, bl4, false, RpcFailed)
  assert_eq(bl4.branch_status, Some(@model.CancelFailed))
  let bl5 = mk_branch("bl5", Some(@model.Cancelling))
  store.branches.set(MemStore::br_key("t1", "bl5"), @model.Cancelling)
  finish_cancel(store, bl5, false, BizFatal)
  assert_eq(bl5.branch_status, Some(@model.BizCancelFailed))
  let bl6 = mk_branch("bl6", Some(@model.BeforeTimeout))
  store.branches.set(MemStore::br_key("t1", "bl6"), @model.BeforeTimeout)
  finish_cancel(store, bl6, true, BizFailed)
  assert_eq(bl6.branch_status, Some(@model.TimeoutFailed))
}

///|
test "CAS conflict: stale writer -> ECasConflict with param family (INV-E4 layer-3 / (d))" {
  let store = store_with_txn(Some(@model.Trying))
  let txn = mk_txn(Some(@model.Trying))
  // from 与库内一致 -> 成功
  cas_txn(store, txn.record, @model.Cancelling)
  cas_txn(store, txn.record, @model.CancelSuccess)
  // stale writer：from 传库外状态 -> 0 行 -> ECasConflict
  let stale = mk_txn(Some(@model.Trying))
  match
    catch_err(fn() raise @model.TccError {
      cas_txn(store, stale.record, @model.CancelSuccess)
    }) {
    Some(@model.ECasConflict(txn_id, _branch_id, from, _to)) => {
      assert_eq(txn_id, "t1")
      assert_eq(from, "TRYING")
    }
    _ => abort("expected ECasConflict")
  }
}

///|
test "write_with_retry: <=3 non-CAS retries then success; 3 fails -> Err; CAS error retries zero times (INV-E8 :177-211)" {
  // 2 次瞬时错后成功（第 3 次调用成功）
  let calls : Array[Int32] = []
  let r1 = catch_err(fn() raise @model.TccError {
    write_with_retry(fn() raise @model.TccError {
      calls.push(1)
      if calls.length() <= 2 {
        raise @model.mk_unsettled_branch("t1", "TRANSIENT")
      }
    })
  })
  assert_true(r1 is None)
  assert_eq(calls.length(), 3)
  // 3 次全错 -> 耗尽显式失败
  let calls2 : Array[Int32] = []
  let r2 = catch_err(fn() raise @model.TccError {
    write_with_retry(fn() raise @model.TccError {
      calls2.push(1)
      raise @model.mk_unsettled_branch("t1", "TRANSIENT")
    })
  })
  assert_true(r2 is Some(@model.EUnsettledBranch(_, _)))
  assert_eq(calls2.length(), 3)
  // CAS 冲突不重试：恰 1 次调用
  let calls3 : Array[Int32] = []
  let r3 = catch_err(fn() raise @model.TccError {
    write_with_retry(fn() raise @model.TccError {
      calls3.push(1)
      raise @model.mk_cas_conflict("t1", "b1", "TRYING", "CANCELLING")
    })
  })
  assert_true(r3 is Some(@model.ECasConflict(_, _, _, _)))
  assert_eq(calls3.length(), 1)
}

///|
test "priority routing ①: CONFIRMING -> forced confirm despite rollbackOnly branch (INV-E5 :77-79)" {
  // TryUnknown：rollbackOnly 证据但非 cancelled（confirm 聚合不抛）
  let (store, branches) = store_with_txn_br(Some(@model.Confirming), [
    mk_branch("b1", Some(@model.TryUnknown)),
  ])
  let txn = mk_txn(Some(@model.Confirming))
  match
    end_async(
      store,
      txn,
      branches,
      false,
      true,
      cancel_outcome=fn(_b) { BizSuccess },
      confirm_outcome=fn(_b) { BizSuccess },
    ) {
    // 保守聚合：TRY_UNKNOWN 非 confirmable 未决面 -> CONFIRM_FAILED
    ConfirmDone(@model.ConfirmFailed) => ()
    _ => abort("expected forced confirm")
  }
  // 首跳为 CONFIRMING 方向，绝不写 CANCELLING
  let mut saw_cancelling = false
  for w in store.writes {
    if w.contains("->CANCELLING") {
      saw_cancelling = true
    }
  }
  assert_false(saw_cancelling)
}

///|
test "priority routing ①b/②: CONFIRM_FAILED -> confirm; CANCELLING/CANCEL_FAILED -> force cancel (INV-E5 :81-85)" {
  // CONFIRM_FAILED -> confirm
  let (s1, b1) = store_with_txn_br(Some(@model.ConfirmFailed), [
    mk_branch("b1", Some(@model.Confirming)),
  ])
  match
    end_async(
      s1,
      mk_txn(Some(@model.ConfirmFailed)),
      b1,
      false,
      false,
      cancel_outcome=fn(_b) { BizSuccess },
      confirm_outcome=fn(_b) { BizSuccess },
    ) {
    ConfirmDone(@model.ConfirmSuccess) => ()
    _ => abort("expected confirm")
  }
  // CANCELLING -> cancel（即便 timeout 参数为 false）
  let (s2, b2) = store_with_txn_br(Some(@model.Cancelling), [
    mk_branch("b2", Some(@model.TrySuccess)),
  ])
  match
    end_async(
      s2,
      mk_txn(Some(@model.Cancelling)),
      b2,
      false,
      false,
      cancel_outcome=fn(_b) { BizSuccess },
      confirm_outcome=fn(_b) { BizSuccess },
    ) {
    CancelDone(@model.CancelSuccess) => ()
    _ => abort("expected cancel")
  }
  // CANCEL_FAILED -> cancel
  let (s3, b3) = store_with_txn_br(Some(@model.CancelFailed), [
    mk_branch("b3", Some(@model.CancelFailed)),
  ])
  match
    end_async(
      s3,
      mk_txn(Some(@model.CancelFailed)),
      b3,
      false,
      false,
      cancel_outcome=fn(_b) { BizSuccess },
      confirm_outcome=fn(_b) { BizSuccess },
    ) {
    CancelDone(@model.CancelSuccess) => ()
    _ => abort("expected cancel")
  }
}

///|
test "priority routing ③: timeout + undirected (CREATED/TRYING/TRY_SUCCESS/null) -> cancel (INV-E5 :88-94, 1.6-C6-015)" {
  for
    cur in [
      Some(@model.Created),
      Some(@model.Trying),
      Some(@model.TrySuccess),
      None,
    ] {
    let (store, branches) = store_with_txn_br(cur, [
      mk_branch("b1", Some(@model.TrySuccess)),
    ])
    match
      end_async(
        store,
        mk_txn(cur),
        branches,
        true,
        false,
        cancel_outcome=fn(_b) { BizSuccess },
        confirm_outcome=fn(_b) { BizSuccess },
      ) {
      CancelDone(@model.CancelSuccess) => ()
      _ => abort("expected timeout cancel for undirected state")
    }
  }
}

///|
test "priority routing ④: any-branch rollbackOnly or exec-failure -> cancel; else confirm (INV-E5 :97-107)" {
  // rollbackOnly 分支（TRY_FAILED）-> cancel
  let (s1, b1) = store_with_txn_br(Some(@model.Trying), [
    mk_branch("b1", Some(@model.TryFailed)),
  ])
  match
    end_async(
      s1,
      mk_txn(Some(@model.Trying)),
      b1,
      false,
      false,
      cancel_outcome=fn(_b) { BizSuccess },
      confirm_outcome=fn(_b) { BizSuccess },
    ) {
    CancelDone(@model.CancelSuccess) => ()
    _ => abort("expected cancel")
  }
  // 执行失败 -> cancel（分支干净）
  let (s2, b2) = store_with_txn_br(Some(@model.Trying), [
    mk_branch("b2", Some(@model.TrySuccess)),
  ])
  match
    end_async(
      s2,
      mk_txn(Some(@model.Trying)),
      b2,
      false,
      true,
      cancel_outcome=fn(_b) { BizSuccess },
      confirm_outcome=fn(_b) { BizSuccess },
    ) {
    CancelDone(@model.CancelSuccess) => ()
    _ => abort("expected cancel")
  }
  // 无回滚证据无失败 -> confirm
  let (s3, b3) = store_with_txn_br(Some(@model.Trying), [
    mk_branch("b3", Some(@model.TrySuccess)),
  ])
  match
    end_async(
      s3,
      mk_txn(Some(@model.Trying)),
      b3,
      false,
      false,
      cancel_outcome=fn(_b) { BizSuccess },
      confirm_outcome=fn(_b) { BizSuccess },
    ) {
    ConfirmDone(@model.ConfirmSuccess) => ()
    _ => abort("expected confirm")
  }
}

///|
test "mutual-exclusion guards: do_cancel on confirm-side -> NoOp zero writes; do_confirm on cancel-side/finished -> NoOp (INV-E5 :122-175)" {
  // do_cancel 守卫
  for
    cur in [
      Some(@model.Confirming),
      Some(@model.ConfirmFailed),
      Some(@model.ConfirmSuccess),
      Some(@model.CancelSuccess),
    ] {
    let (store, branches) = store_with_txn_br(cur, [
      mk_branch("b1", Some(@model.TrySuccess)),
    ])
    match
      do_cancel(store, mk_txn(cur), branches, false, outcome=fn(_b) {
        BizSuccess
      }) {
      NoOp(_) => ()
      _ => abort("expected NoOp")
    }
    assert_eq(store.writes.length(), 0)
  }
  // do_confirm 守卫（TIMEOUT_FAILED 亦拦截 confirm）
  for
    cur in [
      Some(@model.Cancelling),
      Some(@model.TimeoutFailed),
      Some(@model.CancelSuccess),
      Some(@model.TimeoutSuccess),
      Some(@model.ConfirmSuccess),
    ] {
    let (store, branches) = store_with_txn_br(cur, [
      mk_branch("b1", Some(@model.TrySuccess)),
    ])
    match
      do_confirm(store, mk_txn(cur), branches, outcome=fn(_b) { BizSuccess }) {
      NoOp(_) => ()
      _ => abort("expected NoOp")
    }
    assert_eq(store.writes.length(), 0)
  }
}

///|
test "conservative aggregation cancel: unsettled -> CANCEL_FAILED, TIMEOUT_FAILED maps CANCEL_FAILED, BIZ first, settled -> CANCEL_SUCCESS (INV-E6 :268-303)" {
  // 未决分支 => CANCEL_FAILED（非朴素成功）
  assert_eq(aggregate_cancel([Some(@model.TrySuccess)]), @model.CancelFailed)
  assert_eq(aggregate_cancel([Some(@model.Trying)]), @model.CancelFailed)
  assert_eq(aggregate_cancel([Some(@model.TryUnknown)]), @model.CancelFailed)
  assert_eq(aggregate_cancel([Some(@model.Confirming)]), @model.CancelFailed)
  // TIMEOUT_FAILED 映射可重试 CANCEL_FAILED
  assert_eq(aggregate_cancel([Some(@model.TimeoutFailed)]), @model.CancelFailed)
  // BIZ_CANCEL_FAILED 优先
  assert_eq(
    aggregate_cancel([Some(@model.BizCancelFailed), Some(@model.CancelFailed)]),
    @model.BizCancelFailed,
  )
  assert_eq(
    aggregate_cancel([Some(@model.BizCancelFailed), Some(@model.TrySuccess)]),
    @model.BizCancelFailed,
  )
  // 全结算（含本方向不驱动 + null 脏分支跳过）-> CANCEL_SUCCESS
  assert_eq(
    aggregate_cancel([
      Some(@model.CancelSuccess),
      Some(@model.ConfirmSuccess),
      Some(@model.Killed),
      Some(@model.TryFailed),
      Some(@model.TimeoutSuccess),
      None,
    ]),
    @model.CancelSuccess,
  )
  // 空集 -> CANCEL_SUCCESS
  assert_eq(aggregate_cancel([]), @model.CancelSuccess)
}

///|
test "conservative aggregation confirm: unsettled -> CONFIRM_FAILED; cancelled-in-confirm raises EInvalidPhase; KILLED settled (INV-E6 :306-334)" {
  assert_eq(
    aggregate_confirm("t1", [Some(@model.ConfirmSuccess), Some(@model.Killed)]),
    @model.ConfirmSuccess,
  )
  // 未决 => CONFIRM_FAILED（非朴素成功）
  assert_eq(
    aggregate_confirm("t1", [Some(@model.TrySuccess)]),
    @model.ConfirmFailed,
  )
  assert_eq(
    aggregate_confirm("t1", [Some(@model.Trying)]),
    @model.ConfirmFailed,
  )
  assert_eq(
    aggregate_confirm("t1", [Some(@model.TryUnknown)]),
    @model.ConfirmFailed,
  )
  // CONFIRM_FAILED 优先
  assert_eq(
    aggregate_confirm("t1", [
      Some(@model.ConfirmSuccess),
      Some(@model.ConfirmFailed),
    ]),
    @model.ConfirmFailed,
  )
  // cancelled 分支 -> 抛（状态机被破坏）
  match
    catch_err(fn() raise @model.TccError {
      let _ = aggregate_confirm("t1", [
        Some(@model.ConfirmSuccess),
        Some(@model.CancelSuccess),
      ])
    }) {
    Some(@model.EInvalidPhase(txn_id, _, _)) => assert_eq(txn_id, "t1")
    _ => abort("expected EInvalidPhase")
  }
  // null 脏分支跳过
  assert_eq(
    aggregate_confirm("t1", [None, Some(@model.ConfirmSuccess)]),
    @model.ConfirmSuccess,
  )
}

///|
test "dirty null-status branch: skipped in decision and aggregation, no failure (INV-E5/E6 :486-490/:273-277)" {
  let (store, branches) = store_with_txn_br(Some(@model.Trying), [
    mk_branch("dirty", None),
  ])
  match
    end_async(
      store,
      mk_txn(Some(@model.Trying)),
      branches,
      false,
      false,
      cancel_outcome=fn(_b) { BizSuccess },
      confirm_outcome=fn(_b) { BizSuccess },
    ) {
    ConfirmDone(@model.ConfirmSuccess) => ()
    _ => abort("expected confirm ignoring dirty branch")
  }
}

///|
test "idempotency triple-layer: direction guard NoOp + phase re-entry + store CAS (INV-E4/E5, (d))" {
  // 层①方向幂等：终态后 end_async 再入 -> NoOp 零写
  let (store, branches) = store_with_txn_br(Some(@model.CancelSuccess), [
    mk_branch("b1", Some(@model.CancelSuccess)),
  ])
  match
    end_async(
      store,
      mk_txn(Some(@model.CancelSuccess)),
      branches,
      false,
      false,
      cancel_outcome=fn(_b) { BizSuccess },
      confirm_outcome=fn(_b) { BizSuccess },
    ) {
    NoOp(_) => ()
    _ => abort("expected NoOp")
  }
  assert_eq(store.writes.length(), 0)
  // 层②相位幂等：begin_confirm 对 CONFIRMING 重入续跑（不报错）
  let store2 = MemStore::new()
  let b = mk_branch("b1", Some(@model.Confirming))
  store2.branches.set(MemStore::br_key("t1", "b1"), @model.Confirming)
  begin_confirm(store2, b)
  assert_eq(b.branch_status, Some(@model.Confirming))
  // 层③存储 CAS：并发 stale writer 撞 0 行 -> ECasConflict
  let store3 = store_with_txn(Some(@model.Cancelling))
  let stale = mk_txn(Some(@model.Trying))
  match
    catch_err(fn() raise @model.TccError {
      cas_txn(store3, stale.record, @model.CancelSuccess)
    }) {
    Some(@model.ECasConflict(_, _, _, _)) => ()
    _ => abort("expected ECasConflict")
  }
}

///|
test "do_cancel direction write retry: transient x2 then success, cancel completes (INV-E8 end-to-end)" {
  let (store, branches) = store_with_txn_br(Some(@model.Trying), [
    mk_branch("b1", Some(@model.TrySuccess)),
  ])
  store.inject_transient(2) // 影响事务状态写（分支写无注入）
  let txn = mk_txn(Some(@model.Trying))
  match do_cancel(store, txn, branches, false, outcome=fn(_b) { BizSuccess }) {
    CancelDone(@model.CancelSuccess) => ()
    _ => abort("expected cancel")
  }
  assert_eq(txn.record.status, Some(@model.CancelSuccess))
}

///|
test "error paths: first-hop CAS conflict propagates structurally (no branch drive); confirm aggregate on cancelled branch fails (INV-E4/E8)" {
  // 首跳 CAS 冲突（库内 CANCELLING，内存副本 TRYING）-> 结构性短路，分支零驱动
  let store = MemStore::new()
  store.txns.set(MemStore::txn_key("default", "t1"), @model.Cancelling)
  let branches = [mk_branch("b1", Some(@model.TrySuccess))]
  store.branches.set(MemStore::br_key("t1", "b1"), @model.TrySuccess)
  match
    catch_err(fn() raise @model.TccError {
      let r0 = do_cancel(store, mk_txn(Some(@model.Trying)), branches, false, outcome=fn(
        _b,
      ) {
        BizSuccess
      })
      let _ = r0
    }) {
    Some(@model.ECasConflict(_, _, _, _)) => ()
    _ => abort("expected ECasConflict short-circuit")
  }
  // 分支未被驱动（无 br: 写）
  let mut drove = false
  for w in store.writes {
    if w.contains("br:") {
      drove = true
    }
  }
  assert_false(drove)
  // 聚合遇 cancelled-in-confirm：do_confirm 不折叠终态直接上行
  let (s2, b2) = store_with_txn_br(Some(@model.Trying), [
    mk_branch("bad", Some(@model.CancelSuccess)),
  ])
  match
    catch_err(fn() raise @model.TccError {
      let r0 = do_confirm(s2, mk_txn(Some(@model.Trying)), b2, outcome=fn(_b) {
        BizSuccess
      })
      let _ = r0
    }) {
    Some(@model.EInvalidPhase(_, _, _)) => ()
    _ => abort("expected EInvalidPhase")
  }
  // 错误面封闭性：其余 2 变体经公开构造 helper（suberror 跨包只读投影）
  assert_eq(@model.mk_direction_conflict("t1"), @model.EDirectionConflict("t1"))
  assert_eq(@model.mk_write_exhausted("t1", 3), @model.EWriteExhausted("t1", 3))
}

///|
test "in-session registry: register/get/suspend projection (INV-E9, (f))" {
  let reg = TccRegistry::new()
  let txn = mk_txn(Some(@model.Trying))
  assert_true(reg.get("t1") is None)
  reg.register(txn)
  match reg.get("t1") {
    Some(t) => assert_eq(t.record.txn_id, "t1")
    None => abort("expected registered txn")
  }
  // suspend 摘除（挂起），恢复经 register 重挂
  assert_true(reg.suspend("t1") is Some(_))
  assert_true(reg.get("t1") is None)
  assert_true(reg.suspend("t1") is None)
  reg.register(txn)
  assert_true(reg.get("t1") is Some(_))
}
