# nop-rule

`entropy-cloud/nop-rule` 是 nop 平台 MoonBit 移植的确定性规则映射引擎 module：
决策树（TREE 条件分支逐层匹配）+ 决策矩阵（MATX 行列交叉取值）+ 多输出累积 +
输出聚合，对应上游 `nop-rule`（MoonBit 侧只接结构化数据，零 DSL/Excel 解析）。

## 契约来源（上游只读探针锚，path@commit 钉定，ISS-0045）

- 锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  下 `nop-rule/nop-rule-core/src/main/java/io/nop/rule/core/`。
- 逐文件核实（评审实测：9 个 Maven 子模块 + 107 java；`core/model` 8 模型 +
  7 `_gen` + compile 4、`core/execute` 11 求值器、`core/expr` 1、`core/excel` 2）：
  - `model/execute/ExecutableRule.java` / `RuleDecider.java`——first-match +
    multiMatch 收集语义（闭裁决 (a)）。
  - `model/execute/ExecutableMatrixRule.java`——先 row 后 col、笛卡尔积、
    缺格 NULL_ACTION（闭裁决 (b)）。
  - `model/execute/NormalizeOutputExecutableRule.java` + `RuleAggregateMethod`——
    8 聚合方法、默认 last、权重数校验、mandatory 空（闭裁决 (d)）。
  - `model/entity/RuleDecisionTreeModel_gen` / `RuleDecisionMatrixModel_gen` /
    `RuleTableCellModel_gen` / `RuleOutputValueModel_gen` /
    `RuleOutputDefineModel_gen`——模型字段投影。
  - `model/compile/RuleModelCompiler.java`——predicate==null → ALWAYS_TRUE、
    行列维 <500 Guard（闭裁决 (a)/(b)）。
- pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 为上游 HEAD `4ae420b8` 祖先
  （2026-12-28 评审 `git merge-base --is-ancestor` 实测 OK，ISS-0045 形）。

## 包布局（`source = "src"`）

- `src/tree/`（包 id `entropy-cloud/nop-rule/tree`）：决策树模型/求值/多输出 +
  自建谓词子集（INV-R1；12 测试）。
- `src/matrix/`（包 id `entropy-cloud/nop-rule/matrix`）：决策矩阵模型/求值 +
  聚合面（INV-R2；13 测试）。
- `src/model/`（包 id `entropy-cloud/nop-rule/model`）：规则模型装配面——
  复合键 + Excel 行列投影 + 缺格 NULL_ACTION + 双钩子 + 复合键装载/日志
  （INV-R3；11 测试）。

依赖（闭裁决 (e)）：`entropy-cloud/nop-core`（`value` 包 `Value`/`Dec` 复用——
唯一值域）+ `entropy-cloud/nop-xlang`（输出 `valueExpr` 表达式求值能力依赖，
tree 包实际消费）。nop-eql `Cond` 不复用（SQL WHERE 列引用枚举无 EvalContext
绑定面——闭裁决 (e)），谓词自建小子集。

## 保真 / 降级表

| 上游面 | 本 module 处置 |
| --- | --- |
| 决策树 first-match / multiMatch / 结构性叶 / ALWAYS_TRUE 兜底 | 保真（`execute_tree` / `match_leaves`，闭裁决 (a) 逐项） |
| 矩阵 row→col、笛卡尔积、缺格 NULL_ACTION、AB 单元名、<500 维 | 保真（`execute_matrix`，闭裁决 (b) 逐项） |
| 多输出 `(name,value)` 顺序累积 | 保真（`RuleRuntime`，闭裁决 (c)） |
| 8 聚合方法 / 默认 last / `<name>_weight` / mandatory 空 | 保真（`normalize`，闭裁决 (d)；avg/weighted_avg 以 Dec scale=6 收敛） |
| 规则 DSL/Excel 解析（`core/excel/RuleModelHelper`+`RuleTableModelParser`、`RuleExprParser`、`RuleDslModelLoader`） | 真实 xlsx/DSL 解析 = 宿主注入；结构化行列投影 + 缺格 NULL_ACTION + 复合键装载 = 保真（`src/model/`，WI1 增量①②④） |
| codegen（上游 `nop-rule-codegen` 子模块） | 不移植（闭裁决 (f)） |
| service/dao/web/api/meta/app 宿主面 + 版本/角色 | 宿主（不移植）；执行日志/trace 门控面 + XPL 钩子装配面 = 保真投影（钩子/XPL 求值 = 注入闭包，宿主引擎——`execute_decorated`/`RuleExecContext`，WI1 增量③④；afterExecute 恒执行语义保真） |
| 动态加载/热更新 | 宿主 |
| 谓词 `Expr` 表达式兜底分支（XNode filter 面） | 降级为结构子集 Always/Compare/In/And/Or（表达式判定面经输出 `valueExpr` 承载，闭裁决 (e)） |
| 聚合后按 `type` cast | 降级：`type_name` 仅承载不做 cast（数值面收敛为 Value 域） |
| `RuleOutputValueModel.valueExpr`（XLang 表达式） | 经 nop-xlang `eval` 求值（证据 = 环境）；求值失败 → `EBadExpr` |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                          # workspace 全树四后端
cd modules/nop-rule && moon test --target all                   # 成员级四后端
moon test -p entropy-cloud/nop-rule/tree -p entropy-cloud/nop-rule/matrix -p entropy-cloud/nop-rule/model  # 包级
```

包级 36 test 块（tree 12 + matrix 13 + model 11），四后端绿。`moon check --deny-warn` 与
`moon fmt --check` 随 workspace 门禁执行。
| 矩阵 multiMatch 语义 | 上游为矩阵级单 flag（any-of-both 同作用于两 decider）；本实现 per-decider 各自生效——仅恰一侧子树 multiMatch 时与上游可观测不同 | 已注册偏差（WI1 复审 O1，测试钉定） |
| weighted_avg 权重回退 | 上游 useWeight 门控+空权重回退 1.0 退化 sum/count；本实现缺失/数不匹配一律 EWeightSizeMismatch（fail-loud 更严） | 已注册偏差（WI1 复审 O2） |
