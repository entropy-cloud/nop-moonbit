/// INV-R3 rule 模型装配面（WI1 增量①-④，上游只读探针锚，path@commit 全形钉定，
/// ISS-0045）：/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-rule/nop-rule-core/src/main/java/io/nop/rule/core/ 下：
///   excel/RuleTableModelParser.java:286,388,422（`-` / blank 单元格 = 缺省格
///     语义）+ excel/RuleModelHelper.java（行列标签辅助）；
///   model/compile/RuleDslModelLoader.java（DSL 装载：规则按名/版本装配为可执行
///     模型——MoonBit 侧投影 = 复合键键控的 RuleManager 装载面）；
///   model/compile/RuleModelCompiler.java:123-129,137,150,157（缺格 cell →
///     outputs[i][j]=IEvalAction.NULL_ACTION：查无输出即跳过，不报错无默认值）；
///   execute/DecoratedExecutableRule.java:16-36（beforeExecute 前置；
///     afterExecute **无论是否命中都执行**——rule.xdef 契约，评审钉定）；
///   execute/TraceVarsExecutableRule.java:11-23（isCollectLogMessage 门控 +
///     traceVars 执行日志可观察面）+ execute/RuleManager.java:21（IRuleManager）；
///   nop-rule-dao/.../entity/_gen/_NopRuleDefinition.java:29-34（ruleName +
///     ruleVersion 复合键——规则身份 = (名称, 版本) 二元组，非单名）。
/// 真实 xlsx 解析与 XPL 求值 = 宿主注入（闭裁决 (d)：本包只接结构化行列投影；
/// 闭裁决 (c)：钩子/输出表达式 = 注入闭包，XPL 引擎为宿主）。

///|
/// 规则复合键（_NopRuleDefinition.java:29-34：ruleName + ruleVersion）。
pub(all) struct RuleKey {
  rule_name : String
  rule_version : String
}

///|
pub fn rule_key(rule_name : String, rule_version : String) -> RuleKey {
  { rule_name, rule_version, }
}

///|
/// 复合键字符串形 `name@version`（RuleManager 键控用；同名不同版本 = 不同身份）。
pub fn RuleKey::to_string(self : RuleKey) -> String {
  "\{self.rule_name}@\{self.rule_version}"
}

///|
/// Excel 规则源投影（RuleTableModelParser.java:286,388,422）：结构化行列标签 +
/// 单元格文本。`-`、空白文本或缺失 = 缺省格（CellMissing → NULL_ACTION 面）；
/// 其余文本为字面文本投影（文本 → 输出列表的编译 = 宿主注入闭包，闭裁决 (d)）。
pub(all) enum TableCell {
  CellMissing
  CellText(String)
}

///|
/// 单元格文本投影（`-`/blank 语义，RuleTableModelParser.java:286/388/422）。
pub fn project_cell(text : String?) -> TableCell {
  match text {
    None => CellMissing
    Some(t) => if is_blank_or_dash(t) { CellMissing } else { CellText(t) }
  }
}

///|
fn is_blank_or_dash(t : String) -> Bool {
  if t == "-" {
    return true
  }
  for ch in t {
    if ch != ' ' && ch != '\t' && ch != '\n' && ch != '\r' {
      return false
    }
  }
  true
}

///|
/// Excel 规则表结构化投影（RuleTableModelParser + RuleModelHelper 投影）：
/// 行/列维度标签 + 按 `cell_key(行, 列)` 索引的单元格文本网格。
pub(all) struct RuleTableProjection {
  row_labels : Array[String]
  col_labels : Array[String]
  cells : Map[String, TableCell]
}

///|
/// 投影构造：body 尺寸须与标签数一致（越界 = 类型化 Err——Guard 投影）。
pub fn project_rule_table(
  row_labels : Array[String],
  col_labels : Array[String],
  body : Array[Array[String?]],
) -> Result[RuleTableProjection, String] {
  if body.length() != row_labels.length() {
    return Err(
      "rule table row count \{body.length()} != row_labels \{row_labels.length()}",
    )
  }
  let cells : Map[String, TableCell] = Map([])
  for r, row in body {
    if row.length() != col_labels.length() {
      return Err(
        "rule table row \{r} col count \{row.length()} != col_labels \{col_labels.length()}",
      )
    }
    for c, text in row {
      cells[@mx.cell_key(r, c)] = project_cell(text)
    }
  }
  Ok(RuleTableProjection::{ row_labels, col_labels, cells, })
}

///|
/// 缺省格感知读取（越界下标 = 缺省格，不报错——宿主网格边界最小投影）。
pub fn RuleTableProjection::cell(
  self : RuleTableProjection,
  row : Int32,
  col : Int32,
) -> TableCell {
  match self.cells.get(@mx.cell_key(row, col)) {
    Some(cell) => cell
    None => CellMissing
  }
}

///|
/// 缺格显式面（RuleModelCompiler.java:150：缺格 cell → outputs[i][j]=NULL_ACTION；
/// MoonBit 投影 = 空输出列表：查无输出即跳过，与 matrix 包缺格语义同源）。
pub fn null_action_outputs() -> Array[@tree.RuleOutputValue] {
  []
}

///|
/// 缺格计数（投影面自检用）。
pub fn RuleTableProjection::missing_cell_count(
  self : RuleTableProjection,
) -> Int32 {
  let mut n = 0
  for _, cell in self.cells {
    if cell is CellMissing {
      n += 1
    }
  }
  n
}

///|
/// 文本投影 → 矩阵单元编译（宿主注入闭包把文本编译为输出列表；缺格 →
/// NULL_ACTION 空输出列表即跳过——RuleModelCompiler.java:150 投影）。
/// 返回可直接装配 `@mx.MatrixRule::new` 的 cells 表。
pub fn matrix_cells_from_projection(
  projection : RuleTableProjection,
  compile_outputs : (String) -> Array[@tree.RuleOutputValue],
) -> Map[String, Array[@tree.RuleOutputValue]] {
  let cells : Map[String, Array[@tree.RuleOutputValue]] = Map([])
  for key, cell in projection.cells {
    match cell {
      CellMissing => cells[key] = null_action_outputs()
      CellText(text) => cells[key] = compile_outputs(text)
    }
  }
  cells
}

///|
/// 执行上下文（TraceVarsExecutableRule.java:11-23 投影：isCollectLogMessage
/// 门控 + traceVars 执行日志可观察面；记录最近一次执行的命中与输出）。
pub(all) struct RuleExecContext {
  key : RuleKey
  mut collect_log : Bool
  mut log_messages : Array[String]
  mut last_matched : Bool?
  mut last_outputs : Array[(String, @vae.Value)]
}

///|
pub fn RuleExecContext::new(
  key : RuleKey,
  collect_log~ : Bool = false,
) -> RuleExecContext {
  { key, collect_log, log_messages: [], last_matched: None, last_outputs: [], }
}

///|
/// 执行日志追加（仅 collect_log=true 时收集——isCollectLogMessage 门控投影）。
pub fn RuleExecContext::log(self : RuleExecContext, message : String) -> Unit {
  if self.collect_log {
    self.log_messages.push(message)
  }
}

///|
/// trace 记录（traceVars 面：命中 + 输出快照）。
pub fn RuleExecContext::record(
  self : RuleExecContext,
  result : @tree.RuleResult,
) -> Unit {
  self.last_matched = Some(result.hit)
  self.last_outputs = result.rt.outputs
}

///|
/// 钩子面（DecoratedExecutableRule.java:16-36）：before 前置；after **无论是否
/// 命中都执行**。钩子 = 注入闭包（XPL 求值引擎 = 宿主，闭裁决 (c)）。
pub(all) struct RuleHooks {
  before : ((RuleExecContext) -> Unit)?
  after : ((RuleExecContext) -> Unit)?
}

///|
pub fn rule_hooks(
  before~ : ((RuleExecContext) -> Unit)? = None,
  after~ : ((RuleExecContext) -> Unit)? = None,
) -> RuleHooks {
  { before, after, }
}

///|
/// 装配执行（DecoratedExecutableRule 投影）：before → 委托求值 → trace 记录 →
/// after 恒执行（命中与否无关——评审钉定语义）。
pub fn execute_decorated(
  ctx : RuleExecContext,
  hooks : RuleHooks,
  exec : () -> @tree.RuleResult raise @tree.RuleError,
) -> @tree.RuleResult raise @tree.RuleError {
  match hooks.before {
    Some(f) => f(ctx)
    None => ()
  }
  let result = exec()
  ctx.record(result)
  match hooks.after {
    Some(f) => f(ctx)
    None => ()
  }
  result
}

///|
/// 已装配规则体（RuleDslModelLoader 装载产物投影：决策树或决策矩阵）。
pub(all) enum RuleBody {
  RTree(@tree.TreeNode)
  RMatrix(@mx.MatrixRule)
}

///|
/// 规则定义：复合键 + 已装配规则体。
pub(all) struct RuleDefinition {
  key : RuleKey
  body : RuleBody
}

///|
pub fn rule_definition(key : RuleKey, body : RuleBody) -> RuleDefinition {
  { key, body, }
}

///|
/// 规则装载面（RuleManager.java:21 IRuleManager + RuleDslModelLoader 投影）：
/// 按 `name@version` 复合键注册/装载。真实 DSL/xlsx 装载 = 宿主注入——本面
/// 只接已装配的结构化定义。
pub struct RuleManager {
  defs : Map[String, RuleDefinition]
}

///|
pub fn RuleManager::new() -> RuleManager {
  RuleManager::{ defs: Map([]), }
}

///|
/// 注册（重复复合键 = 类型化 Err，绝不静默覆盖）。
pub fn RuleManager::register(
  self : RuleManager,
  definition : RuleDefinition,
) -> Result[Unit, String] {
  let key = definition.key.to_string()
  if self.defs.contains(key) {
    return Err("rule '\{key}' already registered")
  }
  self.defs[key] = definition
  Ok(())
}

///|
/// 装载（复合键缺失 = 类型化 Err——不落默认规则）。
pub fn RuleManager::load(
  self : RuleManager,
  key : RuleKey,
) -> Result[RuleDefinition, String] {
  match self.defs.get(key.to_string()) {
    Some(definition) => Ok(definition)
    None => Err("rule '\{key.to_string()}' not found")
  }
}

///|
/// 已注册规则数。
pub fn RuleManager::size(self : RuleManager) -> Int32 {
  self.defs.length()
}
