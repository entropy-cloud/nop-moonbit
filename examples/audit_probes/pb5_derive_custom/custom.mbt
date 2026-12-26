///|
pub trait BeanOps {
  get(Self) -> Int
}

#derive(BeanOps)
pub(all) struct S {
  v : Int
}
