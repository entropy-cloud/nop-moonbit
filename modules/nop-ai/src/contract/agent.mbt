/// agent.mbt：agent DSL 声明式 struct 契约面（裁决 2）。
///
/// 上游锚：nop-ai-agent/src/main/java/io/nop/ai/agent/plan/model/（AgentPlan/_gen 族，
/// 字段名对齐 _AgentPlan getter 面）。上游 agent DSL 是完整 XLang XDef DSL
/// （agent.register-model.xml → /nop/schema/ai/agent.xdef）——文法引擎不可单 WI 移植，
/// 裁决已定：MoonBit 侧仅声明模型 struct 投影；XDef 解析/加载器 = 显式降级（宿主）。

///|
/// 模型声明（AgentPlanModel 投影）。
#derive(Eq, Debug)
pub(all) struct AgentPlanModel {
  provider : String?
  model_name : String
}

///|
/// 计划范围（AgentPlanScope 投影；max_steps 默认 10）。
#derive(Eq, Debug)
pub(all) struct AgentPlanScope {
  workspace : String?
  max_steps : Int32
}

///|
pub fn AgentPlanScope::default() -> AgentPlanScope {
  { workspace: None, max_steps: 10, }
}

///|
/// 目标（AgentPlanTarget 投影；kind 缺省 None）。
#derive(Eq, Debug)
pub(all) struct AgentPlanTarget {
  name : String
  kind : String?
}

///|
/// 触发规则（TriggerRule 投影；kind = manual/schedule/event 声明词汇）。
#derive(Eq, Debug)
pub(all) struct TriggerRule {
  kind : String
  expression : String?
}

///|
/// 失败门控（GateOnFail 投影；policy = abort/continue/retry 声明词汇，缺省 abort）。
#derive(Eq, Debug)
pub(all) struct GateOnFail {
  policy : String
}

///|
pub fn GateOnFail::default() -> GateOnFail {
  { policy: "abort", }
}

///|
/// 收尾声明（AgentPlanClosure 投影）。
#derive(Eq, Debug)
pub(all) struct AgentPlanClosure {
  summary : String?
  artifacts : Array[String]
}

///|
/// 成功判据（AgentPlanSuccessCriterion 投影）。
#derive(Eq, Debug)
pub(all) struct AgentPlanSuccessCriterion {
  description : String
  check : String?
}

///|
/// 非目标项（AgentPlanNonGoalItem 投影）。
#derive(Eq, Debug)
pub(all) struct AgentPlanNonGoalItem {
  name : String
  reason : String?
}

///|
/// 错误处理声明（AgentPlanError 投影）。
#derive(Eq, Debug)
pub(all) struct AgentPlanError {
  name : String
  policy : String?
  retry_limit : Int32?
}

///|
/// AgentPlan 声明式 struct 契约（_AgentPlan 字段子集投影：goal/purpose、phases 由
/// 声明序 targets+success_criteria 承载、createdAt/currentBaseline 等运行期记账面 = 降级）。
pub(all) struct AgentPlan {
  name : String
  goal : String
  model : AgentPlanModel?
  scope : AgentPlanScope?
  targets : Array[AgentPlanTarget]
  trigger : TriggerRule?
  gate_on_fail : GateOnFail?
  closure : AgentPlanClosure?
  success_criteria : Array[AgentPlanSuccessCriterion]
  non_goals : Array[AgentPlanNonGoalItem]
  errors : Array[AgentPlanError]
}

///|
/// 缺省补全：gate_on_fail 缺省 abort、scope 缺省（workspace=None/max_steps=10）。
/// 结构不可变——返回补全后的新值（上游 setter 链形态的不可变投影）。
pub fn plan_with_defaults(plan : AgentPlan) -> AgentPlan {
  {
    name: plan.name,
    goal: plan.goal,
    model: plan.model,
    scope: match plan.scope {
      Some(scope) => Some(scope)
      None => Some(AgentPlanScope::default())
    },
    targets: plan.targets,
    trigger: plan.trigger,
    gate_on_fail: match plan.gate_on_fail {
      Some(gate) => Some(gate)
      None => Some(GateOnFail::default())
    },
    closure: plan.closure,
    success_criteria: plan.success_criteria,
    non_goals: plan.non_goals,
    errors: plan.errors,
  }
}

///|
/// 计划校验（缺失必填 fail-loud，AiError::EBadConfig）：
/// - name / goal 非空
/// - targets 非空
/// - 每个非目标项/错误声明具名
/// - gate_on_fail.policy ∈ {abort, continue, retry}（补全后）
pub fn validate_plan(plan : AgentPlan) -> Unit raise @gateway.AiError {
  if plan.name == "" {
    raise @gateway.EBadConfig("AgentPlan.name is required")
  }
  if plan.goal == "" {
    raise @gateway.EBadConfig("AgentPlan.goal is required")
  }
  if plan.targets.is_empty() {
    raise @gateway.EBadConfig("AgentPlan.targets must not be empty")
  }
  for non_goal in plan.non_goals {
    if non_goal.name == "" {
      raise @gateway.EBadConfig("AgentPlanNonGoalItem.name is required")
    }
  }
  for err in plan.errors {
    if err.name == "" {
      raise @gateway.EBadConfig("AgentPlanError.name is required")
    }
  }
  let gate = match plan_with_defaults(plan).gate_on_fail {
    Some(gate) => gate
    None => GateOnFail::default()
  }
  if !(gate.policy == "abort" ||
    gate.policy == "continue" ||
    gate.policy == "retry") {
    raise @gateway.EBadConfig(
      "GateOnFail.policy must be abort|continue|retry, got: " + gate.policy,
    )
  }
}
