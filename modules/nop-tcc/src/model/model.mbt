///|
/// INV-T1 分支状态闭集（闭裁决 (b)）：唯一 16 值 TccStatus enum，codes 0..15，
/// 契约来源（path@commit 钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
/// 5b0e96ca2489a6df411df411fd9bd87d782e1d67149e2 下
/// nop-tcc/nop-tcc-api/src/main/java/io/nop/tcc/api/TccStatus.java:15-70。
/// 非两态机投影——单一 enum 承载全部分支生命周期（try/confirm/cancel 半区 +
/// 超时面 + 业务终态 + KILLED）。
#derive(Eq, Debug)
pub(all) enum TccStatus {
  Created // 0
  Trying // 1
  TrySuccess // 2
  TryFailed // 3  // try 失败，不需要 cancel
  TryUnknown // 4  // try 结果未知
  Confirming // 5
  ConfirmFailed // 6
  Cancelling // 7
  CancelFailed // 8
  BeforeTimeout // 9
  TimeoutFailed // 10
  ConfirmSuccess // 11 finished
  CancelSuccess // 12 finished
  BizCancelFailed // 13 finished（业务原因 cancel 失败，无法再重试）
  TimeoutSuccess // 14 finished
  Killed // 15 finished
}

///|
/// INV-T1 code 投影（TccStatus.getCode，:126-129）。
pub fn TccStatus::code(self : TccStatus) -> Int32 {
  match self {
    Created => 0
    Trying => 1
    TrySuccess => 2
    TryFailed => 3
    TryUnknown => 4
    Confirming => 5
    ConfirmFailed => 6
    Cancelling => 7
    CancelFailed => 8
    BeforeTimeout => 9
    TimeoutFailed => 10
    ConfirmSuccess => 11
    CancelSuccess => 12
    BizCancelFailed => 13
    TimeoutSuccess => 14
    Killed => 15
  }
}

///|
/// INV-T1 fromCode（:117-125）：非法 code（<0 或 >=16）返回 None 而非抛错
/// ——脏数据由调用方按 null 安全处理（上游源注释逐句投影）。
pub fn TccStatus::from_code(code : Int32) -> TccStatus? {
  match code {
    0 => Some(Created)
    1 => Some(Trying)
    2 => Some(TrySuccess)
    3 => Some(TryFailed)
    4 => Some(TryUnknown)
    5 => Some(Confirming)
    6 => Some(ConfirmFailed)
    7 => Some(Cancelling)
    8 => Some(CancelFailed)
    9 => Some(BeforeTimeout)
    10 => Some(TimeoutFailed)
    11 => Some(ConfirmSuccess)
    12 => Some(CancelSuccess)
    13 => Some(BizCancelFailed)
    14 => Some(TimeoutSuccess)
    15 => Some(Killed)
    _ => None
  }
}

///|
/// INV-T2 派生谓词 isFinished（:131-135）：CONFIRM_SUCCESS/CANCEL_SUCCESS/
/// BIZ_CANCEL_FAILED/TIMEOUT_SUCCESS/KILLED 五终态。
pub fn TccStatus::is_finished(self : TccStatus) -> Bool {
  match self {
    ConfirmSuccess
    | CancelSuccess
    | BizCancelFailed
    | TimeoutSuccess
    | Killed => true
    _ => false
  }
}

///|
/// INV-T2 派生谓词 isAllowConfirm（:137-139）：TRY_SUCCESS/CONFIRM_SUCCESS。
pub fn TccStatus::is_allow_confirm(self : TccStatus) -> Bool {
  self is (TrySuccess | ConfirmSuccess)
}

///|
/// INV-T2 派生谓词 isInTransaction（:141-142）：非 CREATED 且非 finished。
pub fn TccStatus::is_in_transaction(self : TccStatus) -> Bool {
  self != Created && !self.is_finished()
}

///|
/// INV-T2 派生谓词 isRollbackOnly（:144-145）：isInTransaction 且
/// !isAllowConfirm。
pub fn TccStatus::is_rollback_only(self : TccStatus) -> Bool {
  self.is_in_transaction() && !self.is_allow_confirm()
}

///|
/// INV-T2 派生谓词 isCancelled（:147-151）：TRY_FAILED/CANCEL_SUCCESS/
/// TIMEOUT_SUCCESS/BIZ_CANCEL_FAILED。**TIMEOUT_FAILED 不在列**（:148-149
/// 源注释：超时取消失败的分支必须可以被 cancelAllAsync 重新补偿）。
pub fn TccStatus::is_cancelled(self : TccStatus) -> Bool {
  match self {
    TryFailed | CancelSuccess | TimeoutSuccess | BizCancelFailed => true
    _ => false
  }
}

///|
/// INV-T2 派生谓词 isConfirmed（:153-154）：CONFIRM_SUCCESS。
pub fn TccStatus::is_confirmed(self : TccStatus) -> Bool {
  self is ConfirmSuccess
}

///|
/// INV-T6 未定向态判定（闭裁决 (c)：TccTransaction.isUndirected :478-481
/// 投影——null/CREATED/TRYING/TRY_SUCCESS，既未进 confirm 半区也未进
/// cancel 半区）。null 态（脏数据）属未定向。
pub fn is_undirected(status : TccStatus?) -> Bool {
  match status {
    None => true
    Some(s) => s is (Created | Trying | TrySuccess)
  }
}

///|
/// INV-T3 全局事务记录（闭裁决 (a)）：ITccRecord.java:13-24 四面闭集
/// txnGroup + txnId + tccStatus + expireTime——**无 XID 值对象**，复合键
/// (txn_group, txn_id)。status 为可空面（上游 getTccStatus 可返 null 的
/// 脏数据口径，闭裁决 (d)：null 状态在决策与聚合中跳过）。
pub(all) struct TccRecord {
  txn_group : String
  txn_id : String
  mut status : TccStatus?
  expire_time : Int64
}

///|
/// INV-T3 分支记录（闭裁决 (a)）：ITccBranchRecord.java:15-43 getter 闭集
/// ——txnGroup/txnId/branchId/branchNo/parentBranchId（嵌套分支）/
/// serviceName/serviceMethod/request（ApiRequest 序列化承载，载荷语义=宿主）/
/// confirmMethod/cancelMethod/branchStatus/maxRetryTimes/retryTimes/
/// createTime/updateTime。复合键 (txn_group, txn_id, branch_id, branch_no,
/// parent_branch_id)，无独立 XID 结构体。
pub(all) struct TccBranchRecord {
  txn_group : String
  txn_id : String
  branch_id : String
  branch_no : Int32?
  parent_branch_id : String
  service_name : String
  service_method : String
  request : String
  confirm_method : String
  cancel_method : String
  mut branch_status : TccStatus?
  max_retry_times : Int32?
  retry_times : Int32?
  create_time : Int64
  update_time : Int64
}

///|
/// INV-T3 运行时包装（闭裁决 (a)）：TccTransaction.java:25-46 =
/// initiator 标志 + drivingEpoch（1.6-C3-008 恢复链 fencing 令牌，0 = 非
/// 纪元管理链）+ tccRecord 引擎引用（tccEngine/store 注入面在 exec 包）。
pub(all) struct TccTransaction {
  initiator : Bool
  driving_epoch : Int64
  record : TccRecord
}

///|
/// INV-T4 错误面（闭裁决 (b)(d)）：TccErrors.java:27-29
/// ERR_TCC_STATUS_CAS_CONFLICT（fromStatus/toStatus/txnId/branchId 参数族）
/// + 相位守卫族（ERR_TCC_INVALID_CONFIRM_BRANCH_STATUS /
/// ERR_TCC_INVALID_CANCEL_BRANCH_STATUS）+ 方向/未决/收敛宿主投影。
#derive(Eq, Debug)
pub(all) suberror TccError {
  /// 存储条件更新 0 行——并发冲突或 stale writer（重试必然再次失败，
  /// :183-185 源注释）：txn_id, branch_id/txn_group, from, to
  ECasConflict(String, String, String, String)
  /// 分支相位守卫拒绝（begin 状态闭集外）/ confirm 聚合遇 cancelled 分支
  /// （状态机被破坏）：txn_id, branch_id, status
  EInvalidPhase(String, String, String)
  /// doCancel/doConfirm 互斥面结构性冲突投影：txn_id
  EDirectionConflict(String)
  /// 收敛轮次耗尽仍有未决分支 / 未决面错误投影：txn_id, status
  EUnsettledBranch(String, String)
  /// 首跳方向证据写重试耗尽（≤3，非 CAS 瞬时错）：txn_id, attempts
  EWriteExhausted(String, Int32)
}

///|
/// INV-T4 测试/宿主构造面（suberror 构造子跨包只读——WI9 结论，公开
/// helper 承载构造）。
pub fn mk_cas_conflict(
  txn_id : String,
  branch_id : String,
  from : String,
  to : String,
) -> TccError {
  ECasConflict(txn_id, branch_id, from, to)
}

///|
/// INV-T4 构造面（同上）。
pub fn mk_invalid_phase(
  txn_id : String,
  branch_id : String,
  status : String,
) -> TccError {
  EInvalidPhase(txn_id, branch_id, status)
}

///|
/// INV-T4 构造面（同上）。
pub fn mk_direction_conflict(txn_id : String) -> TccError {
  EDirectionConflict(txn_id)
}

///|
/// INV-T4 构造面（同上）。
pub fn mk_unsettled_branch(txn_id : String, status : String) -> TccError {
  EUnsettledBranch(txn_id, status)
}

///|
/// INV-T4 构造面（同上）。
pub fn mk_write_exhausted(txn_id : String, attempts : Int32) -> TccError {
  EWriteExhausted(txn_id, attempts)
}
