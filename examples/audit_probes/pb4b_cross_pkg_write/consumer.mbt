///|
pub fn construct_and_write() -> Int {
  let w : @surface.Wide = { x: 1, y: 2 }
  w.y = 3
  w.x + w.y
}

///|
test "pub(all) struct: literal construction + write to a mut field from another package" {
  assert_eq(construct_and_write(), 4)
}
