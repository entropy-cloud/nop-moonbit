///|
/// INV-E1 注入存储契约（闭裁决 (e)）：持久化 = 注入接口（上游
/// api/ITccRecordStore.java:20-51 投影——dao entity 落 nop-tcc-dao 子模块
/// = 宿主/后续）。全部状态写为条件更新（CAS）：from != 库内当前状态 →
/// 0 行 → ECasConflict 语义冲突（闭裁决 (b)(d)）。
pub(open) trait TccRecordStore {
  /// saveTccRecordAsync：新建事务记录（begin → TRYING）。
  fn save_txn(
    Self,
    txn_group : String,
    txn_id : String,
    initial : @model.TccStatus,
  ) -> Unit raise @model.TccError
  /// updateTccStatusAsync：事务状态条件更新；0 行 → raise ECasConflict。
  fn update_txn_status(
    Self,
    txn_group : String,
    txn_id : String,
    from : @model.TccStatus?,
    to : @model.TccStatus,
  ) -> Unit raise @model.TccError
  /// saveBranchRecordAsync：新建分支记录（beginTry → TRYING）。
  fn save_branch(
    Self,
    branch : @model.TccBranchRecord,
    initial : @model.TccStatus,
  ) -> Unit raise @model.TccError
  /// updateTccBranchStatusAsync：分支状态条件更新；0 行 → raise ECasConflict。
  fn update_branch_status(
    Self,
    txn_group : String,
    txn_id : String,
    branch_id : String,
    from : @model.TccStatus?,
    to : @model.TccStatus,
  ) -> Unit raise @model.TccError
}

///|
/// INV-E8 首跳方向证据写重试上限（闭裁决 (c)：STATUS_WRITE_MAX_ATTEMPTS
/// TccTransaction:211——仅非 CAS 冲突错误，耗尽显式失败）。
pub const STATUS_WRITE_MAX_ATTEMPTS : Int32 = 3

///|
/// INV-E2 可取消判定（闭裁决 (b)：TccRunner.isBranchCancellable :232-236
/// 逐行投影——null → false；isInTransaction && !isCancelled &&
/// !isConfirmed && != KILLED。TRY_SUCCESS 属可取消（业务失败回滚的主要
/// 目标，:229-231 源注释）。
pub fn is_branch_cancellable(status : @model.TccStatus?) -> Bool {
  match status {
    None => false
    Some(s) =>
      s.is_in_transaction() &&
      !s.is_cancelled() &&
      !s.is_confirmed() &&
      s != @model.Killed
  }
}

///|
/// INV-E2 可 confirm 判定（beginConfirm 状态闭集 :92-103 的可驱动投影
/// ——CONFIRM_SUCCESS 已结算不驱动；CONFIRMING/CONFIRM_FAILED 允许重入
/// 续跑；其余（TRY_UNKNOWN/CREATED/TRYING/cancelled/KILLED）不在闭集）。
pub fn is_branch_confirmable(status : @model.TccStatus?) -> Bool {
  match status {
    Some(@model.TrySuccess)
    | Some(@model.Confirming)
    | Some(@model.ConfirmFailed) => true
    _ => false
  }
}

///|
/// INV-E7 状态名投影（错误参数族 status 命名面；null 态 → "null" 脏数据口径）。
fn status_name(status : @model.TccStatus?) -> String {
  match status {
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
/// INV-E3 finishTry 结果面（TccBranchTransaction.finishTryAsync :60-90
/// 投影）：ExecFailed(safe_fail)——异常路径 isSafeFailException 投影
/// （safe_fail=true → TRY_FAILED；否则结果未知 TRY_UNKNOWN）；
/// BizSuccess——无 confirmMethod 即同步确认 CONFIRM_SUCCESS，否则
/// TRY_SUCCESS；BizFailed → TRY_FAILED。
#derive(Eq)
pub(all) enum TryOutcome {
  ExecFailed(Bool)
  BizSuccess
  BizFailed
}

///|
/// INV-E3 finishConfirm 结果面（finishConfirmAsync :112-123）：RpcFailed
/// ——异常完成结果未知 → CONFIRM_FAILED（恢复循环重试）；BizSuccess →
/// CONFIRM_SUCCESS；BizFailed → CONFIRM_FAILED。
#derive(Eq)
pub(all) enum CompOutcome {
  RpcFailed
  BizSuccess
  BizFailed
}

///|
/// INV-E3 finishCancel 结果面（finishCancelAsync :146-167）：RpcFailed →
/// TIMEOUT_FAILED/CANCEL_FAILED（结果未知交恢复循环）；BizSuccess →
/// TIMEOUT_SUCCESS/CANCEL_SUCCESS；BizFatal → BIZ_CANCEL_FAILED（业务
/// 失败不可再重试）；BizFailed → TIMEOUT_FAILED/CANCEL_FAILED。
#derive(Eq)
pub(all) enum CancelOutcome {
  RpcFailed
  BizSuccess
  BizFatal
  BizFailed
}

///|
/// INV-E5 endAsync 决策结果面：NoOp（互斥守卫短路，携带理由）/
/// CancelDone / ConfirmDone（携带折叠终态）。
#derive(Eq, Debug)
pub(all) enum TccDecision {
  NoOp(String)
  CancelDone(@model.TccStatus)
  ConfirmDone(@model.TccStatus)
}

///|
/// INV-E4 分支 CAS 写助手（闭裁决 (b)：落库写经 CAS，0 行 →
/// ECasConflict 语义冲突；成功后推进内存副本状态）。
fn cas_branch(
  store : &TccRecordStore,
  branch : @model.TccBranchRecord,
  to : @model.TccStatus,
) -> Unit raise @model.TccError {
  TccRecordStore::update_branch_status(
    store,
    branch.txn_group,
    branch.txn_id,
    branch.branch_id,
    branch.branch_status,
    to,
  )
  branch.branch_status = Some(to)
}

///|
/// INV-E4 事务 CAS 写助手（updateTccStatusAsync 投影，同形）。
fn cas_txn(
  store : &TccRecordStore,
  record : @model.TccRecord,
  to : @model.TccStatus,
) -> Unit raise @model.TccError {
  TccRecordStore::update_txn_status(
    store,
    record.txn_group,
    record.txn_id,
    record.status,
    to,
  )
  record.status = Some(to)
}

///|
/// INV-E4 beginTry（TccBranchTransaction.beginTryAsync :51-53）：存 TRYING。
pub fn begin_try(
  store : &TccRecordStore,
  branch : @model.TccBranchRecord,
) -> Unit raise @model.TccError {
  TccRecordStore::save_branch(store, branch, @model.Trying)
  branch.branch_status = Some(@model.Trying)
}

///|
/// INV-E4 finishTry（finishTryAsync :60-90 逐行投影，见 TryOutcome）。
pub fn finish_try(
  store : &TccRecordStore,
  branch : @model.TccBranchRecord,
  outcome : TryOutcome,
) -> Unit raise @model.TccError {
  let to : @model.TccStatus = match outcome {
    ExecFailed(safe_fail) =>
      if safe_fail {
        @model.TryFailed
      } else {
        @model.TryUnknown
      }
    BizSuccess =>
      // 无 confirmMethod 即同步确认成功（:72-74）
      if branch.confirm_method.is_empty() {
        @model.ConfirmSuccess
      } else {
        @model.TrySuccess
      }
    BizFailed => @model.TryFailed
  }
  cas_branch(store, branch, to)
}

///|
/// INV-E4 beginConfirm 相位守卫（beginConfirmAsync :92-103）：状态闭集
/// {TRY_SUCCESS, CONFIRMING, CONFIRM_FAILED, CONFIRM_SUCCESS} 否则
/// EInvalidPhase（ERR_TCC_INVALID_CONFIRM_BRANCH_STATUS 参数族）——
/// CONFIRMING/CONFIRM_FAILED 允许重入续跑（confirm 开始后必须重试到
/// 最终成功）；守卫通过 → CAS 写 CONFIRMING。
pub fn begin_confirm(
  store : &TccRecordStore,
  branch : @model.TccBranchRecord,
) -> Unit raise @model.TccError {
  match branch.branch_status {
    Some(@model.TrySuccess)
    | Some(@model.Confirming)
    | Some(@model.ConfirmFailed)
    | Some(@model.ConfirmSuccess) =>
      cas_branch(store, branch, @model.Confirming)
    other =>
      raise @model.mk_invalid_phase(
        branch.txn_id,
        branch.branch_id,
        status_name(other),
      )
  }
}

///|
/// INV-E4 finishConfirm（finishConfirmAsync :112-123 逐行投影）。
pub fn finish_confirm(
  store : &TccRecordStore,
  branch : @model.TccBranchRecord,
  outcome : CompOutcome,
) -> Unit raise @model.TccError {
  let to : @model.TccStatus = match outcome {
    RpcFailed => @model.ConfirmFailed
    BizSuccess => @model.ConfirmSuccess
    BizFailed => @model.ConfirmFailed
  }
  cas_branch(store, branch, to)
}

///|
/// INV-E4 beginCancel 相位守卫（beginCancelAsync :140-145）：可取消判定
/// isBranchCancellable（含 TRY_SUCCESS）否则 EInvalidPhase
/// （ERR_TCC_INVALID_CANCEL_BRANCH_STATUS）；timeout 路径 → BEFORE_TIMEOUT
/// 否则 CANCELLING（:146-148）。
pub fn begin_cancel(
  store : &TccRecordStore,
  branch : @model.TccBranchRecord,
  timeout : Bool,
) -> Unit raise @model.TccError {
  if is_branch_cancellable(branch.branch_status) {
    cas_branch(
      store,
      branch,
      if timeout {
        @model.BeforeTimeout
      } else {
        @model.Cancelling
      },
    )
  } else {
    raise @model.mk_invalid_phase(
      branch.txn_id,
      branch.branch_id,
      status_name(branch.branch_status),
    )
  }
}

///|
/// INV-E4 finishCancel（finishCancelAsync :146-167 逐行投影，见
/// CancelOutcome）。
pub fn finish_cancel(
  store : &TccRecordStore,
  branch : @model.TccBranchRecord,
  timeout : Bool,
  outcome : CancelOutcome,
) -> Unit raise @model.TccError {
  let to : @model.TccStatus = match outcome {
    RpcFailed =>
      if timeout {
        @model.TimeoutFailed
      } else {
        @model.CancelFailed
      }
    BizSuccess =>
      if timeout {
        @model.TimeoutSuccess
      } else {
        @model.CancelSuccess
      }
    BizFatal => @model.BizCancelFailed
    BizFailed =>
      if timeout {
        @model.TimeoutFailed
      } else {
        @model.CancelFailed
      }
  }
  cas_branch(store, branch, to)
}

///|
/// INV-E8 首跳方向证据写有限重试（TccTransaction.retryStatusWrite
/// :177-211 逐句投影）：CAS 冲突是语义冲突（并发 writer 已改状态）不
/// 重试直接失败；非 CAS 瞬时错重试至 STATUS_WRITE_MAX_ATTEMPTS=3，耗尽
/// 后显式失败（不吞）。
pub fn write_with_retry(
  write : () -> Unit raise @model.TccError,
) -> Unit raise @model.TccError {
  retry_loop(write, 1)
}

///|
fn retry_loop(
  write : () -> Unit raise @model.TccError,
  attempt : Int32,
) -> Unit raise @model.TccError {
  write() catch {
    e =>
      match e {
        // CAS 冲突重试必然再次失败（:183-185 源注释）
        @model.ECasConflict(_, _, _, _) => raise e
        _ =>
          if attempt >= STATUS_WRITE_MAX_ATTEMPTS {
            raise e
          } else {
            retry_loop(write, attempt + 1)
          }
      }
  }
}

///|
/// INV-E6 cancel 方向批量驱动（TccRunner.cancelAllAsync :238-257 投影）：
/// 跳过不可取消分支（已取消/已 confirm/TRY_FAILED/KILLED——此前只跳过
/// isCancelled 导致 CONFIRM_SUCCESS 分支同步抛异常的缺陷已内建排除）；
/// 逐分支隔离（单分支存储失败不中断其余分支驱动，首轮错误上行）。
pub fn cancel_all(
  store : &TccRecordStore,
  branches : Array[@model.TccBranchRecord],
  timeout : Bool,
  outcome~ : (@model.TccBranchRecord) -> CancelOutcome,
) -> Unit raise @model.TccError {
  let mut first_err : @model.TccError? = None
  for branch in branches {
    if !is_branch_cancellable(branch.branch_status) {
      continue
    }
    // 逐分支隔离（:247-254 per-branch try/catch 投影）
    try {
      begin_cancel(store, branch, timeout)
      finish_cancel(store, branch, timeout, outcome(branch))
    } catch {
      e => if first_err is None { first_err = Some(e) }
    }
  }
  match first_err {
    Some(e) => raise e
    None => ()
  }
}

///|
/// INV-E6 confirm 方向批量驱动（confirmAllAsync 同形投影）：跳过不可
/// confirm 分支（INV-E2 可 confirm 闭集）。
pub fn confirm_all(
  store : &TccRecordStore,
  branches : Array[@model.TccBranchRecord],
  outcome~ : (@model.TccBranchRecord) -> CompOutcome,
) -> Unit raise @model.TccError {
  let mut first_err : @model.TccError? = None
  for branch in branches {
    if !is_branch_confirmable(branch.branch_status) {
      continue
    }
    try {
      begin_confirm(store, branch)
      finish_confirm(store, branch, outcome(branch))
    } catch {
      e => if first_err is None { first_err = Some(e) }
    }
  }
  match first_err {
    Some(e) => raise e
    None => ()
  }
}

///|
/// INV-E6 cancel 方向聚合结算表（闭裁决 (c)：TccRunner.
/// aggregateCancelBranchStatus :268-303 逐行投影——保守聚合：
/// BIZ_CANCEL_FAILED > CANCEL_FAILED（含 TIMEOUT_FAILED 映射）> 未决态
/// （本方向可驱动且仍在事务中态）→ CANCEL_FAILED；全结算 →
/// CANCEL_SUCCESS；null 态脏分支跳过（:273-277 WARN 投影）。
pub fn aggregate_cancel(
  statuses : Array[@model.TccStatus?],
) -> @model.TccStatus {
  for status in statuses {
    match status {
      None => continue
      Some(@model.BizCancelFailed) => return @model.BizCancelFailed
      Some(@model.CancelFailed) => return @model.CancelFailed
      // 超时取消失败聚合为可重试的 CANCEL_FAILED（:280-283）
      Some(@model.TimeoutFailed) => return @model.CancelFailed
      Some(s) =>
        // 本方向不驱动它 → 已结算；可驱动但未决 → 资源未释放不得计成功
        if !is_branch_cancellable(Some(s)) {
          continue
        } else {
          return @model.CancelFailed
        }
    }
  }
  @model.CancelSuccess
}

///|
/// INV-E6 confirm 方向聚合结算表（aggregateConfirmBranchStatus :306-334
/// 投影）：CONFIRM_FAILED 优先；**cancelled 分支 → EInvalidPhase 抛错**
/// （状态机被破坏，:322-328）；CONFIRM_SUCCESS/KILLED 已结算；其余一律
/// CONFIRM_FAILED（未驱动/驱动中/未知不得计成功）；null 脏分支跳过。
pub fn aggregate_confirm(
  txn_id : String,
  statuses : Array[@model.TccStatus?],
) -> @model.TccStatus raise @model.TccError {
  for status in statuses {
    match status {
      None => continue
      Some(@model.ConfirmFailed) => return @model.ConfirmFailed
      Some(s) => {
        if s.is_cancelled() {
          raise @model.mk_invalid_phase(txn_id, "", status_name(Some(s)))
        }
        if s is (@model.ConfirmSuccess | @model.Killed) {
          continue
        }
        return @model.ConfirmFailed
      }
    }
  }
  @model.ConfirmSuccess
}

///|
/// INV-E5 isRollbackOnly（TccTransaction.isRollbackOnly :483-501 投影）：
/// 任一分支 rollbackOnly → true；null 态脏分支跳过（不参与决策，
/// :486-490 WARN 投影）。
pub fn is_rollback_only(branches : Array[@model.TccBranchRecord]) -> Bool {
  for branch in branches {
    match branch.branch_status {
      None => continue
      Some(s) => if s.is_rollback_only() { return true }
    }
  }
  false
}

///|
/// INV-E5 doCancel（TccTransaction.doCancelAsync :122-145 投影）：
/// ①互斥守卫——curStatus∈{CONFIRMING,CONFIRM_FAILED} 或已 confirmed →
/// NoOp；已 cancelled/finished → NoOp；null 脏态不命中拦截按普通
/// cancel 路径；②首跳方向证据写 CANCELLING（≤3 非 CAS 重试，CAS 冲突
/// 结构性短路传播）；③批量驱动；④保守聚合 + 终态 CAS 折叠。
pub fn do_cancel(
  store : &TccRecordStore,
  txn : @model.TccTransaction,
  branches : Array[@model.TccBranchRecord],
  timeout : Bool,
  outcome~ : (@model.TccBranchRecord) -> CancelOutcome,
) -> TccDecision raise @model.TccError {
  match txn.record.status {
    Some(@model.Confirming) | Some(@model.ConfirmFailed) =>
      return NoOp("confirm-side-active")
    Some(s) => {
      if s.is_confirmed() {
        return NoOp("confirmed")
      }
      if s.is_cancelled() || s.is_finished() {
        return NoOp("cancelled-or-finished")
      }
    }
    None => ()
  }
  write_with_retry(fn() raise @model.TccError {
    cas_txn(store, txn.record, @model.Cancelling)
  })
  cancel_all(store, branches, timeout, outcome~)
  let statuses : Array[@model.TccStatus?] = branches.map(fn(b) {
    b.branch_status
  })
  let fin = aggregate_cancel(statuses)
  write_with_retry(fn() raise @model.TccError {
    cas_txn(store, txn.record, fin)
  })
  CancelDone(fin)
}

///|
/// INV-E5 doConfirm（TccTransaction.doConfirmAsync :147-175 投影）：互斥
/// 守卫——CANCELLING/TIMEOUT_FAILED/cancelled → NoOp（cancel 已开始不允许
/// confirm）；finished → NoOp；首跳 CONFIRMING + 驱动 + 保守聚合 +
/// 终态折叠（聚合遇 cancelled 分支 EInvalidPhase 上行不折叠）。
pub fn do_confirm(
  store : &TccRecordStore,
  txn : @model.TccTransaction,
  branches : Array[@model.TccBranchRecord],
  outcome~ : (@model.TccBranchRecord) -> CompOutcome,
) -> TccDecision raise @model.TccError {
  match txn.record.status {
    Some(@model.Cancelling) | Some(@model.TimeoutFailed) =>
      return NoOp("cancel-side-active")
    Some(s) => {
      if s.is_cancelled() {
        return NoOp("cancelled")
      }
      if s.is_finished() {
        return NoOp("finished")
      }
    }
    None => ()
  }
  write_with_retry(fn() raise @model.TccError {
    cas_txn(store, txn.record, @model.Confirming)
  })
  confirm_all(store, branches, outcome~)
  let statuses : Array[@model.TccStatus?] = branches.map(fn(b) {
    b.branch_status
  })
  let fin = aggregate_confirm(txn.record.txn_id, statuses)
  write_with_retry(fn() raise @model.TccError {
    cas_txn(store, txn.record, fin)
  })
  ConfirmDone(fin)
}

///|
/// INV-E5 endAsync 方向优先路由（闭裁决 (c)：TccTransaction.endAsync
/// :73-121 逐段投影——非朴素 all-confirm/any-cancel）：
/// ①curStatus∈{CONFIRMING,CONFIRM_FAILED} → 强制 confirm（confirm 开始后
/// 不允许回滚）；②curStatus∈{CANCELLING,CANCEL_FAILED} → 强制 cancel
/// （cancel 开始后不允许 confirm）；③timeout 且未定向态（null/CREATED/
/// TRYING/TRY_SUCCESS，1.6-C6-015：超时恢复无回滚证据一律回滚）→ cancel；
/// ④任一分支 rollbackOnly 或执行失败 → cancel，否则 confirm。
pub fn end_async(
  store : &TccRecordStore,
  txn : @model.TccTransaction,
  branches : Array[@model.TccBranchRecord],
  timeout : Bool,
  exec_failed : Bool,
  cancel_outcome~ : (@model.TccBranchRecord) -> CancelOutcome,
  confirm_outcome~ : (@model.TccBranchRecord) -> CompOutcome,
) -> TccDecision raise @model.TccError {
  let cur = txn.record.status
  match cur {
    Some(@model.Confirming) | Some(@model.ConfirmFailed) =>
      return do_confirm(store, txn, branches, outcome=confirm_outcome)
    _ => ()
  }
  match cur {
    Some(@model.Cancelling) | Some(@model.CancelFailed) =>
      return do_cancel(store, txn, branches, timeout, outcome=cancel_outcome)
    _ => ()
  }
  if timeout && @model.is_undirected(cur) {
    return do_cancel(store, txn, branches, timeout, outcome=cancel_outcome)
  }
  if is_rollback_only(branches) || exec_failed {
    do_cancel(store, txn, branches, timeout, outcome=cancel_outcome)
  } else {
    do_confirm(store, txn, branches, outcome=confirm_outcome)
  }
}

///|
/// INV-E9 会话内注册表投影（闭裁决 (f)：core/impl/TccTransactionRegistry
/// :17-74 为 IContext 属性域宿主机制 → 投影为注入的会话内注册表——
/// register 挂载 / get 取回 / suspend 摘除（挂起）+ re-register 恢复；
/// 跨请求传播 = 宿主）。
pub(all) struct TccRegistry {
  mut txns : Map[String, @model.TccTransaction]
}

///|
/// INV-E9 构造。
pub fn TccRegistry::new() -> TccRegistry {
  { txns: Map([]), }
}

///|
/// INV-E9 挂载（registry.register 投影）。
pub fn TccRegistry::register(
  self : TccRegistry,
  txn : @model.TccTransaction,
) -> Unit {
  self.txns.set(txn.record.txn_id, txn)
}

///|
/// INV-E9 取回（registry.resume 查询半投影）。
pub fn TccRegistry::get(
  self : TccRegistry,
  txn_id : String,
) -> @model.TccTransaction? {
  self.txns.get(txn_id)
}

///|
/// INV-E9 摘除挂起（registry.suspend 投影——取出即离场，恢复经
/// register 重挂）。
pub fn TccRegistry::suspend(
  self : TccRegistry,
  txn_id : String,
) -> @model.TccTransaction? {
  let v = self.txns.get(txn_id)
  let _ = self.txns.remove(txn_id)
  v
}
