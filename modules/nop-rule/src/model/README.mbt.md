# nop-rule/model（INV-R3）

`entropy-cloud/nop-rule/model`：规则模型装配面（上游 `nop-rule-core` 的
`RuleDslModelLoader` / `RuleManager` / `DecoratedExecutableRule` /
`TraceVarsExecutableRule` / `excel/RuleTableModelParser` 投影）。

## 契约面（WI1 增量①-④）

- 复合键 `RuleKey{rule_name, rule_version}`（`_NopRuleDefinition.java:29-34`
  投影）：规则身份 = `name@version` 二元组，同名不同版本 = 不同身份。
- Excel 规则源投影（增量①，`RuleTableModelParser.java:286,388,422` +
  `RuleModelHelper.java`）：`project_cell`（None/`-`/空白文本 → `CellMissing`）
  + `project_rule_table`（行列标签 + `cell_key` 索引网格，尺寸失配 = 类型化
  Err）；真实 xlsx 解析 = 宿主注入（闭裁决 (d)）。
- 缺格 NULL_ACTION 显式面（增量②，`RuleModelCompiler.java:150`）：
  `null_action_outputs()` = 空输出列表（查无输出即跳过，不报错无默认值）；
  `matrix_cells_from_projection` 经宿主注入闭包把文本投影编译为矩阵单元表，
  缺格 → 空输出列表直配 `@mx.MatrixRule::new`。
- 双钩子面（增量③，`DecoratedExecutableRule.java:16-36`）：
  `execute_decorated` = before 前置 → 委托求值 → trace 记录 → after **恒执行
  （无论是否命中——rule.xdef 契约，评审钉定）**；钩子 = 注入闭包（XPL 求值
  引擎 = 宿主，闭裁决 (c)）。
- 复合键装载 + 日志可观察面（增量④，`RuleManager.java:21` +
  `TraceVarsExecutableRule.java:11-23`）：`RuleManager`（复合键注册/装载，
  重复注册/缺失装载 = 类型化 Err）+ `RuleExecContext`（`collect_log` 门控
  `log`、`record` 命中/输出快照 = traceVars 投影）；真实 DSL/xlsx 装载 = 宿主
  注入——本面只接已装配的结构化 `RuleDefinition{key, body}`（`RTree`/`RMatrix`）。

## 测试

包级 11 test 块（`model_cases.mbt`）：复合键身份、`-`/blank/缺失单元格投影、
投影网格 + 越界缺格、尺寸失配 Err、NULL_ACTION 空输出面、文本投影 → 矩阵单元
编译（缺格跳过）、缺格端到端（命中无输出）、after 恒执行（未命中路径）、
trace 记录 + 日志门控、RuleManager 重复/缺失装载、tree/matrix 双体装载。
