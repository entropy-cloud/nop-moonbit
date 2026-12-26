/// WI27 原型：EQL 子集 AST（Select/Column 级 Expr/Cond/OrderBy/Limit）+ SqlDesc。
/// 值绑定复用 WI26/WI8 的 Value（@vae.Value），不私定第二套值表示（W-4）。

///|
/// 比较运算符
#derive(Eq, Debug)
pub(all) enum CmpOp {
  CmpEq
  CmpNe
  CmpLt
  CmpLe
  CmpGt
  CmpGe
}

///|
/// 操作数：列引用或字面量（字面量即 Value 绑定）
#derive(Eq, Debug)
pub(all) enum Expr {
  Col(String)
  Lit(@vae.Value)
}

///|
/// WHERE 条件（子集：比较/AND/OR/IN/IS [NOT] NULL/LIKE）
#derive(Eq, Debug)
pub(all) enum Cond {
  Compare(Expr, CmpOp, Expr)
  And(Cond, Cond)
  Or(Cond, Cond)
  In(Expr, Array[@vae.Value])
  IsNull(Expr)
  IsNotNull(Expr)
  Like(Expr, Expr)
}

///|
/// ORDER BY 项
#derive(Eq, Debug)
pub(all) struct OrderItem {
  col : String
  desc : Bool
}

///|
/// LIMIT/OFFSET 子句（offset 允许为 0 表示未给出）
#derive(Eq, Debug)
pub(all) struct Limit {
  limit : Int32
  offset : Int32
}

///|
/// SELECT 语句 AST（INSERT/UPDATE/DELETE/JOIN 超出子集，见 plan Deferred）
#derive(Eq, Debug)
pub(all) struct Select {
  distinct : Bool
  columns : Array[String]
  entity : String
  where_cond : Cond?
  order_by : Array[OrderItem]
  limit : Limit?
}

///|
/// W-1 产物：SQL 文本（仅 `?` 占位符）+ 有序绑定值——值永不进 SQL 文本（INV-S6）
#derive(Eq, Debug)
pub(all) struct SqlDesc {
  sql : String
  values : Array[@vae.Value]
}
