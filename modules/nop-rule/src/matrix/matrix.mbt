/// INV-R2 决策矩阵模型 + 求值 + 聚合面（上游只读探针锚，path@commit 全形钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-rule/nop-rule-core/src/main/java/io/nop/rule/core/model/execute/
///     ExecutableMatrixRule.java（先 row 后 col；非 multiMatch 单一 first-match
///       row×col 恰一次；multiMatch = 全部命中 row leafIndex × col leafIndex
///       笛卡尔积逐格 invoke；缺格/空 outputs → IEvalAction.NULL_ACTION 不报错）
///   model/entity/{RuleDecisionMatrixModel_gen,RuleTableCellModel_gen}.java
///     （rowDecider/colDecider 均 RuleDecisionTreeModel；cells 按 CellPosition
///     AB 名索引；cell={pos, outputs}；leafIndex 决定维下标）
///   execute/NormalizeOutputExecutableRule.java + RuleAggregateMethod（8 种
///     min/max/sum/avg/weighted_avg/first/last/list；未声明默认=last；
///     weighted_avg 权重取 <name>_weight（getWeightName），权重数≠值数 →
///     ERR_RULE_AGGREGATE_WEIGHT_SIZE_NOT_MATCH；命中且 mandatory 空 →
///     ERR_RULE_OUTPUT_VAR_NOT_ALLOW_EMPTY；空列表→默认值）
///   model/entity/RuleOutputDefineModel_gen.java（name/type/aggregate/mandatory/useWeight）

///|
/// 聚合方法（RuleAggregateMethod 8 值，闭裁决 (d)，不裁剪）。
#derive(Eq, Debug)
pub(all) enum AggregateMethod {
  AggMin
  AggMax
  AggSum
  AggAvg
  AggWeightedAvg
  AggFirst
  AggLast
  AggList
}

///|
/// 声明输出面（RuleOutputDefineModel{name,type,aggregate,mandatory,useWeight}）。
/// type 仅承载不做 cast（数值面收敛声明：聚合结果保持 Value 域，README 载降级）。
pub(all) struct OutputDefine {
  name : String
  type_name : String?
  aggregate : AggregateMethod?
  mandatory : Bool
  use_weight : Bool
}

///|
pub fn out_define(
  name : String,
  aggregate~ : AggregateMethod? = None,
  mandatory~ : Bool = false,
  type_name~ : String? = None,
  use_weight~ : Bool = false,
) -> OutputDefine {
  { name, type_name, aggregate, mandatory, use_weight, }
}

///|
/// 决策矩阵单元族：CellPosition AB 名 → 输出列表（RuleTableCellModel{pos,outputs}）。
/// 单元缺格/空 outputs = NULL_ACTION 语义：查无输出即跳过，不报错、无默认值。
pub(all) struct MatrixRule {
  row_decider : @tree.TreeNode
  col_decider : @tree.TreeNode
  cells : Map[String, Array[@tree.RuleOutputValue]]
}

///|
/// 构造即编译：两 decider 过 build_tree（叶编号 calcLeafIndex + <500 维守卫，
/// RuleModelCompiler.compileMatrix Guard 投影）。
pub fn MatrixRule::new(
  row_decider : @tree.TreeNode,
  col_decider : @tree.TreeNode,
  cells : Map[String, Array[@tree.RuleOutputValue]],
) -> MatrixRule raise @tree.RuleError {
  let _ = @tree.build_tree(row_decider, what="row")
  let _ = @tree.build_tree(col_decider, what="col")
  { row_decider, col_decider, cells, }
}

///|
/// Excel 列名投影（CellPosition AB 名）：0→A, 25→Z, 26→AA, 701→ZZ, 702→AAA。
pub fn col_letters(idx : Int32) -> String {
  let sb = StringBuilder()
  fn emit(i : Int32) -> Unit {
    match (65 + i).to_char() {
      Some(c) => sb.write_char(c)
      None => ()
    }
  }

  let mut n = idx
  if n < 26 {
    emit(n)
  } else {
    let tail : Array[Int32] = []
    while n >= 26 {
      tail.push(n % 26)
      n = n / 26 - 1
    }
    emit(n)
    let mut j = tail.length() - 1
    while j >= 0 {
      emit(tail[j])
      j = j - 1
    }
  }
  sb.to_string()
}

///|
/// CellPosition AB 名：行下标字母 + 列下标字母。
pub fn cell_key(row_idx : Int32, col_idx : Int32) -> String {
  col_letters(row_idx) + col_letters(col_idx)
}

///|
/// ExecutableMatrixRule.execute 投影（闭裁决 (b)）：
/// ① 先 row 后 col 各按其 decider 求值（multiMatch = 任一 decider 子树 multiMatch）；
/// ② 非 multiMatch：row×col 各单一 first-match → 恰一格；
///    multiMatch：全部命中 row 叶 × 全部命中 col 叶 笛卡尔积逐格（行优先序）；
/// ③ 缺格/空 outputs → NULL_ACTION（不报错、无默认值，输出列表空项跳过）；
/// ④ 整条规则命中与否只由两个 decider 决定。
pub fn execute_matrix(
  m : MatrixRule,
  ev : @tree.Evidence,
) -> @tree.RuleResult raise @tree.RuleError {
  let row_multi = @tree.tree_has_multi(m.row_decider)
  let col_multi = @tree.tree_has_multi(m.col_decider)
  let rows = @tree.match_leaves(m.row_decider, ev, row_multi)
  let cols = @tree.match_leaves(m.col_decider, ev, col_multi)
  let rt = @tree.RuleRuntime::new()
  if rows.is_empty() || cols.is_empty() {
    return { hit: false, rt, }
  }
  for r in rows {
    if r < 0 || r >= 500 {
      raise @tree.EDimOverflow("row")
    }
    for c in cols {
      if c < 0 || c >= 500 {
        raise @tree.EDimOverflow("col")
      }
      match m.cells.get(cell_key(r, c)) {
        None => () // 缺格 = NULL_ACTION
        Some(outputs) => @tree.fire_outputs(outputs, rt, ev)
      }
    }
  }
  { hit: true, rt, }
}

///|
/// NormalizeOutputExecutableRule 投影（闭裁决 (d)）：命中后对每个声明输出聚合
/// ruleRt.getOutputList(name)。未声明 aggregate → 默认 last；空列表 → VNull 默认值
/// （mandatory=true → EOutputEmpty）；weighted_avg 权重取 <name>_weight 输出，
/// 权重数≠值数 → EWeightSizeMismatch。miss（未命中）不聚合、不强制 mandatory
/// （上游聚合仅命中后执行——normalize 由调用方在 hit=true 时调用）。
pub fn normalize(
  rt : @tree.RuleRuntime,
  defines : Array[OutputDefine],
) -> Array[(String, @vae.Value)] raise @tree.RuleError {
  let out : Array[(String, @vae.Value)] = []
  for d in defines {
    let vals = rt.get_output_list(d.name)
    if vals.is_empty() {
      if d.mandatory {
        raise @tree.EOutputEmpty(d.name)
      }
      out.push((d.name, @vae.VNull)) // 空列表 → 默认值
      continue
    }
    let m = match d.aggregate {
      None => AggLast // 未声明默认 = last
      Some(m) => m
    }
    out.push((d.name, aggregate_values(m, d.name, vals, rt)))
  }
  out
}

///|
fn to_dec_or(v : @vae.Value, name : String) -> @vae.Dec raise @tree.RuleError {
  match @vae.to_dec(v) {
    None => raise @tree.EBadAggregate(name)
    Some(d) => d
  }
}

///|
fn aggregate_values(
  m : AggregateMethod,
  name : String,
  vals : Array[@vae.Value],
  rt : @tree.RuleRuntime,
) -> @vae.Value raise @tree.RuleError {
  match m {
    AggFirst => vals[0]
    AggLast => vals[vals.length() - 1]
    AggList => @vae.VList(vals.copy())
    AggMin | AggMax => {
      let mut best : @vae.Value = vals[0]
      for i in 1..<vals.length() {
        match @vae.value_compare(vals[i], best) {
          None => raise @tree.EBadAggregate(name)
          Some(c) => {
            let take = match m {
              AggMin => c < 0
              _ => c > 0
            }
            if take {
              best = vals[i]
            }
          }
        }
      }
      best
    }
    AggSum => {
      let mut acc : @vae.Value = vals[0]
      for i in 1..<vals.length() {
        match @vae.value_add(acc, vals[i]) {
          None => raise @tree.EBadAggregate(name)
          Some(v) => acc = v
        }
      }
      acc
    }
    AggAvg => {
      let mut sum = to_dec_or(vals[0], name)
      for i in 1..<vals.length() {
        sum = @vae.dec_add(sum, to_dec_or(vals[i], name))
      }
      let count = @vae.Dec::{ unscaled: vals.length().to_int64(), scale: 0, }
      @vae.VDec(@vae.dec_div(sum, count, scale=6))
    }
    AggWeightedAvg => {
      let wname = name + "_weight" // getWeightName 投影
      let ws = rt.get_output_list(wname)
      if ws.length() != vals.length() {
        raise @tree.EWeightSizeMismatch(name)
      }
      let mut sum = @vae.Dec::{ unscaled: 0L, scale: 0, }
      let mut wsum = @vae.Dec::{ unscaled: 0L, scale: 0, }
      for i in 0..<vals.length() {
        let v = to_dec_or(vals[i], name)
        let w = to_dec_or(ws[i], wname)
        sum = @vae.dec_add(sum, @vae.dec_mul(v, w))
        wsum = @vae.dec_add(wsum, w)
      }
      @vae.VDec(@vae.dec_div(sum, wsum, scale=6))
    }
  }
}
