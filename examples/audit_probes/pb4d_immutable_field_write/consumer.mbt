///|
pub fn write_immutable() -> Unit {
  let w : @surface.Wide = { x: 1, y: 2 }
  w.x = 9
}
