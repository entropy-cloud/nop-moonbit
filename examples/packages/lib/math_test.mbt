///|
test "blackbox tests qualify the package" {
  assert_eq(@lib.add(1, 2), 3)
  assert_eq(@lib.double(21), 42)
}
