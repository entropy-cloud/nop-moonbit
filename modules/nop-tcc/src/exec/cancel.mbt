/// INV-C10 cancel 失败路径转移 + 幂等守卫面（WI3 闭裁决 (c) 切片 2；上游
/// 只读探针锚，path@commit 钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-tcc/nop-tcc-api/.../TccStatus.java——CANCEL_FAILED(8)/
///   BIZ_CANCEL_FAILED(13)/TIMEOUT_FAILED(10) 均非 isCancelled（:147-151
///   源注释：超时取消失败的分支必须可以被 cancelAllAsync 重新补偿），
///   BIZ_CANCEL_FAILED 属 finished 终态（业务原因 cancel 失败，无法再
///   重试）。
///   core/impl/TccRunner.java——cancelAllAsync :238-257 跳过不可取消分支；
///   aggregateCancelBranchStatus :268-303 保守聚合（BIZ_CANCEL_FAILED >
///   CANCEL_FAILED（含 TIMEOUT_FAILED 映射）> 未决 → CANCEL_FAILED；
///   全结算 → CANCEL_SUCCESS；null 脏分支跳过 :273-277）。
///   core/impl/TccTransaction.java——doCancelAsync :122-145 互斥守卫 +
///   endAsync :73-121 强制 cancel 闭集（CANCELLING/CANCEL_FAILED → 强制
///   cancel，cancel 开始后不允许 confirm）。
///   五个核心测试文件（TestTccTransactionEndStates /
///   TestTccBranchTransactionSemantics / TestTccRunner /
///   TestTccEngineTransactions / TestTccLedgerCleanup_C10_007）语义面：
///   cancel 失败态的恢复重驱动 + 已补偿分支幂等跳过 + BIZ 终态不可重驱。
///
/// 投影裁决：本文件只增补切片缺口——重复补偿决策表（幂等守卫）、
/// cancel-failure 恢复重驱动闭集入口、按决策表驱动的幂等 cancel-all；
/// 基础转移（begin_cancel/finish_cancel/aggregate_cancel）与互斥守卫在
/// exec.mbt 已交付（INV-E4/E5/E6），零重做。

///|
/// INV-C10 重复补偿决策（幂等守卫表，cancelAllAsync 跳过半区 +
/// isCancelled/isFinished 语义投影）：
/// - ReDrive：cancel 方向可驱动/可重驱——TRYING/TRY_SUCCESS/TRY_UNKNOWN/
///   CANCELLING/**CANCEL_FAILED**/**BEFORE_TIMEOUT**/**TIMEOUT_FAILED**
///   （取消失败必须可重新补偿，:148-149 源注释）；
/// - NoBizRetry：BIZ_CANCEL_FAILED——finished 终态，业务原因 cancel 失败
///   不可再重试（TestTccLedgerCleanup_C10_007 语义：仅清理路径可达）；
/// - NoOpDone：已补偿（CANCEL_SUCCESS/TIMEOUT_SUCCESS——幂等跳过）、
///   已结算/不可取消（CREATED/TRY_FAILED/CONFIRM_SUCCESS/KILLED）、
///   confirm 侧活跃（CONFIRMING/CONFIRM_FAILED——confirm 开始后不允许
///   回滚）、null 脏分支（:273-277 WARN 跳过）。
#derive(Eq)
#derive(Debug)
pub(all) enum CancelRepeatDecision {
  ReDrive
  NoOpDone
  NoBizRetry
}

///|
/// INV-C10 决策表纯函数（对 16 态闭集 + null 脏态全判定）。
pub fn cancel_repeat_decision(
  status : @model.TccStatus?,
) -> CancelRepeatDecision {
  match status {
    None => NoOpDone
    Some(@model.Created) => NoOpDone
    Some(@model.Trying) => ReDrive
    Some(@model.TrySuccess) => ReDrive
    Some(@model.TryFailed) => NoOpDone
    Some(@model.TryUnknown) => ReDrive
    Some(@model.Confirming) => NoOpDone
    Some(@model.ConfirmFailed) => NoOpDone
    Some(@model.Cancelling) => ReDrive
    Some(@model.CancelFailed) => ReDrive
    Some(@model.BeforeTimeout) => ReDrive
    Some(@model.TimeoutFailed) => ReDrive
    Some(@model.ConfirmSuccess) => NoOpDone
    Some(@model.CancelSuccess) => NoOpDone
    Some(@model.BizCancelFailed) => NoBizRetry
    Some(@model.TimeoutSuccess) => NoOpDone
    Some(@model.Killed) => NoOpDone
  }
}

///|
/// INV-C10 cancel-failure 恢复重驱动闭集入口（恢复扫描器 resume 半区
/// 投影）：仅接受 cancel 失败族 + 在途取消态
/// {CANCEL_FAILED, TIMEOUT_FAILED, CANCELLING, BEFORE_TIMEOUT}——闭集外
/// （已补偿幂等态 / BIZ 终态 / 其它任何态）按相位守卫拒绝
/// ERR_TCC_INVALID_CANCEL_BRANCH_STATUS 参数族。守卫通过 → 复用已交付
/// begin_cancel（重写方向证据）+ finish_cancel 驱动补偿，返回折叠后
/// 分支状态。
pub fn recover_cancel(
  store : &TccRecordStore,
  branch : @model.TccBranchRecord,
  timeout : Bool,
  outcome~ : (@model.TccBranchRecord) -> CancelOutcome,
) -> @model.TccStatus raise @model.TccError {
  match branch.branch_status {
    Some(@model.CancelFailed)
    | Some(@model.TimeoutFailed)
    | Some(@model.Cancelling)
    | Some(@model.BeforeTimeout) => ()
    other =>
      raise @model.mk_invalid_phase(
        branch.txn_id,
        branch.branch_id,
        status_name(other),
      )
  }
  begin_cancel(store, branch, timeout)
  finish_cancel(store, branch, timeout, outcome(branch))
  match branch.branch_status {
    Some(s) => s
    None => raise @model.mk_unsettled_branch(branch.txn_id, "null")
  }
}

///|
/// INV-C10 按决策表驱动的幂等 cancel-all（cancelAllAsync 重入半区投影）：
/// 逐分支查 cancel_repeat_decision——仅 ReDrive 驱动（begin_cancel +
/// finish_cancel），NoOpDone/NoBizRetry 幂等跳过（已补偿分支重复 cancel
/// 不落任何状态写、BIZ 终态永不重驱）；逐分支隔离（单分支存储失败不中
/// 断其余分支驱动，首轮错误上行，:247-254 投影）。
pub fn cancel_all_idempotent(
  store : &TccRecordStore,
  branches : Array[@model.TccBranchRecord],
  timeout : Bool,
  outcome~ : (@model.TccBranchRecord) -> CancelOutcome,
) -> Unit raise @model.TccError {
  let mut first_err : @model.TccError? = None
  for branch in branches {
    if !(cancel_repeat_decision(branch.branch_status) is ReDrive) {
      continue
    }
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
