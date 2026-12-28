# 规则引擎（nop-rule）

> 何时读我：要移植 Nop 的规则引擎、实现“条件组合 → 输出值”的决策逻辑、或把 Excel 规则表接入 MoonBit 时。
> 证据：`~/app/nop-entropy/docs-for-ai/03-modules/nop-rule.md`、`~/app/nop-entropy/nop-rule/` 源码。`[S]` 官方文档/源码。
> 已交付实现：本文上游研究面中 nop-rule 可移植面（决策树/决策矩阵确定性映射、multiMatch 笛卡尔积、聚合默认 last）已落 `modules/nop-rule`（状态权威：`docs/architecture/nop-moonbit-module-map.md` §6.5）。

## 1. 它是什么（先纠正直觉）

`nop-rule` 是**确定性映射引擎**（决策树/决策矩阵），解决“条件组合 → 输出值”的确定性决策点。

nop-rule 的 owner doc 明确写着：业务规则本质是条件表的映射，**不是**事实推理网——Rete、冲突消解、前向链在 ERP 评分映射场景里与业务概念不直接对应，引入反而增加复杂度。

所以移植时不要去找 Rete 算法，它就是：

```
输入上下文 → 匹配条件分支 → 命中节点输出一组值 → 可选的聚合
```

## 2. 能力清单 `[S]`

- **决策树（TREE）**：条件分支逐层匹配。
- **决策矩阵（MATX）**：多维度行列交叉取值。
- **多输出**：一次匹配产出多个维度（如平衡记分卡的财务/客户/流程/学习 + 加权综合）。
- **版本管理**：`ruleName` + `ruleVersion` 复合主键。
- **角色级访问控制**：`NopRuleRole`。
- **执行日志**：`NopRuleLog`。
- **定义格式**：Excel / XML / YAML，**Excel 是主流编辑方式**。
- **输出聚合**：`min` / `max` / `sum` / `avg` / `weighted_avg` / `first` / `last` / `list`。
- **钩子**：`beforeExecute` / `afterExecute`（XPL）。

核心实体：`NopRuleDefinition`（ruleType TREE/MATX + modelText XML）、`NopRuleNode`（条件谓词 + 输出）、`NopRuleRole`、`NopRuleLog`。

## 3. 二重 DSL（理解 nop-rule 的关键）

谓词条件和输出值用的是**两套不同引擎** `[S]`：

### 谓词条件（分支导航）

`RuleExprParser` 继承 `SimpleExprParser` + `ExprFeatures.ALL`，三层降级：

1. **自动比较**：单值文本/数字/布尔包装成 `varName == value`（`Winter` → `season == 'Winter'`，`100` → `guestCount == 100`）。
2. **运算符简写**：`>= 3 and < 5`、`in [A,B]`、`not in [1,2]`、`not == 'VIP'`、`contains 'abc'`、`startsWith 'A'`。
3. **完整 XLang 表达式**：`a + b > c * 2`、`round(score) >= 60` 等。

编译路径：`RuleExprParser` → XLang AST → `ExpressionToFilterBeanTransformer`；无法分解为 filter-bean 的复杂表达式会被包装成 `<expr value="{ast}"/>`，由 `XLangCompileTool` 编译为 `IEvalPredicate`。特殊值 `-` 或空 = `ALWAYS_TRUE`。

### 输出值

`XLangCompileTool.compileSimpleExpr()` → 完整 XLang 表达式：算术、函数调用、属性链、字面量。

**移植含义**：谓词层可以先用一个小的表达式子集（比较/and/or/in/contains）实现，输出层可以先只支持字面量与简单算术，再逐步扩展。不必一开始就搬完整 XLang。

## 4. MoonBit 设计

```moonbit
///|
pub(all) enum RuleType {
  Tree
  Matrix
}

///|
pub(all) enum Predicate {
  Always
  Compare(name~ : String, op~ : CompareOp, value~ : Literal)
  In(name~ : String, values~ : Array[Literal])
  And(Array[Predicate])
  Or(Array[Predicate])
  Expr(String) // 兜底：完整表达式
}

///|
pub(all) enum Aggregate {
  Min
  Max
  Sum
  Avg
  WeightedAvg
  First
  Last
  List
}

///|
pub(all) struct RuleNode {
  id : String
  condition : Predicate
  outputs : Array[(String, Literal)]
  children : Array[RuleNode]
}

///|
pub fn eval_tree(node : RuleNode, ctx : EvalContext) -> Option[Array[(String, Literal)]] {
  if !eval_predicate(node.condition, ctx) {
    return None
  }
  for child in node.children {
    match eval_tree(child, ctx) {
      Some(result) => return Some(result)
      None => ()
    }
  }
  Some(node.outputs)
}
```

- `Literal` 用 enum（`Str`/`Num`/`Bool`），`EvalContext` 是 `Map[String, Literal]`。
- 决策矩阵：`struct MatrixRule { row_dims : Array[Dimension]; col_dims; cells : Array[Array[Cell]] }`，求值是维度匹配 + 单元格查找。
- 聚合：`fn aggregate(kind : Aggregate, values : Array[Double]) -> Double`。
- 版本：`struct RuleKey { name : String; version : Int32 }`。
- Excel 解析放在宿主或单独的 xlsx 包；MoonBit 侧只接结构化数据。
- XPL 钩子用函数值 `(ctx) -> Unit`，不需要完整的 XPL 解释器。

## 5. 为什么适合 MoonBit

- 纯函数：`(rules, context) -> outputs`，无 I/O。
- 数据驱动：规则是可序列化的树/矩阵。
- 测试容易：每条规则用例就是一个 `(context, expected)`。
- 类型安全：`Predicate`/`Literal`/`Aggregate` 都是 enum，`match` 穷尽。
- 可增量：先支持核心谓词子集，再扩展表达式。

## 6. 移植步骤

1. `Literal`、`Predicate`、`EvalContext`、`eval_predicate`。
2. 决策树 `eval_tree` + 多输出。
3. 决策矩阵。
4. 聚合函数。
5. Excel/XML/YAML 模型加载（宿主或独立包）。
6. 版本 + 执行日志模型。
7. XPL 钩子（可选）。

## 7. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 去找 Rete/前向链 | 这是确定性映射 |
| 把谓词和输出当同一套表达式 | 两者是不同引擎/不同子集 |
| 一开始就搬完整 XLang | 先用小表达式子集 |
| 用字符串表示规则 | enum + struct |
| 忽略 `ALWAYS_TRUE` 分支 | 显式建模 |
| 忽略版本复合键 | `RuleKey { name, version }` |
| 在求值里读 Excel | 先加载成模型 |

## 8. 证据

- `~/app/nop-entropy/docs-for-ai/03-modules/nop-rule.md`
- `~/app/nop-entropy/nop-rule/{nop-rule-core,nop-rule-meta,nop-rule-service,nop-rule-web,nop-rule-dao,nop-rule-api,nop-rule-codegen}`
- XLang 背景：`xlang-porting.md`
