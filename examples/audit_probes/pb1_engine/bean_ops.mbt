#derive(Debug, Eq)
pub(all) suberror EvalError {
  UndefinedMember(String)
}

///|
pub(open) trait BeanOps {
  get_prop(Self, String) -> Int raise EvalError
}
