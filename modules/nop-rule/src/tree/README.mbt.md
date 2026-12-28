# nop-rule/tree（INV-R1）

`entropy-cloud/nop-rule/tree`：决策树模型 + 确定性求值面（上游 `nop-rule-core` 的
`RuleDecisionTreeModel` / `ExecutableRule` / `RuleDecider` 投影）。

## 契约面

- `Predicate`（自建小谓词子集，闭裁决 (e)：nop-eql `Cond` 为 SQL WHERE 列引用枚举，
  不复用）：`AlwaysTrue` / `Compare(eq|ne|gt|ge|lt|le)` / `In` / `And` / `Or`，
  值域收敛 nop-core `Value`/`Dec`（`value_eq` 数值感知相等、`value_compare` 序比较；
  证据缺失/VNull/不可比一律不命中）。
- `TreeNode`：结构性分支/叶（无 children = 叶，无独立 default-branch 节点）；
  predicate 缺省编译为 `AlwaysTrue` 兜底分支形态（`compilePredicate` 投影）；
  `multi_match` 在分支层消费；`leaf_index` 由 `build_tree` 按叶声明序编号
  （`calcLeafIndex` 投影）并执行 <500 维上限守卫（`compileMatrix` Guard 投影）。
- `execute_tree`（`ExecutableRule.execute` 投影）：节点谓词失败 → 子树整体 false；
  子分支声明序 first-match，`multi_match=true` 继续收集全部命中。
- 输出面（闭裁决 (c)）：节点携带 `RuleOutputValue{name, OLit|OExpr}` 列表，
  顺序求值（`OExpr` 经 nop-xlang `eval`，证据为环境）后 `RuleRuntime::add_output`
  累积扁平 `(name,value)` 列表；表达式求值失败 → `EBadExpr`。
- 错误族 `RuleError`：`EBadExpr` / `EDimOverflow` / `EOutputEmpty` /
  `EWeightSizeMismatch` / `EBadAggregate`（后四类主要在 matrix 包消费）。

## 测试

包级 12 test 块（`tree_cases.mbt`）：first-match 声明序、multiMatch 收集、
ALWAYS_TRUE 兜底、结构性叶/子树 false、输出顺序累积（含 valueExpr）、
EBadExpr、500 叶维上限、499 叶编号、谓词子集矩阵、分支层 multiMatch、
未命中空输出、`get_output_list` 累积。
