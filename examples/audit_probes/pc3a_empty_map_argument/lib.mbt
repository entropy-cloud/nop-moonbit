///|
fn take(m : Map[String, Int]) -> Int {
  match m.get("a") {
    Some(v) => v
    None => 0
  }
}

///|
pub fn arg_position() -> Int {
  take({})
}
