/// INV-M2 xwf 模型加载/求值契约投影（WI2 DELTA ①④；上游只读探针锚，
/// path@commit 全形钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   NopWfCoreConstants.java（XDEF_PATH_WF="/nop/schema/wf/wf.xdef"、
///     FILE_TYPE_XWF="xwf"、STEP_ID_END="@end" / STEP_ID_EMPTY="@empty" /
///     STEP_ID_ASSIGNED="@assigned"、WF_ACTOR_LIB_PATH=/nop/wf/xlib/wf-actor.xlib
///     + WF_ACTOR_NS_PREFIX="wf-actor:"）——.xwf XML/XDSL 文本装载=宿主
///     （README 降级表既有登记），本面只接结构化模型投影。
///   model/IWorkflowStepModel.java / WfStepModel.java——step 模型面
///     （id/name/execGroupType/execOrder/transitionTo/assignment）。
///   model/WfTransitionModel.java + WfTransitionToStepModel/ToEndModel/
///     ToEmptyModel/ToAssignedModel——transition 目标面（to step 或
///     @end/@empty/@assigned 特殊步）。
///   model/WfActionModel.java——步骤动作模型面。
///   model/WfAssignmentModel.java / _gen/_WfAssignmentActorModel.java——
///     assignment 参与者解析模型面：actorId/actorName/actorType/deptId/
///     voteWeight（缺省 1）/assignForUser/selectUser；
///     WfAssignmentActorModel.isDynamic() = actorType.startsWith("wf-actor:")
///     （动态参与者经 wf-actor.xlib tag action 由宿主求值，身份数据靠宿主）。
///   service/designer/WfDesignerConstants.java（specialType 特殊步骤词汇含
///     "cc"=传阅）+ nop-wf-core xlib oa.xlib（specialType=='cc' 步骤
///     WhenAllowAgree/Disagree/Reject/Complete 均 false、
///     WhenAllowConfirm/Delegate 均 true——cc 语义守卫在 exec 包承载）。

///|
/// 动态参与者命名空间前缀（NopWfCoreConstants.WF_ACTOR_NS_PREFIX 逐字）。
pub const XWF_ACTOR_NS_PREFIX : String = "wf-actor:"

///|
/// 特殊步 id（NopWfCoreConstants STEP_ID_END/@end）。
pub const XWF_STEP_ID_END : String = "@end"

///|
/// assignment 参与者种类标注（actorType 面：人/角色/部门静态标注 +
/// wf-actor: 动态前缀；身份数据靠宿主）。
#derive(Eq)
#derive(Debug)
pub(all) enum XwfActorKind {
  KUser
  KRole
  KDept
  KDynamic
}

///|
/// assignment 参与者条目（_WfAssignmentActorModel 字段面投影）。
#derive(Eq)
#derive(Debug)
pub(all) struct XwfAssignmentActor {
  actor_type : String
  actor_id : String
  actor_name : String
  dept_id : String
  vote_weight : Int64
  assign_for_user : Bool
  select_user : Bool
}

///|
/// 构造（voteWeight 缺省 1、selectUser 缺省 true、assignForUser 缺省 false，
/// 上游 _WfAssignmentActorModel 字段缺省值逐位）。
pub fn XwfAssignmentActor::new(
  actor_type : String,
  actor_id : String,
) -> XwfAssignmentActor {
  {
    actor_type,
    actor_id,
    actor_name: "",
    dept_id: "",
    vote_weight: 1L,
    assign_for_user: false,
    select_user: true,
  }
}

///|
/// actor 种类判别：静态 user/role/dept 标注 + wf-actor: 前缀动态面
/// （WfAssignmentActorModel.isDynamic 投影）。
pub fn XwfAssignmentActor::kind(self : XwfAssignmentActor) -> XwfActorKind {
  if self.is_dynamic() {
    KDynamic
  } else if self.actor_type == "user" {
    KUser
  } else if self.actor_type == "role" {
    KRole
  } else if self.actor_type == "dept" {
    KDept
  } else {
    // 未知名静标注按原样保留 type 判别入口（宿主 resolver 决定存在性）
    KUser
  }
}

///|
pub fn XwfAssignmentActor::is_dynamic(self : XwfAssignmentActor) -> Bool {
  self.actor_type.has_prefix(XWF_ACTOR_NS_PREFIX)
}

///|
/// assignment 模型面（WfAssignmentModel：actors + selectExpr；selectExpr
/// 求值=宿主/nop-xlang 消费点，此处仅承载声明）。
#derive(Eq)
#derive(Debug)
pub(all) struct XwfAssignment {
  actors : Array[XwfAssignmentActor]
  select_expr : String
}

///|
pub fn XwfAssignment::new(actors : Array[XwfAssignmentActor]) -> XwfAssignment {
  { actors, select_expr: "", }
}

///|
/// 步骤动作模型面（WfActionModel.name 投影）。
#derive(Eq)
#derive(Debug)
pub(all) struct XwfActionModel {
  name : String
}

///|
/// transition 目标模型面（WfTransitionToStepModel.toStepName 投影；目标可
/// 为普通 step id 或 @end/@empty/@assigned 特殊步 id）。
#derive(Eq)
#derive(Debug)
pub(all) struct XwfTransition {
  to_step : String
}

///|
/// xwf 步骤模型（IWorkflowStepModel 结构面投影：id/name/specialType/
/// execGroupType/execOrder/assignment/transitionTo/actions）。
#derive(Eq)
#derive(Debug)
pub(all) struct XwfStep {
  id : String
  name : String
  special_type : String
  group_type : WfExecGroupType
  exec_order : Int32
  assignment : XwfAssignment?
  transitions : Array[XwfTransition]
  actions : Array[XwfActionModel]
}

///|
/// xwf 定义模型（IWorkflowModel/WfModel 结构面投影；XML 装载=宿主）。
#derive(Eq)
#derive(Debug)
pub(all) struct XwfModel {
  id : String
  name : String
  steps : Array[XwfStep]
}

///|
/// xwf 模型装载错误面（结构化投影自身校验；XML 文本解析错误=宿主）。
#derive(Eq)
#derive(Debug)
pub(all) suberror XwfModelError {
  /// 空步骤集（上游模型至少一个步骤）
  EEmptySteps
  /// 步骤 id 重复
  EDuplicateStep(String)
  /// transition 指向未声明步骤
  EBadTransition(String, String)
}

///|
/// xwf 模型统一装载入口（DELTA ①）：definition/step/transition/action/
/// assignment 结构面拼装 + 结构守卫——步骤 id 唯一、transition 目标已声明
/// （或 @end 特殊步）。特殊步词汇归 designer 侧（"cc"/"notify" 等），不参与
/// transition 目标校验白名单。
pub fn load_xwf(
  id : String,
  name : String,
  steps : Array[XwfStep],
) -> XwfModel raise XwfModelError {
  if steps.length() == 0 {
    raise EEmptySteps
  }
  let seen : Map[String, Bool] = Map::from_array([])
  for s in steps {
    match seen.get(s.id) {
      Some(_) => raise EDuplicateStep(s.id)
      None => seen.set(s.id, true)
    }
  }
  for s in steps {
    for t in s.transitions {
      if t.to_step != XWF_STEP_ID_END && !seen.contains(t.to_step) {
        raise EBadTransition(s.id, t.to_step)
      }
    }
  }
  { id, name, steps, }
}

///|
/// 步骤查找（stepId → 模型；WfTaskScanner stepKey=wfId/stepId 的 step 半边）。
pub fn XwfModel::step(self : XwfModel, step_id : String) -> XwfStep? {
  for s in self.steps {
    if s.id == step_id {
      return Some(s)
    }
  }
  None
}
