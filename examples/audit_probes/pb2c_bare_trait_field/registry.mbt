///|
pub(all) struct Registry {
  ops : @engine.Greets
}

///|
pub fn greet_via(g : @engine.Greets) -> String {
  g.greet()
}
