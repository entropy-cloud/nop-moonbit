///|
pub fn one() -> Int {
  1
}

///|
test "type error inside an inline test block" {
  let x : Int = "not an int"
  ignore(x)
  assert_eq(one(), 1)
}
