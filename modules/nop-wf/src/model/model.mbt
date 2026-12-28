/// INV-M1 步骤状态生命周期模型面（上游只读探针锚，path@commit 全形钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-wf/nop-wf-core/src/main/java/io/nop/wf/core/_NopWfCoreConstants.java
///     （14 个步骤状态 int 常量：CREATED=0 / SUSPENDED=10 / WAITING=20 /
///      ACTIVATED=30 / EXECUTED=35 / COMPLETED=40 / EXPIRED=50 / FAILED=60 /
///      KILLED=70 / SKIPPED=80 / REJECTED=90 / WITHDRAWN=100 / CANCELLED=110 /
///      TRANSFERRED=120；HISTORY_BOUND=COMPLETED(40)；另 WF_DEF_STATUS 三态、
///      实例级 WF_STATUS_* 同文件、DELEGATE_SCOPE_ALL 常量）
///   store/beans/WorkflowStepRecordBean.java transitToStatus（≥40 终态不可回迁 <40，
///     抛 ERR_WF_INVALID_STEP_STATUS_TRANSITION——迁移守卫在 exec 包，闭裁决 (a)）
///   model/WfExecGroupType.java（五值 none|or-group|and-group|seq-group|vote-group——
///     上游无 SignPolicy enum，闭裁决 (b)）
///   model/WfSubFlowModel.java / _gen/_WfSubFlowStartModel（start/args/return 模型族，
///     闭裁决 (e)）
///
/// 闭裁决 (b)/(f)：本包不依赖 nop-state-machine（已交付面为 fin-voucher 专用
/// StateTable，与 wf 14 态生命周期无同构）；nop-core value 仅承载 WfSubFlowModel
/// args/返回值域。

///|
/// 步骤状态：上游 _NopWfCoreConstants 14 个 int 常量的投影 enum（含 Evidence
/// 生命周期链漏写的 EXECUTED=35，以源码为准）。
#derive(Eq)
#derive(Debug)
pub(all) enum StepStatus {
  Created
  Suspended
  Waiting
  Activated
  Executed
  Completed
  Expired
  Failed
  Killed
  Skipped
  Rejected
  Withdrawn
  Cancelled
  Transferred
}

///|
/// history-bound：上游 HISTORY_BOUND = COMPLETED(40)。code >= 40 的状态为终态，
/// 不得回迁 <40（单调终态规则，exec.transition 承载）。
pub const HISTORY_BOUND : Int32 = 40

///|
pub fn StepStatus::code(self : StepStatus) -> Int32 {
  match self {
    Created => 0
    Suspended => 10
    Waiting => 20
    Activated => 30
    Executed => 35
    Completed => 40
    Expired => 50
    Failed => 60
    Killed => 70
    Skipped => 80
    Rejected => 90
    Withdrawn => 100
    Cancelled => 110
    Transferred => 120
  }
}

///|
pub fn StepStatus::name(self : StepStatus) -> String {
  match self {
    Created => "CREATED"
    Suspended => "SUSPENDED"
    Waiting => "WAITING"
    Activated => "ACTIVATED"
    Executed => "EXECUTED"
    Completed => "COMPLETED"
    Expired => "EXPIRED"
    Failed => "FAILED"
    Killed => "KILLED"
    Skipped => "SKIPPED"
    Rejected => "REJECTED"
    Withdrawn => "WITHDRAWN"
    Cancelled => "CANCELLED"
    Transferred => "TRANSFERRED"
  }
}

///|
pub fn step_status_from_code(c : Int32) -> StepStatus? {
  match c {
    0 => Some(Created)
    10 => Some(Suspended)
    20 => Some(Waiting)
    30 => Some(Activated)
    35 => Some(Executed)
    40 => Some(Completed)
    50 => Some(Expired)
    60 => Some(Failed)
    70 => Some(Killed)
    80 => Some(Skipped)
    90 => Some(Rejected)
    100 => Some(Withdrawn)
    110 => Some(Cancelled)
    120 => Some(Transferred)
    _ => None
  }
}

///|
pub fn StepStatus::is_terminal(self : StepStatus) -> Bool {
  self.code() >= HISTORY_BOUND
}

///|
/// 步骤级动作（状态迁移载体 + 分组内签署动作 + 委派动作；上游
/// ACTION_AGREE / ACTION_DISAGREE / transferToActor / addActor / dueAction 投影）。
#derive(Eq)
#derive(Debug)
pub(all) enum WfAction {
  ActStart
  ActActivate
  ActSuspend
  ActExecute
  ActComplete
  ActReject
  ActFail
  ActExpire
  ActKill
  ActSkip
  ActWithdraw
  ActCancel
  ActAgree
  ActDisagree
  ActAddActor
  ActTransfer
  ActConfirm
}

///|
pub fn WfAction::name(self : WfAction) -> String {
  match self {
    ActStart => "start"
    ActActivate => "activate"
    ActSuspend => "suspend"
    ActExecute => "execute"
    ActComplete => "complete"
    ActReject => "reject"
    ActFail => "fail"
    ActExpire => "expire"
    ActKill => "kill"
    ActSkip => "skip"
    ActWithdraw => "withdraw"
    ActCancel => "cancel"
    ActAgree => "agree"
    ActDisagree => "disagree"
    ActAddActor => "addActor"
    ActTransfer => "transfer"
    ActConfirm => "confirm"
  }
}

///|
/// 执行分组类型：上游 WfExecGroupType 五值投影（闭裁决 (b)——上游无
/// SignPolicy enum；All=and-group / Any=or-group / Quorum·Weighted=vote-group，
/// Evidence 的 SignPolicy{All;Any;Quorum;Weighted} 草图不采用）。
#derive(Eq)
#derive(Debug)
pub(all) enum WfExecGroupType {
  GNone
  GOr
  GAnd
  GSeq
  GVote
}

///|
/// 上游字面值（WfExecGroupType.java：none / or-group / and-group / seq-group /
/// vote-group）。
pub fn WfExecGroupType::label(self : WfExecGroupType) -> String {
  match self {
    GNone => "none"
    GOr => "or-group"
    GAnd => "and-group"
    GSeq => "seq-group"
    GVote => "vote-group"
  }
}

///|
/// none 分组 = 单办理人步骤，无组内聚合语义。
pub fn WfExecGroupType::is_none(self : WfExecGroupType) -> Bool {
  match self {
    GNone => true
    _ => false
  }
}

///|
/// 参与者分配（上游 WfAssignmentActorModel 面：owner + delegate 投影；
/// delegate_ 尾下划线为 return 风格关键字避让家族的既有约定）。
#derive(Eq)
#derive(Debug)
pub(all) struct Assignment {
  owner : String
  delegate_ : String
}

///|
/// 单票（上游 WfActorWithWeight / voteWeight 投影：actor + 权重 + 同意与否）。
#derive(Eq)
#derive(Debug)
pub(all) struct Vote {
  actor : String
  weight : Int64
  decision : Bool
}

///|
/// 步骤模型最小结构面（闭裁决：group type / exec_order / participants /
/// assignee；vote-group 双阈值与 dueTimeExpr 为 exec 包聚合/超时面参数，
/// 不入最小模型面）。
#derive(Eq)
#derive(Debug)
pub(all) struct WfStepModel {
  name : String
  group_type : WfExecGroupType
  exec_order : Int32
  participants : Array[Assignment]
  assignee : String
}

///|
#derive(Eq)
#derive(Debug)
pub(all) struct WfDefinition {
  id : String
  name : String
  steps : Array[WfStepModel]
}

///|
/// 信号状态（闭裁决 (e)：上游 WorkflowEngineImpl.turnSignalOn/Off +
/// _WfSubscribeModel{eventPattern,from,id,source} 投影——signals 就绪集 +
/// 订阅表；pattern 匹配最小投影为全等匹配，通配符=宿主降级）。
pub(all) struct SignalState {
  on : Map[String, Bool]
  subscriptions : Array[String]
}

///|
pub fn SignalState::new() -> SignalState {
  { on: Map::from_array([]), subscriptions: [], }
}

///|
/// 子流程模型（上游 WfSubFlowModel / _WfSubFlowStartModel start/args/return
/// 模型族投影，闭裁决 (e)；return 字段名避让关键字记 return_）。
#derive(Eq)
#derive(Debug)
pub(all) struct WfSubFlowModel {
  start : String
  args : Map[String, @vae.Value]
  return_ : String
}
