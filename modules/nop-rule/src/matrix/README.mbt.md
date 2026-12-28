# nop-rule/matrix（INV-R2）

`entropy-cloud/nop-rule/matrix`：决策矩阵模型 + 求值 + 聚合面（上游
`nop-rule-core` 的 `RuleDecisionMatrixModel` / `ExecutableMatrixRule` /
`NormalizeOutputExecutableRule` 投影）。

## 契约面

- `MatrixRule{row_decider, col_decider, cells}`：两 decider 均为
  `@tree.TreeNode`（构造期过 `build_tree`：叶编号 + <500 维守卫）；
  `cells` 按 CellPosition AB 名索引（`col_letters` Excel 列名投影：
  0→A、25→Z、26→AA、701→ZZ、702→AAA；key = 行字母 + 列字母）。
- `execute_matrix`（闭裁决 (b)）：先 row 后 col；multiMatch = 任一 decider
  子树 multiMatch；非 multiMatch 单一 first-match row×col → 恰一格，
  multiMatch = 全部命中 row 叶 × 全部命中 col 叶 笛卡尔积（行优先序）；
  缺格/空 outputs → NULL_ACTION（不报错、无默认值）；hit 只由 decider 决定。
- 聚合面（闭裁决 (d)）：`normalize(rt, defines)` 按声明输出聚合
  `get_output_list(name)`；8 方法 `min/max/sum/avg/weighted_avg/first/last/list`；
  未声明 aggregate → 默认 last；空列表 → `VNull` 默认值（mandatory=true →
  `EOutputEmpty`）；weighted_avg 权重取 `<name>_weight` 输出
  （`getWeightName` 投影），权重数≠值数 → `EWeightSizeMismatch`；
  数值面经 `to_dec`/`dec_add`/`dec_mul`/`dec_div(scale=6)` 收敛；
  不可比/不可加 → `EBadAggregate`。miss 不聚合（调用方仅在 hit=true 时调用）。
- `OutputDefine{name, type_name, aggregate, mandatory, use_weight}`
  （`RuleOutputDefineModel` 投影；`type_name` 仅承载不做 cast——降级声明）。

## 测试

包级 13 test 块（`matrix_cases.mbt`）：AB 名投影、row→col 单一命中、
笛卡尔积行优先序、缺格/空 outputs NULL_ACTION、500 叶维上限、
8 聚合方法（树 multiMatch 路径 6 方法 + 矩阵笛卡尔路径 avg）、
默认 last、weighted_avg 向量、权重数校验、mandatory 空/非 mandatory VNull、
miss 不强制 mandatory、数值收敛 + EBadAggregate、独立 multiMatch 标志。
