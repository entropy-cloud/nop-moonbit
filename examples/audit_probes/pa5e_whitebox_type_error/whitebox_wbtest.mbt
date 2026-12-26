test "type error inside a whitebox test file" {
  let z : Int = "nope"
  ignore(z)
  assert_eq(one(), 1)
}
