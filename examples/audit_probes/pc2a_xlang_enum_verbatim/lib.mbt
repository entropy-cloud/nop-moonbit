///|
pub(all) enum Value {
  VInt(Int)
}

///|
pub(all) struct Ident {
  name : String
}

///|
pub(all) enum BinaryOp {
  Add
  Sub
}

///|
pub(all) enum Expr {
  Literal(Value)
  Identifier(Ident)
  Binary(op : BinaryOp, left : Expr, right : Expr)
  Call(callee : Expr, args : Array[Expr])
  If(cond : Expr, then_ : Expr, else_ : Expr?)
} derive(Debug)
