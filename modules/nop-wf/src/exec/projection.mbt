/// INV-E2 可观察投影 + xwf 求值入口 + 抄送 + 参与者解析（WI2 DELTA ①②③④；
/// 上游只读探针锚，path@commit 全形钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   dao/entity/_gen/_NopWfStatusHistory.java——状态历史可观察面
///     （wfId/fromStatus/toStatus/toAppState/changeTime/operatorId；
///     持久化=宿主，仅投影可观察状态，闭裁决 (c)）。
///   dao/entity/_gen/_NopWfWork.java——待办工作项可观察面（workId/wfId/
///     stepId/workType/title/status/ownerId/readTime/finishTime；持久化=宿主）。
///   nop-wf-core xlib oa.xlib（specialType=='cc' 传阅步骤：WhenAllowAgree/
///     Disagree/Reject/Complete 均 false、WhenAllowConfirm/Delegate 均 true；
///     designer WfDesignerConstants.java:59 specialType 词汇含 "cc"）——
///     抄送语义：传阅只读 + 确认（confirm）/委派放行，审批四动作拒绝。
///   NopWfCoreConstants.java ACTION_CONFIRM="confirm"（confirm 动作面）。
///   engine/WfActorAssignSupport.java getAssignmentActors(:101-137)——
///     参与者解析：静态 actorType/actorId/deptId 经宿主 resolver（身份数据
///     靠宿主），不存在 = ERR_WF_ACTOR_NOT_EXISTS；动态（wf-actor: 前缀）
///     解析结果可为 actor 或列表并按 actorKey 去重（addActor :137-155
///     actorKeys Set 面）；voteWeight 逐条目承载。

///|
/// 状态历史条目（_NopWfStatusHistory 可观察面最小投影：wfId/fromStatus/
/// toStatus/operatorId；changeTime/toAppState = 宿主时钟与扩展状态位）。
#derive(Eq)
#derive(Debug)
pub(all) struct StatusHistoryEntry {
  wf_id : String
  from_status_code : Int32
  to_status_code : Int32
  operator_id : String
}

///|
/// 状态历史账本：append-only，逐条经 transition 单调终态 + 动作级双守卫
/// （WorkflowEngineImpl.java:950-951 EXECUTED 终态守卫同源，闭裁决 (c)）。
pub(all) struct StatusHistoryLedger {
  wf_id : String
  entries : Array[StatusHistoryEntry]
}

///|
pub fn StatusHistoryLedger::new(wf_id : String) -> StatusHistoryLedger {
  { wf_id, entries: [], }
}

///|
/// 记录一次状态迁移（守卫失败不落账本）。
pub fn StatusHistoryLedger::record(
  self : StatusHistoryLedger,
  from : @model.StepStatus,
  action : @model.WfAction,
  operator_id : String,
) -> StatusHistoryEntry raise WfError {
  let to = transition(from, action)
  let e = {
    wf_id: self.wf_id,
    from_status_code: from.code(),
    to_status_code: to.code(),
    operator_id,
  }
  self.entries.push(e)
  e
}

///|
/// 待办工作项种类（_NopWfWork.workType 面最小投影：todo=办理 / cc=传阅；
/// designer specialType 词汇同源）。
#derive(Eq)
#derive(Debug)
pub(all) enum WorkType {
  WTodo
  WCc
}

///|
pub fn WorkType::label(self : WorkType) -> String {
  match self {
    WTodo => "todo"
    WCc => "cc"
  }
}

///|
/// 待办工作项（_NopWfWork 可观察面最小投影：workId/wfId/stepId/workType/
/// title/ownerId + readTime/finishTime 布尔化；持久化/时间戳=宿主）。
pub(all) struct WorkItem {
  work_id : String
  wf_id : String
  step_id : String
  work_type : WorkType
  title : String
  owner_id : String
  mut read : Bool
  mut finished : Bool
}

///|
/// 开待办（unread/unfinished 初态）。
pub fn WorkItem::open(
  work_id : String,
  wf_id : String,
  step_id : String,
  work_type : WorkType,
  title : String,
  owner_id : String,
) -> WorkItem {
  {
    work_id,
    wf_id,
    step_id,
    work_type,
    title,
    owner_id,
    read: false,
    finished: false,
  }
}

///|
/// 已读（EVENT_MARK_READ / readTime 投影）。
pub fn WorkItem::mark_read(self : WorkItem) -> Unit {
  self.read = true
}

///|
/// 办结（finishTime 投影；重复办结 = 动作级守卫拒绝）。
pub fn WorkItem::finish(self : WorkItem) -> Unit raise WfError {
  if self.finished {
    raise EActionNotAllowed("finish", self.work_id)
  }
  self.finished = true
}

///|
/// 抄送（cc=传阅）步骤判别：designer specialType == "cc"（oa.xlib 逐字）。
pub fn is_cc_step(special_type : String) -> Bool {
  special_type == "cc"
}

///|
/// cc 语义守卫 + 迁移求值（DELTA ③①合并入口 xwf_eval_action）：
/// - cc 步骤：agree/disagree/reject/complete 拒绝（oa.xlib WhenAllow* 逐字）；
///   confirm = 传阅确认 → Completed；transfer（委派）放行且不改状态（返回
///   原状态）；其余动作按普通迁移矩阵。
/// - 非 cc 步骤：confirm 动作不开放（仅传阅步骤确认），其余走 transition。
pub fn xwf_eval_action(
  special_type : String,
  from : @model.StepStatus,
  action : @model.WfAction,
) -> @model.StepStatus raise WfError {
  if is_cc_step(special_type) {
    match action {
      @model.ActAgree
      | @model.ActDisagree
      | @model.ActReject
      | @model.ActComplete => raise EActionNotAllowed(action.name(), "cc")
      @model.ActConfirm =>
        match from {
          @model.Activated => @model.Completed
          _ => raise EActionNotAllowed("confirm", from.name())
        }
      @model.ActTransfer => from
      _ => transition(from, action)
    }
  } else {
    match action {
      @model.ActConfirm => raise EActionNotAllowed("confirm", from.name())
      _ => transition(from, action)
    }
  }
}

///|
/// xwf 求值统一入口（DELTA ①）：模型查找（stepId）→ cc/迁移求值 → 完成
/// 时取第一条 transition 目标（@end 或下一 step id）。步骤完成前 next=None；
/// 未知 stepId = 动作级守卫拒绝。
pub fn xwf_advance(
  m : @model.XwfModel,
  step_id : String,
  from : @model.StepStatus,
  action : @model.WfAction,
) -> (@model.StepStatus, String?) raise WfError {
  let s = match m.step(step_id) {
    Some(s) => s
    None => raise EActionNotAllowed("advance", step_id)
  }
  let to = xwf_eval_action(s.special_type, from, action)
  let next : String? = match to {
    @model.Completed =>
      match s.transitions {
        [t, ..] => Some(t.to_step)
        [] => None
      }
    _ => None
  }
  (to, next)
}

///|
/// 解析后参与者（WfActorWithWeight 面：actor key + voteWeight）。
#derive(Eq)
#derive(Debug)
pub(all) struct ResolvedActor {
  actor : String
  weight : Int64
}

///|
/// assignment 参与者解析（DELTA ④，WfActorAssignSupport.getAssignmentActors
/// 投影）：静态条目经宿主 resolver(actorType, actorId, deptId) 解析——返回
/// 空集 = ERR_WF_ACTOR_NOT_EXISTS（EActorNotExists）；动态条目（wf-actor:
/// 前缀）解析结果可为多个并按 actor key 去重（addActor actorKeys Set 面，
/// 首见保留）。身份数据靠宿主，本面只承载解析序与去重/缺失守卫。
pub fn resolve_participants(
  a : @model.XwfAssignment,
  resolver : (String, String, String) -> Array[String],
) -> Array[ResolvedActor] raise WfError {
  let out : Array[ResolvedActor] = []
  let seen : Map[String, Bool] = Map::from_array([])
  for item in a.actors {
    let resolved = resolver(item.actor_type, item.actor_id, item.dept_id)
    if !item.is_dynamic() && resolved.length() == 0 {
      raise EActorNotExists(item.actor_type, item.actor_id)
    }
    for key in resolved {
      match seen.get(key) {
        Some(_) => ()
        None => {
          seen.set(key, true)
          out.push({ actor: key, weight: item.vote_weight, })
        }
      }
    }
  }
  out
}
