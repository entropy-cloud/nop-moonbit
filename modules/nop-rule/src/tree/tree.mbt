/// INV-R1 决策树模型 + 求值面（上游只读探针锚，path@commit 全形钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-rule/nop-rule-core/src/main/java/io/nop/rule/core/model/execute/
///     ExecutableRule.java（execute：节点谓词失败→子树整体 return false；
///       子分支声明序 first-match，仅 multiMatch=true 继续收集全部命中）
///     RuleDecider.java（execute(Consumer) 同语义，供矩阵复用）
///   model/entity/RuleDecisionTreeModel_gen.java（_gen 字段：id/label/description/
///     message/leafIndex/multiMatch/outputs/predicate/children）
///   model/compile/RuleModelCompiler.java（compilePredicate：predicate==null →
///     IEvalPredicate.ALWAYS_TRUE；compileMatrix：行列上限 <500 Guard.checkArgument）
///
/// 闭裁决 (a)：分支/叶为**结构性**（无 children=叶），无独立 default-branch 节点，
/// predicate 缺省编译为 ALWAYS_TRUE 兜底；匹配按声明序 first-match，
/// multiMatch=true 继续收集。证据面 = Map[String, Value]（EvalContext 最小投影）。
/// 谓词不复用 nop-eql Cond（闭裁决 (e)：Cond/CmpOp 为 SQL WHERE 列引用枚举），
/// 自建小谓词子集 Always/Compare/In/And/Or；值域收敛 nop-core Value/Dec。

///|
/// 证据：变量名 → 值（EvalContext.resolve 最小投影）。
pub(all) struct Evidence {
  vars : Map[String, @vae.Value]
}

///|
pub fn Evidence::new() -> Evidence {
  { vars: Map::from_array([]), }
}

///|
pub fn Evidence::set(self : Evidence, name : String, v : @vae.Value) -> Unit {
  self.vars.set(name, v)
}

///|
/// 谓词比较算子（规则谓词子集，非 eql Cond/CmpOp）。
#derive(Eq, Debug)
pub(all) enum PredOp {
  OpEq
  OpNe
  OpGt
  OpGe
  OpLt
  OpLe
}

///|
/// 规则谓词（闭裁决 (e)：自建小子集，Always/Compare/In/And/Or；无 Expr 节点——
/// 表达式面由输出 valueExpr 经 nop-xlang 承载，谓词保持纯结构判定）。
#derive(Eq, Debug)
pub(all) enum Predicate {
  AlwaysTrue
  Compare(PredOp, String, @vae.Value)
  In(String, Array[@vae.Value])
  And(Predicate, Predicate)
  Or(Predicate, Predicate)
}

///|
/// 谓词求值：证据缺失/VNull 一律不命中（Compare/In）；序比较不可比 → 不命中。
pub fn eval_predicate(p : Predicate, ev : Evidence) -> Bool {
  match p {
    AlwaysTrue => true
    Compare(op, name, rhs) => {
      let got = ev.vars.get(name)
      match got {
        None => false
        Some(g) =>
          match (op, g) {
            (OpEq, _) => @vae.value_eq(g, rhs)
            (OpNe, _) => !@vae.value_eq(g, rhs)
            (_, @vae.VNull) => false
            _ =>
              match @vae.value_compare(g, rhs) {
                None => false
                Some(c) =>
                  match op {
                    OpGt => c > 0
                    OpGe => c >= 0
                    OpLt => c < 0
                    OpLe => c <= 0
                    _ => false
                  }
              }
          }
      }
    }
    In(name, values) => {
      let got = ev.vars.get(name)
      match got {
        None => false
        Some(g) => {
          let mut hit = false
          for v in values {
            if @vae.value_eq(g, v) {
              hit = true
              break
            }
          }
          hit
        }
      }
    }
    And(a, b) => eval_predicate(a, ev) && eval_predicate(b, ev)
    Or(a, b) => eval_predicate(a, ev) || eval_predicate(b, ev)
  }
}

///|
/// 错误族：suberror 承 NOP 异常投影（聚合面错误在 matrix 包同族收敛）。
#derive(Eq, Debug)
pub(all) suberror RuleError {
  EBadExpr(String) // 输出 valueExpr 求值失败（RuleOutputAction invoke 失败投影）
  EDimOverflow(String) // 行/列叶维数 ≥500（RuleModelCompiler.compileMatrix Guard 投影）
  EOutputEmpty(String) // 命中且 mandatory 输出为空（ERR_RULE_OUTPUT_VAR_NOT_ALLOW_EMPTY）
  EWeightSizeMismatch(String) // weighted_avg 权重数≠值数（ERR_RULE_AGGREGATE_WEIGHT_SIZE_NOT_MATCH）
  EBadAggregate(String) // 聚合操作数/类型非法（数值面收敛失败）
}

///|
/// 输出值来源：字面量或表达式（RuleOutputValueModel value | valueExpr 闭裁决 (c)）。
#derive(Eq, Debug)
pub(all) enum OutputSource {
  OLit(@vae.Value)
  OExpr(@xlang.Expr)
}

///|
/// 节点输出项：name + 值来源（RuleOutputValueModel{name, value|valueExpr}）。
#derive(Eq, Debug)
pub(all) struct RuleOutputValue {
  name : String
  source : OutputSource
}

///|
/// RuleRuntime 投影：输出按名累积的扁平 (name,value) 列表（ruleRt.addOutput 面）。
pub(all) struct RuleRuntime {
  outputs : Array[(String, @vae.Value)]
}

///|
pub fn RuleRuntime::new() -> RuleRuntime {
  { outputs: [], }
}

///|
pub fn RuleRuntime::add_output(
  self : RuleRuntime,
  name : String,
  v : @vae.Value,
) -> Unit {
  self.outputs.push((name, v))
}

///|
/// getOutputList 投影：同名输出的按序累积列表（聚合面输入）。
pub fn RuleRuntime::get_output_list(
  self : RuleRuntime,
  name : String,
) -> Array[@vae.Value] {
  let out = []
  for kv in self.outputs {
    if kv.0 == name {
      out.push(kv.1)
    }
  }
  out
}

///|
/// 决策树节点（RuleDecisionTreeModel 结构投影）。分支/叶为结构性：children 空 = 叶。
/// predicate 已编译（缺省 ALWAYS_TRUE，闭裁决 (a)）；multiMatch 在分支层消费：
/// false = 声明序 first-match，true = 继续收集全部命中分支。
/// leaf_index 由 build_tree 按叶声明序编号（calcLeafIndex 投影），-1 = 未编号。
pub(all) struct TreeNode {
  predicate : Predicate
  multi_match : Bool
  outputs : Array[RuleOutputValue]
  children : Array[TreeNode]
  mut leaf_index : Int32
}

///|
/// 节点构造（predicate 缺省 = ALWAYS_TRUE 兜底；leaf_index 待 build_tree 编号）。
pub fn node(
  predicate~ : Predicate = AlwaysTrue,
  multi_match~ : Bool = false,
  outputs~ : Array[RuleOutputValue] = [],
  children~ : Array[TreeNode] = [],
) -> TreeNode {
  { predicate, multi_match, outputs, children, leaf_index: -1, }
}

///|
/// 叶构造便捷面。
pub fn leaf(
  outputs~ : Array[RuleOutputValue] = [],
  predicate~ : Predicate = AlwaysTrue,
) -> TreeNode {
  node(predicate~, outputs~)
}

///|
fn is_leaf(t : TreeNode) -> Bool {
  t.children.is_empty()
}

///|
/// calcLeafIndex 投影：叶按声明序编号；同时执行 <500 维上限守卫
/// （RuleModelCompiler.compileMatrix Guard.checkArgument 投影，闭裁决 (b)）。
pub fn build_tree(
  root : TreeNode,
  what~ : String = "tree",
) -> TreeNode raise RuleError {
  let mut idx = 0
  let mut overflow : Bool = false
  fn walk(t : TreeNode) -> Unit {
    if is_leaf(t) {
      t.leaf_index = idx
      idx = idx + 1
      if idx >= 500 {
        overflow = true
      }
    } else {
      for c in t.children {
        walk(c)
      }
    }
  }

  walk(root)
  if overflow {
    raise EDimOverflow(what)
  }
  root
}

///|
/// 子树任一节点 multiMatch=true（闭裁决 (b)：矩阵 multiMatch = 任一 decider 子树
/// multiMatch）。
pub fn tree_has_multi(t : TreeNode) -> Bool {
  if t.multi_match {
    return true
  }
  let mut any = false
  for c in t.children {
    if tree_has_multi(c) {
      any = true
      break
    }
  }
  any
}

///|
/// RuleDecider.execute(Consumer) 投影：收集命中叶下标。声明序 first-match
/// （multi=false 只收首个命中分支内的叶）或收集全部（multi=true）。
/// 节点谓词失败 → 子树整体不命中（不继续兄弟）。
pub fn match_leaves(t : TreeNode, ev : Evidence, multi : Bool) -> Array[Int32] {
  let out : Array[Int32] = []
  fn walk(t : TreeNode) -> Bool {
    if !eval_predicate(t.predicate, ev) {
      return false
    }
    if is_leaf(t) {
      out.push(t.leaf_index)
      return true
    }
    let mut any = false
    for c in t.children {
      if walk(c) {
        any = true
        if !multi {
          return true
        }
      }
    }
    any
  }

  let _ = walk(t)
  out
}

///|
/// RuleOutputAction.invoke 投影：输出逐项求值后 ruleRt.addOutput——顺序动作面
/// （闭裁决 (c)：多输出 = SeqEvalAction，按序累积扁平 (name,value)）。
pub fn fire_outputs(
  outputs : Array[RuleOutputValue],
  rt : RuleRuntime,
  ev : Evidence,
) -> Unit raise RuleError {
  for ov in outputs {
    let v : @vae.Value = match ov.source {
      OLit(v) => v
      OExpr(e) => {
        let entries : Array[(String, @vae.Value)] = []
        for k, val in ev.vars {
          entries.push((k, val))
        }
        @xlang.eval(e, @xlang.Env::from_array(entries)) catch {
          _ => raise EBadExpr(ov.name)
        }
      }
    }
    rt.add_output(ov.name, v)
  }
}

///|
/// 整树求值结果：命中与否 + 输出累积（ExecutableRule.execute + RuleRuntime 投影）。
pub(all) struct RuleResult {
  hit : Bool
  rt : RuleRuntime
}

///|
/// ExecutableRule.execute 投影（闭裁决 (a)）：先判本节点谓词，叶则射输出并命中；
/// 分支按声明序逐子求值——multiMatch=false 首个命中分支即返回，true 继续收集。
pub fn execute_tree(t : TreeNode, ev : Evidence) -> RuleResult raise RuleError {
  let rt = RuleRuntime::new()
  let hit = exec_node(t, ev, rt)
  { hit, rt, }
}

///|
fn exec_node(
  t : TreeNode,
  ev : Evidence,
  rt : RuleRuntime,
) -> Bool raise RuleError {
  if !eval_predicate(t.predicate, ev) {
    return false
  }
  if is_leaf(t) {
    fire_outputs(t.outputs, rt, ev)
    return true
  }
  let mut any = false
  for c in t.children {
    if exec_node(c, ev, rt) {
      any = true
      if !t.multi_match {
        return true
      }
    }
  }
  any
}
