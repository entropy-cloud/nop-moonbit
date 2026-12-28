/// nop-compat runner — dsl:rule adapter driver（WI1 engine-rule-compat 增量⑤）。
///
/// **契约现实（闭裁决 (c)，评审钉定）**：`dsl:rule` **不是** suite manifest 声明的
/// driver 契约（suite.json drivers 列表仅 14 份已声明契约，无 `dsl:rule`；无
/// `drivers/dsl/rule.md`、无 `cases/dsl/rule`）。故本 driver **不经**
/// DriverRegistry::register 注册（INV-WI1-R1 拒绝未声明契约注册——该拒绝行为
/// 由 driver_rule_tests.mbt 显式钉定为证据面），测试直接经 `Driver` trait
/// `supports`/`execute` + `dispatch` 携合成 case 驱动。suite manifest 声明缺口
/// 入计划 `## Deferred But Adjudicated`，本 WI 不改 suite.json / registry_generated
/// / embed 生成物。
///
/// Driver 形态 = runner `pub trait Driver`（adapter_spi.mbt：supports/execute），
/// 语义投影面全部经 `entropy-cloud/nop-rule`（tree/matrix/model 包）承载，本包
/// 不重实现规则语义。真实 xlsx 解析与 XPL 求值 = 宿主注入（闭裁决 (d)）——
/// 构造期注入四路闭包：
/// - `execute_tree_fn` / `execute_matrix_fn`：决策树/矩阵求值（合成证据 →
///   JSON 信封 `{matched, outputs}`）；
/// - `hooks_fn`：beforeExecute/afterExecute 双钩子面（model 包
///   `execute_decorated`；**afterExecute 无论是否命中都执行**——评审钉定）；
/// - `rule_key_fn`：ruleName+ruleVersion 复合键 + 执行日志/trace 可观察面
///   （model 包 RuleManager / RuleExecContext 投影）。
///
/// 上游锚（path@commit，ISS-0045）：
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
/// `nop-rule/nop-rule-core/src/main/java/io/nop/rule/core/`（model/excel/execute 各文件见
/// `modules/nop-rule/src/model/model.mbt` 头注逐文件钉定）。

///|
/// dsl surface `rule` feature driver：语义闭包注入式 Driver 实现。
pub(all) struct RuleDriver {
  execute_tree_fn : (Json) -> Result[Json, String]
  execute_matrix_fn : (Json) -> Result[Json, String]
  hooks_fn : (Json) -> Result[Json, String]
  rule_key_fn : (Json) -> Result[Json, String]
}

///|
pub fn rule_driver(
  execute_tree_fn : (Json) -> Result[Json, String],
  execute_matrix_fn : (Json) -> Result[Json, String],
  hooks_fn : (Json) -> Result[Json, String],
  rule_key_fn : (Json) -> Result[Json, String],
) -> RuleDriver {
  RuleDriver::{ execute_tree_fn, execute_matrix_fn, hooks_fn, rule_key_fn, }
}

///|
impl Driver for RuleDriver with fn supports(
  _self : RuleDriver,
  surface : String,
  feature : String,
  action : String,
) -> Bool {
  surface == "dsl" &&
  feature == "rule" &&
  (
    action == "rule.execute-tree" ||
    action == "rule.execute-matrix" ||
    action == "rule.hooks" ||
    action == "rule.rule-key"
  )
}

///|
impl Driver for RuleDriver with fn execute(
  self : RuleDriver,
  request : DriverRequest,
) -> Result[DriverOutput, String] {
  if request.surface != "dsl" || request.feature != "rule" {
    return Err(
      "rule driver only serves dsl/rule, got '\{request.surface}/\{request.feature}'",
    )
  }
  let handler : (Json) -> Result[Json, String] = match request.action {
    "rule.execute-tree" => self.execute_tree_fn
    "rule.execute-matrix" => self.execute_matrix_fn
    "rule.hooks" => self.hooks_fn
    "rule.rule-key" => self.rule_key_fn
    _ => return Err("rule driver has no action '\{request.action}' on dsl/rule")
  }
  match handler(request.params) {
    Ok(body) => Ok(DriverOutput::{ status: None, body, raw: None, })
    Err(e) => Err(e)
  }
}
