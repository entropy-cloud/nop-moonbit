///|
test "whitebox tests see private helpers" {
  assert_eq(clamp_low(-5), 0)
  assert_eq(clamp_low(5), 5)
}

///|
test "wbtest imports are visible in whitebox files" {
  assert_eq(@string.parse_int("42"), 42)
}
