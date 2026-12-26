///|
fn take(m : Map[String, Int]) -> Int {
  match m.get("a") {
    Some(v) => v
    None => 0
  }
}

///|
pub fn let_position() -> Int {
  let m : Map[String, Int] = {}
  take(m)
}
