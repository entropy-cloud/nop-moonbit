///|
extern "C" fn nop_add_one(x : Int32) -> Int32 = "nop_add_one"

///|
test "C stub is linked and callable" {
  assert_eq(nop_add_one(41), 42)
}
