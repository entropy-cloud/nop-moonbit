/// INV-D1 图模式步骤 DAG 纯逻辑面（上游只读探针锚，path@commit 全形钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-task/nop-task-core/src/main/java/io/nop/task/
///     model/_gen/_GraphTaskStepModel.java（闭面字段 enterSteps/exitSteps/type
///       + 继承 TaskStepsModel 的 steps——闭裁决 (a)）
///     model/_gen/_TaskStepModel.java（每步骤 waitSteps/waitErrorSteps/
///       next/nextOnError；step/GraphTaskStep.java:54-70 运行时增
///       waitCompleteSteps——**边是无条件名称引用，无 edge-condition 字段**，
///       闭裁决 (a)/(c)）
///     builder/GraphStepAnalyzer.java（构建期 fail-fast：重复名
///       ERR_TASK_DUPLICATE_STEP_IN_GRAPH、缺 enter/exit、未知引用、环检测
///       dag.containsLoop()→ERR_TASK_GRAPH_STEP_CONTAINS_LOOP（复用
///       nop-core-framework io.nop.core.model.graph.dag.Dag，START_NAME=
///       _start 虚源）、enter∩wait→ERR_TASK_GRAPH_ENTER_WAIT_OVERLAP——
///       闭裁决 (b)）
///     step/GraphTaskStep.java（运行期就绪推进：initFutures/stepFutures map，
///       wait 集全部到达（成功/错误/完成三通道分别计）后并发启动；enterSteps
///       即初始就绪集，exitSteps 全部完成即图完成——闭裁决 (b)）
///     step/ChooseTaskStep.java + model/TaskChooseCaseModel.java（decider
///       IEvalAction 求值经 ConvertHelper 转 String 键入 caseSteps
///       Map<String,...>（match/to 字段），未命中走 defaultStep——闭裁决 (c)）
///     step/IfTaskStep.java（条件 IEvalAction）、step/SelectorTaskStep.java
///       （顺序尝试、异常忽略前进——闭裁决 (c)）
///
/// 投影裁决：路由为纯数据面键匹配（decider/if 条件求值在 exec 包经 nop-xlang
/// eval(Expr, Env)，闭裁决 (c)/(e)）；**不做**「图边条件谓词」（上游无此物）。

///|
/// 图模式校验错误（GraphStepAnalyzer.java 硬失败族逐项投影）。
#derive(Eq)
#derive(Debug)
pub(all) suberror GraphError {
  /// ERR_TASK_DUPLICATE_STEP_IN_GRAPH（重复步骤名）
  EDuplicateStep(String)
  /// 缺 enterSteps（构建期硬失败）
  EMissingEnter
  /// 缺 exitSteps（构建期硬失败）
  EMissingExit
  /// 未知名称引用（引用方步骤 / 被引用名；enter/exit 集校验时引用方为 "_enter"/"_exit"）
  EUnknownRef(String, String)
  /// ERR_TASK_GRAPH_STEP_CONTAINS_LOOP（环检测，_start 虚源；payload=环上任一成员）
  ELoop(String)
  /// ERR_TASK_GRAPH_ENTER_WAIT_OVERLAP（enter∩wait 双调度）
  EEnterWaitOverlap(String)
}

///|
/// 单个图步骤定义（_TaskStepModel.java + GraphTaskStep.java:54-70 闭面投影）：
/// wait_steps=成功通道（waitSteps）、wait_error_steps=错误通道
/// （waitErrorSteps）、wait_complete_steps=完成通道（waitCompleteSteps）；
/// next/next_on_error 为无条件名称引用（上游无 edge-condition 字段）。
#derive(Eq)
#derive(Debug)
pub(all) struct GraphStepDef {
  name : String
  wait_steps : Array[String]
  wait_error_steps : Array[String]
  wait_complete_steps : Array[String]
  next : Array[String]
  next_on_error : Array[String]
}

///|
/// 图模式任务模型闭面（_GraphTaskStepModel.java：enterSteps/exitSteps/steps）。
#derive(Eq)
#derive(Debug)
pub(all) struct GraphTaskStepModel {
  enter_steps : Array[String]
  exit_steps : Array[String]
  steps : Array[GraphStepDef]
}

///|
/// 虚拟源名（GraphStepAnalyzer START_NAME="_start"，环检测虚源投影）。
pub const START_NAME : String = "_start"

///|
/// 步骤定义的全部名称引用（三通道 wait + next + next_on_error，闭裁决 (a)）。
pub fn GraphStepDef::refs(self : GraphStepDef) -> Array[String] {
  [
    self.wait_steps,
    self.wait_error_steps,
    self.wait_complete_steps,
    self.next,
    self.next_on_error,
  ].flatten()
}

///|
/// wait 集是否全空（enter∩wait 双调度判定用）。
fn has_waits(def : GraphStepDef) -> Bool {
  def.wait_steps.length() > 0 ||
  def.wait_error_steps.length() > 0 ||
  def.wait_complete_steps.length() > 0
}

///|
/// 构建期 fail-fast 校验（GraphStepAnalyzer.java 逐项投影）：重复名 → 缺
/// enter/exit → 未知引用（步骤 refs + enter/exit 集）→ 环检测（_start 虚源
/// Kahn）→ enter∩wait 双调度。任一违例即 raise，fail-fast。
pub fn validate_graph(model : GraphTaskStepModel) -> Unit raise GraphError {
  let index : Map[String, Int32] = Map([])
  for i, def in model.steps {
    if index.contains(def.name) {
      raise EDuplicateStep(def.name)
    }
    index[def.name] = i
  }
  if model.enter_steps.is_empty() {
    raise EMissingEnter
  }
  if model.exit_steps.is_empty() {
    raise EMissingExit
  }
  for name in model.enter_steps {
    if !index.contains(name) {
      raise EUnknownRef(START_NAME, name)
    }
  }
  for name in model.exit_steps {
    if !index.contains(name) {
      raise EUnknownRef("_exit", name)
    }
  }
  for def in model.steps {
    for r in def.refs() {
      if !index.contains(r) {
        raise EUnknownRef(def.name, r)
      }
    }
  }
  match detect_loop(model) {
    Some(node) => raise ELoop(node)
    None => ()
  }
  let enters : Set[String] = Set::from_array(model.enter_steps)
  for def in model.steps {
    if enters.contains(def.name) && has_waits(def) {
      raise EEnterWaitOverlap(def.name)
    }
  }
}

///|
/// 入边方向投影：被引用（wait/next 来源）者先于引用者——ref→def。
fn build_edges(
  model : GraphTaskStepModel,
) -> (Map[String, Int32], Array[Array[Int32]], Array[Int32]) {
  let index : Map[String, Int32] = Map([])
  for i, def in model.steps {
    index[def.name] = i
  }
  let n = model.steps.length()
  let succ : Array[Array[Int32]] = []
  for _ in 0..<n {
    succ.push([])
  }
  let indeg : Array[Int32] = Array::make(n, 0)
  for i, def in model.steps {
    let seen : Set[String] = Set([])
    for r in def.refs() {
      if !seen.contains(r) {
        seen.insert(r)
        let j = index[r]
        succ[j].push(i)
        indeg[i] = indeg[i] + 1
      }
    }
  }
  (index, succ, indeg)
}

///|
/// 环检测（GraphStepAnalyzer → nop-core-framework Dag.containsLoop，_start
/// 虚源投影）：Kahn 拓扑未覆盖的任一节点即环成员，按声明序取首个。
/// `_start` 虚源语义：enterSteps 视作已从虚源出发（Kahn 起点集含 enterSteps
/// 及无入边节点），环判定不受虚源影响。
pub fn detect_loop(model : GraphTaskStepModel) -> String? {
  let (_, succ, indeg) = build_edges(model)
  let n = model.steps.length()
  let emitted : Array[Bool] = Array::make(n, false)
  let mut done = 0
  for _ in 0..<n {
    let mut pick = -1
    for i in 0..<n {
      if !emitted[i] && indeg[i] == 0 {
        pick = i
        break
      }
    }
    if pick < 0 {
      break
    }
    emitted[pick] = true
    done = done + 1
    for j in succ[pick] {
      indeg[j] = indeg[j] - 1
    }
  }
  if done == n {
    None
  } else {
    for i in 0..<n {
      if !emitted[i] {
        return Some(model.steps[i].name)
      }
    }
    None
  }
}

///|
/// 确定性拓扑序（声明优先）：每轮在入度 0 的候选中取声明序最小者；先做
/// validate_graph fail-fast。`_start` 虚源：enterSteps 与无入边节点同为
/// 起点（enter∩wait 硬失败保证 enterSteps 无 wait 入边需求）。
pub fn topo_order(model : GraphTaskStepModel) -> Array[String] raise GraphError {
  validate_graph(model)
  let (_, succ, indeg) = build_edges(model)
  let n = model.steps.length()
  let emitted : Array[Bool] = Array::make(n, false)
  let out : Array[String] = []
  let enters : Set[String] = Set::from_array(model.enter_steps)
  // _start 虚源：enterSteps 即初始就绪集，先按声明序发出（即使有 next 入边
  // —— enter 语义优先），再对其余节点跑声明优先 Kahn。
  for i, def in model.steps {
    if enters.contains(def.name) {
      emitted[i] = true
      out.push(def.name)
      for j in succ[i] {
        indeg[j] = indeg[j] - 1
      }
    }
  }
  for _ in 0..<n {
    if out.length() == n {
      break
    }
    let mut pick = -1
    for i in 0..<n {
      if !emitted[i] && indeg[i] == 0 {
        pick = i
        break
      }
    }
    if pick < 0 {
      // validate_graph 已保证无环；防御性 fail-loud。
      abort("nop-task/dag: topo_order on cyclic graph after validation")
    }
    emitted[pick] = true
    out.push(model.steps[pick].name)
    for j in succ[pick] {
      indeg[j] = indeg[j] - 1
    }
  }
  out
}

///|
/// 运行期就绪集（GraphTaskStep.java initFutures/stepFutures 三通道投影）：
/// 未完成且 wait 集全部到达的节点（wait_steps ⊆ success、wait_error_steps ⊆
/// error、wait_complete_steps ⊆ complete；空集恒真——即非 enter 无 wait 节点
/// 立即就绪，与上游「无等待即启动」一致）。输出按声明序（确定性）。
pub fn ready_set(
  model : GraphTaskStepModel,
  success : Set[String],
  error : Set[String],
  complete : Set[String],
  done : Set[String],
) -> Array[String] {
  let out : Array[String] = []
  for def in model.steps {
    if done.contains(def.name) {
      continue
    }
    if channel_ok(def.wait_steps, success) &&
      channel_ok(def.wait_error_steps, error) &&
      channel_ok(def.wait_complete_steps, complete) {
      out.push(def.name)
    }
  }
  out
}

///|
/// 单通道到达判定：等待集 ⊆ 到达集。
fn channel_ok(waits : Array[String], arrived : Set[String]) -> Bool {
  waits.iter().all(fn(name) { arrived.contains(name) })
}

///|
/// choose 路由投影（ChooseTaskStep.java decider→ConvertHelper 转 String 键
/// →caseSteps{match,to} + defaultStep；键匹配为纯数据面，decider 求值在
/// exec 包）。数值/布尔键以上游 ConvertHelper.toString 语义转 String 后
/// 匹配（exec::choice_key）。
#derive(Eq)
#derive(Debug)
pub(all) struct TaskChooseCase {
  /// case 模型 match 字段（decider 结果的 String 化键；上游字段名 match 为
  /// MoonBit 保留字，投影重命名 match_key）
  match_key : String
  /// case 模型 to 字段（命中后路由目标步骤名）
  to : String
}

///|
#derive(Eq)
#derive(Debug)
pub(all) struct ChooseTaskStep {
  cases : Array[TaskChooseCase]
  default_step : String
}

///|
/// 键路由：命中首个 case.match==key 返回其 to，否则 defaultStep（上游
/// caseSteps Map 命中语义；Map 键唯一——重复 match 键投影为首个声明命中，
/// 测试钉定）。
pub fn route_choose(step : ChooseTaskStep, key : String) -> String {
  for c in step.cases {
    if c.match_key == key {
      return c.to
    }
  }
  step.default_step
}

///|
/// if 路由投影（IfTaskStep.java 条件为 IEvalAction——条件求值在 exec 包，
/// 本函数为纯布尔分支投影）。
#derive(Eq)
#derive(Debug)
pub(all) struct IfTaskStep {
  then_step : String
  else_step : String
}

///|
pub fn route_if(condition : Bool, step : IfTaskStep) -> String {
  if condition {
    step.then_step
  } else {
    step.else_step
  }
}

///|
/// selector 路由投影（SelectorTaskStep.java 顺序尝试、异常忽略前进）：
/// candidates 依序尝试，outcomes[i] 为第 i 个候选的尝试结果（true=成功、
/// false=异常忽略后前进）；返回首个成功候选名，全败返回 None。
#derive(Eq)
#derive(Debug)
pub(all) struct SelectorTaskStep {
  candidates : Array[String]
}

///|
pub fn route_selector(
  step : SelectorTaskStep,
  outcomes : Array[Bool],
) -> String? {
  let n = if step.candidates.length() < outcomes.length() {
    step.candidates.length()
  } else {
    outcomes.length()
  }
  for i in 0..<n {
    if outcomes[i] {
      return Some(step.candidates[i])
    }
  }
  None
}
