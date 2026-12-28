/// INV-E1 任务/步骤状态机 + 注入运行器执行驱动（上游只读探针锚，path@commit
/// 全形钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-task/nop-task-core/src/main/java/io/nop/task/
///     core/_NopTaskCoreConstants.java:54-89（任务态 8 int 常量
///       CREATED=0/SUSPENDED=10/WAITING=20/ACTIVATED=30/COMPLETED=40/
///       EXPIRED=50/FAILED=60/KILLED=70——闭裁决 (d)）
///     core/_NopTaskCoreConstants.java:9-49（步骤态 9 值同族含 EXECUTED=35）
///     TaskConstants.java:111（TASK_STATUS_TIMEOUT = TASK_STATUS_EXPIRED——
///       **TIMEOUT 不是独立状态，是 EXPIRED 的别名**，闭裁决 (d)）
///     impl/TaskImpl.java:304-338（skipTerminalOverwrite：终态覆写跳过——
///       终态不可回迁守卫，闭裁决 (d)）
///     step/GraphTaskStep.java（initFutures/stepFutures map 三通道就绪推进：
///       enterSteps 初始就绪、wait 集全到达后启动、exitSteps 全完成即图完成）
///     step/ChooseTaskStep.java / IfTaskStep.java / SelectorTaskStep.java
///       （decider/if 条件 IEvalAction 经 nop-xlang eval(Expr, Env) 求值，
///       ConvertHelper 转 String 键入 caseSteps——闭裁决 (c)/(e)）
///
/// 投影裁决：自建状态 enum + transition 守卫（nop-state-machine 不复用——
/// fin-voucher 专用面，闭裁决 (e)）；调度并发/持久化/队列 = 宿主（闭裁决 (f)）。

///|
/// 任务状态 8 值（_NopTaskCoreConstants.java:54-89 投影）。
/// **TIMEOUT 不是独立状态**：TaskConstants.java:111
/// `TASK_STATUS_TIMEOUT = TASK_STATUS_EXPIRED`——TIMEOUT 折叠进 Expired，
/// 别名由 `task_timeout_alias()` 钉定。
#derive(Eq)
#derive(Debug)
pub(all) enum TaskStatus {
  /// TASK_STATUS_CREATED = 0
  Created
  /// TASK_STATUS_SUSPENDED = 10
  Suspended
  /// TASK_STATUS_WAITING = 20
  Waiting
  /// TASK_STATUS_ACTIVATED = 30（TaskConstants.java:104 别名 TASK_STATUS_ACTIVE）
  Activated
  /// TASK_STATUS_COMPLETED = 40
  Completed
  /// TASK_STATUS_EXPIRED = 50（TaskConstants.java:111 别名 TASK_STATUS_TIMEOUT）
  Expired
  /// TASK_STATUS_FAILED = 60
  Failed
  /// TASK_STATUS_KILLED = 70
  Killed
}

///|
pub fn TaskStatus::code(self : TaskStatus) -> Int32 {
  match self {
    Created => 0
    Suspended => 10
    Waiting => 20
    Activated => 30
    Completed => 40
    Expired => 50
    Failed => 60
    Killed => 70
  }
}

///|
pub fn TaskStatus::name(self : TaskStatus) -> String {
  match self {
    Created => "CREATED"
    Suspended => "SUSPENDED"
    Waiting => "WAITING"
    Activated => "ACTIVATED"
    Completed => "COMPLETED"
    Expired => "EXPIRED"
    Failed => "FAILED"
    Killed => "KILLED"
  }
}

///|
/// 终态判定（ITaskState.java:21-27 投影：isEndState = COMPLETED/KILLED/
/// FAILED/TIMEOUT(EXPIRED)；TIMEOUT 即 Expired 别名，不另立态）。
pub fn TaskStatus::is_end_state(self : TaskStatus) -> Bool {
  match self {
    Completed | Expired | Failed | Killed => true
    _ => false
  }
}

///|
/// TASK_STATUS_TIMEOUT 别名钉定（TaskConstants.java:111）：返回 Expired。
pub fn task_timeout_alias() -> TaskStatus {
  TaskStatus::Expired
}

///|
/// 任务动作（迁移守卫输入面；非法动作按当前态拒绝，守卫非闭合矩阵）。
#derive(Eq)
#derive(Debug)
pub(all) enum TaskAction {
  ActStart
  ActWait
  ActActivate
  ActSuspend
  ActComplete
  ActFail
  ActExpire
  ActKill
}

///|
pub fn TaskAction::name(self : TaskAction) -> String {
  match self {
    ActStart => "start"
    ActWait => "wait"
    ActActivate => "activate"
    ActSuspend => "suspend"
    ActComplete => "complete"
    ActFail => "fail"
    ActExpire => "expire"
    ActKill => "kill"
  }
}

///|
/// 步骤状态 9 值（_NopTaskCoreConstants.java:9-49 投影，含 EXECUTED=35；
/// 与 wf 步骤态同族但集合不同——9 值闭集）。
#derive(Eq)
#derive(Debug)
pub(all) enum StepStatus {
  /// TASK_STEP_STATUS_CREATED = 0
  Created
  /// TASK_STEP_STATUS_SUSPENDED = 10
  Suspended
  /// TASK_STEP_STATUS_WAITING = 20
  Waiting
  /// TASK_STEP_STATUS_ACTIVATED = 30（TaskConstants.java:121 别名 _ACTIVE）
  Activated
  /// TASK_STEP_STATUS_EXECUTED = 35
  Executed
  /// TASK_STEP_STATUS_COMPLETED = 40
  Completed
  /// TASK_STEP_STATUS_EXPIRED = 50
  Expired
  /// TASK_STEP_STATUS_FAILED = 60
  Failed
  /// TASK_STEP_STATUS_KILLED = 70
  Killed
}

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
  }
}

///|
/// 步骤终态（同任务终态族：≥40）。
pub fn StepStatus::is_terminal(self : StepStatus) -> Bool {
  self.code() >= 40
}

///|
/// 步骤动作（含 ActExecute：Activated→Executed(35)，9 值集合专属迁移）。
#derive(Eq)
#derive(Debug)
pub(all) enum StepAction {
  ActStepStart
  ActStepWait
  ActStepActivate
  ActStepSuspend
  ActStepExecute
  ActStepComplete
  ActStepFail
  ActStepExpire
  ActStepKill
}

///|
pub fn StepAction::name(self : StepAction) -> String {
  match self {
    ActStepStart => "start"
    ActStepWait => "wait"
    ActStepActivate => "activate"
    ActStepSuspend => "suspend"
    ActStepExecute => "execute"
    ActStepComplete => "complete"
    ActStepFail => "fail"
    ActStepExpire => "expire"
    ActStepKill => "kill"
  }
}

///|
/// 状态机/驱动错误面。
#derive(Eq)
#derive(Debug)
pub(all) suberror TaskError {
  /// 终态不可回迁（TaskImpl.java:304-338 skipTerminalOverwrite 投影：状态 / 动作）
  ETerminalNoRevert(String, String)
  /// 非法动作按当前态拒绝（守卫非闭合矩阵：动作 / 当前状态）
  EInvalidTransition(String, String)
  /// 图校验失败（GraphError 消息包装）
  EGraphValidation(String)
  /// 驱动无进展（exitSteps 未完成且就绪/待处理集为空）
  ENoProgress(String)
  /// 路由目标未知（choose/if/selector 投影目标不在图内）
  EBadRoute(String)
  /// xlang 条件求值失败
  EEval(String)
}

///|
/// 任务迁移守卫（闭裁决 (d)，守卫形同 WI2：非闭合矩阵 + 双守卫）：
/// 1) 当前态为终态时任何动作拒绝（ETerminalNoRevert——TaskImpl.java:304-338
///    skipTerminalOverwrite：终态覆写跳过，终态不可离开/不可回迁）；
/// 2) 动作不在当前态允许集时拒绝（EInvalidTransition）。
pub fn transition(
  from : TaskStatus,
  action : TaskAction,
) -> TaskStatus raise TaskError {
  if from.is_end_state() {
    raise ETerminalNoRevert(from.name(), action.name())
  }
  let target : TaskStatus? = match action {
    ActStart =>
      match from {
        Created => Some(Activated)
        _ => None
      }
    ActWait =>
      match from {
        Activated => Some(Waiting)
        _ => None
      }
    ActActivate =>
      match from {
        Waiting | Suspended => Some(Activated)
        _ => None
      }
    ActSuspend =>
      match from {
        Activated => Some(Suspended)
        _ => None
      }
    ActComplete =>
      match from {
        Activated | Waiting => Some(Completed)
        _ => None
      }
    ActFail =>
      match from {
        Activated | Waiting => Some(Failed)
        _ => None
      }
    ActExpire =>
      match from {
        Activated | Waiting | Suspended => Some(Expired)
        _ => None
      }
    ActKill => Some(Killed)
  }
  match target {
    Some(t) => t
    None => raise EInvalidTransition(action.name(), from.name())
  }
}

///|
/// 步骤迁移守卫（9 值闭集；终态 ≥40 不可回迁 + 非法动作拒绝；ActStepExecute
/// 仅 Activated→Executed(35)）。
pub fn step_transition(
  from : StepStatus,
  action : StepAction,
) -> StepStatus raise TaskError {
  if from.is_terminal() {
    raise ETerminalNoRevert(from.name(), action.name())
  }
  let target : StepStatus? = match action {
    ActStepStart =>
      match from {
        Created => Some(Activated)
        _ => None
      }
    ActStepWait =>
      match from {
        Activated => Some(Waiting)
        _ => None
      }
    ActStepActivate =>
      match from {
        Waiting | Suspended => Some(Activated)
        _ => None
      }
    ActStepSuspend =>
      match from {
        Activated => Some(Suspended)
        _ => None
      }
    ActStepExecute =>
      match from {
        Activated => Some(Executed)
        _ => None
      }
    ActStepComplete =>
      match from {
        Activated | Executed | Waiting => Some(Completed)
        _ => None
      }
    ActStepFail =>
      match from {
        Activated | Executed | Waiting => Some(Failed)
        _ => None
      }
    ActStepExpire =>
      match from {
        Activated | Executed | Waiting | Suspended => Some(Expired)
        _ => None
      }
    ActStepKill => Some(Killed)
  }
  match target {
    Some(t) => t
    None => raise EInvalidTransition(action.name(), from.name())
  }
}

///|
/// ConvertHelper 转 String 键投影（ChooseTaskStep decider 结果→caseSteps
/// String 键）：VStr 直通；VInt/VBool 文本化；VNull→""；VDec/VList/VMap
///（上游 caseSteps Map 键均为标量 String 化——非标量键为投影防御面，
/// 返回空串不命中 case）。
pub fn choice_key(v : @vae.Value) -> String {
  match v {
    @vae.VNull => ""
    @vae.VBool(b) => if b { "true" } else { "false" }
    @vae.VInt(n) => n.to_string()
    @vae.VDec(_) => ""
    @vae.VStr(s) => s
    @vae.VList(_) | @vae.VMap(_) => ""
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
/// xlang 条件求值真值化（IEvalAction 投影）：VBool 直通；非零 VInt 真值；
/// 非空 VStr "true" 真值；求值异常包装 EEval。
fn eval_truth(expr : @xlang.Expr, env : @xlang.Env) -> Bool raise TaskError {
  let v = @xlang.eval(expr, env) catch { e => raise EEval(eval_err_msg(e)) }
  match v {
    @vae.VBool(b) => b
    @vae.VInt(n) => n != 0L
    @vae.VDec(_) => true
    @vae.VStr(s) => s == "true"
    @vae.VNull => false
    _ => false
  }
}

///|
/// 注入运行器指令面（一步执行的宿主投影）：
/// - Succeed/Fail：直接结果（进入 success/error 通道 + complete + done）；
/// - RouteChoose：decider 表达式经 xlang 求值→choice_key→case 表路由目标；
/// - RouteIf：条件表达式求值→布尔分支；
/// - RouteSelector：候选依序经 runner 指令面顺序尝试（Succeed 即停——首个
///   成功；Fail/路由失败忽略前进），全败视作 Fail（SelectorTaskStep 顺序
///   尝试、异常忽略前进，闭裁决 (c)）。
#derive(Eq)
#derive(Debug)
pub(all) enum StepDirective {
  Succeed
  Fail
  /// (cases, default_step, decider)
  RouteChoose(Array[@dag.TaskChooseCase], String, @xlang.Expr)
  RouteIf(@xlang.Expr, String, String)
  RouteSelector(Array[String])
}

///|
/// 注入任务运行器 trait（宿主执行器投影：指令面只读宿主副作用，驱动负责
/// DAG 推进）。
pub(open) trait TaskRunner {
  /// 返回步骤 name 的执行指令（宿主可含副作用；驱动不重入同一步骤）。
  fn directive(Self, name : String, env : @xlang.Env) -> StepDirective raise TaskError
}

///|
/// 一次图驱动的运行结果。
#derive(Eq)
#derive(Debug)
pub(all) struct TaskRunResult {
  /// exitSteps 全部完成 → true
  completed : Bool
  /// 成功完成的步骤（执行序）
  succeeded : Array[String]
  /// 失败完成的步骤（执行序）
  failed : Array[String]
  /// 全部完成步骤的执行序
  order : Array[String]
}

///|
/// 执行驱动（GraphTaskStep.java 投影，顺序化并发——并发属宿主，闭裁决 (f)）：
/// 1) validate_graph fail-fast（GraphStepAnalyzer 构建期守卫前置）；
/// 2) enterSteps 为初始就绪集，每轮就绪集 = @dag.ready_set（三通道 wait
///    到达）∪ next/next_on_error 无条件传播待处理；
/// 3) 成功→next 待处理、失败→next_on_error 待处理（无条件名称引用传播）；
/// 4) exitSteps 全部进入 done 即图完成（completed=true）；就绪∪待处理为空
///    而 exitSteps 未完成 → ENoProgress（fail-loud，不静默挂起）。
pub fn drive(
  model : @dag.GraphTaskStepModel,
  runner : &TaskRunner,
  env : @xlang.Env,
) -> TaskRunResult raise TaskError {
  @dag.validate_graph(model) catch {
    EUnknownRef(from, name) =>
      raise EGraphValidation("unknown ref \{from} -> \{name}")
    EDuplicateStep(name) => raise EGraphValidation("duplicate step \{name}")
    EMissingEnter => raise EGraphValidation("missing enterSteps")
    EMissingExit => raise EGraphValidation("missing exitSteps")
    ELoop(node) => raise EGraphValidation("loop at \{node}")
    EEnterWaitOverlap(name) =>
      raise EGraphValidation("enter/wait overlap \{name}")
  }
  let known : Set[String] = Set([])
  for def in model.steps {
    known.insert(def.name)
  }
  let success : Set[String] = Set([])
  let error : Set[String] = Set([])
  let complete : Set[String] = Set([])
  let done : Set[String] = Set([])
  let pending : Array[String] = []
  let succeeded : Array[String] = []
  let failed : Array[String] = []
  let order : Array[String] = []
  let exits_done = fn() {
    model.exit_steps.iter().all(fn(n) { done.contains(n) })
  }
  while !exits_done() {
    let ready = @dag.ready_set(model, success, error, complete, done)
    let batch : Array[String] = []
    for name in ready {
      batch.push(name)
    }
    for name in pending {
      if !done.contains(name) && known.contains(name) {
        batch.push(name)
      }
    }
    pending.clear()
    if batch.is_empty() {
      let names : Array[String] = []
      for def in model.steps {
        if !done.contains(def.name) {
          names.push(def.name)
        }
      }
      let buf = StringBuilder()
      let mut first = true
      for n in names {
        if !first {
          buf.write_string(",")
        }
        first = false
        buf.write_string(n)
      }
      raise ENoProgress(buf.to_string())
    }
    // 单步骤执行（去重：同批次同名只跑一次）
    let ran : Set[String] = Set([])
    for name in batch {
      if done.contains(name) || ran.contains(name) {
        continue
      }
      ran.insert(name)
      let outcome = run_step(model, runner, env, name, known)
      // 路由目标执行可能级联推进多步；done 已在 run_step 内记账。
      for r in outcome.succeeded {
        success.insert(r)
        complete.insert(r)
        done.insert(r)
        succeeded.push(r)
        order.push(r)
      }
      for f in outcome.failed {
        error.insert(f)
        complete.insert(f)
        done.insert(f)
        failed.push(f)
        order.push(f)
      }
      for nx in outcome.followups {
        pending.push(nx)
      }
    }
  }
  { completed: true, succeeded, failed, order, }
}

///|
/// 单步执行结果（级联路由折叠后的账本增量）。
priv struct StepOutcome {
  succeeded : Array[String]
  failed : Array[String]
  followups : Array[String]
}

///|
/// 执行单步（含 choose/if/selector 路由级联）：查指令面→执行→记账。路由
/// 目标递归执行（上游 ChooseTaskStep 命中 case 后执行子步骤投影）；路由
/// 目标不在图内 → EBadRoute。
fn run_step(
  model : @dag.GraphTaskStepModel,
  runner : &TaskRunner,
  env : @xlang.Env,
  name : String,
  known : Set[String],
) -> StepOutcome raise TaskError {
  let out : StepOutcome = { succeeded: [], failed: [], followups: [], }
  fn enter(target : String) raise TaskError {
    if !known.contains(target) {
      raise EBadRoute(target)
    }
    let sub = run_step(model, runner, env, target, known)
    for r in sub.succeeded {
      out.succeeded.push(r)
    }
    for f in sub.failed {
      out.failed.push(f)
    }
    for nx in sub.followups {
      out.followups.push(nx)
    }
    true
  }
  fn outcomes_of(candidates : Array[String]) -> Array[Bool] raise TaskError {
    // selector 顺序尝试：每候选查指令面并折叠为 Bool（异常忽略前进）。
    let o : Array[Bool] = []
    for c in candidates {
      if !known.contains(c) {
        o.push(false)
        continue
      }
      let d = runner.directive(c, env)
      match d {
        Succeed => o.push(true)
        Fail => o.push(false)
        RouteChoose(_, _, _) | RouteIf(_, _, _) | RouteSelector(_) =>
          o.push(false)
      }
    }
    o
  }
  let directive = runner.directive(name, env)
  match directive {
    Succeed => {
      let def = def_of(model, name)
      out.succeeded.push(name)
      for nx in def.next {
        out.followups.push(nx)
      }
    }
    Fail => {
      let def = def_of(model, name)
      out.failed.push(name)
      for nx in def.next_on_error {
        out.followups.push(nx)
      }
    }
    RouteChoose(cases, default_step, decider) => {
      let key = choice_key(
        @xlang.eval(decider, env) catch {
          e => raise EEval(eval_err_msg(e))
        },
      )
      out.succeeded.push(name)
      let target = @dag.route_choose({ cases, default_step, }, key)
      let _ = enter(target)
    }
    RouteIf(condition, then_step, else_step) => {
      out.succeeded.push(name)
      let target = @dag.route_if(eval_truth(condition, env), {
        then_step,
        else_step,
      })
      let _ = enter(target)
    }
    RouteSelector(candidates) => {
      let outcomes = outcomes_of(candidates)
      match @dag.route_selector({ candidates, }, outcomes) {
        Some(target) => {
          out.succeeded.push(name)
          let _ = enter(target)
        }
        None => {
          // 全败：selector 步骤本身失败（异常忽略前进耗尽）。
          let def = def_of(model, name)
          out.failed.push(name)
          for nx in def.next_on_error {
            out.followups.push(nx)
          }
        }
      }
    }
  }
  out
}

///|
fn def_of(
  model : @dag.GraphTaskStepModel,
  name : String,
) -> @dag.GraphStepDef raise TaskError {
  for def in model.steps {
    if def.name == name {
      return def
    }
  }
  raise EBadRoute(name)
}
