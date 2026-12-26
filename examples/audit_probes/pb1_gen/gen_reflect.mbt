///|
impl @engine.BeanOps for @owner.Device with get_prop(self, name) {
  match name {
    "id" => self.id
    _ => raise @engine.EvalError::UndefinedMember(name)
  }
}
