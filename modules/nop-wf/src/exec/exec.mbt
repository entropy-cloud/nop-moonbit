/// INV-E1 执行编排纯逻辑面（上游只读探针锚，path@commit 全形钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-wf/nop-wf-core/src/main/java/io/nop/wf/core/
///     store/beans/WorkflowStepRecordBean.java transitToStatus（单调终态规则：
///     当前状态 >= HISTORY_BOUND(40) 禁止回迁 <40，抛
///     ERR_WF_INVALID_STEP_STATUS_TRANSITION param fromStatus/toStatus；
///     同错误在 dao NopWfStepInstance.java 镜像——守卫是「单调规则 + 动作级
///     守卫」而非闭合迁移矩阵，闭裁决 (a)）
///     NopWfCoreErrors.java（ERR_WF_NOT_ALLOW_ACTION_IN_CURRENT_STEP_STATUS——
///     动作级守卫错误面）
///     engine/ExecGroupSupport.java isVoteGroupComplete / isVoteGroupReject /
///     activateNextSeqStep（闭裁决 (b)：成员 voteWeight 缺省 1；
///     isExcludeInExecGroup()=已取消/已转交成员不计票不进分母；双阈值
///     passWeight（绝对）或 passPercent（比例，二者皆缺省 0.5，判定
///     complete*1.0/total >= passPercent）；顺序签=seq-group 按 execOrder 激活
///     同组下一个 WAITING 成员）
///     WorkflowEngineImpl.java addActor(:1164) / turnSignalOn(:856) /
///     turnSignalOff(:913) + ERR_WF_ACTION_NOT_ALLOWED_WHEN_SIGNAL_NOT_READY
///     nop-wf-scheduler/.../WfTaskScanner.java:461/569（退避源形
///     min(60_000L * (1L << min(failures-1, 12)), 3_600_000L)，常量 :63-65——
///     Evidence 草图 60s<<n 差一次移位已按源形钉定，闭裁决 (d)）；
///     dueTimeExpr 到点后调用步骤配置 dueAction（缺失 WARN 无副作用，无内置
///     自动升级——action-deadline-ms 调度属宿主，闭裁决 (d)/(g)）
///
/// 投影裁决：投票幂等键 (stepId, actor, action)（上游无独立幂等键——语义锚 =
/// history-bound 单调终态守卫双保险，闭裁决 (c)）；表达式钩子经 nop-xlang
/// eval(Expr, Env) 求值（闭裁决 (f)）；nop-state-machine 不复用（闭裁决 (f)）。

///|
#derive(Eq)
#derive(Debug)
pub(all) suberror WfError {
  /// 单调终态规则违例（ERR_WF_INVALID_STEP_STATUS_TRANSITION：from / to）
  EInvalidTransition(String, String)
  /// 动作级守卫（ERR_WF_NOT_ALLOW_ACTION_IN_CURRENT_STEP_STATUS：action / status）
  EActionNotAllowed(String, String)
  /// 投票幂等键重复（(stepId, actor, action) 已存在）
  EDuplicateVote(String)
  /// 信号未就绪（ERR_WF_ACTION_NOT_ALLOWED_WHEN_SIGNAL_NOT_READY）
  ESignalNotReady(String)
  /// dueTimeExpr 求值失败
  EDueEval(String)
  /// 子流程重复汇收 / 非等待态汇收
  ESubFlowPhase(String)
  /// 参与者不存在（ERR_WF_ACTOR_NOT_EXISTS：actorType / actorId）
  EActorNotExists(String, String)
}

///|
/// 退避常量（WfTaskScanner.java:63-65 逐字投影）。
pub const BACKOFF_BASE_MS : Int64 = 60_000L

///|
pub const BACKOFF_MAX_MS : Int64 = 3_600_000L

///|
pub const BACKOFF_MAX_SHIFT : Int64 = 12L

///|
/// 迁移守卫（闭裁决 (a)）：单调终态规则 + 动作级守卫双守卫，非闭合矩阵。
/// 1) 当前状态 >= 40（终态）时任何动作均拒绝（EInvalidTransition——终态不可
///    离开、不可回迁 <40）；
/// 2) 动作不在当前状态允许集时拒绝（EActionNotAllowed）。
pub fn transition(
  from : @model.StepStatus,
  action : @model.WfAction,
) -> @model.StepStatus raise WfError {
  if from.is_terminal() {
    raise EInvalidTransition(from.name(), action.name())
  }
  let target : @model.StepStatus? = match action {
    @model.ActStart =>
      match from {
        @model.Created => Some(@model.Activated)
        _ => None
      }
    @model.ActActivate =>
      match from {
        @model.Waiting | @model.Suspended => Some(@model.Activated)
        _ => None
      }
    @model.ActSuspend =>
      match from {
        @model.Activated => Some(@model.Suspended)
        _ => None
      }
    @model.ActExecute =>
      match from {
        @model.Activated => Some(@model.Executed)
        _ => None
      }
    @model.ActComplete =>
      match from {
        @model.Activated | @model.Executed => Some(@model.Completed)
        _ => None
      }
    @model.ActReject =>
      match from {
        @model.Activated | @model.Executed => Some(@model.Rejected)
        _ => None
      }
    @model.ActFail =>
      match from {
        @model.Activated | @model.Executed => Some(@model.Failed)
        _ => None
      }
    @model.ActExpire =>
      match from {
        @model.Activated | @model.Waiting | @model.Suspended =>
          Some(@model.Expired)
        _ => None
      }
    @model.ActKill =>
      match from {
        @model.Created
        | @model.Waiting
        | @model.Activated
        | @model.Suspended
        | @model.Executed => Some(@model.Killed)
        _ => None
      }
    @model.ActSkip =>
      match from {
        @model.Waiting => Some(@model.Skipped)
        _ => None
      }
    @model.ActWithdraw =>
      match from {
        @model.Activated | @model.Waiting => Some(@model.Withdrawn)
        _ => None
      }
    @model.ActCancel =>
      match from {
        @model.Created
        | @model.Waiting
        | @model.Activated
        | @model.Suspended
        | @model.Executed => Some(@model.Cancelled)
        _ => None
      }
    // 签署/委派/确认动作为组内与分配面操作，不直接驱动步骤状态
    // （confirm 仅传阅/cc 步骤经 xwf_eval_action 承载完成语义）
    @model.ActAgree
    | @model.ActDisagree
    | @model.ActAddActor
    | @model.ActTransfer
    | @model.ActConfirm => None
  }
  // 终态来源守卫已在函数头拦截（from >= 40 不可离开，即不可回迁 <40）
  match target {
    Some(to) => to
    None => raise EActionNotAllowed(action.name(), from.name())
  }
}

///|
/// 投票幂等键：上游无独立幂等键，(stepId, actor, action) 为 MoonBit 投影
/// 要求（闭裁决 (c)；语义锚 = history-bound 终态守卫）。
pub fn vote_key(step_id : String, actor : String, action : String) -> String {
  "\{step_id}|\{actor}|\{action}"
}

///|
/// 投票账本：键 (stepId, actor, action) → Vote + 步骤状态码投影。
/// record 双守卫：终态（>=40）拒绝（EActionNotAllowed）+ 幂等键重复拒绝
/// （EDuplicateVote）。
pub(all) struct VoteLedger {
  step_id : String
  mut status_code : Int32
  votes : Map[String, @model.Vote]
}

///|
pub fn VoteLedger::new(step_id : String, status_code : Int32) -> VoteLedger {
  { step_id, status_code, votes: Map::from_array([]), }
}

///|
pub fn VoteLedger::set_status(self : VoteLedger, code : Int32) -> Unit {
  self.status_code = code
}

///|
pub fn VoteLedger::record(
  self : VoteLedger,
  actor : String,
  action : String,
  decision : Bool,
  weight : Int64,
) -> Unit raise WfError {
  if self.status_code >= @model.HISTORY_BOUND {
    raise EActionNotAllowed(action, self.status_code.to_string())
  }
  let k = vote_key(self.step_id, actor, action)
  match self.votes.get(k) {
    Some(_) => raise EDuplicateVote(k)
    None => self.votes.set(k, { actor, weight, decision, })
  }
}

///|
/// 分组成员（上游 _WfAssignmentActorModel voteWeight 缺省 1 +
/// isExcludeInExecGroup 投影：cancelled/transferred 成员 excluded=true，
/// 不计票不进分母；done 承载 seq-group 已完成面）。
#derive(Eq)
#derive(Debug)
pub(all) struct Member {
  actor : String
  weight : Int64
  exec_order : Int32
  excluded : Bool
  done : Bool
}

///|
pub fn Member::new(
  actor : String,
  weight : Int64,
  exec_order : Int32,
) -> Member {
  { actor, weight, exec_order, excluded: false, done: false, }
}

///|
/// vote-group 双阈值配置（闭裁决 (b)：passWeight 绝对权重 或 passPercent
/// 比例；二者皆缺省时 passPercent=0.5）。
#derive(Eq)
#derive(Debug)
pub(all) struct VoteConfig {
  pass_weight : Int64?
  pass_percent : Double?
}

///|
pub fn VoteConfig::default() -> VoteConfig {
  { pass_weight: None, pass_percent: None, }
}

///|
/// 有效通过比例：显式 passPercent 优先；皆缺省 0.5；仅配 passWeight 时比例
/// 分支关闭（哨兵 -1.0）。
fn effective_percent(cfg : VoteConfig) -> Double {
  match cfg.pass_percent {
    Some(p) => p
    None =>
      match cfg.pass_weight {
        None => 0.5
        Some(_) => -1.0
      }
  }
}

///|
/// 票面清点（ExecGroupSupport 投影）：total=活动成员权重和；approved=通过票
/// 权重和；rejected=反对票权重和；remaining=仍未定权重（total-approved-
/// rejected，未投者仍可能通过）。
#derive(Eq)
#derive(Debug)
pub(all) struct Tally {
  total : Int64
  approved : Int64
  rejected : Int64
  remaining : Int64
}

///|
pub fn tally(members : Array[Member], ledger : VoteLedger) -> Tally {
  let mut total = 0L
  let mut approved = 0L
  let mut rejected = 0L
  for m in members {
    if !m.excluded {
      total = total + m.weight
    }
  }
  for _, v in ledger.votes {
    let mut hit = false
    for m in members {
      if !hit && !m.excluded && m.actor == v.actor {
        hit = true
        if v.decision {
          approved = approved + v.weight
        } else {
          rejected = rejected + v.weight
        }
      }
    }
    // 非本组活动成员的票不计入
  }
  { total, approved, rejected, remaining: total - approved - rejected, }
}

///|
/// vote-group 完成判定（isVoteGroupComplete 投影，双阈值 OR 语义：绝对权重
/// 达 passWeight 或比例达有效 passPercent 即通过）。
pub fn vote_group_complete(t : Tally, cfg : VoteConfig) -> Bool {
  if t.total <= 0L {
    return false
  }
  match cfg.pass_weight {
    Some(w) => if t.approved >= w { return true }
    None => ()
  }
  let pct = effective_percent(cfg)
  if pct >= 0.0 {
    let ratio = t.approved.to_double() / t.total.to_double()
    if ratio >= pct {
      return true
    }
  }
  false
}

///|
/// vote-group 拒绝判定（isVoteGroupReject 投影）：最优可达权重
/// （total - 已反对 rejected，未投者按可通过计）不足以达 passWeight，
/// 或最优可达比例跌破有效 passPercent（比例跌破）。
pub fn vote_group_reject(t : Tally, cfg : VoteConfig) -> Bool {
  if t.total <= 0L {
    return false
  }
  match cfg.pass_weight {
    Some(w) => if t.total - t.rejected < w { return true }
    None => ()
  }
  let pct = effective_percent(cfg)
  if pct >= 0.0 {
    let best_ratio = (t.approved + t.remaining).to_double() /
      t.total.to_double()
    if best_ratio < pct {
      return true
    }
  }
  false
}

///|
/// 聚合结论：开放（等票）/ 完成 / 拒绝。
#derive(Eq)
#derive(Debug)
pub(all) enum VoteOutcome {
  VOpen
  VComplete
  VReject
}

///|
/// 分组聚合（闭裁决 (b) 逐类型）：or-group 任一通过即完成、全部反对即拒绝；
/// and-group 全部通过才完成、任一反对即拒绝；vote-group 走双阈值；seq-group
/// 不做票面聚合——按 done 全齐判完成（激活链走 seq_next）；none=单办理人
/// 步骤，取 or 形语义。
pub fn aggregate(
  group : @model.WfExecGroupType,
  members : Array[Member],
  ledger : VoteLedger,
  cfg : VoteConfig,
) -> VoteOutcome {
  let t = tally(members, ledger)
  match group {
    @model.GOr | @model.GNone => {
      if t.approved > 0L {
        return VComplete
      }
      if t.total > 0L && t.rejected == t.total {
        return VReject
      }
      VOpen
    }
    @model.GAnd => {
      if t.total > 0L && t.approved == t.total {
        return VComplete
      }
      if t.rejected > 0L {
        return VReject
      }
      VOpen
    }
    @model.GSeq => {
      let mut all_done = t.total > 0L
      for m in members {
        if !m.excluded && !m.done {
          all_done = false
        }
      }
      if all_done {
        VComplete
      } else {
        VOpen
      }
    }
    @model.GVote =>
      if vote_group_complete(t, cfg) {
        VComplete
      } else if vote_group_reject(t, cfg) {
        VReject
      } else {
        VOpen
      }
  }
}

///|
/// 顺序签激活链（ExecGroupSupport.activateNextSeqStep 投影）：按 execOrder
/// 升序激活同组下一个未完成的活动成员，返回其 actor；无则 None。
pub fn seq_next(members : Array[Member]) -> String? {
  let mut best : Member? = None
  for m in members {
    if !m.excluded && !m.done {
      match best {
        None => best = Some(m)
        Some(b) => if m.exec_order < b.exec_order { best = Some(m) }
      }
    }
  }
  match best {
    Some(m) => Some(m.actor)
    None => None
  }
}

///|
/// 委托解析（DELEGATE_SCOPE_ALL / transferToActor 面）：delegate_ 非空时委托
/// 人生效，否则 owner。
pub fn resolve_actor(a : @model.Assignment) -> String {
  if a.delegate_ != "" {
    a.delegate_
  } else {
    a.owner
  }
}

///|
/// 加签（WorkflowEngineImpl.addActor :1164 投影）：追加成员，execOrder 取
/// 现有最大值 +1。
pub fn add_actor(
  members : Array[Member],
  actor : String,
  weight : Int64,
) -> Array[Member] {
  let mut max_order : Int32 = 0
  for m in members {
    if m.exec_order > max_order {
      max_order = m.exec_order
    }
  }
  let out : Array[Member] = []
  for m in members {
    out.push(m)
  }
  out.push(Member::new(actor, weight, max_order + 1))
  out
}

///|
/// 转办（transferToActor 投影，闭裁决 (b) 排除语义）：原成员 excluded=true
/// （防双重计数：不计票、不进分母），受让人承接同权重新成员。原成员不存在
/// 时 EActionNotAllowed。
pub fn transfer_member(
  members : Array[Member],
  from_actor : String,
  to_actor : String,
) -> Array[Member] raise WfError {
  let mut found = false
  let mut carried_weight = 0L
  let mut max_order : Int32 = 0
  for m in members {
    if m.actor == from_actor {
      found = true
      carried_weight = m.weight
    }
    if m.exec_order > max_order {
      max_order = m.exec_order
    }
  }
  if !found {
    raise EActionNotAllowed("transfer", from_actor)
  }
  let out : Array[Member] = []
  for m in members {
    if m.actor == from_actor {
      out.push({ ..m, excluded: true, })
    } else {
      out.push(m)
    }
  }
  out.push(Member::new(to_actor, carried_weight, max_order + 1))
  out
}

///|
/// 退避毫秒（WfTaskScanner.java:461/569 源形投影，闭裁决 (d)——Evidence 草图
/// 60s<<n 差一次移位已按源形钉定）：
/// min(60_000 * 2^min(failures-1, 12), 3_600_000)。failures=连续失败轮次
/// （首轮失败→60s）；<1 归一为 1；倍增循环以 12 次封顶后截断到 1h。
pub fn backoff_ms(failures : Int64) -> Int64 {
  let f = if failures < 1L { 1L } else { failures }
  let exp = f - 1L
  let mut v = BACKOFF_BASE_MS
  let mut i : Int64 = 1L
  while i <= exp && i <= BACKOFF_MAX_SHIFT {
    v = v * 2L
    i = i + 1L
  }
  if v > BACKOFF_MAX_MS {
    BACKOFF_MAX_MS
  } else {
    v
  }
}

///|
/// 超时升级决策（闭裁决 (d)：dueTimeExpr 到点后执行步骤配置的 dueAction；
/// 缺失 dueAction = WARN 无副作用 → NoDue；无内置自动升级）。
#derive(Eq)
#derive(Debug)
pub(all) enum DueDecision {
  NoDue
  Due(@model.WfAction)
}

///|
/// dueTimeExpr 经 nop-xlang eval(Expr, Env) 求值（闭裁决 (f)）；结果真值：
/// VBool 直接、VInt 非零、VNull 假、其余真。求值失败 → EDueEval。
pub fn evaluate_due(
  due_time_expr : @xlang.Expr,
  env : @xlang.Env,
  due_action : @model.WfAction?,
) -> DueDecision raise WfError {
  let v = @xlang.eval(due_time_expr, env) catch {
    e => raise EDueEval(eval_err_msg(e))
  }
  if value_truthy(v) {
    match due_action {
      Some(a) => Due(a)
      None => NoDue
    }
  } else {
    NoDue
  }
}

///|
fn value_truthy(v : @vae.Value) -> Bool {
  match v {
    @vae.VNull => false
    @vae.VBool(b) => b
    @vae.VInt(n) => n != 0L
    _ => true
  }
}

///|
fn eval_err_msg(e : @xlang.EvalError) -> String {
  match e {
    EUndefinedVar(v) => "undefined var \{v}"
    EUnpopulatedAccess(m) => "unpopulated access \{m}"
    EBadCallTarget(m) => "bad call target \{m}"
    EBadOperand(m) => "bad operand \{m}"
    EDivZero(m) => "div zero \{m}"
  }
}

///|
/// 信号门（闭裁决 (e)：ERR_WF_ACTION_NOT_ALLOWED_WHEN_SIGNAL_NOT_READY）——
/// required 信号未就绪时动作被拒。
pub fn guard_signal(
  s : @model.SignalState,
  required : String,
) -> Unit raise WfError {
  match s.on.get(required) {
    Some(true) => ()
    _ => raise ESignalNotReady(required)
  }
}

///|
/// turnSignalOn（WorkflowEngineImpl :856 投影）：置位并返回命中的订阅
/// pattern（信号变化后激活检查投影；pattern 最小投影 = 全等匹配）。
pub fn turn_signal_on(s : @model.SignalState, name : String) -> Array[String] {
  s.on.set(name, true)
  let hit : Array[String] = []
  for p in s.subscriptions {
    if p == name {
      hit.push(p)
    }
  }
  hit
}

///|
/// turnSignalOff（:913 投影）。
pub fn turn_signal_off(s : @model.SignalState, name : String) -> Unit {
  s.on.set(name, false)
}

///|
/// 订阅（_WfSubscribeModel 投影）。
pub fn subscribe(s : @model.SignalState, pattern : String) -> Unit {
  s.subscriptions.push(pattern)
}

///|
/// 子流程阶段（闭裁决 (e)：启动 → WAITING → 汇收）。
#derive(Eq)
#derive(Debug)
pub(all) enum SubFlowPhase {
  SFCreated
  SFWaiting
  SFDone
}

///|
/// 子流程句柄（WfSubFlowModel start/args/return 投影：启动后落 WAITING）。
pub(all) struct SubFlowHandle {
  start : String
  ret : String
  args : Map[String, @vae.Value]
  mut phase : SubFlowPhase
}

///|
pub fn start_sub_flow(m : @model.WfSubFlowModel) -> SubFlowHandle {
  { start: m.start, ret: m.return_, args: m.args, phase: SFWaiting, }
}

///|
/// 汇收子流程结果（VAR_SUB_WF_RESULTS 变量面投影）：仅 WAITING 态可汇收，
/// 重复汇收 ESubFlowPhase；返回 VMap（VAR_SUB_WF_RESULTS=结果全集 +
/// return 字段具名投影）。
pub fn collect_sub_flow(
  h : SubFlowHandle,
  results : Map[String, @vae.Value],
) -> @vae.Value raise WfError {
  if h.phase != SFWaiting {
    raise ESubFlowPhase(h.start)
  }
  h.phase = SFDone
  let out : Map[String, @vae.Value] = Map::from_array([
    ("VAR_SUB_WF_RESULTS", @vae.VMap(results)),
  ])
  let named : @vae.Value = match results.get(h.ret) {
    Some(v) => v
    None => @vae.VNull
  }
  out.set(h.ret, named)
  @vae.VMap(out)
}
