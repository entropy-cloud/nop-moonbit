test "type error inside a blackbox test file" {
  let y : String = 42
  ignore(y)
  assert_true(true)
}
