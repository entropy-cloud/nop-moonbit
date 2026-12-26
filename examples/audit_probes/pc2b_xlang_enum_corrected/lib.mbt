#derive(Debug)
pub(all) enum Value {
  VInt(Int)
}

///|
#derive(Debug)
pub(all) struct Ident {
  name : String
}

///|
#derive(Debug)
pub(all) enum BinaryOp {
  Add
  Sub
}

#derive(Debug)
pub(all) enum Expr {
  Literal(Value)
  Identifier(Ident)
  Binary(op~ : BinaryOp, left~ : Expr, right~ : Expr)
  Call(callee~ : Expr, args~ : Array[Expr])
  If(cond~ : Expr, then_~ : Expr, else_~ : Expr?)
}

///|
pub fn left(e : Expr) -> Expr {
  match e {
    Binary(left~, ..) => left
    _ => Literal(VInt(0))
  }
}

///|
test "corrected enum builds, constructs and pattern-matches" {
  let e = Expr::Binary(op=Add, left=Literal(VInt(1)), right=Literal(VInt(2)))
  assert_true(left(e) is Literal(VInt(1)))
}
