/// INV-QF1：Filter TreeBean 操作族 → nop-eql Cond 投影（上游
/// nop-kernel/nop-api-core/src/main/java/io/nop/api/core/beans/FilterBeans.java
/// FILTER_OP_* 常量族 + TreeBean.java @5b0e96ca）。可直映集合（eq/ne/gt/ge/lt/le/in/
/// like/contains/startsWith/endsWith/isNull/notNull/and/or）→ Cond 全变体
/// （exec 包 emit_cond 全承载）；非直映集合（not/between 族/blank 族/regex/sql/
/// alwaysTrue/alwaysFalse 等）显式报错，不静默丢弃（宁窄勿宽：宿主面收口）。

///|
/// TreeBean 投影（上游 io.nop.api.core.beans.TreeBean 降级：op + name/value/values/children）。
#derive(Eq, Debug)
pub(all) struct FilterNode {
  op : String
  name : String?
  value : @vae.Value?
  values : Array[@vae.Value]
  children : Array[FilterNode]
}

///|
/// 单比较/单值操作节点（name + value）。
pub fn FilterNode::leaf(
  op : String,
  name : String,
  value : @vae.Value,
) -> FilterNode {
  { op, name: Some(name), value: Some(value), values: [], children: [], }
}

///|
/// 多值操作节点（name + values，in 用）。
pub fn FilterNode::multi(
  op : String,
  name : String,
  values : Array[@vae.Value],
) -> FilterNode {
  { op, name: Some(name), value: None, values, children: [], }
}

///|
/// 组合节点（and/or/not + children）。
pub fn FilterNode::group(
  op : String,
  children : Array[FilterNode],
) -> FilterNode {
  { op, name: None, value: None, values: [], children, }
}

///|
fn filter_col(node : FilterNode) -> @eql.Expr raise QueryModelError {
  match node.name {
    Some(n) => @eql.Expr::Col(n)
    None => raise QueryModelError::EUnsupportedFilterOp(op="\{node.op}(!name)")
  }
}

///|
fn filter_lit(node : FilterNode) -> @eql.Expr raise QueryModelError {
  match node.value {
    Some(v) => @eql.Expr::Lit(v)
    None => raise QueryModelError::EUnsupportedFilterOp(op="\{node.op}(!value)")
  }
}

///|
/// like 模式操作（contains/startsWith/endsWith）：值必须为字符串，% 包位（上游
/// SqlExprBuilder 同形投影：contains → %v%、startsWith → v%、endsWith → %v%）。
fn filter_like_pattern(
  node : FilterNode,
  prefix : String,
  suffix : String,
) -> @eql.Expr raise QueryModelError {
  match node.value {
    Some(@vae.VStr(s)) => @eql.Expr::Lit(@vae.VStr("\{prefix}\{s}\{suffix}"))
    _ => raise QueryModelError::EUnsupportedFilterOp(op="\{node.op}(!str)")
  }
}

///|
/// INV-QF1：FilterNode → Cond 投影。and/or 空子节点列表报错（无恒真/恒假 Cond 形，
/// alwaysTrue/alwaysFalse 显式归非直映集合）。
pub fn filter_to_cond(node : FilterNode) -> @eql.Cond raise QueryModelError {
  match node.op {
    "eq" =>
      @eql.Cond::Compare(filter_col(node), @eql.CmpOp::CmpEq, filter_lit(node))
    "ne" =>
      @eql.Cond::Compare(filter_col(node), @eql.CmpOp::CmpNe, filter_lit(node))
    "gt" =>
      @eql.Cond::Compare(filter_col(node), @eql.CmpOp::CmpGt, filter_lit(node))
    "ge" =>
      @eql.Cond::Compare(filter_col(node), @eql.CmpOp::CmpGe, filter_lit(node))
    "lt" =>
      @eql.Cond::Compare(filter_col(node), @eql.CmpOp::CmpLt, filter_lit(node))
    "le" =>
      @eql.Cond::Compare(filter_col(node), @eql.CmpOp::CmpLe, filter_lit(node))
    "in" => @eql.Cond::In(filter_col(node), node.values)
    "like" => @eql.Cond::Like(filter_col(node), filter_lit(node))
    "contains" =>
      @eql.Cond::Like(filter_col(node), filter_like_pattern(node, "%", "%"))
    "startsWith" =>
      @eql.Cond::Like(filter_col(node), filter_like_pattern(node, "", "%"))
    "endsWith" =>
      @eql.Cond::Like(filter_col(node), filter_like_pattern(node, "%", ""))
    "isNull" => @eql.Cond::IsNull(filter_col(node))
    "notNull" => @eql.Cond::IsNotNull(filter_col(node))
    "and" | "or" => {
      if node.children.length() == 0 {
        raise QueryModelError::EUnsupportedFilterOp(op="\{node.op}(!children)")
      }
      let mut acc = filter_to_cond(node.children[0])
      for i in 1..<node.children.length() {
        if node.op == "and" {
          acc = @eql.Cond::And(acc, filter_to_cond(node.children[i]))
        } else {
          acc = @eql.Cond::Or(acc, filter_to_cond(node.children[i]))
        }
      }
      acc
    }
    op => raise QueryModelError::EUnsupportedFilterOp(op~)
  }
}
